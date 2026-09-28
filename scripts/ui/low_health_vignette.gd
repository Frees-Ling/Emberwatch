extends ColorRect
## 低生命的克制紧张反馈：屏幕边缘余烬微光。
## 只在战斗进行且生命低于阈值时出现；只加光，不改变预警、敌人与HUD的对比度。
## “减少粒子”开启时停止呼吸脉动并降低亮度，避免对光敏感玩家造成不适。
const VIGNETTE: Shader = preload("res://shaders/low_health_vignette.gdshader")
const LOW_RATIO := 0.35
const FLOOR_RATIO := 0.10
const PULSE_PERIOD := 1.3
var level := 0.0

func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(1280, 800)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color(1, 1, 1, 1)
	var shader_material := ShaderMaterial.new()
	shader_material.shader = VIGNETTE
	material = shader_material
	visible = false

func refresh(world: Node) -> void:
	var player: Node2D = world.player
	level = 0.0 if (world.state != "playing" or player.dead) else level_for(player.hp, player.max_hp)
	visible = level > 0.01
	if not visible: return
	var reduced: bool = bool(world.effects.reduced_motion)
	var material_ref: ShaderMaterial = material
	material_ref.set_shader_parameter("intensity", level * (0.78 if reduced else 1.0))
	material_ref.set_shader_parameter("pulse", pulse_for(world.elapsed, reduced))

static func level_for(hp: float, max_hp: float, low: float = LOW_RATIO, floor_ratio: float = FLOOR_RATIO) -> float:
	# 高于阈值完全不出现，越低越强，避免“残血才有反馈”的跳变。
	if max_hp <= 0.0: return 0.0
	var ratio := hp / max_hp
	if ratio >= low: return 0.0
	return clampf((low - ratio) / maxf(0.0001, low - floor_ratio), 0.0, 1.0)

static func pulse_for(time: float, reduced_motion: bool) -> float:
	return 1.0 if reduced_motion else 0.84 + 0.16 * sin(time * TAU / PULSE_PERIOD)
