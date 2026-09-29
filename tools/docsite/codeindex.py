"""从当前 GDScript 源码机械提取代码索引。

为什么要有它：任务书要求"内容必须从当前代码生成或逐项核对，不得臆造"。
已有的 docs/learning/全函数索引/ 是手写的，卷首自述扫描自旧工作树且当时文件正在被改动，
因此不能直接当事实。本模块只做**可复算**的提取——正则 + 缩进定界，
输出全部带 文件:行号，任何一条都能回到源码核对。

诚实边界（会写进生成的文档里）：
  · "调用方"是**全仓库文本匹配**，无法区分同名不同接收者的函数。
    这一点有前车之鉴：创意与迭代.md 的 D18 记录了 grep 方法名两次得出错误结论。
    因此调用方一律标注为"静态匹配，需人工确认"，不当作确证的调用关系。
  · 变量的运行时类型推不出来，因此"状态变化"只列**写入了哪些类成员变量**，
    不声称写入了什么值、也不声称是哪个对象的同名成员。
"""

from __future__ import annotations

import json
import re
from dataclasses import asdict, dataclass, field
from pathlib import Path

from . import config

# 命名函数定义；lambda 写作 func(...)，此处用 (?!\() 排除。
_RE_FUNC = re.compile(r"^(?P<indent>[ \t]*)(?P<static>static\s+)?func\s+(?P<name>[A-Za-z_]\w*)\s*\(")
_RE_LAMBDA = re.compile(r"^[ \t]*(?:static\s+)?func\s*\(")
_RE_CLASS = re.compile(r"^(?P<indent>[ \t]*)class\s+(?P<name>[A-Za-z_]\w*)\s*:")
_RE_EXTENDS = re.compile(r"^extends\s+(?P<base>[^\s#]+)", re.MULTILINE)
_RE_CLASSNAME = re.compile(r"^class_name\s+(?P<name>\w+)", re.MULTILINE)
_RE_SIGNAL = re.compile(r"^(?P<indent>[ \t]*)signal\s+(?P<name>\w+)")
_RE_CONST = re.compile(r"^(?P<indent>[ \t]*)const\s+(?P<name>\w+)")
_RE_VAR = re.compile(r"^(?P<indent>[ \t]*)(?:@\w+(?:\([^)]*\))?\s*)*(?:var|@export\w*\s+var)\s+(?P<name>\w+)")
_RE_SELF_CALL = re.compile(r"\b(?P<name>[A-Za-z_]\w*)\s*\(")
_RE_EMIT = re.compile(r"\bemit_signal\s*\(\s*[\"'](?P<name>\w+)[\"']|\.(?P<name2>\w+)\.emit\s*\(")
_RE_CONNECT = re.compile(r"\.connect\s*\(\s*(?:self\.)?(?P<name>\w+)|Callable\s*\(\s*self\s*,\s*[\"'](?P<name2>\w+)[\"']")
_RE_MEMBER_WRITE = re.compile(r"(?<![\w.])(?:self\.)?(?P<name>[A-Za-z_]\w*)\s*(?:=(?!=)|\+=|-=|\*=|/=)")

# Godot 生命周期回调 -> 调用时机说明。只列确定会被引擎调用的。
LIFECYCLE: dict[str, str] = {
    "_ready": "节点进入场景树后由引擎调用一次",
    "_enter_tree": "节点进入场景树时由引擎调用",
    "_exit_tree": "节点离开场景树时由引擎调用",
    "_process": "每个渲染帧由引擎调用（delta 为秒）",
    "_physics_process": "每个物理帧由引擎调用（固定步长，delta 为秒）",
    "_input": "有输入事件时由引擎调用",
    "_unhandled_input": "输入事件未被界面消费时由引擎调用",
    "_unhandled_key_input": "按键事件未被消费时由引擎调用",
    "_draw": "节点需要重绘时由引擎调用（仅 CanvasItem）",
    "_notification": "收到引擎通知时调用",
    "_init": "对象构造时调用",
    "_to_string": "被转换为字符串时调用",
}

# 目录 -> 系统归属，用于代码手册的分章。
SYSTEM_OF_DIR: dict[str, str] = {
    "scripts": "主控制器",
    "scripts/actors": "角色与敌人",
    "scripts/actors/enemies": "角色与敌人",
    "scripts/systems": "系统层",
    "scripts/ui": "界面层",
}


@dataclass
class FunctionInfo:
    name: str
    line: int
    end_line: int
    params: list[dict] = field(default_factory=list)
    return_type: str = ""
    is_static: bool = False
    owner_class: str = ""
    doc: str = ""
    body_lines: int = 0
    branches: int = 0
    max_depth: int = 0
    early_returns: list[dict] = field(default_factory=list)
    calls: list[str] = field(default_factory=list)
    emits: list[str] = field(default_factory=list)
    member_writes: list[str] = field(default_factory=list)
    timing: str = ""


@dataclass
class FileInfo:
    path: str
    system: str
    lines: int
    extends: str = ""
    class_name: str = ""
    header: str = ""
    functions: list[FunctionInfo] = field(default_factory=list)
    signals: list[dict] = field(default_factory=list)
    constants: list[str] = field(default_factory=list)
    members: list[str] = field(default_factory=list)


def _leading_comment(lines: list[str], index: int) -> str:
    """取定义行上方紧邻的注释块，作为该函数的说明。"""
    collected: list[str] = []
    cursor = index - 1
    while cursor >= 0:
        stripped = lines[cursor].strip()
        if stripped.startswith("#"):
            collected.append(stripped.lstrip("#").strip())
            cursor -= 1
            continue
        if not stripped:
            break
        break
    return "\n".join(reversed(collected)).strip()


def _parse_params(raw: str) -> list[dict]:
    """解析形参表，保留名字、类型与默认值。默认值里可能含逗号，故按括号深度切分。"""
    params: list[dict] = []
    depth = 0
    current = ""
    for char in raw:
        if char in "([{":
            depth += 1
        elif char in ")]}":
            depth -= 1
        if char == "," and depth == 0:
            params.append(current)
            current = ""
        else:
            current += char
    if current.strip():
        params.append(current)

    parsed: list[dict] = []
    for item in params:
        text = item.strip()
        if not text:
            continue
        default = ""
        if "=" in text:
            text, _, default = text.partition("=")
            default = default.strip()
        text = text.strip()
        name, _, annotation = text.partition(":")
        parsed.append({
            "name": name.strip(),
            "type": annotation.strip() or "未标注",
            "default": default,
        })
    return parsed


def _extract_signature(lines: list[str], start: int) -> tuple[str, int]:
    """把跨行的函数签名拼成一行，返回（签名文本，签名结束行号）。"""
    buffer = lines[start]
    cursor = start
    depth = buffer.count("(") - buffer.count(")")
    while depth > 0 and cursor + 1 < len(lines):
        cursor += 1
        buffer += " " + lines[cursor].strip()
        depth += lines[cursor].count("(") - lines[cursor].count(")")
    return buffer, cursor


def parse_file(path: Path) -> FileInfo:
    source = path.read_text(encoding="utf-8")
    lines = source.splitlines()
    rel = path.relative_to(config.ROOT).as_posix()
    system = SYSTEM_OF_DIR.get(str(Path(rel).parent.as_posix()), "其他")

    info = FileInfo(path=rel, system=system, lines=len(lines))

    extends = _RE_EXTENDS.search(source)
    if extends:
        info.extends = extends.group("base").strip()
    classname = _RE_CLASSNAME.search(source)
    if classname:
        info.class_name = classname.group("name")

    # 文件头注释：第一个非空、非注释行之前的连续注释块。
    header: list[str] = []
    for line in lines:
        stripped = line.strip()
        if stripped.startswith("#"):
            header.append(stripped.lstrip("#").strip())
        elif stripped:
            break
    info.header = "\n".join(header).strip()

    class_stack: list[tuple[int, str]] = []
    index = 0
    while index < len(lines):
        line = lines[index]
        stripped = line.strip()

        class_match = _RE_CLASS.match(line)
        if class_match:
            depth = len(class_match.group("indent").replace("\t", "    "))
            while class_stack and class_stack[-1][0] >= depth:
                class_stack.pop()
            class_stack.append((depth, class_match.group("name")))

        if stripped.startswith("signal "):
            sig = _RE_SIGNAL.match(line)
            if sig:
                info.signals.append({"name": sig.group("name"), "line": index + 1})
        elif stripped.startswith("const "):
            const = _RE_CONST.match(line)
            if const:
                info.constants.append(const.group("name"))
        elif stripped.startswith("var ") or stripped.startswith("@export") or "var " in stripped[:40]:
            var = _RE_VAR.match(line)
            if var and not stripped.startswith("func "):
                info.members.append(var.group("name"))

        if _RE_LAMBDA.match(line) and not _RE_FUNC.match(line):
            index += 1
            continue

        func_match = _RE_FUNC.match(line)
        if not func_match:
            index += 1
            continue

        dedent = len(func_match.group("indent").replace("\t", "    "))
        while class_stack and class_stack[-1][0] >= dedent:
            class_stack.pop()

        signature, sig_end = _extract_signature(lines, index)
        # 形参文本位于第一个 ( 与其配对 ) 之间。
        open_paren = signature.index("(")
        depth = 0
        close_paren = len(signature) - 1
        for offset in range(open_paren, len(signature)):
            if signature[offset] == "(":
                depth += 1
            elif signature[offset] == ")":
                depth -= 1
                if depth == 0:
                    close_paren = offset
                    break
        params = _parse_params(signature[open_paren + 1:close_paren])
        ret = ""
        tail = signature[close_paren + 1:]
        arrow = tail.find("->")
        if arrow >= 0:
            ret = tail[arrow + 2:].split(":")[0].strip()

        # 函数体：缩进大于定义行的行，直到出现缩进不更大的非空行。
        body_start = sig_end + 1
        body_end = body_start
        cursor = body_start
        while cursor < len(lines):
            candidate = lines[cursor]
            if not candidate.strip():
                cursor += 1
                continue
            indentation = len(candidate) - len(candidate.lstrip(" \t"))
            if indentation <= dedent:
                break
            cursor += 1
        body_end = cursor
        body = lines[body_start:body_end]

        func = FunctionInfo(
            name=func_match.group("name"),
            line=index + 1,
            end_line=body_end,
            params=params,
            return_type=ret,
            is_static=bool(func_match.group("static")),
            owner_class=class_stack[-1][1] if class_stack else "",
            doc=_leading_comment(lines, index),
            body_lines=len([b for b in body if b.strip()]),
        )

        # 分支数与嵌套深度：统计控制流关键字，用于标记"超长/高复杂度"函数。
        indent_stack: list[int] = []
        for offset, raw in enumerate(body, start=body_start + 1):
            text = raw.strip()
            if not text or text.startswith("#"):
                continue
            indentation = len(raw) - len(raw.lstrip(" \t"))
            if re.match(r"^(if|elif|else|for|while|match)\b", text):
                func.branches += 1
                if text.startswith(("if ", "elif ", "for ", "while ", "match ")):
                    indent_stack.append(indentation)
            func.max_depth = max(func.max_depth, len(indent_stack))
            if re.match(r"^return\b", text):
                if not re.match(r"^return\s*(null|true|false|0|\"\")?\s*$", text) or text != "return":
                    func.early_returns.append({"line": offset, "text": text[:120]})
                else:
                    func.early_returns.append({"line": offset, "text": text[:120]})
            for match in _RE_EMIT.finditer(text):
                name = match.group("name") or match.group("name2")
                if name and name not in func.emits:
                    func.emits.append(name)
            for match in _RE_CONNECT.finditer(text):
                name = match.group("name") or match.group("name2")
                if name and name not in func.calls:
                    func.calls.append(name)
            for match in _RE_SELF_CALL.finditer(text):
                name = match.group("name")
                if name in {"if", "for", "while", "return", "match", "func", "print",
                            "range", "len", "str", "int", "float", "abs", "min", "max",
                            "not", "and", "or", "in", "is", "await", "assert", "preload",
                            "load", "emit_signal", "connect", "Callable", "self", "super"}:
                    continue
                if name != func.name and name not in func.calls:
                    func.calls.append(name)
            for match in _RE_MEMBER_WRITE.finditer(text):
                name = match.group("name")
                if name in info.members and name not in func.member_writes:
                    func.member_writes.append(name)

        # 分支嵌套栈按行处理完了；再按"最深一次"粗略记录（避免逐行弹栈的复杂度）。
        if func.name in LIFECYCLE:
            func.timing = LIFECYCLE[func.name]

        info.functions.append(func)
        index = max(body_end, index + 1)

    return info


def scan(extra_dirs: tuple[str, ...] = ("scripts", "tests", "tools")) -> list[FileInfo]:
    """扫描指定目录下的全部 .gd 文件。"""
    results: list[FileInfo] = []
    for directory in extra_dirs:
        base = config.ROOT / directory
        if not base.exists():
            continue
        for path in sorted(base.rglob("*.gd")):
            if ".godot" in path.parts:
                continue
            try:
                results.append(parse_file(path))
            except (OSError, UnicodeDecodeError):
                continue
    return results


def build_index() -> dict:
    """构建全项目代码索引，并把"谁调用了谁"的静态匹配结果一并算出来。"""
    files = scan()

    # 名字 -> 定义位置列表。同名函数（不同文件/不同内部类）都会列出来。
    definitions: dict[str, list[dict]] = {}
    for info in files:
        for func in info.functions:
            definitions.setdefault(func.name, []).append({"file": info.path, "line": func.line})

    payload = {
        "generated_at": config.now_iso(),
        "file_count": len(files),
        "function_count": sum(len(f.functions) for f in files),
        "files": [],
    }

    for info in files:
        entry = asdict(info)
        for func in entry["functions"]:
            # 调用方 = 全仓库文本匹配。同名不同接收者无法区分，故明确标注。
            callers = [
                {"file": other.path, "line": f.line, "function": f.name}
                for other in files
                for f in other.functions
                if func["name"] in f.calls
            ]
            func["callers_static"] = callers[:60]
            func["caller_note"] = "静态文本匹配，可能包含同名不同接收者；需人工确认"
            func["defined_in"] = definitions.get(func["name"], [])
        payload["files"].append(entry)

    return payload


def write_index() -> Path:
    config.VAR_DIR.mkdir(parents=True, exist_ok=True)
    target = config.CACHE_DIR
    target.mkdir(parents=True, exist_ok=True)
    path = target / "code-index.json"
    path.write_text(json.dumps(build_index(), ensure_ascii=False, indent=1), encoding="utf-8")
    return path


if __name__ == "__main__":
    written = write_index()
    data = json.loads(written.read_text(encoding="utf-8"))
    print(f"已生成 {written}")
    print(f"文件 {data['file_count']} 个，函数 {data['function_count']} 个")
