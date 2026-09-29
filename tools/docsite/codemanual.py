"""从代码索引生成中文代码手册。

原则（对应任务书第 2 条「必须从当前代码生成或逐项核对，不得臆造」）：
  · 只写索引里真实存在的字段。源码没写注释的函数，用途一栏写「源码未写注释」，
    而不是替它编一句。
  · 调用方一律标注「静态文本匹配」，因为无法区分同名不同接收者
    （创意与迭代.md 的 D18 记录过 grep 方法名两次得出错误结论）。
  · 每一条都带 文件:行号，可回到源码核对。
  · 手册正文顶部写明生成时间与 git HEAD，便于判断是否过期。
"""

from __future__ import annotations

import json
import re
import subprocess
from pathlib import Path

from . import codeindex, config

# 手册分卷：每卷覆盖一批文件，并写一段经核对的系统说明。
VOLUMES: list[dict] = [
    {
        "file": "docs/code/scripts-main.md",
        "title": "代码手册 · 卷 1：主控制器 main.gd",
        "match": lambda p: p == "scripts/main.gd",
        "intro": (
            "`scripts/main.gd` 是**主协调器**，不是游戏逻辑本身。文件头注释写明它的边界：\n\n"
            "> 主协调器：生命周期、状态流转、系统连接。不实现具体敌人攻击或绘图。\n\n"
            "因此这一卷里绝大多数函数是**编排类**函数：读别的系统的状态、按顺序调用它们、"
            "或把状态翻译成界面。真正的算法在 `scripts/systems/` 与 `scripts/actors/` 里。\n\n"
            "`_ready()`（第 184 行起）按固定顺序装配全部系统，`simulate(dt)`（第 1582 行起）"
            "是唯一的玩法推进点；两者合起来约 200 行，是本文件最需要先读的部分。"
        ),
    },
    {
        "file": "docs/code/scripts-systems.md",
        "title": "代码手册 · 卷 2：系统层 scripts/systems/",
        "match": lambda p: p.startswith("scripts/systems/"),
        "intro": (
            "系统层承载真正的玩法算法。多数系统 `extends RefCounted`——它们不是场景节点，"
            "由主控制器创建并持有，只提供纯逻辑接口。\n\n"
            "少数几个是 `Node2D`：`arena_view`（场地绘制）、`beacon`（灯芯）、`lamp`（次灯）、"
            "`oath_bell`（誓言钟）、`altar`（祭坛）、`ground_light`（受光层）、`effects_system`。"
            "**这些场地对象都不是 `ActorBase`**，主控制器遍历 `actors` 子节点时必须做类型判断——"
            "AGENTS.md 记录过因属性探测导致每帧报错的事故。"
        ),
    },
    {
        "file": "docs/code/scripts-ui.md",
        "title": "代码手册 · 卷 3：界面层 scripts/ui/",
        "match": lambda p: p.startswith("scripts/ui/"),
        "intro": (
            "界面层全部是 `Control` 或 `CanvasLayer` 子类，由 `game_ui.gd` 统一编排。"
            "`game_ui.setup()`（第 39 行起）按层级顺序挂载各子层，顺序即绘制顺序。\n\n"
            "一个例外：`character_sheet.gd` 虽然放在 `ui/` 目录，却 `extends RefCounted`，"
            "是纯数据计算（状态表与升级增量预览），不是节点。"
        ),
    },
    {
        "file": "docs/code/scripts-actors.md",
        "title": "代码手册 · 卷 4：角色与敌人 scripts/actors/",
        "match": lambda p: p.startswith("scripts/actors/"),
        "intro": (
            "继承链只有一条主干，且全项目**没有任何 `class_name`**——类型引用一律靠 "
            "`preload()` 加字符串 `extends`，因此编辑器无法提供跨文件类型检查。\n\n"
            "```\n"
            "Node2D\n"
            "└── ActorBase            scripts/actors/actor_base.gd\n"
            "    ├── Player\n"
            "    ├── Ally\n"
            "    └── EnemyBase        scripts/actors/enemies/enemy_base.gd\n"
            "        ├── Chaser / Charger / Brute / Bomber\n"
            "        ├── Summoner / Sentinel / Boss\n"
            "        └── Caster\n"
            "            └── Archer   ← 全项目唯一的三层玩法继承链\n"
            "```\n\n"
            "`ActorBase` 负责公共生命与视觉，`Player` 负责输入与技能，`EnemyBase` 负责公共敌人机制；"
            "具体攻击由子类覆写 `tick()` 实现。"
        ),
    },
]


def _git_head() -> tuple[str, bool]:
    """取当前 HEAD 与是否干净，用于标注手册对应的代码状态。"""
    try:
        head = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=config.ROOT,
                              capture_output=True, text=True, timeout=10).stdout.strip()
        dirty = bool(subprocess.run(["git", "status", "--porcelain"], cwd=config.ROOT,
                                    capture_output=True, text=True, timeout=20).stdout.strip())
        return head or "未知", dirty
    except (OSError, subprocess.SubprocessError):
        return "未知", False


def _test_map() -> dict[str, list[str]]:
    """函数名 -> 引用了它的测试文件。用于"相关测试"一栏。"""
    mapping: dict[str, list[str]] = {}
    tests_dir = config.ROOT / "tests"
    if not tests_dir.is_dir():
        return mapping
    for path in sorted(tests_dir.glob("*.gd")):
        try:
            text = path.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        for name in set(re.findall(r"\b([a-z_][a-z0-9_]{2,})\s*\(", text)):
            mapping.setdefault(name, []).append(path.name)
    return mapping


def _reads_data(path: Path) -> list[str]:
    """这个脚本读了哪些 data/*.json（机械 grep，含间接路径）。"""
    try:
        text = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return []
    found = set(re.findall(r'data/([a-z_]+\.json)', text))
    return sorted(found)


def _deps(path: Path) -> list[str]:
    """preload/load 引用的其它脚本，作为依赖列表。"""
    try:
        text = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return []
    deps = set(re.findall(r'(?:preload|load)\("res://(scripts/[^"]+\.gd)"\)', text))
    return sorted(deps)


def _param_text(params: list[dict]) -> str:
    if not params:
        return "无"
    parts = []
    for param in params:
        text = f'`{param["name"]}`'
        if param["type"] and param["type"] != "未标注":
            text += f'：{param["type"]}'
        if param["default"]:
            text += f'（默认 `{param["default"]}`）'
        parts.append(text)
    return "、".join(parts)


def _render_function(info: dict, path: Path, tests: dict[str, list[str]]) -> str:
    name = info["name"]
    line = info["line"]
    kind = "静态函数" if info.get("is_static") else "成员函数"
    if info.get("owner_class"):
        kind += f"（内部类 `{info['owner_class']}`）"

    purpose = info.get("doc") or "**源码未写注释**，用途需读函数体；本手册不代为推断。"
    purpose = purpose.replace("\n", " ")

    returns = info.get("return_type") or "未标注"
    return_lines = [r for r in info.get("early_returns", [])]
    if return_lines:
        samples = "；".join(f'第 {r["line"]} 行 `{r["text"]}`' for r in return_lines[:4])
        if len(return_lines) > 4:
            samples += f' 等 {len(return_lines)} 处'
        return_note = f"函数体有 {len(return_lines)} 处 `return`：{samples}"
    else:
        return_note = "函数体没有 `return`；" + (
            "有分支但全部汇合到末尾" if info["branches"] else "无分支")

    callers = info.get("callers_static", [])
    if callers:
        shown = "、".join(f'`{c["function"]}`（{c["file"]}:{c["line"]}）' for c in callers[:5])
        if len(callers) > 5:
            shown += f' 等 {len(callers)} 处'
    else:
        shown = "静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）"

    timing = info.get("timing") or ""
    if not timing:
        if name.startswith("_"):
            timing = "下划线开头但不在已知引擎回调表中，需人工确认调用时机。"
        else:
            timing = "由调用方决定；见上方调用方列表。"

    callees = info.get("calls", [])
    callee_text = "、".join(f"`{c}`" for c in callees[:10]) or "未识别到对其它函数的调用"
    if len(callees) > 10:
        callee_text += f' 等 {len(callees)} 个'

    writes = info.get("member_writes", [])
    write_text = "、".join(f"`{w}`" for w in writes) or "未识别到对本文件成员变量的写入"

    test_files = tests.get(name, [])
    test_text = "、".join(f"`tests/{t}`" for t in sorted(set(test_files))[:4]) or "静态匹配未找到引用该函数的测试"

    rel = path.relative_to(config.ROOT).as_posix()
    return f"""#### `{name}`

- **位置**：`{rel}:{line}`（{kind}，函数体 {info["body_lines"]} 行）
- **用途**：{purpose}
- **参数**：{_param_text(info["params"])}
- **返回值**：声明为 `{returns}`；{return_note}
- **调用时机**：{timing}
- **静态调用方**：{shown}
- **关键算法/控制流**：{info["branches"]} 个分支判断；调用 {callee_text}
- **状态变化**：{write_text}
- **边界条件**：{'提前返回处即边界条件，见上方 return 列表' if return_lines else '函数体无提前返回；' + ('分支判断见「关键算法/控制流」' if info["branches"] else '无分支，线性执行')}
- **相关测试**：{test_text}
"""


def _render_file(info: dict, tests: dict[str, list[str]]) -> str:
    path = config.ROOT / info["path"]
    data_files = _reads_data(path)
    deps = _deps(path)

    parts = [f"## `{info['path']}`\n"]
    parts.append(
        f"**系统归属**：{info.get('system') or '其他'} ｜ **行数**：{info['lines']} ｜ "
        f"**函数**：{len(info['functions'])}\n"
    )
    parts.append(f"**继承**：`{info.get('extends') or '（无 extends，顶层脚本）'}`"
                 f" ｜ **class_name**：`{info.get('class_name') or '（无）'}`\n")
    if info.get("header"):
        parts.append(f"**职责（源码文件头注释）**：\n\n> {info['header'].replace(chr(10), chr(10) + '> ')}\n")
    else:
        parts.append("**职责**：源码文件头未写注释。\n")
    parts.append(f"**读取的数据文件**：{'、'.join(f'`data/{d}`' for d in data_files) or '无直接读取'}\n")
    parts.append(f"**依赖的脚本**：{'、'.join(f'`{d}`' for d in deps) or '无 preload 依赖'}\n")

    if info["signals"]:
        signals = "、".join(f'`{s["name"]}`（第 {s["line"]} 行）' for s in info["signals"])
        parts.append(f"**声明的信号**：{signals}\n")

    parts.append("\n### 函数清单\n")
    for func in info["functions"]:
        parts.append(_render_function(func, path, tests))
    return "\n".join(parts)


def _volume_header(title: str, intro: str, head: str, dirty: bool) -> str:
    dirty_note = "**有未提交改动**，本手册反映的是工作树内容。" if dirty else "工作树干净。"
    return f"""# {title}

> **自动生成，请勿手改。** 由 `python3 -m tools.docsite.codemanual` 从当前源码提取。
> 生成时间：{config.now_iso()} ｜ 代码版本：`{head}`（{dirty_note}）
>
> 重新生成：`python3 tools/serve_docs.py --build`

{intro}

## 怎么读这一卷

每个函数固定给出十项：位置、用途、参数、返回值、调用时机、静态调用方、
关键算法与控制流、状态变化、边界条件、相关测试。其中：

- **用途**取自源码中紧邻函数定义的注释块。**源码没写注释的，这里如实写"源码未写注释"**，
  不代为编造。
- **静态调用方**来自全仓库文本匹配，**无法区分同名不同接收者的函数**。
  这是已知的度量缺陷（项目自己的 D-18 记录过同类错误），因此调用关系**必须点进源码确认**。
- **状态变化**只列出"写入了哪些本文件成员变量"，不声称写入了什么值。

---

"""


def generate() -> list[Path]:
    index = codeindex.build_index()
    tests = _test_map()
    head, dirty = _git_head()
    written: list[Path] = []

    for volume in VOLUMES:
        matched = [f for f in index["files"] if volume["match"](f["path"])]
        matched.sort(key=lambda f: f["path"])
        body = [_volume_header(volume["title"], volume["intro"], head, dirty)]
        body.append(f"本卷覆盖 **{len(matched)}** 个文件、"
                    f"**{sum(len(m['functions']) for m in matched)}** 个函数。\n\n---\n\n")
        for info in matched:
            body.append(_render_file(info, tests))
            body.append("\n---\n\n")
        target = config.ROOT / volume["file"]
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text("".join(body), encoding="utf-8")
        written.append(target)

    written.append(_write_tests_and_tools(index, tests, head, dirty))
    written.append(_write_readme(index, head, dirty))
    written.append(_write_function_index(index, head, dirty))
    return written


def _summary_table(files: list[dict]) -> str:
    rows = [
        "| 文件 | 行数 | 函数 | 继承 | 系统 |",
        "| --- | ---: | ---: | --- | --- |",
    ]
    for info in sorted(files, key=lambda f: f["path"]):
        rows.append(
            f'| `{info["path"]}` | {info["lines"]} | {len(info["functions"])} | '
            f'`{info.get("extends") or "—"}` | {info.get("system") or "—"} |'
        )
    return "\n".join(rows)


def _write_tests_and_tools(index: dict, tests: dict, head: str, dirty: bool) -> Path:
    test_files = [f for f in index["files"] if f["path"].startswith("tests/")]
    tool_files = [f for f in index["files"] if f["path"].startswith("tools/")]

    body = [_volume_header(
        "代码手册 · 卷 5：测试与工具",
        "测试与工具不是玩法代码，但决定了「改动是否被验证」。这一卷只给清单与函数表，"
        "不逐个展开——它们的用途由文件名与断言对象即可判断。",
        head, dirty)]

    body.append("## 测试套件 `tests/`\n\n")
    body.append(f"共 {len(test_files)} 个文件、{sum(len(f['functions']) for f in test_files)} 个函数。\n\n")
    body.append("运行方式（隔离沙盒，绝不写真实存档）：\n\n")
    body.append("```bash\npython3 tools/test_isolated.py                     # 全部默认套件\n"
                "python3 tools/test_isolated.py --suites smoke,field  # 指定套件\n"
                "```\n\n")
    body.append(_summary_table(test_files))
    body.append("\n\n## 工具 `tools/`\n\n")
    body.append(f"共 {len(tool_files)} 个文件、{sum(len(f['functions']) for f in tool_files)} 个函数。"
                "（`tools/docsite/` 是本地文档站自身，`tools/serve_docs.py` 是启动器。）\n\n")
    body.append(_summary_table(tool_files))
    body.append("\n")

    target = config.ROOT / "docs/code/tests-and-tools.md"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text("".join(body), encoding="utf-8")
    return target


def _write_function_index(index: dict, head: str, dirty: bool) -> Path:
    """按文件列出全部函数的一行式索引，便于快速跳转。"""
    parts = [f"""# 函数索引（从当前源码生成）

> **自动生成，请勿手改。** 生成时间：{config.now_iso()} ｜ 代码版本：`{head}`。
> 共 **{index['file_count']}** 个文件、**{index['function_count']}** 个函数。
>
> 这是**行号级**索引；带完整说明的版本见同目录其余各卷。
> 网页端可在「函数索引」页按名称搜索：`python3 tools/serve_docs.py` 后打开 `/funcindex`。

"""]

    grouped: dict[str, list[dict]] = {}
    for info in index["files"]:
        group = info["path"].split("/")[0]
        if info["path"].count("/") >= 1 and group in {"scripts", "tests", "tools"}:
            parts_of = info["path"].split("/")
            group = "/".join(parts_of[:2]) if len(parts_of) > 2 else parts_of[0]
        grouped.setdefault(group, []).append(info)

    for group in sorted(grouped):
        files = sorted(grouped[group], key=lambda f: f["path"])
        total = sum(len(f["functions"]) for f in files)
        parts.append(f"\n## {group}/ — {len(files)} 个文件、{total} 个函数\n")
        for info in files:
            parts.append(f"\n### `{info['path']}`（{info['lines']} 行，{len(info['functions'])} 个函数）\n\n")
            parts.append("| 函数 | 行 | 形参 | 返回 | 分支 |\n| --- | ---: | --- | --- | ---: |\n")
            for func in info["functions"]:
                params = ", ".join(
                    f'{p["name"]}: {p["type"]}' if p["type"] != "未标注" else p["name"]
                    for p in func["params"]
                ) or "—"
                params = params.replace("|", "\\|")
                parts.append(f'| `{func["name"]}` | {func["line"]} | `{params}` | '
                             f'`{func["return_type"] or "—"}` | {func["branches"]} |\n')

    target = config.ROOT / "docs/code/函数索引/README.md"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text("".join(parts), encoding="utf-8")
    return target


def _write_readme(index: dict, head: str, dirty: bool) -> Path:
    script_files = [f for f in index["files"] if f["path"].startswith("scripts/")]
    total_scripts = sum(len(f["functions"]) for f in script_files)

    systems: dict[str, list[dict]] = {}
    for info in script_files:
        systems.setdefault(info.get("system") or "其他", []).append(info)

    rows = []
    for system, files in sorted(systems.items()):
        rows.append(f'| {system} | {len(files)} | {sum(len(f["functions"]) for f in files)} | '
                    f'{sum(f["lines"] for f in files)} |')

    body = f"""# 中文代码手册

> **自动生成，请勿手改。** 生成时间：{config.now_iso()} ｜ 代码版本：`{head}`
> （{'有未提交改动，反映工作树内容' if dirty else '工作树干净'}）。
>
> 重新生成：`python3 tools/serve_docs.py --build`

这套手册**从当前工作树的源码机械提取**，不是誊抄旧的文档。为什么不直接用手写索引：
`docs/learning/全函数索引/` 那套是 v0.6.0 期间手写的，卷首自述扫描自旧工作树
`97e44c0`、且当时 `scripts/main.gd` 正在被改动。实测已经漂移——手写索引称 `main.gd`
有 146 个函数，当前源码是 **150** 个。手写索引仍保留作历史记录，但**以本手册为准**。

## 规模

- `scripts/`：**{len(script_files)}** 个文件、**{total_scripts}** 个具名函数、
  {sum(f["lines"] for f in script_files)} 行。
- 全项目（含 `tests/`、`tools/`）：**{index["file_count"]}** 个文件、
  **{index["function_count"]}** 个函数。

| 系统 | 文件 | 函数 | 行数 |
| --- | ---: | ---: | ---: |
{chr(10).join(rows)}

## 分卷

| 卷 | 内容 | 入口 |
| --- | --- | --- |
| 1 | 主控制器 `main.gd` | [scripts-main.md](scripts-main.md) |
| 2 | 系统层 `scripts/systems/` | [scripts-systems.md](scripts-systems.md) |
| 3 | 界面层 `scripts/ui/` | [scripts-ui.md](scripts-ui.md) |
| 4 | 角色与敌人 `scripts/actors/` | [scripts-actors.md](scripts-actors.md) |
| 5 | 测试与工具 | [tests-and-tools.md](tests-and-tools.md) |
| — | 函数索引（按文件、行号级） | [函数索引/README.md](函数索引/README.md) |

## 每个函数的固定栏目

位置、用途、参数、返回值、调用时机、静态调用方、关键算法与控制流、状态变化、
边界条件、相关测试。

## 已知的度量边界（读之前请先知道）

1. **调用方是静态文本匹配**，无法区分同名不同接收者。项目自己在 D-18 记录过
   用 grep 方法名统计调用者、两次得出错误结论的事故。**调用关系必须点进源码确认。**
2. **用途一栏取自源码注释**。源码没写注释的，手册如实写「源码未写注释」，不代为推断。
3. **状态变化只列写入了哪些本文件成员变量**，不声称写入了什么值，也不声称是哪个对象的同名成员——
   变量类型在运行时才能确定。
4. **不覆盖 `lambda`**（写作 `func():` 的内联匿名函数，全项目 75 处），
   因为它们没有名字，无法作为索引入口。
5. 行号会随代码改动漂移；**函数名与调用关系不受影响**。判断手册是否过期，看顶部的代码版本。
"""
    target = config.ROOT / "docs/code/README.md"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(body, encoding="utf-8")
    return target


if __name__ == "__main__":
    for path in generate():
        print(f"已生成 {path.relative_to(config.ROOT)}（{path.stat().st_size} 字节）")
