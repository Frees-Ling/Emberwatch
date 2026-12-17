#!/usr/bin/env python3
"""Offline source-order checks and simulated signal traces; no audio or Godot."""
from pathlib import Path
import re

SYSTEMS = Path(__file__).resolve().parents[1] / "scripts/systems"


def body(text, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", text, re.M)
    assert match, name
    return match[1]


def before(text, first, second):
    assert text.index(first) < text.index(second), (first, second)


def signal_model(threshold):
    accumulated = 0.0
    tried = False
    restarts = 0

    def sample(dt, low, measurable=True, selected=False):
        nonlocal tried, accumulated, restarts
        if selected:
            tried, accumulated = False, 0.
        if not measurable or not low:
            accumulated = 0.
            if measurable and not low:
                tried = False
            return
        accumulated += dt
        if accumulated > threshold and not tried:
            tried = True
            restarts += 1

    for _ in range(40):
        sample(threshold / 10, True, measurable=False)
    assert restarts == 0
    sample(threshold / 2, True)
    sample(threshold / 2, False)
    sample(threshold / 2, True)
    assert restarts == 0
    sample(threshold, True)
    assert restarts == 1
    for _ in range(200):
        sample(threshold, True)
    assert restarts == 1
    sample(threshold * 2, True, measurable=False)
    sample(threshold * 2, True)
    assert restarts == 1
    sample(threshold * 2, False)
    sample(threshold * 2, True)
    assert restarts == 2
    sample(threshold * 2, True, selected=True)
    assert restarts == 3


def main():
    helper = (SYSTEMS / "music_signal_guard.gd").read_text(encoding="utf-8")
    source = (SYSTEMS / "audio_system.gd").read_text(encoding="utf-8")
    threshold = float(re.search(r"^const RETRY_AFTER := ([-.\d]+)$", helper, re.M)[1])
    db = float(re.search(r"^const LOW_DB := ([-.\d]+)$", helper, re.M)[1])
    assert threshold == 1.25 and db == -65.0
    sample = body(helper, "sample")
    before(sample, "if scope != _scope:", "if not measurable")
    assert 'reset()\n\t\t_scope = scope' in sample
    not_measurable = sample.split("if not measurable", 1)[1].split("if peak_db", 1)[0]
    assert "gap = 0.0" in not_measurable and "return false" in not_measurable and "_retried" not in not_measurable
    before(sample, "if peak_db >= LOW_DB:", "gap += dt")
    assert '_retried = false\n\t\treturn false' in sample
    before(sample, "if _retried or gap <= RETRY_AFTER:", "_retried = true")
    assert "not is_finite(peak_db)" in sample and "not is_finite(dt)" in sample
    process = body(source, "_process")
    before(process, "if watchdog_left<=0:", ".sample(")
    assert "ensure_music()" in process and "force_recovery()" in process
    assert "director.fallback()" not in process and "current_asset=" not in process
    assert "current_track" in process and "current_asset" in process
    assert all(flag in process for flag in ('"Dummy"', "not muted", "AudioServer.is_bus_mute(bus)", "AudioServer.is_bus_mute(master)", "not fade.is_running()", "active.playing"))
    assert 'current_track + ":" + current_asset' in process
    transport = body(source, "ensure_music")
    assert "active.playing" in transport and "active.play()" in transport
    before(transport, "if active.stream_paused: return", "active.play()")
    before(transport, "if transport_retry_asset == current_asset: return", "active.play()")
    before(transport, "transport_retry_asset = current_asset", "active.play()")
    assert "active.get_playback_position() > float(director.definition.watchdog_seconds)" in transport
    assert "active.volume_db = -7.0" in transport
    before(transport, "if not _track_available(current_asset):", "current_asset = _fallback_asset()")
    assert "director.fallback()" in body(source, "_fallback_asset")
    assert "_track_available(current_asset)" in transport
    available = body(source, "_track_available")
    assert " is AudioStream" in available
    assert "ensure_music()" in body(source, "force_recovery")
    assert "rotation_left" in process and "start_playlist_asset(current_track,true)" in process
    signal_model(threshold)
    print("Offline music signal cases passed: continuity, rearm, outage filtering, transport and fallback wiring.")


if __name__ == "__main__":
    main()
