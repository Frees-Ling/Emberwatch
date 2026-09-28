#!/usr/bin/env python3
"""One-command local Markdown documentation viewer; no network exposure."""

import argparse
import html
import mimetypes
import shutil
import socketserver
import subprocess
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
CSS = """body{margin:0;background:#0d1721;color:#e0ebec;font:16px/1.75 -apple-system,BlinkMacSystemFont,'Noto Sans SC',sans-serif}
header{position:sticky;top:0;background:#142636;border-bottom:1px solid #415d67;padding:12px 5vw;z-index:2}header a{color:#ffd994;margin-right:24px;text-decoration:none;font-weight:700}
main{max-width:980px;margin:36px auto 80px;padding:0 24px}h1,h2,h3{color:#ffda91;line-height:1.3}h1{font-size:2.25rem}h2{border-bottom:1px solid #37515c;padding-bottom:8px;margin-top:44px}a{color:#83d9ce}a:hover{text-decoration:underline}
pre,code{background:#152d3a;border-radius:6px}code{padding:2px 5px}pre{padding:18px;overflow:auto}pre code{padding:0}blockquote{border-left:4px solid #d6a75f;margin-left:0;padding:4px 18px;background:#142632}
table{display:block;overflow:auto;border-collapse:collapse;width:100%}td,th{border:1px solid #3a5662;padding:7px 11px}th{background:#1c3544}img{max-width:100%}hr{border:0;border-top:1px solid #395663}small{color:#8da8ad}"""


class Viewer(BaseHTTPRequestHandler):
    def do_GET(self):
        raw = unquote(urlsplit(self.path).path)
        if raw == "/":
            self.send_response(302)
            self.send_header("Location", "/docs/README.md")
            self.end_headers()
            return
        target = (ROOT / raw.lstrip("/")).resolve()
        if not target.is_relative_to(ROOT) or not target.is_file():
            self.send_error(404, "文档不存在")
            return
        if target.suffix.lower() == ".md":
            if shutil.which("pandoc") is None:
                self.send_error(500, "请先安装 pandoc：brew install pandoc")
                return
            rendered = subprocess.run(["pandoc", "--from=gfm", "--to=html"], input=target.read_text(encoding="utf-8"), text=True, capture_output=True, check=True).stdout
            title = html.escape(target.stem)
            page = f'<!doctype html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{title} · 余烬守望文档</title><style>{CSS}</style></head><body><header><a href="/docs/README.md">余烬守望 · 文档首页</a><a href="/创意与迭代.md">创意工作台</a><a href="/docs/research/DeepSeek综合研究.md">设计研究</a></header><main>{rendered}</main></body></html>'.encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(page)))
            self.end_headers()
            self.wfile.write(page)
            return
        mime = mimetypes.guess_type(target.name)[0] or "application/octet-stream"
        payload = target.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", mime + ("; charset=utf-8" if mime.startswith("text/") or mime == "application/json" else ""))
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)


class LocalServer(ThreadingHTTPServer):
    def server_bind(self):
        # Avoid slow reverse-DNS lookup in HTTPServer.server_bind on some macOS setups.
        socketserver.TCPServer.server_bind(self)
        self.server_name = "localhost"
        self.server_port = self.server_address[1]


def main():
    parser = argparse.ArgumentParser(description="本地查看余烬守望的完整Markdown文档")
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--no-browser", action="store_true")
    args = parser.parse_args()
    server = LocalServer(("127.0.0.1", args.port), Viewer)
    url = f"http://127.0.0.1:{args.port}/"
    print("文档已在本机启动：" + url + "；按 Ctrl+C 停止。", flush=True)
    if not args.no_browser:
        webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        server.server_close()


if __name__ == "__main__":
    main()
