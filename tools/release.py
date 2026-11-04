#!/usr/bin/env python3
"""prepare生成六附件草稿；publish需双平台证据；verify只读云端校验。
先集中测试并提交，再build.py --export-only、native_release_probe.py。
prepare后执行Windows原生验收workflow，取回windows-native.json。
公开版本附件与冻结标签绝不覆盖。
"""
import argparse, hashlib, json, os, re, subprocess, sys, zipfile
from pathlib import Path
from project_identity import require_root
require_root()

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'builds'
REPO='Frees-Ling/Emberwatch'

def run(*args,capture=False):
    env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools') if sys.platform=='darwin' else os.environ.copy()
    # 当前gh身份进行HTTPS推送，绕过不可用的本机SSH密钥代理；只对本次命令生效。
    if args[:2] == ('git', 'push'):
        args = ('git','-c','url.https://github.com/.insteadOf=git@github.com:',
                '-c','credential.helper=','-c','credential.helper=!gh auth git-credential',*args[1:])
    return subprocess.run(args,cwd=ROOT,env=env,check=True,text=True,capture_output=capture)

def api(path):
    return json.loads(run('gh','api',path,capture=True).stdout)

def digest(path):
    with path.open('rb') as stream:return hashlib.file_digest(stream,'sha256').hexdigest()

def release(tag):
    try:return api(f'repos/{REPO}/releases/tags/{tag}')
    except subprocess.CalledProcessError:
        for item in api(f'repos/{REPO}/releases?per_page=100'):
            if item['tag_name']==tag:return item
        raise

def verify(tag,manifest):
    """逐附件核对云端摘要/大小；同时核对冻结标签，不移动历史。"""
    rel=release(tag);actual={a['name']:a for a in rel['assets']}
    expected=manifest['assets']+[{'file':p.name,'size':p.stat().st_size,'sha256':digest(p)} for p in (OUT/'manifest.json',OUT/'SHA256SUMS.txt')]
    assert set(actual)=={a['file'] for a in expected},'附件不完整或有多余文件'
    for item in expected:
        remote=actual[item['file']]
        assert remote['size']==item['size'],item['file']+' 大小不符'
        assert remote.get('digest')=='sha256:'+item['sha256'],item['file']+' 云端摘要不符'
    ref=api(f'repos/{REPO}/git/ref/tags/{tag}')['object']
    if ref['type']=='tag':ref=api(f'repos/{REPO}/git/tags/{ref["sha"]}')['object']
    assert ref['sha']==manifest['commit'],'标签不是构建来源'
    return {'tag':tag,'source_commit':ref['sha'],'draft':rel['draft'],'url':rel['html_url'],'assets':expected,'status':'passed'}

def bundle_report(tag,manifest,windows=None):
    """将源码和实际验收报告补齐为六附件，草稿阶段可补入Windows证据。"""
    mac=json.loads((OUT/f'{tag}-native-macos.json').read_text())
    assert mac['status']=='passed' and mac['generation']==manifest['release_data_generation'] and mac['source_commit']==manifest['commit']
    report=OUT/f'Release-report-{tag}.md'
    report.write_text(f'# 余烬守夜人 {tag} 发布验收\n\n冻结源码：`{manifest["commit"]}`；Godot：{manifest["godot"]}。\n\n'
        f'本期集中技术验收与渲染记录见源码 `docs/development/validation/{tag}-final-acceptance.md`。本期实际墙钟长时运行与原生音频证据见同目录v0.12.0验收记录；自动操作不冒充真人试听或难度评价。\n\n'
        'macOS：真实DMG挂载、签名、版本通过；发行二进制SHA保持原样；临时app副本替换同源码隔离PCK（副本资源封印不同，不改发行二进制），旧世代清零、同世代保留、正式域禁用开发工具通过。配置差异只为玩家目录隔离。\n\n'
        +(f'Windows：GitHub Actions原生运行本次真实EXE，旧版真实启动、全清、同世代保留、开发工具禁用通过。SHA256 `{windows["sha256"]}`。\n\n' if windows else 'Windows：等待草稿附件原生CI，尚未公开。\n\n')
        +f'数据世代：`{manifest["release_data_generation"]}`；更新会清空全部旧玩家数据，同世代保留新进度。\n\n'
        'macOS临时签名、未经公证；Windows未商业签名。自动化不等同真人完整体验、试听和全硬件性能保证。\n',encoding='utf8')
    source=OUT/f'Emberwatch-{tag}-source.zip'
    if source.exists():
        with zipfile.ZipFile(source) as archive:
            if archive.comment.decode('ascii') != manifest['commit']:source.unlink()
    if not source.exists():run('git','archive','--format=zip',f'--prefix=Emberwatch-{tag}/','-o',str(source),manifest['commit'])
    base=[a for a in manifest['assets'] if a['file'].endswith(('.dmg','.exe'))]
    base.extend({'file':p.name,'size':p.stat().st_size,'sha256':digest(p)} for p in (source,report))
    manifest.update(assets=base,macos_native_test=mac,windows_runtime_test=windows or 'pending native CI on draft',tests='current unified isolated regression + rendered pressure + actual 3600s normal/1800s stress4x native-audio soak; evidence in source validation')
    (OUT/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
    (OUT/'SHA256SUMS.txt').write_text(''.join(f'{a["sha256"]}  {a["file"]}\n' for a in base)+f'{digest(OUT/"manifest.json")}  manifest.json\n')

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--phase',choices=['prepare','publish','verify'],default='prepare');parser.add_argument('--windows-evidence',type=Path);parser.add_argument('--previous-tag',default='v0.11.0');parser.add_argument('--dispatch-native',action='store_true');args=parser.parse_args()
    meta=json.loads((ROOT/'data/version.json').read_text());tag=meta['version'];assert re.fullmatch(r'v\d+\.\d+\.\d+',tag)
    manifest=json.loads((OUT/'manifest.json').read_text());assert not manifest['dirty'] and manifest['version']==tag[1:]
    assert manifest['release_data_generation']==meta['release_data_generation']
    if args.phase=='prepare':
        head=run('git','rev-parse','HEAD',capture=True).stdout.strip()
        assert run('git','branch','--show-current',capture=True).stdout.strip()=='main'
        assert not run('git','status','--porcelain',capture=True).stdout.strip(),'必须提交全部变更'
        assert manifest['commit']==head
        run(sys.executable,'tools/check_release_sources.py')
        if tag=='v0.12.0': run(sys.executable,'tools/verify_acceptance_v012.py')
        bundle_report(tag,manifest)
        existing=run('git','tag','--list',tag,capture=True).stdout.strip()
        if existing:assert run('git','rev-list','-n','1',tag,capture=True).stdout.strip()==head
        else:run('git','-c','tag.gpgsign=false','tag','-a',tag,'-m',f'Emberwatch {tag}')
        run('git','push','origin','main',tag)
        paths=[OUT/'macos'/a['file'] if a['file'].endswith('.dmg') else OUT/'windows'/a['file'] if a['file'].endswith('.exe') else OUT/a['file'] for a in manifest['assets']]+[OUT/'manifest.json',OUT/'SHA256SUMS.txt']
        try:rel=release(tag)
        except subprocess.CalledProcessError:
            run('gh','release','create',tag,'--draft','--prerelease','--verify-tag','--title',f'余烬守夜人 {tag}','--notes-file',str(ROOT/f'docs/releases/{tag}.md'));rel=release(tag)
        assert rel['draft'],'公开版本不能覆盖'
        run('gh','release','upload',tag,*(str(p) for p in paths),'--clobber')
    elif args.phase=='publish':
        assert args.windows_evidence,'必须提供Windows原生证据'
        evidence=json.loads(args.windows_evidence.read_text());assert evidence['status']=='passed' and evidence['source_commit']==manifest['commit']
        assert evidence['generation']==manifest['release_data_generation']
        exe=next(a for a in manifest['assets'] if a['file'].endswith('.exe'));assert evidence['sha256']==exe['sha256'] and evidence['developer_panel_disabled']
        assert release(tag)['draft'],'公开版本不能覆盖'
        bundle_report(tag,manifest,evidence)
        run('gh','release','upload',tag,str(OUT/f'Release-report-{tag}.md'),str(OUT/'manifest.json'),str(OUT/'SHA256SUMS.txt'),'--clobber')
        verify(tag,manifest)
        run('gh','release','edit',tag,'--draft=false','--prerelease','--notes-file',str(ROOT/f'docs/releases/{tag}.md'))
    if args.phase=='prepare':
        verify(tag,manifest)
        run(sys.executable,'tools/release_preflight.py','--tag',tag,'--previous',args.previous_tag,'--folder',str(OUT/'ci'))
        if args.dispatch_native:
            run('gh','workflow','run','windows-release.yml','--ref','main','-f',f'tag={tag}','-f',f'previous_tag={args.previous_tag}')
    result=verify(tag,manifest);(OUT/f'{tag}-cloud-verification.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n');print(json.dumps(result,ensure_ascii=False,indent=2))
if __name__=='__main__':main()
