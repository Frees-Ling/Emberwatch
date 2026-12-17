extends Control
## 随时可重看的中文教程层（v0.6.0）：首页 / 设置 / 暂停 / 战斗中都从同一入口打开。
##
## 三条硬规则（验收会逐条查）：
##   1 **按键不写死**：键位文本一律走 KeymapText（运行时读 InputMap），
##      数据里只写 action id；写错 action 会在启动自检与 tests/tutorial.gd 里直接报出来。
##   2 **打开即冻结**：调用方把 state 切成 "help"，而 simulate() 只在 "playing" 下执行，
##      所以教程打开期间战斗、预警、冷却全部停住（tests/tutorial.gd 用真实帧断言）。
##   3 **1024×640 也能读**：整个层只在逻辑画布 1280×800 内布局，
##      正文字号不低于 15（画布按 canvas_items 缩放，1024 宽时约为 0.8 倍仍可读），
##      并且面板高度按画布算而不是写死像素。
##
## 目录是"分类导航 + 单页滚动"，不做二级菜单：一屏之内就能从"键位"跳到"某个机制"。
## 键位文本的唯一来源：运行时读 InputMap，见 keymap_text.gd。
const Keymap = preload("res://scripts/systems/keymap_text.gd")
## 面板占画布的比例：留出上下边距，1280×800 与更矮的窗口都不会贴边。
const PANEL_RATIO := Vector2(0.80, 0.86)
const MIN_FONT := 15
const PRACTICE_PATH := "res://data/role_practice.json"
const ROLE_ORDER := ["lan", "yin", "suo"]

var panel: Panel
var scrim: ColorRect
var title_label: Label
var subtitle_label: Label
var nav: HBoxContainer
var nav_row: Control
var scroll: ScrollContainer
var list: VBoxContainer
var close_button: Button
var on_done := Callable()
## 当前高亮的分类 id；-1 表示"全部"。
var current := -1
var tutorial: Dictionary = {}
var sections: Array = []
var practice: Dictionary = {}

## 与其它界面层一样只接一个控制器参数；本层不反向依赖主控制器，
## 需要的数据（教程文本）在 open() 时传入，因此参数用下划线标注为有意不用。
func setup(_controller: Node) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	scrim = ColorRect.new()
	scrim.color = Color(0.02, 0.03, 0.05, 0.78)
	scrim.size = Vector2(1280, 800)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(scrim)
	# 刻意用 Panel 而不是 PanelContainer：PanelContainer 会把子节点的最小尺寸
	# 一路传上来，正文一多面板就被顶到 2000+ 像素高、直接顶出 800 的画布
	# （第一次实现就是这样，被 tests/tutorial.gd 的边界断言抓到）。
	# 这个项目已经在 GameUI.settle_panel 上踩过同一个坑：外层纵向布局必须显式摆位。
	panel = Panel.new()
	panel.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.09, 0.13, 0.98)
	style.border_color = Color("daaa61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	title_label = make_label(27, Color("ffdf9f"))
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(title_label)
	subtitle_label = make_label(16, Color("a7bec8"))
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(subtitle_label)
	nav_row = Control.new()
	nav_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nav = HBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	nav_row.add_child(nav)
	panel.add_child(nav_row)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	list = VBoxContainer.new()
	list.add_theme_constant_override("separation", 12)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	close_button = Button.new()
	close_button.text = "关闭（Esc）"
	close_button.custom_minimum_size = Vector2(0, 42)
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.add_theme_font_size_override("font_size", 16)
	close_button.pressed.connect(close)
	panel.add_child(close_button)
	hide()

func make_label(size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", maxi(MIN_FONT, size))
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

## 按画布比例摆面板：1280×800 与 1024×640（0.8 倍缩放）用的是同一套逻辑尺寸，
## 因此这里只需要保证不越出 1280×800 的逻辑画布。
const PAD := 22.0
const TITLE_H := 34.0
const SUBTITLE_H := 42.0
const NAV_H := 38.0
const CLOSE_H := 40.0
const GAP := 8.0

## 显式摆位：面板给死尺寸，标题/说明/分类栏/滚动区/关闭按钮各占一段已知高度。
## 这样正文有多长都不会改变面板尺寸——正文变长只会让滚动区里的内容变长。
func layout() -> void:
	var canvas := Vector2(1280, 800)
	if is_inside_tree() and get_viewport() != null:
		var visible_size := get_viewport().get_visible_rect().size
		if visible_size.x > 0.0 and visible_size.y > 0.0:
			canvas = visible_size
	var panel_size := Vector2(canvas.x * PANEL_RATIO.x, canvas.y * PANEL_RATIO.y)
	panel.size = panel_size
	panel.position = Vector2((canvas.x - panel_size.x) * 0.5, (canvas.y - panel_size.y) * 0.5)
	scrim.size = canvas
	var inner_w: float = maxf(80.0, panel_size.x - PAD * 2.0)
	var y := PAD
	title_label.position = Vector2(PAD, y)
	title_label.size = Vector2(inner_w, TITLE_H)
	y += TITLE_H
	subtitle_label.position = Vector2(PAD, y)
	subtitle_label.size = Vector2(inner_w, SUBTITLE_H)
	y += SUBTITLE_H + GAP
	nav_row.position = Vector2(PAD, y)
	nav_row.size = Vector2(inner_w, NAV_H)
	y += NAV_H + GAP
	var scroll_h: float = maxf(120.0, panel_size.y - y - CLOSE_H - GAP - PAD)
	scroll.position = Vector2(PAD, y)
	scroll.size = Vector2(inner_w, scroll_h)
	close_button.position = Vector2(PAD, panel_size.y - PAD - CLOSE_H)
	close_button.size = Vector2(inner_w, CLOSE_H)

## 打开教程。data 来自 data/tutorial.json；keys 是按键动作表。
func open(data: Dictionary, on_close: Callable, section_id: String = "") -> void:
	on_done = on_close
	tutorial = data
	sections = (data.get("sections", []) as Array).duplicate()
	var contents: Variant = JSON.parse_string(FileAccess.get_file_as_string(PRACTICE_PATH)) if FileAccess.file_exists(PRACTICE_PATH) else null
	practice = contents if contents is Dictionary else {}
	if not practice.is_empty():
		sections.append({"id":"role_practice", "kind":"role_practice", "title":"角色练习", "intro":"先挑一项，在下一次守夜时练。阅读手册不会启动训练或改变本局进度。"})
	current = -1
	if section_id != "":
		for i in range(sections.size()):
			if str((sections[i] as Dictionary).get("id", "")) == section_id:
				current = i
	title_label.text = str(data.get("title", "怎么玩 · 随时可重看"))
	subtitle_label.text = str(data.get("subtitle", "按键来自游戏内的 Input Map，机制说明里的数值来自当前数据。"))
	layout()
	build_nav()
	rebuild()
	show()
	close_button.grab_focus()
	# 打开时把焦点与滚动都归零：从暂停菜单重看时不该停在上一轮的位置。
	scroll.scroll_vertical = 0

func close() -> void:
	if not visible:
		return
	hide()
	var callback := on_done
	on_done = Callable()
	if callback.is_valid():
		callback.call()

func build_nav() -> void:
	for child in nav.get_children():
		nav.remove_child(child)
		child.queue_free()
	var entries: Array = [{"id": "", "title": "全部"}]
	for section in sections:
		entries.append({"id": str((section as Dictionary).get("id", "")), "title": str((section as Dictionary).get("title", ""))})
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		var control := Button.new()
		var active: bool = (i - 1) == current
		control.text = ("◆ " if active else "") + str(entry.title)
		control.focus_mode = Control.FOCUS_ALL
		control.add_theme_font_size_override("font_size", 15)
		control.custom_minimum_size = Vector2(0, 34)
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var style := StyleBoxFlat.new()
		style.bg_color = Color("1d3341") if active else Color("101b23")
		style.border_color = Color("ffcf86") if active else Color("45666c")
		style.set_border_width_all(2 if active else 1)
		style.set_corner_radius_all(6)
		style.content_margin_left = 8
		style.content_margin_right = 8
		control.add_theme_stylebox_override("normal", style)
		control.add_theme_stylebox_override("hover", style)
		var focus_style := style.duplicate() as StyleBoxFlat
		focus_style.bg_color = Color("2c4456")
		focus_style.border_color = Color("e8f3fa")
		focus_style.set_border_width_all(2)
		control.add_theme_stylebox_override("focus", focus_style)
		control.pressed.connect(func(): select_section(i - 1))
		nav.add_child(control)

func select_section(index: int) -> void:
	current = index
	build_nav()
	var active := nav.get_child(index + 1) as Button
	active.grab_focus()
	rebuild()
	scroll.scroll_vertical = 0

func rebuild() -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	for section in sections:
		var id := str((section as Dictionary).get("id", ""))
		var section_index := sections.find(section)
		if current >= 0 and section_index != current:
			continue
		_emit_section(section)

func _emit_section(section: Dictionary) -> void:
	add_heading(str(section.get("title", "")), str(section.get("intro", "")))
	var kind := str(section.get("kind", "entries"))
	match kind:
		"keys":
			add_key_table()
		"basics":
			var basics: Dictionary = tutorial.get("basics", {})
			add_entry_card(str(basics.get("title", "一局是怎么打的")), basics.get("rule", []),
				str(basics.get("example", "")))
		"characters":
			for key in tutorial.get("characters", {}):
				add_character(key, tutorial.characters[key])
		"difficulties":
			for key in tutorial.get("difficulties", {}):
				add_difficulty(key, tutorial.difficulties[key])
		"role_practice":
			add_role_practice()
		"fields":
			for key in tutorial.get("fields", {}):
				add_field(key, tutorial.fields[key])
		_:
			for entry in section.get("entries", []):
				add_text(str((entry as Dictionary).get("text", entry)))

## 标题 + 说明。整段不换行的长句会被自动折行，避免 1280 宽下溢出。
func add_heading(title: String, intro: String) -> void:
	if title != "":
		var heading := make_label(21, Color("ffcf86"))
		heading.text = "— " + title
		list.add_child(heading)
	if intro != "":
		add_text(intro)

func add_text(text: String) -> void:
	if text.strip_edges() == "":
		return
	var label := make_label(16, Color("dfeaf0"))
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_child(label)

func add_note(text: String, color_name: String = "9ab4b8") -> void:
	var label := make_label(15, Color(color_name))
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_child(label)

## 按键速查表：左边是**运行时从 InputMap 读出来的真实键位**，右边是动作说明。
func add_key_table() -> void:
	var rows: Array = Keymap.entries(tutorial.get("keys", []))
	for row in rows:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 12)
		var keys := make_label(16, Color("ffdf9f"))
		keys.text = str(row.keys) if str(row.keys) != "" else "（未绑定）"
		keys.custom_minimum_size.x = 150
		line.add_child(keys)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 2)
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var label := make_label(16, Color("dfeaf0"))
		label.text = str(row.label)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_child(label)
		if str(row.note) != "":
			var note := make_label(15, Color("9ab4b8"))
			note.text = str(row.note)
			note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			column.add_child(note)
		line.add_child(column)
		list.add_child(line)

## 单个条目只显示操作规则与具体例子。
func add_entry_card(title: String, rule: Array, example: String) -> void:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.11, 0.15, 0.9)
	style.border_color = Color(0.27, 0.4, 0.42, 0.75)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	card.add_child(column)
	var heading := make_label(18, Color("ffcf86"))
	heading.text = title
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(heading)
	for line in rule:
		var item := make_label(16, Color("dfeaf0"))
		item.text = "· " + str(line)
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_child(item)
	if example != "":
		var example_label := make_label(15, Color("86dfcc"))
		example_label.text = "例：" + example
		example_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		example_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_child(example_label)
	list.add_child(card)

func add_role_practice() -> void:
	var roles := ROLE_ORDER.duplicate()
	var selected := str(tutorial.get("_practice_role", ""))
	if selected in roles:
		roles.erase(selected)
		roles.push_front(selected)
	var binding_names := {}
	for row in Keymap.entries(tutorial.get("keys", [])):
		binding_names[str(row.action)] = str(row.label)
	for id in roles:
		var profile: Dictionary = tutorial.get("characters", {}).get(id, {})
		var name_text := str(profile.get("name", id))
		add_heading(name_text + (" · 当前角色" if id == selected else ""), "")
		for entry: Dictionary in practice.get(id, []):
			var rules: Array = [str(entry.get("prompt", ""))]
			if entry.get("depth_only", false):
				rules.append("适用：完整篇章。")
			for action in entry.get("actions", []):
				var bind_text := Keymap.label_for(str(action))
				rules.append("%s：%s" % [binding_names.get(action, action), bind_text if not bind_text.is_empty() else "未绑定"])
			var observe := str(entry.get("observe", ""))
			if not observe.is_empty(): rules.append("观察：" + observe)
			add_entry_card(str(entry.get("title", "练习")), rules, "")

func add_character(id: String, data: Dictionary) -> void:
	add_entry_card(
		"%s（%s）" % [str(data.get("name", id)), str(data.get("strength", ""))],
		[str(data.get("loop", "")), str(data.get("skill", "")), "弱点：" + str(data.get("weakness", ""))],
		str(data.get("example", "")))

func add_difficulty(id: String, data: Dictionary) -> void:
	add_entry_card(
		"%s —— %s" % [str(data.get("name", id)), str(data.get("aim", ""))],
		["视野：" + str(data.get("vision", "")), "数值：" + str(data.get("numbers", ""))],
		str(data.get("example", "")))

func add_field(id: String, data: Dictionary) -> void:
	add_entry_card(
		str(data.get("title", id)),
		data.get("rule", []),
		str(data.get("example", "")))

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventKey or not event.pressed:
		return
	if event.keycode == KEY_ESCAPE or event.is_action_pressed("help"):
		get_viewport().set_input_as_handled()
		if not event.echo: close()
	elif event.keycode in [KEY_PAGEUP, KEY_PAGEDOWN]:
		var step := maxi(1, floori(scroll.size.y * 0.85))
		scroll.scroll_vertical += step if event.keycode == KEY_PAGEDOWN else -step
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_TAB:
		var controls := nav.get_children()
		controls.append(close_button)
		var at := controls.find(get_viewport().gui_get_focus_owner())
		if at < 0 and event.shift_pressed: at = 0
		var next := posmod(at + (-1 if event.shift_pressed else 1), controls.size())
		(controls[next] as Control).grab_focus()
		get_viewport().set_input_as_handled()

## 全局场景清理时丢弃回调，不触发恢复旧状态。
func dismiss() -> void:
	on_done = Callable()
	hide()
