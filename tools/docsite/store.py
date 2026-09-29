"""交互数据的本地持久化。

设计要点（对应任务书"刷新页面不能丢失、可备份和导出"）：
  · 每条记录是一个 JSON 对象，整个集合存成一个 JSON 文件；写盘用"临时文件 + 原子替换"，
    断电或并发写不会留下半个文件。
  · 多线程服务器会并发写同一个集合，因此所有读写都在一把进程内锁下进行。
  · 写入前统一消毒：去控制字符、限长、字段白名单，避免把网页输入原样落盘。
  · 每次修改前把旧内容快照进 backups/，因此"改错了"可以回退。
"""

from __future__ import annotations

import json
import os
import re
import threading
import unicodedata
from pathlib import Path
from typing import Any, Iterable

from . import config

# 进程内互斥锁：HTTP 服务器是多线程的，同一集合必须串行写。
_LOCK = threading.RLock()

# 控制字符（保留 \n 与 \t），落盘前一律剔除。
_CONTROL_RE = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]")

# 集合允许出现的字段。白名单之外的键一律丢弃，防止网页端塞进任意结构。
_SCHEMA: dict[str, dict[str, Any]] = {
    "ideas": {
        "required": ("title", "body"),
        "fields": ("title", "body", "page", "section", "author", "status", "decision_note", "tags"),
    },
    "comments": {
        "required": ("body",),
        "fields": ("body", "page", "section", "quote", "author", "status"),
    },
    "todos": {
        "required": ("body",),
        "fields": ("body", "page", "author", "status", "priority"),
    },
    "decisions": {
        "required": ("question",),
        "fields": ("question", "context", "page", "options", "status", "chosen", "rationale", "author"),
    },
}


class ValidationError(ValueError):
    """输入不合法（超长、缺字段、字段类型错）。调用方应转成 400。"""


def _clean_text(value: Any, limit: int) -> str:
    """把任意输入压成安全的单条文本：去掉控制字符、限长、拒绝非字符串。"""
    if value is None:
        return ""
    if not isinstance(value, str):
        value = str(value)
    value = unicodedata.normalize("NFC", value)
    value = _CONTROL_RE.sub("", value)
    value = value.replace("\r\n", "\n").replace("\r", "\n")
    if len(value) > limit:
        raise ValidationError(f"文本超过 {limit} 字上限（收到 {len(value)}）")
    return value.strip()


def _clean_tags(value: Any) -> list[str]:
    if value is None:
        return []
    if isinstance(value, str):
        value = [p for p in re.split(r"[,\s]+", value) if p]
    if not isinstance(value, (list, tuple)):
        raise ValidationError("tags 必须是字符串或字符串数组")
    out: list[str] = []
    for item in list(value)[:16]:
        tag = _clean_text(item, 40)
        if tag and tag not in out:
            out.append(tag)
    return out


def _clean_options(value: Any) -> list[dict[str, str]]:
    """待决策的候选项：每项是 {key, label, detail, recommended}。"""
    if not isinstance(value, (list, tuple)):
        raise ValidationError("options 必须是数组")
    out: list[dict[str, str]] = []
    for index, item in enumerate(list(value)[:12]):
        if not isinstance(item, dict):
            raise ValidationError("options 的每一项必须是对象")
        key = _clean_text(item.get("key") or f"opt{index + 1}", 40)
        out.append(
            {
                "key": key,
                "label": _clean_text(item.get("label"), 200),
                "detail": _clean_text(item.get("detail"), config.MAX_TEXT),
                "recommended": "1" if str(item.get("recommended", "")).lower() in {"1", "true", "yes"} else "",
            }
        )
    if not out:
        raise ValidationError("options 至少要有一个候选项")
    return out


def _path(collection: str) -> Path:
    if collection not in _SCHEMA:
        raise ValidationError(f"未知集合：{collection}")
    return config.DATA_DIR / f"{collection}.json"


def _read_raw(collection: str) -> list[dict]:
    path = _path(collection)
    if not path.exists():
        return []
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except (json.JSONDecodeError, OSError):
        # 文件坏了也不能让整个站点挂掉：留原文件不动，当作空集合继续服务。
        return []
    records = payload.get("records") if isinstance(payload, dict) else payload
    return records if isinstance(records, list) else []


def _snapshot(collection: str, previous: list[dict]) -> None:
    """写盘前把旧内容快照一份，最多保留 20 份，便于回退。"""
    if not previous:
        return
    config.BACKUP_DIR.mkdir(parents=True, exist_ok=True)
    stamp = config.now_iso().replace(":", "").replace("-", "")
    target = config.BACKUP_DIR / f"{collection}-{stamp}.json"
    try:
        target.write_text(
            json.dumps({"collection": collection, "saved_at": stamp, "records": previous},
                       ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
    except OSError:
        return
    old = sorted(config.BACKUP_DIR.glob(f"{collection}-*.json"))
    for stale in old[:-20]:
        try:
            stale.unlink()
        except OSError:
            pass


def _write_raw(collection: str, records: list[dict]) -> None:
    path = _path(collection)
    path.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "collection": collection,
        "updated_at": config.now_iso(),
        "count": len(records),
        "records": records,
    }
    tmp = path.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    os.replace(tmp, path)  # 原子替换：读者要么看到旧文件，要么看到新文件


def _next_id(records: Iterable[dict], prefix: str) -> str:
    """生成形如 idea-0007 的稳定 ID，取当前最大序号 +1。"""
    top = 0
    for record in records:
        rid = str(record.get("id", ""))
        match = re.match(rf"^{re.escape(prefix)}-(\d+)$", rid)
        if match:
            top = max(top, int(match.group(1)))
    return f"{prefix}-{top + 1:04d}"


_ID_PREFIX = {"ideas": "idea", "comments": "cmt", "todos": "todo", "decisions": "dec"}


def _normalize(collection: str, payload: dict, base: dict | None = None) -> dict:
    """按白名单构造一条记录，丢弃未知字段。"""
    spec = _SCHEMA[collection]
    record: dict[str, Any] = dict(base or {})

    for key in spec["fields"]:
        if key not in payload:
            continue
        if key == "tags":
            record["tags"] = _clean_tags(payload[key])
        elif key == "options":
            record["options"] = _clean_options(payload[key])
        else:
            record[key] = _clean_text(payload[key], config.MAX_TEXT)

    for key in spec["required"]:
        if not str(record.get(key, "")).strip():
            raise ValidationError(f"缺少必填字段：{key}")

    if collection == "ideas":
        record.setdefault("status", "new")
        if record["status"] not in config.IDEA_STATES:
            raise ValidationError(f"未知的设想状态：{record['status']}")
    if collection == "todos":
        record.setdefault("status", "open")
        if record["status"] not in config.TODO_STATES:
            raise ValidationError(f"未知的待办状态：{record['status']}")
        if "priority" in record and record["priority"] not in {"", "low", "normal", "high"}:
            raise ValidationError("priority 只能是 low / normal / high")
    if collection == "comments":
        record.setdefault("status", "open")
        if record["status"] not in config.COMMENT_STATES:
            raise ValidationError(f"未知的评论状态：{record['status']}")
    if collection == "decisions":
        record.setdefault("status", "open")
        if record["status"] not in config.DECISION_STATES:
            raise ValidationError(f"未知的决策状态：{record['status']}")

    return record


def list_records(collection: str) -> list[dict]:
    with _LOCK:
        return list(_read_raw(collection))


def get_record(collection: str, record_id: str) -> dict | None:
    with _LOCK:
        for record in _read_raw(collection):
            if str(record.get("id")) == record_id:
                return record
    return None


def create(collection: str, payload: dict) -> dict:
    """新增一条记录，返回落盘后的完整对象。"""
    with _LOCK:
        records = _read_raw(collection)
        record = _normalize(collection, payload)
        record["id"] = _next_id(records, _ID_PREFIX[collection])
        record["created_at"] = config.now_iso()
        record["updated_at"] = record["created_at"]
        records.append(record)
        _snapshot(collection, records[:-1])
        _write_raw(collection, records)
        return record


def update(collection: str, record_id: str, payload: dict) -> dict:
    """局部更新一条记录。未出现在 payload 里的字段保持原值。"""
    with _LOCK:
        records = _read_raw(collection)
        for index, existing in enumerate(records):
            if str(existing.get("id")) != record_id:
                continue
            merged = _normalize(collection, payload, base=existing)
            merged["id"] = existing.get("id")
            merged["created_at"] = existing.get("created_at", config.now_iso())
            merged["updated_at"] = config.now_iso()
            records[index] = merged
            _snapshot(collection, [r for i, r in enumerate(records) if i != index])
            _write_raw(collection, records)
            return merged
    raise ValidationError(f"找不到记录：{collection}/{record_id}")


def delete(collection: str, record_id: str) -> bool:
    with _LOCK:
        records = _read_raw(collection)
        remaining = [r for r in records if str(r.get("id")) != record_id]
        if len(remaining) == len(records):
            return False
        _snapshot(collection, records)
        _write_raw(collection, remaining)
        return True


def export_all() -> dict:
    """导出全部交互数据，供网页端下载备份。"""
    with _LOCK:
        return {
            "exported_at": config.now_iso(),
            "collections": {name: _read_raw(name) for name in config.COLLECTIONS},
        }


def replace_collection(collection: str, records: list[dict]) -> int:
    """用导入的数据整体替换一个集合（用于恢复备份）。返回写入条数。"""
    if collection not in _SCHEMA:
        raise ValidationError(f"未知集合：{collection}")
    if not isinstance(records, list):
        raise ValidationError("导入的数据必须是记录数组")
    normalized: list[dict] = []
    for item in records:
        if not isinstance(item, dict):
            raise ValidationError("导入的记录必须是对象")
        record = _normalize(collection, item, base=item)
        record["id"] = _clean_text(item.get("id"), 40) or _next_id(normalized, _ID_PREFIX[collection])
        record["created_at"] = _clean_text(item.get("created_at"), 40) or config.now_iso()
        record["updated_at"] = config.now_iso()
        normalized.append(record)
    with _LOCK:
        previous = _read_raw(collection)
        _snapshot(collection, previous)
        _write_raw(collection, normalized)
    return len(normalized)
