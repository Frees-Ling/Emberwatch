#!/usr/bin/env python3
"""挂载真实DMG，用其发行二进制运行同源码隔离配置PCK；不读取真实玩家目录。
正式包外壳/签名/版本与代码均验收；隔离PCK仅改custom_user_dir_name。
"""
import argparse,ctypes,hashlib,json,os,re,shutil,subprocess,tempfile,uuid
from pathlib import Path
from test_isolated import build_sandbox,find_godot,prepare_project,hash_real_user_data
from project_identity import require_root
require_root()

ROOT=Path(__file__).resolve().parents[1]
def run(args,**kwargs):return subprocess.run(args,check=True,text=True,capture_output=True,**kwargs)
def clone_copy(source, destination):
    """APFS写时复制，修改私有副本不会写回源码；其它文件系统回退普通复制。"""
    libc = ctypes.CDLL(None, use_errno=True)
    if hasattr(libc, 'clonefile') and libc.clonefile(os.fsencode(source), os.fsencode(destination), 0) == 0:
        shutil.copystat(source, destination)
        return destination
    return shutil.copy2(source, destination)

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--dmg',required=True);args=parser.parse_args()
    before=hash_real_user_data();project,sandbox_name=build_sandbox(copy_function=clone_copy);name='EmberwatchNativeProbe-'+uuid.uuid4().hex
    user=Path.home()/'Library/Application Support'/name
    out=ROOT/'builds';mount=Path(tempfile.mkdtemp(prefix='emberwatch-dmg-'));app_copy=Path(tempfile.mkdtemp(prefix='emberwatch-native-app-'));godot=find_godot();mounted=False
    try:
        source=(project/'project.godot').read_text().replace(sandbox_name,name).replace('config/name="EmberwatchTestSandbox"','config/name="余烬守夜人 · Emberwatch"');(project/'project.godot').write_text(source)
        errors,log=prepare_project(godot,project);(out/'native-probe-import.txt').write_text(log);assert errors==0
        pack=project/'isolated.pck';export=run([godot,'--headless','--path',str(project),'--export-pack','macOS',str(pack)])
        assert 'ERROR:' not in export.stdout+export.stderr
        run(['hdiutil','verify',str(Path(args.dmg).resolve())]);run(['hdiutil','attach','-readonly','-nobrowse','-mountpoint',str(mount),str(Path(args.dmg).resolve())]);mounted=True
        app=next(mount.glob('*.app'));info=run(['/usr/libexec/PlistBuddy','-c','Print :CFBundleShortVersionString',str(app/'Contents/Info.plist')]).stdout.strip()
        meta=json.loads((ROOT/'data/version.json').read_text());assert info==meta['version'].removeprefix('v')
        signature=run(['codesign','--verify','--deep','--strict',str(app)]);(out/'macos-signature.txt').write_text(signature.stdout+signature.stderr)
        original_binary=next((app/'Contents/MacOS').iterdir())
        copied=app_copy/app.name
        original_packs=list((app/"Contents/Resources").glob("*.pck"));assert len(original_packs)==1
        shutil.copytree(app,copied,ignore=shutil.ignore_patterns("*.pck"),copy_function=clone_copy)
        shutil.move(pack, copied/"Contents/Resources"/original_packs[0].name)
        # 官方4.7发行模板禁用main-pack路径覆盖；只在临时app内替换隔离配置PCK。
        executable=copied/'Contents/MacOS'/original_binary.name
        assert hashlib.sha256(executable.read_bytes()).hexdigest()==hashlib.sha256(original_binary.read_bytes()).hexdigest()
        user.mkdir(exist_ok=True);old=['story.cfg','achievements.cfg','audio.cfg','discovery.cfg','run-v08.save','run-v08.save.bak','debug-backup/old.save','domains/debug/old.save']
        for filename in old:
            p=user/filename;p.parent.mkdir(parents=True,exist_ok=True);p.write_text('legacy sentinel')
        (user/'release-generation.cfg').write_text('[release]\ngeneration="v0.9.0-r1"\n')
        def boot(filename):
            proc=subprocess.run([str(executable),'--headless','--verbose','--','--release-smoke-exit'],timeout=90,text=True,capture_output=True)
            text=proc.stdout+proc.stderr;(out/filename).write_text(text)
            assert proc.returncode==0,text
            assert not re.search(r'SCRIPT ERROR|^ERROR:',text,re.M),text
            assert 'domain=release developer_tools=false' in text
            assert meta['release_data_generation'] in (user/'release-generation.cfg').read_text()
        boot(meta['version']+'-native-macos-first.txt')
        assert not any((user/x).exists() and (user/x).read_text(errors='replace')=='legacy sentinel' for x in old)
        marker=user/'domains/release/same-generation.keep';marker.write_text('new progress');boot(meta['version']+'-native-macos-second.txt');assert marker.read_text()=='new progress'
        assert before==hash_real_user_data(),'真实玩家数据被改变'
        source_commit=run(['git','rev-parse','HEAD'],cwd=ROOT,env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools')).stdout.strip()
        report={'source_commit':source_commit,'version':meta['version'],'generation':meta['release_data_generation'],'dmg_verified':True,'bundle_version':info,'signature':'ad-hoc verified, not notarized','native_release_binary':True,'isolated_full_code_pack':True,'pack_configuration_delta':'only custom user directory name in physically isolated app copy; resource seal differs only in private copy; original DMG signature verified', 'public_binary_sha256':hashlib.sha256(original_binary.read_bytes()).hexdigest(),'old_data_removed':True,'same_generation_preserved':True,'developer_panel_disabled':True,'real_user_hash_unchanged':True,'script_errors':0,'errors':0,'status':'passed'}
        (out/(meta['version']+'-native-macos.json')).write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n');print(json.dumps(report,ensure_ascii=False))
    finally:
        if mounted:subprocess.run(['hdiutil','detach',str(mount)],capture_output=True)
        shutil.rmtree(project,ignore_errors=True);shutil.rmtree(mount,ignore_errors=True);shutil.rmtree(app_copy,ignore_errors=True);shutil.rmtree(user,ignore_errors=True)
if __name__=='__main__':main()
