#!/usr/bin/env python3
"""从源码验证并导出；失败不继续；构建日志/校验记录留在 builds/。

流程（合并后的最终版）：
  0. Git 元数据先校验（任何构建动作之前）：git 不可用或返回非零立即失败，
     绝不把来源写成 'uncommitted' 或 dirty=false 之类的假信息。
  1. 导入资源（只动本工作树的 .godot 缓存）
  2. 机制测试：**只**通过 tools/test_isolated.py 在沙盒里跑一次
     （临时项目副本 + 独立 user://；包含主线 hotfix 的 tests/runtime_freeze.gd）
  3. 导出 macOS / Windows 产物到 builds/，写 manifest.json 与 SHA256SUMS.txt

合并要点（两侧要求都保留）：
  - 主线 hotfix：Git 元数据失败即停，防止 manifest 记录假 commit/dirty（6b1d595）。
  - v0.4.0：不再从真实项目路径直接运行 tests/*.gd（那些脚本带 tests/isolate_guard.gd，
    非隔离环境会直接失败，而且可能污染真实存档）；测试只在隔离运行器里跑一次；
    新增 --export-only / --skip-tests 满足“只要 DMG/EXE”的需求。

用法：
  python3 tools/build.py                      # 导入 → 隔离测试 → macOS + Windows 导出
  python3 tools/build.py --platform macos     # 只导出 macOS
  python3 tools/build.py --export-only        # 跳过测试，只导入 + 导出
  python3 tools/build.py --platform none      # 只导入（可配合 --export-only 验证脚本本身）

环境变量：
  EMBERWATCH_GODOT  Godot 可执行文件路径
  EMBERWATCH_GIT    git 可执行文件路径（Apple 自带 git 在未接受 Xcode 许可时会失败）
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

from project_identity import require_root
require_root()

ROOT = Path(__file__).resolve().parents[1]
VERSION_CONFIG = json.loads((ROOT / 'data/version.json').read_text())
VERSION = VERSION_CONFIG['version'].removeprefix('v')

parser = argparse.ArgumentParser(
    description='导入资源、（可选）跑隔离测试、导出 macOS/Windows 产物。')
parser.add_argument('--platform', choices=['all', 'macos', 'windows', 'none'], default='all',
                    help='导出目标平台；none 表示只导入不导出（用于验证脚本本身）')
parser.add_argument('--export-only', '--skip-tests', dest='export_only', action='store_true',
                    help='跳过测试，只做导入 + 导出（用户只需要 DMG/EXE 时用它）')
args = parser.parse_args()

def find_godot() -> str:
    configured = os.environ.get('EMBERWATCH_GODOT')
    if configured:
        return configured
    for name in ['godot', 'godot4']:
        found = shutil.which(name)
        if found:
            return found
    mac = '/Applications/Godot.app/Contents/MacOS/Godot'
    if Path(mac).exists():
        return mac
    sys.exit('找不到 Godot：设置 EMBERWATCH_GODOT 为 Godot 可执行文件路径')

def find_git() -> str:
    candidates = []
    configured = os.environ.get('EMBERWATCH_GIT')
    if configured:
        candidates.append(configured)
    found = shutil.which('git')
    if found:
        candidates.append(found)
    candidates += ['/opt/homebrew/bin/git', '/usr/local/bin/git']
    for path in candidates:
        try:
            probe = subprocess.run([path, '--version'], text=True, capture_output=True)
        except OSError:
            continue
        if probe.returncode == 0:
            return path
    sys.exit('找不到可用的 git：设置 EMBERWATCH_GIT（Apple 自带 git 需要先接受 Xcode 许可）')

def git_meta(*arguments) -> str:
    """取 Git 元数据；非零返回立即终止构建（不写假 commit/dirty）。"""
    result = subprocess.run([git, *arguments], cwd=ROOT, text=True, capture_output=True)
    if result.returncode != 0:
        sys.exit(f"git {' '.join(arguments)} 失败（返回 {result.returncode}）：构建记录无法标注真实 commit/dirty，停止构建。\n{result.stderr.strip()}")
    return result.stdout.strip()

git = find_git()
# 版本来源必须在任何构建动作之前确定。
revision = git_meta('rev-parse', 'HEAD')
if not re.fullmatch(r'[0-9a-fA-F]{40}', revision):
    sys.exit('git rev-parse HEAD 返回了非提交哈希：' + revision)
dirty = bool(git_meta('status', '--porcelain'))
print(f'git 元数据 OK：commit {revision[:10]}，工作区{"有未提交改动" if dirty else "干净"}')

godot = find_godot()
out = ROOT / 'builds'
out.mkdir(exist_ok=True)

def run(label: str, command: list, allow_retry: bool = False) -> str:
    """跑一条构建命令；日志留在 builds/<label>.log；返回输出。"""
    result = subprocess.run(command, cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    (out / (label + '.log')).write_text(result.stdout)
    if allow_retry and 'ERROR:' in result.stdout:
        # 首次导入会因为字体尚未导入而报错：再跑一次即可（项目约定）。
        result = subprocess.run(command, cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        (out / (label + '.log')).write_text(result.stdout)
    if result.returncode or 'SCRIPT ERROR:' in result.stdout or 'ERROR:' in result.stdout:
        print(result.stdout)
        sys.exit(f'{label} 失败，请查看 builds/{label}.log')
    print(f'{label} OK')
    return result.stdout

# ---------------- 1. 导入 ----------------
run('import', [godot, '--headless', '--path', str(ROOT), '--editor', '--import', '--quit'], allow_retry=True)

# ---------------- 2. 测试（默认；只在隔离环境跑一次） ----------------
if args.export_only:
    print('跳过测试（--export-only）：不运行任何 tests/*.gd')
else:
    print('机制测试：tools/test_isolated.py（临时项目副本 + 独立 user://，含 runtime_freeze）')
    run('isolated-tests', [sys.executable, str(ROOT / 'tools/test_isolated.py')])
    if 'RESULT: PASS' not in (out / 'isolated-tests.log').read_text():
        sys.exit('隔离测试没有返回 RESULT: PASS，请查看 builds/isolated-tests.log')

# 构建前要求当前正式导航与单一版本来源通过只读检查。
run('release-source-audit',[sys.executable,str(ROOT/'tools/check_release_sources.py')])

# ---------------- 3. 导出 ----------------
files = []
for platform, preset, suffix in [('macos', 'macOS', 'dmg'), ('windows', 'Windows Desktop', 'exe')]:
    if args.platform not in ['all', platform]:
        continue
    folder = out / platform
    folder.mkdir(exist_ok=True)
    artifact = folder / f'Emberwatch-v{VERSION}-{platform}{"-x64" if platform == "windows" else ""}.{suffix}'
    run('export-' + platform, [godot, '--headless', '--path', str(ROOT), '--export-release', preset, str(artifact)])
    if not artifact.is_file() or artifact.stat().st_size < 1_000_000:
        sys.exit('导出文件缺失/异常')
    files.append(artifact)

# ---------------- 4. 记录 ----------------
manifest = {
    'version': VERSION,
    'release_data_generation': VERSION_CONFIG['release_data_generation'],
    'commit': revision,
    'dirty': dirty,
    'godot': subprocess.check_output([godot, '--version'], text=True).strip(),
    'macos_signing': 'ad-hoc; not notarized',
    'windows_signing': 'unsigned',
    'windows_runtime_test': 'not performed on macOS',
    'tests': 'skipped (--export-only)' if args.export_only else 'tools/test_isolated.py (sandboxed, incl. runtime_freeze)',
    'assets': []
}
checksum = []
for artifact in files:
    digest = hashlib.sha256(artifact.read_bytes()).hexdigest()
    manifest['assets'].append({'file': artifact.name, 'size': artifact.stat().st_size, 'sha256': digest})
    checksum.append(f'{digest}  {artifact.name}')
(out / 'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n')
(out / 'SHA256SUMS.txt').write_text('\n'.join(checksum) + '\n')
print('产物在 builds/，记录为 manifest.json 和 SHA256SUMS.txt')
