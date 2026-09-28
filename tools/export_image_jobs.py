#!/usr/bin/env python3
"""导出缺失素材的批量任务；不访问API，不读取密钥，不覆盖图片。"""
import argparse
import json
from pathlib import Path
import re
ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--include-animations', action='store_true')
args = parser.parse_args()
jobs=[]
for section in re.split(r'\n(?=#{2,3} )', (ROOT/'图片素材提示词.md').read_text()):
 match=re.search(r'(?:保存位置：|放置：)\s*`([^`]+\.png)`',section)
 prompt=re.search(r'(?:详细)?提示词[：:]\s*([\s\S]+)',section)
 if not match or not prompt: continue
 raw=Path(match.group(1))
 path=raw if raw.is_absolute() else ROOT/raw
 if path.exists(): continue
 if 'animations' in path.parts and not args.include_animations: continue
 text=re.sub(r'^>\s?', '',prompt.group(1).strip(),flags=re.M)
 jobs.append({'output':str(path.relative_to(ROOT)), 'prompt':text,'overwrite':False,'needs_transparency':path.stem!='home','status':'awaiting_image_provider'})
folder=ROOT/'builds';folder.mkdir(exist_ok=True)
(folder/'image_jobs.json').write_text(json.dumps({'schema':1,'jobs':jobs},ensure_ascii=False,indent=2)+'\n')
print(f'Exported {len(jobs)} missing image jobs to builds/image_jobs.json; no API calls made.')
