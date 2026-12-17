extends Control
## 炼狱窄视野的视野外预警方位提示。
## 只标记正在预警（windup/charge）且超出可见范围的攻击，不显示普通敌人，也不给出敌人的精确位置；
## 方位标记贴在视野边界上，因此不能当作透视。减少粒子时保留提示但停止脉动。
const MERGE_ANGLE := 0.22
const MAX_MARKS := 6
const VISIBLE_RATIO := 0.85
const RING_INSET := 18.0
const WINDUP_REFERENCE := 1.3
const FIELD_DISTINCT_SHAPES := true
var marks: Array[Dictionary] = []
## 场地机制提示：视野外的次灯（熄灭/正在被吹熄）与誓言钟（敲钟窗口/将至）。
## 与红色三角预警同圈绘制，但用不同形状：次灯是菱形，钟是圆环——不靠颜色区分。
var field_marks: Array[Dictionary] = []
var radius := 240.0
var elapsed := 0.0
var reduced_motion := false

func setup(vision_radius: float) -> void:
	radius = vision_radius
	position = Vector2.ZERO
	size = Vector2(1280, 800)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 1
	visible = false

func refresh(world: Node, radius_override: float = 0.0) -> void:
	if radius_override > 0.0:
		radius = radius_override
	reduced_motion = bool(world.effects.reduced_motion)
	elapsed = world.elapsed
	# 只在本局战斗进行时提示；菜单、暂停、升级与结算都不出现。
	visible = world.director.difficulty == "nightmare" and world.state == "playing" and not world.player.dead
	if not visible:
		marks.clear()
		field_marks.clear()
		queue_redraw()
		return
	var visible_radius: float = radius * VISIBLE_RATIO
	marks = collect(world.player.position, world.enemies, visible_radius, world.ARENA, radius - RING_INSET, MAX_MARKS)
	field_marks = collect_field(world, visible_radius, radius - RING_INSET, world.ARENA)
	queue_redraw()

static func collect(origin: Vector2, enemies: Array, visible_radius: float, arena: Rect2, ring_radius: float, limit: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for enemy in enemies:
		if enemy.dead or not enemy.phase in ["windup", "charge"]:
			continue
		var source: Vector2 = enemy.warning_position if enemy.has_area_warning() else enemy.position
		var offset: Vector2 = source - origin
		var distance := offset.length()
		if distance <= visible_radius:
			continue
		found.append({"angle":offset.angle(), "distance":distance, "urgency":urgency_for(enemy)})
	# 同时预警数有上限；若仍过多，优先保留最近的威胁，限制屏幕噪声。
	found.sort_custom(func(a, b): return a.distance < b.distance)
	var result: Array[Dictionary] = []
	for threat in found:
		# 六个方向已满也要检查现有方向：稍远但马上命中的一击不能被近处慢蓄力吞掉。
		# 聚合只提升紧急度；方向与落点仍取最近来源，不泄露敌人精确位置。
		var merged := false
		for mark in result:
			if absf(angle_difference(mark.angle, threat.angle)) < MERGE_ANGLE:
				mark.urgency = maxf(float(mark.urgency), float(threat.urgency))
				merged = true
				break
		if merged or result.size() >= limit:
			continue
		threat.direction = Vector2.RIGHT.rotated(threat.angle)
		threat.point = (origin + threat.direction * ring_radius).clamp(arena.position + Vector2.ONE * 16, arena.end - Vector2.ONE * 16)
		result.append(threat)
	return result

## 场地物件提示：只提示“需要你注意”的视野外目标——熄灭或正在被吹熄的次灯、正在敲钟或即将敲钟的誓言钟。
static func collect_field(world: Node, visible_radius: float, ring_radius: float, arena: Rect2) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if is_instance_valid(world.lamp_chain):
		for lamp in world.lamp_chain.nodes():
			if lamp.is_lit() and lamp.snuff <= 0.05:
				continue
			var offset: Vector2 = lamp.position - world.player.position
			if offset.length() <= visible_radius:
				continue
			found.append({"kind": "lamp", "angle": offset.angle(), "distance": offset.length(), "urgency": 1.0 if lamp.snuff > 0.05 else 0.6})
	if is_instance_valid(world.oath_bell):
		var bell = world.oath_bell
		var alert: bool = bell.tolling() or bell.timer <= 3.0
		if alert and bell.active_oaths() > 0:
			var offset_bell: Vector2 = bell.position - world.player.position
			if offset_bell.length() > visible_radius:
				found.append({"kind": "bell", "angle": offset_bell.angle(), "distance": offset_bell.length(), "urgency": 1.0 if bell.tolling() else 0.7})
	found.sort_custom(func(a, b): return a.distance < b.distance)
	var result: Array[Dictionary] = []
	for item in found:
		if result.size() >= 4:
			break
		item.direction = Vector2.RIGHT.rotated(item.angle)
		item.point = (world.player.position + item.direction * ring_radius).clamp(arena.position + Vector2.ONE * 16, arena.end - Vector2.ONE * 16)
		result.append(item)
	return result

static func urgency_for(enemy: Node2D) -> float:
	# 剩余预警越短越亮；冲锋阶段固定最亮，避免每帧抖动。
	if enemy.phase == "charge":
		return 1.0
	return clampf(1.0 - enemy.windup / WINDUP_REFERENCE, 0.45, 1.0)

static func pulse_scale(time: float, reduced_motion: bool) -> float:
	# 减少粒子时保持恒定亮度，不做呼吸式闪烁。
	return 1.0 if reduced_motion else 0.84 + 0.16 * sin(time * TAU / 1.15)

func _draw() -> void:
	var pulse := pulse_scale(elapsed, reduced_motion)
	for mark in field_marks:
		# 次灯=菱形（琥珀），誓言钟=圆环（青蓝）：形状与颜色双重区分。
		var point: Vector2 = mark.point
		var alpha: float = (0.45 + 0.45 * mark.urgency) * pulse
		if str(mark.kind) == "lamp":
			var size := 11.0
			var diamond := PackedVector2Array([point + Vector2(0, -size), point + Vector2(size, 0), point + Vector2(0, size), point + Vector2(-size, 0)])
			draw_colored_polygon(diamond, Color(1.0, 0.8, 0.45, alpha))
			draw_polyline(PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]]), Color(0.05, 0.02, 0.04, minf(1.0, alpha + 0.3)), 2.0, true)
			draw_circle(point, 3.0, Color("2a2118"))
		else:
			draw_circle(point, 10.0, Color(0.45, 0.75, 0.9, alpha * 0.55))
			draw_arc(point, 10.0, 0, TAU, 24, Color(0.55, 0.85, 1.0, minf(1.0, alpha + 0.25)), 2.5, true)
			draw_arc(point, 4.0, 0, TAU, 16, Color(0.9, 0.97, 1.0, alpha), 2.0, true)
	for mark in marks:
		var direction: Vector2 = mark.direction
		var side: Vector2 = direction.orthogonal()
		var point: Vector2 = mark.point
		var alpha: float = (0.5 + 0.42 * mark.urgency) * pulse
		var tip: Vector2 = point + direction * 14
		var back: Vector2 = point - direction * 9
		var shape := PackedVector2Array([tip, back + side * 10, back - side * 10])
		draw_colored_polygon(shape, Color(1.0, 0.4, 0.32, alpha))
		draw_polyline(PackedVector2Array([shape[0], shape[1], shape[2], shape[0]]), Color(0.05, 0.02, 0.04, minf(1.0, alpha + 0.3)), 2.0, true)
		# 高紧迫度用第二道静态尾刻区分。关闭脉动或无法分辨红色时仍能读出阶段。
		if float(mark.urgency) >= 0.84:
			var tail := back - direction * 5.0
			var left := tail + side * 6.0
			var right := tail - side * 6.0
			draw_line(left, right, Color(0.05, 0.02, 0.04, alpha), 5.0, true)
			draw_line(left, right, Color(1.0, 0.91, 0.73, alpha), 2.5, true)
