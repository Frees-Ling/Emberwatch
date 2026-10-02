#!/usr/bin/env python3
"""验证失败分类和四证据finally；模拟明确的云端响应，不冒充真实CI。"""
import json
from pathlib import Path
import tempfile
from unittest.mock import patch
import release_preflight as probe

def record(tag, names=None, draft=False):
    return {'summary': {'isDraft':draft}, 'tag_commit':'1'*40,
            'assets':[{'name':name,'size':10,'state':'uploaded','digest':'sha256:abc'} for name in (names or probe.expected_names(tag))]}
def main():
    cases = [
        ('pass', record('v0.11.0'), record('v0.10.0'), True, ''),
        ('missing', record('v0.11.0',['manifest.json']),record('v0.10.0'),False,'ASSET_MISSING'),
        ('case',record('v0.11.0',[n.replace('windows-x64.exe','Windows-x64.exe') for n in probe.expected_names('v0.11.0')]),record('v0.10.0'),False,'ASSET_CASE'),
        ('previous-draft',record('v0.11.0'),record('v0.10.0',draft=True),False,'PREVIOUS_DRAFT'),
    ]
    checks=0
    with tempfile.TemporaryDirectory(prefix='emberwatch-preflight-') as temp:
        for label,current,previous,success,error in cases:
            folder=Path(temp)/label
            with patch.object(probe,'release',side_effect=[current,previous]),patch.object(probe,'command',return_value='authenticated'),patch.object(probe.subprocess,'run') as run:
                run.return_value.stdout='authenticated';run.return_value.stderr='';run.return_value.returncode=0
                assert probe.preflight('v0.11.0','v0.10.0',folder)==success
            for name in ['gh-auth-status.txt','release-assets.txt','failure-summary.txt','release-preflight.json']:
                assert (folder/name).exists() and (folder/name).stat().st_size>0;checks+=1
            report=json.loads((folder/'release-preflight.json').read_text())
            assert report['status']==('passed' if success else 'failed');checks+=1
            if error:assert error in (folder/'failure-summary.txt').read_text();checks+=1
        folder=Path(temp)/'auth'
        with patch.object(probe,'command',side_effect=probe.PreflightError('token ghp_exampleSecret is invalid')):
            assert not probe.preflight('v0.11.0','v0.10.0',folder)
        assert 'ghp_exampleSecret' not in (folder/'gh-auth-status.txt').read_text();checks+=1
        assert 'AUTH' in (folder/'failure-summary.txt').read_text();checks+=1
    print(f'PASS: release preflight {checks} diagnostic checks; mocked responses, not native CI')
if __name__=='__main__':main()
