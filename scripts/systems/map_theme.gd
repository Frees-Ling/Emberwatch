extends RefCounted
## 地图主题（v0.4.0 C36）：只改走位方式与周期事件，不加墙体、不做寻路。
##
## 三个主题（数据来自 data/maps.json）：
## - frostfield 霜原滑地：玩家/敌人都带惯性，起步与刹车要提前量；
## - mire 灰潮浅沼：周期涨潮，预警圈内移动变慢，潮退恢复；
## - wind 钟楼风道：预警箭头后全场被推向一侧，双方都受影响。
## 所有机制都先给预警再生效，并且都可躲——这是“无预警即死”红线的实现层保证。
const MAX_ZONES := 4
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

func setup(entry: Dictionary) -> void:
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
		world.ui.toast("灰潮浅沼：预警圈亮起，潮水正在涌上来")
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
		# 潮水停在原地一段时间后回落（只用一个计时器，避免状态无限增长）。
		if timer <= 0.0:
			phase = "idle"
			timer = float(params.get("interval", 7.0))
			zones.clear()
			last_event = "潮水退去"
			world.ui.toast("灰潮退去：地面恢复")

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

func clear() -> void:
	zones.clear()
	push = Vector2.ZERO
	phase = "idle"
	warn_timer = 0.0

## HUD 用的一行状态（中文）。
func status_text() -> String:
	if mechanic == "none":
		return ""
	match mechanic:
		"ice": return "霜原滑地：起步与刹车有滑行"
		"mire":
			if phase == "warn":
				return "灰潮将涨 %.1fs" % maxf(0.0, warn_timer)
			if phase == "active":
				return "灰潮淹没 %d 处" % zones.size()
			return "灰潮浅沼 · 下一次涨潮 %d 秒" % maxi(0, ceili(timer))
		"wind":
			if phase == "warn":
				return "风起预警 %.1fs" % maxf(0.0, warn_timer)
			if phase == "active":
				return "风道吹动中"
			return "钟楼风道 · 下一阵风 %d 秒" % maxi(0, ceili(timer))
	return ""

## 结算事实：用于地图相关成就。
func facts() -> Dictionary:
	return {"map_id": id, "map_mechanic": mechanic}
