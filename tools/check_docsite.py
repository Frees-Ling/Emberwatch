#!/usr/bin/env python3
"""文档站验收检查。

对**正在运行的**文档站做一遍端到端检查，覆盖任务书第 7 条要求的项目：
导航与链接、交互数据实际提交并刷新、搜索、中文显示、代码索引准确性、服务启动方式。

用法：
  python3 tools/serve_docs.py --no-browser &     # 先启动
  python3 tools/check_docsite.py                 # 再检查
  python3 tools/check_docsite.py --base http://127.0.0.1:8791

退出码非零表示有检查未通过。所有检查都打印实际数值，「通过」不是靠断言存在，
而是靠**打印出来的事实**。
"""

from __future__ import annotations

import argparse
import http.client
import json
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from docsite import codeindex, config, nav  # noqa: E402
from docsite.app import CSRF_HEADER  # noqa: E402

PASS: list[str] = []
FAIL: list[str] = []
WARN: list[str] = []


def ok(name: str, detail: str) -> None:
    PASS.append(f"{name} — {detail}")
    print(f"  \033[32mPASS\033[0m {name} — {detail}")


def bad(name: str, detail: str) -> None:
    FAIL.append(f"{name} — {detail}")
    print(f"  \033[31mFAIL\033[0m {name} — {detail}")


def warn(name: str, detail: str) -> None:
    WARN.append(f"{name} — {detail}")
    print(f"  \033[33mWARN\033[0m {name} — {detail}")


def fetch(base: str, path: str) -> tuple[int, bytes]:
    url = base.rstrip("/") + path
    try:
        with urllib.request.urlopen(url, timeout=60) as response:
            return response.status, response.read()
    except urllib.error.HTTPError as error:
        return error.code, error.read()
    except Exception as error:  # noqa: BLE001
        return 0, str(error).encode()


def post(base: str, path: str, payload: dict) -> tuple[int, dict]:
    url = base.rstrip("/") + path
    request = urllib.request.Request(
        url, method="POST",
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json", "X-Emberwatch": "1"},
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return response.status, json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as error:
        return error.code, json.loads(error.read().decode("utf-8") or "{}")
    except Exception as error:  # noqa: BLE001
        return 0, {"error": str(error)}


def patch(base: str, path: str, payload: dict) -> dict:
    url = base.rstrip("/") + path
    request = urllib.request.Request(
        url, method="PATCH",
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json", CSRF_HEADER: "1"},
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as error:
        return json.loads(error.read().decode("utf-8") or "{}")
    except Exception as error:  # noqa: BLE001
        return {"error": str(error)}


def delete(base: str, path: str) -> int:
    url = base.rstrip("/") + path
    request = urllib.request.Request(url, method="DELETE", headers={"X-Emberwatch": "1"})
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return response.status
    except urllib.error.HTTPError as error:
        return error.code


# --------------------------------------------------------------------------- #

def check_nav(base: str) -> None:
    print("\n[1] 导航与链接")
    missing = [e for c in nav.CATEGORIES for e in c.all_entries()
               if not (config.ROOT / e.path).is_file()]
    if missing:
        bad("导航登记的文件都存在", f"{len(missing)} 条缺失：" +
            "、".join(f"{e.title}({e.path})" for e in missing[:5]))
    else:
        total = sum(len(c.all_entries()) for c in nav.CATEGORIES)
        ok("导航登记的文件都存在", f"{total} 条全部命中")

    broken: list[str] = []
    checked = 0
    for category in nav.CATEGORIES:
        status, _ = fetch(base, f"/c/{category.key}")
        checked += 1
        if status != 200:
            broken.append(f"/c/{category.key} -> {status}")
    for category in nav.CATEGORIES:
        for entry in category.all_entries():
            if not entry.path.lower().endswith(".md"):
                continue
            status, _ = fetch(base, "/doc/" + urllib.request.quote(entry.path))
            checked += 1
            if status != 200:
                broken.append(f"{entry.path} -> {status}")
    if broken:
        bad("所有分类页与文档页可访问", f"{len(broken)}/{checked} 失败：" + "、".join(broken[:5]))
    else:
        ok("所有分类页与文档页可访问", f"{checked} 个 URL 全部 200")


def check_markdown_links() -> None:
    print("\n[2] 文档正文里的相对链接")
    files = sorted(list(config.ROOT.glob("docs/**/*.md")) +
                   [config.ROOT / n for n in
                    ("README.md", "CHANGELOG.md", "AGENTS.md", "创意与迭代.md",
                     "图片素材提示词.md", "Godot游戏制作教程.md")])
    broken: list[str] = []
    total = 0
    for path in files:
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8")
        text = re.sub(r"```.*?```", "", text, flags=re.S)  # 跳过代码块里的示例
        for match in re.finditer(r"\]\(([^)\s]+)\)", text):
            target = match.group(1)
            if target.startswith(("http://", "https://", "mailto:", "#", "data:")):
                continue
            total += 1
            resolved = (path.parent / target.split("#")[0]).resolve()
            if not resolved.exists():
                line = text[:match.start()].count("\n") + 1
                broken.append(f"{path.relative_to(config.ROOT)}:{line} -> {target}")
    if broken:
        bad("Markdown 相对链接无死链", f"{len(broken)}/{total} 条失效：" + "；".join(broken[:8]))
    else:
        ok("Markdown 相对链接无死链", f"{len(files)} 个文件、{total} 条链接全部有效")


def check_search(base: str) -> None:
    print("\n[3] 全文搜索")
    for term, expect in (("难度曲线", 3), ("守灯", 5), ("旗标", 2)):
        status, body = fetch(base, "/search?q=" + urllib.request.quote(term))
        text = body.decode("utf-8", "replace")
        count = len(re.findall(r'class="doc-title"', text))
        if status == 200 and count >= expect:
            ok(f"搜索「{term}」", f"命中 {count} 篇（期望 ≥{expect}）")
        else:
            bad(f"搜索「{term}」", f"status={status} 命中 {count} 篇（期望 ≥{expect}）")

    status, body = fetch(base, "/search?q=" + urllib.request.quote("绝不可能出现的词组zzz"))
    text = body.decode("utf-8", "replace")
    if "没有匹配的文档" in text:
        ok("无结果时给出明确提示", "显示「没有匹配的文档」")
    else:
        bad("无结果时给出明确提示", "未显示空结果提示")


def check_code_index(base: str) -> None:
    print("\n[4] 代码索引准确性")
    index = codeindex.build_index()
    status, body = fetch(base, "/codeindex")
    text = body.decode("utf-8", "replace")

    if str(index["file_count"]) in text and str(index["function_count"]) in text:
        ok("代码索引页数字与重新扫描一致",
           f"{index['file_count']} 文件 / {index['function_count']} 函数")
    else:
        bad("代码索引页数字与重新扫描一致", "页面数字与实时扫描不符")

    # 抽取几个真实函数，逐个打开源码页确认锚点存在。
    samples = []
    for info in index["files"]:
        if info["path"].startswith("scripts/") and info["functions"]:
            samples.extend((info["path"], f) for f in info["functions"][:1])
        if len(samples) >= 5:
            break
    mismatches = []
    for path, func in samples:
        status, body = fetch(base, "/code/" + urllib.request.quote(path))
        text = body.decode("utf-8", "replace")
        if status != 200 or f'id="L{func["line"]}"' not in text or func["name"] not in text:
            mismatches.append(f"{path}:{func['line']} {func['name']}")
    if mismatches:
        bad("抽样函数在源码页可定位", "失败：" + "、".join(mismatches))
    else:
        ok("抽样函数在源码页可定位", f"{len(samples)} 个函数逐个打开，行号锚点与函数名都在")

    status, body = fetch(base, "/funcindex?q=spawn_enemy")
    text = body.decode("utf-8", "replace")
    if "spawn_enemy" in text and "静态" in text:
        ok("函数索引可搜索且标注了静态匹配口径", "查 spawn_enemy 有结果并提示口径")
    else:
        bad("函数索引可搜索且标注了静态匹配口径", "未找到结果或未标注口径")


def check_utf8(base: str) -> None:
    print("\n[5] 中文显示")
    status, body = fetch(base, "/")
    try:
        text = body.decode("utf-8")
        encoding_ok = True
    except UnicodeDecodeError:
        encoding_ok = False
        text = ""
    if encoding_ok and "余烬守夜人" in text:
        ok("首页 UTF-8 解码正常且中文正确", "找到「余烬守夜人」")
    else:
        bad("首页 UTF-8 解码正常且中文正确", "解码失败或未找到中文")

    status, body = fetch(base, "/doc/" + urllib.request.quote("docs/design/纵深玩法.md"))
    text = body.decode("utf-8", "replace")
    if "纵深玩法" in text and "charset=utf-8" not in text[:200].lower():
        pass
    if "纵深玩法" in text:
        ok("中文文档路径（含中文文件名）可访问", "docs/design/纵深玩法.md 正常渲染")
    else:
        bad("中文文档路径（含中文文件名）可访问", "渲染结果异常")

    # 表格是中文文档的主要排版形式，检查是否真的渲染成了 table 而不是竖线文本。
    if "<table" in text:
        ok("Markdown 表格渲染为 HTML 表格", "找到 <table>")
    else:
        warn("Markdown 表格渲染为 HTML 表格", "该文档没有表格，未能验证")


def check_interaction(base: str) -> None:
    print("\n[6] 交互数据实际提交、刷新与持久化")

    # 无 CSRF 头必须被拒。
    request = urllib.request.Request(
        base.rstrip("/") + "/api/ideas", method="POST",
        data=b'{"title":"x","body":"y"}',
        headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            code = response.status
    except urllib.error.HTTPError as error:
        code = error.code
    except Exception:  # noqa: BLE001
        code = 0
    if code == 403:
        ok("缺 X-Emberwatch 头的写入被拒绝", "HTTP 403")
    else:
        bad("缺 X-Emberwatch 头的写入被拒绝", f"实际 HTTP {code}（期望 403）")

    probe = "验收探针-" + config.now_iso()
    status, created = post(base, "/api/ideas", {
        "title": probe, "body": "check_docsite.py 写入，检查结束会删除。",
        "page": "docs/README.md", "tags": "验收",
    })
    if status != 201:
        bad("提交新设想", f"HTTP {status} {created}")
        return
    record_id = created["record"]["id"]
    ok("提交新设想", f"{record_id} 已创建")

    # 刷新（重新拉取列表）后仍在。
    status, body = fetch(base, "/api/ideas")
    listed = json.loads(body.decode("utf-8"))["records"]
    if any(r["id"] == record_id for r in listed):
        ok("重新拉取后记录仍在", f"列表里有 {len(listed)} 条，含 {record_id}")
    else:
        bad("重新拉取后记录仍在", "列表里找不到刚提交的记录")

    # 落盘文件里真的写了。
    disk = config.DATA_DIR / "ideas.json"
    if disk.exists() and record_id in disk.read_text(encoding="utf-8"):
        ok("数据已落盘到 var/docsite/data/", str(disk.relative_to(config.ROOT)))
    else:
        bad("数据已落盘到 var/docsite/data/", "落盘文件里找不到该记录")

    # 收件箱页面上能看见。
    status, body = fetch(base, "/inbox")
    if probe in body.decode("utf-8", "replace"):
        ok("收件箱页面显示该记录", "在 /inbox 找到探针标题")
    else:
        bad("收件箱页面显示该记录", "在 /inbox 找不到探针标题")

    # 导出包含它。
    status, body = fetch(base, "/api/export")
    if probe in body.decode("utf-8", "replace"):
        ok("导出包含该记录", "/api/export 输出里有探针")
    else:
        bad("导出包含该记录", "/api/export 输出里没有探针")

    # 转义：写一条带标签的，确认页面上是转义实体而非可执行标签。
    status, created = post(base, "/api/ideas", {
        "title": "<script>alert(1)</script>", "body": "<img src=x onerror=alert(2)>"})
    xss_id = created.get("record", {}).get("id", "")
    status, body = fetch(base, "/inbox")
    text = body.decode("utf-8", "replace")
    if "<script>alert(1)</script>" not in text and "&lt;script&gt;alert(1)&lt;/script&gt;" in text:
        ok("HTML 输入被转义", "页面上是 &lt;script&gt; 实体")
    else:
        bad("HTML 输入被转义", "页面上出现了未转义的标签")

    # 待决策必须真的能选：页面要给出可选按钮，选定后要落进"已确认"。
    status, body = fetch(base, "/decisions")
    text = body.decode("utf-8", "replace")
    choose_buttons = len(re.findall(r'data-choose="', text))
    _, records_body = fetch(base, "/api/decisions")
    existing = json.loads(records_body.decode("utf-8"))["records"]
    open_choices = [r for r in existing if r.get("status", "open") == "open"]
    if not open_choices and choose_buttons == 0:
        ok("空待决策集合正常显示", "没有未决事项时不伪造选择；下方新建探针继续验证按钮")
    elif choose_buttons >= 2:
        ok("待决策页给出可选方案按钮", f"找到 {choose_buttons} 个「选它」按钮")
    else:
        bad("待决策页给出可选方案按钮",
            f"只找到 {choose_buttons} 个（期望 ≥2）—— 没有它，决策条目只能看不能定")

    status, created = post(base, "/api/decisions", {
        "question": "验收探针：这条应能被选定",
        "options": [{"key": "a", "label": "方案A"}, {"key": "b", "label": "方案B", "recommended": True}],
    })
    dec_id = created.get("record", {}).get("id", "")
    if dec_id:
        status, listed = fetch(base, "/decisions")
        page_text = listed.decode("utf-8", "replace")
        if len(re.findall(r'data-choose="'+re.escape(dec_id)+r'"', page_text)) >= 2:
            ok("新建的待决策立刻可被选定", f"{dec_id} 出现在待决策页且带选择按钮")
        else:
            bad("新建的待决策立刻可被选定", f"{dec_id} 没有选择按钮")

        choice = patch(base, f"/api/decisions/{dec_id}",
                       {"status": "decided", "chosen": "b", "rationale": "验收探针"})
        if choice.get("record", {}).get("chosen") == "b":
            ok("选定方案被记录", "chosen=b 已落盘")
        else:
            bad("选定方案被记录", f"返回 {choice}")

        status, listed = fetch(base, "/decisions")
        page_text = listed.decode("utf-8", "replace")
        if "已确认的项目决策" in page_text and "opt-chosen" in page_text:
            ok("选定后移入「已确认的项目决策」", "页面出现已确认分区与选中高亮")
        else:
            bad("选定后移入「已确认的项目决策」", "未出现已确认分区或选中高亮")
        delete(base, f"/api/decisions/{dec_id}")

    # 清理探针。
    for rid in (record_id, xss_id):
        if rid:
            delete(base, f"/api/ideas/{rid}")
    status, body = fetch(base, "/api/ideas")
    listed = json.loads(body.decode("utf-8"))["records"]
    if not any(r["id"] in {record_id, xss_id} for r in listed):
        ok("探针已清理", "两条测试记录都已删除")
    else:
        warn("探针已清理", "仍有残留，请手动在收件箱删除")


def check_security(base: str) -> None:
    print("\n[7] 安全")
    for path, name in (("/raw/../../etc/passwd", "路径穿越 ../"),
                       ("/raw/.claude/settings.json", "个人配置目录"),
                       ("/raw/var/docsite/data/ideas.json", "交互数据原始文件")):
        status, _ = fetch(base, urllib.request.quote(path, safe="/."))
        if status == 404:
            ok(f"拒绝访问{name}", "HTTP 404")
        else:
            bad(f"拒绝访问{name}", f"实际 HTTP {status}（期望 404）")

    # DNS rebinding：Host 头不是回环地址时必须拒绝，否则跨站可以绕过 X-Emberwatch。
    parsed = urllib.parse.urlsplit(base)
    for fake_host, label in ((f"evil.example.com:{parsed.port}", "伪造 Host 的读取"),
                             (f"evil.example.com:{parsed.port}", "伪造 Host 的写入")):
        try:
            connection = http.client.HTTPConnection(parsed.hostname, parsed.port or 80, timeout=20)
            if label.endswith("读取"):
                connection.request("GET", "/api/export", headers={"Host": fake_host})
            else:
                connection.request(
                    "POST", "/api/ideas",
                    body=json.dumps({"title": "rebind", "body": "rebind"}).encode(),
                    headers={"Host": fake_host, "Content-Type": "application/json",
                             CSRF_HEADER: "1"},
                )
            response = connection.getresponse()
            code = response.status
            response.read()
            connection.close()
        except Exception as error:  # noqa: BLE001
            code = 0
            label += f"（请求失败 {error}）"
        if code == 403:
            ok(f"拒绝{label}（DNS rebinding 防护）", "HTTP 403")
        else:
            bad(f"拒绝{label}（DNS rebinding 防护）", f"实际 HTTP {code}（期望 403）")

    # 伪造 Origin 的写入同样必须拒绝。
    try:
        connection = http.client.HTTPConnection(parsed.hostname, parsed.port or 80, timeout=20)
        connection.request(
            "POST", "/api/ideas",
            body=json.dumps({"title": "origin", "body": "origin"}).encode(),
            headers={"Content-Type": "application/json", CSRF_HEADER: "1",
                     "Origin": "http://evil.example.com"},
        )
        response = connection.getresponse()
        origin_code = response.status
        response.read()
        connection.close()
    except Exception:  # noqa: BLE001
        origin_code = 0
    if origin_code == 403:
        ok("拒绝伪造 Origin 的写入", "HTTP 403")
    else:
        bad("拒绝伪造 Origin 的写入", f"实际 HTTP {origin_code}（期望 403）")

    # 直接看响应头。
    try:
        with urllib.request.urlopen(base.rstrip("/") + "/", timeout=20) as response:
            headers = dict(response.headers)
    except Exception as error:  # noqa: BLE001
        bad("安全响应头", f"请求失败：{error}")
        return
    csp = headers.get("Content-Security-Policy", "")
    if "default-src 'self'" in csp and "'unsafe-eval'" not in csp:
        ok("返回 CSP 响应头", "default-src 'self'，未放开 unsafe-eval")
    else:
        bad("返回 CSP 响应头", f"CSP={csp or '（缺失）'}")
    if headers.get("X-Content-Type-Options") == "nosniff":
        ok("返回 nosniff 响应头", "X-Content-Type-Options: nosniff")
    else:
        bad("返回 nosniff 响应头", "缺失")


def main() -> int:
    parser = argparse.ArgumentParser(description="文档站端到端验收检查")
    parser.add_argument("--base", default="http://127.0.0.1:8765")
    args = parser.parse_args()
    base = args.base

    status, _ = fetch(base, "/")
    if status != 200:
        print(f"无法连接 {base}（HTTP {status}）。请先运行：python3 tools/serve_docs.py --no-browser")
        return 2

    print(f"目标：{base}")
    check_nav(base)
    check_markdown_links()
    check_search(base)
    check_code_index(base)
    check_utf8(base)
    check_interaction(base)
    check_security(base)

    print(f"\n{'=' * 62}")
    print(f"通过 {len(PASS)} 项 ｜ 失败 {len(FAIL)} 项 ｜ 提示 {len(WARN)} 项")
    if FAIL:
        print("\n未通过：")
        for item in FAIL:
            print(f"  · {item}")
        return 1
    if WARN:
        print("\n提示：")
        for item in WARN:
            print(f"  · {item}")
    print("\n全部检查通过。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
