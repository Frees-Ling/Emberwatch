extends Node2D
## 誓言钟：决斗章节的场地机制。
##
## 规则（数据驱动，只在声明了 `bell` 的决斗章节生成）：
## - 每 interval 秒敲一次钟；敲钟前有 windup 秒的蓄力窗口，钟与人都会显示预警；
## - 窗口内对目标造成的伤害计入“打断”；达到 break_fraction 比例即打断成功：
##   目标誓言 -1、被震退（短时间不能移动与攻击）、可被追击；
## - 窗口内没打断：目标回复一小段生命并召唤回声（额外敌人），钟继续计；
## - 只要还有誓言未破，目标会缓慢回复生命（不是伤害减免），因此硬拼可行但更慢；
##   全部击破后钟静默，不再发起敲钟、额外治疗或回声。
##   破掉全部誓言后回复停止，并把“誓言破尽”写进章节事实。
## 这样决斗=等钟声、集火、撤开，与守灯的“分头点灯、清落单敌人”显著不同。
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const STAGGER_TIME := 2.6
const REGEN_FRACTION := 0.009
const HEAL_ON_FAIL := 0.06

var title := "誓言钟"
var interval := 9.5
var first_delay := 4.0
var windup := 2.4
var break_fraction := 0.12
var oaths := 3
var adds: Array = ["crawler", "crawler"]
var elapsed := 0.0
var phase := "wait"          # wait → tolling
var timer := 0.0             # 距离下一次敲钟 / 当前窗口剩余
var break_progress := 0.0    # 本窗口已累计的伤害
var break_needed := 1.0
var last_target_hp := -1.0
var tolls_failed := 0
var oaths_broken := 0
var stagger := 0.0
## 目标的“不能动/不能起手”剩余时间；由钟统一写入 target.channel，避免敌人自己卡死。
var channel_left := 0.0
var finished := false
var last_event := ""

func setup(data: Dictionary) -> void:
	title = str(data.get("name", "誓言钟"))
	interval = maxf(3.0, float(data.get("interval", 9.5)))
	first_delay = maxf(1.0, float(data.get("first", 4.0)))
	windup = maxf(0.8, float(data.get("windup", 2.4)))
	break_fraction = clampf(float(data.get("break_fraction", 0.12)), 0.02, 0.9)
	oaths = clampi(int(data.get("oaths", 3)), 1, 6)
	adds = (data.get("adds", ["crawler", "crawler"]) as Array).duplicate()
	position = data.get("position", Vector2(640, 330))
	timer = first_delay
	queue_redraw()

## 外部直接改动了目标生命（调试动作、剧情脚本）时同步打断计分基线，
## 否则这段差值会被当成“玩家打断”的伤害记账。
func sync_hp() -> void:
	var target: Node2D = _target_ref
	if is_instance_valid(target):
		last_target_hp = target.hp
		break_progress = 0.0

## 当前决斗目标（由主控制器在生成后写入）。
var _target_ref: Node2D = null

func bind_target(target: Node2D) -> void:
	_target_ref = target
	last_target_hp = -1.0
	break_progress = 0.0

## 只恢复通过可信决斗目标校验的窗口。普通生成/重绑继续走 bind_target。
func restore_target(target: Node2D, saved_window: Dictionary, allow_window: bool) -> void:
	bind_target(target)
	phase = "wait"
	timer = 0.0 if active_oaths() <= 0 else interval
	break_needed = 1.0
	channel_left = 0.0
	var saved_timer := _window_number(saved_window, "timer")
	var saved_stagger := _window_number(saved_window, "stagger")
	stagger = clampf(saved_stagger, 0.0, STAGGER_TIME) if is_finite(saved_stagger) else 0.0
	if active_oaths() > 0 and saved_window.get("phase", "") == "wait" and is_finite(saved_timer) and saved_timer > 0.0 and saved_timer <= maxf(interval, first_delay):
		timer = saved_timer
	if not is_instance_valid(target) or target.is_queued_for_deletion() or target.dead:
		return
	var target_hp: float = target.hp
	var max_hp: float = target.max_hp
	var saved_progress := _window_number(saved_window, "break_progress")
	var saved_needed := _window_number(saved_window, "break_needed")
	var saved_channel := _window_number(saved_window, "channel_left")
	var target_stagger: float = target.stagger
	if allow_window and is_finite(saved_channel) and is_finite(target_stagger):
		channel_left = clampf(saved_channel, 0.0, minf(STAGGER_TIME, maxf(0.0, maxf(stagger, target_stagger))))
	target.channel = channel_left
	if not is_finite(max_hp) or not is_finite(target_hp) or target_hp <= 0.0 or target_hp > max_hp:
		return
	# 保留已记账的进度，而不是把帧末尚未记账的生命差值当作恢复后的新命中。
	last_target_hp = target_hp
	break_needed = maxf(1.0, max_hp * break_fraction)
	if finished or active_oaths() <= 0 or oaths_broken < 0:
		return
	if not allow_window or saved_window.get("phase", "") != "tolling":
		return
	if not is_finite(saved_timer) or saved_timer <= 0.0 or saved_timer > windup:
		return
	if not is_finite(saved_needed) or not is_equal_approx(saved_needed, break_needed):
		return
	if not is_finite(saved_progress) or saved_progress < 0.0 or saved_progress >= break_needed:
		return
	if not is_finite(saved_channel) or saved_channel < saved_timer or saved_channel > windup + 0.05:
		return
	phase = "tolling"
	timer = saved_timer
	break_progress = saved_progress
	channel_left = saved_channel
	target.channel = channel_left

static func _window_number(saved_window: Dictionary, key: String) -> float:
	var value: Variant = saved_window.get(key)
	return float(value) if value is float or value is int else NAN

func active_oaths() -> int:
	return maxi(0, oaths - oaths_broken)

func tolling() -> bool:
	return phase == "tolling" and active_oaths() > 0 and not finished

## HUD 用的一行状态：剩余誓言 + 下一次钟声 / 打断进度。
func status_text() -> String:
	if finished:
		return ""
	if active_oaths() <= 0:
		return "誓言破尽 · 钟已静默"
	if tolling():
		return "打断 %d%%" % roundi(clampf(break_progress / maxf(1.0, break_needed), 0.0, 1.0) * 100.0)
	return "誓言 %d/%d 钟%d秒" % [active_oaths(), oaths, maxi(0, ceili(timer))]

func facts() -> Dictionary:
	return {"oaths_all_broken": active_oaths() == 0, "toll_failed": tolls_failed > 0}

func tick(dt: float, world: Node) -> void:
	if finished:
		return
	elapsed += dt
	queue_redraw()
	var target: Node2D = world.duel_target
	if not is_instance_valid(target) or target.dead:
		return
	if last_target_hp < 0.0:
		last_target_hp = target.hp
		break_needed = maxf(1.0, target.max_hp * break_fraction)
	# channel / stagger 的倒计时由这里统一管理：敌人自己不会减，忘记减就会永久僵直。
	# 零誓言旧档可能留着错误蓄力：只去掉蓄力锁，保留真正的震退。
	if active_oaths() <= 0 and phase == "tolling":
		channel_left = minf(channel_left, maxf(stagger, target.stagger))
	channel_left = maxf(0.0, channel_left - dt)
	target.channel = channel_left
	if target.stagger > 0.0:
		target.stagger = maxf(0.0, target.stagger - dt)
	stagger = maxf(0.0, stagger - dt)
	if active_oaths() <= 0:
		# 最后一层的震退仍自然结束。兼容旧续局曾误进入下一次蓄力的状态。
		phase = "wait"
		timer = 0.0
		break_progress = 0.0
		return
	_apply_oath_regen(dt, target)
	match phase:
		"wait":
			timer -= dt
			if timer <= 0.0:
				_begin_toll(world, target)
		"tolling":
			_account_damage(target)
			timer -= dt
			if break_progress >= break_needed:
				_break_oath(world, target)
			elif timer <= 0.0:
				_fail_toll(world, target)

func _begin_toll(world: Node, target: Node2D) -> void:
	phase = "tolling"
	timer = windup
	last_target_hp = target.hp
	break_progress = 0.0
	break_needed = maxf(1.0, target.max_hp * break_fraction)
	# 目标进入“唱钟”：不能移动也不能起手（move_to 与 can_begin_attack 都看 channel）。
	channel_left = windup + 0.05
	target.channel = channel_left
	world.effects.ring(position, 120, Color("89cbed"))
	world.audio.play_sfx("warning", -6, 0.3)
	world.ui.toast("%s响起：在钟声结束前打断它" % title)

## 只统计窗口内的净伤害：回复造成的血量上升不计入。
func _account_damage(target: Node2D) -> void:
	var delta: float = last_target_hp - target.hp
	if delta > 0.0:
		break_progress += delta
	last_target_hp = target.hp

func _break_oath(world: Node, target: Node2D) -> void:
	oaths_broken += 1
	phase = "wait"
	timer = 0.0 if active_oaths() == 0 else interval
	stagger = STAGGER_TIME
	channel_left = STAGGER_TIME
	target.channel = STAGGER_TIME
	# stagger 同时是“受伤 +25%”的标记，写在目标身上（combat.hurt_enemy 读取）。
	target.stagger = STAGGER_TIME
	target.slow_time = maxf(target.slow_time, STAGGER_TIME)
	world.effects.ring(target.position, 90, Color("ffdf9f"))
	world.effects.text(target.position - Vector2(0, 70), "誓言断裂 %d/%d" % [oaths_broken, oaths], Color("ffdf9f"))
	world.audio.play_sfx("kill", -6, 0.2)
	last_event = "打断钟声（%d/%d）" % [oaths_broken, oaths]
	if active_oaths() == 0:
		world.ui.toast("誓言破尽：钟已静默，不再为目标恢复生命")
	else:
		world.ui.toast("打断成功：誓言 %d/%d，目标被震退" % [oaths_broken, oaths])

func _fail_toll(world: Node, target: Node2D) -> void:
	tolls_failed += 1
	phase = "wait"
	timer = interval
	channel_left = 0.0
	target.channel = 0.0
	var hp_before: float = target.hp
	target.hp = minf(target.max_hp, target.hp + target.max_hp * HEAL_ON_FAIL)
	var healed: float = target.hp - hp_before
	last_target_hp = target.hp
	world.effects.text(target.position - Vector2(0, 70), "钟声未断", Color("ff9b8d"))
	world.audio.play_sfx("boss", -8, 0.3, 0.7)
	var spawned := 0
	for kind in adds:
		if world.enemies.size() >= 64:
			break
		if is_instance_valid(world.spawn_enemy(str(kind), false, Vector2.INF, 1.0, "bell")):
			spawned += 1
	var notice := "钟声落定"
	if healed > 0.0: notice += " · 目标恢复生命"
	if spawned > 0: notice += " · 召来 %d 个回声" % spawned
	world.ui.toast(notice)
	last_event = "钟声未断（+%d 回声）" % spawned

## 誓言未破时目标缓慢回复：硬拼可行但更慢，不靠“伤害减免”惩罚玩家。
func _apply_oath_regen(dt: float, target: Node2D) -> void:
	if active_oaths() <= 0:
		return
	if target.hp < target.max_hp:
		target.hp = minf(target.max_hp, target.hp + target.max_hp * REGEN_FRACTION * dt)
	last_target_hp = maxf(last_target_hp, target.hp)

func _draw() -> void:
	var ring := Color("89cbed") if not tolling() else Color("ffdf9f")
	if active_oaths() > 0:
		draw_circle(Vector2.ZERO, 128, Color(0.5, 0.77, 0.93, 0.04))
		draw_arc(Vector2.ZERO, 118, 0, TAU, 64, Color(ring.r, ring.g, ring.b, 0.25), 2, true)
	# 钟体：程序绘制，不依赖任何素材。
	draw_colored_polygon(PackedVector2Array([Vector2(-20, -6), Vector2(20, -6), Vector2(11, -30), Vector2(-11, -30)]), Color("42586b"))
	draw_rect(Rect2(-22, -6, 44, 8), Color("33455a"))
	draw_circle(Vector2(0, 6), 6, Color("e6c98a") if not tolling() else Color("fff3b8"))
	if tolling():
		var remain := clampf(timer / maxf(0.1, windup), 0.0, 1.0)
		draw_arc(Vector2.ZERO, 40, -PI / 2, -PI / 2 + TAU * remain, 40, Color("ffcf86"), 4, true)
		draw_circle(Vector2.ZERO, 26 + (1.0 - remain) * 10, Color(1.0, 0.87, 0.6, 0.10))
	draw_string(FONT, Vector2(0, -46), "%s · 誓言 %d/%d" % [title, active_oaths(), oaths], HORIZONTAL_ALIGNMENT_CENTER, -1, 15, Color("ffdf9f"))
	var ground_note := "窗口内打断，否则钟声落定" if active_oaths() > 0 else "钟已静默"
	draw_string(FONT, Vector2(0, 64), ground_note, HORIZONTAL_ALIGNMENT_CENTER, -1, 13, Color("9ab4b8"))
