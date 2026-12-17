#!/usr/bin/env python3
"""Offline cache reward checks. Reads source only; never runs Godot or opens saves."""
import ast
from itertools import product
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
SYSTEMS = ROOT / "scripts/systems"


def function(source, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\):?[^\n]*\n((?:[\t ][^\n]*\n|\n)*)",
                      source, re.MULTILINE)
    assert match, f"missing GDScript function {name}"
    return match[1]


def expression(text):
    allowed = (ast.Expression, ast.Call, ast.Name, ast.Load, ast.Constant,
               ast.Subscript, ast.BinOp, ast.Sub)
    names = {"mini", "maxi", "int", "amount", "carry", "carry_cap",
             "supplies", "reserve", "id", "RESERVE_CAP"}
    tree = ast.parse(text, mode="eval")
    assert all(isinstance(n, allowed) and (not isinstance(n, ast.Name) or n.id in names)
               for n in ast.walk(tree)), f"unsupported stock arithmetic: {text}"
    return compile(tree, "<stock_split expression>", "eval")


def check_split(source, choices):
    split = function(source, "stock_split")
    carry, stored = (expression(re.search(rf"var {name} := (.+)", split)[1])
                     for name in ("carry", "stored"))
    cap, price = (int(re.search(rf"^const {name} := (\d+)$", source, re.MULTILINE)[1])
                  for name in ("RESERVE_CAP", "SALVAGE_GOLD"))
    assert "return Vector3i(carry, stored, amount - carry - stored)" in split
    stock = function(source, "stock")
    for fragment in ("stock_split(id, amount)", "supplies[id] += split.x",
                     "reserve[id] += split.y", "gold += split.z * SALVAGE_GOLD"):
        assert fragment in stock, f"stock application changed: {fragment}"

    def actual(item, amount, carry_cap, have, stored_have):
        scope = dict(mini=min, maxi=max, int=int, amount=amount, carry_cap=carry_cap,
                     id=item, supplies={item: have}, reserve={item: stored_have},
                     RESERVE_CAP=cap)
        carried = eval(carry, {"__builtins__": {}}, scope)
        scope["carry"] = carried
        saved = eval(stored, {"__builtins__": {}}, scope)
        return carried, saved, amount - carried - saved

    checks = 0
    outcomes = set()
    for item, amount in choices:
        for carry_cap, free_c, free_r in product((1, 3, 5), range(-1, 6), range(-1, 7)):
            have, stored_have = carry_cap - free_c, cap - free_r
            if min(have, stored_have) < 0:
                continue
            carried, reserved, overflow = actual(item, amount, carry_cap, have, stored_have)
            # Reference model handles each unit in order; no copies of stock_split arithmetic.
            want_c = want_r = want_gold = 0
            for _ in range(amount):
                if have + want_c < carry_cap:
                    want_c += 1
                elif stored_have + want_r < cap:
                    want_r += 1
                else:
                    want_gold += price
            assert (carried, reserved, overflow * price) == (want_c, want_r, want_gold)
            assert carried + reserved + overflow == amount
            outcomes |= {(item, target) for target, n in
                         zip(("carry", "reserve", "gold"), (carried, reserved, overflow)) if n}
            checks += 1
    assert outcomes == {(item, target) for item, _ in choices for target in ("carry", "reserve", "gold")}
    for c1, c2 in product(((0, 0), (3, 0), (3, cap)), repeat=2):
        expected = [(1, 0, 0) if h == 0 else ((0, 1, 0) if s == 0 else (0, 0, 1))
                    for h, s in (c1, c2)]
        paired = [actual(item, amount, 3, *space)
                  for (item, amount), space in zip(choices, (c1, c2))]
        assert paired == expected
        assert sum(result[2] for result in paired) * price == sum(
            result[2] for result in expected) * price
        checks += 1
    return checks


def main():
    inventory = (SYSTEMS / "run_inventory.gd").read_text(encoding="utf-8")
    plan = (SYSTEMS / "cache_supply_plan.gd").read_text(encoding="utf-8")
    events = (SYSTEMS / "expedition_system.gd").read_text(encoding="utf-8")
    quote = function(plan, "quote")
    choices = re.findall(r'inventory\.stock_split\("(\w+)",\s*(\d+)\)', quote)
    assert choices == [("heal", "1"), ("barrier", "1")], "Expected both independent supply quotes"
    assert "(heal.z + barrier.z) * Inventory.SALVAGE_GOLD" in quote
    assert "quote(world.inventory)" in function(plan, "describe")
    assert not re.search(r'\.stock\(|\.(supplies|reserve|gold)\s*[-+]?=', quote)
    page = function(events, "render_choice")
    assert "CacheSupplyPlan.describe(world)" in page
    assert re.search(r"resolve_from_page\.bind\(world,\s*waiting,\s*true,\s*true\)", page)
    page_commit = function(events, "resolve_from_page")
    assert "is_same(expected, waiting)" in page_commit
    resolve = function(events, "resolve")
    assert resolve.index("waiting.clear()") < resolve.index("if cache_supply:", resolve.index('"cache":'))
    alternate = resolve.split('"cache":', 1)[1]
    supplies, original = alternate.split("else:", 1)
    grants = re.findall(r'world\.inventory\.stock\("(\w+)",\s*(\d+)\)', supplies)
    assert grants == choices and "unlock_cache" not in supplies and "rng." not in supplies
    assert "unlock_cache(world)" in original and "rng.randi_range" in original
    assert "cache_supply" not in (SYSTEMS / "run_save.gd").read_text(encoding="utf-8")
    typed = [(item, int(n)) for item, n in choices]
    count = check_split(inventory, typed)
    print(f"{count} source-linked stock cases passed for both items.")


if __name__ == "__main__":
    main()
