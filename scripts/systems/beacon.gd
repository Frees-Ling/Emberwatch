extends Node2D
## 防守目标的灯芯/钟壁：只有主控制器在战斗允许时才 tick，被摧毁时发一次信号。
signal destroyed(beacon: Node2D)
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
var title := "灯芯"
var hp := 120.0
var max_hp := 120.0
var radius := 26.0
var hit_flash := 0.0
var elapsed := 0.0
var damaged := false

func setup(beacon_name: String, beacon_hp: float) -> void:
	title = beacon_name
	max_hp = maxf(1.0, beacon_hp)
	hp = max_hp
	queue_redraw()

func take_damage(amount: float) -> bool:
	if hp <= 0.0 or amount <= 0.0:
		return false
	hp = maxf(0.0, hp - amount)
	hit_flash = 0.2
	damaged = true
	if hp <= 0.0:
		destroyed.emit(self)
	queue_redraw()
	return true

func tick(dt: float) -> void:
	elapsed += dt
	hit_flash = maxf(0.0, hit_flash - dt)
	queue_redraw()

func ratio() -> float:
	return clampf(hp / max_hp, 0.0, 1.0)

func _draw() -> void:
	var pulse := 1.0 + sin(elapsed * 2.4) * 0.04
	draw_circle(Vector2.ZERO, radius * 1.9, Color(1.0, 0.72, 0.35, 0.06))
	draw_arc(Vector2.ZERO, radius * 1.35, 0, TAU, 48, Color(1.0, 0.72, 0.35, 0.35), 2, true)
	draw_circle(Vector2.ZERO, radius * pulse, Color("2a2118"))
	draw_circle(Vector2.ZERO, radius * 0.72 * pulse, Color("ffcf86") if hp > max_hp * 0.35 else Color("ff8b6b"))
	draw_circle(Vector2.ZERO, radius * 0.34, Color("fff4d0"))
	draw_rect(Rect2(-radius, -radius - 16, radius * 2, 5), Color("412c39"))
	draw_rect(Rect2(-radius, -radius - 16, radius * 2 * ratio(), 5), Color("ffcf86") if ratio() > 0.35 else Color("ff8b89"))
	draw_string(FONT, Vector2(0, radius + 22), "%s %d/%d" % [title, roundi(hp), roundi(max_hp)], HORIZONTAL_ALIGNMENT_CENTER, -1, 15, Color("ffdf9f"))
