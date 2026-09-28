extends Node2D
## 余烬祭坛（v0.6.0）：把"风险换收益"做成一个看得见、可拒绝、可中断的场地抉择。
##
## 为什么需要它：v0.5.0 的资源全是**单向获得**——打怪掉补给、幕间白拿三选一、
## 站进次灯圈就回血。玩家没有任何一刻需要"拿什么去换"。祭坛把这个决定补上：
## 想拿它给的东西，就得先在原地站住一段时间，并且在这段时间里承受额外的压力。
##
## 规则（全部数据驱动，只在声明了 `altar` 的幕生成）：
##   1 祭坛有明确的位置与半径（章节数据给），地面画一圈符文，靠近时 HUD 出提示；
##   2 玩家站进圈内即开始充能，充能进度画成弧线；**离开就缓慢回落**，不是一次性判定；
##   3 充能期间：玩家受到的伤害 +{risk_damage}（默认 50%），并且每 {wave_every} 秒
##     引一波指定敌人（默认按幕池抽 7 秒一次、每次 2 只）——这就是"风险"的可见形式；
##   4 风险在**开始充能前**就写在提示里（靠近时的 toast + HUD 行），不做突然袭击；
##   5 充满即结算 {boon}，祭坛熄灭（一次性），并播一次增益提示；
##   6 玩家倒下 / 换幕 / 重开 / 章节结束都会清掉祭坛与它引来的波次（由主控制器统一回收）。
##
## 失败情况：离开圈 → 进度回落、无奖励、已引来的敌人仍然要处理（这是"试过就知道代价"）；
## 充能中被打断（受伤不会打断，只有死亡会）→ 与死亡同一路径处理。

const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const EMIT_INTERVAL := 7.0
const EMIT_FIRST := 2.5
const DECAY_RATE := 0.45        # 离开时每秒回落的比例
const CHARGE_MIN := 1.0

var title := "余烬祭坛"
var radius := 86.0
var charge_time := 5.0
var risk_damage := 1.5
var emit_interval := EMIT_INTERVAL
var emit_count := 2
var wave_pool: Array = []
var boon: Dictionary = {}
var boon_text := ""
var hint := ""

var progress := 0.0
var charging := false
var spent := false
var emit_timer := EMIT_FIRST
var emitted := 0
var last_event := ""
var world: Node = null

func setup(data: Dictionary, controller: Node) -> void:
	world = controller
	title = str(data.get("name", "余烬祭坛"))
	radius = maxf(24.0, float(data.get("radius", 86.0)))
	charge_time = maxf(CHARGE_MIN, float(data.get("charge", 5.0)))
	risk_damage = maxf(1.0, float(data.get("risk_damage", 1.5)))
	emit_interval = maxf(2.0, float(data.get("wave_every", EMIT_INTERVAL)))
	emit_count = clampi(int(data.get("wave_count", 2)), 0, 6)
	wave_pool = (data.get("pool", []) as Array).duplicate()
	boon = (data.get("boon", {}) as Dictionary).duplicate(true)
	boon_text = str(data.get("boon_text", ""))
	hint = str(data.get("hint", ""))
	position = data.get("position", Vector2(640, 300))
	z_index = -1
	queue_redraw()

func active() -> bool:
	return not spent

## 玩家是否站在充能圈内。
func player_inside() -> bool:
	if not is_instance_valid(world) or not is_instance_valid(world.player):
		return false
	return not world.player.dead and position.distance_to(world.player.position) <= radius

## 风险倍率：充能期间玩家的受伤放大。由 CombatSystem 在结算伤害时读取。
func damage_taken_multiplier() -> float:
	return risk_damage if (charging and not spent) else 1.0

## HUD 用的一行状态。已熄灭返回空串，不占位置。
func status_text() -> String:
	if spent:
		return ""
	if charging:
		return "祭坛 %d%% 受伤×%.1f" % [roundi(progress * 100.0), risk_damage]
	if player_inside():
		return "祭坛 站立充能 受伤×%.1f" % risk_damage
	return "祭坛 %s" % (boon_text if boon_text != "" else "未充能")

func facts() -> Dictionary:
	return {"altar_used": spent, "altar_emitted": emitted}

func tick(dt: float, world_ref: Node) -> void:
	if spent:
		return
	var inside := player_inside()
	if inside != charging:
		charging = inside
		if charging:
			last_event = "开始充能"
			world_ref.ui.toast("%s：站稳 %d 秒。充能期间你受到的伤害 ×%.1f" % [title, roundi(charge_time), risk_damage])
			world_ref.audio.play_sfx("skill", -9, 0.2)
		else:
			last_event = "离开充能圈"
			world_ref.ui.toast("%s：离开了，进度会缓慢回落" % title)
	if charging:
		progress = minf(1.0, progress + dt / charge_time)
		emit_timer -= dt
		if emit_timer <= 0.0 and emit_count > 0:
			emit_timer = emit_interval
			_emit(world_ref)
		if progress >= 1.0:
			_complete(world_ref)
	else:
		progress = maxf(0.0, progress - dt * DECAY_RATE)
	queue_redraw()

## 充能的代价：引一波敌人。数量与种类都来自数据，且受既有的容器上限与预算约束。
func _emit(world_ref: Node) -> void:
	var pool: Array = wave_pool
	if pool.is_empty():
		pool = (world_ref.director.current().pool as Array).duplicate()
	var spawned := 0
	for i in range(emit_count):
		if world_ref.enemies.size() >= 64:
			break
		if pool.is_empty():
			break
		var kind := str(pool[world_ref.rng.randi_range(0, pool.size() - 1)])
		# 祭坛引来的敌人从祭坛边缘出现：压力有明确的来源，玩家能看懂是谁招来的。
		var angle: float = world_ref.rng.randf_range(0.0, TAU)
		var at: Vector2 = (position + Vector2.RIGHT.rotated(angle) * (radius + 40.0)).clamp(
			world_ref.ARENA.position + Vector2.ONE * 30.0, world_ref.ARENA.end - Vector2.ONE * 30.0)
		if world_ref.spawn_enemy(kind, false, at, 1.0, "altar") != null:
			spawned += 1
	if spawned > 0:
		emitted += spawned
		last_event = "引来 %d 只" % spawned
		world_ref.effects.ring(position, radius + 30.0, Color("ef6b77"))
		world_ref.effects.text(position - Vector2(0, radius + 18.0), "祭坛引来 %d 只" % spawned, Color("ff9b8d"), 16)
		world_ref.audio.play_sfx("warning", -9, 0.3)

func _complete(world_ref: Node) -> void:
	spent = true
	charging = false
	progress = 1.0
	last_event = "充能完成"
	world_ref.effects.ring(position, radius * 1.25, Color("ffdf9f"))
	world_ref.effects.text(position - Vector2(0, radius + 20.0), "祭坛回应", Color("ffdf9f"), 18)
	world_ref.audio.play_sfx("upgrade", -5, 0.25)
	var note: String = world_ref.apply_boon(boon, title)
	world_ref.ui.toast(note if note != "" else ("%s 已回应" % title))
	queue_redraw()

func _draw() -> void:
	if spent:
		# 熄灭的祭坛只留一圈灰痕：玩家一眼看得出"这里用过了"，不必再回来。
		draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color(0.35, 0.32, 0.3, 0.35), 2.0, true)
		draw_string(FONT, Vector2(-radius, 18), "已熄灭", HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, 13, Color(0.55, 0.5, 0.48))
		return
	var glow := 0.10 + 0.18 * progress + (0.06 if charging else 0.0)
	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.55, 0.3, glow * 0.5))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 56, Color(1.0, 0.7, 0.35, 0.35 + 0.3 * progress), 2.5, true)
	# 符文：六道短刻线，充能时随进度点亮，不依赖任何素材。
	for i in range(6):
		var angle := TAU * i / 6.0
		var lit: bool = progress > float(i) / 6.0
		draw_line(Vector2.RIGHT.rotated(angle) * (radius * 0.55), Vector2.RIGHT.rotated(angle) * (radius * 0.85),
			Color("ffcf86") if lit else Color(0.6, 0.55, 0.5, 0.5), 2.0, true)
	draw_circle(Vector2.ZERO, 10.0, Color("ff9b52") if charging else Color(0.65, 0.45, 0.32))
	# 充能进度弧：实心弧从 12 点方向顺时针长出来，停手时会看到它回落。
	if progress > 0.001:
		draw_arc(Vector2.ZERO, radius + 8.0, -PI / 2, -PI / 2 + TAU * progress, 56, Color("ffdf9f"), 4.0, true)
	draw_string(FONT, Vector2(-radius, -radius - 10.0), title, HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, 15, Color("ffcf86"))
	if hint != "" and not charging:
		draw_string(FONT, Vector2(-radius - 30.0, radius + 22.0), hint, HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0 + 60.0, 13, Color("9ab4b8"))
