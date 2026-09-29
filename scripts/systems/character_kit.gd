extends RefCounted
## 角色专属资源循环（岚=余温 / 砚=弩势 / 朔=灯愿）。
##
## 设计目标（v0.4.0 C35）：让三位主角的“打法循环”不同，而不是只有参数不同。
## - 岚 余温：造成伤害积攒，脱战衰减；主动技能把余温烧成范围与火环。
## - 砚 弩势：远距离命中积攒，标记目标；主动技能把弩势变成额外穿透弩矢。
## - 朔 灯愿：贴近被迟缓的敌人、或原地站稳积攒；主动技能把灯愿变成护盾与震波。
## 只读玩家状态、只写自己的资源；资源归零与上限都有测试覆盖，不做跨局持久化。
const DEFAULT := {"kit": "none", "resource_name": "资源", "resource_max": 100}
var kit := "none"
var resource_name := "资源"
var resource_max := 100.0
var value := 0.0
var params: Dictionary = {}
var idle_time := 0.0
var since_gain := 0.0
var marks: Dictionary = {}          # 敌人 instance_id -> 剩余秒数（砚）
var hits_since_mark := 0
var last_event := ""
## 幕级增益（数据驱动）：本幕资源积攒倍率与说明文字。切幕时由主控制器写入。
var act_gain_multiplier := 1.0
var act_note := ""

func setup(profile: Dictionary) -> void:
	params = profile.duplicate(true)
	kit = str(profile.get("kit", "none"))
	resource_name = str(profile.get("resource_name", "资源"))
	resource_max = maxf(1.0, float(profile.get("resource_max", 100)))
	value = 0.0
	idle_time = 0.0
	since_gain = 0.0
	marks.clear()
	hits_since_mark = 0

func reset() -> void:
	value = 0.0
	idle_time = 0.0
	since_gain = 0.0
	marks.clear()
	hits_since_mark = 0

func ratio() -> float:
	return clampf(value / resource_max, 0.0, 1.0)

## HUD 资源行：只有数值与上限。
## 本幕的增益说明由 act_note_text() 单独给出，**不进这一行**——
## 合在一起会把资源行撑出屏幕（2026-09-29 实机截图：金色文字越过右栏边界）。
## 说明的落点是状态页（C 键）的「场地与章节」，HUD 只留数值。
func text() -> String:
	if kit == "none":
		return ""
	return "%s %d/%d" % [resource_name, roundi(value), roundi(resource_max)]

## HUD 幕说明行用：本幕的角色资源增益（数据里 act.kit.note），没有则为空串。
func act_note_text() -> String:
	return act_note

## 造成伤害时调用（由 CombatSystem 转发）。远/近距离判定用命中距离。
func on_hit(world: Node, enemy: Node2D, distance: float) -> void:
	if kit == "heat":
		_gain(float(params.get("gain_hit", 6.0)))
	elif kit == "mark":
		hits_since_mark += 1
		if distance >= float(params.get("long_range", 320.0)):
			_gain(float(params.get("gain_long_hit", 1.0)))
		if hits_since_mark >= int(params.get("mark_every", 5)) and is_instance_valid(enemy) and not enemy.dead:
			hits_since_mark = 0
			marks[enemy.get_instance_id()] = float(params.get("mark_time", 3.0))
			last_event = "标印"
			world.effects.text(enemy.position - Vector2(0, enemy.radius + 12), "标印", Color("89cbed"), 16)

func on_kill(world: Node) -> void:
	if kit == "heat":
		_gain(float(params.get("gain_kill", 12.0)))
	elif kit == "vow":
		_gain(float(params.get("gain_kill", 1.0)))

## 幕的"角色能力协同"：某些幕专门让某个循环转得更快（例如余温积攒 +50%），
## 让同一角色在不同幕里的打法循环不一样，而不是全程同一条曲线。
func set_act_modifier(modifier: Dictionary) -> void:
	act_gain_multiplier = maxf(0.2, float(modifier.get("gain", 1.0)))
	act_note = str(modifier.get("note", ""))

func _gain(amount: float) -> void:
	value = minf(resource_max, value + amount * act_gain_multiplier)
	since_gain = 0.0

func tick(dt: float, world: Node) -> void:
	match kit:
		"heat":
			since_gain += dt
			if since_gain >= float(params.get("decay_delay", 1.5)):
				value = maxf(0.0, value - float(params.get("decay", 4.0)) * dt)
		"vow":
			# 原地站稳：速度足够低就慢慢积攒灯愿（鼓励守位，而不是一直跑）。
			if is_instance_valid(world.player) and world.player.velocity.length() <= float(params.get("still_speed", 12.0)):
				idle_time += dt
			else:
				idle_time = 0.0
			if idle_time >= float(params.get("gain_interval", 2.5)):
				idle_time = 0.0
				_gain(1.0)
		"mark":
			var expired: Array = []
			for id in marks:
				marks[id] = float(marks[id]) - dt
				if float(marks[id]) <= 0.0:
					expired.append(id)
			for id in expired:
				marks.erase(id)

## 标记判定：砚对被标印的目标造成额外伤害（在 CombatSystem 里查询）。
func damage_multiplier(enemy: Node2D) -> float:
	if kit != "mark" or not is_instance_valid(enemy):
		return 1.0
	if marks.has(enemy.get_instance_id()):
		return float(params.get("mark_bonus", 1.15))
	return 1.0

## 消耗全部资源，返回消耗量（技能用）。
func spend_all() -> float:
	var spent := value
	value = 0.0
	return spent

func mark_count() -> int:
	return marks.size()

## 朔：贴住被迟缓的敌人也能积攒（由主控制器在附近有迟缓敌人时调用）。
func near_controlled() -> void:
	if kit == "vow":
		_gain(float(params.get("gain_near_slow", 1.0)))
