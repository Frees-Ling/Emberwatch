#!/usr/bin/env python3
"""Offline source and event-order checks; never launches Godot or reads saves."""
from pathlib import Path
import re

SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"


def body(text, name):
    match = re.search(rf"^(?:static )?func {name}\([^\n]*\)[^\n]*\n((?:[\t ][^\n]*\n|\n)*)", text, re.M)
    assert match, name
    return match[1]


def event_model():
    """Independent oracle: consumed releases cancel, routed release alone may fire."""
    class Charge:
        active = False
        source = None
        fired = 0
        generation = 0

        def begin(self, source=None):
            self.generation += 1
            self.active, self.source = True, source

        def release(self, *, matched, routed, elapsed, minimum=.3):
            if not self.active or not matched:
                return
            if routed and elapsed >= minimum:
                self.fired += 1
            self.active, self.source = False, None

        def raw(self, source, canceled=False, pressed=False):
            if not self.active or self.source is None or self.source != source:
                return -1
            if canceled:
                self.active, self.source = False, None
                return -1
            return -1 if pressed else self.generation

        def deferred(self, token):
            if self.active and token == self.generation:
                self.active, self.source = False, None

        def focus_out(self):
            self.active, self.source = False, None

    active = Charge()
    active.begin("left")
    assert active.raw("left", pressed=True) == -1
    token = active.raw("left")
    assert active.active
    active.release(matched=True, routed=True, elapsed=.9)
    active.deferred(token)
    active.release(matched=True, routed=True, elapsed=.9)
    assert not active.active and active.fired == 1
    active.begin("left")
    active.release(matched=True, routed=True, elapsed=.1)
    assert not active.active and active.fired == 1
    active.begin("left")
    token = active.raw("left")
    assert active.active
    active.deferred(token)
    assert not active.active and active.fired == 1
    active.begin("left")
    active.deferred(active.raw("right"))
    assert active.active
    active.focus_out()
    assert not active.active and active.fired == 1
    active.begin("left")
    assert active.raw("left", canceled=True) == -1
    assert not active.active and active.fired == 1
    active.begin("left")
    stale = active.raw("left")
    active.begin("new")
    active.deferred(stale)
    assert active.active and active.source == "new" and active.fired == 1
    active.begin()
    active.deferred(active.raw("left"))
    assert active.active
    active.release(matched=True, routed=True, elapsed=.9)
    assert not active.active and active.fired == 2


def main():
    controller = (SCRIPTS / "main.gd").read_text(encoding="utf-8")
    attack = (SCRIPTS / "systems/charged_attack.gd").read_text(encoding="utf-8")
    raw = body(controller, "_input")
    unhandled = body(controller, "handle_charge_input")
    ready = body(controller, "_ready")
    begin, release, token, cancel = [body(attack, f) for f in
                                    ("begin", "release", "release_token", "cancel_if_token")]
    assert "charged_attack.release_token(event)" in raw
    assert "charged_attack.cancel_if_token.call_deferred(" in raw
    assert "event.is_canceled()" in raw and "charged_attack.cancel" in raw
    assert "charged_attack.release(" not in raw and "set_input_as_handled" not in raw
    assert "cancel_if_token" not in unhandled
    assert 'event.is_action_pressed("charge_attack")' in unhandled
    assert 'event.is_action_released("charge_attack")' in unhandled
    assert "charged_attack.begin(self, event)" in unhandled and "charged_attack.release(self, event)" in unhandled
    assert ready.count("focus_exited.connect(charged_attack.cancel)") == 1
    assert controller.count("charged_attack.release(self") == 1
    assert "_hold_token += 1" in begin and "_hold_input = event" in begin
    assert "return _hold_token" in token and "_matches_hold_input(event)" in token
    assert "event.is_pressed()" in raw or "event.is_pressed()" in token, "A pressed/echo event must never queue cancellation"
    assert "token == _hold_token" in cancel and "cancel()" in cancel and "release(" not in cancel
    assert "_hold_input = null" in body(attack, "cancel")
    matching = body(attack, "_matches_hold_input")
    assert "_hold_input.device != event.device" in matching
    assert ".button_index == event.button_index" in matching
    assert "physical_keycode == event.physical_keycode" in matching and "keycode == event.keycode" in matching
    assert "event == null and _hold_input != null" in release and "if event != null:" in release
    assert release.index("event.is_canceled()") < release.index("recovery=float(entry.recovery)")
    assert "weapon_id!=str(world.weapons.current().id)" in release
    assert "Input.is_action_pressed" not in body(attack, "tick")
    assert controller.count("charged_attack.cancel_if_token.call_deferred(") == 1
    event_model()
    print("Offline charge lifecycle passed: routed, consumed, canceled, stale, focus, rebound and synthetic cases.")


if __name__ == "__main__":
    main()
