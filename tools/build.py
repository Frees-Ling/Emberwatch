#!/usr/bin/env python3
"""从源码验证并导出；失败不继续；构建日志/校验记录留在 builds/。"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
ROOT = Path(__file__).resolve().parents[1]
VERSION = '0.3.0'
parser = argparse.ArgumentParser()
parser.add_argument('--platform', choices=['all','macos','windows'], default='all')
args = parser.parse_args()
def find_godot():
 configured = os.environ.get('EMBERWATCH_GODOT')
 if configured: return configured
 for name in ['godot','godot4']:
  if shutil.which(name): return shutil.which(name)
 mac = '/Applications/Godot.app/Contents/MacOS/Godot'
 if Path(mac).exists(): return mac
 sys.exit('找不到 Godot：设置 EMBERWATCH_GODOT 为 Godot 可执行文件路径')
godot = find_godot()
def git_meta(*arguments):
 result=subprocess.run(['git',*arguments],cwd=ROOT,text=True,capture_output=True)
 if result.returncode!=0:
  sys.exit(f"git {' '.join(arguments)} 失败（返回 {result.returncode}）：构建记录无法标注真实 commit/dirty，停止构建。\n{result.stderr.strip()}")
 return result.stdout.strip()
# 版本来源必须在任何构建动作之前确定：git 不可用就明确失败，
# 不允许再用 commit='uncommitted' / dirty=false 掩盖来源（例如 /usr/bin/git 因 Xcode 许可返回非零）。
revision=git_meta('rev-parse','HEAD')
dirty=bool(git_meta('status','--porcelain'))
out = ROOT/'builds'
out.mkdir(exist_ok=True)
def run(label, command):
 result = subprocess.run(command,cwd=ROOT,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
 (out/(label+'.log')).write_text(result.stdout)
 if result.returncode or 'SCRIPT ERROR:' in result.stdout or 'ERROR:' in result.stdout:
  print(result.stdout)
  sys.exit(f'{label} 失败，请查看 builds/{label}.log')
 print(label+' OK')
run('import',[godot,'--headless','--path',str(ROOT),'--editor','--import','--quit'])
run('tests',[godot,'--headless','--path',str(ROOT),'--script','tests/smoke.gd'])
if 'PASS:' not in (out/'tests.log').read_text(): sys.exit('测试没有返回 PASS')
run('quit-tests',[godot,'--headless','--path',str(ROOT),'--script','tests/quit_smoke.gd'])
if 'PASS:' not in (out/'quit-tests.log').read_text(): sys.exit('退出检查没有返回 PASS')
run('expansion-tests',[godot,'--headless','--path',str(ROOT),'--script','tests/expansion.gd'])
if 'PASS:' not in (out/'expansion-tests.log').read_text(): sys.exit('扩展检查没有返回 PASS')
run('story-tests',[godot,'--headless','--path',str(ROOT),'--script','tests/story.gd'])
if 'PASS:' not in (out/'story-tests.log').read_text(): sys.exit('剧情与章节图检查没有返回 PASS')
run('achievement-tests',[godot,'--headless','--path',str(ROOT),'--script','tests/achievements.gd'])
if 'PASS:' not in (out/'achievement-tests.log').read_text(): sys.exit('成就检查没有返回 PASS')
# 守灯冻结回归：真实物理帧里跑守灯章节卡/剧情/暂停/升级/换章/死亡重开，
# run() 已经断言输出里 0 SCRIPT ERROR / 0 ERROR，这里再确认返回 PASS。
run('runtime-freeze-tests',[godot,'--headless','--path',str(ROOT),'--script','tests/runtime_freeze.gd'])
if 'PASS:' not in (out/'runtime-freeze-tests.log').read_text(): sys.exit('冻结回归检查没有返回 PASS')
files=[]
for platform,preset,suffix in [('macos','macOS','dmg'),('windows','Windows Desktop','exe')]:
 if args.platform not in ['all',platform]: continue
 folder=out/platform;folder.mkdir(exist_ok=True)
 artifact=folder/f'Emberwatch-v{VERSION}-{platform}{"-x64" if platform=="windows" else ""}.{suffix}'
 run('export-'+platform,[godot,'--headless','--path',str(ROOT),'--export-release',preset,str(artifact)])
 if not artifact.is_file() or artifact.stat().st_size < 1_000_000: sys.exit('导出文件缺失/异常')
 files.append(artifact)
manifest={'version':VERSION,'commit':revision,'dirty':dirty,'godot':subprocess.check_output([godot,'--version'],text=True).strip(),'macos_signing':'ad-hoc; not notarized','windows_signing':'unsigned','windows_runtime_test':'not performed on macOS','assets':[]}
checksum=[]
for artifact in files:
 digest=hashlib.sha256(artifact.read_bytes()).hexdigest()
 manifest['assets'].append({'file':artifact.name,'size':artifact.stat().st_size,'sha256':digest})
 checksum.append(f'{digest}  {artifact.name}')
(out/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
(out/'SHA256SUMS.txt').write_text('\n'.join(checksum)+'\n')
print('产物在 builds/，记录为 manifest.json 和 SHA256SUMS.txt')
