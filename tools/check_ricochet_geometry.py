#!/usr/bin/env python3
"""Verify ricochet predicates from GDScript offline; does not invoke Godot."""
import ast
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
SYSTEMS = ROOT / "scripts/systems"
GEOMETRY = SYSTEMS / "ricochet_geometry.gd"
ALLOWED = (ast.Expression, ast.BoolOp, ast.And, ast.Or, ast.Compare,
           ast.Eq, ast.Lt, ast.LtE, ast.Gt, ast.GtE,            ast.Name, ast.Load)
NAMES = {"previous", "target", "low", "high"}


def extract(text):
    helper, predicate = text.split("static func _hit_axis(", 1)
    for axis in ("x", "y"):
        exact = f"int(_hit_axis(previous.{axis}, target.{axis}, low.{axis}, high.{axis}))"
        assert exact in helper, f"Check source vector argument wiring on {axis}"
    assert "var low := bounds.position" in helper and "var high := bounds.end" in helper
    match = re.search(r"^\treturn (.+)$", predicate, re.MULTILINE)
    assert match, f"Cannot find axis predicate in {GEOMETRY.name}"
    tree = ast.parse(match[1].split("#", 1)[0].strip(), mode="eval")
    for node in ast.walk(tree):
        if (not isinstance(node, ALLOWED)
                or isinstance(node, ast.Name) and node.id not in NAMES):
            raise AssertionError(f"Unsupported expression in hit_{axis}: {ast.dump(node)}")
    return compile(tree, str(GEOMETRY), "eval")


def main():
    source = GEOMETRY.read_text(encoding="utf-8")
    condition = extract(source)
    combat = (SYSTEMS / "combat_system.gd").read_text(encoding="utf-8")
    start = combat.index("if bullet.friendly and bullet.bounces > 0:")
    end = combat.index("bullet.life -= dt", start)
    block = combat[start:end]
    assert "hit_axes(previous," in block, "Check actual projectile arrival segment"
    assert block.count("bullet.bounces -= 1") == 1, "Corner must consume one bounce"
    guard = re.search(r"^([ \t]+)if \w+ != Vector2i\.ZERO:\s*$", block, re.MULTILINE)
    assert guard and re.search(rf"^{re.escape(guard[1])}\tbullet\.bounces -= 1\b",
                               block, re.MULTILINE), "Decrement must be in nonzero axis branch"

    minimum, maximum = (-10, 20), (10, 40)
    cases = [
        ("left exact", (0, 30), (-10, 30), (1, 0)),
        ("right exact", (0, 30), (10, 30), (1, 0)),
        ("top exact", (0, 30), (0, 20), (0, 1)),
        ("bottom exact", (0, 30), (0, 40), (0, 1)),
        ("left exit inward", (-10, 30), (-9, 30), (0, 0)),
        ("right exit inward", (10, 30), (9, 30), (0, 0)),
        ("top exit inward", (0, 20), (0, 21), (0, 0)),
        ("bottom exit inward", (0, 40), (0, 39), (0, 0)),
        ("left arrival from outside inward", (-11, 30), (-10, 30), (0, 0)),
        ("right arrival from outside inward", (11, 30), (10, 30), (0, 0)),
        ("top arrival from outside inward", (0, 19), (0, 20), (0, 0)),
        ("bottom arrival from outside inward", (0, 41), (0, 40), (0, 0)),
        ("top-left exact", (0, 30), (-10, 20), (1, 1)),
        ("top-right exact", (0, 30), (10, 20), (1, 1)),
        ("bottom-left exact", (0, 30), (-10, 40), (1, 1)),
        ("bottom-right exact", (0, 30), (10, 40), (1, 1)),
        ("at corner stationary", (10, 40), (10, 40), (0, 0)),
        ("stationary interior", (0, 30), (0, 30), (0, 0)),
        ("depart reflected corner inward", (10, 40), (9, 39), (0, 0)),
        ("glide along wall", (10, 30), (10, 31), (0, 0)),
        ("just inside", (0, 30), (10 - 1e-8, 30), (0, 0)),
        ("strict overshoot", (0, 30), (10 + 1e-8, 30), (1, 0)),
        ("outside stationary remains outside", (11, 30), (11, 30), (1, 0)),
        ("outside returning but still outside", (12, 30), (11, 30), (1, 0)),
    ]
    for name, a, b, expected in cases:
        actual = tuple(int(eval(condition, {"__builtins__": {}},
                                dict(previous=prev, target=dest, low=low, high=high)))
                       for prev, dest, low, high in zip(a, b, minimum, maximum))
        assert actual == expected, f"{name}: {actual} != {expected}"
    print(f"{len(cases)} source-linked ricochet cases passed; corner consumes one bounce.")


if __name__ == "__main__":
    main()
