extends RefCounted
## 地图主题（v0.4.0 C36）：只改走位方式与周期事件，不加墙体、不做寻路。
##
## 三个主题（数据来自 data/maps.json）：
## - frostfield 霜原滑地：玩家/敌人都带惯性，起步与刹车要提前量；
## - mire 灰潮浅沼：周期涨潮，预警圈内移动变慢，潮退恢复；
## - wind 钟楼风道：预警箭头后全场被推向一侧，双方都受影响。
## 所有机制都先给预警再生效，并且都可躲——这是“无预警即死”红线的实现层保证。
const MAX_ZONES := 4
const Terrain = preload("res://scripts/systems/terrain.gd")
var id := "plain"
var name := "灰石广场"
var mechanic := "none"
var params: Dictionary = {}
var timer := 0.0
var warn_timer := 0.0
var phase := "idle"          # idle → warn → active
var zones: Array[Dictionary] = []
var push := Vector2.ZERO
var wind_dir := Vector2.RIGHT
var elapsed := 0.0
var last_event := ""
## 场地实体（v0.6.0）：障碍物 / 踩踏地块 / 风险收益点。由主题拥有，随主题一起换与清。
var terrain = Terrain.new()

## world 只为场地实体的**放置**服务（需要玩家位置与任务目标来排除禁区）。
## 缺 world 时（单测、旧调用点）场地实体不生成，其余机制照常——缺环境也要能跑。
func setup(entry: Dictionary, world: Node = null) -> void:
	terrain.clear()
	if entry.is_empty():
		# 换幕/开局没有声明 map 时必须回到默认战场，而不是把上一张图的机制留在场上。
		id = "plain"
		name = "灰石广场"
		mechanic = "none"
		params = {}
		clear()
		timer = 0.0
		elapsed = 0.0
		return
	id = str(entry.get("id", "plain"))
	name = str(entry.get("name", "灰石广场"))
	mechanic = str(entry.get("mechanic", "none"))
	params = (entry.get("params", {}) as Dictionary).duplicate(true)
	if world != null:
		terrain.setup(entry, world.rng, world)
	timer = float(params.get("interval", 7.0)) * 0.6
	warn_timer = 0.0
	phase = "idle"
	zones.clear()
	push = Vector2.ZERO
	elapsed = 0.0

func tint() -> String:
	return str(params.get("tint", ""))

func active() -> bool:
	return mechanic != "none"

## 玩家移动是否由主题接管（霜原用惯性移动，其它主题仍走默认速度）。
func uses_inertia() -> bool:
	return mechanic == "ice"

func friction() -> float:
	return float(params.get("player_friction", 1.9))

func accel() -> float:
	return float(params.get("player_accel", 5.2))

func enemy_friction() -> float:
	return float(params.get("enemy_friction", 2.4))

## 当前位置的额外速度倍率（灰潮圈内变慢）。
func speed_multiplier(p: Vector2) -> float:
	if mechanic != "mire":
		return 1.0
	for zone in zones:
		if p.distance_to(zone.p) <= float(zone.radius):
			return float(params.get("slow", 0.55))
	return 1.0

## 当前帧的推力（风道）。
func push_vector() -> Vector2:
	return push

func tick(dt: float, world: Node) -> void:
	# 场地实体先于主题机制 tick：踩踏地块与主题（灰潮/风道）是两条独立计时，
	# 刻意不共用相位——共用会让"涨潮时同时踩两个坑"变成无法解释的叠加惩罚。
	terrain.tick(dt, world, rewards_open())
	if mechanic == "none":
		return
	elapsed += dt
	match mechanic:
		"mire": _tick_mire(dt, world)
		"wind": _tick_wind(dt, world)
		_: pass

func _tick_mire(dt: float, world: Node) -> void:
	timer -= dt
	if phase == "idle" and timer <= 0.0:
		phase = "warn"
		warn_timer = float(params.get("grow", 2.4))
		zones.clear()
		var count: int = mini(MAX_ZONES, maxi(1, int(params.get("zones", 3))))
		for i in range(count):
			# 潮眼：一部分落在玩家附近（逼迫走位），一部分随机；全部先显示预警圈。
			var origin: Vector2 = world.player.position if i == 0 else world.ARENA.get_center()
			var offset := Vector2(world.rng.randf_range(-260, 260), world.rng.randf_range(-200, 200))
			var spot: Vector2 = (origin + offset).clamp(world.ARENA.position + Vector2(60, 60), world.ARENA.end - Vector2(60, 60))
			zones.append({"p": spot, "radius": float(params.get("radius", 165.0)) * 0.35})
		last_event = "灰潮将涨"
		world.ui.toast("灰潮浅沼：预警圈亮起，潮水正在涌上来" + ("（潮区里有结晶，退潮就沉回去）" if not terrain.rewards.is_empty() else ""))
		world.audio.play_sfx("warning", -6, 0.3)
	elif phase == "warn":
		warn_timer -= dt
		var full: float = float(params.get("radius", 165.0))
		var progress: float = clampf(1.0 - warn_timer / maxf(0.1, float(params.get("grow", 2.4))), 0.0, 1.0)
		for zone in zones:
			zone.radius = full * (0.35 + 0.65 * progress)
		if warn_timer <= 0.0:
			phase = "active"
			timer = float(params.get("interval", 7.0)) * 0.7
	elif phase == "active":
		timer -= dt
		# 涨潮期满 → 进入**退潮窗口**。这一段是 v0.6.0 新加的：
		# 旧写法直接从 active 回到 idle，玩家读不到"现在安全了"这个信号，
		# 于是"涨潮—退潮"只是减速的开和关，不构成一条机制。
		if timer <= 0.0:
			phase = "lull"
			timer = maxf(0.0, float(params.get("lull_window", 6.0)))
			zones.clear()
			last_event = "潮水退去"
			world.ui.toast("灰潮退去：%.0f 秒的退潮窗口——减速解除，结晶沉回"
				% maxf(0.0, float(params.get("lull_window", 6.0))))
			world.audio.play_sfx("victory", -14, 0.3)
	elif phase == "lull":
		# 退潮窗口：减速已经解除（zones 已清空），只负责把这段时间标出来。
		timer -= dt
		if timer <= 0.0:
			phase = "idle"
			timer = float(params.get("interval", 7.0))

func _tick_wind(dt: float, world: Node) -> void:
	timer -= dt
	if phase == "idle" and timer <= 0.0:
		phase = "warn"
		warn_timer = float(params.get("warn", 1.6))
		var angle: float = world.rng.randf_range(0.0, TAU)
		wind_dir = Vector2.RIGHT.rotated(angle)
		last_event = "风将起"
		world.ui.toast("钟楼风道：箭头指向来风方向，站到掩风处或顺势移动")
		world.audio.play_sfx("warning", -6, 0.3)
	elif phase == "warn":
		warn_timer -= dt
		if warn_timer <= 0.0:
			phase = "active"
			timer = float(params.get("blow", 2.6))
			push = wind_dir * float(params.get("strength", 120.0))
	elif phase == "active":
		# 推力在整段“吹动”期间持续存在（只在切换那一帧给力会让玩家以为没生效）。
		push = wind_dir * float(params.get("strength", 120.0))
		timer -= dt
		if timer <= 0.0:
			push = Vector2.ZERO
			phase = "idle"
			timer = float(params.get("interval", 8.0))

## 风险收益点是否可拾取。灰潮主题**只在涨潮期**开放——这正是"风险—奖励—窗口"
## 里的那一环：结晶只在潮水里，想拿就得在减速区里站着。其余主题常开。
func rewards_open() -> bool:
	if mechanic == "mire":
		return phase == "active"
	return true

## 风道推力在 p 处的遮挡系数（1 = 无遮挡）。障碍物背风面才遮风。
func wind_shield_at(p: Vector2, wind_dir: Vector2) -> float:
	return terrain.wind_shield_at(p, wind_dir)

## 软推挤：把 p 推出障碍物。玩家与敌人共用同一条路径。
func resolve(p: Vector2, radius: float) -> Vector2:
	return terrain.resolve(p, radius)

func clear() -> void:
	terrain.clear()
	zones.clear()
	push = Vector2.ZERO
	phase = "idle"
	warn_timer = 0.0

## HUD 用的一行状态（中文）。
func status_text() -> String:
	if mechanic == "none":
		return ""
	match mechanic:
		"ice": return "霜原滑地"
		"mire":
			if phase == "warn":
				return "灰潮将涨 %.1fs" % maxf(0.0, warn_timer)
			if phase == "active":
				return "涨潮 %d 处 · 结晶可拾" % zones.size()
			if phase == "lull":
				return "退潮窗口 %.1fs" % maxf(0.0, timer)
			return "浅沼 涨潮%d秒" % maxi(0, ceili(timer))
		"wind":
			# 预警段与吹动段**都给剩余秒数**：v0.5.0 的吹动段只写"吹动中"，
			# 玩家无法判断还剩多久，于是"风"读成一次抖动而不是一个要应对的阶段。
			if phase == "warn":
				return "风起 %.1fs" % maxf(0.0, warn_timer)
			if phase == "active":
				return "风道吹动 %.1fs" % maxf(0.0, timer)
			return "风道 起风%d秒" % maxi(0, ceili(timer))
	return ""

## 结算事实：用于地图相关成就。
func facts() -> Dictionary:
	return {"map_id": id, "map_mechanic": mechanic}
