#!/usr/bin/env python3
"""构建前核对实际版本、编译数值、预算、素材和正式文档入口。只读，不重写历史。"""
import hashlib,json,re
from pathlib import Path
from rebuild_encounter_baselines import compile_baselines
ROOT=Path(__file__).resolve().parents[1]
def main():
    meta=json.loads((ROOT/'data/version.json').read_text());notes=json.loads((ROOT/'data/release_notes.json').read_text());version=meta['version'];short=version.removeprefix('v')
    assert re.fullmatch(r'v\d+\.\d+\.\d+',version)
    assert notes['version']==version and notes['title']==meta['title']
    assert meta['release_data_generation'].startswith(version+'-')
    presets=(ROOT/'export_presets.cfg').read_text()
    for match in re.finditer(r'application/(?:short_version|version|file_version|product_version)="([^"]+)"',presets):assert match[1]==short,match[0]
    assert f'Emberwatch-{version}-macos.dmg' in presets and f'Emberwatch-{version}-windows-x64.exe' in presets
    baselines=json.loads((ROOT/'data/encounter_baselines.json').read_text());assert baselines==compile_baselines(),'章幕表与源数据不一致，先重新编译'
    assert len(baselines['acts'])==126
    budgets=json.loads((ROOT/'data/runtime_budgets.json').read_text());assert all(v>0 for k,v in budgets.items() if isinstance(v,(int,float)))
    audio=json.loads((ROOT/'data/audio.json').read_text())
    for value in audio['music'].values():assert (ROOT/value.removeprefix('res://')).exists(),value
    index=json.loads((ROOT/'docs/index-manifest.json').read_text());assert index['version']==version and not any(index[x] for x in ['unregistered','missing_navigation','broken_links'])
    required=meta.get("required_documents") or [f'docs/releases/{version}.md',f'docs/plans/{version}-真实游玩反馈实现清单.md',f'docs/learning/游戏玩法完整指南-{version}.md',f'docs/design/战场可读性与开发工具-{version}.md']
    registered={x['path'] for x in index['files'] if x['registered']}
    assert set(required)<=registered,'当前版本文档必须正式登记'
    # 同一正文的副本用于排查；历史原稿/索引可以有合法重复，不擅自删除。
    duplicates={}
    for entry in index['files']:duplicates.setdefault(entry['sha256'],[]).append(entry['path'])
    report={'version':version,'generation':meta['release_data_generation'],'baselines':126,'code_files':index['code_files'],'functions':index['functions'],'unregistered':0,'broken_links':0,'identical_document_groups':[v for v in duplicates.values() if len(v)>1],'status':'passed'}
    print(json.dumps(report,ensure_ascii=False,indent=2))
if __name__=='__main__':main()
