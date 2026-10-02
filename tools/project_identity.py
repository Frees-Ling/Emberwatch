#!/usr/bin/env python3
"""所有开发写入入口的唯一工程门禁；CI只允许当前检出的仓库。"""
import json
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
CANONICAL = Path('/Users/freesling/Develop/GameTest/Emberwatch')
REMOTE = 'Frees-Ling/Emberwatch'

def require_root() -> dict:
    """核对脚本根、进程目录、Git根和远程；任何身份漂移均在写入前停止。"""
    env = dict(os.environ)
    if sys.platform == 'darwin':
        env['DEVELOPER_DIR'] = '/Library/Developer/CommandLineTools'
    def git(*args):
        return subprocess.run(['git', *args], cwd=ROOT, env=env, text=True,
                              capture_output=True, check=True, encoding='utf8', errors='replace').stdout.strip()
    ci = os.environ.get('GITHUB_ACTIONS') == 'true'
    expected = Path(os.environ.get('GITHUB_WORKSPACE', '')) if ci else CANONICAL
    if ROOT.resolve() != expected.resolve() or Path.cwd().resolve() != ROOT.resolve():
        raise SystemExit(f'工程身份错误：请在唯一开发根 {expected} 中执行；当前 {Path.cwd()}，脚本 {ROOT}')
    if Path(git('rev-parse', '--show-toplevel')).resolve() != ROOT.resolve():
        raise SystemExit('Git根与工程根不一致，停止写入')
    remote = git('remote', 'get-url', 'origin')
    if remote.removesuffix('.git').split('github.com')[-1].lstrip('/:') != REMOTE:
        raise SystemExit('远程仓库不是 Frees-Ling/Emberwatch，停止写入')
    return {'root': str(ROOT), 'remote': remote, 'branch': git('branch', '--show-current'),
            'commit': git('rev-parse', 'HEAD'), 'status': git('status', '--short'),
            'version': json.loads((ROOT/'data/version.json').read_text(encoding='utf8'))['version']}

if __name__ == '__main__':
    print(json.dumps(require_root(), ensure_ascii=False, indent=2))
