extends RefCounted
## 关卡导演：旧三幕数据与长夜纪事的章节共用一套节奏控制。
##
## v0.4.1 起长夜纪事的一章 = 若干「幕」（act）：
##   每幕是一个独立目标段（约 4~6 分钟），有自己的目标类型、敌群、出怪节奏、场地机关与事件；
##   幕与幕之间由主控制器插入「休整抉择」，玩家在这里补资源、换构筑再进下一幕；
##   最后一幕是首领幕，打完才算完成章节。
##
## 为什么不是"把 duration 调大"：单纯拉长计时只会让玩家原地等。
## 幕结构让每一段都有自己的目标与压力来源，时长是这些目标的结果，而不是目标本身。
##
## 没有声明 acts 的章节（旧三幕、以及任何旧数据）会退化成"整章一幕"，行为与 v0.4.0 一致。
signal boss_requested
signal elite_requested
signal wave_requested(pool: Array, count: int, text: String)
signal event_requested(event: Dictionary)
## 幕切换：进入新一幕（含章节开局）时发出，供提示层说明"现在要做什么"。
signal act_started(index: int, name: String, brief: String)
## 当前幕达成。阶段停在 act_clear，等主控制器做完休整后调用 next_act()。
signal act_finished(index: int, name: String)
signal mission_finished
signal mission_failed(reason: String)

const MODES := {
	"story": {"name":"简单", "hp":0.8, "damage":0.65, "spawn":1.2},
	"normal": {"name":"复杂", "hp":1.0, "damage":1.0, "spawn":1.0},
	"nightmare": {"name":"炼狱", "hp":1.5, "damage":1.35, "spawn":0.75}
}
const BASIC_POOL := ["crawler", "crawler", "runner"]
## 一幕之内出怪间隔的收紧速度与下限：幕内也要有压力曲线，不能一条直线。
const RAMP_PER_SECOND := 0.0022
const RAMP_FLOOR := 0.62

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
## active（当前幕进行中）→ act_clear（本幕达成，等休整）→ active … → done / failed
var phase := "active"
var extra_elites := 0
var event_index := 0
var target_down := false
# ---------------------------------------------------------------- 幕状态
var act_index := 0
var act_elapsed := 0.0
var act_adds: Array = []
var act_removes: Array = []
var act_interval := 0.0
var act_name := ""
var act_brief := ""
var act_extra_elites := 0

func setup(stage_data: Array) -> void:
	stages = stage_data

func is_chronicle() -> bool:
	return not mission.is_empty()

## 章节任务：{kind, duration, kills, cap, pool, acts, warden_kind, beacon..., target, ally, hazard, events}
func set_mission(source: Dictionary) -> void:
	mission = source.duplicate(true)
	reset_stage(0)

# ---------------------------------------------------------------- 幕

## 幕列表。没有声明 acts 的章节退化为"整章一幕"，旧三幕与旧数据继续可用。
func acts() -> Array:
	var list = mission.get("acts", [])
	if list is Array and not list.is_empty():
		return list
	return [{}]

func act_count() -> int:
	return acts().size()

func is_final_act() -> bool:
	return act_index >= act_count() - 1

func current_act() -> Dictionary:
	var list := acts()
	return list[clampi(act_index, 0, list.size() - 1)]

## 当前幕的取参优先级：幕 → 章节 mission → 缺省值。
func act_value(key: String, fallback: Variant) -> Variant:
	var act := current_act()
	if act.has(key) and act[key] != null:
		return act[key]
	return mission.get(key, fallback)

func current_events() -> Array:
	var list = act_value("events", [])
	return list if list is Array else []

## 幕的说明（含目标类型、时长、场地机关），供说明层与 HUD 使用。
func act_kind() -> String:
	return str(act_value("kind", mission.get("kind", "survive")))

## 进入第 index 幕：重置该幕的目标计数、敌群修正与事件进度。
##
## 第一幕同样会发 act_started —— 场地主题与角色增益的装配挂在这个信号上，
## 如果第一幕不发，本幕就永远是上一章留下的环境。提示文字由主控制器决定是否显示
## （第一幕交给章节卡与机制说明，不叠提示）。
func _enter_act(next_index: int, _silent: bool = false) -> void:
	var list := acts()
	act_index = clampi(next_index, 0, list.size() - 1)
	var act: Dictionary = list[act_index]
	act_elapsed = 0.0
	kills = 0
	spawn_timer = 0.5
	boss_active = false
	elite_spawned = false
	event_index = 0
	target_down = false
	act_adds.clear()
	act_removes.clear()
	act_interval = float(act.get("spawn_interval", 0.0))
	act_name = str(act.get("name", ""))
	act_brief = str(act.get("brief", ""))
	act_extra_elites = int(act.get("elite", 0))
	for kind in act.get("pool_add", []):
		if not str(kind) in act_adds:
			act_adds.append(str(kind))
	for kind in act.get("pool_remove", []):
		if not str(kind) in act_removes:
			act_removes.append(str(kind))
	if act_extra_elites > 0:
		extra_elites = int(mission.get("extra_elite", 0))
	act_started.emit(act_index, act_name, act_brief)

## 主控制器在休整结束后调用：进入下一幕；已经是最后一幕就结束章节。
func next_act() -> bool:
	if not is_chronicle() or phase != "act_clear":
		return false
	if is_final_act():
		finish_mission()
		return false
	_enter_act(act_index + 1, false)
	phase = "active"
	return true

## 当前幕达成：非最终幕停在 act_clear 等休整；最终幕直接结算。
func finish_act() -> void:
	if phase != "active":
		return
	if is_final_act():
		finish_mission()
		return
	phase = "act_clear"
	act_finished.emit(act_index, act_name)

## HUD 用：当前幕。旧三幕没有幕数据，返回空串。
func act_text() -> String:
	if not is_chronicle() or act_count() <= 1 or act_name == "":
		return ""
	return "第 %d/%d 幕 · %s" % [act_index + 1, act_count(), act_name]

func act_brief_text() -> String:
	return act_brief

# ---------------------------------------------------------------- 取参

func current() -> Dictionary:
	if mission.is_empty():
		return legacy_stage()
	# 幕带来的敌群增减在幕内累积：进入收束段时仍保留前面加入的种类。
	var pool: Array = (act_value("pool", ["crawler"]) as Array).duplicate()
	for kind in act_adds:
		if not kind in pool:
			pool.append(kind)
	for kind in act_removes:
		pool.erase(kind)
	var label := str(mission.get("title", "长夜纪事"))
	if act_count() > 1 and act_name != "":
		label += " · " + act_name
	var result := {
		"name": label,
		"duration": float(act_value("duration", 0.0)),
		"kills": int(act_value("kills", 0)),
		"cap": int(act_value("cap", 32)),
		"spawn_interval": act_interval if act_interval > 0.0 else float(act_value("spawn_interval", 1.0)),
		"scale": float(act_value("scale", 1.0)),
		"elite_at": float(act_value("elite_at", 999)),
		"tint": str(act_value("tint", "ffffff")),
		"pool": pool,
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
	spawn_timer = 0.5
	boss_active = false
	elite_spawned = false
	phase = "active"
	event_index = 0
	target_down = false
	extra_elites = int(mission.get("extra_elite", 0)) if is_chronicle() else 0
	act_index = 0
	act_elapsed = 0.0
	act_adds.clear()
	act_removes.clear()
	act_interval = 0.0
	act_name = ""
	act_brief = ""
	act_extra_elites = 0
	kills = 0
	if is_chronicle():
		_enter_act(0, true)

# ---------------------------------------------------------------- 节奏

func tick(dt: float) -> bool:
	elapsed += dt
	spawn_timer -= dt
	if is_chronicle():
		act_elapsed += dt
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
	# 事件按"当前幕"的时间轴排：每幕自带事件表，切幕从 0 重新计。
	var events := current_events()
	while event_index < events.size() and act_elapsed >= float(events[event_index].get("at", 0)):
		event_requested.emit(events[event_index])
		event_index += 1
	if not elite_spawned and act_elapsed >= float(act_value("elite_at", 999)):
		elite_spawned = true
		# 基础一名精英；抉择带来的 extra_elite 与幕自带的 elite 在其上叠加。
		for i in range(1 + maxi(0, extra_elites) + maxi(0, act_extra_elites)):
			elite_requested.emit()
	if phase != "active":
		return false
	if objective_met():
		# 守卫语义：声明了守卫的幕必须打到守卫倒下才算完成。
		# v0.4.0 的写法是"目标达成 → 生成守卫 → 下一帧再次判定达成 → finish_mission()"，
		# 守卫只闪一帧就被换幕的 clear_combat() 清掉：收尾战从来没有真正发生过。
		if not has_warden():
			finish_act()
		elif not boss_active:
			boss_active = true
			boss_requested.emit()
		return false
	if spawn_timer <= 0:
		# 出怪间隔取"当前幕"的值，并在幕内缓慢收紧（压力曲线，不是一条直线）。
		var base := float(current().spawn_interval)
		var ramp := maxf(RAMP_FLOOR, 1.0 - act_elapsed * RAMP_PER_SECOND)
		spawn_timer = base * float(MODES[difficulty].spawn) * ramp
		return true
	return false

## 本章（或当前幕）是否声明了守卫。声明了守卫就必须打到守卫倒下。
func has_warden() -> bool:
	if not is_chronicle():
		return false
	# 只看当前幕：章级的 warden_kind 是"收尾战用什么守卫"的声明，
	# 如果这里回落到章级，每一幕都会被当成守卫幕，前面几幕永远打不完。
	return str(current_act().get("warden_kind", "none")) != "none"

func objective_met() -> bool:
	if is_chronicle() == false:
		return elapsed >= float(current().duration) and kills >= int(current().kills)
	match act_kind():
		"purge":
			return kills >= int(act_value("kills", 0))
		"defend":
			return act_elapsed >= float(act_value("duration", 0.0))
		"duel":
			return target_down
		_:
			return act_elapsed >= float(act_value("duration", 0.0)) and kills >= int(act_value("kills", 0))

## 决斗目标倒下（由主脚本在敌人死亡时调用）。
func mark_target_down() -> void:
	target_down = true
	if not is_chronicle() or phase != "active" or not objective_met():
		return
	if not has_warden():
		finish_act()
	elif not boss_active:
		boss_active = true
		boss_requested.emit()

## 守卫倒下（旧战役与长夜纪事共用）。
func mark_warden_down() -> void:
	boss_active = false
	if is_chronicle():
		finish_act()

func finish_mission() -> void:
	if phase in ["done", "failed"]:
		return
	phase = "done"
	mission_finished.emit()

func fail_mission(reason: String) -> void:
	if phase in ["done", "failed"]:
		return
	phase = "failed"
	mission_failed.emit(reason)

func objective_text() -> String:
	if not is_chronicle():
		return str(current().get("goal", ""))
	var name := str(mission.get("warden_name", "守卫"))
	match act_kind():
		"purge":
			return "肃清：击败 %d 只敌人" % int(act_value("kills", 0))
		"defend":
			return "守灯：守住%s %d 秒" % [str(mission.get("beacon_name", "灯芯")), int(act_value("duration", 0.0))]
		"duel":
			return "决斗：击败 %s" % str((mission.get("target", {}) as Dictionary).get("name", name))
		_:
			if int(act_value("kills", 0)) <= 0:
				return "坚持 %d 秒" % int(act_value("duration", 0.0))
			return "坚持 %d 秒 · 击败 %d 只" % [int(act_value("duration", 0.0)), int(act_value("kills", 0))]

func progress_text() -> String:
	if not is_chronicle():
		return "时间 %d/%d 秒 · 击败 %d/%d" % [elapsed, int(current().duration), kills, int(current().kills)]
	match act_kind():
		"defend":
			return "%d/%d 秒 · 击杀 %d" % [int(act_elapsed), int(act_value("duration", 0.0)), kills]
		"purge":
			return "%d/%d 只 · 时间 %d 秒" % [kills, int(act_value("kills", 0)), int(act_elapsed)]
		"duel":
			return "目标已倒下 · 击杀 %d" % kills if target_down else "目标仍在 · 击杀 %d" % kills
		_:
			if int(act_value("kills", 0)) <= 0:
				return "%d/%d 秒 · 已击败 %d 只" % [int(act_elapsed), int(act_value("duration", 0.0)), kills]
			return "%d/%d 秒 · %d/%d 只" % [int(act_elapsed), int(act_value("duration", 0.0)), kills, int(act_value("kills", 0))]

func warden_requested() -> bool:
	return boss_active

func hp_scale() -> float:
	return float(MODES[difficulty].hp) * (1.0 + cycle * 0.28)

func damage_scale() -> float:
	return float(MODES[difficulty].damage) * (1.0 + cycle * 0.12)

## 章节里的敌人生命/伤害修正与难度倍率相乘；旧战役修正为 1.0。
func mission_hp_scale() -> float:
	return float(act_value("enemy_hp", 1.0)) if is_chronicle() else 1.0

func mission_damage_scale() -> float:
	return float(act_value("enemy_damage", 1.0)) if is_chronicle() else 1.0
