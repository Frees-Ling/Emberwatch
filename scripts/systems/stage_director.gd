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
var run_mode := "campaign"
var cycle := 0
var difficulty := "normal"
const MODES := {
	"story": {"name":"简单", "hp":0.8, "damage":0.65, "spawn":1.2},
	"normal": {"name":"复杂", "hp":1.0, "damage":1.0, "spawn":1.0},
	"nightmare": {"name":"炼狱", "hp":1.5, "damage":1.35, "spawn":0.75}
}
func setup(stage_data: Array) -> void:
	stages = stage_data
func current() -> Dictionary:
	var result: Dictionary = stages[index].duplicate(true)
	if run_mode == "hunt":
		result.duration = 30
		result.kills = 12
		result.elite_at = 15
		result.goal = "坚持30秒并击败12只敌人，挑战本幕守卫。"
	if cycle > 0: result.name += " · 第%d轮" % (cycle + 1)
	return result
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

func hp_scale() -> float:
	return float(MODES[difficulty].hp) * (1.0 + cycle * 0.28)

func damage_scale() -> float:
	return float(MODES[difficulty].damage) * (1.0 + cycle * 0.12)
