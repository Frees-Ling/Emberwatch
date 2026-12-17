extends RefCounted
## 场地实体（v0.6.0）：障碍物、踩踏地块与风险收益点。
##
## 为什么单独一个系统：这三件事共享同一套约束（位置合法性、预警→生效→冷却的状态机、
## 上限与清理路径），把它们散进 MapTheme 会让"主题机制"与"实体"混成一团；
## 散进 main.gd 则正是 AGENTS 禁止的巨型分支。
##
## 三条红线（全部来自用户要求与既有规范）：
##   1 **不锁死玩家**：障碍物是**软推挤**，不是物理墙体——本项目没有 StaticBody2D、
##     不做寻路（data/maps.json 的宪法），敌人只会朝目标直线走。
##     因此障碍物必须可绕行：半径小、数量少、且**永远不封住出生边到目标的通路**。
##   2 **踩踏伤害可预警、可节流**：先亮预警圈 → 生效 → 冷却。
##     伤害走 `player.take_damage()`，那本身带 0.9 秒无敌——这就是"伤后无敌"，
##     不另造一套。并且**一次进入只结算一次**（离开再进才会再触发）。
##   3 **不封死任务目标**：放置时排除灯芯 / 次灯 / 决斗目标 / 祭坛 / 主灯
##     以及竞技场出生边附近的区域。
##
## 容器有上限、有清理路径；状态机只有一个计时器，不会随幕数增长。

const MAX_OBSTACLES := 4
const MAX_HAZARDS := 3
const MAX_REWARDS := 2
## 放置时与"任务目标"的最小间距：灯芯、次灯、祭坛、决斗目标都算。
const TARGET_CLEARANCE := 132.0
## 放置时与竞技场边界的最小间距——出生点就在边上，靠太近会锁死出生位。
const EDGE_CLEARANCE := 120.0
## 与玩家当前位置的最小间距：生效瞬间就扣血等于伏击，不是"风险收益"。
const PLAYER_CLEARANCE := 150.0

## 障碍物：{p, radius, wind_shield}
var obstacles: Array[Dictionary] = []
## 踩踏地块：{p, radius, phase, timer, armed}
##   phase: idle → warn → active → cooldown
##   armed: 本次生效周期内是否已经结算过（一次进入只结算一次）
var hazards: Array[Dictionary] = []
## 风险收益点：{p, radius, kind, value, taken}
var rewards: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var enabled := false
## 上一帧真正结算的踩踏伤害（供 HUD 与测试观察，不参与判定）。
var last_damage := 0.0
## 本次 setup 使用的参数（来自 data/maps.json）
var params: Dictionary = {}

func setup(entry: Dictionary, source_rng: RandomNumberGenerator, world: Node) -> void:
	clear()
	params = (entry.get("params", {}) as Dictionary).duplicate(true)
	if params.is_empty():
		return
	rng = source_rng
	enabled = true
	_place_obstacles(world)
	_place_hazards(world)
	_place_rewards(world)

func clear() -> void:
	obstacles.clear()
	hazards.clear()
	rewards.clear()
	last_damage = 0.0
	enabled = false
	params = {}
	_failures.clear()

## 被拒绝的放置位置与原因。**不是计数器而是证据**：
## 「3 个障碍物为什么只放下 1 个」必须能回答，否则调参只能靠猜。
var _failures: Array[String] = []

func placement_failures() -> Array[String]:
	return _failures.duplicate()

# ---------------------------------------------------------------- 放置

## 候选点位是否合法。五条排除：边界、玩家、任务目标、已有实体、彼此间距。
func _valid_spot(p: Vector2, radius: float, world: Node, spacing: float) -> bool:
	var arena: Rect2 = world.ARENA
	if p.x < arena.position.x + EDGE_CLEARANCE or p.x > arena.end.x - EDGE_CLEARANCE:
		return false
	if p.y < arena.position.y + EDGE_CLEARANCE or p.y > arena.end.y - EDGE_CLEARANCE:
		return false
	if is_instance_valid(world.player) and p.distance_to(world.player.position) < PLAYER_CLEARANCE:
		return false
	# 任务目标：一个都不能压住。
	#
	# **两套判据都要**，因为它们的失效方式不同：
	#   · 声明位置（来自 chapter_mission）——与调用顺序无关，是主判据。
	#     必须有它，是因为 `begin_chapter` 的顺序是
	#     `director.set_mission()`（→ act_started → setup_map_theme → 这里放置）
	#     **先于** `setup_mission_actors()`。也就是说放置发生时灯芯/次灯/祭坛
	#     **还不存在**，只查活节点的结果是"一个都查不到"——于是地块压在灯芯上，
	#     守灯幕直接变成死局。这正是用户点名的"不封死灯芯或目标"。
	#   · 活节点——覆盖声明之外的临时对象（如决斗目标是运行时才生成的）。
	for declared in _declared_targets(world):
		if p.distance_to(declared) < TARGET_CLEARANCE + radius:
			return false
	if is_instance_valid(world.beacon) and p.distance_to(world.beacon.position) < TARGET_CLEARANCE + radius:
		return false
	if is_instance_valid(world.duel_target) and p.distance_to(world.duel_target.position) < TARGET_CLEARANCE + radius:
		return false
	if is_instance_valid(world.altar) and world.altar.active() and p.distance_to(world.altar.position) < TARGET_CLEARANCE + radius:
		return false
	if is_instance_valid(world.lamp_chain):
		for lamp in world.lamp_chain.nodes():
			if is_instance_valid(lamp) and p.distance_to(lamp.position) < TARGET_CLEARANCE + radius:
				return false
	for existing in obstacles + hazards + rewards:
		if p.distance_to(existing.p) < spacing:
			return false
	return true

## 章节数据里**声明**的任务目标位置。这是放置判据的主来源——
## 它与调用顺序无关，而活节点判据会因"放置发生在 setup_mission_actors 之前"而全部落空。
##
## 位置字段有两种写法（历史原因）：`Vector2`（story_graph 解析后）与 `[x, y]` 数组
## （原始 JSON）。这里两种都收，缺一个都会让某个章节的灯芯被压住。
func _declared_targets(world: Node) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var mission = world.chapter_mission
	if not mission is Dictionary:
		return result
	var beacon = mission.get("beacon_position", null)
	if beacon != null:
		var point: Variant = _as_point(beacon)
		if point != null:
			result.append(point)
	for lamp in mission.get("lamps", []):
		if lamp is Dictionary:
			var point: Variant = _as_point(lamp.get("position", null))
			if point != null:
				result.append(point)
	var altar: Dictionary = mission.get("altar", {})
	if altar.has("position"):
		var point: Variant = _as_point(altar["position"])
		if point != null:
			result.append(point)
	var bell: Dictionary = mission.get("bell", {})
	if bell.has("position"):
		var point: Variant = _as_point(bell["position"])
		if point != null:
			result.append(point)
	return result

func _as_point(value: Variant) -> Variant:
	if value is Vector2:
		return value
	if value is Array and (value as Array).size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	return null

## 采一个合法点位；采样 24 次仍失败就放弃（**不无限重试**），并记下原因。
func _pick(world: Node, radius: float, spacing: float, label: String) -> Variant:
	for i in range(24):
		var p := Vector2(
			rng.randf_range(world.ARENA.position.x, world.ARENA.end.x),
			rng.randf_range(world.ARENA.position.y, world.ARENA.end.y))
		if _valid_spot(p, radius, world, spacing):
			return p
	_failures.append("%s：24 次采样都落在禁区（边界/玩家/任务目标/已有实体）" % label)
	return null

func _place_obstacles(world: Node) -> void:
	var cfg: Dictionary = params.get("obstacles", {})
	if cfg.is_empty():
		return
	var count: int = mini(MAX_OBSTACLES, maxi(0, int(cfg.get("count", 0))))
	var radius: float = maxf(18.0, float(cfg.get("radius", 46.0)))
	for i in range(count):
		var p = _pick(world, radius, radius * 2.6, "障碍物")
		if p == null:
			return
		obstacles.append({
			"p": p, "radius": radius,
			# 遮风系数：0 = 完全不遮，1 = 完全挡风。障碍物背风面推力按它打折。
			"wind_shield": clampf(float(cfg.get("wind_shield", 0.45)), 0.0, 1.0),
		})

func _place_hazards(world: Node) -> void:
	var cfg: Dictionary = params.get("hazards", {})
	if cfg.is_empty():
		return
	var count: int = mini(MAX_HAZARDS, maxi(0, int(cfg.get("count", 0))))
	var radius: float = maxf(30.0, float(cfg.get("radius", 74.0)))
	for i in range(count):
		var p = _pick(world, radius, radius * 2.2, "踩踏地块")
		if p == null:
			return
		hazards.append({
			"p": p, "radius": radius,
			# idle → warn → active → cooldown → idle。只有一个计时器。
			"phase": "idle",
			# 初始延迟错开：否则所有地块同时亮、同时踩，读起来像一次全场爆炸。
			"timer": float(cfg.get("first", 6.0)) + float(i) * float(cfg.get("stagger", 2.5)),
			"armed": false,
		})

func _place_rewards(world: Node) -> void:
	var cfg: Dictionary = params.get("reward", {})
	if cfg.is_empty():
		return
	var count: int = mini(MAX_REWARDS, maxi(0, int(cfg.get("count", 0))))
	for i in range(count):
		var p = _pick(world, 26.0, 150.0, "风险收益点")
		if p == null:
			return
		rewards.append({
			"p": p, "radius": 26.0,
			"kind": str(cfg.get("kind", "supply")),
			"value": int(cfg.get("value", 1)),
			"taken": false,
			"timer": 0.0,
		})

# ---------------------------------------------------------------- 每帧

## rewards_open 由主题给出（灰潮只在涨潮期开放风险收益点）。缺省 true。
func tick(dt: float, world: Node, rewards_open: bool = true) -> void:
	if not enabled:
		return
	_tick_hazards(dt, world)
	if rewards_open:
		_tick_rewards(dt, world)

## 绘制和实际相位切换共用地图声明的警告时长。
func hazard_warning_seconds() -> float:
	var cfg: Dictionary = params.get("hazards", {})
	return maxf(0.4, float(cfg.get("warn", 1.8)))

func _tick_hazards(dt: float, world: Node) -> void:
	var cfg: Dictionary = params.get("hazards", {})
	var warn := hazard_warning_seconds()
	var active: float = maxf(0.5, float(cfg.get("active", 3.2)))
	var rest: float = maxf(0.5, float(cfg.get("rest", 5.0)))
	var fraction: float = clampf(float(cfg.get("damage_fraction", 0.12)), 0.0, 0.6)
	for zone in hazards:
		zone.timer -= dt
		match str(zone.phase):
			"idle":
				if zone.timer <= 0.0:
					zone.phase = "warn"
					zone.timer = warn
					zone.armed = false
					world.audio.play_sfx("warning", -12, 0.22)
			"warn":
				if zone.timer <= 0.0:
					zone.phase = "active"
					zone.timer = active
			"active":
				if _player_inside(world, zone):
					# **一次进入只结算一次**：armed 在离开时复位。
					# 没有它的话，站在地块上会按帧扣血，那就不是"踩踏"而是"淹没"。
					if not bool(zone.armed):
						zone.armed = true
						var amount: float = world.player.max_hp * fraction
						# damage_scale 让踩踏伤害随难度成长；玩家的护甲与无敌帧照常生效
						# （take_damage 自带 0.9 秒无敌 = "伤后无敌"）。
						amount *= world.director.damage_scale()
						var before_hp: float = world.player.hp
						var receipt := Callable()
						if world.state == "playing":
							receipt = func(lost_hp: float): world.debrief.note_hit("地面陷阱", lost_hp)
						if world.player.take_damage_with_receipt(amount, receipt):
							last_damage = before_hp - world.player.hp
							world.effects.text(world.player.position, "踩踏 -%d" % roundi(last_damage), Color("ff9b8d"))
							world.audio.play_sfx("hurt", -10, 0.15)
				else:
					zone.armed = false
				if zone.timer <= 0.0:
					zone.phase = "cooldown"
					zone.timer = rest
			_:
				if zone.timer <= 0.0:
					zone.phase = "idle"
					zone.timer = float(cfg.get("interval", 9.0))

func _player_inside(world: Node, zone: Dictionary) -> bool:
	if not is_instance_valid(world.player):
		return false
	return world.player.position.distance_to(zone.p) <= float(zone.radius) + world.player.radius

func _tick_rewards(dt: float, world: Node) -> void:
	for item in rewards:
		if bool(item.taken):
			continue
		item.timer = float(item.timer) + dt
		if not is_instance_valid(world.player):
			continue
		if world.player.position.distance_to(item.p) > float(item.radius) + world.player.radius:
			continue
		item.taken = true
		_grant(world, item)

## 风险收益点的发放：走**已有的**库存入口，不新造奖励通道。
## 这样"奖励不会绕过恢复预算"这条既有约束自动成立（补给进背包，嗑药仍受预算限制）。
func _grant(world: Node, item: Dictionary) -> void:
	match str(item.kind):
		"supply":
			var ids := ["heal", "barrier", "bomb"]
			var id: String = ids[world.rng.randi_range(0, ids.size() - 1)]
			world.inventory.supplies[id] = mini(3, int(world.inventory.supplies[id]) + maxi(1, int(item.value)))
			world.effects.text(item.p - Vector2(0, 22), "风险收益：补给 +%d" % maxi(1, int(item.value)), Color("86dfcc"))
		"gold":
			world.inventory.gold += maxi(1, int(item.value))
			world.effects.text(item.p - Vector2(0, 22), "风险收益：灰币 +%d" % maxi(1, int(item.value)), Color("ffcf86"))
		_:
			world.inventory.gold += 1
	world.audio.play_sfx("pickup", -8, 0.1)

# ---------------------------------------------------------------- 查询

## 风道推力在 p 处被障碍物遮挡后的系数。返回 0..1（1 = 无遮挡）。
##
## 几何口径：障碍物的**背风面**（沿风向的下游一侧）才遮风——
## 挡在风源上游只会让自己被吹，不构成掩体。这个口径让"站到障碍物后面"
## 成为一个有方向的走位决策，而不是"靠近障碍物就安全"。
func wind_shield_at(p: Vector2, wind_dir: Vector2) -> float:
	if obstacles.is_empty() or wind_dir == Vector2.ZERO:
		return 1.0
	var best := 1.0
	for obstacle in obstacles:
		var offset: Vector2 = p - obstacle.p
		var distance: float = offset.length()
		var reach: float = float(obstacle.radius) * 2.1
		if distance > reach:
			continue
		# 点在障碍物的下游侧？（沿风向的投影为正）
		if offset.dot(wind_dir.normalized()) <= 0.0:
			continue
		var shield: float = float(obstacle.wind_shield) * (1.0 - distance / maxf(1.0, reach))
		best = minf(best, 1.0 - shield)
	return best

## 软推挤：把 p 推出所有障碍物。返回修正后的位置。
##
## 这是"绕行"的全部实现——没有物理体、没有寻路。敌人仍然朝目标直线走，
## 只是被推回来，于是自然沿边滑过。**刻意不做最小转向路径**：
## 那需要寻路，而本项目的地图宪法是不引入寻路。
func resolve(p: Vector2, radius: float) -> Vector2:
	var result := p
	for obstacle in obstacles:
		var offset: Vector2 = result - obstacle.p
		var minimum: float = float(obstacle.radius) + radius
		var distance: float = offset.length()
		if distance >= minimum:
			continue
		if distance < 0.001:
			# 正好落在圆心：给一个确定性的推出方向（用索引推，不用随机），
			# 否则同一个位置每帧方向不同，会把实体抖成噪声。
			offset = Vector2.RIGHT.rotated(float(obstacles.size()) * 1.7)
			distance = 1.0
		result = obstacle.p + offset.normalized() * minimum
	return result

## HUD 用的一行状态。
func status_text() -> String:
	if not enabled:
		return ""
	var parts: Array[String] = []
	if not obstacles.is_empty():
		parts.append("障碍 %d" % obstacles.size())
	for zone in hazards:
		match str(zone.phase):
			"warn": parts.append("塌陷预警 %.1fs" % maxf(0.0, float(zone.timer)))
			"active": parts.append("塌陷中")
	var left := 0
	for item in rewards:
		if not bool(item.taken):
			left += 1
	if left > 0:
		parts.append("风险收益 %d 处" % left)
	return " · ".join(parts)

## 结算事实（与其它系统的 facts() 同一条汇总路径）。
func facts() -> Dictionary:
	var result := {
		"terrain_obstacles": obstacles.size(),
		"terrain_hazards": hazards.size(),
		"terrain_rewards_taken": 0,
	}
	for item in rewards:
		if bool(item.taken):
			result["terrain_rewards_taken"] = int(result["terrain_rewards_taken"]) + 1
	return result
