#!/usr/bin/env python3
"""一键启动本地文档站（仅监听本机回环地址）。

用法：
  python3 tools/serve_docs.py                  # 启动并打开浏览器
  python3 tools/serve_docs.py --no-browser     # 只启动
  python3 tools/serve_docs.py --port 8899      # 换端口
  python3 tools/serve_docs.py --build          # 只重建索引与代码手册，不启动服务

数据落盘位置：var/docsite/（交互数据在 data/，备份在 backups/，渲染缓存在 cache/）。
该目录已被 .gitignore 忽略，不会误提交，也不会写入游戏的真实 user:// 存档。
"""

from __future__ import annotations

import argparse
import sys
import threading
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from project_identity import require_root
require_root()

from docsite import app, codeindex, codemanual, config, seed  # noqa: E402


def build(verbose: bool = True, manual: bool = False) -> None:
    """重建代码索引与代码手册。任何一步失败都不应让文档站无法启动。"""
    try:
        path = codeindex.write_index()
        if manual:
            pages = codemanual.generate()
            if verbose: print(f"中文逐函数手册已重建：{len(pages)}页",flush=True)
        if verbose:
            print(f"代码索引已重建：{path}", flush=True)
    except Exception as error:  # noqa: BLE001
        if manual: raise
        print(f"代码索引重建失败（继续启动）：{error}", flush=True)


def main() -> None:
    parser = argparse.ArgumentParser(description="本地查看《余烬守夜人》的全部文档与代码")
    parser.add_argument("--port", type=int, default=config.DEFAULT_PORT)
    parser.add_argument("--host", default=config.DEFAULT_HOST,
                        help="默认 127.0.0.1；改成别的地址会把文档暴露到网络，请谨慎")
    parser.add_argument("--no-browser", action="store_true")
    parser.add_argument("--build", action="store_true", help="重建索引与逐函数手册，不启动服务")
    parser.add_argument("--no-build", action="store_true", help="跳过启动时的索引重建")
    parser.add_argument("--seed", action="store_true",
                        help="写入待决策种子（仅在该集合为空时写入，不会覆盖你的决定）")
    args = parser.parse_args()

    if args.host not in {"127.0.0.1", "localhost", "::1"}:
        print(f"警告：{args.host} 不是回环地址，文档将可被局域网访问。", flush=True)

    if not args.no_build:
        build(manual=args.build)
    if args.seed:
        print("写入待决策种子：", flush=True)
        seed.run()
    if args.build:
        return

    app.serve(host=args.host, port=args.port, open_browser=not args.no_browser)


if __name__ == "__main__":
    main()
