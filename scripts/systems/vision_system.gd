extends CanvasLayer
## 战场径向视野，不遮HUD，不模拟墙体视线；画面缩放使用同一1280x800基准。
## 视野外预警方位提示画在暗幕之上、界面之下，详见 threat_hint.gd。
const ThreatHint = preload("res://scripts/systems/threat_hint.gd")
var mask: ColorRect
var material: ShaderMaterial
var hint: Control
var radius := 240.0
var flare_lights := PackedVector3Array()
const BLACKOUT_RATIO := 0.55
func _ready() -> void:
	layer = 1
	mask = ColorRect.new()
	mask.size = Vector2(1280, 800)
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.z_index = 0
	material = ShaderMaterial.new()
	material.shader = preload("res://shaders/limited_vision.gdshader")
	mask.material = material
	add_child(mask)
	hint = ThreatHint.new()
	hint.setup(radius)
	add_child(hint)
func effective_radius(world: Node) -> float:
	# 章节事件“灰雾收紧”会临时缩小视野；事件结束后恢复，不作永久惩罚。
	return radius * (BLACKOUT_RATIO if world.blackout > 0 else 1.0)

func refresh(world: Node) -> void:
	visible = world.director.difficulty == "nightmare" and world.state in ["playing", "paused", "upgrade", "relic", "build"]
	material.set_shader_parameter("light_position", world.player.position)
	material.set_shader_parameter("vision_radius", effective_radius(world))
	# 暖色粒子不能穿透黑暗遮罩：将真实生效灯标送入同一视野着色器。
	# 与道具系统8个活动效果上限一致；固定在使用落点，不随玩家移动。
	flare_lights.clear()
	for active in world.items.actives:
		if active.get("kind", "") == "flare" and float(active.get("left", 0)) > 0 and flare_lights.size() < 8:
			var at: Vector2=active.p
			flare_lights.append(Vector3(at.x, at.y, float(active.radius)))
	material.set_shader_parameter("flare_count", flare_lights.size())
	var padded := flare_lights.duplicate()
	padded.resize(8)
	material.set_shader_parameter("flare_lights", padded)
	hint.refresh(world, effective_radius(world))
