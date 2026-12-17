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
const Briefing = preload("res://scripts/ui/briefing_layer.gd")
const Help = preload("res://scripts/ui/help_layer.gd")

var world: Node
var hud: Control
var panel: PanelContainer
var box: VBoxContainer
var scroll: ScrollContainer
var root_box: VBoxContainer
var vignette: ColorRect
var dialogue_layer: Control
var transition_layer: Control
var map_layer: Control
var achievement_layer: Control
var debug_layer: Control
var briefing_layer: Control
var help_layer: Control
var debug_banner_row: HBoxContainer
var toast_panel: Control
var toast_label: Label
var toast_timer := 0.0
const TOAST_SECONDS := 3.4
## 提示条纵向位置：紧贴顶部横幅下沿（横幅高 116，竞技场从 126 开始）。
const TOP_HINT_Y := 120.0
var xp_bar: ProgressBar
var xp_caption: Label
var footer: VBoxContainer
var folio_visible := false
var folio_save_available := false

func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_resized)

func _on_viewport_resized() -> void:
	if folio_visible and panel.is_visible_in_tree():
		hero_layout()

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
	# 提示行挪到顶部横幅**下面**：横幅里现在有 4 行信息（标题/目标/幕说明/场地），
	# 提示条压在 84~112 会正好盖住"场地"那一行——两者的内容会交织成看不懂的乱码
	# （v0.6.0 加了涌潮与恢复预算之后实测截图抓到过）。放到横幅外只压到竞技场上沿。
	toast_panel.position = Vector2(340, TOP_HINT_Y)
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
	root_box = VBoxContainer.new()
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
	# 章节说明层在对话层之上、章节图之下：它要盖住战斗画面，但不该盖住因果账本。
	briefing_layer = Briefing.new()
	briefing_layer.setup(controller)
	add_child(briefing_layer)
	# 教程层在说明层之上、章节图之下：它要盖住战斗与说明，但不该盖住因果账本。
	help_layer = Help.new()
	help_layer.setup(controller)
	add_child(help_layer)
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
	folio_visible = false
	folio_save_available = false
	# 上一页预留的行动行高不能挤占新页正文。
	footer.custom_minimum_size.y = 0.0
	scroll.follow_focus = false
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
	settle_panel()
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
	var disabled := normal.duplicate()
	disabled.bg_color=Color("10171e");disabled.border_color=Color("35424a")
	control.add_theme_stylebox_override("disabled", disabled)
	control.add_theme_color_override("font_disabled_color",Color("77868e"))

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

## 只在同一张可见的标题名册中复用上次完整校验的布尔结果，不缓存存档内容。
## 进入/返回标题时重新校验；读取续局与开新完整篇章的确认仍走各自的完整校验。
func show_home_folio(verified_save: bool) -> void:
	preload("res://scripts/ui/home_folio.gd").build(world, verified_save)
	folio_save_available = verified_save

func refresh_home_selection() -> bool:
	if not folio_visible or world.state != "menu" or not panel.is_visible_in_tree():
		return false
	show_home_folio(folio_save_available)
	return true

func hero_layout() -> void:
	folio_visible = true
	# 宽屏给左侧画幅留白；窄画布居中，控制区不截断到视窗之外。
	var canvas := get_viewport().get_visible_rect().size
	var margin := minf(32.0, minf(canvas.x, canvas.y) * 0.04)
	var available := canvas - Vector2.ONE * margin * 2.0
	var width := minf(available.x, clampf(canvas.x * 0.44, 420.0, 560.0))
	var height := minf(available.y, 740.0)
	panel.custom_minimum_size = Vector2(width, height)
	panel.size = panel.custom_minimum_size
	panel.position = Vector2(canvas.x - margin - width if canvas.x >= 900.0 else (canvas.x - width) * 0.5,
		(canvas.y - height) * 0.5)
	settle_panel()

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
	# 行动按钮固定在页脚（滚动区之外）：因果账本一长，按钮落到滚动区底部时
	# 玩家第一眼看不到，会再次以为界面卡死——真实验收截图抓到过这个。
	action_row(buttons)

## 固定在面板底部（页脚）的行动按钮行。
##
## 为什么不能放进滚动区：结局页的因果账本可以很长，按钮排在正文之后就会落到
## "需要滚动才能看见"的位置。玩家第一眼看到的是空白下半屏，会以为界面坏了。
## 页脚在 ScrollContainer 之外，永远可见，且仍然是真正的 Button（鼠标/键盘/回车都能触发）。
func action_row(entries: Array, per_row: int = 3) -> void:
	var row: HBoxContainer = null
	for i in range(entries.size()):
		if per_row > 1 and i % per_row == 0:
			row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			footer.add_child(row)
		var entry: Dictionary = entries[i]
		var control := Button.new()
		control.text = str(entry.get("label", ""))
		control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		control.focus_mode = Control.FOCUS_ALL
		control.alignment = HORIZONTAL_ALIGNMENT_CENTER
		control.add_theme_font_size_override("font_size", 16)
		control.custom_minimum_size = Vector2(0, 54)
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		style_button(control, Color("16242e"))
		control.pressed.connect(func():
			if world.state == "quitting": return
			world.audio.play_sfx("click", -8)
			entry.get("callback").call())
		if row:
			row.add_child(control)
		else:
			footer.add_child(control)

	# 页脚变高会把面板顶出屏幕，也可能被压缩成 0 高：加完按钮立刻按行数收敛一次。
	var rows := int(ceil(float(entries.size()) / float(maxi(1, per_row)))) if per_row > 1 else entries.size()
	fit_panel(rows)

## 页脚与面板高度一起收敛。
##
## 为什么不用 get_combined_minimum_size() 反推：Container 的最小尺寸依赖子节点的换行结果，
## 而换行又依赖面板宽度——绕回去量会把"上一次写进去的高度"当成真实需求，
## 面板于是永远长不高，页脚被压成 0 高度、按钮全部叠在同一点上（真实验收截图抓到过）。
## 这里改成显式计算：按钮行高已知（54 + 间距），面板高度 = 正文预算 + 页脚预留。
const ACTION_ROW_H := 54.0
const PANEL_CANVAS_RATIO := 0.84

func fit_panel(footer_rows: int = 0) -> void:
	if not is_inside_tree():
		return
	var viewport := get_viewport()
	if viewport == null:
		return
	var canvas: Vector2 = viewport.get_visible_rect().size
	if canvas.x <= 0.0 or canvas.y <= 0.0:
		return
	var reserve := 0.0
	if footer_rows > 0:
		reserve = float(footer_rows) * ACTION_ROW_H + float(maxi(0, footer_rows - 1)) * 8.0
		footer.custom_minimum_size = Vector2(0, reserve)
	# 正文预算按画布高度的比例算，而不是写死一个像素数：
	# 1280×800 与更矮的窗口都留出同样"第一屏看得到多少正文"的手感。
	var height: float = clampf(canvas.y * PANEL_CANVAS_RATIO + reserve, 320.0, canvas.y - 48.0)
	panel.custom_minimum_size = Vector2(panel.custom_minimum_size.x, height)
	panel.size = Vector2(panel.size.x, height)
	panel.position.y = clampf(panel.position.y, 24.0, maxf(24.0, canvas.y - height - 24.0))
	settle_panel()

## 让面板把新尺寸真正下发到子节点。
##
## 踩过的坑：Container **不会**因为自己的尺寸变了就重排子节点——它只在收到
## NOTIFICATION_SORT_CHILDREN（父容器要它排）时排一次。面板是 CanvasLayer 的自由子节点，
## 手动改 size 之后没有任何东西会再叫它排，于是 root_box 一直停在旧高度：
## 面板已经缩到 322，root_box 还是 536，页脚被摆到面板外面，里面三个按钮连 HBox
## 都没被量过，全部重叠在 (0,0)——而"重叠在面板内"能同时满足前两条断言，
## 只有单独量按钮尺寸与两两重叠才抓得到（tests/overlay.gd 抓到过两次）。
##
## queue_sort() 是延迟调用，按登记顺序在同一次空闲里依次执行，所以这里的顺序就是
## 依赖顺序：先面板、再 root_box、再页脚、最后按钮行——每一层排的时候，
## 上一层刚把新矩形写下来。反过来就只能量到上一帧的旧矩形，永远差一拍。
func settle_panel() -> void:
	# 内边距从样式盒读回来（30/22 只在 _ready 里写一次），面板内缩一圈就是正文区。
	var pad := Vector4.ZERO
	var style := panel.get_theme_stylebox("panel") as StyleBox
	if style != null:
		pad = Vector4(style.get_margin(SIDE_LEFT), style.get_margin(SIDE_TOP),
			style.get_margin(SIDE_RIGHT), style.get_margin(SIDE_BOTTOM))
	var inner := Vector2(maxf(0.0, panel.size.x - pad.x - pad.z), maxf(0.0, panel.size.y - pad.y - pad.w))
	root_box.position = Vector2(pad.x, pad.y)
	root_box.size = inner
	# 实测教训：Container 的 queue_sort() 只登记一次延迟排序，在"面板刚改过尺寸、
	# 子节点刚被重建"的同一帧里，页脚那一层的子节点拿不到矩形——三个按钮全部重叠在
	# (0,0)、尺寸停在最小宽度。而行高本来就是已知常量（54 + 间距），
	# 直接算出来比等容器排序更确定，也更好被测到。
	layout_action_rows(inner.x)
	# 排序仍然登记一次：万一引擎之后自己排到这一层，按同样的规则算出来结果一致。
	panel.queue_sort()
	root_box.queue_sort()
	footer.queue_sort()
	for row in footer.get_children():
		if row is Container:
			(row as Container).queue_sort()

## 页脚里的行动按钮行：按已知行高显式摆位（页脚贴面板底边，按钮等分整行）。
func layout_action_rows(width: float) -> void:
	var gap := 8.0
	var y := 0.0
	for node in footer.get_children():
		var row := node as Control
		if row == null or not row.visible:
			continue
		var buttons: Array[Control] = []
		for child in row.get_children():
			if child is Control:
				buttons.append(child)
		var count := maxi(1, buttons.size())
		var each := maxf(40.0, (width - gap * float(count - 1)) / float(count))
		for i in range(count):
			buttons[i].position = Vector2(float(i) * (each + gap), 0.0)
			buttons[i].size = Vector2(each, ACTION_ROW_H)
		row.position = Vector2(0.0, y)
		row.size = Vector2(width, ACTION_ROW_H)
		y += ACTION_ROW_H + gap
	footer.position = Vector2(0.0, maxf(0.0, root_box.size.y - y))
	footer.size = Vector2(width, y)

## 幕间节拍行：说话人 + 正文两栏。
## 这里刻意**不用**对话层的说话人信息层——那是"正在演出的对白"，
## 而这是菜单面板里的事后叙述。用【名字】前缀让玩家一眼分得清。
func speaker_line(who: String, text: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var name_label := Label.new()
	name_label.text = "【" + who + "】" if who != "" else "【旁白】"
	name_label.custom_minimum_size.x = 96
	name_label.add_theme_font_size_override("font_size", 16)
	var color := Color("a7bec8")
	if is_instance_valid(world) and world.has_method("speaker_info"):
		color = Color(str(world.speaker_info(who).get("color", "a7bec8"))) if who != "" else Color("8fa9ad")
	name_label.add_theme_color_override("font_color", color)
	row.add_child(name_label)
	var body := Label.new()
	body.text = text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", Color("dfeaf0"))
	row.add_child(body)
	box.add_child(row)
	return row

func card(title: String, detail: String, on_done: Callable) -> void:
	transition_layer.play_card(title, detail, on_done)

## 章节机制说明（图文）：进场前自动弹出或从暂停菜单重看。
## on_done(skip_future) 里 skip_future 表示"以后不再自动弹"。
func briefing(texts: Dictionary, keys: Array, on_done: Callable) -> void:
	panel.hide()
	briefing_layer.open(texts, keys, on_done)

func briefing_open() -> bool:
	return briefing_layer.visible

## 教程 · 按键与机制速查（v0.6.0）。首页 / 设置 / 暂停 / 战斗中都用这一个入口。
func help(data: Dictionary, on_done: Callable, section_id: String = "") -> void:
	panel.hide()
	help_layer.open(data, on_done, section_id)

func hide_help() -> void:
	help_layer.dismiss()

func help_open() -> bool:
	return help_layer.visible

func skip_help() -> void:
	help_layer.close()

func skip_briefing() -> void:
	briefing_layer.close()

## 章节开场序列（章节卡 → 对话 → 首次机制说明）是否还没走完。
## 测试与调试跳转用它把开场一次性推到底，避免各自记三种挂起状态。
func intro_pending() -> bool:
	return transition_pending() or playing_dialogue() or briefing_layer.visible or help_layer.visible

func skip_intro() -> void:
	if transition_pending():
		skip_transition()
	elif playing_dialogue():
		skip_dialogue()
	elif briefing_layer.visible:
		skip_briefing()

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
	if is_instance_valid(briefing_layer): briefing_layer.hide()
	if is_instance_valid(help_layer): help_layer.dismiss()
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
	var in_home: bool = world.state in ["menu", "camp", "dialogue", "codex", "settings", "credits", "map", "ending", "choice", "story", "intermission", "lost", "won", "shop", "achievements", "rest", "briefing", "help"]
	hud.visible = not in_home and not map_layer.visible and not achievement_layer.visible
	if hud.visible:
		hud.tick(world.get_physics_process_delta_time())
	if dialogue_layer.playing:
		dialogue_layer.tick(world.get_physics_process_delta_time())
