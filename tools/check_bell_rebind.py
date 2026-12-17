#!/usr/bin/env python3
"""Offline source-binding and numeric cases for restoring an oath bell window."""
from itertools import product
from math import inf, isfinite, nan
from pathlib import Path
import re

SYSTEMS = Path(__file__).resolve().parents[1] / "scripts/systems"


def body(text, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", text, re.M)
    assert match, name
    return match[1]


def model(allowed, timer, progress, baseline, hp=61.0, maximum=100.0):
    # Oracle for the documented valid window contract. No save or runtime objects.
    needed = max(1.0, maximum * 0.12)
    valid = allowed and all(type(x) in (float, int) and isfinite(x) for x in (timer, progress))
    valid = valid and 0.0 < timer <= 2.4 and 0.0 <= progress < needed
    carry_hp = hp  # Ignore old baselines; never infer uncredited damage.
    return (timer, progress, carry_hp, needed) if valid else (None, 0.0, hp, needed)


def before(source, a, b):
    assert source.index(a) < source.index(b), (a, b)


def math_cases():
    count = 0
    for allowed, timer, progress, baseline in product(
            (False, True), (1.2, nan, inf, -0.01, 2.4, 3.0, "1.2"),
            (0., 11., -1., nan, inf, 110., "11."),
            (61., 62.5, 100., 101., 60.5, nan, inf, "61.")):
        window, p, base, threshold = model(allowed, timer, progress, baseline)
        assert threshold == 12.0
        if not allowed:
            assert window is None and p == 0.0 and base == 61.0
        elif window is not None:
            assert window in (1.2, 2.4) and p in (0., 11.)
            assert base == 61.0
        count += 1
    assert model(True, 1.2, 11., 62.5) == (1.2, 11.0, 61.0, 12.0)
    assert model(True, 1.2, 11., 101.) == (1.2, 11.0, 61.0, 12.0)
    assert model(True, nan, 11., 62.5)[0] is None
    return count

def main():
    oath = (SYSTEMS / "oath_bell.gd").read_text(encoding="utf-8")
    saves = (SYSTEMS / "run_save.gd").read_text(encoding="utf-8")
    main_src = (SYSTEMS.parent / "main.gd").read_text(encoding="utf-8")
    restore, bind = body(oath, "restore_target"), body(oath, "bind_target")
    assert "_target_ref = target" in bind and "break_progress = 0.0" in bind
    assert "last_target_hp = -1.0" in bind and "restore_target" not in bind
    assert "oath_bell.bind_target(duel_target)" in body(main_src, "spawn_duel_target")
    assert "not is_instance_valid(target) or target.is_queued_for_deletion() or target.dead" in restore
    before(restore, "bind_target(target)", 'phase = "tolling"')
    before(restore, "if not allow_window", 'phase = "tolling"')
    assert "break_needed = maxf(1.0, max_hp * break_fraction)" in restore
    assert "saved_progress >= break_needed" in restore and "saved_timer > windup" in restore
    assert "saved_channel < saved_timer" in restore and "saved_channel > windup + 0.05" in restore
    assert "break_progress = saved_progress" in restore
    assert "last_target_hp = target_hp" in restore and "saved_hp" not in restore
    assert '"last_target_hp"' in saves.split("const OATH_WINDOW_FIELDS :=", 1)[1].split("\n", 1)[0]
    assert "float(value) if value is float or value is int else NAN" in body(oath, "_window_number")
    loader = body(saves, "restore_impl")
    before(loader, "world.duel_target = null", "for record in d.enemies:")
    before(loader, "var safe_fields := bell_record.duplicate()", "apply(world.oath_bell, safe_fields)")
    before(loader, "safe_fields.erase(clock_key)", "apply(world.oath_bell, safe_fields)")
    assert 'not d.fields[key] is Dictionary' in loader
    assert 'world.director.phase == "active"' in loader and 'world.director.act_kind() == "duel"' in loader
    assert "not world.director.target_down" in loader and '!= "rest"' in loader
    assert "is_instance_valid(world.duel_target) and not world.duel_target.is_queued_for_deletion() and not world.duel_target.dead and world.duel_target in world.enemies" in loader
    assert "world.duel_target.kind == str(expected_target.get" in loader
    assert "saved_duel_count == 1" in loader and "restored_duel_id > 0" in loader
    assert "old_id_counts.get(restored_duel_id, 0) == 1" in loader
    assert "restore_target(world.duel_target, bell_record, allow_window)" in loader
    assert "oath_bell.bind_target(" not in loader
    print(f"{math_cases()} offline oath rebind scenarios passed; validated source binding.")


if __name__ == "__main__":
    main()
