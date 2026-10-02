#!/usr/bin/env python3
"""发布附件下载前的身份/标签/资产预检；无论成功失败都留下四种诊断文件。"""
import argparse
import json
import re
import subprocess
from pathlib import Path

REPO = 'Frees-Ling/Emberwatch'
class PreflightError(RuntimeError):
    pass

def command(*args):
    result = subprocess.run(['gh', *args], text=True, capture_output=True, encoding='utf8', errors='replace')
    if result.returncode:
        raise PreflightError(' '.join(args[:3]) + ': ' + result.stderr.strip())
    return result.stdout

def mask(text):
    return re.sub(r'(?:gh[pousr]_[A-Za-z0-9_]+|github_pat_[A-Za-z0-9_]+|sk-[A-Za-z0-9_-]+)', '[REDACTED]', text)

def release(tag):
    if not re.fullmatch(r'v\d+\.\d+\.\d+', tag):
        raise PreflightError('TAG_FORMAT: 标签必须是 v巨大更新.功能更新.Bug修复')
    try:
        ref = json.loads(command('api', f'repos/{REPO}/git/ref/tags/{tag}'))
    except PreflightError as exc:
        raise PreflightError(f'TAG_OR_ACCESS: 无法读取 {tag}；检查仓库身份、标签存在与令牌权限；{exc}') from exc
    # CLI摘要供审阅；REST同时确认草稿可见性和资产上传state，不猜邮件原因。
    try:
        summary = json.loads(command('release', 'view', tag, '--repo', REPO, '--json', 'tagName,name,isDraft,isPrerelease,assets,url'))
        records = json.loads(command('api', '--paginate', '--slurp', f'repos/{REPO}/releases?per_page=100'))
        actual = next((r for page in records for r in page if r['tag_name'] == tag), None)
        if actual is None:
            raise PreflightError('不存在可见Release')
    except PreflightError as exc:
        raise PreflightError(f'RELEASE_OR_DRAFT_ACCESS: Tag {tag} 存在，但Release不可见；草稿需contents:write/推送权限；{exc}') from exc
    sha = ref['object']['sha']
    if ref['object']['type'] == 'tag':
        sha = json.loads(command('api', f'repos/{REPO}/git/tags/{sha}'))['object']['sha']
    return {'summary': summary, 'assets': actual['assets'], 'tag_commit': sha}

def expected_names(tag):
    return [f'Emberwatch-{tag}-windows-x64.exe', f'Emberwatch-{tag}-macos.dmg',
            f'Emberwatch-{tag}-source.zip', f'Release-report-{tag}.md', 'manifest.json', 'SHA256SUMS.txt']

def preflight(tag, previous, folder, download=False):
    folder.mkdir(parents=True, exist_ok=True)
    report = {'repository': REPO, 'current_tag': tag, 'previous_tag': previous, 'status': 'failed', 'releases': {}}
    errors = []
    listings = []
    # 初始化后任意gh失败都不会导致Artifact为空。
    for name, value in [('gh-auth-status.txt', '认证未执行\n'), ('release-assets.txt', '资产未读取\n'), ('failure-summary.txt', '预检尚未完成\n')]:
        (folder/name).write_text(value, encoding='utf8')
    try:
        try:
            auth = command('auth', 'status')
            # auth status在部分版本输出stderr；重新采集且遮蔽所有Token行。
            r = subprocess.run(['gh', 'auth', 'status'], capture_output=True, text=True)
            (folder/'gh-auth-status.txt').write_text(mask(r.stdout+r.stderr), encoding='utf8')
        except PreflightError as exc:
            (folder/'gh-auth-status.txt').write_text(mask(str(exc)), encoding='utf8')
            raise PreflightError('AUTH: GitHub认证不可用；' + str(exc)) from exc
        for label, current_tag in [('current', tag), ('previous', previous)]:
            record = release(current_tag)
            report['releases'][label] = record
            assets = record['assets']
            names = [a['name'] for a in assets]
            listings.append(f'[{label}] {current_tag} draft={record["summary"]["isDraft"]}\n' + '\n'.join(f'{a["name"]}\tsize={a["size"]}\tstate={a["state"]}\tdigest={a.get("digest")}' for a in assets))
            required = expected_names(tag) if label == 'current' else [f'Emberwatch-{previous}-windows-x64.exe']
            for name in required:
                if name not in names:
                    case = next((n for n in names if n.lower() == name.lower()), None)
                    errors.append(f'ASSET_CASE: 预期 {name}，实际 {case}' if case else f'ASSET_MISSING: {current_tag} 缺 {name}；先上传全部附件再触发CI')
            for a in assets:
                if a['name'] in required and (a['state'] != 'uploaded' or a['size'] <= 0):
                    errors.append(f'ASSET_INCOMPLETE: {current_tag}/{a["name"]} 上传未完成')
            if label == 'previous' and record['summary']['isDraft']:
                errors.append('PREVIOUS_DRAFT: 上一版必须已公开发布')
        if errors:
            raise PreflightError('\n'.join(errors))
        if download:
            try:
                command('release', 'download', tag, '--repo', REPO, '--pattern', f'Emberwatch-{tag}-windows-x64.exe', '--pattern', 'manifest.json', '--dir', str(folder), '--clobber')
                old = folder/'previous'; old.mkdir(exist_ok=True)
                command('release', 'download', previous, '--repo', REPO, '--pattern', f'Emberwatch-{previous}-windows-x64.exe', '--dir', str(old), '--clobber')
            except PreflightError as exc:
                raise PreflightError('DOWNLOAD: Preflight通过但实际下载失败；'+str(exc)) from exc
            manifest = json.loads((folder/'manifest.json').read_text(encoding='utf8'))
            if manifest['commit'] != report['releases']['current']['tag_commit'] or manifest['version'] != tag[1:]:
                raise PreflightError('MANIFEST_SOURCE: 附件manifest来源与冻结Tag或版本不一致')
        report['status'] = 'passed'
        errors.clear()
    except (PreflightError, OSError, ValueError, KeyError) as exc:
        errors = [mask(str(exc))]
    finally:
        report['errors'] = errors
        (folder/'release-assets.txt').write_text('\n\n'.join(listings) or '未能读取资产；见failure-summary.txt', encoding='utf8')
        (folder/'failure-summary.txt').write_text('\n'.join(errors) if errors else 'PASS：仓库、认证、当前/上一标签与精确附件预检通过。', encoding='utf8')
        (folder/'release-preflight.json').write_text(json.dumps(report, ensure_ascii=False, indent=2)+'\n', encoding='utf8')
    for error in errors:
        print('::error::' + error.replace('\n', '%0A'))
    return not errors

def main():
    from project_identity import require_root
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--tag', required=True); p.add_argument('--previous', required=True)
    p.add_argument('--folder', type=Path, default=Path('builds/ci')); p.add_argument('--download', action='store_true')
    a = p.parse_args()
    try:
        require_root()
    except (Exception, SystemExit) as exc:
        a.folder.mkdir(parents=True, exist_ok=True)
        detail = mask('ROOT_IDENTITY: ' + str(exc))
        (a.folder/'release-preflight.json').write_text(json.dumps({'status':'failed','errors':[detail]},ensure_ascii=False,indent=2),encoding='utf8')
        (a.folder/'gh-auth-status.txt').write_text('未执行认证：工程身份预检失败',encoding='utf8')
        (a.folder/'release-assets.txt').write_text('未读取资产：工程身份预检失败',encoding='utf8')
        (a.folder/'failure-summary.txt').write_text(detail,encoding='utf8')
        print('::error::' + detail.replace('\n','%0A'))
        raise SystemExit(1)
    raise SystemExit(0 if preflight(a.tag, a.previous, a.folder, a.download) else 1)
if __name__ == '__main__':
    main()
