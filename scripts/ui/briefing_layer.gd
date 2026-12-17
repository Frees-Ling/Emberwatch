extends Control
## 章节机制说明层（v0.4.1）：进场前的中文图文说明。
##
## 为什么需要它：玩家反馈"守护灯玩法看不懂"——灯芯为什么会掉血、次灯怎么点、
## 同伴指令是哪个键、什么时候算赢，游戏里原本一个字都没说。
## 这一层把 data/briefings.json 的文案配上程序绘制的示意图（不依赖任何素材），
## 在第一次进入该类章节时自动弹出，也可以随时从暂停菜单重看。
##
## 文案里的 {beacon_name} / {beacon_hp} / {duration} / {target} 会替换成
## **该章节的真实数值**，避免说明与实际规则不一致。
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const Keymap = preload("res://scripts/systems/keymap_text.gd")
const Icons = preload("res://scripts/ui/icon_vocabulary.gd")
const PANEL := Rect2(150, 62, 980, 676)
## 示意图的绘制种类：每种都对应一条真实规则，不做装饰性插图。
const ICON_KINDS := ["beacon", "lamp", "snuff", "ally", "bell", "goal"]

var panel: PanelContainer
var scrim: ColorRect
var title_label: Label
var subtitle_label: Label
var list: VBoxContainer
var scroll: ScrollContainer
var always_button: CheckButton
var start_button: Button
var back_button: Button
var reading_hint: Label
var on_done := Callable()
var on_cancel := Callable()
var skip_future := false

func setup(_controller: Node) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	scrim = ColorRect.new()
	scrim.color = Color(0.02, 0.03, 0.05, 0.72)
	scrim.size = Vector2(1280, 800)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)
	panel = PanelContainer.new()
	panel.position = PANEL.position
	panel.custom_minimum_size = PANEL.size
	panel.size = PANEL.size
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.09, 0.13, 0.98)
	style.border_color = Color("daaa61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	title_label = make_label(28, Color("ffdf9f"))
	subtitle_label = make_label(16, Color("a7bec8"))
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title_label)
	column.add_child(subtitle_label)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	list = VBoxContainer.new()
	list.add_theme_constant_override("separation", 14)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	always_button = CheckButton.new()
	always_button.text = "以后进入这类章节不再自动显示"
	always_button.button_pressed = true
	always_button.add_theme_font_size_override("font_size", 15)
	footer.add_child(always_button)
	reading_hint = make_label(15, Color("a7bec8"))
	reading_hint.text = "PgUp / PgDn 翻页"
	reading_hint.tooltip_text = "滚轮也可以阅读下方内容"
	footer.add_child(reading_hint)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	back_button = Button.new()
	back_button.text = "返回名册（Esc）"
	back_button.custom_minimum_size.y = 40
	back_button.focus_mode = Control.FOCUS_ALL
	back_button.add_theme_font_size_override("font_size", 16)
	back_button.pressed.connect(cancel)
	back_button.hide()
	footer.add_child(back_button)
	start_button = Button.new()
	start_button.text = "开始这一章（Esc 也可关闭）"
	start_button.custom_minimum_size = Vector2(240, 40)
	start_button.focus_mode = Control.FOCUS_ALL
	start_button.add_theme_font_size_override("font_size", 16)
	start_button.pressed.connect(close)
	footer.add_child(start_button)
	column.add_child(footer)
	hide()

func make_label(size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

## 打开说明。texts 已经由调用方替换过占位符。
func open(texts: Dictionary, keys: Array, on_close: Callable, show_checkbox: bool = true, on_back: Callable = Callable()) -> void:
	on_done = on_close
	on_cancel = on_back
	back_button.visible = on_cancel.is_valid()
	start_button.text = "开始这一章（Esc 也可关闭）"
	skip_future = false
	always_button.visible = show_checkbox
	reading_hint.visible = not show_checkbox
	always_button.button_pressed = true
	title_label.text = str(texts.get("title", "这一章怎么打"))
	subtitle_label.text = str(texts.get("subtitle", ""))
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	var sections: Array = texts.get("sections", [])
	for index in range(sections.size()):
		var section: Dictionary = sections[index]
		list.add_child(build_section(section, index + 1 if not show_checkbox else 0))
	if not keys.is_empty():
		list.add_child(build_keys(keys))
	scroll.scroll_vertical = 0
	show()
	start_button.grab_focus()

func close() -> void:
	if not visible:
		return
	# 勾选框文案是"以后…不再自动显示"，勾上（默认）表示记住、下次别再弹。
	skip_future = always_button.visible and always_button.button_pressed
	hide()
	var callback := on_done
	on_done = Callable()
	on_cancel = Callable()
	if callback.is_valid():
		callback.call(skip_future)

func cancel() -> void:
	if not visible or not on_cancel.is_valid():
		return
	var callback := on_cancel
	on_done = Callable()
	on_cancel = Callable()
	hide()
	callback.call()

# ---------------------------------------------------------------- 段落与示意图

func build_section(section: Dictionary, step_number: int = 0) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var icon: Control
	if section.has("art"):
		var art := Icons.texture(str(section.art))
		if art != null:
			var texture := TextureRect.new()
			texture.texture = art
			texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon = texture
		else:
			# 图集或可选 SVG 丢失时用原生文字保留语义，不留空白图块。
			var fallback := make_label(18, Color("ffcf86"))
			fallback.text = str(Icons.LABELS.get(str(section.art), "守夜手记"))
			fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			icon = fallback
	else:
		var diagram := BriefingIcon.new()
		diagram.kind = str(section.get("icon", "goal"))
		diagram.key_text = Keymap.label_for("ally_order")
		icon=diagram
	# 示意图里出现的键位也走 Keymap（运行时读 InputMap）：示意图是最容易被忽略的一处，
	# 一旦写死，"改了键但图没改"就会长期留在玩家眼前。
	icon.custom_minimum_size = Vector2(128, 96)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var heading := make_label(19, Color("ffcf86"))
	heading.text = ("%02d   " % step_number if step_number > 0 else "") + str(section.get("heading", ""))
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var body := make_label(16, Color("dfeaf0"))
	body.text = str(section.get("body", ""))
	if step_number > 0 and str(section.get("art", "")) == "dash":
		var movement: Array[String] = []
		for pair in [["左", "move_left"], ["右", "move_right"], ["上", "move_up"], ["下", "move_down"]]:
			var binding := Keymap.label_for(str(pair[1]))
			if not binding.is_empty(): movement.append(str(pair[0]) + " " + binding)
		if not movement.is_empty():
			body.text = "移动：" + "　".join(movement) + "\n" + body.text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(heading)
	column.add_child(body)
	row.add_child(column)
	return row

func build_keys(keys: Array) -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	var heading := make_label(19, Color("ffcf86"))
	heading.text = "按键（与游戏内设置一致）"
	column.add_child(heading)
	# 键位来自 InputMap（条目里只写 action id）；旧数据里若还残留字面量 keys，就原样显示。
	var line := ""
	for entry in Keymap.entries(keys):
		line += "%s　%s　　" % [str(entry.keys), str(entry.label)]
	var body := make_label(15, Color("a7bec8"))
	body.text = line.strip_edges()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	return column

## 开始按钮保留确认焦点；阅读长段落不要求先用鼠标点进滚动区。
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not (event is InputEventKey):
		return
	var key := event as InputEventKey
	if key.pressed and key.keycode == KEY_ESCAPE and on_cancel.is_valid():
		get_viewport().set_input_as_handled()
		if not key.echo:
			cancel()
		return
	if not key.pressed or key.keycode not in [KEY_PAGEUP, KEY_PAGEDOWN]:
		return
	var distance := maxi(1, floori(scroll.size.y * 0.85))
	scroll.scroll_vertical += distance if key.keycode == KEY_PAGEDOWN else -distance
	get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


## 示意图：每种图标都对应一条真实规则，用程序绘制，缺素材也能显示。
class BriefingIcon extends Control:
	var kind := "goal"
	## 需要在图里显示的键位文本，由 build_section 从 Keymap 填进来（空则退回文字描述）。
	var key_text := ""

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.11, 0.15, 0.9))
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.42, 0.55, 0.57, 0.45), false, 2.0)
		var mid := Vector2(w * 0.5, h * 0.5)
		match kind:
			"beacon":
				# 灯芯：中心火苗 + 一圈"正在被啃"的血量环
				draw_circle(mid, 22, Color(1.0, 0.81, 0.53, 0.22))
				draw_circle(mid, 9, Color("ffcf86"))
				draw_arc(mid, 30, -PI / 2, -PI / 2 + TAU * 0.55, 40, Color("d96a72"), 4, true)
				draw_string(FONT, Vector2(0, h - 8), "灯芯生命", HORIZONTAL_ALIGNMENT_CENTER, w, 12, Color("9ab4b8"))
			"lamp":
				# 次灯：内圈充能进度 + 外圈灯区（迟缓范围）
				draw_circle(mid, 30, Color(0.5, 0.77, 0.93, 0.08))
				draw_arc(mid, 30, 0, TAU, 40, Color(0.5, 0.77, 0.93, 0.35), 2, true)
				draw_circle(mid, 8, Color("ffdf9f"))
				draw_arc(mid, 17, -PI / 2, -PI / 2 + TAU * 0.7, 32, Color("ffcf86"), 3, true)
				draw_string(FONT, Vector2(0, h - 8), "站进去点亮", HORIZONTAL_ALIGNMENT_CENTER, w, 12, Color("9ab4b8"))
			"snuff":
				# 吹熄：灯被近战围住，进度反向涨
				draw_circle(mid, 8, Color(0.55, 0.48, 0.42))
				draw_arc(mid, 17, -PI / 2, -PI / 2 + TAU * 0.35, 32, Color("d96a72"), 3, true)
				for i in range(3):
					draw_circle(mid + Vector2(cos(i * TAU / 3.0) * 30.0, sin(i * TAU / 3.0) * 22.0), 6, Color("b46278"))
				draw_string(FONT, Vector2(0, h - 8), "被围住会熄", HORIZONTAL_ALIGNMENT_CENTER, w, 12, Color("9ab4b8"))
			"ally":
				# 同伴：一个人形 + 指向灯的箭头
				draw_circle(Vector2(w * 0.32, mid.y - 10), 7, Color("f0d6a8"))
				draw_colored_polygon(PackedVector2Array([
					Vector2(w * 0.32 - 11, mid.y + 18), Vector2(w * 0.32 - 7, mid.y - 2),
					Vector2(w * 0.32 + 7, mid.y - 2), Vector2(w * 0.32 + 11, mid.y + 18)]), Color(0.94, 0.84, 0.66, 0.8))
				draw_line(Vector2(w * 0.46, mid.y), Vector2(w * 0.68, mid.y), Color("ffcf86"), 2.0)
				draw_colored_polygon(PackedVector2Array([
					Vector2(w * 0.74, mid.y), Vector2(w * 0.66, mid.y - 6), Vector2(w * 0.66, mid.y + 6)]), Color("ffcf86"))
				draw_circle(Vector2(w * 0.80, mid.y), 7, Color("ffdf9f"))
				draw_string(FONT, Vector2(0, h - 8), (key_text + " 键指令") if key_text != "" else "同伴指令",
				HORIZONTAL_ALIGNMENT_CENTER, w, 12, Color("9ab4b8"))
			"bell":
				# 誓言钟：钟体 + 打断进度环
				draw_colored_polygon(PackedVector2Array([
					Vector2(mid.x - 16, mid.y + 8), Vector2(mid.x + 16, mid.y + 8),
					Vector2(mid.x + 9, mid.y - 18), Vector2(mid.x - 9, mid.y - 18)]), Color("42586b"))
				draw_rect(Rect2(mid.x - 18, mid.y + 8, 36, 6), Color("33455a"))
				draw_arc(mid, 30, -PI / 2, -PI / 2 + TAU * 0.6, 40, Color("ffcf86"), 4, true)
				draw_string(FONT, Vector2(0, h - 8), "窗口内打断", HORIZONTAL_ALIGNMENT_CENTER, w, 12, Color("9ab4b8"))
			_:
				# 目标：靶心 + 勾
				draw_arc(mid, 26, 0, TAU, 40, Color(0.62, 0.79, 0.65, 0.6), 2, true)
				draw_arc(mid, 16, 0, TAU, 32, Color(0.62, 0.79, 0.65, 0.8), 2, true)
				draw_circle(mid, 6, Color("86dfcc"))
				draw_string(FONT, Vector2(0, h - 8), "输赢条件", HORIZONTAL_ALIGNMENT_CENTER, w, 12, Color("9ab4b8"))
