#!/usr/bin/env python3
"""Static acceptance for the opt-in first-watch slice; no engine or save access."""
import json
from pathlib import Path
import re
import struct

ROOT = Path(__file__).resolve().parents[1]
SYSTEMS = ROOT / "scripts/systems"


def body(text, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", text, re.M)
    assert match, name
    return match[1]


def array(source, name):
    return json.loads(re.search(rf"^const {name} := (\[[^\n]+\])$", source, re.M)[1])


def dimensions(path):
    head = path.read_bytes()[:32]
    if head.startswith(b"\x89PNG\r\n\x1a\n"):
        return struct.unpack(">II", head[16:24])
    if head[:4] == b"RIFF" and head[8:16] == b"WEBPVP8 " and head[23:26] == b"\x9d\x01\x2a":
        return tuple(n & 0x3FFF for n in struct.unpack("<HH", head[26:30]))
    raise AssertionError(f"Unexpected asset format: {path}")


def main():
    pilot = (SYSTEMS / "first_watch.gd").read_text(encoding="utf-8")
    main_src = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
    save = (SYSTEMS / "run_save.gd").read_text(encoding="utf-8")
    expedition = (SYSTEMS / "expedition_system.gd").read_text(encoding="utf-8")
    view = (SYSTEMS / "arena_view.gd").read_text(encoding="utf-8")
    stage = (SYSTEMS / "stage_director.gd").read_text(encoding="utf-8")
    home = (ROOT / "scripts/ui/home_folio.gd").read_text(encoding="utf-8")
    story = json.loads((ROOT / "data/story_lan.json").read_text(encoding="utf-8"))
    first = story[0]
    assert first["id"] == "lan_1_gate"
    assert len(first["lines"]) == 10
    assert first["next"] == [{"to":"lan_2_tower"}]
    assert {o["id"] for o in first["choice"]["options"]} == {"carry_mi", "leave_mi"}
    assert 'const CHAPTER := "lan_1_gate"' in pilot and "const REVISION := 1" in pilot
    requested = body(pilot, "requested")
    assert 'mode == "interwoven" and role == "lan"' in requested
    active = body(pilot, "active")
    assert 'depth and chapter_id == CHAPTER and mission.get("first_watch_revision", 0) == REVISION' in active
    prepare = body(pilot, "prepare")
    assert "mission.duplicate(true)" in prepare
    assert 'result["first_watch_revision"] = REVISION' in prepare
    assert 'act["warden_kind"] = "boss" if i == ACTS.size() - 1 else "none"' in prepare
    durations, kills, caps, spawn = [array(pilot, key) for key in
                                    ("MIN_SECONDS", "TARGET_KILLS", "CAPS", "SPAWN_SECONDS")]
    acts = first["objective"]["acts"]
    assert len(acts) == len(durations) == len(kills) == len(caps) == len(spawn) == 6
    assert [act["name"] for act in acts] == array(pilot, "ACTS")
    assert [act["kind"] for act in acts] == ["purge"] + ["survive"] * 5
    assert array(expedition, "ACT_MODES") == ["", "escort", "ritual", "shelter", "collapse", ""]
    assert 'needed=30 if mode!="ritual" else 18' in body(expedition, "setup")
    assert durations[0] == 0 and 0 < kills[0] < acts[0]["kills"]
    assert all(k == 0 for k in kills[1:])
    assert all(d >= floor for d, floor in zip(durations[1:5], (30, 18, 30, 30)))
    assert all(0 < d < act["duration"] for d, act in zip(durations[1:], acts[1:]))
    assert all(0 < n <= a["cap"] and s > 0 for n, s, a in zip(caps, spawn, acts))
    assert "objective_gate.call()" in body(stage, "objective_met")
    assert 'if world.first_watch_active():' in body(expedition, "tick")
    assert 'event_index == 0' in body(expedition, "tick")
    optional = re.findall(r'(\d): return \{"id":"([^"]+)", "at":([\d.]+), "position":Vector2\((\d+), (\d+)\)\}', body(pilot, "optional_event"))
    actual = [(int(index), id_, float(seconds), int(x), int(y))
              for index, id_, seconds, x, y in optional]
    assert actual == [(0, "rescue", 14., 230, 340), (2, "rift", 20., 1040, 410),
                      (3, "cache", 22., 230, 480)]
    for index, _, seconds, x, y in actual:
        assert 48 <= x <= 1232 and 126 <= y <= 730
        if index:
            assert 0 < seconds < durations[index]
    selected = body(pilot, "selected_events")
    assert 'entry.duplicate(true)' in selected and 'result.append(event)' in selected and '\t\tbreak' in selected

    launch = body(main_src, "launch_run")
    assert 'FirstWatch.requested(mode_id(), character_id())' in launch
    assert 'func(_skip: bool): start_run(selected_difficulty, 0, true), false, show_menu' in launch
    assert 'start_button.text="踏入城门"' in launch
    assert 'start_run(selected_difficulty), false, show_menu' in launch
    assert 'start_chronicle(first_watch and FirstWatch.requested(mode_id(), character_id()))' in body(main_src, "start_run")
    begin = body(main_src, "begin_chapter")
    assert begin.index("if chapter_missions.has(chapter_id):") < begin.index("FirstWatch.prepare(chapter_mission)")
    assert begin.index("FirstWatch.prepare(chapter_mission)") < begin.index("chapter_missions[chapter_id] =")
    assert begin.index("resume()") < begin.index("ui.card(")
    assert "ui.dialogue(title, story.intro_lines(chapter_id)" in begin
    assert "story.intro_lines(story.current)" in body(main_src, "show_chapter_briefing")
    assert "run_save.checkpoint(self)" in body(main_src, "resume")
    assert 'const SCHEMA := 1' in save and '"chapter_missions"' in save
    restore = body(save, "restore_impl")
    assert 'world.start_run(str(d.difficulty),int(d.seed))' in restore
    assert 'world.begin_chapter(str(d.chapter))' in restore
    assert restore.index('for key in WORLD_FIELDS:') < restore.index('world.begin_chapter(str(d.chapter))')
    assert "first_watch" not in save
    rest = body(main_src, "show_rest_panel")
    assert 'show_rest_panel.bind(index, name, true)' in rest
    assert 'choose_rest.bind(-1)' in rest and 'onward.grab_focus()' in rest
    assert "not first_watch_active() or first_watch_rest_expanded" in main_src
    assert '"继续守夜" if has_save else "开始守夜"' in home

    asset_root = ROOT / "assets/generated/first-watch"
    assets = {"gate-cover.webp": (1280, 800), "gate-floor.png": (512, 512),
              "lan.png": (256, 256), "crawler.png": (256, 256)}
    for name, size in assets.items():
        assert dimensions(asset_root / name) == size
        assert name in main_src
    assert 'world.textures.get("first_watch_floor") if world.first_watch_active() else null' in view
    assert 'world.state == "menu" and cover != null' in body(view, "draw_home")
    assert 'textures.get("first_watch_lan") if first_watch_active() else null' in begin
    assert 'kind == "crawler" and first_watch_active()' in body(main_src, "spawn_enemy")
    rgba = sum(w * h * 4 for w, h in assets.values())
    print(f"First-watch source acceptance: 6 acts, 4 field minima, 3 optional events, 4 assets ({rgba} raw RGBA bytes); no runtime timing claim.")


if __name__ == "__main__":
    main()
