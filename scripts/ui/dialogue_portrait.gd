extends Control
## 对话层的说话人立绘：有对应角色图就用图，没有就用程序绘制的人物剪影。
## 所有文字仍由界面绘制，不依赖生成图片。
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const COLORS := {"岚": "efcf92", "守夜人岚": "efcf92", "砚": "89cbed", "朔": "cc9de5", "弥": "f0d6a8", "织灯人弥": "f0d6a8"}
const KEYS := {"岚": "lan", "守夜人岚": "lan", "砚": "yin", "朔": "suo"}
var world: Node
var speaker := ""

func set_speaker(value: String) -> void:
	speaker = value
	queue_redraw()

func _draw() -> void:
	if size.x <= 0 or size.y <= 0:
		return
	var color := Color(COLORS.get(speaker, "f0d6a8"))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.12, 0.16, 0.9))
	draw_rect(Rect2(Vector2.ZERO, size), Color(color.r, color.g, color.b, 0.25), false, 2)
	var center := Vector2(size.x * 0.5, size.y * 0.62)
	draw_circle(center - Vector2(0, 34), 30, Color(color.r, color.g, color.b, 0.85))
	draw_colored_polygon(PackedVector2Array([Vector2(center.x - 46, center.y + 52), Vector2(center.x - 34, center.y - 6), Vector2(center.x + 34, center.y - 6), Vector2(center.x + 46, center.y + 52)]), Color(color.r, color.g, color.b, 0.7))
	var key := str(KEYS.get(speaker, ""))
	var texture: Texture2D = null
	if is_instance_valid(world):
		if key != "" and world.textures.has("player_" + key):
			texture = world.textures["player_" + key]
		elif key == "lan":
			texture = world.textures.get("player")
		elif key == "" and world.textures.has("player"):
			texture = world.textures.get("player") if speaker in ["弥", "织灯人弥"] else null
	if texture:
		var box := minf(size.x, size.y) * 0.78
		draw_texture_rect(texture, Rect2((size.x - box) * 0.5, (size.y - box) * 0.5, box, box), false, Color(color.r, color.g, color.b, 0.92))
	draw_string(FONT, Vector2(0, size.y - 8), speaker if speaker != "" else "旁白", HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Color(color.r, color.g, color.b, 0.95))
