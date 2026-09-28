extends CanvasLayer
## 界面编排：菜单/抉择/结局面板 + 战斗HUD + 对话层 + 转场层 + 章节图。
## 文字全部由 Control 绘制；立绘缺失时用程序剪影；减少动态时关闭位移动画与逐字机。
const LowHealth = preload("res://scripts/ui/low_health_vignette.gd")
const Hud = preload("res://scripts/ui/hud_layer.gd")
const Dialogue = preload("res://scripts/ui/dialogue_layer.gd")
const Transition = preload("res://scripts/ui/transition_layer.gd")
const ChapterMap = preload("res://scripts/ui/chapter_map.gd")
const AchievementPage = preload("res://scripts/ui/achievement_page.gd")
const DebugSidebar = preload("res://scripts/ui/debug_sidebar.gd")

var world: Node
var hud: Control
var panel: PanelContainer
var box: VBoxContainer
var scroll: ScrollContainer
var vignette: ColorRect
var dialogue_layer: Control
var transition_layer: Control
var map_layer: Control
var achievement_layer: Control
var debug_layer: Control
var debug_banner_row: HBoxContainer
var toast_panel: Control
var toast_label: Label
var toast_timer := 0.0
const TOAST_SECONDS := 3.4
var xp_bar: ProgressBar
var xp_caption: Label
var footer: VBoxContainer

func setup(controller: Node) -> void:
	world = controller
	# 顺序即层级：低生命边缘 → 战斗HUD → 转场 → 菜单面板 → 对话 → 章节图。
	vignette = LowHealth.new()
	add_child(vignette)
	hud = Hud.new()
	hud.setup(controller)
	add_child(hud)
	toast_panel = Control.new()
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_panel.position = Vector2(340, 84)
	toast_panel.size = Vector2(600, 28)
	var toast_bg := ColorRect.new()
	toast_bg.color = Color(0.03, 0.06, 0.09, 0.82)
	toast_bg.size = Vector2(600, 28)
	toast_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_panel.add_child(toast_bg)
	toast_label = Label.new()
	toast_label.size = Vector2(600, 28)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", 15)
	toast_label.add_theme_color_override("font_color", Color("ffe6b0"))
	toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_panel.add_child(toast_label)
	toast_panel.visible = false
	add_child(toast_panel)
	transition_layer = Transition.new()
	transition_layer.setup(controller)
	add_child(transition_layer)
	panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12212c")
	style.border_color = Color("daaa61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var root_box := VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 8)
	panel.add_child(root_box)
	# 调试横幅挂在 root_box 上：clear_box() 只清 box/footer，因此它不会被面板刷新误删。
	debug_banner_row = HBoxContainer.new()
	debug_banner_row.add_theme_constant_override("separation", 8)
	var banner_strip := ColorRect.new()
	banner_strip.color = Color("b3323f")
	banner_strip.custom_minimum_size = Vector2(6, 24)
	debug_banner_row.add_child(banner_strip)
	var banner_label := Label.new()
	banner_label.text = "调试会话 · 沙盒存档，不写真实档案与成就（F12 打开侧边栏）"
	banner_label.add_theme_font_size_override("font_size", 15)
	banner_label.add_theme_color_override("font_color", Color("ff9b8d"))
	debug_banner_row.add_child(banner_label)
	debug_banner_row.visible = false
	root_box.add_child(debug_banner_row)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_child(scroll)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	footer = VBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	root_box.add_child(footer)
	# 兼容旧接口：v0.2 的经验条与标签保留但不再显示（HUD层已接管）。
	xp_bar = ProgressBar.new()
	xp_bar.visible = false
	add_child(xp_bar)
	xp_caption = Label.new()
	xp_caption.visible = false
	add_child(xp_caption)
	dialogue_layer = Dialogue.new()
	dialogue_layer.setup(controller)
	add_child(dialogue_layer)
	map_layer = ChapterMap.new()
	map_layer.setup(controller)
	add_child(map_layer)
	achievement_layer = AchievementPage.new()
	achievement_layer.setup(controller)
	add_child(achievement_layer)
	debug_layer = DebugSidebar.new()
	debug_layer.setup(controller)
	add_child(debug_layer)

# ---------------------------------------------------------------- 面板零件

func clear_box() -> void:
	for container in [box, footer]:
		for child in container.get_children():
			container.remove_child(child)
			child.queue_free()

func display(title: String, detail: String) -> void:
	clear_box()
	refresh_debug_banner()
	panel.position = Vector2(330, 120)
	panel.custom_minimum_size = Vector2(620, 580)
	panel.size = Vector2(620, 580)
	scroll.scroll_vertical = 0
	panel.show()
	heading(title)
	if detail != "":
		subtitle(detail)

func heading(value: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var accent := ColorRect.new()
	accent.color = Color("ffcf86")
	accent.custom_minimum_size = Vector2(6, 34)
	accent.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(accent)
	var text := Label.new()
	text.text = value
	text.add_theme_font_size_override("font_size", 30)
	text.add_theme_color_override("font_color", Color("ffdf9f"))
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	box.add_child(row)

func subtitle(value: String) -> void:
	var text := Label.new()
	text.text = value
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_font_size_override("font_size", 17)
	text.add_theme_color_override("font_color", Color("a7bec8"))
	box.add_child(text)

func section(value: String) -> void:
	var text := Label.new()
	text.text = "— " + value
	text.add_theme_font_size_override("font_size", 16)
	text.add_theme_color_override("font_color", Color("79c9a5"))
	box.add_child(text)

## 保留旧接口：纯文本标签。
func label(value: String) -> void:
	var text := Label.new()
	text.text = value
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_font_size_override("font_size", 18)
	box.add_child(text)

func button(value: String, callback: Callable, fixed: bool = false) -> Button:
	var control := Button.new()
	control.text = value
	control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	control.custom_minimum_size.y = 48
	control.focus_mode = Control.FOCUS_ALL
	control.alignment = HORIZONTAL_ALIGNMENT_LEFT
	control.add_theme_font_size_override("font_size", 18)
	style_button(control, Color("12212c"))
	control.pressed.connect(func():
		if world.state == "quitting": return
		world.audio.play_sfx("click", -8)
		callback.call())
	if fixed:
		footer.add_child(control)
	else:
		box.add_child(control)
	return control

func style_button(control: Button, base: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = base
	normal.border_color = Color("45666c")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate()
	hover.bg_color = Color("1b3140")
	hover.border_color = Color("ffcf86")
	var focus := hover.duplicate()
	focus.border_color = Color("ffdf9f")
	focus.set_border_width_all(2)
	var pressed := normal.duplicate()
	pressed.bg_color = Color("26414f")
	control.add_theme_stylebox_override("normal", normal)
	control.add_theme_stylebox_override("hover", hover)
	control.add_theme_stylebox_override("focus", focus)
	control.add_theme_stylebox_override("pressed", pressed)
	control.add_theme_stylebox_override("disabled", normal)

## 卡片式选择：用于首页角色/玩法/难度，当前项高亮并带 ◆ 标记。
func cards(items: Array, selected: int, callback: Callable, per_row: int = 1, fixed: bool = false) -> void:
	var row: HBoxContainer = null
	for i in range(items.size()):
		if per_row > 1 and i % per_row == 0:
			row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			(footer if fixed else box).add_child(row)
		var item: Dictionary = items[i]
		var control := Button.new()
		control.text = ("◆ " if i == selected else "　") + str(item.get("label", "")) + ("\n" + str(item.get("detail", "")) if str(item.get("detail", "")) != "" else "")
		control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		control.alignment = HORIZONTAL_ALIGNMENT_LEFT
		control.focus_mode = Control.FOCUS_ALL
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		control.custom_minimum_size.y = 44 if per_row > 1 else 46
		control.add_theme_font_size_override("font_size", 16)
		style_button(control, Color("16242e") if i == selected else Color("101b23"))
		if i == selected:
			var chosen := control.get_theme_stylebox("normal") as StyleBoxFlat
			var highlight := chosen.duplicate()
			highlight.border_color = Color("ffcf86")
			highlight.set_border_width_all(2)
			control.add_theme_stylebox_override("normal", highlight)
		control.pressed.connect(func():
			if world.state == "quitting": return
			world.audio.play_sfx("click", -8)
			callback.call(i))
		if row:
			row.add_child(control)
		elif fixed:
			footer.add_child(control)
		else:
			box.add_child(control)

func selector(title: String, options: Array, selected: int, callback: Callable) -> void:
	var row := HBoxContainer.new()
	var caption := Label.new()
	caption.text = title
	caption.custom_minimum_size.x = 76
	row.add_child(caption)
	var control := OptionButton.new()
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.custom_minimum_size.y = 45
	control.add_theme_font_size_override("font_size", 17)
	for option in options: control.add_item(str(option))
	control.select(selected)
	control.item_selected.connect(callback)
	row.add_child(control)
	box.add_child(row)

func slider(title: String, value: float, callback: Callable) -> void:
	var row := HBoxContainer.new()
	var caption := Label.new()
	caption.text = title
	caption.custom_minimum_size.x = 90
	row.add_child(caption)
	var control := HSlider.new()
	control.min_value = 0
	control.max_value = 1
	control.step = 0.01
	control.value = value
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.value_changed.connect(callback)
	row.add_child(control)
	box.add_child(row)

func document(value: String) -> void:
	var text := TextEdit.new()
	text.text = value
	text.editable = false
	text.add_theme_color_override("font_readonly_color", Color("d9e6ec"))
	text.custom_minimum_size = Vector2(0, 280)
	text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	text.add_theme_font_size_override("font_size", 18)
	box.add_child(text)

func hero_layout() -> void:
	panel.position = Vector2(700, 64)
	panel.custom_minimum_size = Vector2(540, 716)
	panel.size = Vector2(540, 716)

# ---------------------------------------------------------------- 对话 / 抉择 / 结局 / 转场

func dialogue(title: String, lines: Array, on_done: Callable) -> void:
	panel.hide()
	dialogue_layer.play(title, lines, on_done)

func playing_dialogue() -> bool:
	return dialogue_layer.playing

func advance_dialogue() -> void:
	dialogue_layer.advance()

func skip_dialogue() -> void:
	dialogue_layer.skip_all()

## 章节或幕间的抉择：显示选项、后果与因果提示，支持数字键与鼠标。
func choice(prompt: String, options: Array, callback: Callable) -> void:
	display("抉择", prompt)
	section("每条路都会留下旗标、关系与下一章的战场变化")
	for i in range(options.size()):
		var option: Dictionary = options[i]
		var control := button("%d  %s\n%s\n后果：%s" % [i + 1, str(option.get("label", "")), str(option.get("detail", "")), str(option.get("consequence", "尚未写明"))], func(): callback.call(str(option.get("id", ""))))
		control.add_theme_font_size_override("font_size", 16)
		control.custom_minimum_size.y = 74
	if not box.get_children().is_empty():
		for child in box.get_children():
			if child is Button:
				child.grab_focus()
				break

func ending(ending_data: Dictionary, ledger: Array, relations: Array, buttons: Array) -> void:
	display("%s · %s" % [str(ending_data.get("title", "结局")), str(ending_data.get("subtitle", ""))], str(ending_data.get("text", "")))
	section("这条路线的因果线索")
	var lines: Array[String] = []
	for item in ledger:
		lines.append("· " + str(item.label))
	for relation in relations:
		lines.append("%s 关系 %+d" % [str(relation.name), int(relation.value)])
	label("\n".join(lines) if not lines.is_empty() else "这一局没有留下旗标。")
	label(str(ending_data.get("coda", "")))
	for entry in buttons:
		button(str(entry.get("label", "")), entry.get("callback"))

func card(title: String, detail: String, on_done: Callable) -> void:
	transition_layer.play_card(title, detail, on_done)

func skip_transition() -> void:
	transition_layer.finish_now()

func transition_pending() -> bool:
	return transition_layer.pending.is_valid()

func flash(on_mid: Callable) -> void:
	transition_layer.flash(on_mid)

func show_map(graph: RefCounted, archive: RefCounted, route: String, on_close: Callable) -> void:
	panel.hide()
	map_layer.open(graph, archive, route, on_close)

func hide_map() -> void:
	map_layer.hide()

func show_achievements(system: RefCounted, on_close: Callable) -> void:
	panel.hide()
	achievement_layer.open(system, on_close)

func hide_achievements() -> void:
	achievement_layer.hide()

func achievements_open() -> bool:
	return achievement_layer.visible

# ---------------------------------------------------------------- 调试侧边栏与硬清理

func show_debug() -> void:
	debug_layer.open()

func hide_debug() -> void:
	debug_layer.close_sidebar()

func debug_open() -> bool:
	return debug_layer.visible

## 调试跳转前的统一清理：终止章节卡、对话、面板、章节图与成就页，不给它们触发回调的机会。
func cancel_transient() -> void:
	transition_layer.cancel()
	dialogue_layer.cancel()
	if is_instance_valid(map_layer): map_layer.hide()
	if is_instance_valid(achievement_layer): achievement_layer.hide()
	if is_instance_valid(debug_layer) and debug_layer.visible: debug_layer.close_sidebar()
	panel.hide()
	clear_box()

## 调试会话提示条：所有玩法面板（标题/暂停/失败/结局）在调试会话里都会看到这条红字。
## 控件在 setup 时创建一次，这里只切换可见性，避免被面板刷新回收。
func refresh_debug_banner() -> void:
	if not is_instance_valid(debug_banner_row):
		return
	debug_banner_row.visible = is_instance_valid(world) and world.debug != null and world.debug.session_active

func map_open() -> bool:
	return map_layer.visible

## 克制的提示：一行文字，不改变状态机、不推进模拟。
func toast(text: String) -> void:
	if text.strip_edges() == "":
		return
	toast_label.text = text
	toast_timer = TOAST_SECONDS
	toast_panel.visible = world.state not in ["menu", "settings", "codex", "credits", "map", "achievements"]

func toast_visible() -> bool:
	return toast_panel.visible

func toast_tick(dt: float) -> void:
	if toast_timer <= 0.0:
		return
	toast_timer = maxf(0.0, toast_timer - dt)
	if toast_timer <= 0.0:
		toast_panel.visible = false

# ---------------------------------------------------------------- 每帧刷新

func refresh() -> void:
	if not is_instance_valid(world) or not is_instance_valid(world.player):
		return
	vignette.refresh(world)
	toast_tick(world.get_physics_process_delta_time())
	var in_home: bool = world.state in ["menu", "camp", "dialogue", "codex", "settings", "credits", "map", "ending", "choice", "story", "intermission", "lost", "won", "shop", "achievements"]
	hud.visible = not in_home and not map_layer.visible and not achievement_layer.visible
	if hud.visible:
		hud.tick(world.get_physics_process_delta_time())
		hud.refresh()
	if dialogue_layer.playing:
		dialogue_layer.tick(world.get_physics_process_delta_time())
