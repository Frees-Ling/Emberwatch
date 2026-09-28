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
files=[]
for platform,preset,suffix in [('macos','macOS','dmg'),('windows','Windows Desktop','exe')]:
 if args.platform not in ['all',platform]: continue
 folder=out/platform;folder.mkdir(exist_ok=True)
 artifact=folder/f'Emberwatch-v{VERSION}-{platform}{"-x64" if platform=="windows" else ""}.{suffix}'
 run('export-'+platform,[godot,'--headless','--path',str(ROOT),'--export-release',preset,str(artifact)])
 if not artifact.is_file() or artifact.stat().st_size < 1_000_000: sys.exit('导出文件缺失/异常')
 files.append(artifact)
revision=subprocess.run(['git','rev-parse','HEAD'],cwd=ROOT,text=True,capture_output=True)
status=subprocess.run(['git','status','--porcelain'],cwd=ROOT,text=True,capture_output=True)
manifest={'version':VERSION,'commit':revision.stdout.strip() if revision.returncode==0 else 'uncommitted','dirty':bool(status.stdout.strip()),'godot':subprocess.check_output([godot,'--version'],text=True).strip(),'macos_signing':'ad-hoc; not notarized','windows_signing':'unsigned','windows_runtime_test':'not performed on macOS','assets':[]}
checksum=[]
for artifact in files:
 digest=hashlib.sha256(artifact.read_bytes()).hexdigest()
 manifest['assets'].append({'file':artifact.name,'size':artifact.stat().st_size,'sha256':digest})
 checksum.append(f'{digest}  {artifact.name}')
(out/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
(out/'SHA256SUMS.txt').write_text('\n'.join(checksum)+'\n')
print('产物在 builds/，记录为 manifest.json 和 SHA256SUMS.txt')
