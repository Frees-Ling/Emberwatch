extends Control
## 独立成就页面：分类筛选、可滚动列表、键鼠操作、返回。
## 未解锁的剧透成就只显示“？？？”与不剧透提示，分类与数量仍然可见。
## 全部文字由 Control 绘制；不需要任何图片资源。
const CATEGORY_COLOR := {
	"combat": "ff9b8d", "explore": "8cd6c0", "story": "ffcf86", "choice": "c9a6f0",
	"echo": "89cbed", "ending": "ffdf9f", "collection": "79c9a5", "general": "a7bec8"
}
const LIST_RECT := Rect2(64, 198, 1152, 532)
var world: Node
var system: RefCounted
var on_close := Callable()
var selected_category := "all"
var filter_row: HBoxContainer
var scroll: ScrollContainer
var list: VBoxContainer
var title_label: Label
var summary_label: Label
var bar_fill: ColorRect
var hint_label: Label
var back_button: Button
var filters: Array[Button] = []

func setup(controller: Node) -> void:
	world = controller
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = Vector2(1280, 800)
	var scrim := ColorRect.new()
	scrim.color = Color(0.02, 0.04, 0.06, 0.99)
	scrim.size = Vector2(1280, 800)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)
	title_label = make_label(Vector2(64, 34), 34, Color("ffcf86"))
	title_label.text = "成就"
	summary_label = make_label(Vector2(64, 88), 17, Color("a7bec8"))
	var bar_track := ColorRect.new()
	bar_track.color = Color("12262c")
	bar_track.position = Vector2(64, 120)
	bar_track.size = Vector2(420, 14)
	bar_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar_track)
	bar_fill = ColorRect.new()
	bar_fill.color = Color("ffcf86")
	bar_fill.position = Vector2(66, 122)
	bar_fill.size = Vector2(0, 10)
	bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar_fill)
	filter_row = HBoxContainer.new()
	filter_row.position = Vector2(64, 144)
	filter_row.add_theme_constant_override("separation", 6)
	add_child(filter_row)
	back_button = Button.new()
	back_button.text = "返回（Esc）"
	back_button.position = Vector2(1096, 52)
	back_button.custom_minimum_size = Vector2(120, 44)
	back_button.focus_mode = Control.FOCUS_NONE
	back_button.pressed.connect(func(): close())
	add_child(back_button)
	scroll = ScrollContainer.new()
	scroll.position = LIST_RECT.position
	scroll.custom_minimum_size = LIST_RECT.size
	scroll.size = LIST_RECT.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	list = VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	hint_label = make_label(Vector2(64, 748), 15, Color("8fa9ad"))
	hint_label.text = "← → 切换分类    ↑ ↓ 滚动    Esc / 回车 返回    剧透成就未解锁时只显示提示语"
	hide()

func make_label(at: Vector2, size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = at
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func open(system_ref: RefCounted, close_cb: Callable) -> void:
	system = system_ref
	on_close = close_cb
	selected_category = "all"
	rebuild_filters()
	rebuild_list()
	show()
	queue_redraw()

func close() -> void:
	if not visible:
		return
	hide()
	if on_close.is_valid():
		on_close.call()

func rebuild_filters() -> void:
	for child in filter_row.get_children():
		filter_row.remove_child(child)
		child.queue_free()
	filters.clear()
	var entries: Array = [{"id": "all", "name": "全部"}]
	for category in system.categories:
		entries.append(category)
	for entry in entries:
		var category_id := str(entry.get("id", ""))
		var part: Dictionary = system.totals(category_id)
		var button := Button.new()
		button.text = "%s %d/%d" % [str(entry.get("name", category_id)), part.unlocked, part.total]
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 15)
		button.custom_minimum_size.y = 40
		var style := StyleBoxFlat.new()
		style.bg_color = Color("16242e") if category_id == selected_category else Color("101b23")
		style.border_color = Color(CATEGORY_COLOR.get(category_id, "45666c")) if category_id == selected_category else Color("45666c")
		style.set_border_width_all(2 if category_id == selected_category else 1)
		style.set_corner_radius_all(8)
		style.content_margin_left = 10
		style.content_margin_right = 10
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_stylebox_override("hover", style)
		button.add_theme_stylebox_override("pressed", style)
		button.pressed.connect(func():
			selected_category = category_id
			rebuild_filters()
			rebuild_list()
			scroll.scroll_vertical = 0)
		filter_row.add_child(button)
		filters.append(button)

func rebuild_list() -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	var entries: Array = system.in_category(selected_category)
	if entries.is_empty():
		var empty := Label.new()
		empty.text = "这个分类暂无成就。"
		empty.add_theme_font_size_override("font_size", 16)
		list.add_child(empty)
		return
	for entry in entries:
		list.add_child(build_row(entry))
	refresh_header()

func refresh_header() -> void:
	var totals: Dictionary = system.totals()
	title_label.text = "成就"
	summary_label.text = "已解锁 %d / %d（%d%%） · 当前分类：%s（%d 项）" % [
		totals.unlocked, totals.total, roundi(float(totals.ratio) * 100),
		system.category_name(selected_category) if selected_category != "all" else "全部",
		system.in_category(selected_category).size()]
	bar_fill.size.x = 416.0 * float(totals.ratio)

func build_row(definition: Dictionary) -> Control:
	var id := str(definition.id)
	var unlocked: bool = system.is_unlocked(id)
	var spoiler: bool = system.is_spoiler_locked(id)
	var category := str(definition.get("category", "general"))
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("15242d") if unlocked else Color("101a22")
	style.border_color = Color(CATEGORY_COLOR.get(category, "45666c"))
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)
	var accent := ColorRect.new()
	accent.color = Color(CATEGORY_COLOR.get(category, "45666c"))
	accent.custom_minimum_size = Vector2(5, 44)
	accent.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not unlocked:
		accent.color = Color(CATEGORY_COLOR.get(category, "45666c")).darkened(0.45)
	row.add_child(accent)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(column)
	var name_label := Label.new()
	name_label.text = ("◆ " if unlocked else "◇ ") + system.display_name(id)
	name_label.add_theme_font_size_override("font_size", 19)
	name_label.add_theme_color_override("font_color", Color("ffdf9f") if unlocked else Color("c8d4da"))
	column.add_child(name_label)
	var description := Label.new()
	description.text = system.display_description(id)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size.x = 780
	description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	description.add_theme_font_size_override("font_size", 15)
	description.add_theme_color_override("font_color", Color("a7bec8"))
	column.add_child(description)
	var meta := Label.new()
	meta.text = "%s%s" % [system.category_name(category), "" if not spoiler else " · 剧透已隐藏"]
	meta.add_theme_font_size_override("font_size", 13)
	meta.add_theme_color_override("font_color", Color("79c9a5") if unlocked else Color("7896a5"))
	column.add_child(meta)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 210
	right.add_theme_constant_override("separation", 6)
	row.add_child(right)
	var status := Label.new()
	status.text = system.progress_text(id)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_theme_font_size_override("font_size", 15)
	status.add_theme_color_override("font_color", Color("ffdf9f") if unlocked else Color("c8d4da"))
	right.add_child(status)
	if not unlocked and str(definition.get("kind", "")) != "meta":
		var bar := ColorRect.new()
		bar.color = Color("12262c")
		bar.custom_minimum_size = Vector2(200, 10)
		right.add_child(bar)
		var fill := ColorRect.new()
		fill.color = Color(CATEGORY_COLOR.get(category, "45666c"))
		fill.custom_minimum_size = Vector2(200.0 * system.progress_ratio(id), 10)
		fill.size_flags_horizontal = Control.SIZE_SHRINK_END
		bar.add_child(fill)
	return panel

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_TAB:
				close()
			KEY_LEFT, KEY_A:
				cycle_category(-1)
			KEY_RIGHT, KEY_D:
				cycle_category(1)
			KEY_UP, KEY_W:
				scroll.scroll_vertical = maxi(0, scroll.scroll_vertical - 72)
			KEY_DOWN, KEY_S:
				scroll.scroll_vertical = scroll.scroll_vertical + 72
			_:
				return
		get_viewport().set_input_as_handled()

func cycle_category(step: int) -> void:
	var ids: Array[String] = ["all"]
	for category in system.categories:
		ids.append(str(category.id))
	var index := ids.find(selected_category)
	if index < 0:
		index = 0
	selected_category = ids[(index + step + ids.size()) % ids.size()]
	rebuild_filters()
	rebuild_list()
	scroll.scroll_vertical = 0
