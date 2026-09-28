extends CanvasLayer
## 战场径向视野，不遮HUD，不模拟墙体视线；画面缩放使用同一1280x800基准。
## 视野外预警方位提示画在暗幕之上、界面之下，详见 threat_hint.gd。
const ThreatHint = preload("res://scripts/systems/threat_hint.gd")
var mask: ColorRect
var material: ShaderMaterial
var hint: Control
var radius := 240.0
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
func refresh(world: Node) -> void:
	visible = world.director.difficulty == "nightmare" and world.state in ["playing", "paused", "upgrade", "relic", "build"]
	material.set_shader_parameter("light_position", world.player.position)
	material.set_shader_parameter("vision_radius", radius)
	hint.refresh(world)
