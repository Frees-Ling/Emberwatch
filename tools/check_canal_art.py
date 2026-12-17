#!/usr/bin/env python3
"""Check canal landmark dimensions, SVG compatibility and draw-state source wiring."""
from itertools import product
from math import ceil
import json
from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SYSTEMS = ROOT / "scripts/systems"


def body(text, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", text, re.M)
    assert match, name
    return match[1]


def svg(path, dimensions):
    node = ET.parse(path).getroot()
    assert node.tag.endswith("}svg")
    expected = tuple(dimensions)
    assert tuple(map(float, node.attrib["viewBox"].split())) == (0., 0., *expected), path
    assert tuple(float(node.attrib[a]) for a in ("width", "height")) == expected, path
    forbidden = {"image", "script", "filter", "mask", "text", "foreignObject"}
    assert len(list(node.iter())) > 3
    for elem in node.iter():
        assert elem.tag.rsplit("}", 1)[-1] not in forbidden, (path, elem.tag)
        for k, value in elem.attrib.items():
            assert not k.endswith("href") or value.startswith("#"), (path, value)
            assert "http:" not in value and "https:" not in value, (path, value)


def main():
    campaign = (SYSTEMS / "campaign_world.gd").read_text(encoding="utf-8")
    depth = (SYSTEMS / "depth_view.gd").read_text(encoding="utf-8")
    data = json.loads((ROOT / "data/campaign_v08.json").read_text(encoding="utf-8"))
    fixed = data["regions"]["gate"]["walls"]
    assert fixed == [[320, 220, 26, 170], [880, 470, 26, 165]]
    coordinates = re.search(r"gate\s*=\s*Rect2\(([^)]+)\)", body(campaign, "setup_act"))
    gate = tuple(map(int, coordinates[1].split(",")))
    assert gate == (430, 300, 28, 140)
    tick = body(campaign, "tick")
    assert "walls.append(gate)" in tick and "walls.erase(gate)" in tick
    assert "world.expedition.complete()" in tick

    for name in ("watchstone", "shutter"):
        path = ROOT / f"assets/terrain/gatework/{name}.svg"
        svg(path, (48, 128))

    state = body(depth, "gate_visual_state")
    assert "gate.has_area()" in state
    assert state.index("has_wall") < state.index("seconds > 0")
    for flag in ("opened", "objective_complete", "seconds > 0"):
        assert flag in state
    assert all(f'"{name}"' in state for name in ("none", "blocked", "warning", "clear"))
    assert 'if not gate.has_area(): return &"none"' in state
    assert 'if has_wall: return &"blocked"' in state
    assert 'if not opened and not objective_complete and seconds > 0.0: return &"warning"' in state
    assert state.strip().endswith('return &"clear"')
    walls = body(depth, "draw_wall_footprints")
    assert '== "gate"' in body(depth, 'gatework_region') and 'for wall: Rect2 in world.campaign_world.walls:' in walls
    assert 'if gate_region and wall == world.campaign_world.gate: continue' in walls
    tile = body(depth, "draw_watchstone")
    size = float(re.search(r"ceil\(length / ([\d.]+)\)", tile)[1])
    assert "length * float(i) / float(count)" in tile
    assert "length * float(i + 1) / float(count)" in tile
    assert "Vector2(wall.size.x, finish - start)" in tile
    assert "Vector2(finish - start, wall.size.y)" in tile
    assert "draw_texture_rect(watchstone, tile_rect, false)" in tile
    for x, y, width, height in fixed:
        count = max(1, ceil(height / size))
        tiles = [(x, y + height * i / count, width, height / count) for i in range(count)]
        assert all(a == x and c == width and y <= b <= y + height - d for a, b, c, d in tiles)
        assert tiles[0][1] == y and sum(t[3] for t in tiles) == height
    render = body(depth, "draw_route_gate")
    assert "gate_visual_state(gate, campaign.walls.has(gate), campaign.opened, world.expedition.complete(), campaign.gate_left)" in render
    assert render.index("if not gatework_region():") < render.index("field(5,") < render.index("return") < render.index("gate_visual_state(")
    blocked, open_track = render.split('&"warning", &"clear":', 1)
    assert "draw_texture_rect(shutter, gate, false)" in blocked
    assert "draw_texture_rect" not in open_track and "draw_rect(" not in open_track
    assert "draw_line(" in open_track
    assert "draw_gate_caption(gate," in blocked and "draw_gate_caption(gate," in open_track
    caption = body(depth, "draw_gate_caption")
    assert "world.vision.effective_radius(world)" in caption
    assert caption.index("distance_squared_to(anchor)") < caption.index("draw_string(")
    for area, solid, opened, complete, time in product((False, True), (False, True),
                                                         (False, True), (False, True), (-1, 0, 1)):
        state = ("none" if not area else "blocked" if solid else
                 "warning" if not opened and not complete and time > 0 else "clear")
        assert (state == "blocked") == (area and solid)
        if state == "warning":
            assert area and not (solid or opened or complete) and time > 0
    print("Three collision rectangles, wall tile fit, 48 gate states and two SVGs verified offline.")


if __name__ == "__main__":
    main()
