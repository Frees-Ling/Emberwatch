#!/usr/bin/env python3
"""Offline PNG/manifest checks. Distinct cells do not prove animation quality."""
import argparse
import hashlib
import json
from pathlib import Path
import struct
import sys
import zlib

ROOT = Path(__file__).resolve().parents[1]
CELL = 128
EXPECTED = {"lan": (3, 4, 4, 2, 3, 3, 3, 2),
            "crawler": (3, 4, 4, 2, 3, 3), "runner": (3, 4, 4, 2, 3, 3)}


def decode(path):
    content = path.read_bytes()
    assert content[:8] == b"\x89PNG\r\n\x1a\n", path
    cursor = 8
    blocks = []
    rgba = stride = h = w = None
    done = False
    while cursor + 12 <= len(content):
        size, = struct.unpack_from(">I", content, cursor)
        kind = content[cursor + 4:cursor + 8]
        part = content[cursor + 8:cursor + 8 + size]
        assert len(part) == size and cursor + 12 + size <= len(content)
        crc, = struct.unpack_from(">I", content, cursor + 8 + size)
        assert zlib.crc32(kind + part) == crc, (path, kind)
        cursor += size + 12
        if kind == b"IHDR":
            w, h, depth, rgba, comp, filt, interlace = struct.unpack(">IIBBBBB", part)
            assert (depth, rgba, comp, filt, interlace) == (8, 6, 0, 0, 0), (path, "must be non-interlaced RGBA8")
            assert w == 512 and h in (768, 1024), (path, w, h)
            stride = w * 4
        if kind == b"IDAT":
            blocks.append(part)
        if kind == b"IEND":
            done = True
            break
    assert done and rgba == 6 and blocks and cursor == len(content), path
    packed = zlib.decompress(b"".join(blocks))
    assert len(packed) == h * (stride + 1)
    rows = []
    prior = bytearray(stride)
    for y in range(h):
        at = y * (stride + 1)
        kind = packed[at]
        assert 0 <= kind <= 4
        row = bytearray(packed[at + 1:at + 1 + stride])
        for i in range(stride):
            left = row[i - 4] if i >= 4 else 0
            up = prior[i]
            corner = prior[i - 4] if i >= 4 else 0
            if kind == 1: value = left
            elif kind == 2: value = up
            elif kind == 3: value = (left + up) // 2
            elif kind == 4:
                ref = left + up - corner
                value = min((left, up, corner), key=lambda x: abs(ref - x))
            else: value = 0
            row[i] = (row[i] + value) & 255
        rows.append(row)
        prior = row
    return rows


def crop(rows, col, y_index):
    start = col * CELL * 4
    return [row[start:start + CELL * 4] for row in rows[y_index * CELL:(y_index + 1) * CELL]]


def check_frames(path, counts, names):
    rows = decode(path)
    assert len(rows) == CELL * len(counts), path
    seen = {}
    grounded, relaxed = [], []
    for row_index, (used, name) in enumerate(zip(counts, names)):
        for col in range(4):
            pixels = crop(rows, col, row_index)
            visible = [(x, y) for y, row in enumerate(pixels)
                       for x in range(CELL) if row[x * 4 + 3] != 0]
            if col >= used:
                assert not visible, (path, name, col, "unused frame is not transparent")
                continue
            silhouette = [(x, y) for x, y in visible if pixels[y][x * 4 + 3] >= 16]
            assert len(silhouette) >= 80, (path, name, col, "no meaningful subject")
            assert all(1 <= x <= 126 and 1 <= y <= 126 for x, y in visible), (
                path, name, col, "nontransparent pixels touch cell edge")
            digest = hashlib.sha256(bytes(chan if pixels[y][x * 4 + 3] else 0
                                          for y, row in enumerate(pixels)
                                          for x in range(CELL)
                                          for chan in row[x * 4:x * 4 + 4])).digest()
            key = name, digest
            assert key not in seen, (path, name, col, "duplicate visible crop in action", seen.get(key))
            seen[key] = col
            bottom = max(y for _, y in silhouette)
            foot_band = [x for x, y in silhouette if y >= bottom - 5]
            foot = round((min(foot_band) + max(foot_band)) / 2, 1), bottom
            if name in {"dash", "dash_air", "death", "die", "hurt", "flinch"}:
                relaxed.append(foot)
            else:
                grounded.append(foot)
    return len(seen), 4 * len(counts) - len(seen), grounded, relaxed



def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kinds", nargs="*", help="Intentional subset; default discovers existing atlases.")
    parser.add_argument("--require-all", action="store_true", help="Require all three atlases.")
    args = parser.parse_args()
    assert all(k in EXPECTED for k in args.kinds), "Unknown atlas actor"
    assert not (args.kinds and args.require_all), "Use explicit actors or --require-all"
    directory = ROOT / "assets/generated/first-watch/animation"
    common = ("idle", "walk", "attack", "hurt")
    actions = {"lan": common + ("dash", "cast", "death", "interact"),
               "crawler": common + ("death", "special"), "runner": common + ("death", "special")}
    paths = {k: directory / f"{k}-actions.png" for k in EXPECTED}
    selected = list(EXPECTED) if args.require_all else (args.kinds or [k for k in EXPECTED if paths[k].is_file()])
    assert selected, "No atlas available; run again after the first actor lands."
    for kind in selected:
        assert paths[kind].is_file(), f"Missing required {kind} atlas"
        filled, clear, grounded, relaxed = check_frames(paths[kind], EXPECTED[kind], actions[kind])
        # Foot-band center is a raster approximation; weapon trails or airborne poses
        # can shift its apparent position, so report the measurements instead of
        # calling them a proof of a stable hand-authored rig.
        hard = [(x, y) for x, y in grounded if not (29 <= x <= 99 and 68 <= y <= 123)]
        assert not hard, (kind, "grounded artwork far away from expected foot pivot (64, 98)", hard)
        print(f"{kind}: {filled} populated / {clear} transparent cells; "
              f"grounded foot x={min(x for x, _ in grounded)}–{max(x for x, _ in grounded)}, "
              f"y={min(y for _, y in grounded)}–{max(y for _, y in grounded)}; "
              f"{len(relaxed)} pose exception cells.")
    loader = ROOT / "scripts/systems/first_watch_animation.gd"
    if not loader.is_file():
        print("Image checks only: loader is not on disk yet.")
        return
    source = loader.read_text(encoding="utf-8")
    assert "128" in source and "SpriteFrames" in source
    print("Loader source present; pixels/crop checks are not evidence of animation playback or art quality.")


if __name__ == "__main__":
    try:
        main()
    except AssertionError as exc:
        print(f"Atlas check failed: {exc}", file=sys.stderr)
        sys.exit(1)
