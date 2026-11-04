#!/usr/bin/env python3
"""同机、同种子、同固定场景成对测量CPU热点；旧源码仅写入隔离副本，不切换开发工作区。"""
import argparse
import io
import json
import re
import shutil
import subprocess
import tarfile
from pathlib import Path

from project_identity import require_root
from test_isolated import build_sandbox, find_godot, hash_real_user_data, prepare_project, run_suite

ROOT = Path(require_root()["root"])


def measure(baseline: str | None) -> dict:
    """创建私有项目/玩家目录，运行300样本范围计时，并无条件回收。"""
    project, name = build_sandbox()
    try:
        if baseline:
            payload = subprocess.check_output(['git', 'archive', baseline, 'scripts', 'data', 'scenes', 'shaders'], cwd=ROOT)
            for folder in ['scripts', 'data', 'scenes', 'shaders']:
                shutil.rmtree(project / folder)
            with tarfile.open(fileobj=io.BytesIO(payload)) as archive:
                for member in archive:
                    parts = Path(member.name).parts
                    if member.issym() or member.islnk() or Path(member.name).is_absolute() or '..' in parts:
                        raise ValueError('旧源码包含不安全路径，停止解包')
                    path = project / member.name
                    if member.isdir():
                        path.mkdir(parents=True, exist_ok=True)
                    elif member.isfile():
                        path.parent.mkdir(parents=True, exist_ok=True)
                        path.write_bytes(archive.extractfile(member).read())
        errors, output = prepare_project(find_godot(), project)
        if errors:
            raise RuntimeError(output[-2000:])
        test = run_suite(find_godot(), project, 'hotpath_profile_v012')
        if test['exit'] or test['script_errors'] or test['errors']:
            raise RuntimeError(test['output'])
        match = re.search(r'^HOTPATH-PROFILE: (.*)$', test['output'], re.M)
        if not match:
            raise RuntimeError('探针未产出实际测量')
        return json.loads(match[1])
    finally:
        shutil.rmtree(project, ignore_errors=True)
        shutil.rmtree(Path.home() / 'Library/Application Support' / name, ignore_errors=True)


def main() -> None:
    """对比冻结旧版本与当前源码，写JSON；只证明该探针，不替代真实长玩或全硬件性能。"""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--baseline', default='v0.11.0')
    parser.add_argument('--output', type=Path, default=ROOT / 'var/hotpath-paired.json')
    args = parser.parse_args()
    commit = subprocess.check_output(['git', 'rev-parse', args.baseline + '^{commit}'], cwd=ROOT, text=True).strip()
    before = hash_real_user_data()
    result = {'baseline_ref': args.baseline, 'baseline_commit': commit}
    for name, baseline in [('before', args.baseline), ('after', None)]:
        result[name] = measure(baseline)
        print(name, json.dumps(result[name], ensure_ascii=False), flush=True)
    result['real_user_hash_unchanged'] = before == hash_real_user_data()
    if not result['real_user_hash_unchanged']:
        raise RuntimeError('真实玩家数据发生变化')
    result['conditions'] = '同机顺序运行；90敌人/180经验、种子12012、300计时样本；CPU范围不含Renderer等待。后台负载会造成测量噪声，不代表全游戏同幅FPS改善，也不代表真人难度验收。'
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n', encoding='utf8')


if __name__ == '__main__':
    main()
