extends Node2D
const TEXT_FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
var death_echoes: Array[Dictionary]=[]
var particles: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var labels: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var reduced_motion := false
var auto_reduce := false
var particle_cap:=preload("res://scripts/systems/runtime_budget.gd").value("particles",320)
var ring_cap:=preload("res://scripts/systems/runtime_budget.gd").value("rings",32)

func burst(p: Vector2, color: Color, count: int = 8) -> void:
	# 低动态与自动降载本来就不画这些粒子，不为不可见的粒子分配字典。
	if reduced_motion or auto_reduce:
		return
	for i in range(mini(count, particle_cap - particles.size())):
		particles.append({"p": p, "v": Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(45, 150), "life": 0.45, "max": 0.45, "color": color})

func ring(p: Vector2, radius: float, color: Color) -> void:
	if rings.size() < ring_cap:
		rings.append({"p": p, "r": radius, "life": 0.45, "color": color})

func text(p: Vector2, value: String, color: Color, size: int = 17) -> void:
	# 满屏普通伤害数字时，机制提示仍应有位置；同级文字不互相挤掉。
	if _admit_label(true):
		labels.append({"p": p, "value": value, "color": color, "life": 0.8 if size > 17 else 0.7, "size": size})

## 优先级：机制文字 > 暴击 > 普通数字。满载才扫描，替换最老的低优先数字。
func _admit_label(is_notice: bool) -> bool:
	if labels.size() < MAX_LABELS:
		return true
	var first_critical := -1
	for i in range(labels.size()):
		var item: Dictionary = labels[i]
		if item.get("merge_key", "") != "damage":
			continue
		if not bool(item.get("critical", false)):
			labels.remove_at(i)
			return true
		if first_critical < 0:
			first_critical = i
	if is_notice and first_critical >= 0:
		labels.remove_at(first_critical)
		return true
	return false

## ---------------------------------------------------------------- 反馈合并（v0.6.0）
##
## 为什么必须合并：高 DPS 构筑下每帧都有命中，`combat_system.hurt_enemy()` 每次命中飘一个字。
## 60 条上限**几帧就满**，于是真正要读的信息（暴击、大额伤害）被淹没在噪声里；
## 玩家看到的不是"打得很爽"，而是"屏幕上全是数字看不清"。这与 §43「危险提示优先清晰」
## 是同一条原则：反馈的价值在于**可读**，不在于数量。
##
## 合并规则（伤害数字）：
##   · 同类型（伤害/暴击分开）、同字号、位置相距 ≤ MERGE_RADIUS、且年龄 ≤ MERGE_WINDOW 的浮字
##     → **累加数值并计数**，刷新寿命，位置取两者中点（读数跟着战斗走）
##   · 显示为 `数值 ×N`，N ≥ 2 才显示
## 上限仍是 60：合并不提高占用，只提高同样的上限能承载的命中数。

static var MAX_LABELS := preload("res://scripts/systems/runtime_budget.gd").value("labels",60)
const MERGE_RADIUS := 52.0
const MERGE_WINDOW := 0.22
## 连杀合并：窗口内累计到 COMBO_MIN 只才播一次合并反馈。
const COMBO_WINDOW := 0.35
const COMBO_MIN := 3
const MAX_COMBO := 32

var combo_count := 0
var combo_center := Vector2.ZERO
var combo_timer := 0.0
var combo_crit := false

## 伤害数字：带合并。`critical` 与普通伤害**不合并到一起**——
## 暴击是要被看见的事件，把它平均进一堆白字里等于取消它。
func damage_number(p: Vector2, amount: float, critical: bool = false) -> void:
	for item in labels:
		if str(item.get("merge_key", "")) != "damage":
			continue
		if bool(item.get("critical", false)) != critical:
			continue
		if float(item.get("age", 99.0)) > MERGE_WINDOW:
			continue
		var anchor: Vector2 = item.get("anchor", item["p"])
		if anchor.distance_squared_to(p) > MERGE_RADIUS * MERGE_RADIUS:
			continue
		item["amount"] = float(item.get("amount", 0.0)) + amount
		item["count"] = int(item.get("count", 1)) + 1
		item["age"] = 0.0
		item["life"] = maxf(float(item["life"]), 0.55)
		var next_anchor := (anchor + p) * 0.5
		item["p"] += next_anchor - anchor
		item["anchor"] = next_anchor
		item["value"] = _damage_text(item)
		return
	if labels.size() >= MAX_LABELS and (not critical or not _admit_label(false)):
		return
	labels.append({
		"p": p, "anchor": p, "color": Color("ffdb73") if critical else Color("f4ead6"),
		"size": 23 if critical else 17, "life": 0.8 if critical else 0.7, "age": 0.0,
		"merge_key": "damage", "critical": critical, "amount": amount, "count": 1,
		"value": _damage_text({"amount": amount, "count": 1, "critical": critical}),
	})

func _damage_text(item: Dictionary) -> String:
	var prefix := "暴击 " if bool(item.get("critical", false)) else ""
	var body := str(roundi(float(item.get("amount", 0.0))))
	var count := int(item.get("count", 1))
	return prefix + body + ("" if count <= 1 else " ×%d" % count)

## 击杀计数：用于连杀合并反馈。
##
## 清场要有"一下清掉一片"的即时回报，但不能每只怪都播一次完整的死亡特效 + 浮字 + 音效——
## 后期一次涌潮能同时死十几只，逐个播会既糊又卡。这里只是**累加**，
## 真正的反馈在 `tick()` 里按窗口合并播出一次。
func note_kill(p: Vector2, critical: bool = false) -> void:
	if combo_count == 0:
		combo_center = p
	else:
		combo_center = combo_center.lerp(p, 0.35)
	combo_count = mini(MAX_COMBO, combo_count + 1)
	combo_timer = COMBO_WINDOW
	combo_crit = combo_crit or critical

## 连杀窗口到期：够 COMBO_MIN 就播一次合并反馈（一行字 + 一圈环 + 一个音效），
## 不够就静默结束——零星的击杀本来就有各自的命中反馈，不需要再来一条。
## 返回本次合并播出的击杀数（0 = 没播），供测试断言"合并不是把反馈吞掉"。
func flush_combo(sfx: Callable = Callable()) -> int:
	var count := combo_count
	var critical := combo_crit
	var center := combo_center
	combo_count = 0
	combo_timer = 0.0
	combo_crit = false
	if count < COMBO_MIN:
		return 0
	text(center - Vector2(0, 18), "清场 ×%d" % count, Color("ffdb73") if critical else Color("ffcf86"), 21)
	ring(center, 46.0 + 3.0 * float(count), Color("ffcf86"))
	if sfx.is_valid():
		sfx.call(count)
	return count

## 供测试与 HUD 读：当前连杀窗口里累计了几只。
func combo_pending() -> int:
	return combo_count

func death_echo(actor: Node2D) -> void:
	if reduced_motion or auto_reduce or actor.animation == null or actor.animation.sprite_frames == null:
		return
	var frames: SpriteFrames = actor.animation.sprite_frames
	if not frames.has_animation("death") or frames.get_frame_count("death") == 0:
		return
	if death_echoes.size()>=preload("res://scripts/systems/runtime_budget.gd").value("death_echoes",24): death_echoes.pop_front()
	death_echoes.append({"p":actor.position,"frames":frames,"age":0.0,"size":actor.radius*3.4,"flip":actor.sprite.flip_h})

func tick(dt: float) -> void:
	for i in range(death_echoes.size()-1,-1,-1):
		death_echoes[i].age+=dt
		if death_echoes[i].age>=.65: death_echoes.remove_at(i)
	for i in range(particles.size() - 1, -1, -1):
		particles[i].p += particles[i].v * dt
		particles[i].v *= exp(-4 * dt)
		particles[i].life -= dt
		if particles[i].life <= 0:
			particles.remove_at(i)
	for i in range(rings.size() - 1, -1, -1):
		rings[i].life -= dt
		if rings[i].life <= 0:
			rings.remove_at(i)
	for i in range(labels.size() - 1, -1, -1):
		if not reduced_motion:
			labels[i].p.y -= 30 * dt
			if labels[i].has("anchor"):
				# 持续合并时可以延寿，但数字不能一路飘进 HUD。
				labels[i].p.y = maxf(labels[i].p.y, labels[i].anchor.y - 24.0)
		labels[i].life -= dt
		# age 只对**可合并**的浮字有意义（伤害数字）；它决定"还能不能并进这一条"。
		labels[i]["age"] = float(labels[i].get("age", 99.0)) + dt
		if labels[i].life <= 0:
			labels.remove_at(i)
	# 连杀合并：窗口到期才播一次。音效回调由主控制器给（本系统不依赖 audio）。
	if combo_count > 0:
		combo_timer -= dt
		if combo_timer <= 0.0:
			flush_combo(combo_sfx)
	queue_redraw()

## 合并反馈的音效出口。主控制器在装配时接上 `audio.play_sfx("kill", ...)`；
## 没接上时静默（EffectsSystem 不持有 audio 引用，保持可单测）。
var combo_sfx := Callable()

func clear() -> void:
	death_echoes.clear()
	particles.clear()
	rings.clear()
	labels.clear()
	combo_count = 0
	combo_timer = 0.0
	combo_crit = false
	queue_redraw()

func _draw() -> void:
	for echo in death_echoes:
		if reduced_motion or auto_reduce:
			break
		var frames: SpriteFrames=echo.frames
		var frame:=mini(frames.get_frame_count("death")-1,int(echo.age*12))
		var texture:=frames.get_frame_texture("death",frame)
		var at: Vector2=echo.p
		var size:=Vector2.ONE*float(echo.size)
		if echo.flip: size.x=-size.x
		draw_texture_rect(texture,Rect2(at-size*.5,size),false,Color(1,1,1,1-float(echo.age)/.65))
	if not (reduced_motion or auto_reduce):
		for particle in particles:
			var c: Color = particle.color
			c.a = particle.life / particle.max
			draw_circle(particle.p, 2.5, c)
	for effect in rings:
		var c: Color = effect.color
		c.a = effect.life / 0.45
		# 低动态模式直接显示最终范围，仅淡出，不扫过玩家脚下。
		var radius: float = effect.r if reduced_motion else effect.r * (1 - effect.life / 0.6)
		draw_arc(effect.p, radius, 0, TAU, 32 if auto_reduce else 48, c, 3, true)
	for item in labels:
		var c: Color = item.color
		c.a = minf(1, item.life * 2)
		draw_string(TEXT_FONT, item.p + Vector2(1.5, 2), item.value, HORIZONTAL_ALIGNMENT_CENTER, -1, item.size, Color(0.02, 0.03, 0.06, c.a))
		draw_string(TEXT_FONT, item.p, item.value, HORIZONTAL_ALIGNMENT_CENTER, -1, item.size, c)
