"""版本来自游戏元数据；当前发布、开发中与历史资料不得互相冒充。"""
import json
import tempfile
import unittest
from pathlib import Path
from docsite import app

class VersionTests(unittest.TestCase):
    def test_metadata_changes_without_restarting_site(self):
        original = app._ROOT
        with tempfile.TemporaryDirectory() as folder:
            try:
                app._ROOT = Path(folder)
                (app._ROOT / "data").mkdir()
                source = app._ROOT / "data/release_notes.json"
                source.write_text(json.dumps({"version": "v1.0.0", "title": "第一版"}))
                self.assertEqual(app.release_info()["version"], "v1.0.0")
                source.write_text(json.dumps({"version": "v0.7.0", "title": "新版"}))
                self.assertIn("v0.7.0", app.version_notice())
                self.assertNotIn("v1.0.0", app.version_notice())
                plan = app._ROOT / "docs/plans/v0.8.0-完整实现清单.md"
                plan.parent.mkdir(parents=True)
                plan.write_text("未发布计划")
                self.assertIn("开发中，尚未发布", app.version_notice())
                source.write_text(json.dumps({"version":"v0.8.1"}))
                self.assertNotIn("下一版",app.version_notice())
                source.write_text(json.dumps({"version":"v0.8.0"}))
                self.assertNotIn("下一版",app.version_notice())
                self.assertIn("当前工程版本",app.version_notice())
                source.write_text(json.dumps({"version": "<script>alert(1)</script>"}))
                self.assertNotIn("<script>", app.version_notice())
                self.assertIn("&lt;script&gt;", app.version_notice())
                source.write_text("invalid")
                self.assertEqual(app.release_info()["version"], "版本未知")
            finally:
                app._ROOT = original

if __name__ == "__main__":
    unittest.main()
