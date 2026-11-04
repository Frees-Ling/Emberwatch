#!/usr/bin/env python3
"""发布前核对实际长时证据与当前运行源码，拒绝短测试、失败日志、过期源码和缺项。"""
import json
import re
from pathlib import Path
from project_identity import require_root
from runtime_fingerprint import fingerprint


def validate(report: dict, mode: str, source: dict, suite_hash: str) -> None:
    """严格检查完整墙钟、场景循环、音频信号、有界资源和隔离运行器证明。"""
    duration = 3600 if mode == 'normal1x' else 1800
    assert report['mode'] == mode, '运行模式不符'
    assert report['required_wall_seconds'] == duration, '短探针不能代替完整验收'
    assert report['actual_wall_seconds'] >= duration, '实际墙钟不足'
    assert report['failures'] == 0 and report['checks'] > duration * 3, '检查失败或没有持续采样'
    assert report['fixture_period_seconds'] == 120, '必须使用正式全流程切换周期'
    assert report['recovery_tests'] >= duration // 300 - 1, '音乐故障注入不足'
    assert len(report['samples']) >= duration // 30 - 2, '实际诊断样本不足'
    assert report['frame_count'] == sum(report['frame_histogram_ms']), '全时长帧分布与计数不一致'
    assert len(report['frame_histogram_ms']) == 500 and report['frame_count'] > duration * 10, '帧统计缺失'
    music = report['music']
    assert music['max_signal_gap_seconds'] < 2 and music['max_silent_seconds'] <= 2, '音乐空白超过2秒'
    assert not music['intentional_silence'], '结束时音乐应可播放'
    assert report['peak']['projectiles'] <= 240 and report['peak']['drops'] <= 180, '资源越过硬预算'
    if mode == 'stress4x':
        assert report['peak']['enemies'] >= 90 and report['peak']['projectiles'] == 240 and report['peak']['drops'] == 180, '未达到高压负载'
    runner = report['runner']
    assert runner['source'] == source and runner['suite_sha256'] == suite_hash, '验收来源已过期'
    assert runner['exit'] == 0 and runner['script_errors'] == 0 and runner['errors'] == 0, '运行器错误'
    assert runner['real_user_hash_unchanged'], '真实玩家数据被改动'
    assert runner['audio_driver_argument'] == 'CoreAudio', '未运行原生音频'


def main() -> None:
    """读取已归档正式证据；只读检查，不替用户勾选任务或修改Release。"""
    import hashlib
    from test_isolated import DEFAULT_SUITES
    root = Path(require_root()['root'])
    assert json.loads((root / 'data/version.json').read_text())['version'] == 'v0.12.0'
    folder = root / 'docs/development/validation'
    source = fingerprint(root)
    suite_hash = hashlib.sha256((root / 'tests/stability_v012.gd').read_bytes()).hexdigest()
    for mode, name in [('normal1x', 'normal'), ('stress4x', 'stress')]:
        validate(json.loads((folder / f'v0.12.0-soak-{name}.json').read_text()), mode, source, suite_hash)
    log = (folder / 'v0.12.0-regression.txt').read_text()
    assert 'RESULT: PASS' in log and 'RESULT: FAIL' not in log and 'SCRIPT ERROR:' not in log
    suites = set(re.findall(r'^\[([^\]]+)\] OK\s+exit=0 script_errors=0 errors=0', log, re.M))
    assert set(DEFAULT_SUITES) <= suites, '全量回归缺少套件'
    print(json.dumps({'status': 'passed', 'source': source, 'regression_suites': len(suites),
                      'normal_seconds': 3600, 'stress4x_seconds': 1800}, ensure_ascii=False))


if __name__ == '__main__':
    main()
