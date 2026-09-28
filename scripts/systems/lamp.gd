extends Node2D
## 次灯：守灯章节的第二种场地对象。可被点亮、被灰潮吹熄、被预警攻击打灭。
## 与灯芯一样不是 ActorBase，只在主控制器允许模拟时 tick。
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
enum State { DARK, CHARGING, LIT }

var title := "次灯"
var radius := 96.0       # 充能半径：玩家站进来才能点亮
var halo := 150.0        # 灯区半径：照亮范围，近战敌人在这里变慢
var charge_time := 2.4   # 点亮所需秒数
var state := State.DARK
var charge := 0.0        # 0..1 充能进度
var snuff := 0.0         # 0..1 吹熄进度
var hit_flash := 0.0
var elapsed := 0.0
var lit_ever := false
var snuff_started := false
var snuff_warned := false

func setup(data: Dictionary) -> void:
	title = str(data.get("name", "次灯"))
	radius = float(data.get("radius", 96.0))
	halo = float(data.get("halo", maxf(radius * 1.6, radius + 40.0)))
	charge_time = maxf(0.4, float(data.get("charge", 2.4)))
	position = data.get("position", Vector2.ZERO)
	queue_redraw()

func is_lit() -> bool:
	return state == State.LIT

func ratio() -> float:
	return 1.0 if state == State.LIT else clampf(charge, 0.0, 1.0)

## 玩家在灯旁充能；返回本帧是否完成点亮。
func charge_tick(dt: float, in_range: bool) -> bool:
	if state == State.LIT:
		return false
	if in_range:
		charge += dt / charge_time
		state = State.CHARGING
		if charge >= 1.0:
			charge = 1.0
			state = State.LIT
			lit_ever = true
			queue_redraw()
			return true
	else:
		# 离开后进度缓慢回落：既允许“点一半先撤”，也不会让进度无限保留。
		charge = maxf(0.0, charge - dt * 0.35 / charge_time)
		if charge <= 0.0:
			state = State.DARK
	queue_redraw()
	return false

## 灰潮吹熄：进度到 1 就熄灭。返回本帧是否被吹熄。
func snuff_tick(dt: float, pressure: float) -> bool:
	if state != State.LIT:
		return false
	if pressure > 0.0:
		snuff = minf(1.0, snuff + dt * pressure)
		snuff_started = true
		if snuff >= 1.0:
			extinguish()
			return true
	else:
		snuff = maxf(0.0, snuff - dt * 0.5)
	queue_redraw()
	return false

## 预警攻击（范围爆炸 / 光束）命中灯区：立刻熄灭，并在状态里保留原因。
func extinguish() -> void:
	if state != State.LIT and state != State.CHARGING:
		return
	state = State.DARK
	charge = 0.0
	snuff = 0.0
	snuff_started = false
	hit_flash = 0.35
	queue_redraw()

func tick(dt: float) -> void:
	elapsed += dt
	hit_flash = maxf(0.0, hit_flash - dt)
	queue_redraw()

func _draw() -> void:
	var lit := state == State.LIT
	var core := Color("ffcf86") if lit else Color("6d5a45")
	if state == State.CHARGING:
		core = Color("b08a54")
	# 灯区：亮着时是柔和光圈；被吹熄时是收缩的警示环（预警，不是即时惩罚）。
	if lit:
		draw_circle(Vector2.ZERO, halo, Color(1.0, 0.78, 0.42, 0.05))
		draw_arc(Vector2.ZERO, halo, 0, TAU, 64, Color(1.0, 0.78, 0.42, 0.22), 2, true)
		if snuff > 0.0:
			# 吹熄进度：环从满圈收到熄灭，像倒计时一样可读。
			draw_arc(Vector2.ZERO, halo - 10, -PI / 2, -PI / 2 + TAU * (1.0 - snuff), 48, Color("ff8b6b"), 4, true)
	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.75, 0.4, 0.06))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color(1.0, 0.72, 0.35, 0.20), 1, true)
	draw_circle(Vector2.ZERO, 16, Color("2a2118"))
	draw_circle(Vector2.ZERO, 11, core)
	if lit:
		draw_circle(Vector2.ZERO, 5.5, Color("fff4d0"))
	if state == State.CHARGING:
		# 充能进度环：和血条一样直接读数值，不靠颜色区分。
		draw_arc(Vector2.ZERO, 22, -PI / 2, -PI / 2 + TAU * charge, 32, Color("ffe6b0"), 4, true)
	if hit_flash > 0.0:
		draw_arc(Vector2.ZERO, 26, 0, TAU, 32, Color(1.0, 0.55, 0.45, hit_flash / 0.35), 3, true)
	var caption := "%s %s" % [title, "亮" if lit else ("%.0f%%" % (charge * 100.0) if state == State.CHARGING else "灭")]
	draw_string(FONT, Vector2(0, -28), caption, HORIZONTAL_ALIGNMENT_CENTER, -1, 14, Color("ffdf9f") if lit else Color("9ab4b8"))
