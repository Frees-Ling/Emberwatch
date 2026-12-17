#!/usr/bin/env python3
"""Source and math checks for warning visuals. No Godot invocation."""
from itertools import product
from math import inf, isfinite, nan
from pathlib import Path
import re

SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"
SYSTEMS = SCRIPTS / "systems"


def body(text, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", text, re.M)
    assert match, name
    return match[1]


def main():
    encounter = (SYSTEMS / "encounter_system.gd").read_text(encoding="utf-8")
    terrain = (SYSTEMS / "terrain.gd").read_text(encoding="utf-8")
    arena = (SYSTEMS / "arena_view.gd").read_text(encoding="utf-8")
    queue, ratio, tick = [body(encounter, n) for n in ("queue_warning", "warning_ratio", "tick")]
    assert '"p": point, "radius": radius, "delay": delay, "warning_total": delay' in queue
    assert 'hazard.get("warning_total")' in ratio and 'hazard.get("delay")' in ratio
    assert 'total is float or total is int' in ratio and 'remaining is float or remaining is int' in ratio
    assert 'not is_finite(float(total))' in ratio and 'not is_finite(float(remaining))' in ratio
    assert 'float(total) <= 0.0' in ratio and ratio.count("return -1.0") == 2
    assert 'return clampf(float(remaining) / float(total), 0.0, 1.0)' in ratio
    assert 'hazards[i].delay -= dt' in tick and 'if hazards[i].delay <= 0:' in tick
    assert 'world.combat.explode(world, hazard.p, hazard.radius,' in tick
    warning_secs = body(terrain, "hazard_warning_seconds")
    match = re.search(r'maxf\(([\d.]+),\s*float\(cfg.get\("warn",\s*([\d.]+)\)\)\)', warning_secs)
    floor, default = map(float, match.groups())
    assert (floor, default) == (0.4, 1.8)
    territory = body(terrain, "_tick_hazards")
    assert 'hazard_warning_seconds()' in territory and 'zone.timer = warn' in territory
    assert 'hazard_warning_seconds()' in body(arena, "draw_terrain")
    assert "draw_circle(p, r," in body(arena, "draw_terrain")
    assert 'warning_ratio(hazard)' in arena
    assert "var radius := float(hazard.radius)" in arena
    assert "draw_circle(point, radius," in arena and "draw_arc(point, radius," in arena
    clock = body(arena, "draw_hazard_clock")
    assert "radius - 7.0" in clock and "ratio > 0.0" in clock and "ceilf(remaining * 10.0)" in clock
    assert clock.index("ratio > 0.0") < clock.index("draw_arc(") < clock.index("draw_string(")

    # Old radius/delay pairs intentionally pinned so a presentation refactor cannot tune combat.
    expected = {
        "systems/encounter_system.gd": [(72., 1.4)],
        "systems/campaign_world.gd": [(86., 2.4)],
        "main.gd": [(72., 1.5), (72., 1.3), (65., 1.5)],
        "actors/enemies/chapter_boss.gd": [("zone.radius", 1.6), (90., 2.), (75., 2.4), (72., 2.)],
        "actors/enemies/boss.gd": [(85., 1.8)],
    }
    for name, pairs in expected.items():
        text = (SCRIPTS / name).read_text(encoding="utf-8")
        assert "encounters.hazards.append" not in text
        calls = re.findall(r"queue_warning\((?:(?!\bfunc\b)[^\n])*?,\s*(zone\.radius|[\d.]+),\s*([\d.]+)\)", text)
        actual = [(r if r == "zone.radius" else float(r), float(d)) for r, d in calls]
        assert actual == pairs, (name, actual)

    def preview(total, remaining):
        if not all(type(v) in (int, float) and isfinite(v) for v in (total, remaining)) or total <= 0:
            return -1.
        return max(0., min(1., remaining / total))

    valid = (0.4, 1.3, 1.4, 1.5, 1.6, 1.8, 2.0, 2.4, 4.0)
    count = 0
    for full, fraction in product(valid, (-1., 0., .2, .5, .75, 1., 2.)):
        assert abs(preview(full, full * fraction) - sorted((0., 1., fraction))[1]) < 1e-8
        count += 1
    for malformed in (None, "", "1.4", 0., -1., nan, inf, [], {}):
        assert preview(malformed, 0.5) == -1.
    for malformed in (None, "", "1.4", nan, inf, [], {}):
        assert preview(2.4, malformed) == -1.
    print(f"{count} warning-ratio cases plus legacy/invalid fields and ten fixed caller arguments passed.")


if __name__ == "__main__":
    main()
