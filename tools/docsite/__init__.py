"""余烬守夜人 · 本地文档站。

只监听本机回环地址；所有交互数据落在仓库内的 var/docsite/（已被 .gitignore 忽略），
不写入 user:// 存档，也不改动 assets/ 下的原始素材。
"""

__all__ = ["config", "store", "nav", "codeindex", "render", "app"]
