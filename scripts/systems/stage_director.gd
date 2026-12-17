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
## 涌潮预警：进入加压前 warn_left 秒发出一次，供主控制器播提示与音效。
## 加压必须可读——没有预告的加压等于"突然变难"，是设计红线。
signal surge_warning(warn_left: float)

const MODES := {
	"story": {"name":"简单", "hp":0.8, "damage":0.65, "spawn":1.2},
	"normal": {"name":"复杂", "hp":1.0, "damage":1.0, "spawn":1.0},
	"nightmare": {"name":"炼狱", "hp":1.5, "damage":1.35, "spawn":0.75}
}
## 注意：不能把这个常量命名成 Curve —— Godot 有同名原生类，GDScript 会直接报
## "The member Curve shadows a native class"，而且报错点在赋值语句上，很难一眼看出。
const CurveData = preload("res://scripts/systems/difficulty_curve.gd")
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
## 难度曲线（v0.6.0）：基线之上的跨章增长、峰谷与涌潮。缺失时全部回落到 1.0。
var curve: CurveData = CurveData.new()
## 本帧的涌潮状态（budget/spawn/phase），由 chronicle_tick 每帧刷新，供 HUD 与预算读取。
var surge: Dictionary = {"budget": 1.0, "spawn": 1.0, "phase": "calm", "warn_left": 0.0}
## 涌潮进入预警段时置位，供主控制器播一次提示（不重复播）。
var surge_warned := false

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
	surge_warned = false
	surge = {"budget": 1.0, "spawn": 1.0, "phase": "calm", "warn_left": 0.0}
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
	surge_warned = false
	surge = {"budget": 1.0, "spawn": 1.0, "phase": "calm", "warn_left": 0.0}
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
	surge = curve.surge_state(act_elapsed, difficulty)
	if surge.phase == "warn" and not surge_warned:
		surge_warned = true
		surge_warning.emit(float(surge.warn_left))
	elif surge.phase != "warn":
		surge_warned = false
	# 事件按"当前幕"的时间轴排：每幕自带事件表，切幕从 0 重新计。
	var events := current_events()
	while event_index < events.size() and act_elapsed >= float(events[event_index].get("at", 0)):
		event_requested.emit(events[event_index])
		event_index += 1
	if not elite_spawned and act_elapsed >= float(act_value("elite_at", 999)):
		elite_spawned = true
		# 基础一名精英；难度曲线、抉择带来的 extra_elite 与幕自带的 elite 在其上叠加。
		var late: int = curve.extra_elites(route_position(), act_index)
		for i in range(1 + late + maxi(0, extra_elites) + maxi(0, act_extra_elites)):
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
		# v0.6.0 在它之上再乘两层：难度曲线的跨章收紧 + 本帧的涌潮收紧。
		var base := float(current().spawn_interval)
		var ramp := maxf(RAMP_FLOOR, 1.0 - act_elapsed * RAMP_PER_SECOND)
		var growth: float = curve.spawn_multiplier(route_position(), act_index, difficulty)
		var tide: float = maxf(0.3, float(surge.get("spawn", 1.0)))
		spawn_timer = base * float(MODES[difficulty].spawn) * ramp * growth * tide
		return true
	return false

## 本章（或当前幕）是否声明了守卫。声明了守卫就必须打到守卫倒下。
func has_warden() -> bool:
	if not is_chronicle():
		return false
	# 只看当前幕：章级的 warden_kind 是"收尾战用什么守卫"的声明，
	# 如果这里回落到章级，每一幕都会被当成守卫幕，前面几幕永远打不完。
	return str(current_act().get("warden_kind", "none")) != "none"

var objective_gate: Callable

func objective_met() -> bool:
	if objective_gate.is_valid() and not objective_gate.call(): return false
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

## 本幕的击杀要求。**0 表示「本幕没有击杀要求」**，不是一个"要击败 0 只"的目标。
##
## 这个读法由 objective_met() 自己印证：`kills >= 0` 恒真，所以 0 只可能是"没有这条要求"。
## 数据里 lan_1_gate 的第 3、6 幕就是这么写的——纯生存幕，只要求活满时长。
##
## 为什么必须单独有这个口径（2026-09-29 实机截图）：把 0 当普通数值塞进格式化字符串，
## 会印出「坚持 300 秒 · 击败 0 只 · 167/300 秒 · 185/0 只」。分母为 0 在玩家看来
## 不是"无要求"，是一个坏掉的数字——而"击败 0 只"读起来甚至像"一个都别杀"。
func kill_target() -> int:
	return maxi(0, int(act_value("kills", 0)))

## 本幕是否要求击杀。HUD 与文案都走它，避免各处自己解释 0 的含义。
func needs_kills() -> bool:
	return kill_target() > 0

func objective_text() -> String:
	if not is_chronicle():
		return str(current().get("goal", ""))
	return objective_for_act(current_act())

## 供休整预告和实战 HUD 共用。只读；不推动导演、不消耗随机数。
func objective_for_act(act: Dictionary) -> String:
	var kind := str(act.get("kind", mission.get("kind", "survive")))
	var duration := int(act.get("duration", mission.get("duration", 0.0)))
	var target_kills := maxi(0, int(act.get("kills", mission.get("kills", 0))))
	var name := str(mission.get("warden_name", "守卫"))
	match kind:
		"purge":
			# 肃清幕没有击杀数就不是肃清（数据错），但仍然不能印出「击败 0 只敌人」。
			if target_kills == 0:
				return "肃清：清空场上敌人"
			return "肃清：击败 %d 只敌人" % target_kills
		"defend":
			return "守灯：守住%s %d 秒" % [str(mission.get("beacon_name", "灯芯")), duration]
		"duel":
			return "决斗：击败 %s" % str((mission.get("target", {}) as Dictionary).get("name", name))
		_:
			# 纯生存幕的目标就是"活满时长"。击杀那一句整条不写，而不是写成「击败 0 只」：
			# 这是"没有这条要求"，说成 0 反而把目标讲反了。
			if target_kills == 0:
				return "坚持 %d 秒" % duration
			return "坚持 %d 秒 · 击败 %d 只" % [duration, target_kills]

func progress_text() -> String:
	if not is_chronicle():
		# 旧三幕/猎场的当前数据里 kills 都大于 0，但口径要与纪事一致：
		# 0 是"无要求"，不能格式化成 `击杀 12/0`。
		var stage: Dictionary = current()
		var stage_target := maxi(0, int(stage.get("kills", 0)))
		if stage_target <= 0:
			return "时间 %d/%d 秒 · 击杀 %d" % [elapsed, int(stage.get("duration", 0.0)), kills]
		return "时间 %d/%d 秒 · 击败 %d/%d" % [elapsed, int(stage.duration), kills, stage_target]
	match act_kind():
		"defend":
			return "%d/%d 秒 · 击杀 %d" % [int(act_elapsed), int(act_value("duration", 0.0)), kills]
		"purge":
			if not needs_kills():
				return "时间 %d 秒 · 击杀 %d" % [int(act_elapsed), kills]
			return "%d/%d 只 · 时间 %d 秒" % [kills, kill_target(), int(act_elapsed)]
		"duel":
			return "目标已倒下 · 击杀 %d" % kills if target_down else "目标仍在 · 击杀 %d" % kills
		_:
			# 没有击杀要求时只报"已经击杀多少"，**不给分母**。
			# 击杀数本身照报：它是玩家的实际战果，不是目标，删掉才是真的吞信息。
			if not needs_kills():
				return "%d/%d 秒 · 击杀 %d" % [int(act_elapsed), int(act_value("duration", 0.0)), kills]
			return "%d/%d 秒 · %d/%d 只" % [int(act_elapsed), int(act_value("duration", 0.0)), kills, kill_target()]

func warden_requested() -> bool:
	return boss_active

## 章节在路线里的位置（1 起）。这是难度曲线唯一认可的"进度"口径。
##
## v0.5.0 有两套口径互相打架：`index` 会被分支章节复用（lan_4_together 与 lan_4_alone 都是 4），
## 而 `main.pressure_index()` 用的是 `story.order.find(id) % 7`——后者依赖"每条路线恰好 7 章且连续存放"，
## 一旦某条路线加到第 8 章就会静默错位。这里改成直接按路线的 start 链走一遍，
## 位置由剧情图自己决定，不再依赖文件顺序。
## 并发蓄力上限的唯一入口。**进度口径与章节曲线不同**，所以不共用 route_position()：
## 纪事按章节位置走曲线，旧三幕/猎场/无尽按**幕序号**走它们原有的阶梯（2/3/4）。
## 分开的理由写在 difficulty_curve.legacy_windup_cap() 的注释里（事故 BAL-013）。
func windup_cap() -> int:
	if is_chronicle():
		return curve.windup_cap(route_position(), difficulty)
	return curve.legacy_windup_cap(index)


func route_position() -> int:
	if not is_chronicle():
		# 旧三幕 / 猎场 / 无尽有自己的 stage.scale 阶梯（1.0 / 1.35 / 1.7），
		# 再叠一层章节曲线就是重复计账，也会改掉既有手感。这里恒返回 1：
		# 曲线的所有倍率在位置 1 都是 1.0（见 data/difficulty.json），等价于不生效。
		return 1
	return clampi(story_position, 1, curve.positions())

## 由主控制器在 begin_chapter 时写入（StoryGraph 侧解析，导演不反向依赖剧情图）。
var story_position := 1

## 敌人生命倍率：难度基线 × 无尽轮次 × 难度曲线（跨章成长 + 幕内峰谷）。
func hp_scale() -> float:
	return float(MODES[difficulty].hp) * (1.0 + cycle * 0.28) * curve_hp()

## 敌人伤害倍率：同上。v0.5.0 这里缺的正是曲线项 —— 于是第 7 章和第 1 章的敌人打人一样疼。
func damage_scale() -> float:
	return float(MODES[difficulty].damage) * (1.0 + cycle * 0.12) * curve_damage()

## 曲线项只对长夜纪事生效：旧三幕/猎场/无尽有自己的 stage.scale 阶梯，
## 再叠一层章节曲线是重复计账，也会改掉 v0.5.0 已验证的手感（AGENTS：新增规则不得破坏旧模式）。
func curve_active() -> bool:
	return is_chronicle()

func curve_hp() -> float:
	if not curve_active():
		return 1.0
	return curve.enemy_hp_multiplier(route_position(), act_index, difficulty)

func curve_damage() -> float:
	if not curve_active():
		return 1.0
	return curve.enemy_damage_multiplier(route_position(), act_index, difficulty)

## 章节里的敌人生命/伤害修正与难度倍率相乘；旧战役修正为 1.0。
func mission_hp_scale() -> float:
	return float(act_value("enemy_hp", 1.0)) if is_chronicle() else 1.0

func mission_damage_scale() -> float:
	return float(act_value("enemy_damage", 1.0)) if is_chronicle() else 1.0

## HUD 与报告用：当前这一刻的综合压力（1.0 = 第一章第 1 幕的中性水平）。
func pressure_value() -> float:
	return curve.budget_multiplier(route_position(), act_index, difficulty) * maxf(0.3, float(surge.get("budget", 1.0)))
