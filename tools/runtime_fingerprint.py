"""运行源码与原始资源指纹；排除导入缓存和生成UID，不含文档/构建/玩家目录。"""
import hashlib
import json
from pathlib import Path


def fingerprint(root: Path) -> dict:
    files = []
    for folder in ('scripts', 'data', 'scenes', 'shaders', 'assets'):
        for path in sorted((root / folder).rglob('*')):
            if path.is_file() and path.suffix not in ('.uid', '.import'):
                files.append([path.relative_to(root).as_posix(), hashlib.sha256(path.read_bytes()).hexdigest()])
    payload = json.dumps(files, ensure_ascii=False, separators=(',', ':')).encode('utf8')
    return {'sha256': hashlib.sha256(payload).hexdigest(), 'files': len(files)}
