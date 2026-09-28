#!/usr/bin/env python3
"""Build, verify and publish one tagged macOS/Windows release from a clean commit."""

import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def run(*command, capture=False):
    return subprocess.run(command, cwd=ROOT, check=True, text=True, capture_output=capture)


def main():
    notes = json.loads((ROOT / "data/release_notes.json").read_text())
    tag = notes["version"]
    if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        raise SystemExit("更新说明中的版本必须为 vX.Y.Z")
    build_source = (ROOT / "tools/build.py").read_text()
    if f"VERSION = '{tag[1:]}'" not in build_source:
        raise SystemExit("tools/build.py 的 VERSION 与更新说明不一致")
    if run("git", "status", "--porcelain", capture=True).stdout.strip():
        raise SystemExit("工作区有未提交更改；请先验证并提交，再发布")
    branch = run("git", "branch", "--show-current", capture=True).stdout.strip()
    if branch != "main":
        raise SystemExit("只从 main 发布")
    head = run("git", "rev-parse", "HEAD", capture=True).stdout.strip()
    existing_tag = run("git", "tag", "--list", tag, capture=True).stdout.strip()
    if existing_tag and run("git", "rev-list", "-n", "1", tag, capture=True).stdout.strip() != head:
        raise SystemExit("版本标签已指向其他提交；请递增版本")
    if subprocess.run(["gh", "release", "view", tag], cwd=ROOT, capture_output=True).returncode == 0:
        raise SystemExit("该版本已经发布；下一次功能更新请递增版本")
    run(sys.executable, "tools/build.py")
    manifest = json.loads((ROOT / "builds/manifest.json").read_text())
    if manifest["dirty"] or manifest["commit"] != head or len(manifest["assets"]) != 2:
        raise SystemExit("构建清单与当前提交不一致，停止发布")
    artifacts = [ROOT / "builds" / platform / name for platform, name in
                 (("macos", f"Emberwatch-{tag}-macos.dmg"), ("windows", f"Emberwatch-{tag}-windows-x64.exe"))]
    if not all(path.is_file() for path in artifacts):
        raise SystemExit("DMG 或 EXE 构建产物缺失")
    body = ROOT / "docs" / "releases" / (tag + ".md")
    if not body.is_file():
        raise SystemExit(f"缺少发布说明：{body}")
    if not existing_tag:
        run("git", "tag", "-a", tag, "-m", f"Emberwatch {tag}")
        run("git", "push", "origin", tag)
    run("gh", "release", "create", tag, *(str(path) for path in artifacts),
        str(ROOT / "builds/SHA256SUMS.txt"), str(ROOT / "builds/manifest.json"),
        "--title", f"余烬守夜人 {tag}", "--notes-file", str(body), "--prerelease")
    print("发布完成：https://github.com/Frees-Ling/Emberwatch/releases/tag/" + tag)


if __name__ == "__main__":
    main()
