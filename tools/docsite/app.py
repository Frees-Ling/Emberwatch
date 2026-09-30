"""本地文档站的 HTTP 层。

安全约定（对应任务书第 6 条）：
  · 默认只绑定 127.0.0.1，不做端口转发、不监听 0.0.0.0。
  · 所有路径先 resolve 再断言仍在仓库内，杜绝 ../ 穿越。
  · 变更类请求必须带自定义头 X-Emberwatch；跨站表单发不出这个头，
    因此一个恶意网页无法在你本机偷偷写入数据（简单有效的 CSRF 防护）。
  · 请求体限长；所有用户输入经 store 消毒，所有输出经 html.escape。
  · 只读仓库内的 .md/.gd/.json/.txt 等文本，不读 user:// 存档，不碰 assets/ 原件。
"""

from __future__ import annotations

import html
import json
import mimetypes
import re
import socketserver
import threading
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from . import codeindex, config, nav, render, store

MAX_BODY = 256 * 1024          # 单个请求体上限
CSRF_HEADER = "X-Emberwatch"   # 变更类请求必须携带

_ROOT = config.ROOT

# 允许原样提供的文本后缀；其余（尤其是 PNG）只在 /raw/ 下按二进制提供。
_TEXT_SUFFIXES = {".md", ".gd", ".json", ".txt", ".cfg", ".py", ".tscn", ".godot",
                  ".svg", ".yml", ".yaml", ".toml", ".sh", ".css", ".js", ".html"}

# 绝不通过网页暴露的内容：本机存档、备份、密钥、个人配置，以及本站自己的交互数据。
# `var` 是文档站的落盘位置，/raw/ 必须挡住它——否则收件箱内容可以通过
# /raw/var/docsite/data/ideas.json 绕过页面直接读到。
_DENY_PARTS = {"debug-backup", "userdata-snapshots", ".godot", "builds", ".claude",
               "var", ".git", "node_modules"}
_DENY_SUFFIXES = {".cfg", ".key", ".pem", ".p12", ".original"}


# --------------------------------------------------------------------------- #
# 静态资源
# --------------------------------------------------------------------------- #

_STATIC_DIR = Path(__file__).resolve().parent / "static"


def _static(name: str) -> bytes:
    path = (_STATIC_DIR / name).resolve()
    if not path.is_relative_to(_STATIC_DIR) or not path.is_file():
        raise FileNotFoundError(name)
    return path.read_bytes()


# --------------------------------------------------------------------------- #
# GDScript 轻量高亮
# --------------------------------------------------------------------------- #

_GD_KEYWORDS = {
    "func", "var", "const", "signal", "extends", "class_name", "class", "enum",
    "if", "elif", "else", "for", "while", "match", "return", "break", "continue",
    "pass", "and", "or", "not", "in", "is", "as", "await", "static", "super",
    "self", "true", "false", "null", "void", "preload", "load", "assert", "breakpoint",
}

# 单趟分词：注释 / 字符串 / 数字 / 标识符。先分词再转义，避免二次替换把
# 已经生成的 <span> 再改一遍。
_GD_TOKEN = re.compile(
    r"(?P<comment>#[^\n]*)"
    r"|(?P<string>\"(?:\\.|[^\"\\])*\"|'(?:\\.|[^'\\])*')"
    r"|(?P<number>\b\d+(?:\.\d+)?\b)"
    r"|(?P<annotation>@\w+)"
    r"|(?P<ident>[A-Za-z_]\w*)"
)


def highlight_gd(line: str) -> str:
    out: list[str] = []
    pos = 0
    for match in _GD_TOKEN.finditer(line):
        out.append(html.escape(line[pos:match.start()]))
        kind = match.lastgroup
        text = match.group()
        if kind == "comment":
            out.append(f'<span class="c-cm">{html.escape(text)}</span>')
        elif kind == "string":
            out.append(f'<span class="c-st">{html.escape(text)}</span>')
        elif kind == "number":
            out.append(f'<span class="c-nu">{html.escape(text)}</span>')
        elif kind == "annotation":
            out.append(f'<span class="c-an">{html.escape(text)}</span>')
        elif text in _GD_KEYWORDS:
            out.append(f'<span class="c-kw">{html.escape(text)}</span>')
        elif line[match.end():match.end() + 1] == "(":
            out.append(f'<span class="c-fn">{html.escape(text)}</span>')
        else:
            out.append(html.escape(text))
        pos = match.end()
    out.append(html.escape(line[pos:]))
    return "".join(out)


# --------------------------------------------------------------------------- #
# 页面外壳
# --------------------------------------------------------------------------- #

_CHIP_KIND = "\n".join(
    f".chip-{k}{{--chip:{c}}}" for k, c in {
        "guide": "#4aa3a0", "design": "#c08a3e", "record": "#6b7f8c",
        "reference": "#7d6ea8", "generated": "#4a7fb5", "plan": "#b5654a",
        "research": "#5f8f5f",
    }.items()
)


def _counts() -> dict:
    """收件箱各集合的条数与待处理数，用于页头角标。"""
    result: dict[str, dict[str, int]] = {}
    for name in config.COLLECTIONS:
        records = store.list_records(name)
        pending = sum(1 for r in records if r.get("status") in {"new", "open"})
        result[name] = {"total": len(records), "pending": pending}
    return result


def release_info() -> dict:
    """每次请求从游戏更新元数据读取，不复制版本常量；历史文档保留原版本。"""
    try:
        value = json.loads((_ROOT / "data/release_notes.json").read_text(encoding="utf-8"))
        version = str(value["version"])
        title = str(value.get("title", ""))
    except (OSError, ValueError, KeyError, TypeError):
        return {"version": "版本未知", "title": "更新元数据不可读取", "development": ""}
    parts = version.lstrip("v").split(".")
    older = len(parts) == 3 and all(p.isdigit() for p in parts) and tuple(map(int, parts)) < (0, 8, 0)
    development = "v0.8.0（开发中，尚未发布）" if older and (_ROOT / "docs/plans/v0.8.0-完整实现清单.md").is_file() else ""
    return {"version": version, "title": title, "development": development}


def version_notice() -> str:
    info = release_info()
    development = f" ｜ 下一版：{html.escape(info['development'])}" if info["development"] else ""
    return (f'<div class="page-note version-notice">当前工程版本：<strong>{html.escape(info["version"])}</strong>'
            f'{development} ｜ v0.6.0标记的资料是历史基线；代码索引读取当前本地源码。</div>')


def _header(active: str = "") -> str:
    counts = _counts()
    pending = sum(c["pending"] for c in counts.values())
    badge = f'<span class="badge-dot">{pending}</span>' if pending else ""
    links = [
        ("start", "/", "首页"),
        ("inbox", "/inbox", f"收件箱{badge}"),
        ("codeindex", "/codeindex", "代码索引"),
        ("funcindex", "/funcindex", "函数索引"),
        ("decisions", "/decisions", "待决策"),
        ("search", "/search", "搜索"),
    ]
    items = "".join(
        f'<a class="{"on" if key == active else ""}" href="{href}">{label}</a>'
        for key, href, label in links
    )
    return (
        '<header class="top">'
        '<a class="brand" href="/">余烬守夜人 · 文档站</a>'
        f'<nav class="topnav">{items}</nav>'
        '<form class="quicksearch" action="/search" method="get">'
        '<input type="search" name="q" placeholder="全文搜索…" aria-label="全文搜索">'
        "</form>"
        "</header>" + version_notice()
    )


def _nav_sidebar() -> str:
    parts = ['<nav class="sidenav" aria-label="文档分类">']
    for category in nav.CATEGORIES:
        parts.append(
            f'<a class="nav-cat" href="/c/{category.key}">'
            f'<span class="nav-icon">{category.icon}</span>{html.escape(category.title)}</a>'
        )
    unregistered = nav.unregistered_docs()
    if unregistered:
        # 未登记的文档必须显式露出来，否则等于"看不见的文档"。
        parts.append(
            f'<a class="nav-cat nav-warn" href="/unregistered">'
            f'<span class="nav-icon">📄</span>未登记文档'
            f'<span class="badge-dot">{len(unregistered)}</span></a>'
        )
    parts.append('<a class="nav-cat" href="/inbox"><span class="nav-icon">📥</span>收件箱</a>')
    parts.append("</nav>")
    return "".join(parts)


def view_unregistered() -> bytes:
    """列出所有存在但没进导航的 Markdown，保证没有文档是"看不见的"。"""
    found = nav.unregistered_docs()
    registered_count = len(nav.all_paths())
    if found:
        rows = "".join(
            f'<li><a class="doc-title" href="/doc/{html.escape(p)}">{html.escape(Path(p).stem)}</a>'
            f'<div class="doc-path"><code>{html.escape(p)}</code></div></li>'
            for p in found
        )
        listing = f'<ul class="doclist">{rows}</ul>'
    else:
        listing = '<p class="muted">全部文档都已登记进导航。</p>'

    body = f"""
<h1>未登记文档</h1>
<p class="lead">仓库里存在、但还没有登记进分类导航的 Markdown。
列在这里是为了保证<strong>没有任何文档是看不见的</strong>——
如果某篇文档只存在于这个页面，说明它还没有归属，
应该由维护者加进 <code>tools/docsite/nav.py</code> 的对应分类。</p>
<p class="muted">已登记 <strong>{registered_count}</strong> 篇 ｜
未登记 <strong>{len(found)}</strong> 篇。</p>
{listing}
<p class="muted">登记方式：在 <code>tools/docsite/nav.py</code> 的对应 <code>Category</code> 里
加一条 <code>_e(标题, 路径, 说明, 种类, 状态, 版本)</code>，重启文档站即可。</p>
"""
    return page("未登记文档", body, "unregistered")


def page(title: str, body: str, active: str = "", extra_head: str = "") -> bytes:
    document = f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)} · 余烬守夜人文档站</title>
<link rel="stylesheet" href="/static/site.css">
<style>{_CHIP_KIND}</style>
{extra_head}
</head>
<body data-page="{html.escape(active)}">
{_header(active)}
<div class="shell">
{_nav_sidebar()}
<main class="content">{body}</main>
</div>
<div id="toast" class="toast" hidden></div>
<script src="/static/site.js" defer></script>
</body>
</html>"""
    return document.encode("utf-8")


# --------------------------------------------------------------------------- #
# 各页面
# --------------------------------------------------------------------------- #

def view_home() -> bytes:
    index = _load_code_index()
    counts = _counts()
    stats = [
        ("文档", str(sum(len(c.all_entries()) for c in nav.CATEGORIES)), "篇已登记"),
        ("代码", str(index.get("file_count", 0)), "个 .gd 文件"),
        ("函数", str(index.get("function_count", 0)), "个具名函数"),
        ("收件箱", str(sum(c["total"] for c in counts.values())), "条交互记录"),
    ]
    tiles = "".join(
        f'<div class="tile"><div class="tile-num">{html.escape(value)}</div>'
        f'<div class="tile-lbl">{html.escape(label)}</div>'
        f'<div class="tile-sub">{html.escape(sub)}</div></div>'
        for label, value, sub in stats
    )

    cards = "".join(
        f'<a class="card" href="/c/{c.key}">'
        f'<div class="card-icon">{c.icon}</div>'
        f'<div class="card-title">{html.escape(c.title)}</div>'
        f'<div class="card-desc">{html.escape(c.desc)}</div>'
        f'<div class="card-count">{len(c.all_entries())} 篇</div></a>'
        for c in nav.CATEGORIES
    )

    pending_rows = []
    for name, label in config.COLLECTIONS.items():
        info = counts[name]
        state = "待处理" if info["pending"] else "无待处理"
        pending_rows.append(
            f'<tr><td><a href="/inbox#{name}">{html.escape(label)}</a></td>'
            f'<td>{info["total"]}</td><td>{info["pending"]} {state}</td></tr>'
        )

    unregistered = nav.unregistered_docs()
    warn = ""
    if unregistered:
        warn = (
            f'<div class="page-note">⚠ 有 <strong>{len(unregistered)}</strong> 篇 Markdown '
            f'存在于仓库但没有登记进导航，因此不会出现在上面的分类里。'
            f'<a href="/unregistered">查看未登记文档</a>——列出来是为了保证没有文档是看不见的。</div>'
        )

    body = f"""
<h1>余烬守夜人 · 研究与审阅工作台</h1>
{warn}
<p class="lead">当前已发布版本 <strong>{html.escape(release_info()["version"])}</strong> · {html.escape(release_info()["title"])}。
这里汇总项目的全部文档、从当前源码生成的代码手册，以及你提出设想、逐段评论、
审阅方案的地方。<strong>任何页面</strong>都能快捷提交新设想，统一汇总到
<a href="/inbox">收件箱</a>，由你决定采纳、调整或暂缓。</p>

<div class="tiles">{tiles}</div>

<h2>分类导航</h2>
<div class="cards">{cards}</div>

<h2>收件箱概览</h2>
<table class="grid">
<thead><tr><th>类型</th><th>总数</th><th>状态</th></tr></thead>
<tbody>{"".join(pending_rows)}</tbody>
</table>
<p class="muted">交互数据保存在仓库内 <code>var/docsite/</code>，已被 .gitignore 忽略，
不会误提交；可在<a href="/inbox">收件箱</a>页导出备份。</p>
"""
    return page("工作台", body, "start")


def view_category(key: str) -> bytes | None:
    category = next((c for c in nav.CATEGORIES if c.key == key), None)
    if category is None:
        return None
    parts = [f'<h1>{category.icon} {html.escape(category.title)}</h1>',
             f'<p class="lead">{html.escape(category.desc)}</p>']
    for section in category.sections:
        parts.append(f'<h2>{html.escape(section.title)}</h2><ul class="doclist">')
        for entry in section.entries:
            chips = render._badges(entry)
            note = f'<div class="doc-note">⚠ {html.escape(entry.note)}</div>' if entry.note else ""
            parts.append(
                f'<li><a class="doc-title" href="/doc/{html.escape(entry.path)}">'
                f'{html.escape(entry.title)}</a>{chips}'
                f'<div class="doc-desc">{html.escape(entry.desc)}</div>'
                f'<div class="doc-path"><code>{html.escape(entry.path)}</code></div>{note}</li>'
            )
        parts.append("</ul>")
    return page(category.title, "".join(parts))


def _safe_path(raw: str) -> Path | None:
    """把仓库相对路径解析成文件，越界或命中黑名单返回 None。

    /doc/、/code/、/raw/ 三条路由共用同一套判定，避免只堵住其中一条。
    """
    target = (_ROOT / raw.lstrip("/")).resolve()
    if not target.is_relative_to(_ROOT) or not target.is_file():
        return None
    if any(part in _DENY_PARTS for part in target.relative_to(_ROOT).parts):
        return None
    if target.suffix.lower() in _DENY_SUFFIXES:
        return None
    return target


def view_doc(path: str) -> tuple[bytes, int] | None:
    target = _safe_path(path)
    if target is None:
        return None
    if target.suffix.lower() not in {".md", ".markdown"}:
        return None

    body_html, error = render.render_markdown(target)
    entry_found = nav.find_entry(path)
    entry = entry_found[2] if entry_found else None
    sections = render.extract_sections(body_html) if not error else []

    title = entry.title if entry else target.stem
    crumbs = render.render_breadcrumb(render.breadcrumb(path))
    badges = render._badges(entry)
    note = f'<div class="page-note">⚠ {html.escape(entry.note)}</div>' if entry and entry.note else ""

    if error:
        content = (f'<div class="error-box"><strong>无法渲染本文</strong><p>{html.escape(error)}</p>'
                   f'<p>原始文件：<code>{html.escape(path)}</code></p></div>')
    else:
        content = body_html

    related = render.render_related(render.related_docs(path))
    aside = f"""
<aside class="rightbar">
<div class="side-block">
<h2 class="side-h">本文目录</h2>
{render.render_toc(sections)}
</div>
<div class="side-block">{related}</div>
<div class="side-block">
<h2 class="side-h">本文信息</h2>
<dl class="meta">
<dt>状态</dt><dd>{html.escape(config.STATUS_LABELS.get(entry.status, "不适用（记录类文档）") if entry else "未登记")}</dd>
<dt>版本</dt><dd>{html.escape(entry.version or "—") if entry else "—"}</dd>
<dt>源文件</dt><dd><a href="/raw/{html.escape(path)}">查看原文</a></dd>
</dl>
</div>
</aside>"""

    body = f"""
{crumbs}
<div class="doc-head">
<h1>{html.escape(title)}</h1>
{badges}
</div>
{note}
<div class="doc-layout">
<article class="markdown" id="doc-body" data-path="{html.escape(path)}">{content}</article>
{aside}
</div>
<div class="idea-dock">
<button class="btn-primary" data-open-idea>＋ 在这一页添加新设想</button>
<button class="btn" data-open-todo>＋ 添加待办反馈</button>
<button class="btn" data-open-decision>＋ 提出待决策</button>
</div>
"""
    return page(title, body, "doc"), 200


def _load_code_index() -> dict:
    path = config.CACHE_DIR / "code-index.json"
    if not path.exists():
        codeindex.write_index()
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return {"files": [], "file_count": 0, "function_count": 0}


def view_codeindex(query: str = "") -> bytes:
    index = _load_code_index()
    needle = query.strip().lower()
    rows = []
    for info in index.get("files", []):
        if needle and needle not in info["path"].lower():
            continue
        rows.append(
            f'<tr><td><a href="/code/{html.escape(info["path"])}">'
            f'<code>{html.escape(info["path"])}</code></a></td>'
            f'<td class="num">{info["lines"]}</td>'
            f'<td class="num">{len(info["functions"])}</td>'
            f'<td><code>{html.escape(info.get("extends") or "—")}</code></td>'
            f'<td>{html.escape(info.get("system") or "—")}</td></tr>'
        )
    body = f"""
<h1>代码索引</h1>
<p class="lead">从当前工作树源码机械提取，共 <strong>{index.get("file_count", 0)}</strong> 个
<code>.gd</code> 文件、<strong>{index.get("function_count", 0)}</strong> 个具名函数。
生成时间 {html.escape(index.get("generated_at", "—"))}。
重新生成：<code>python3 -m tools.docsite.codeindex</code>。</p>
<form class="inline-form" action="/codeindex" method="get">
<input type="search" name="q" value="{html.escape(query)}" placeholder="按路径筛选，例如 systems/ 或 main">
<button class="btn" type="submit">筛选</button>
</form>
<table class="grid">
<thead><tr><th>文件</th><th>行数</th><th>函数</th><th>继承</th><th>系统</th></tr></thead>
<tbody>{"".join(rows) or '<tr><td colspan="5">没有匹配的文件</td></tr>'}</tbody>
</table>
"""
    return page("代码索引", body, "codeindex")


def view_funcindex(query: str = "", limit: int = 400) -> bytes:
    index = _load_code_index()
    needle = query.strip().lower()
    rows = []
    shown = 0
    total = 0
    for info in index.get("files", []):
        for func in info["functions"]:
            haystack = f'{func["name"]} {info["path"]} {func.get("doc","")}'.lower()
            if needle and needle not in haystack:
                continue
            total += 1
            if shown >= limit:
                continue
            shown += 1
            params = ", ".join(
                f'{p["name"]}: {p["type"]}' + (f' = {p["default"]}' if p["default"] else "")
                for p in func["params"]
            ) or "—"
            callers = func.get("callers_static", [])
            caller_text = "、".join(
                f'{c["function"]}' for c in callers[:3]
            ) or "（静态匹配未找到调用方）"
            if len(callers) > 3:
                caller_text += f' 等 {len(callers)} 处'
            rows.append(
                f'<tr>'
                f'<td><a href="/code/{html.escape(info["path"])}#L{func["line"]}">'
                f'<code>{html.escape(func["name"])}</code></a></td>'
                f'<td><code class="dim">{html.escape(info["path"])}:{func["line"]}</code></td>'
                f'<td class="params"><code>{html.escape(params)}</code></td>'
                f'<td><code>{html.escape(func["return_type"] or "—")}</code></td>'
                f'<td>{html.escape(caller_text)}</td>'
                f'<td class="num">{func["branches"]}</td>'
                f'</tr>'
            )
    more = ""
    if total > shown:
        more = (f'<p class="muted">共 {total} 条匹配，仅显示前 {shown} 条；'
                f'请缩小搜索范围。</p>')
    body = f"""
<h1>函数索引</h1>
<p class="lead">每个具名函数的定义位置、形参、返回类型、控制流分支数与
<strong>静态匹配</strong>到的调用方。调用方来自全仓库文本匹配，
<strong>无法区分同名不同接收者</strong>，请点进源码确认。</p>
<form class="inline-form" action="/funcindex" method="get">
<input type="search" name="q" value="{html.escape(query)}" placeholder="函数名或文件路径，例如 spawn_enemy">
<button class="btn" type="submit">搜索</button>
</form>
{more}
<table class="grid compact">
<thead><tr><th>函数</th><th>位置</th><th>形参</th><th>返回</th><th>静态调用方</th><th>分支</th></tr></thead>
<tbody>{"".join(rows) or '<tr><td colspan="6">没有匹配的函数</td></tr>'}</tbody>
</table>
"""
    return page("函数索引", body, "funcindex")


def view_code(path: str, focus: int | None = None) -> tuple[bytes, int] | None:
    target = _safe_path(path)
    if target is None or target.suffix != ".gd":
        return None
    try:
        source = target.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return None

    index = _load_code_index()
    info = next((f for f in index.get("files", []) if f["path"] == path), None)
    lines = source.splitlines()
    rendered = "".join(
        f'<span class="ln" id="L{n}">{n}</span>{highlight_gd(line)}\n'
        for n, line in enumerate(lines, start=1)
    )

    func_rows = ""
    if info:
        func_rows = "".join(
            f'<li><a href="#L{f["line"]}"><code>{html.escape(f["name"])}</code></a>'
            f'<span class="dim"> 第 {f["line"]} 行'
            + (f' · {f["branches"]} 分支' if f["branches"] else "")
            + "</span></li>"
            for f in info["functions"]
        )
    meta = ""
    if info:
        meta = (
            f'<dl class="meta"><dt>行数</dt><dd>{info["lines"]}</dd>'
            f'<dt>函数</dt><dd>{len(info["functions"])}</dd>'
            f'<dt>继承</dt><dd><code>{html.escape(info.get("extends") or "—")}</code></dd>'
            f'<dt>系统</dt><dd>{html.escape(info.get("system") or "—")}</dd></dl>'
        )
        if info.get("header"):
            meta += f'<div class="file-header-comment">{html.escape(info["header"])}</div>'

    body = f"""
{render.render_breadcrumb([("首页", "/"), ("代码索引", "/codeindex"), (path, "")])}
<h1><code>{html.escape(path)}</code></h1>
<div class="code-layout">
<section class="code-main">
<pre class="source"><code>{rendered}</code></pre>
</section>
<aside class="rightbar">
<div class="side-block"><h2 class="side-h">文件信息</h2>{meta}</div>
<div class="side-block">
<h2 class="side-h">本文件的函数（{len(info["functions"]) if info else 0}）</h2>
<ul class="funclist">{func_rows or "<li class='muted'>未在索引中</li>"}</ul>
</div>
</aside>
</div>
"""
    return page(path, body, "codeindex"), 200


def view_inbox() -> bytes:
    """收件箱：四类交互记录集中管理，并区分'我的意见'与'已确认的项目决策'。"""
    blocks: list[str] = []
    for collection, label in config.COLLECTIONS.items():
        records = store.list_records(collection)
        open_states = {"new", "open"}
        pending = [r for r in records if r.get("status") in open_states]
        settled = [r for r in records if r.get("status") not in open_states]
        blocks.append(f'<h2 id="{collection}">{html.escape(label)}'
                      f'<span class="count-pill">{len(records)}</span></h2>')
        if not records:
            blocks.append('<p class="muted">还没有记录。在任何文档页点「＋ 在这一页添加新设想」即可。</p>')
            continue
        blocks.append(_render_collection(collection, "待处理（我的意见）", pending))
        if settled:
            title = ("已确认的项目决策" if collection == "decisions" else "已处理")
            blocks.append(_render_collection(collection, title, settled, settled=True))

    body = f"""
<h1>收件箱</h1>
<p class="lead">这里汇总你在网页端提交的全部设想、评论、待办与待决策。
上半区是<strong>我的意见</strong>（尚未处理），下半区是<strong>已确认的项目决策</strong>，
两者分开显示，不会混淆。数据落盘在 <code>var/docsite/data/</code>。</p>
<div class="toolbar">
<a class="btn" href="/api/export" download="emberwatch-docdata.json">导出全部数据</a>
<label class="btn file-btn">导入备份<input type="file" id="import-file" accept="application/json"></label>
<button class="btn" data-refresh>刷新</button>
</div>
{"".join(blocks)}
"""
    return page("收件箱", body, "inbox")


def _render_collection(collection: str, heading: str, records: list[dict], settled: bool = False) -> str:
    if not records:
        return f'<h3 class="sub-h">{html.escape(heading)}</h3><p class="muted">无。</p>'
    rows = []
    for record in records:
        rid = html.escape(str(record.get("id", "")))
        status = str(record.get("status", ""))
        labels = {"ideas": config.IDEA_STATES, "comments": config.COMMENT_STATES,
                  "todos": config.TODO_STATES, "decisions": config.DECISION_STATES}[collection]
        status_label = labels.get(status, status)

        title = record.get("title") or record.get("question") or record.get("body", "")[:60]
        detail = record.get("body") or record.get("context") or ""

        options_html = ""
        if collection == "decisions" and record.get("options"):
            chosen = record.get("chosen", "")
            items = []
            for option in record["options"]:
                mark = "✓ " if option.get("key") == chosen else ""
                rec = ' <span class="chip chip-rec">推荐</span>' if option.get("recommended") == "1" else ""
                items.append(
                    f'<li class="{"opt-chosen" if option.get("key") == chosen else ""}">'
                    f'{mark}<strong>{html.escape(option.get("label", ""))}</strong>{rec}'
                    f'<div class="opt-detail">{html.escape(option.get("detail", ""))}</div></li>'
                )
            options_html = f'<ul class="options">{"".join(items)}</ul>'

        rationale = ""
        if record.get("rationale") or record.get("decision_note"):
            text = record.get("rationale") or record.get("decision_note")
            rationale = f'<div class="rationale"><strong>理由/结论：</strong>{html.escape(text)}</div>'

        where = record.get("page", "")
        where_html = (f'<a class="where" href="/doc/{html.escape(where)}">'
                      f'{html.escape(where)}</a>') if where else ""
        section = record.get("section", "")
        if section:
            where_html += f' <span class="dim">§ {html.escape(section)}</span>'
        quote = record.get("quote", "")
        quote_html = f'<blockquote class="quote">{html.escape(quote)}</blockquote>' if quote else ""

        rows.append(f"""
<li class="record" data-collection="{collection}" data-id="{rid}">
  <div class="record-head">
    <span class="record-id">{rid}</span>
    <span class="record-status st-{html.escape(status)}">{html.escape(status_label)}</span>
    <span class="record-time">{html.escape(str(record.get("created_at", "")))}</span>
  </div>
  <div class="record-title">{html.escape(str(title))}</div>
  {quote_html}
  <div class="record-body">{html.escape(str(detail))}</div>
  {options_html}
  {rationale}
  <div class="record-foot">{where_html}
    <span class="record-actions">
      {_action_buttons(collection, record)}
      <button class="link-btn danger" data-delete="{collection}/{rid}">删除</button>
    </span>
  </div>
</li>""")
    return f'<h3 class="sub-h">{html.escape(heading)}</h3><ul class="records">{"".join(rows)}</ul>'


def _action_buttons(collection: str, record: dict) -> str:
    """按集合给出可用的操作按钮；只列合法迁移，避免出现无效状态。"""
    status = str(record.get("status", ""))

    if collection == "ideas":
        targets = [("accepted", "采纳"), ("adjusted", "调整后采纳"),
                   ("deferred", "暂缓"), ("rejected", "不采纳")]
        if status != "new":
            targets.insert(0, ("new", "退回待处理"))
        return "".join(f'<button class="link-btn" data-status="{s}">{t}</button>'
                       for s, t in targets)

    if collection == "todos":
        target = "done" if status == "open" else "open"
        label = "标记完成" if status == "open" else "重新打开"
        return f'<button class="link-btn" data-status="{target}">{label}</button>'

    if collection == "comments":
        target = "resolved" if status == "open" else "open"
        label = "标记已解决" if status == "open" else "重新打开"
        return f'<button class="link-btn" data-status="{target}">{label}</button>'

    if collection == "decisions":
        # 待决策的核心操作就是"选一个方案"。没有这组按钮，条目就只能看不能定。
        if status == "open":
            buttons = []
            for option in record.get("options", []):
                key = html.escape(str(option.get("key", "")))
                label = html.escape(str(option.get("label", "")) or key)
                star = "★ " if option.get("recommended") == "1" else ""
                buttons.append(
                    f'<button class="link-btn choose" data-choose="{html.escape(str(record.get("id", "")))}" '
                    f'data-option="{key}" data-option-label="{label}">{star}选「{label}」</button>'
                )
            return "".join(buttons)
        return '<button class="link-btn" data-status="open">改回待决定</button>'

    return ""


def view_decisions() -> bytes:
    """待决策专页：把需要你拍板的事项集中起来，带方案与理由。"""
    records = store.list_records("decisions")
    open_items = [r for r in records if r.get("status") == "open"]
    decided = [r for r in records if r.get("status") == "decided"]
    body = f"""
<h1>待你决定</h1>
<p class="lead">需要在网页端作选择的事项集中在这里。每条都有若干方案与理由；
你选定后，它会移入下方的<strong>已确认的项目决策</strong>，与"我的意见"区分开。</p>
<div class="toolbar">
<button class="btn-primary" data-open-decision>＋ 新建待决策</button>
<a class="btn" href="/api/export" download="emberwatch-docdata.json">导出全部数据</a>
</div>
<h2>待你决定<span class="count-pill">{len(open_items)}</span></h2>
{_render_collection("decisions", "", open_items) if open_items else '<p class="muted">目前没有待决策事项。</p>'}
<h2>已确认的项目决策<span class="count-pill">{len(decided)}</span></h2>
{_render_collection("decisions", "", decided, settled=True) if decided else '<p class="muted">还没有已确认的决策。</p>'}
"""
    return page("待决策", body, "decisions")


def view_search(query: str) -> bytes:
    needle = query.strip().lower()
    if not needle:
        body = """
<h1>全文搜索</h1>
<p class="lead">在全部已登记文档的标题、说明与正文里搜索（中文按字面匹配）。</p>
<form class="inline-form" action="/search" method="get">
<input type="search" name="q" autofocus placeholder="例如：难度曲线、守灯、旗标">
<button class="btn" type="submit">搜索</button>
</form>
"""
        return page("搜索", body, "search")

    hits: list[tuple[nav.Entry, int, str]] = []
    seen_paths: set[str] = set()
    for category in nav.CATEGORIES:
        for entry in category.all_entries():
            # 同一篇文档可能登记在多个分类下；搜索结果里只出现一次。
            if entry.path in seen_paths:
                continue
            seen_paths.add(entry.path)
            path = _ROOT / entry.path
            snippet = ""
            count = 0
            if path.is_file() and path.suffix.lower() == ".md":
                try:
                    text = path.read_text(encoding="utf-8")
                except (OSError, UnicodeDecodeError):
                    text = ""
                lowered = text.lower()
                count = lowered.count(needle)
                position = lowered.find(needle)
                if position >= 0:
                    start = max(0, position - 60)
                    snippet = text[start:position + 120].replace("\n", " ")
            if needle in entry.title.lower() or needle in entry.desc.lower():
                count += 1
            if count:
                hits.append((entry, count, snippet))

    hits.sort(key=lambda item: -item[1])
    if hits:
        rows = "".join(
            f'<li><a class="doc-title" href="/doc/{html.escape(e.path)}">{html.escape(e.title)}</a>'
            f'<span class="hit-count">{count} 处</span>'
            f'<div class="doc-desc">{html.escape(e.desc)}</div>'
            + (f'<div class="snippet">…{html.escape(snippet)}…</div>' if snippet else "")
            + "</li>"
            for e, count, snippet in hits
        )
        result = f'<p class="muted">命中 {len(hits)} 篇文档。</p><ul class="doclist">{rows}</ul>'
    else:
        result = '<p class="muted">没有匹配的文档。试试更短的关键词。</p>'

    body = f"""
<h1>全文搜索</h1>
<form class="inline-form" action="/search" method="get">
<input type="search" name="q" value="{html.escape(query)}" autofocus>
<button class="btn" type="submit">搜索</button>
</form>
{result}
"""
    return page(f"搜索：{query}", body, "search")


# --------------------------------------------------------------------------- #
# 请求处理
# --------------------------------------------------------------------------- #

class Handler(BaseHTTPRequestHandler):
    server_version = "EmberwatchDocs/1.0"

    # 默认的 stderr 访问日志太吵；只在出错时打印。
    def log_message(self, fmt: str, *args) -> None:  # noqa: A003
        pass

    def log_error(self, fmt: str, *args) -> None:
        print(f"[docsite] {self.address_string()} {fmt % args}", flush=True)

    # -- 工具 -- #

    def _send(self, payload: bytes, status: int = 200, content_type: str = "text/html; charset=utf-8",
              extra: dict[str, str] | None = None) -> None:
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(payload)))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        # 内联脚本与样式由本站自己提供；禁止外部资源，避免把本机站点接到外网。
        self.send_header("Content-Security-Policy",
                         "default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; "
                         "script-src 'self'; connect-src 'self'; form-action 'self'; base-uri 'none'")
        for key, value in (extra or {}).items():
            self.send_header(key, value)
        self.end_headers()
        self.wfile.write(payload)

    def _json(self, data, status: int = 200) -> None:
        self._send(json.dumps(data, ensure_ascii=False).encode("utf-8"), status,
                   "application/json; charset=utf-8")

    def _fail(self, status: int, message: str) -> None:
        self._send(json.dumps({"error": message}, ensure_ascii=False).encode("utf-8"),
                   status, "application/json; charset=utf-8")

    def _resolve(self, raw: str) -> Path | None:
        """/raw/ 的路径判定，与 /doc/、/code/ 共用同一套黑名单。"""
        return _safe_path(raw)

    def _read_body(self) -> dict:
        try:
            length = int(self.headers.get("Content-Length") or 0)
        except ValueError:
            raise store.ValidationError("Content-Length 无效")
        if length <= 0:
            return {}
        if length > MAX_BODY:
            raise store.ValidationError("请求体过大")
        raw = self.rfile.read(length)
        try:
            payload = json.loads(raw.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            raise store.ValidationError("请求体不是合法 JSON")
        if not isinstance(payload, dict):
            raise store.ValidationError("请求体必须是 JSON 对象")
        return payload

    def _check_csrf(self) -> bool:
        return self.headers.get(CSRF_HEADER) == "1"

    # -- 来源校验 -- #
    #
    # 只靠自定义请求头挡跨站写入是不够的：攻击者可以把一个域名解析到 127.0.0.1
    # （DNS rebinding），此时浏览器认为请求**同源**，于是可以自由设置自定义头，
    # X-Emberwatch 这道防线就被绕过。因此必须同时校验 Host——
    # 被 rebinding 的请求带的是攻击者的域名，不是回环地址。
    #
    # 这是本项目安全审查发现的真实缺陷，不是防御性冗余。

    _LOOPBACK_NAMES = {"127.0.0.1", "localhost", "::1", "[::1]"}

    @staticmethod
    def _hostname_of(value: str) -> str:
        """从 Host 或 Origin 里取出主机名，正确处理 [::1]:port 这种写法。"""
        value = value.strip()
        if value.startswith("["):
            return value.split("]")[0] + "]"
        return value.split(":")[0]

    def _origin_ok(self) -> bool:
        """请求必须来自回环地址，且（若带 Origin）必须是我们自己的源。"""
        host = self.headers.get("Host")
        if not host or self._hostname_of(host) not in self._LOOPBACK_NAMES:
            return False

        origin = self.headers.get("Origin")
        if origin:
            # Origin 形如 scheme://host[:port]；解析失败一律拒绝。
            if "://" not in origin:
                return False
            scheme, _, authority = origin.partition("://")
            if scheme not in {"http", "https"}:
                return False
            if "/" in authority:
                authority = authority.split("/")[0]
            if self._hostname_of(authority) not in self._LOOPBACK_NAMES:
                return False
        return True

    def _guard(self) -> bool:
        """所有动词的统一前置检查。返回 False 表示已拒绝并已写出响应。"""
        if self._origin_ok():
            return True
        self._fail(403, "请求来源不是本机回环地址，已拒绝。"
                        "（若你确实在访问 127.0.0.1，请检查是否有代理改写了 Host 头。）")
        return False

    # -- 路由 -- #

    def do_GET(self) -> None:  # noqa: N802
        if not self._guard():
            return
        parts = urllib.parse.urlsplit(self.path)
        route = urllib.parse.unquote(parts.path)
        query = urllib.parse.parse_qs(parts.query)
        try:
            self._route_get(route, query)
        except Exception as error:  # 单次请求失败不应拖垮服务器
            self._send(page("出错了", f'<h1>内部错误</h1><pre>{html.escape(str(error))}</pre>').decode()
                       .encode("utf-8"), 500)

    def _route_get(self, route: str, query: dict) -> None:
        if route in {"/", "/index.html"}:
            return self._send(view_home())

        if route == "/inbox":
            return self._send(view_inbox())
        if route == "/decisions":
            return self._send(view_decisions())
        if route == "/search":
            return self._send(view_search(query.get("q", [""])[0]))
        if route == "/unregistered":
            return self._send(view_unregistered())
        if route == "/codeindex":
            return self._send(view_codeindex(query.get("q", [""])[0]))
        if route == "/funcindex":
            return self._send(view_funcindex(query.get("q", [""])[0]))

        if route.startswith("/c/"):
            result = view_category(route[3:])
            if result is None:
                return self._send(page("未找到", '<h1>没有这个分类</h1><p><a href="/">返回首页</a></p>'), 404)
            return self._send(result)

        if route.startswith("/doc/"):
            result = view_doc(route[5:])
            if result is None:
                return self._send(page("未找到", f'<h1>文档不存在</h1><p><code>{html.escape(route)}</code></p>'
                                                  '<p><a href="/">返回首页</a></p>'), 404)
            payload, status = result
            return self._send(payload, status)

        if route.startswith("/code/"):
            result = view_code(route[6:])
            if result is None:
                return self._send(page("未找到", '<h1>源码不存在</h1><p><a href="/codeindex">返回代码索引</a></p>'), 404)
            payload, status = result
            return self._send(payload, status)

        if route.startswith("/raw/"):
            target = self._resolve(route[5:])
            if target is None or not target.is_file():
                return self._send(b"not found", 404, "text/plain; charset=utf-8")
            data = target.read_bytes()
            mime = mimetypes.guess_type(target.name)[0] or "application/octet-stream"
            if mime.startswith("text/") or mime in {"application/json", "image/svg+xml"}:
                mime += "; charset=utf-8"
            return self._send(data, 200, mime)

        if route.startswith("/static/"):
            try:
                data = _static(route[8:])
            except (FileNotFoundError, OSError):
                return self._send(b"not found", 404, "text/plain; charset=utf-8")
            mime = mimetypes.guess_type(route)[0] or "application/octet-stream"
            if mime.startswith("text/") or mime == "application/javascript":
                mime += "; charset=utf-8"
            return self._send(data, 200, mime)

        if route == "/api/export":
            payload = json.dumps(store.export_all(), ensure_ascii=False, indent=2).encode("utf-8")
            return self._send(payload, 200, "application/json; charset=utf-8",
                              {"Content-Disposition": 'attachment; filename="emberwatch-docdata.json"'})

        if route.startswith("/api/"):
            return self._api_get(route[5:])

        self._send(page("未找到", '<h1>页面不存在</h1><p><a href="/">返回首页</a></p>').decode().encode(), 404)

    def _api_get(self, rest: str) -> None:
        segments = [s for s in rest.split("/") if s]
        if len(segments) == 1 and segments[0] in config.COLLECTIONS:
            return self._json({"records": store.list_records(segments[0])})
        self._fail(404, "未知接口")

    def do_POST(self) -> None:  # noqa: N802
        self._mutate("create")

    def do_PATCH(self) -> None:  # noqa: N802
        self._mutate("update")

    def do_DELETE(self) -> None:  # noqa: N802
        self._mutate("delete")

    def _mutate(self, action: str) -> None:
        if not self._guard():
            return
        if not self._check_csrf():
            return self._fail(403, f"缺少 {CSRF_HEADER} 请求头，拒绝写入。")
        route = urllib.parse.unquote(urllib.parse.urlsplit(self.path).path)
        try:
            if route == "/api/import" and action == "create":
                payload = self._read_body()
                collections = payload.get("collections")
                if not isinstance(collections, dict):
                    raise store.ValidationError("导入数据缺少 collections 字段")
                written = {}
                for name, records in collections.items():
                    if name in config.COLLECTIONS and isinstance(records, list):
                        written[name] = store.replace_collection(name, records)
                return self._json({"imported": written})

            segments = [s for s in route.split("/") if s]
            if len(segments) < 2 or segments[0] != "api" or segments[1] not in config.COLLECTIONS:
                return self._fail(404, "未知接口")
            collection = segments[1]

            if action == "create":
                if len(segments) != 2:
                    return self._fail(404, "未知接口")
                record = store.create(collection, self._read_body())
                return self._json({"record": record}, 201)
            if action == "update":
                if len(segments) != 3:
                    return self._fail(404, "未知接口")
                record = store.update(collection, segments[2], self._read_body())
                return self._json({"record": record})
            if action == "delete":
                if len(segments) != 3:
                    return self._fail(404, "未知接口")
                ok = store.delete(collection, segments[2])
                return self._json({"deleted": ok}, 200 if ok else 404)
        except store.ValidationError as error:
            return self._fail(400, str(error))
        except Exception as error:
            return self._fail(500, f"服务器错误：{error}")


class LocalServer(ThreadingHTTPServer):
    daemon_threads = True

    def server_bind(self) -> None:
        # 绕开 HTTPServer.server_bind 在部分 macOS 上的慢速反向 DNS 查询。
        socketserver.TCPServer.server_bind(self)
        self.server_name = "localhost"
        self.server_port = self.server_address[1]


def check_nav() -> list[str]:
    """启动自检：导航里指向的文件是否存在，缺失的条目不应产生死链。"""
    problems: list[str] = []
    for category in nav.CATEGORIES:
        for entry in category.all_entries():
            if not (_ROOT / entry.path).is_file():
                problems.append(f"{category.title} / {entry.title} -> {entry.path}")
    return problems


def serve(host: str = config.DEFAULT_HOST, port: int = config.DEFAULT_PORT,
          open_browser: bool = True) -> None:
    for directory in (config.DATA_DIR, config.BACKUP_DIR, config.CACHE_DIR):
        directory.mkdir(parents=True, exist_ok=True)

    missing = check_nav()
    server = LocalServer((host, port), Handler)
    url = f"http://{host}:{server.server_address[1]}/"
    print(f"文档站已启动：{url}（仅监听本机；Ctrl+C 停止）", flush=True)
    if missing:
        print(f"注意：导航中有 {len(missing)} 条指向不存在的文件，已在页面外提示：", flush=True)
        for item in missing[:10]:
            print(f"  · {item}", flush=True)
    if open_browser:
        try:
            import webbrowser
            webbrowser.open(url)
        except Exception:
            pass
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
