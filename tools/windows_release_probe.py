#!/usr/bin/env python3
"""仅在干净Windows CI主机运行真实Release EXE；不在开发者存档中造测试数据。"""
import argparse,hashlib,json,os,re,subprocess,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser();p.add_argument('--folder',required=True);args=p.parse_args()
    if sys.platform!='win32' or os.environ.get('GITHUB_ACTIONS')!='true':raise SystemExit('只能在Windows GitHub Actions隔离主机运行')
    folder=Path(args.folder);meta=json.loads((folder/'manifest.json').read_text(encoding='utf8'))
    entry=next(x for x in meta['assets'] if x['file'].endswith('.exe'));exe=folder/entry['file']
    digest=hashlib.sha256(exe.read_bytes()).hexdigest()
    assert digest==entry['sha256'] and exe.stat().st_size==entry['size'],'下载的EXE与发布清单不符'
    root=Path(os.environ['APPDATA'])/'Godot/app_userdata/余烬守夜人 · Emberwatch'
    assert not root.exists(),'CI主机必须没有游戏数据'
    old_exe=next((folder/'previous').glob('*.exe'))
    old_log=folder/'windows-old-boot.txt'
    old_tag=json.loads((folder/'release-preflight.json').read_text(encoding='utf8'))['previous_tag']
    old_args=['--headless','--log-file',str(old_log.resolve())]
    old_args+=['--','--release-smoke-exit'] if tuple(map(int,old_tag[1:].split('.'))) >= (0,10,0) else ['--quit-after','180']
    old_run=subprocess.run([str(old_exe.resolve()),*old_args],capture_output=True,text=True,encoding='utf8',errors='replace',timeout=90)
    assert old_run.returncode==0 and root.exists(),'旧版真实启动失败'
    old_text=old_log.read_text(encoding='utf8');assert 'SCRIPT ERROR' not in old_text,'旧版脚本启动报错'
    old_errors=re.findall(r'^ERROR:.*$',old_text,re.M)
    assert all(re.fullmatch(r'ERROR: [0-9]+ resources still in use at exit.*',x) for x in old_errors),'旧版有非强制退出诊断'
    # 旧版无专用正常退出参数；强制引擎退出的资源诊断如实保留，不当作本期通过。

    old=['story.cfg','achievements.cfg','run-v08.save','run-v08.save.bak','discovery.cfg','audio.cfg','updates.cfg','debug-backup/old.cfg','domains/debug/old.cfg','domains/release/old.save']
    for name in old:
        target=root/name;target.parent.mkdir(parents=True,exist_ok=True);target.write_text('legacy sentinel')
    (root/'release-generation.cfg').write_text('[release]\ngeneration="legacy-preflight-generation"\n',encoding='utf8')
    def boot(name):
        r=subprocess.run([str(exe.resolve()),'--headless','--log-file',str((folder/name).resolve()),'--','--release-smoke-exit'],capture_output=True,text=True,encoding='utf8',errors='replace',timeout=90)
        output=r.stdout+r.stderr+((folder/name).read_text(encoding='utf8') if (folder/name).exists() else '');(folder/name).write_text(output,encoding='utf8')
        assert r.returncode==0,(r.returncode,output)
        assert not re.search(r'SCRIPT ERROR|^ERROR:',output,re.M),output
        assert 'domain=release developer_tools=false' in output,'Release包必须拒绝开发面板'
        assert meta['release_data_generation'] in (root/'release-generation.cfg').read_text(encoding='utf8')
    boot('windows-first-boot.txt')
    assert not any((root/name).exists() and (root/name).read_text(encoding='utf8',errors='replace')=='legacy sentinel' for name in old),'旧档未清零'
    sentinel=root/'domains/release/same-generation.keep';sentinel.write_text('new player')
    boot('windows-second-boot.txt');assert sentinel.read_text()=='new player','同世代错误地清零'
    result={'platform':'Windows native GitHub Actions','artifact':entry['file'],'sha256':digest,'source_commit':meta['commit'],'generation':meta['release_data_generation'],'previous_tag':old_tag,'previous_native_boot':True,'old_forced_exit_resource_diagnostics':old_errors,'old_data_removed':True,'same_generation_preserved':True,'developer_panel_disabled':True,'script_errors':0,'errors':0,'status':'passed'}
    (folder/'windows-native.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf8');print(json.dumps(result,ensure_ascii=False))
if __name__=='__main__':main()
