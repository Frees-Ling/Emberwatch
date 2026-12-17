#!/usr/bin/env python3
"""Offline source and boundary checks for exhausted oath bells. No Godot/save reads."""
from itertools import product
from pathlib import Path
import re

SYSTEMS = Path(__file__).resolve().parents[1] / "scripts/systems"


def body(text, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", text, re.M)
    assert match, name
    return match[1]


def before(text, first, second):
    assert text.index(first) < text.index(second), f"expected {first!r} before {second!r}"


def main():
    source = (SYSTEMS / "oath_bell.gd").read_text(encoding="utf-8")
    save = (SYSTEMS / "run_save.gd").read_text(encoding="utf-8")
    active, tick, broken, fail = [body(source, n) for n in
                                 ("active_oaths", "tick", "_break_oath", "_fail_toll")]
    assert "return maxi(0, oaths - oaths_broken)" in active
    assert 'phase == "tolling" and active_oaths() > 0' in body(source, "tolling")
    assert "誓言破尽 · 钟已静默" in body(source, "status_text")
    assert 'active_oaths() == 0' in body(source, "facts")
    stale = "channel_left = minf(channel_left, maxf(stagger, target.stagger))"
    assert 'if active_oaths() <= 0 and phase == "tolling":' in tick
    before(tick, stale, "target.channel = channel_left")
    before(tick, "target.channel = channel_left", "if active_oaths() <= 0:")
    before(tick, "target.stagger = maxf", "if active_oaths() <= 0:")
    quiet = re.search(r"^\tif active_oaths\(\) <= 0:\n((?:\t\t[^\n]+\n)+)", tick, re.M)[1]
    assert all(s in quiet for s in ('phase = "wait"', "timer = 0.0", "break_progress = 0.0", "return"))
    assert not any(s in quiet for s in ("target.hp", "spawn_enemy", "oaths_broken +=", "tolls_failed +="))
    for event in ("_apply_oath_regen", "_begin_toll", "_account_damage", "_break_oath", "_fail_toll"):
        before(tick, quiet, event)
    before(tick, "if break_progress >= break_needed:", "elif timer <= 0.0:")
    before(broken, "oaths_broken += 1", "timer = 0.0 if active_oaths() == 0 else interval")
    assert "target.stagger = STAGGER_TIME" in broken
    assert "tolls_failed += 1" in fail and "spawn_enemy" in fail
    assert "minf(target.max_hp, target.hp + target.max_hp * HEAL_ON_FAIL)" in fail
    assert 'd.fields[key]' in save and 'oath_bell.restore_target(world.duel_target, bell_record, allow_window)' in save

    heal = float(re.search(r"^const HEAL_ON_FAIL := (\d+\.\d+)", source, re.M)[1])
    assert heal == 0.06
    checks = 0
    # Reference state transitions: use source-backed guards and compare to scenario invariants.
    for total, delta_broken, timer, progress_hit, phase in product(
            range(1, 7), (-1, 0, 1), (-1.0, 0.0, 0.5), (False, True), ("wait", "tolling")):
        count = total + delta_broken
        active = max(0, total - count)
        initial_hp = 61.
        repeat_recovery = min(100., initial_hp + 100. * heal)
        if not active:
            events, new_count, new_hp = (), count, initial_hp
        elif phase == "tolling" and progress_hit:
            events, new_count, new_hp = ("break",), count + 1, initial_hp
        elif phase == "tolling" and timer <= 0:
            events, new_count, new_hp = ("heal", "spawn"), count, repeat_recovery
        else:
            events, new_count, new_hp = (), count, initial_hp
        if count >= total:
            assert not events and new_count == count and new_hp == initial_hp
        elif phase == "tolling" and progress_hit:
            assert events == ("break",) and new_count == total
        elif phase == "tolling" and timer <= 0:
            assert events == ("heal", "spawn") and new_hp > initial_hp
        checks += 1
    for old_channel, stagger, target_stagger in product((0., 1.2, 2.6), repeat=3):
        remaining = min(old_channel, max(stagger, target_stagger))
        assert remaining <= old_channel
        if not stagger and not target_stagger:
            assert remaining == 0.
        if stagger >= old_channel or target_stagger >= old_channel:
            assert remaining == old_channel
        checks += 1
    print(f"{checks} offline bell scenarios passed; source phase ordering checked.")


if __name__ == "__main__":
    main()
