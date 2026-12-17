#!/usr/bin/env python3
"""Offline checks of the ally guard destination, HUD and world-marker bindings."""
from itertools import product
from math import hypot
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "scripts"


def function(text, name):
    match = re.search(rf"^func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", text, re.M)
    assert match, name
    return match[1]


def main():
    ally = (SCRIPTS / "actors/ally.gd").read_text(encoding="utf-8")
    world = (SCRIPTS / "main.gd").read_text(encoding="utf-8")
    status, goal, tick = [function(ally, name) for name in ("guard_status", "goal_point", "tick")]
    stop = float(re.search(r"^const STOP_DISTANCE := (\d+(?:\.\d+)?)$", ally, re.M)[1])
    assert stop == 6
    assert 'if dead or order != "guard":' in status
    assert "goal_point(world)" in status and "position.distance_to(point) <= STOP_DISTANCE" in status
    assert "goal_point(world)" in tick and "distance > STOP_DISTANCE" in tick
    assert "waypoint" not in status, "Preview must not execute stateful navigation"
    assert "navigation.visible(position, point, radius)" in status, "Do not report arrival through a wall"
    assert "world.ally_order_text()" in (Path(__file__).resolve().parents[1] / "scripts/ui/hud_layer.gd").read_text(), "Live HUD must actually render companion state"
    assert 'guard_point if order == "guard"' in goal
    bounds = re.search(r"return want\.clamp\(world\.ARENA\.position \+ Vector2\.ONE \* \(radius \+ (\d+(?:\.\d+)?)\), world\.ARENA\.end - Vector2\.ONE \* \(radius \+ \1\)\)", goal)
    assert bounds, "Both axes share the source-linked inset"
    inset = float(bounds[1])
    assert 'guard_point = point if order == "guard" else Vector2.ZERO' in function(ally, "set_order")
    toggle = function(world, "toggle_ally_order")
    assert 'ally.set_order("guard", ally_guard_point)' in toggle
    assert 'ally.set_order("follow", Vector2.ZERO)' in toggle
    hud = function(world, "ally_order_text")
    assert 'Keymap.label_for("ally_order")' in hud and "G 切换指令" not in hud
    assert "ally.guard_status(self)" in hud
    assert 'InputMap.action_get_events(action)' in (SCRIPTS / "systems/keymap_text.gd").read_text(encoding="utf-8")
    vision = (SCRIPTS / "systems/vision_system.gd").read_text(encoding="utf-8")
    assert "layer = 1" in vision and "limited_vision.gdshader" in vision
    assert "flare_lights" in (ROOT / "shaders/limited_vision.gdshader").read_text(encoding="utf-8")
    renderer = (SCRIPTS / "systems/arena_view.gd").read_text(encoding="utf-8")
    draw, fog = [function(renderer, name) for name in ("draw_ally_guard_point", "guard_point_visible")]
    assert "draw_ally_guard_point()" in function(renderer, "_draw")
    assert "world.ally.guard_status(world)" in draw and "guard.point" in draw
    assert draw.index("if not guard_point_visible(point):") < draw.index("draw_line(")
    assert "world.vision.effective_radius(world)" in fog and "world.vision.flare_lights" in fog
    assert "inner_radius * inner_radius" in fog and "lit_radius * lit_radius" in fog
    checks = 0
    ax, ay, width, height = map(float, re.search(r"^const ARENA := Rect2\(([^\n]+)\)$", world, re.M)[1].split(","))
    lo, hi = (ax, ay), (ax + width, ay + height)
    for radius, x, y in product((1., 15., 28.), (-5., 48., 600., 1232., 1300.),
                               (0., 126., 400., 730., 800.)):
        point = tuple(max(a + radius + inset, min(v, b - radius - inset))
                      for a, b, v in zip(lo, hi, (x, y)))
        assert all(a + radius + inset <= q <= b - radius - inset for a, b, q in zip(lo, hi, point))
        for dx, dy, expect in ((0., 0., True), (6., 0., True), (0., -6., True),
                               (6.01, 0., False), (6., 6., False)):
            actual_position = (point[0] + dx, point[1] + dy)
            distance = hypot(actual_position[0] - point[0], actual_position[1] - point[1])
            assert (distance <= stop) == expect
            assert (distance > stop) != expect
            checks += 1
    print(f"{checks} offline geometry cases passed; shared goal, HUD binding and fog source checked.")


if __name__ == "__main__":
    main()
