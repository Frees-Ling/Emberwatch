extends RefCounted
## 关卡导演：旧三幕数据与长夜纪事的章节任务共用一套节奏控制。
## 旧战役走 stages 数据（行为与 v0.2 一致）；长夜纪事走 mission 字典（目标类型 / 敌群 / 事件 / 场上变化）。
signal boss_requested
signal elite_requested
signal wave_requested(pool: Array, count: int, text: String)
signal event_requested(event: Dictionary)
signal mission_finished
signal mission_failed(reason: String)

const MODES := {
	"story": {"name":"简单", "hp":0.8, "damage":0.65, "spawn":1.2},
	"normal": {"name":"复杂", "hp":1.0, "damage":1.0, "spawn":1.0},
	"nightmare": {"name":"炼狱", "hp":1.5, "damage":1.35, "spawn":0.75}
}
const BASIC_POOL := ["crawler", "crawler", "runner"]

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
var mission: Dictionary = {}
var phase := "active"
var extra_elites := 0
var event_index := 0
var target_down := false

func setup(stage_data: Array) -> void:
	stages = stage_data

func is_chronicle() -> bool:
	return not mission.is_empty()

## 章节任务：{kind, duration, kills, cap, pool, warden_kind, beacon..., target, ally, hazard, events, changes}
func set_mission(source: Dictionary) -> void:
	mission = source.duplicate(true)
	reset_stage(0)

func current() -> Dictionary:
	if mission.is_empty():
		return legacy_stage()
	var result := {
		"name": str(mission.get("title", "长夜纪事")),
		"duration": float(mission.get("duration", 0)),
		"kills": int(mission.get("kills", 0)),
		"cap": int(mission.get("cap", 32)),
		"spawn_interval": float(mission.get("spawn_interval", 1.0)),
		"scale": float(mission.get("scale", 1.0)),
		"elite_at": float(mission.get("elite_at", 999)),
		"tint": str(mission.get("tint", "ffffff")),
		"pool": (mission.get("pool", ["crawler"]) as Array).duplicate(),
		"intro": "",
		"outro": "",
		"goal": objective_text()
	}
	if cycle > 0: result.name += " · 第%d轮" % (cycle + 1)
	return result

func legacy_stage() -> Dictionary:
	if stages.is_empty():
		return {}
	var result: Dictionary = stages[clampi(index, 0, stages.size() - 1)].duplicate(true)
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
	phase = "active"
	event_index = 0
	target_down = false
	extra_elites = int(mission.get("extra_elite", 0)) if is_chronicle() else 0

func tick(dt: float) -> bool:
	elapsed += dt
	spawn_timer -= dt
	if is_chronicle():
		return chronicle_tick()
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

func chronicle_tick() -> bool:
	while event_index < mission.get("events", []).size() and elapsed >= float(mission.events[event_index].get("at", 0)):
		event_requested.emit(mission.events[event_index])
		event_index += 1
	if not elite_spawned and elapsed >= float(mission.get("elite_at", 999)):
		elite_spawned = true
		# 基础一名精英；抉择带来的 extra_elite 在其上叠加。
		for i in range(1 + maxi(0, extra_elites)):
			elite_requested.emit()
	if phase != "active":
		return false
	if objective_met():
		if str(mission.get("warden_kind", "none")) != "none" and not boss_active:
			boss_active = true
			boss_requested.emit()
			return false
		finish_mission()
		return false
	if spawn_timer <= 0:
		spawn_timer = float(mission.get("spawn_interval", 1.0)) * float(MODES[difficulty].spawn) * maxf(0.65, 1.0 - elapsed * 0.004)
		return true
	return false

func objective_met() -> bool:
	if is_chronicle() == false:
		return elapsed >= float(current().duration) and kills >= int(current().kills)
	match str(mission.get("kind", "survive")):
		"purge":
			return kills >= int(mission.get("kills", 0))
		"defend":
			return elapsed >= float(mission.get("duration", 0))
		"duel":
			return target_down
		_:
			return elapsed >= float(mission.get("duration", 0)) and kills >= int(mission.get("kills", 0))

## 决斗目标倒下（由主脚本在敌人死亡时调用）。
func mark_target_down() -> void:
	target_down = true
	if is_chronicle() and phase == "active" and objective_met():
		if str(mission.get("warden_kind", "none")) != "none" and not boss_active:
			boss_active = true
			boss_requested.emit()
		else:
			finish_mission()

## 守卫倒下（旧战役与长夜纪事共用）。
func mark_warden_down() -> void:
	boss_active = false
	if is_chronicle():
		finish_mission()

func finish_mission() -> void:
	if phase != "active":
		return
	phase = "done"
	mission_finished.emit()

func fail_mission(reason: String) -> void:
	if phase != "active":
		return
	phase = "failed"
	mission_failed.emit(reason)

func objective_text() -> String:
	if not is_chronicle():
		return str(current().get("goal", ""))
	var name := str(mission.get("warden_name", "守卫"))
	match str(mission.get("kind", "survive")):
		"purge":
			return "肃清：击败 %d 只敌人" % int(mission.get("kills", 0))
		"defend":
			return "守灯：守住%s %d 秒" % [str(mission.get("beacon_name", "灯芯")), int(mission.get("duration", 0))]
		"duel":
			return "决斗：击败 %s" % str(mission.get("target", {}).get("name", name))
		_:
			return "坚持 %d 秒 · 击败 %d 只 · 守卫：%s" % [int(mission.get("duration", 0)), int(mission.get("kills", 0)), name]

func progress_text() -> String:
	var stage := current()
	if not is_chronicle():
		return "时间 %d/%d 秒 · 击败 %d/%d" % [elapsed, int(stage.duration), kills, int(stage.kills)]
	match str(mission.get("kind", "")):
		"defend":
			return "%d/%d 秒 · 击杀 %d" % [elapsed, int(stage.duration), kills]
		"purge":
			return "%d/%d 只 · 时间 %d 秒" % [kills, int(stage.kills), elapsed]
		"duel":
			return "目标已倒下 · 击杀 %d" % kills if target_down else "目标仍在 · 击杀 %d" % kills
		_:
			return "%d/%d 秒 · %d/%d 只" % [elapsed, int(stage.duration), kills, int(stage.kills)]

func warden_requested() -> bool:
	return boss_active

func hp_scale() -> float:
	return float(MODES[difficulty].hp) * (1.0 + cycle * 0.28)

func damage_scale() -> float:
	return float(MODES[difficulty].damage) * (1.0 + cycle * 0.12)

## 章节里的敌人生命/伤害修正与难度倍率相乘；旧战役修正为 1.0。
func mission_hp_scale() -> float:
	return float(mission.get("enemy_hp", 1.0)) if is_chronicle() else 1.0

func mission_damage_scale() -> float:
	return float(mission.get("enemy_damage", 1.0)) if is_chronicle() else 1.0
