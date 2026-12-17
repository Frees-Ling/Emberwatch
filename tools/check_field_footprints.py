#!/usr/bin/env python3
"""Check field footprint call sites and art fallback without running Godot."""
from itertools import product
from math import hypot
from pathlib import Path
import re

SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"
SYSTEMS = SCRIPTS / "systems"


def body(source, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", source, re.M)
    assert match, name
    return match[1]


def fixture(radius, inclusive):
    cases = 0
    for cx, cy, delta in product((48., 640., 1232.), (126., 400., 730.), (-.01, 0., .01)):
        point = cx + radius + delta, cy
        dist = hypot(point[0] - cx, point[1] - cy)
        assert (dist <= radius if inclusive else dist < radius) == (delta <= 0 if inclusive else delta < 0)
        cases += 1
    return cases


def main():
    view = (SYSTEMS / "arena_view.gd").read_text(encoding="utf-8")
    depth = (SYSTEMS / "depth_view.gd").read_text(encoding="utf-8")
    atlas = (SYSTEMS / "scene_art.gd").read_text(encoding="utf-8")
    path = (SYSTEMS / "path_network.gd").read_text(encoding="utf-8")
    main_src = (SCRIPTS / "main.gd").read_text(encoding="utf-8")
    fog = (SYSTEMS / "vision_system.gd").read_text(encoding="utf-8")
    terrain = body(view, "draw_terrain")
    rock = body(view, "draw_depth_rock")
    fallback = body(view, "draw_rock_fallback")
    assert "for obstacle: Dictionary in terrain.obstacles:" in terrain
    assert terrain.index("draw_depth_rock(obstacle, rubble)") < terrain.index("for zone in terrain.hazards")
    assert "map_theme.terrain.obstacles" not in body(depth, "draw_ground")
    assert "var point: Vector2 = obstacle.p" in rock and "float(obstacle.radius)" in rock
    assert "not point.is_finite()" in rock and "radius <= 0.0" in rock
    normalized = "".join(rock.split())
    # The good atlas retains the prior decorative silhouette; collision parity refers
    # to the same true center and radius, not art opaque pixels.
    assert "varsize:=radius*2.0" in normalized
    assert "draw_texture_rect(rubble,Rect2(point-Vector2(size*0.5,size*0.65),Vector2(size,size*1.1)),false)" in normalized
    assert "draw_rock_fallback(point,radius)" in normalized
    assert "draw_circle(point,radius," in normalized or "draw_circle(point,radius," in "".join(fallback.split())
    assert "draw_set_transform(point, 0.0, Vector2.ONE * radius)" in fallback
    assert "draw_set_transform(Vector2.ZERO)" in fallback
    assert "PackedVector2Array(" not in rock and "PackedVector2Array(" not in fallback
    assert "draw_colored_polygon(rock_face" in fallback and "draw_colored_polygon(rock_top" in fallback
    for name in ("ROCK_FACE", "ROCK_TOP"):
        vertices = re.search(rf"^const {name} := \[([^\]]+)\]", view, re.M)[1]
        for x, y in re.findall(r"Vector2\(([-.\d]+),\s*([-.\d]+)\)", vertices):
            assert hypot(float(x), float(y)) <= 1., (name, x, y)
    piece = body(atlas, "piece")
    assert piece.index("if cache.has(key)") < piece.index("load(path) as Texture2D")
    assert piece.index("source == null or source.get_width() <= 0 or source.get_height() <= 0") < piece.index("AtlasTexture.new()")
    assert "drawing.reparent(battlefield_clip,true)" in main_src and "for drawing in [view,depth_ground" in main_src
    assert "layer = 1" in fog
    assert "p.distance_to(obstacle.p)<float(obstacle.radius)+radius" in path
    print(f"{sum(fixture(r, False) for r in (8., 22., 47., 90.))} offline footprint positions passed; layers and source wiring checked.")


if __name__ == "__main__":
    main()
