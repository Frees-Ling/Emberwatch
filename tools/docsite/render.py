"""Markdown 渲染与页面外壳。

渲染分工：
  · pandoc 负责 Markdown -> HTML（GFM 方言，原生支持 gdscript 高亮）。
  · 本模块负责外壳：面包屑、状态/版本标识、目录、关联文档、段落锚点、
    以及把仓库相对链接改写成站点内链接。
  · 段落的"评论"按钮、快捷建议框等交互控件由前端 JS 注入，
    这样服务端产出的 HTML 可以安全缓存。

安全：所有来自文档标题、导航登记、用户输入的文本，进入 HTML 前一律 html.escape。
"""

from __future__ import annotations

import html
import re
import subprocess
from html.parser import HTMLParser
from pathlib import Path

from . import config, nav

_RE_HEADING = re.compile(
    r'<h(?P<level>[1-4])(?:\s+id="(?P<id>[^"]*)")?[^>]*>(?P<text>.*?)</h(?P=level)>',
    re.DOTALL,
)
_RE_TAG = re.compile(r"<[^>]+>")
_RE_SECTION_OPEN = re.compile(r'<section\s+id="(?P<id>[^"]*)"')

# 站点内可渲染的文档后缀；其余后缀走 /raw/ 原样下载。
_MARKDOWN_SUFFIXES = {".md", ".markdown"}


def _strip_tags(value: str) -> str:
    return html.unescape(_RE_TAG.sub("", value)).strip()


class _LinkRewriter(HTMLParser):
    """把文档里的仓库相对链接改写成站点路由。

    URL 路径刻意与仓库路径一一对应（文档在 /doc/<仓库路径>，文件在 /raw/<仓库路径>），
    因此**相对链接天然就能正确解析**——`../创意与迭代.md` 从
    /doc/docs/README.md 出发会落到 /doc/创意与迭代.md，不需要重算。
    这里只处理两类需要改写的：非 Markdown 的仓库内文件，以及外链。
    """

    def __init__(self) -> None:
        super().__init__(convert_charrefs=False)
        self.parts: list[str] = []
        self.external: set[str] = set()

    def _rewrite(self, value: str) -> str:
        if not value:
            return value
        if value.startswith(("http://", "https://", "mailto:", "#", "data:")):
            if value.startswith(("http://", "https://")):
                self.external.add(value)
            return value
        if value.startswith("/"):
            # 站内绝对路径：转成仓库路径语义，避免与站点路由混淆。
            return "/raw" + value
        clean = value.split("#", 1)[0].split("?", 1)[0]
        if Path(clean).suffix.lower() in _MARKDOWN_SUFFIXES or clean == "":
            return value
        return "/raw/" + value

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        rendered: list[str] = []
        for name, value in attrs:
            if value is None:
                rendered.append(name)
                continue
            if name in {"href", "src"}:
                value = self._rewrite(value)
            rendered.append(f'{name}="{html.escape(value, quote=True)}"')
        self.parts.append(f"<{tag}{' ' + ' '.join(rendered) if rendered else ''}>")

    def handle_startendtag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        self.handle_starttag(tag, attrs)

    def handle_endtag(self, tag: str) -> None:
        self.parts.append(f"</{tag}>")

    def handle_data(self, data: str) -> None:
        self.parts.append(data)

    def handle_entityref(self, name: str) -> None:
        self.parts.append(f"&{name};")

    def handle_charref(self, name: str) -> None:
        self.parts.append(f"&#{name};")

    def handle_comment(self, data: str) -> None:
        self.parts.append(f"<!--{data}-->")

    def result(self) -> str:
        return "".join(self.parts)


def pandoc_available() -> bool:
    from shutil import which
    return which("pandoc") is not None


def _cache_path(source: Path) -> Path:
    key = source.relative_to(config.ROOT).as_posix().replace("/", "__")
    return config.CACHE_DIR / "md" / f"{key}.html"


def render_markdown(source: Path, use_cache: bool = True) -> tuple[str, str]:
    """把一篇 Markdown 渲染成 HTML 片段。返回（HTML, 错误说明）。"""
    cache = _cache_path(source)
    try:
        stamp = f"{source.stat().st_mtime_ns}:{source.stat().st_size}"
    except OSError as error:
        return "", f"读取失败：{error}"

    if use_cache and cache.exists():
        try:
            cached = cache.read_text(encoding="utf-8")
            if cached.startswith(stamp):
                return cached.split("\n", 1)[1], ""
        except OSError:
            pass

    if not pandoc_available():
        return "", "未找到 pandoc：请先运行 brew install pandoc"

    try:
        completed = subprocess.run(
            ["pandoc", "--from=gfm", "--to=html", "--section-divs", "--wrap=none",
             "--syntax-highlighting=tango", str(source)],
            capture_output=True, text=True, timeout=60, check=True,
        )
    except (subprocess.CalledProcessError, subprocess.TimeoutExpired) as error:
        detail = getattr(error, "stderr", "") or str(error)
        return "", f"pandoc 渲染失败：{detail[:400]}"

    body = completed.stdout
    rewriter = _LinkRewriter()
    try:
        rewriter.feed(body)
        body = rewriter.result()
    except Exception:  # 解析器不该让整页失败；退回未改写的 HTML。
        pass

    if use_cache:
        try:
            cache.parent.mkdir(parents=True, exist_ok=True)
            cache.write_text(stamp + "\n" + body, encoding="utf-8")
        except OSError:
            pass
    return body, ""


def extract_sections(body: str) -> list[dict]:
    """从渲染结果里取出标题结构，供目录与段落评论定位使用。"""
    sections: list[dict] = []
    seen: dict[str, int] = {}
    for match in _RE_HEADING.finditer(body):
        level = int(match.group("level"))
        # 只收 h2/h3 进目录：代码手册用 h4 标记每一个函数，
        # 收进来会让目录膨胀到几百条，反而无法导航。
        if level == 1 or level > 3:
            continue
        anchor = match.group("id") or ""
        text = _strip_tags(match.group("text"))
        if not text:
            continue
        if not anchor:
            anchor = re.sub(r"[^\w一-鿿]+", "-", text).strip("-").lower()
        # 同一篇文档里标题文字可能重复（如多个"验证"），补后缀保证锚点唯一。
        seen[anchor] = seen.get(anchor, 0) + 1
        if seen[anchor] > 1:
            anchor = f"{anchor}-{seen[anchor]}"
        sections.append({"id": anchor, "text": text, "level": level})
    return sections


def _badges(entry: nav.Entry | None) -> str:
    if entry is None:
        return ""
    chips: list[str] = []
    if entry.kind:
        chips.append(f'<span class="chip chip-kind chip-{html.escape(entry.kind)}">'
                     f'{html.escape(nav.KIND_LABELS.get(entry.kind, entry.kind))}</span>')
    if entry.status:
        chips.append(f'<span class="chip chip-status chip-{html.escape(entry.status)}">'
                     f'{html.escape(config.STATUS_LABELS.get(entry.status, entry.status))}</span>')
    if entry.version:
        chips.append(f'<span class="chip chip-version">{html.escape(entry.version)}</span>')
    return "".join(chips)


def related_docs(path: str, limit: int = 8) -> list[nav.Entry]:
    """关联文档 = 同分组的兄弟 + 同分类的其余条目。"""
    found = nav.find_entry(path)
    if not found:
        return []
    category, section, _ = found
    out: list[nav.Entry] = []
    for entry in section.entries:
        if entry.path != path:
            out.append(entry)
    for other in category.sections:
        if other is section:
            continue
        for entry in other.entries:
            if entry.path != path and entry not in out:
                out.append(entry)
    return out[:limit]


def breadcrumb(path: str) -> list[tuple[str, str]]:
    """面包屑：首页 / 分类 / 分组 / 文档标题。"""
    found = nav.find_entry(path)
    if not found:
        return [("首页", "/"), ("未登记文档", "")]
    category, section, entry = found
    crumbs = [("首页", "/"), (category.title, f"/c/{category.key}"), (section.title, "")]
    crumbs.append((entry.title, ""))
    return crumbs


def render_breadcrumb(crumbs: list[tuple[str, str]]) -> str:
    items: list[str] = []
    for index, (label, href) in enumerate(crumbs):
        last = index == len(crumbs) - 1
        if href and not last:
            items.append(f'<a href="{html.escape(href)}">{html.escape(label)}</a>')
        else:
            items.append(f'<span class="crumb-current">{html.escape(label)}</span>')
    return '<nav class="breadcrumb" aria-label="面包屑">' + '<span class="crumb-sep">›</span>'.join(items) + "</nav>"


def render_toc(sections: list[dict]) -> str:
    if not sections:
        return '<p class="muted">本文没有二级以上标题。</p>'
    items: list[str] = []
    for section in sections:
        items.append(
            f'<li class="toc-l{section["level"]}">'
            f'<a href="#{html.escape(section["id"])}">{html.escape(section["text"])}</a></li>'
        )
    return '<ul class="toc">' + "".join(items) + "</ul>"


def render_related(entries: list[nav.Entry]) -> str:
    if not entries:
        return ""
    items = "".join(
        f'<li><a href="/doc/{html.escape(e.path)}">{html.escape(e.title)}</a>'
        f'<span class="rel-desc">{html.escape(e.desc)}</span></li>'
        for e in entries
    )
    return f'<h2 class="side-h">关联文档</h2><ul class="related">{items}</ul>'
