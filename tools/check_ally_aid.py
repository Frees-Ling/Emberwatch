#!/usr/bin/env python3
"""Source-linked camp ally-aid math and control flow; no Godot or save reads."""
import ast
from itertools import product
from pathlib import Path
import re
from types import SimpleNamespace

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "scripts"


def function(source, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)",
                      source, re.MULTILINE)
    assert match, f"missing {name}"
    return match[1]


def safe_compile(text, names):
    tree = ast.parse(text, mode="eval")
    allowed = (ast.Expression, ast.Call, ast.Name, ast.Load, ast.Constant,
               ast.Add, ast.Sub, ast.Mult, ast.BinOp, ast.Attribute)
    for node in ast.walk(tree):
        assert isinstance(node, allowed), ast.dump(node)
        assert not isinstance(node, ast.Name) or node.id in names, ast.dump(node)
        assert not isinstance(node, ast.Attribute) or node.attr in {"ally", "hp", "max_hp"}, ast.dump(node)
    return compile(tree, "<ally aid source formula>", "eval")


def main():
    helper = (SCRIPTS / "systems/ally_aid.gd").read_text(encoding="utf-8")
    main_source = (SCRIPTS / "main.gd").read_text(encoding="utf-8")
    quote, apply = (function(helper, name) for name in ("quote", "apply"))
    limit = float(re.search(r"^const HEAL_MAX := (\d+(?:\.\d+)?)$", helper, re.M)[1])
    assert limit == 45
    formula = re.search(r"^\tvar after := (.+)$", quote, re.M)[1]
    check = safe_compile(formula, {"minf", "float", "world", "before", "HEAL_MAX", "ally", "max_hp"})
    gates = ("not world.depth_enabled", 'world.state != "rest"',
             'world.director.phase != "act_clear"', "not world.has_ally()",
             "before <= 0.0", "after <= before", 'world.inventory.supplies.get("heal", 0)) < 1')
    assert all(g in quote for g in gates)
    assert "not is_finite(before) or not is_finite(max_hp)" in quote
    assert 'not ally.dead' in function(main_source, "has_ally")
    assert '"amount": after - before' in quote
    mutation = [line.strip() for line in apply.splitlines() if line.lstrip().startswith("world.")]
    assert mutation == ["world.inventory.supplies.heal -= 1", "world.ally.hp = plan.after"]
    ordered = ("var plan := quote(world)", "if amount <= 0.0:", "return 0.0", *mutation)
    assert [apply.index(line) for line in ordered] == sorted(apply.index(line) for line in ordered)
    ui = function(main_source, "show_rest_panel")
    assert "AllyAid.quote(self)" in ui and "choose_ally_aid.bind(rest_offers)" in ui
    assert "替代本幕奖励" in ui
    choose = function(main_source, "choose_ally_aid")
    assert "is_same(expected_offers, rest_offers)" in choose
    assert choose.index("AllyAid.apply(self)") < choose.index("if healed <= 0.0: return") < choose.index("finish_rest(")
    assert "rests.apply" not in choose and "rest_offers.append" not in ui
    finish = function(main_source, "finish_rest")
    assert finish.count("director.next_act()") == 1
    assert finish.index("rest_offers.clear()") < finish.index('state = "playing"') < finish.index("director.next_act()")
    assert "finish_rest(note)" in function(main_source, "choose_rest")

    cases = 0
    for hp, maximum, carried, reserve, alive, usable in product(
            (0, 0.25, 29.75, 55.0, 99.9, 100.0), (70.0, 100.0), (0, 1, 3),
            (0, 12), (False, True), (False, True)):
        scope = dict(minf=min, float=float, HEAL_MAX=limit, before=hp, max_hp=maximum,
                     world=SimpleNamespace(ally=SimpleNamespace(max_hp=maximum)))
        endpoint = eval(check, {"__builtins__": {}}, scope)
        amount = (endpoint - hp if usable and alive and hp > 0 and endpoint > hp
                  and carried >= 1 else 0)
        expected = min(45.0, max(0.0, maximum - hp)) if hp > 0 and carried and alive and usable else 0
        assert abs(amount - expected) < 1e-8
        next_hp, next_carried, next_reserve = hp + amount, carried - int(amount > 0), reserve
        assert (next_reserve == reserve and next_carried >= 0
                and (next_hp <= maximum or (hp > maximum and next_hp == hp)))
        cases += 1
    print(f"{cases} source-linked ally-aid cases passed; exclusive rest exit checked.")


if __name__ == "__main__":
    main()
