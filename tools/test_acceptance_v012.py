"""发布门禁负例：拒绝不足时长、未达压力、静音、错误、污染及旧源码报告。"""
import copy
from pathlib import Path
import unittest
from unittest.mock import patch
from verify_acceptance_v012 import checked_report, validate


class AcceptanceTest(unittest.TestCase):
    def report(self, mode='normal1x'):
        duration = 3600 if mode == 'normal1x' else 1800
        return {'mode': mode, 'required_wall_seconds': duration, 'actual_wall_seconds': duration + .01,
                'failures': 0, 'checks': duration * 4, 'fixture_period_seconds': 120,
                'recovery_tests': duration // 300 - 1, 'samples': [{}] * (duration // 30),
                'frame_count': duration * 60, 'frame_histogram_ms': [duration * 60] + [0] * 499,
                'music': {'max_signal_gap_seconds': .2, 'max_silent_seconds': .2, 'intentional_silence': False},
                'peak': {'projectiles': 240, 'drops': 180, 'enemies': 96},
                'runner': {'source': {'sha256': 'frozen', 'files': 383}, 'suite_sha256': 'suite',
                           'exit': 0, 'script_errors': 0, 'errors': 0, 'real_user_hash_unchanged': True,
                           'audio_driver_argument': 'CoreAudio'}}

    def test_full_reports(self):
        for mode in ['normal1x', 'stress4x']:
            validate(self.report(mode), mode, {'sha256': 'frozen', 'files': 383}, 'suite')

    def test_reject_invalid_evidence(self):
        cases = [('mode', 'stress4x'), ('required_wall_seconds', 30), ('actual_wall_seconds', 3599.9),
                 ('failures', 1), ('checks', 3), ('fixture_period_seconds', 2), ('recovery_tests', 0),
                 ('samples', []), ('frame_count', 1), ('frame_histogram_ms', [216000])]
        cases += [(('music', k), v) for k, v in [('max_signal_gap_seconds', 2.01), ('max_silent_seconds', 2.01), ('intentional_silence', True)]]
        cases += [(('peak', k), v) for k, v in [('projectiles', 241), ('drops', 181)]]
        cases += [(('runner', k), v) for k, v in [('source', {'sha256': 'old', 'files': 383}),
                    ('suite_sha256', 'old'), ('exit', 1), ('script_errors', 1), ('errors', 1),
                    ('real_user_hash_unchanged', False), ('audio_driver_argument', 'Dummy')]]
        for path, value in cases:
            with self.subTest(path=path):
                report = copy.deepcopy(self.report())
                if isinstance(path, tuple): report[path[0]][path[1]] = value
                else: report[path] = value
                with self.assertRaises(AssertionError): validate(report, 'normal1x', {'sha256': 'frozen', 'files': 383}, 'suite')

    def test_unavailable_or_invalid_report_is_not_evidence(self):
        report = Path("soak.json")
        with patch.object(Path, "read_text", side_effect=FileNotFoundError(2, "missing")):
            with self.assertRaisesRegex(ValueError, "soak.json"):
                checked_report(report)
        for raw in ("{broken", "[]", "null"):
            with self.subTest(raw=raw), patch.object(Path, "read_text", return_value=raw):
                with self.assertRaisesRegex(ValueError, "soak.json"):
                    checked_report(report)
        with patch.object(Path, "read_text", return_value='{"mode": "normal1x"}'):
            self.assertEqual(checked_report(report), {"mode": "normal1x"})

    def test_reject_insufficient_stress(self):
        for key, value in [('enemies', 89), ('projectiles', 239), ('drops', 179)]:
            report = self.report('stress4x'); report['peak'][key] = value
            with self.assertRaises(AssertionError): validate(report, 'stress4x', {'sha256': 'frozen', 'files': 383}, 'suite')


if __name__ == '__main__':
    unittest.main()
