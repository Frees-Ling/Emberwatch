#!/usr/bin/env python3
"""在隔离沙盒里跑自动检查：临时项目副本 + 独立 user://，绝不触碰真实用户档案。

为什么需要它（真实事故记录）：
  两个工作树共用同一个 user://（~/Library/Application Support/Godot/app_userdata/余烬守夜人 · Emberwatch），
  测试脚本一旦写档案就会污染开发者真实进度。仅靠“测试开始时 persist=false”不够：
  main._ready() 在测试代码之前就运行过，且测试可能忘记设置。
  因此这里把整个项目复制到私有临时目录，并把 user:// 指向 sandbox 目录（跑完删除）。

用法：
  python3 tools/test_isolated.py                    # 全部套件
  python3 tools/test_isolated.py --suites smoke,field
  python3 tools/test_isolated.py --capture          # 额外运行截图并回写 docs/*.png
  python3 tools/test_isolated.py --keep             # 保留临时目录，便于排查
"""
import argparse
import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import time
import threading

from project_identity import require_root
from runtime_fingerprint import fingerprint
require_root()

ROOT = pathlib.Path(__file__).resolve().parents[1]
## sandbox_guard 放在最前：它断言的是「隔离判定本身」是否仍然成立，
## 其它套件全部跑在它保护的前提下。纯断言，不启动游戏，开销可忽略。
DEFAULT_SUITES = ["sandbox_guard", "art_ground", "state_vocab", "smoke", "expansion", "progression", "gems", "terrain", "story", "achievements", "runtime", "runtime_freeze", "debug", "field", "warnings", "v040",
                  "pacing", "acts", "dialogue_ui", "overlay", "tutorial", "difficulty", "ttk", "metrics", "interwoven", "interwoven_soak", "quit_smoke", "campaign_v08", "campaign_flow_v08", "campaign_ttk_v08", "features_v09", "features_v010", "weapon_input_v010", "completion_v010", "player_feedback", "hud_v011", "features_v012"]
CAPTURE_SUITES = ["capture", "theme_shots", "shots"]
# 需要真实渲染的套件：--headless 的 dummy 渲染器不会发出 frame_post_draw，
# 截图脚本会永久等待。自动检查类套件仍然走 headless（更快、更接近 CI）。
# 注意：本列表同时决定**哪些套件产出的 PNG 会被回写仓库**（截图是交付物）。
# `theme_shots` 必须在两处都出现：在 CAPTURE_SUITES 里才会被 --capture 带上，
# 在 RENDER_SUITES 里才会用真实渲染器跑、并把四张主题图回写。
RENDER_SUITES = ["stability_v012", "features_v012", "markers_v012","readability_perf_v011","readability_perf_v010","music_live_v010","repro", "repro_rest", "v041_shots", "v060_shots", "theme_shots", "perf_probe", "drop_perf", "hud_regression", "interwoven_shots", "campaign_v08_shots", "campaign_perf_v08", "features_v09_shots", "features_v010_shots"]
# 性能探针**必须**用真实渲染器：--headless 的 dummy 驱动下绘制调用与显存全是 0。
# 诊断脚本：记录几何与截图，自己声明"不代表修复结论"，因此不产出 PASS 行。
# 它们不参与 PASS 判定，但仍然**按错误判定**——崩溃或 ERROR 一样算失败。
DIAGNOSTIC_SUITES = ["repro", "repro_rest"]
COPY_DIRS = ["scripts", "scenes", "data", "shaders", "assets", "tests"]
COPY_FILES = ["project.godot", "icon.svg", "icon.svg.import", "export_presets.cfg"]
REAL_USER_DIR = pathlib.Path.home() / "Library/Application Support/Godot/app_userdata/余烬守夜人 · Emberwatch"
REAL_FILES = ["story.cfg", "achievements.cfg", "audio.cfg", "updates.cfg", "discovery.cfg", "run-v08.save", "run-v08.save.bak", "run-v08.save.tmp"]

def find_godot() -> str:
    configured = os.environ.get("EMBERWATCH_GODOT")
    if configured:
        return configured
    for name in ["godot", "godot4"]:
        found = shutil.which(name)
        if found:
            return found
    mac = "/Applications/Godot.app/Contents/MacOS/Godot"
    if pathlib.Path(mac).exists():
        return mac
    sys.exit("找不到 Godot：设置 EMBERWATCH_GODOT")

def hash_real_user_data() -> dict:
    result = {}
    for name in REAL_FILES:
        path = REAL_USER_DIR / name
        result[name] = hashlib.sha256(path.read_bytes()).hexdigest() if path.exists() else "missing"
    backup_dir = REAL_USER_DIR / "debug-backup"
    if backup_dir.exists():
        for entry in sorted(backup_dir.iterdir()):
            if entry.is_file():
                result[f"debug-backup/{entry.name}"] = hashlib.sha256(entry.read_bytes()).hexdigest()
    return result

def build_sandbox(copy_function=shutil.copy2) -> tuple:
    stamp = time.strftime("%Y%m%d-%H%M%S")
    sandbox_name = f"EmberwatchSandbox-{stamp}-{os.getpid()}"
    project = pathlib.Path(tempfile.mkdtemp(prefix="emberwatch-test-"))
    os.chmod(project, 0o700)
    for folder in COPY_DIRS:
        shutil.copytree(ROOT / folder, project / folder, symlinks=False, copy_function=copy_function,
                        ignore=shutil.ignore_patterns("*.uid", ".godot", "__pycache__"))
    for name in COPY_FILES:
        source = ROOT / name
        if source.exists():
            shutil.copy2(source, project / name)
    (project / "docs").mkdir(exist_ok=True)
    text = (ROOT / "project.godot").read_text()
    text = text.replace('config/name="余烬守夜人 · Emberwatch"',
                        'config/name="EmberwatchTestSandbox"\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="%s"' % sandbox_name)
    (project / "project.godot").write_text(text)
    return project, sandbox_name

def prepare_project(godot: str, project: pathlib.Path) -> tuple:
    """导入一次工程，返回 (ERROR 行数, 最后一次输出)。

    首次导入会因字体尚未导入而报错，再跑一次即可（与 tools/build.py 的导入步骤一致）。
    抽成函数是为了让 tools/difficulty_report.py --observed 复用同一套隔离流程，
    不必自己复制一份（复制出来的那份迟早与这里漂移）。
    """
    result = None
    for _ in range(2):
        result = subprocess.run([godot, "--headless", "--path", str(project), "--editor", "--import", "--quit"],
                                cwd=project, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=600)
        if "ERROR" not in result.stdout:
            break
    return len(re.findall(r"^ERROR", result.stdout, re.M)), result.stdout

def run_suite(godot: str, project: pathlib.Path, suite: str) -> dict:
    script = f"tests/{suite}.gd"
    if not (project / script).exists():
        return {"suite": suite, "skipped": True}
    started = time.time()
    # 截图需要真实渲染：--headless 的 dummy 渲染器不会发出 frame_post_draw，会让 snapshot() 永久等待。
    command = [godot, "--path", str(project), "--script", script]
    if suite in ["music_live_v010","stability_v012"]: command[1:1]=["--display-driver","headless","--audio-driver","CoreAudio"]
    elif suite not in RENDER_SUITES and suite != "capture":
        command.insert(1, "--headless")
    # 脚本错误会中断测试协程，却不退出Godot。实时收集并终止此套件，避免空等15分钟。
    env = dict(os.environ)
    if suite == "stability_v012": env["EMBERWATCH_DIAGNOSTICS"] = "1"
    process = subprocess.Popen(command, cwd=project, text=True, stdout=subprocess.PIPE,
                               stderr=subprocess.STDOUT, env=env)
    lines = []
    script_failed = threading.Event()
    def drain():
        for line in process.stdout:
            lines.append(line)
            if suite == "stability_v012" and line.startswith("SOAK-HEARTBEAT:"):
                print(line.rstrip(), flush=True)
            if "SCRIPT ERROR:" in line:
                script_failed.set()
    reader = threading.Thread(target=drain, daemon=True)
    reader.start()
    while process.poll() is None:
        if script_failed.wait(0.05) or time.time() - started > (3900 if suite=="stability_v012" else 1950 if suite=="music_live_v010" else 900):
            process.terminate()
            break
    try:
        process.wait(timeout=10)
    except subprocess.TimeoutExpired:
        process.kill()
        process.wait()
    reader.join(timeout=5)
    result = subprocess.CompletedProcess(command, process.returncode, "".join(lines))
    output = result.stdout
    script_errors = len(re.findall(r"SCRIPT ERROR", output))
    errors = len(re.findall(r"^ERROR", output, re.M))
    passes = re.findall(r"PASS: (.+)", output)
    return {
        "suite": suite,
        "exit": result.returncode,
        "script_errors": script_errors,
        "errors": errors,
        "pass_line": passes[-1] if passes else "",
        "output": output,
        "seconds": round(time.time() - started, 1)
    }

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--suites", default="")
    parser.add_argument("--capture", action="store_true", help="额外运行截图并回写 docs/*.png")
    parser.add_argument("--keep", action="store_true")
    args = parser.parse_args()

    godot = find_godot()
    suites = [s for s in (args.suites.split(",") if args.suites else DEFAULT_SUITES) if s]
    if args.capture:
        suites += CAPTURE_SUITES
    before = hash_real_user_data()
    project, sandbox_name = build_sandbox()
    sandbox_dir = pathlib.Path.home() / "Library/Application Support" / sandbox_name
    print(f"[isolate] 项目副本：{project}")
    print(f"[isolate] 沙盒 user://：{sandbox_dir}")
    failures = []
    try:
        import_errors, import_output = prepare_project(godot, project)
        print(f"[import] 二次导入错误行：{import_errors}")
        if import_errors:
            failures.append("import")
            print(import_output[-2000:])
            print("RESULT: FAIL import; no runnable source, suites not executed")
            return 1
        for suite in suites:
            # 快照套件运行**之前**沙盒 docs/ 的状态，用来判断哪些 PNG 是**这个套件**
            # 产出的。沙盒 docs/ 起始为空，因此同一轮里先前套件产出的图会被算作"已存在"，
            # 不会被后面的套件重复回写。
            pngs_before = {p.name: p.stat().st_mtime_ns for p in (project / "docs").glob("*.png")}
            report = run_suite(godot, project, suite)
            if report.get("skipped"):
                print(f"[{suite}] 跳过（副本里没有这个脚本）")
                continue
            clean = report["exit"] == 0 and report["script_errors"] == 0 and report["errors"] == 0
            if suite in DIAGNOSTIC_SUITES:
                print(f"[{suite}] {'记录完成' if clean else 'FAIL'} exit={report['exit']} "
                      f"script_errors={report['script_errors']} errors={report['errors']} {report['seconds']}s "
                      f"（诊断脚本，不做 PASS 判定）")
                if not clean:
                    failures.append(suite)
                continue
            # 成功时默认丢弃输出，于是"它到底量到了什么"无从查证。
            # 需要时用 EMBERWATCH_RAW=1 把每个套件的完整输出打出来。
            # （与 EMBERWATCH_TAIL / EMBERWATCH_METRICS / EMBERWATCH_PROBE_RAW 同一类开关。）
            if os.environ.get("EMBERWATCH_RAW"):
                print(f"---- {suite} 完整输出 ----\n{report['output']}\n---- 输出结束 ----")
            ok = clean and report["pass_line"]
            print(f"[{suite}] {'OK ' if ok else 'FAIL'} exit={report['exit']} script_errors={report['script_errors']} "
                  f"errors={report['errors']} {report['seconds']}s | {report['pass_line']}")
            if not ok:
                failures.append(suite)
                # 排错时用 EMBERWATCH_TAIL=400 放大回显行数；默认 25 行够定位失败点。
                tail = "\n".join(report["output"].splitlines()[-int(os.environ.get("EMBERWATCH_TAIL", "25")):])
                print(f"---- {suite} 输出尾部 ----\n{tail}\n-------------------------")
            # 渲染类套件（截图）产出的 PNG 直接回写仓库：截图是交付物，不该留在临时目录里。
            #
            # **只回写本套件新产出或改写过的那些**。早先这里的条件是"沙盒 docs/ 里的
            # 全部 PNG"，于是任何渲染套件都会把同轮先前套件（如 capture）的截图一并
            # 倒回仓库；而截图**不是逐字节可复现**的（粒子、特效与随机状态），
            # 结果就是每跑一次 --capture，仓库里 16 张已提交的截图全部变脏。
            # 那种噪声会淹掉真正的改动，所以这里按 mtime 精确判定归属。
            if suite=="stability_v012":
                for produced in (project/"docs").glob("v012-soak-*.json"):
                    evidence=json.loads(produced.read_text())
                    evidence['runner']={'source':fingerprint(project),'suite_sha256':hashlib.sha256((project/'tests/stability_v012.gd').read_bytes()).hexdigest(),
                        'exit':report['exit'],'script_errors':report['script_errors'],'errors':report['errors'],
                        'real_user_hash_unchanged':hash_real_user_data()==before,'audio_driver_argument':'CoreAudio',
                        'captured_at':time.strftime('%Y-%m-%dT%H:%M:%S%z')}
                    (ROOT/'var'/produced.name).write_text(json.dumps(evidence,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
            if suite in RENDER_SUITES:
                for produced in sorted((project / "docs").glob("*.png")):
                    if pngs_before.get(produced.name) == produced.stat().st_mtime_ns:
                        continue
                    shutil.copy2(produced, ROOT / "docs" / produced.name)
                    print(f"[capture] 回写 docs/{produced.name}")
        if args.capture and not failures:
            for name in ["lamp-chain-v0.3.1.png", "oath-bell-v0.3.1.png", "ally-guard-v0.3.1.png",
                         "debug-sidebar-v0.3.1.png", "debug-reset-v0.3.1.png",
                         "home-v0.3.png", "dialogue-v0.3.png", "battle-hud-v0.3.png", "defend-v0.3.png",
                         "choice-v0.3.png", "chapter-map-v0.3.png", "ending-v0.3.png",
                         "achievements-v0.3.png", "achievements-ending-v0.3.png", "achievements-spoiler-v0.3.png",
                         "chapter-card-v0.3.png",
                         "dialogue-portrait-v0.4.1.png", "dialogue-narration-v0.4.1.png",
                         "briefing-defend-v0.4.1.png", "act-hud-v0.4.1.png", "rest-panel-v0.4.1.png",
                         "ending-chapter-map-v0.4.1.png", "ending-returned-v0.4.1.png",
                         "help-menu-v0.6.0.png", "help-keys-v0.6.0.png", "help-fields-v0.6.0.png",
                         "help-characters-v0.6.0.png", "help-difficulties-v0.6.0.png",
                         "help-failures-v0.6.0.png", "help-1024x640-v0.6.0.png",
                         "altar-charging-v0.6.0.png", "altar-spent-v0.6.0.png",
                         "ward-links-v0.6.0.png", "resonance-hud-v0.6.0.png",
                         "update-v0.6.0.png"]:
                produced = project / "docs" / name
                if produced.exists():
                    shutil.copy2(produced, ROOT / "docs" / name)
                    print(f"[capture] 回写 docs/{name}")
    finally:
        soak = project / "docs/interwoven-soak-v0.7.0.json"
        if soak.exists():
            shutil.copy2(soak, ROOT / "docs" / soak.name)
        after = hash_real_user_data()
        if before == after:
            print("[isolate] 真实 user:// 哈希前后一致：未被触碰")
        else:
            print("[isolate] 真实 user:// 发生变化！")
            for key in sorted(set(before) | set(after)):
                if before.get(key) != after.get(key):
                    print(f"   {key}: {before.get(key)} -> {after.get(key)}")
            failures.append("real-user-data-changed")
        if args.keep:
            print(f"[isolate] 保留临时目录：{project}（删除请手动 rm -rf）")
        else:
            shutil.rmtree(project, ignore_errors=True)
            shutil.rmtree(sandbox_dir, ignore_errors=True)
    print("RESULT:", "PASS" if not failures else "FAIL " + ",".join(failures))
    return 0 if not failures else 1

if __name__ == "__main__":
    sys.exit(main())
