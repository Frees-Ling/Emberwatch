extends Control
## 同一组件承载武器、技能、道具、物资和状态；只呈现模型，不结算战斗。
## set_state更新图标/键位/数量/剩余秒数，零冷却以明亮图标和金边表达。
const Tokens = preload("res://scripts/ui/ui_tokens.gd")
var icon: TextureRect
var label: Label
var key_label: Label
var count_label: Label
var remaining := 0.0
var duration := 1.0
var active := false
var available := true
var frame_normal:=Tokens.frame(false)
var frame_selected:=Tokens.frame(true)
var previous_model: Array=[]
func _init() -> void:
	size = Vector2.ONE * Tokens.SLOT
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	icon = TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icon)
	label = caption(22, Tokens.REWARD)
	key_label = caption(11, Tokens.NEUTRAL)
	count_label = caption(12, Tokens.FRIENDLY)
func caption(font_size: int, color: Color) -> Label:
	var result := Label.new()
	result.add_theme_font_override("font", Tokens.FONT)
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(result)
	return result
func set_state(texture: Texture2D, key: String, count: String, left: float, total: float, selected: bool, enabled: bool, description: String) -> void:
	var model: Array=[texture,key,count,ceili(maxf(0,left)*10),total,selected,enabled,description,size]
	if model==previous_model: return
	previous_model=model
	icon.texture = texture
	remaining = maxf(0.0, left)
	duration = maxf(0.1, total)
	active = selected
	available = enabled
	var icon_size := minf(Tokens.ICON, size.x - 8)
	var inset := (size.x - icon_size) * .5
	icon.position = Vector2(inset, 4)
	icon.size = Vector2(icon_size, minf(icon_size, size.y - 16))
	icon.modulate = Color.WHITE if available and remaining <= 0 else Color(.50, .57, .62)
	label.text = ("99+" if remaining >= 100 else "%.1f" % (ceili(remaining*10)/10.0)) if remaining > 0 else ""
	label.position = Vector2(0, 17)
	label.size = Vector2(size.x, 32)
	key_label.text = key
	key_label.position = Vector2(4, size.y - 18)
	key_label.size = Vector2(size.x - 8, 16)
	key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	count_label.text = count
	count_label.position = Vector2(size.x - 34, size.y - 20)
	count_label.size = Vector2(30, 18)
	tooltip_text = description
	queue_redraw()
func _draw() -> void:
	draw_style_box(frame_selected if active or (available and remaining<=0) else frame_normal, Rect2(Vector2.ZERO, size))
	if remaining > 0:
		var fraction := clampf(remaining / duration, 0.0, 1.0)
		draw_rect(Rect2(Vector2(2, size.y * (1.0 - fraction)), Vector2(size.x - 4, maxf(0, size.y * fraction - 2))), Color(0, 0, 0, .30))
		draw_arc(Vector2(size.x *.5, size.y *.39), size.x *.32, -PI/2, -PI/2 + TAU*fraction, 36, Tokens.REWARD, 2, true)
	if active:
		draw_line(Vector2(12, 2), Vector2(size.x - 12, 2), Tokens.REWARD, 3, true)
