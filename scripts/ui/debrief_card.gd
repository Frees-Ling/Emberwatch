extends RefCounted
## 只展示结算前已确认的事实；不读实时世界状态，也不接管结算页行动。
const Tokens = preload("res://scripts/ui/ui_tokens.gd")
const ROWS := [
	{"key": "source", "caption": "最近一次受伤"},
	{"key": "objective", "caption": "未完成目标"},
	{"key": "suggestion", "caption": "下次可以"},
]


static func render(world: Node, snapshot: Dictionary) -> void:
	var entries: Array[Dictionary] = []
	for row: Dictionary in ROWS:
		var raw: Variant = snapshot.get(row.key, "")
		if raw is String:
			var value: String = raw.strip_edges()
			if not value.is_empty():
				entries.append({"key": row.key, "caption": row.caption, "value": value})
	if entries.is_empty():
		return

	var card := PanelContainer.new()
	card.name = "DebriefCard"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var frame := Tokens.frame()
	frame.bg_color = Color("101e28")
	frame.content_margin_left = 14
	frame.content_margin_right = 14
	frame.content_margin_top = 10
	frame.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", frame)
	var body := VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 5)
	card.add_child(body)
	body.add_child(_label("守夜复盘", 17, Tokens.REWARD))
	for entry: Dictionary in entries:
		var color := Tokens.FRIENDLY if entry.key == "suggestion" else Color("dfeaf0")
		body.add_child(_label("%s：%s" % [entry.caption, entry.value], 16, color))
	world.ui.box.add_child(card)


static func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", Tokens.FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
