#!/usr/bin/env python3
"""版本唯一手写入口data/version.json，其它构建/运行元数据由本工具同步。"""
from pathlib import Path
import json,re
from project_identity import require_root
require_root()

ROOT=Path(__file__).resolve().parents[1]
def sync():
    source=json.loads((ROOT/'data/version.json').read_text()); version=source['version'].removeprefix('v')
    if not re.fullmatch(r'\d+\.\d+\.\d+',version): raise ValueError('版本格式必须为巨大更新.功能更新.Bug修复')
    if not source['release_data_generation'].startswith('v'+version+'-'): raise ValueError('数据世代必须属于当前版本')
    p=ROOT/'data/release_notes.json';d=json.loads(p.read_text());d.update(version=source['version'],title=source['title']);p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
    p=ROOT/'export_presets.cfg';t=p.read_text()
    t=re.sub(r'Emberwatch-v\d+\.\d+\.\d+-','Emberwatch-v'+version+'-',t)
    for key in ['short_version','version','file_version','product_version']:
        t=re.sub(r'(application/'+key+r'=)"[^"]*"',r'\1"'+version+'"',t)
    p.write_text(t)
    print(source['version'],source['release_data_generation'])
if __name__=='__main__':sync()
