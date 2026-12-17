#!/usr/bin/env python3
"""按 data/*.json 复算难度曲线，输出可粘贴进文档的表格。

为什么要有它：曲线一旦分散在文档、代码和测试三处，改一处就会出现"文档说的和跑起来不一样"。
这里和 tests/difficulty.gd 读**同一份数据**（data/difficulty.json、data/levels.json、data/enemies.json），
用**同一套公式**复算，因此三者只可能在"公式本身被改"时不一致——而那是一次显式的代码改动。

两种模式，回答两个不同的问题——**不要混为一谈**：

  ANALYTICAL（默认）：曲线本身长什么样。
    python3 tools/difficulty_report.py            # 打印表格
    python3 tools/difficulty_report.py --write    # 写入 docs/design/难度曲线数据表.md
    python3 tools/difficulty_report.py --check    # 文档过期就返回 1（自检用）

  OBSERVED（--observed）：运行时**实测**出怪受谁约束。
    python3 tools/difficulty_report.py --observed          # 跑隔离沙盒并打印
    python3 tools/difficulty_report.py --observed --write  # 写入 docs/generated/difficulty-report.md
    python3 tools/difficulty_report.py --observed --observed-json   # 输出原始 JSON

  解析模式**答不了**「后期是 budget 还是 cap 在约束」——那需要运行时观测。
  实测的意义：出怪路径有三个闸门（软上限 / 威胁预算 / 硬上限）与一个
  攻击调度闸门（同时蓄力上限），只有实跑才知道哪个真的在生效。
"""
import argparse
import json
import os
import pathlib
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
TARGET = ROOT / "docs" / "design" / "难度曲线数据表.md"
## 观测报告是**生成物**，不要手改——手改会在下次生成时丢失。
OBSERVED_TARGET = ROOT / "docs" / "generated" / "difficulty-report.md"
DIFFICULTIES = ["story", "normal", "nightmare"]
# 与 tests/difficulty.gd 的 BASE_WINDUP 一致：每个敌人的最短预警秒数。
BASE_WINDUP = {
    "runner": 0.7, "caster": 0.8, "brute": 0.9, "bomber": 1.1,
    "sentinel": 1.25, "summoner": 1.3, "boss": 0.85,
}


def load(name):
    return json.loads((ROOT / "data" / name).read_text())


def curve_at(curve, key, position):
    """与 difficulty_curve.curve_at 同口径：超出长度夹到最后一档，不回落。"""
    values = curve["chapter_curve"].get(key, [])
    if not values:
        return 1.0
    return float(values[max(0, min(position - 1, len(values) - 1))])


def act_profile(curve, index):
    shape = curve.get("act_profile", {}).get("shape", [])
    if not shape:
        return 1.0
    return float(shape[max(0, min(index, len(shape) - 1))])


def mode_value(curve, difficulty, key):
    return float(curve.get("modes", {}).get(difficulty, {}).get(key, 1.0))


def build_report():
    curve = load("difficulty.json")
    enemies = load("enemies.json")
    levels = load("levels.json")["levels"]
    modes = curve["modes_baseline"]
    positions = int(curve["chapter_curve"]["positions"])
    lines = []
    add = lines.append

    add("# 难度曲线数据表（自动生成）")
    add("")
    add("由 `python3 tools/difficulty_report.py --write` 生成，与 `tests/difficulty.gd` 读同一份数据、")
    add("用同一套公式。**改 data/difficulty.json 之后必须重新生成**，否则这一页会过期。")
    add("")
    add("> 这里的数字是**模型复算**，不是真人实测。实测下限（机器人跑测）在")
    add("> `tests/difficulty.gd` 第 11 节，跑测输出会打印在同一套日志里。")
    add("")

    add("## 1 三难度基线")
    add("")
    add("| 难度 | 敌人生命 | 敌人伤害 | 出怪间隔 | 同时蓄力上限 | 每幕恢复预算 | 涌潮强度 |")
    add("| --- | ---: | ---: | ---: | ---: | ---: | ---: |")
    for d in DIFFICULTIES:
        base = modes[d]
        add("| %s | ×%.2f | ×%.2f | ×%.2f | %d | ×%.2f 最大生命 | ×%.2f |" % (
            base["name"], base["hp"], base["damage"], base["spawn"],
            int(mode_value(curve, d, "windup_cap")),
            float(curve["recovery"]["per_act_fraction"][d]),
            mode_value(curve, d, "surge")))
    add("")

    add("## 2 章节基线（按路线内位置）")
    add("")
    add("| 位置 | 生命 | 伤害 | 同屏预算 | 出怪间隔 | 额外精英 |")
    add("| ---: | ---: | ---: | ---: | ---: | ---: |")
    for p in range(1, positions + 1):
        add("| %d | ×%.2f | ×%.2f | ×%.2f | ×%.2f | +%d |" % (
            p, curve_at(curve, "hp", p), curve_at(curve, "damage", p),
            curve_at(curve, "budget", p), curve_at(curve, "spawn", p),
            int(round(curve_at(curve, "elite", p)))))
    add("")
    add("终章 / 首章：生命 ×%.2f、伤害 ×%.2f、预算 ×%.2f、出怪间隔 ×%.2f。" % (
        curve_at(curve, "hp", positions) / curve_at(curve, "hp", 1),
        curve_at(curve, "damage", positions) / curve_at(curve, "damage", 1),
        curve_at(curve, "budget", positions) / curve_at(curve, "budget", 1),
        curve_at(curve, "spawn", positions) / curve_at(curve, "spawn", 1)))
    add("")

    add("## 3 幕内峰谷")
    add("")
    shape = curve["act_profile"]["shape"]
    add("| 幕 | " + " | ".join(str(i + 1) for i in range(len(shape))) + " |")
    add("| --- | " + " | ".join("---:" for _ in shape) + " |")
    add("| 压力系数 | " + " | ".join("%.2f" % float(v) for v in shape) + " |")
    add("")
    valley = min(range(1, len(shape)), key=lambda i: float(shape[i]) - float(shape[i - 1]))
    add("最低点在第 %d 幕（%.2f），峰值在第 %d 幕（%.2f）：一章之内有一次可以喘息的窗口。" % (
        valley + 1, float(shape[valley]),
        max(range(len(shape)), key=lambda i: float(shape[i])) + 1, max(float(v) for v in shape)))
    add("")

    add("## 4 一个爬行者在不同章节的实际数值（复杂档 · 第 1 幕）")
    add("")
    base_hp = float(enemies["crawler"]["hp"])
    base_damage = float(enemies["crawler"]["damage"])
    add("| 位置 | 生命 | 伤害 | 出怪间隔倍率 |")
    add("| ---: | ---: | ---: | ---: |")
    for p in range(1, positions + 1):
        hp = base_hp * curve_at(curve, "hp", p) * act_profile(curve, 0) * modes["normal"]["hp"]
        dmg = base_damage * curve_at(curve, "damage", p) * act_profile(curve, 0) * modes["normal"]["damage"]
        interval = curve_at(curve, "spawn", p) / max(0.2, act_profile(curve, 0))
        add("| %d | %.1f | %.1f | ×%.2f |" % (p, hp, dmg, interval))
    add("")
    add("> 生命涨 %.0f%%，伤害涨 %.0f%%——**伤害涨得比生命快**，因为血量只决定打多久，"
        "伤害才决定能不能站着打。" % (
            (curve_at(curve, "hp", positions) / curve_at(curve, "hp", 1) - 1) * 100,
            (curve_at(curve, "damage", positions) / curve_at(curve, "damage", 1) - 1) * 100))
    add("")

    add("## 5 公平护栏：每个敌人的预警时长")
    add("")
    floor_seconds = float(curve["fairness"]["reaction_floor"])
    add("下限 `reaction_floor` = %.2f 秒：预警时长按难度缩放后会夹到它之上，"
        "因此难度永远不会通过“看不清”来实现。" % floor_seconds)
    add("")
    add("| 敌人 | 基础预警（代码） | 简单 | 复杂 | 炼狱 |")
    add("| --- | ---: | ---: | ---: | ---: |")
    for kind, seconds in sorted(BASE_WINDUP.items(), key=lambda kv: kv[1]):
        row = [max(floor_seconds, seconds * mode_value(curve, d, "warning")) for d in DIFFICULTIES]
        add("| %s | %.2f 秒 | %.3f | %.3f | %.3f |" % (kind, seconds, row[0], row[1], row[2]))
    add("")
    hard = int(curve["fairness"]["windup_cap_hard"])
    per = int(curve["fairness"]["windup_bonus_per_positions"])
    add("同时蓄力上限：难度基数 + 每 %d 章 +1，硬顶 %d。" % (per, hard))
    add("")
    add("| 位置 | 简单 | 复杂 | 炼狱 |")
    add("| ---: | ---: | ---: | ---: |")
    for p in range(1, positions + 1):
        add("| %d | %d | %d | %d |" % tuple(
            [p] + [min(hard, int(mode_value(curve, d, "windup_cap")) + (p - 1) // per) for d in DIFFICULTIES]))
    add("")

    add("## 6 每幕恢复预算")
    add("")
    add("| 难度 | 预算（× 最大生命） | 极限：110 生命的角色在一幕里最多回多少 |")
    add("| --- | ---: | ---: |")
    for d in DIFFICULTIES:
        fraction = float(curve["recovery"]["per_act_fraction"][d])
        add("| %s | ×%.2f | %.0f 点 |" % (modes[d]["name"], fraction, fraction * 110.0))
    add("")
    add("计入预算：" + "、".join(curve["recovery"]["sources"]) + "。")
    add("")

    add("## 7 玩家成长对照（模型假设，不是实测）")
    add("")
    model = curve["model"]
    add("假设每章约 %d 次升级、其中 %.0f%% 落在伤害通道上。这条假设写在 "
        "`data/difficulty.json → model`，可以被推翻，但必须在同一处改。" % (
            int(model["player_upgrades_per_chapter"]), float(model["player_damage_share"]) * 100))
    add("")
    add("| 位置 | 敌人生命（相对首章） | 敌人伤害（相对首章） |")
    add("| ---: | ---: | ---: |")
    for p in range(1, positions + 1):
        add("| %d | ×%.2f | ×%.2f |" % (
            p, curve_at(curve, "hp", p) / curve_at(curve, "hp", 1),
            curve_at(curve, "damage", p) / curve_at(curve, "damage", 1)))
    add("")
    add("> " + str(model["caveat"]))
    add("")

    add("## 8 逐章场地个性（data/levels.json）")
    add("")
    add("| 章节 | 位置 | 签名主题 | 逐幕主题 | 落焰幕 | 祭坛 |")
    add("| --- | ---: | --- | --- | --- | --- |")
    for cid in sorted(levels, key=lambda k: (levels[k]["position"], k)):
        entry = levels[cid]
        hazards = [str(i + 1) for i, h in enumerate(entry["hazards"]) if h == "ashfall"]
        altar = entry.get("altar", {})
        add("| %s | %d | %s | %s | %s | %s |" % (
            cid, entry["position"], entry["signature"],
            "/".join(str(m) for m in entry["maps"]),
            ("第 " + "、".join(hazards) + " 幕") if hazards else "无",
            str(altar.get("name", "—"))))
    add("")
    add("设计意图（逐章一句话）见 `docs/design/剧情与关卡.md`。")
    add("")
    return "\n".join(lines) + "\n"


## ---------------------------------------------------------------- 观测模式
##
## 上面那部分是 ANALYTICAL：读 data/*.json 用同一套公式复算，回答「曲线本身长什么样」。
## 它**答不了**「后期到底是 budget 还是 cap 在约束」——那需要运行时观测。
##
## 本模式在隔离沙盒里跑 tests/metrics_probe.gd，解析它打印的 METRICS-JSON 行。
## 隔离流程复用 tools/test_isolated.py（不复制一份，复制出来的迟早漂移）；
## 真实 user:// 前后哈希必须一致，否则直接失败。

PROBE_SUITE = "metrics_probe"


def _load_isolated():
    sys.path.insert(0, str(ROOT / "tools"))
    import test_isolated
    return test_isolated


def run_probe() -> list:
    iso = _load_isolated()
    godot = iso.find_godot()
    before = iso.hash_real_user_data()
    project, sandbox_name = iso.build_sandbox()
    sandbox_dir = pathlib.Path.home() / "Library/Application Support" / sandbox_name
    try:
        errors, output = iso.prepare_project(godot, project)
        if errors:
            raise SystemExit("导入报错 %d 行，中止探针：\n%s" % (errors, output[-2000:]))
        report = iso.run_suite(godot, project, PROBE_SUITE)
        if report["exit"] != 0 or report["script_errors"] or report["errors"]:
            # 失败时输出**完整**探针日志：只给末几行会把自己变成瞎子
            # （上一轮就是这么被自己的截断坑掉的）。PROBE-NOTE 行优先。
            lines = report["output"].splitlines()
            notes = [l for l in lines if l.startswith("PROBE-NOTE:") or "FAIL:" in l]
            raise SystemExit("探针失败（exit=%s script_errors=%s errors=%s）\n"
                             "关键行：\n%s\n\n完整输出：\n%s"
                             % (report["exit"], report["script_errors"], report["errors"],
                                "\n".join(notes) or "（无）", "\n".join(lines)))
        if iso.hash_real_user_data() != before:
            raise SystemExit("真实 user:// 在探针运行期间发生了变化——这是红线，中止")
        # 探针**成功**时原始输出默认被丢弃，于是"为什么这一格没有数据"、
        # "PROBE-NOTE 到底有没有打出来"这类问题无从查证——只能靠猜。
        # 需要时用 EMBERWATCH_PROBE_RAW=1 把原始输出整个打出来。
        # （与 EMBERWATCH_TAIL / EMBERWATCH_METRICS 同一类诊断开关。）
        if os.environ.get("EMBERWATCH_PROBE_RAW"):
            print("---- 探针原始输出 ----")
            print(report["output"])
            print("---- 原始输出结束 ----")
        cases, act_rows, notes = [], [], []
        for line in report["output"].splitlines():
            if line.startswith("METRICS-JSON: "):
                cases.append(json.loads(line[len("METRICS-JSON: "):]))
            elif line.startswith("METRICS-ACT-JSON: "):
                act_rows.append(json.loads(line[len("METRICS-ACT-JSON: "):]))
            elif line.startswith("PROBE-NOTE: "):
                notes.append(line[len("PROBE-NOTE: "):])
        if not cases:
            raise SystemExit("探针没有输出任何 METRICS-JSON 行")
        return cases, act_rows, notes
    finally:
        shutil.rmtree(project, ignore_errors=True)
        shutil.rmtree(sandbox_dir, ignore_errors=True)


def _pct(values: list, q: float) -> float:
    if not values:
        return 0.0
    ordered = sorted(values)
    index = min(len(ordered) - 1, max(0, int(round(q * (len(ordered) - 1)))))
    return ordered[index]


def _usage(samples: list, numerator: str, denominator: str) -> dict:
    """给定样本序列，算占用率的 Mean/P95/Peak 与越阈时长占比。"""
    ratios = []
    for s in samples:
        den = float(s.get(denominator, 0.0))
        if den > 0.0:
            ratios.append(float(s.get(numerator, 0.0)) / den)
    if not ratios:
        return {"n": 0}
    return {
        "n": len(ratios),
        "mean": sum(ratios) / len(ratios),
        "p95": _pct(ratios, 0.95),
        "peak": max(ratios),
        "ge80": sum(1 for r in ratios if r >= 0.80) / len(ratios),
        "ge90": sum(1 for r in ratios if r >= 0.90) / len(ratios),
        "at_cap": sum(1 for r in ratios if r >= 0.999) / len(ratios),
    }


def classify(cap_use: dict, budget_use: dict) -> str:
    """约束分类。**这是报告启发式，不是游戏规则**——阈值只是筛选线索。

    只有长期/频繁贴近某个上限，才说明它真的在约束；某一帧到过不算。
    """
    if cap_use.get("n", 0) == 0 or budget_use.get("n", 0) == 0:
        return "insufficient-samples"
    cap_high = cap_use["p95"] >= 0.90
    budget_high = budget_use["p95"] >= 0.90
    if cap_high and budget_high:
        return "dual-bound"
    if cap_high:
        return "cap-bound"
    if budget_high:
        return "budget-bound"
    return "neither-bound"


def _act_means(row: dict) -> tuple:
    """(逐幕平均敌数, 逐幕平均威胁成本, 逐幕 Cap 占用 P95, 逐幕 Budget 占用 P95)"""
    samples = row.get("samples") or []
    n = [float(s.get("n", 0)) for s in samples]
    cost = [float(s.get("cost", 0.0)) for s in samples]
    cap_use = _usage(samples, "n", "cap")
    budget_use = _usage(samples, "cost", "budget")
    return (sum(n) / len(n) if n else 0.0,
            sum(cost) / len(cost) if cost else 0.0,
            cap_use.get("p95", 0.0), budget_use.get("p95", 0.0), len(samples))


def _trend_ratio(vals: list) -> str:
    """幕级趋势比值：**从第 2 幕起算**。

    为什么不用第 1 幕当基准：第 1 幕是 `duration=0` 的**击杀幕**——
    它不按时间结束、按击杀配额结束，于是窗口长度由"机器人多快打够数"决定，
    与后面几幕的定长幕不是同一种东西。拿它当基准会得到
    `early/story 122.61×` 这种数字：它测的是"第 1 幕有多短"，
    不是"压力涨了多少"。

    倍率只对**同一种幕**有意义，所以基准取第一个定长幕（幕 2）。
    """
    real = [v for v in vals if v is not None]
    if len(real) < 3 or not real[1] or real[1] <= 0:
        return "—"
    return "%.2f×" % (real[-1] / real[1])


def build_act_section(act_rows: list) -> list:
    """逐幕趋势：同一章内 幕1→幕6，以及跨章节的早/中/晚。"""
    lines = []
    add = lines.append
    add("## Per-Act Trend（幕间趋势）")
    add("")
    add("这是回答「后期是否更密」真正需要的数据。**同一章内**比较幕 1→6，")
    add("**跨章**比较 early → late。")
    add("")
    add("> **方法学限制**：幕按**自然推进**获取（把当前幕跑完 → 休整里的 `next_act()`")
    add("> 推进下一幕），窗口即**整幕**，不再是固定的 40 秒采样——C14 之前那版只采幕首")
    add("> 40 秒，会把爬升段的斜率当成整幕的平均水平。速率一律按各幕**实际秒数**归一。")
    add("> 仍未消除的偏差：防御幕里被动机器人不守灯，信标被打掉就提前离开 →")
    add("> 该幕窗口显著偏短，表中已按实际秒数登记，并有 `PROBE-NOTE` 说明原因。")
    add("> 玩家在探针中无敌，敌人照常出场与攻击，因此人口与闸门数据有效，")
    add("> 但**压力体感**不在本表范围内。")
    add("")
    if not act_rows:
        add("（探针未产出幕级数据）")
        add("")
        return lines

    order = {"early": 0, "mid": 1, "late": 2}
    act_rows = sorted(act_rows, key=lambda r: (order.get(r["stage"], 9), r["difficulty"], r["act"]))
    max_act = max(int(r["act"]) for r in act_rows) + 1

    add("### 平均同屏敌数（按幕）")
    add("")
    header = "| 阶段 | 难度 | " + " | ".join("幕%d" % (i + 1) for i in range(max_act)) + " | 幕2→末 |"
    add(header)
    add("| --- | --- | " + " | ".join("---" for _ in range(max_act)) + " | --- |")
    for stage in ["early", "mid", "late"]:
        for difficulty in DIFFICULTIES:
            rows = {int(r["act"]): r for r in act_rows
                    if r["stage"] == stage and r["difficulty"] == difficulty}
            if not rows:
                continue
            vals = [_act_means(rows[i])[0] if i in rows else None for i in range(max_act)]
            cells = ["%.1f" % v if v is not None else "—" for v in vals]
            real = [v for v in vals if v is not None]
            ratio = _trend_ratio(vals)
            add("| %s | %s | %s | %s |" % (stage, difficulty, " | ".join(cells), ratio))
    add("")

    add("### 平均威胁成本（按幕）")
    add("")
    add(header)
    add("| --- | --- | " + " | ".join("---" for _ in range(max_act)) + " | --- |")
    for stage in ["early", "mid", "late"]:
        for difficulty in DIFFICULTIES:
            rows = {int(r["act"]): r for r in act_rows
                    if r["stage"] == stage and r["difficulty"] == difficulty}
            if not rows:
                continue
            vals = [_act_means(rows[i])[1] if i in rows else None for i in range(max_act)]
            cells = ["%.1f" % v if v is not None else "—" for v in vals]
            real = [v for v in vals if v is not None]
            ratio = _trend_ratio(vals)
            add("| %s | %s | %s | %s |" % (stage, difficulty, " | ".join(cells), ratio))
    add("")

    add("### 逐幕闸门占用（P95）与出怪结果")
    add("")
    add("**「攻击/秒」是真正能回答「攻击压力够不够」的指标**：")
    add("`started` 是真实吞吐，`attempts` 与`并发挡`会被空转放大——被挡住的敌人")
    add("每帧都会再试一次，因此那两列是**排队人数**的近似，不是帧计数。")
    add("")
    add("| 阶段 | 难度 | 幕 | Cap P95 | Budget P95 | 出怪尝试 | 成功 | 软上限挡 | 预算挡 | **攻击/秒** | 排队挡 | 样本 |")
    add("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for r in act_rows:
        m = _act_means(r)
        sp, at = r.get("spawn", {}), r.get("attack", {})
        secs = float(r.get("seconds") or 40.0)
        rate = float(at.get("started", 0)) / max(0.001, secs)
        add("| %s | %s | %d | %.2f | %.2f | %d | %d | %d | %d | **%.1f** | %d | %d |"
            % (r["stage"], r["difficulty"], int(r["act"]) + 1, m[2], m[3],
               sp.get("attempts", 0), sp.get("success", 0),
               sp.get("blocked_soft_cap", 0), sp.get("blocked_budget", 0),
               rate, at.get("blocked_concurrency", 0), m[4]))
    add("")

    add("### 攻击吞吐（起手次数/秒）按幕")
    add("")
    add("| 阶段 | 难度 | " + " | ".join("幕%d" % (i + 1) for i in range(max_act)) + " | 幕2→末 |")
    add("| --- | --- | " + " | ".join("---" for _ in range(max_act)) + " | --- |")
    for stage in ["early", "mid", "late"]:
        for difficulty in DIFFICULTIES:
            rows = {int(r["act"]): r for r in act_rows
                    if r["stage"] == stage and r["difficulty"] == difficulty}
            if not rows:
                continue
            vals = []
            for i in range(max_act):
                if i not in rows:
                    vals.append(None)
                    continue
                r = rows[i]
                secs = float(r.get("seconds") or 40.0)
                vals.append(float(r.get("attack", {}).get("started", 0)) / max(0.001, secs))
            cells = ["%.1f" % v if v is not None else "—" for v in vals]
            real = [v for v in vals if v is not None]
            ratio = _trend_ratio(vals)
            add("| %s | %s | %s | %s |" % (stage, difficulty, " | ".join(cells), ratio))
    add("")
    return lines


def build_observed(cases: list, act_rows: list = None, probe_notes: list = None) -> str:
    import subprocess as _sp
    head = _sp.run(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT,
                   capture_output=True, text=True).stdout.strip()
    dirty = _sp.run(["git", "status", "--porcelain"], cwd=ROOT,
                    capture_output=True, text=True).stdout.strip()
    lines = []
    add = lines.append
    add("# 难度观测报告（运行时实测）")
    add("")
    add("> 由 `python3 tools/difficulty_report.py --observed` 生成。")
    add("> 数据来自 `tests/metrics_probe.gd` 在隔离沙盒里的实跑，**不是**解析式复算。")
    add("")
    add("## Configuration")
    add("")
    add("| 项 | 值 |")
    add("| --- | --- |")
    add("| Git HEAD | `%s` |" % head)
    add("| 工作区 | %s |" % ("DIRTY（结果不可复现）" if dirty else "clean"))
    add("| 用例数 | %d |" % len(cases))
    add("| 每例模拟 | 15 秒（30fps × 450 步）|")
    add("")
    add("**方法学限制（不得省略）**：")
    add("- 输入是脚本化的保守行为（朝最近敌人开火、不做走位决策），")
    add("  它测的是**机制是否接通**，不是手感，也不能冒充真人胜率。")
    add("- **探针让玩家无敌**：机器人不会走位，噩梦档后期会在采样窗口内死亡并中断扫描。")
    add("  因此本报告**不能**回答死亡率、承伤、续航相关问题——那需要真人试玩。")
    add("- 矩阵覆盖 3 难度 × 3 角色 × 3 个代表章节，**不覆盖全部 21 章**。")
    add("- 固定种子在每例内一致；跨例不可比绝对值，只能比趋势。")
    add("")

    # ---- 出怪结果汇总 ----
    add("## Spawn Composition")
    add("")
    agg = {"opportunities": 0, "attempts": 0, "success": 0,
           "blocked_soft_cap": 0, "blocked_hard_cap": 0,
           "blocked_budget": 0, "blocked_quota": 0, "blocked_space": 0, "no_valid_kind": 0}
    by_source = {}
    by_kind = {}
    by_combo = {}
    for c in cases:
        sp = c["spawn"]
        for key in agg:
            agg[key] += int(sp.get(key, 0))
        for key, bucket in (("by_source", by_source), ("by_kind", by_kind), ("by_combo", by_combo)):
            for name, count in (sp.get(key) or {}).items():
                bucket[name] = bucket.get(name, 0) + int(count)
    add("| 项 | 值 |")
    add("| --- | --- |")
    for key in agg:
        add("| %s | %d |" % (key, agg[key]))
    add("")
    if agg["attempts"]:
        add("成功率 = %d/%d = **%.1f%%**"
            % (agg["success"], agg["attempts"], 100.0 * agg["success"] / agg["attempts"]))
        add("")
        add("| 失败原因 | 次数 | 占尝试 |")
        add("| --- | --- | --- |")
        for key in ("blocked_soft_cap", "blocked_hard_cap", "blocked_budget", "blocked_quota", "blocked_space", "no_valid_kind"):
            add("| %s | %d | %.1f%% |" % (key, agg[key], 100.0 * agg[key] / agg["attempts"]))
        add("")
    add("按来源：%s" % (", ".join("%s=%d" % kv for kv in sorted(by_source.items())) or "（无）"))
    add("")
    add("按种类：%s" % (", ".join("%s=%d" % kv for kv in sorted(by_kind.items())) or "（无）"))
    add("")
    add("按组合：%s" % (", ".join("%s=%d" % kv for kv in sorted(by_combo.items())) or "（无）"))
    add("")

    # ---- 攻击闸门 ----
    add("## Attack Gate（**不是出怪约束**）")
    add("")
    atk = {"attempts": 0, "started": 0, "blocked_concurrency": 0, "blocked_other": 0}
    for c in cases:
        for key in atk:
            atk[key] += int(c["attack"].get(key, 0))
    add("| 项 | 值 |")
    add("| --- | --- |")
    for key in atk:
        add("| %s | %d |" % (key, atk[key]))
    add("")
    if atk["attempts"]:
        add("放行率 = %.1f%%；并发上限挡住 = %.1f%%；其它闸门 = %.1f%%"
            % (100.0 * atk["started"] / atk["attempts"],
               100.0 * atk["blocked_concurrency"] / atk["attempts"],
               100.0 * atk["blocked_other"] / atk["attempts"]))
        add("")
        add("> 若「并发上限挡住」占比很高，说明攻击令牌已经饱和——此时**继续加敌人**")
        add("> 很可能只增加肉墙，而不增加玩法压力。")
        add("")

    # ---- 约束分类 ----
    add("## Constraint Classification")
    add("")
    add("阈值为报告启发式（P95 ≥ 0.90），**不是游戏规则**；某一帧到过上限不算数。")
    add("")
    add("| 用例 | Cap 占用 Mean/P95/Peak | ≥80% | ≥90% | =100% | Budget 占用 Mean/P95/Peak | ≥80% | ≥90% | 判定 |")
    add("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    buckets = {}
    for c in cases:
        case = c["case"]
        label = "%s/%s/C%d" % (case["stage"], case["difficulty"], case["character"])
        cap_use = _usage(c.get("_samples", []), "n", "cap")
        budget_use = _usage(c.get("_samples", []), "cost", "budget")
        verdict = classify(cap_use, budget_use)
        buckets[verdict] = buckets.get(verdict, 0) + 1
        def fmt(u):
            return "%.2f/%.2f/%.2f" % (u["mean"], u["p95"], u["peak"]) if u.get("n") else "—"
        def pc(u, k):
            return "%.0f%%" % (100 * u[k]) if u.get("n") else "—"
        add("| %s | %s | %s | %s | %s | %s | %s | %s | %s |"
            % (label, fmt(cap_use), pc(cap_use, "ge80"), pc(cap_use, "ge90"), pc(cap_use, "at_cap"),
               fmt(budget_use), pc(budget_use, "ge80"), pc(budget_use, "ge90"), verdict))
    add("")
    add("分类汇总：%s" % ", ".join("%s=%d" % kv for kv in sorted(buckets.items())))
    add("")

    # ---- 原始表 ----
    add("## Raw Case Table")
    add("")
    add("| 阶段 | 难度 | 角色 | 机会 | 尝试 | 成功 | 软上限挡 | 预算挡 | 硬上限挡 | 攻击尝试 | 并发挡 | 峰值敌数 | 峰值威胁 |")
    add("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for c in cases:
        case, sp, at, pop = c["case"], c["spawn"], c["attack"], c["population"]
        add("| %s | %s | %d | %d | %d | %d | %d | %d | %d | %d | %d | %d | %.1f |"
            % (case["stage"], case["difficulty"], case["character"],
               sp["opportunities"], sp["attempts"], sp["success"],
               sp["blocked_soft_cap"], sp["blocked_budget"], sp["blocked_hard_cap"],
               at["attempts"], at["blocked_concurrency"],
               pop["peak_enemy_count"], pop["peak_threat_cost"]))
    add("")
    lines.extend(build_act_section(act_rows or []))

    add("## Probe Notes（探针自述的异常）")
    add("")
    if probe_notes:
        add("探针自述的异常，**两类**：")
        add("")
        add("1. **提前离开 playing**——该章档采到的幕数少于 6，表格里的「—」就是缺口。")
        add("   **不要**把缺口当成 0。")
        add("2. **安全阀截断**——那一幕在 12000 步（400 秒，长于最长幕 315 秒）内**没有自然收束**。")
        add("   **主因通常是探针机器人自己的 DPS**，不是游戏：它清不掉场上的敌人 →")
        add("   存活敌人占满威胁预算 → 新敌人出不来 → 击杀配额永远够不到（自锁）。")
        add("   同一机器人 **`mid/story` 全六幕自然收束（预算挡 0）**、")
        add("   **`mid/nightmare` 幕 2–5 出怪成功 5/0/0/0（预算挡 809/579/1009/1143）**——")
        add("   两边唯一差别是敌人有效生命，也就是机器人的 DPS。")
        add("   因此**不要把截断读成「这幕打不过」**：它首先说明「这个机器人打不过」。")
        add("   窗口是被切断的，速率仍按实际秒数归一，但**该幕的完成度不可比**。")
        add("")
        for n in probe_notes:
            add("- %s" % n)
    else:
        add("（无：所有章档都跑满了全部幕）")
    add("")

    add("## Conclusions")
    add("")
    add("- **Observed**：见上表；均由实跑得到。")
    add("- **Inferred**：约束归类是启发式，阈值可讨论。")
    add("- **Unknown**：手感、真人难度曲线、30 分钟章节的实际疲劳——这些机器测不出来。")
    add("- **Human Playtest Required**：以上任何结论都**不能**替代真人试玩。")
    add("")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--write", action="store_true")
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--observed", action="store_true",
                        help="在隔离沙盒里实跑探针，输出观测报告（需要 Godot）")
    parser.add_argument("--observed-json", action="store_true",
                        help="配合 --observed：改为输出原始 JSON，便于二次分析")
    args = parser.parse_args()

    if args.observed:
        cases, act_rows, probe_notes = run_probe()
        # 采样序列在报告里按需使用，不原样打印（可能上千条）。
        raw = cases
        for c in cases:
            c["_samples"] = c.pop("samples_raw", [])
        if args.observed_json:
            print(json.dumps({"cases": raw, "acts": act_rows}, ensure_ascii=False, indent=1))
            return 0
        text = build_observed(cases, act_rows, probe_notes)
        if args.write:
            OBSERVED_TARGET.parent.mkdir(parents=True, exist_ok=True)
            OBSERVED_TARGET.write_text(text)
            print("写入 %s（%d 行）" % (OBSERVED_TARGET.relative_to(ROOT), len(text.splitlines())))
            return 0
        print(text)
        return 0
    text = build_report()
    if args.write:
        TARGET.write_text(text)
        print("写入 %s（%d 行）" % (TARGET.relative_to(ROOT), len(text.splitlines())))
        return 0
    if args.check:
        if not TARGET.exists() or TARGET.read_text() != text:
            print("docs/design/难度曲线数据表.md 已过期：请运行 python3 tools/difficulty_report.py --write")
            return 1
        print("难度曲线数据表与数据一致")
        return 0
    print(text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
