extends RefCounted
signal boss_requested
signal elite_requested
var stages: Array
var index := 0
var elapsed := 0.0
var kills := 0
var spawn_timer := 0.5
var boss_active := false
var elite_spawned := false
var difficulty := "normal"
const MODES := {
	"story": {"name":"故事", "hp":0.8, "damage":0.65, "spawn":1.2},
	"normal": {"name":"标准", "hp":1.0, "damage":1.0, "spawn":1.0},
	"hard": {"name":"挑战", "hp":1.2, "damage":1.2, "spawn":0.85}
}
func setup(stage_data: Array) -> void:
	stages = stage_data
func current() -> Dictionary:
	return stages[index]
func reset_stage(next_index: int) -> void:
	index = next_index
	elapsed = 0
	kills = 0
	spawn_timer = 0.5
	boss_active = false
	elite_spawned = false
func tick(dt: float) -> bool:
	elapsed += dt
	spawn_timer -= dt
	if not elite_spawned and elapsed >= float(current().elite_at):
		elite_spawned = true
		elite_requested.emit()
	if not boss_active and elapsed >= float(current().duration) and kills >= int(current().kills):
		boss_active = true
		boss_requested.emit()
	if boss_active:
		return false
	if spawn_timer <= 0:
		# 每幕内部缓慢加压；切幕重置节奏。
		spawn_timer = float(current().spawn_interval) * float(MODES[difficulty].spawn) * maxf(0.65, 1.0 - elapsed * 0.004)
		return true
	return false
