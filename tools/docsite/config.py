"""文档站的常量与路径。

这里集中定义"什么算文档""什么算代码""数据存到哪里"，
其余模块只引用本文件，不各自拼路径。
"""

from __future__ import annotations

import datetime as _dt
from pathlib import Path

# 仓库根目录：tools/docsite/config.py -> tools/docsite -> tools -> 仓库根
ROOT = Path(__file__).resolve().parents[2]

# 交互数据的落盘位置。放在 var/ 下，与 .godot/、builds/ 同属"本机产物"，
# 已被 .gitignore 忽略，不会被误提交。
VAR_DIR = ROOT / "var" / "docsite"
DATA_DIR = VAR_DIR / "data"
BACKUP_DIR = VAR_DIR / "backups"
CACHE_DIR = VAR_DIR / "cache"

# 交互数据的集合名 -> 中文显示名。顺序即界面中的分组顺序。
COLLECTIONS: dict[str, str] = {
    "ideas": "新设想",
    "comments": "逐段评论",
    "todos": "待办反馈",
    "decisions": "待决策",
}

# 服务器默认只绑定回环地址，避免把项目文档暴露到局域网。
DEFAULT_HOST = "127.0.0.1"
DEFAULT_PORT = 8765

# 单条文本字段的长度上限，用于输入校验（拒绝超长、拒绝控制字符）。
MAX_TEXT = 8000
MAX_TITLE = 200

# 状态标签：全站统一使用的四种，对应任务书要求区分的四个层次。
STATUS_LABELS: dict[str, str] = {
    "verified": "已实现并验证",
    "implemented": "已实现但未验证",
    "designed": "设计中",
    "pending": "待决定",
}

# 想法/设想在收件箱里的流转状态。
IDEA_STATES: dict[str, str] = {
    "new": "待处理",
    "accepted": "已采纳",
    "adjusted": "调整后采纳",
    "deferred": "暂缓",
    "rejected": "不采纳",
}

# 待决策条目的状态。decided 即"已确认的项目决策"，与"我的意见"分开显示。
DECISION_STATES: dict[str, str] = {
    "open": "待你决定",
    "decided": "已确认的项目决策",
}

TODO_STATES: dict[str, str] = {"open": "未完成", "done": "已完成"}
COMMENT_STATES: dict[str, str] = {"open": "未解决", "resolved": "已解决"}


def today() -> str:
    """返回本机当天的 ISO 日期，用于状态标签与证据格式统一。"""
    return _dt.date.today().isoformat()


def now_iso() -> str:
    """返回带时区的 ISO 时间戳，用于记录创建/修改时间。"""
    return _dt.datetime.now().astimezone().isoformat(timespec="seconds")
