extends CanvasLayer
## 战场径向视野，不遮HUD，不模拟墙体视线；画面缩放使用同一1280x800基准。
var mask: ColorRect
var material: ShaderMaterial
var radius := 240.0
func _ready() -> void:
	layer = 1
	mask = ColorRect.new()
	mask.size = Vector2(1280, 800)
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = ShaderMaterial.new()
	material.shader = preload("res://shaders/limited_vision.gdshader")
	mask.material = material
	add_child(mask)
func refresh(world: Node) -> void:
	visible = world.director.difficulty == "nightmare" and world.state in ["playing", "paused", "upgrade", "relic", "build"]
	material.set_shader_parameter("light_position", world.player.position)
	material.set_shader_parameter("vision_radius", radius)
