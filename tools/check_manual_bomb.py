#!/usr/bin/env python3
"""Offline source-order and flight interpolation checks for manual detonation."""
import ast
from itertools import product
from pathlib import Path
import re

SYSTEMS = Path(__file__).resolve().parents[1] / "scripts/systems"


def body(text, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", text, re.M)
    assert match, name
    return match[1]


def before(source, a, b):
    assert source.index(a) < source.index(b), (a, b)


def check_flight(expression):
    tree = ast.parse(expression, mode="eval")
    safe = (ast.Expression, ast.Call, ast.BinOp, ast.Name, ast.Load, ast.Constant,
            ast.Div, ast.Sub, ast.Attribute)
    assert all(isinstance(node, safe) for node in ast.walk(tree))
    assert all(node.id in {"clampf", "float", "bomb"} for node in ast.walk(tree)
               if isinstance(node, ast.Name))
    assert all(node.attr in {"flight", "flight_total"} for node in ast.walk(tree)
               if isinstance(node, ast.Attribute))
    code = compile(tree, "<item_system flight progress>", "eval")
    from types import SimpleNamespace
    flight_cases = 0
    for duration, elapsed, start, end in product((.01, .35, .75), (0., .005, .125, .175, .35, .75, 5.),
                                                 ((0., 0.), (1., -2.)), ((0., 0.), (10., 20.))):
        bomb = SimpleNamespace(flight=max(0., duration - elapsed), flight_total=duration)
        t = eval(code, {"__builtins__": {}},
                 dict(clampf=lambda x, lo, hi: min(hi, max(lo, x)), float=float, bomb=bomb))
        position = tuple(a + (b - a) * t for a, b in zip(start, end))
        expected = tuple((a * max(0., duration - elapsed) + b * min(duration, elapsed)) / duration
                         for a, b in zip(start, end))
        assert all(abs(a - b) < 1e-9 for a, b in zip(position, expected))
        if elapsed == 0:
            assert position == start
        if elapsed >= duration:
            assert position == end
        flight_cases += 1
    return flight_cases


def main():
    source = (SYSTEMS / "item_system.gd").read_text(encoding="utf-8")
    use, lookup, position, detonate, tick = [body(source, key) for key in
        ("use", "pending_bomb_for", "bomb_position", "detonate", "tick")]
    assert 'world.state != "playing"' in use and "not owns(id)" in use
    before(use, "not owns(id)", "pending_bomb_for(id)")
    before(use, "pending_bomb_for(id)", "not ready(id)")
    before(use, "pending_bomb_for(id)", "pending_count() >= MAX_ACTIVE_ITEMS")
    before(use, "not ready(id)", "pending.append(")
    manual = use[use.index("pending_bomb_for(id)"):use.index("not ready(id)")]
    assert "detonate(world," in manual and '"early": true' in manual
    before(manual, "detonate(world,", "return true")
    assert "cooldowns[id]" not in manual and "pending.append(" not in manual
    assert "world.player.dead" in use and "fuse > 0.0" in lookup
    assert 'str(bomb.get("item", "")) == id' in lookup and "return bomb" in lookup
    assert use.count("pending.append(") == 1 and 'world.player.position' in use
    assert "bomb_position(bomb)" in detonate
    before(detonate, "pending.erase(bomb)", "world.combat.explode(world, at,")
    assert "world.effects.ring(at," in detonate
    assert "detonate(world, bomb)" in tick
    before(tick, "bomb.fuse = ", "detonate(world, bomb)")
    before(tick, 'bomb["p"] = ', 'if float(bomb.fuse) <= 0.0:')
    assert '"early": false' in tick
    assert "Vector2" in position and "lerp(" in position
    progress = re.search(r"^\tvar progress\b[^=]*=\s*(.+)$", position, re.M)
    assert progress, "Flight test expects the actual bomb_position interpolation fraction"
    supply = body((SYSTEMS / "run_inventory.gd").read_text(encoding="utf-8"), "use_supply")
    assert '"bomb":' in supply and 'supplies[id] -= 1' in supply
    assert 'pending_bomb_for' not in supply and 'pending.append' not in supply
    assert 'current is Vector2 and current.is_finite(): return current' in position
    assert 'bomb.get("from", destination)' in position
    assert 'var total := maxf(0.01, float(bomb.get("flight_total", 0.35)))' in position
    fallback = progress[1].replace('bomb.get("flight", total)', 'bomb.flight').replace('/ total', '/ float(bomb.flight_total)')
    tick_progress = re.search(r"var progress\b[^=]*=\s*(.+)", tick)[1]
    assert fallback == tick_progress, "Legacy fallback and physics must use the same interpolation"
    count = check_flight(fallback)
    print(f"{count} offline flight cases passed; manual/natural source ordering checked.")


if __name__ == "__main__":
    main()
