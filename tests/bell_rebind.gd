extends SceneTree
## Future isolated fixture: no scene, no FileAccess, no real player data.
const Bell = preload("res://scripts/systems/oath_bell.gd")

class FakeTarget extends Node2D:
	var hp := 80.0
	var max_hp := 100.0
	var dead := false
	var channel := 0.0
	var stagger := 0.0

func _initialize() -> void:
	var bell := Bell.new()
	bell.setup({})
	var target := FakeTarget.new()
	var window := {
		"phase": "tolling", "timer": 1.25, "break_progress": 5.0, "break_needed": 12.0,
		"channel_left": 1.3, "stagger": 0.0, "last_target_hp": 88.0,
	}
	bell.restore_target(target, window, true)
	assert(bell.tolling() and bell.break_progress == 5.0 and bell.timer == 1.25)
	assert(bell.last_target_hp == target.hp and target.channel == 1.3)
	window.erase("last_target_hp")
	bell.restore_target(target, window, true)
	assert(bell.break_progress == 5.0 and bell.last_target_hp == target.hp)
	bell.restore_target(target, window, false)
	assert(not bell.tolling() and bell.break_progress == 0.0 and target.channel == 0.0)
	window.break_progress = NAN
	bell.restore_target(target, window, true)
	assert(not bell.tolling() and target.channel == 0.0)
	bell.oaths_broken = bell.oaths
	bell.restore_target(target, {"phase": "wait", "stagger": 1.2, "channel_left": 1.2}, true)
	assert(not bell.tolling() and bell.timer == 0.0 and target.channel == 1.2)
	bell.free()
	target.free()
	quit()
