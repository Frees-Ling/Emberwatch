#!/usr/bin/env python3
"""Apply reviewed DeepSeek narrative fields without touching character balance."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
draft_path = ROOT / "docs" / "research" / "DeepSeek文本草案.json"
profile_path = ROOT / "data" / "characters.json"
drafts = json.loads(draft_path.read_text())["drafts"]
profiles = json.loads(profile_path.read_text())
for profile in profiles:
    narrative = drafts[profile["id"]]
    assert narrative["id"] == profile["id"]
    assert isinstance(narrative["dialogue"], list) and len(narrative["dialogue"]) == 2
    for field in ("intro", "ending"):
        assert isinstance(narrative[field], str) and narrative[field]
        profile[field] = narrative[field]
    profile["dialogue"] = narrative["dialogue"]
profile_path.write_text(json.dumps(profiles, ensure_ascii=False, indent=2) + "\n")
print("Applied 3 DeepSeek character stories")
