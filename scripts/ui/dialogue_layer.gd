extends Control
## 剧情对话层（v0.4.1 重做）。
##
## 结构固定为四段，段与段之间用**固定高度 + 固定间距**隔开，因此任何文本长度下都不会互相重叠：
##   1 标题条　　：章节名（单行省略）+ 进度（右对齐）；
##   2 说话人信息层：强调条 + 姓名 + 身份·关系。这是"谁在说话"的唯一来源；
##   3 阅读区　　：立绘（可缺图）+ 固定高度的正文滚动区（打字机 + 滚轮回看）；
##   4 页脚　　　：操作提示（左）+ 跳过按钮（右）。
##
## 用户反馈的三个问题各自对应一条可测规则（回归见 tests/dialogue_ui.gd）：
## - 立绘底部不再写任何文字：v0.3 把说话人名（旁白时写死"旁白"）画在立绘底部，
##   与页脚的进度/跳过挤在同一水平带；现在名字只出现在说话人信息层，且只出现一次；
## - 旁白是独立视觉状态：立绘层进入 narration，**不画任何角色**；
## - 正文/标题/进度/跳过/提示互不相交，整块面板在 1280×800 与更窄的逻辑分辨率下都不越界。
const Keymap = preload("res://scripts/systems/keymap_text.gd")
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const Portrait = preload("res://scripts/ui/dialogue_portrait.gd")
## 打字速度（字/秒）。减少动态时 ×3，让"想快点读完"的玩家不用等。
const SPEED := 46.0

## 面板几何：底部对齐的固定框。数值改动必须同步 tests/dialogue_ui.gd 的期望。
## 立绘框按实际素材比例（1114×1412 ≈ 0.79）取 248×312：正方形素材也能落在框内不裁切。
## v0.5 两次抬高（236→272→312）：第一次是"立绘偏小"的审核反馈，第二次是同一个反馈的
## 复核——立绘槽位本身就是主体占比的上限，只裁掉透明留白（Portrait.trimmed）还不够。
## 现在 3:4 素材的实际绘制尺寸约 244×310，主体面积是最初 210×236 时代的 1.9 倍。
const PANEL_RECT := Rect2(88, 268, 1104, 500)
const PAD := 22.0
const TITLE_H := 28.0
const SPEAKER_H := 58.0
const READING_H := 312.0
const FOOTER_H := 34.0
const GAP := 8.0
const PORTRAIT_W := 248.0
const READING_GAP := 20.0
## 正文区的滚动步长（像素）：滚轮一格 / 上下一键。
const SCROLL_STEP := 64.0
const NARRATION_ROLE := "第三人称叙述 · 这一句没有人在说"

var world: Node
var lines: Array = []
var index := 0
var full_text := ""
var shown := 0.0
var on_done := Callable()
var playing := false
var speaker_name := ""
## 打字机还没读完时，正文区自动跟随到底部；玩家一旦自己滚动就停止跟随。
var follow_scroll := true

## 最近一次布局用的逻辑画布尺寸：画布变了（窗口缩放/测试改 content_scale_size）就重排一次。
var fitted_size := Vector2.ZERO
var scrim: ColorRect
var panel: PanelContainer
var title_label: Label
var progress: Label
var accent: ColorRect
var speaker_label: Label
var role_label: Label
var portrait: Control
var scroll: ScrollContainer
var body: Label
var hint: Label
var skip_button: Button

func setup(controller: Node) -> void:
	world = controller
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	scrim = ColorRect.new()
	scrim.color = Color(0.02, 0.03, 0.05, 0.58)
	scrim.size = Vector2(1280, 800)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)

	panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.09, 0.13, 0.96)
	style.border_color = Color("daaa61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = PAD
	style.content_margin_right = PAD
	style.content_margin_top = PAD
	style.content_margin_bottom = PAD
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(GAP))
	panel.add_child(column)
	column.add_child(_build_title_row())
	column.add_child(_build_speaker_layer())
	column.add_child(_build_reading_area())
	column.add_child(_build_footer())
	fitted_size = Vector2.ZERO
	fit_to_canvas()
	hide()

## 按当前逻辑画布重排面板。默认画布是 1280×800，此时等价于常量 PANEL_RECT；
## 画布更窄（小窗口/测试改 content_scale_size）时整块面板等比收紧，
## 立绘与正文区一起让位，绝不把内容推到屏幕外。
func fit_to_canvas() -> void:
	# setup() 在 add_child 之前调用：此时节点不在场景树里，get_viewport_rect() 会打印引擎错误。
	if not is_inside_tree():
		return
	var canvas := get_viewport_rect().size
	if canvas.x <= 0.0 or canvas.y <= 0.0:
		canvas = Vector2(1280, 800)
	fitted_size = canvas
	var pad := minf(PAD, canvas.x * 0.03)
	var width := minf(PANEL_RECT.size.x, canvas.x - pad * 2.0)
	var height := minf(PANEL_RECT.size.y, canvas.y - pad * 2.0)
	var fixed := TITLE_H + SPEAKER_H + FOOTER_H + GAP * 3.0
	var reading := maxf(72.0, height - pad * 2.0 - fixed)
	# 极端矮的画布（逻辑高度 < 固定行高之和）已经放不下任何布局：此时只保证面板不出界，
	# 内容会被裁切。真实运行是 1280×800 等比缩放，走不到这一支；这里只做兜底。
	height = minf(reading + fixed + pad * 2.0, canvas.y - pad * 2.0)
	panel.custom_minimum_size = Vector2(width, height)
	panel.size = Vector2(width, height)
	panel.position = Vector2((canvas.x - width) * 0.5, canvas.y - height - pad)
	scroll.custom_minimum_size = Vector2(0, reading)
	# 极窄画布上立绘会让正文没地方放：直接收起立绘，优先保证文字可读。
	var portrait_w := minf(PORTRAIT_W, maxf(0.0, (width - pad * 2.0) * 0.30))
	portrait.visible = reading >= 150.0 and portrait_w >= 120.0
	portrait.custom_minimum_size = Vector2(portrait_w, reading)
	panel.position.y = maxf(panel.position.y, pad)
	_refresh_hint()

# ---------------------------------------------------------------- 四段结构

## 1 标题条：章节名占满剩余宽度并省略，进度固定在右端，二者不会互相挤压。
func _build_title_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.custom_minimum_size = Vector2(0, TITLE_H)
	title_label = make_label(20, Color("a7bec8"))
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title_label)
	progress = make_label(15, Color("8fa9ad"), HORIZONTAL_ALIGNMENT_RIGHT)
	progress.custom_minimum_size = Vector2(96, 0)
	row.add_child(progress)
	return row

## 2 说话人信息层：强调条 + 姓名 + 身份·关系。"谁在说话"只在这里出现一次。
func _build_speaker_layer() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.custom_minimum_size = Vector2(0, SPEAKER_H)
	accent = ColorRect.new()
	accent.color = Color("6f8892")
	accent.custom_minimum_size = Vector2(6, 38)
	accent.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(accent)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	speaker_label = make_label(26, Color("ffdf9f"))
	speaker_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	role_label = make_label(15, Color("8fa9ad"))
	role_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	names.add_child(speaker_label)
	names.add_child(role_label)
	row.add_child(names)
	return row

## 3 阅读区：左边立绘，右边固定高度的正文滚动区。
func _build_reading_area() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", int(READING_GAP))
	row.custom_minimum_size = Vector2(0, READING_H)
	portrait = Portrait.new()
	portrait.world = world
	portrait.custom_minimum_size = Vector2(PORTRAIT_W, READING_H)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)
	# 滚动条由我们自己控制（滚轮/方向键），因此容器本身不接收鼠标事件：
	# 这样"点画面任意处继续"不会被滚动区吃掉，回看用滚轮，两者不冲突。
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, READING_H)
	body = make_label(19, Color("e6eef2"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	row.add_child(scroll)
	return row

## 4 页脚：提示占满剩余宽度，跳过按钮固定在右端。
func _build_footer() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.custom_minimum_size = Vector2(0, FOOTER_H)
	hint = make_label(15, Color("8fa9ad"))
	hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(hint)
	var skip := Button.new()
	skip.text = "跳过这段（Esc）"
	skip.focus_mode = Control.FOCUS_ALL
	skip.add_theme_font_size_override("font_size", 15)
	skip.custom_minimum_size = Vector2(160, 32)
	skip.pressed.connect(func():
		if world.state != "quitting":
			world.audio.play_sfx("click", -8)
		skip_all())
	row.add_child(skip)
	skip_button = skip
	return row

## 当前行的说话人原文（空串表示旁白）。测试与界面共用同一个判定入口。
func speaker_value() -> String:
	return speaker_name

func is_narration() -> bool:
	return speaker_name.strip_edges() == ""

func make_label(size: int, color: Color, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = align
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

# ---------------------------------------------------------------- 播放

## 播放一组对话行；行结构为 {who, text}，who 为空表示旁白。结束后调用 on_finish。
func play(title: String, line_data: Array, on_finish: Callable) -> void:
	lines = []
	for line in line_data:
		if line is Dictionary:
			lines.append({"who": str(line.get("who", "")), "text": str(line.get("text", ""))})
		elif str(line) != "":
			lines.append({"who": "", "text": str(line)})
	on_done = on_finish
	if lines.is_empty():
		playing = false
		hide()
		if on_done.is_valid():
			on_done.call()
		return
	index = -1
	playing = true
	title_label.text = title
	show()
	_apply_motion()
	advance()

func _apply_motion() -> void:
	fit_to_canvas()
	var resting := panel.position.y
	var reduced: bool = bool(world.effects.reduced_motion)
	panel.modulate = Color.WHITE if reduced else Color(1, 1, 1, 0)
	panel.position.y = resting if reduced else resting + 26.0
	if not reduced:
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(panel, "modulate", Color.WHITE, 0.22)
		tween.tween_property(panel, "position:y", resting, 0.22)

func advance() -> void:
	if not playing:
		return
	if shown < full_text.length():
		shown = full_text.length()
		body.text = full_text
		follow_scroll = true
		return
	index += 1
	if index >= lines.size():
		finish()
		return
	var line: Dictionary = lines[index]
	full_text = str(line.text)
	speaker_name = str(line.who)
	progress.text = "%d / %d" % [index + 1, lines.size()]
	shown = 0.0
	body.text = ""
	follow_scroll = true
	scroll.scroll_vertical = 0
	_apply_speaker(speaker_name)
	_refresh_hint()

## 说话人信息层与立绘层共用同一份数据；缺字段时用中性缺省，绝不把旁白当成某个角色。
func _apply_speaker(name: String) -> void:
	var narration := name.strip_edges() == ""
	var info := speaker_info(name)
	speaker_label.text = "旁白" if narration else name
	var color := Color("6f8892") if narration else Color(str(info.get("color", "8fa9ad")))
	speaker_label.add_theme_color_override("font_color", color)
	accent.color = color
	role_label.text = NARRATION_ROLE if narration else str(info.get("role", "身份未记录"))
	portrait.set_speaker(name, info)

## 数据来源是 story.json 的 speakers 表；没有剧情系统时返回空表（界面走中性缺省）。
func speaker_info(name: String) -> Dictionary:
	if name.strip_edges() == "":
		return {}
	if is_instance_valid(world) and world.has_method("speaker_info"):
		return world.speaker_info(name)
	return {}

func skip_all() -> void:
	if not playing:
		return
	shown = full_text.length()
	finish()

## 调试跳转前的硬取消：丢弃回调，避免旧章节的对白结束后把流程推进下去。
func cancel() -> void:
	playing = false
	on_done = Callable()
	lines = []
	index = 0
	full_text = ""
	speaker_name = ""
	body.text = ""
	hide()

func finish() -> void:
	playing = false
	hide()
	var callback := on_done
	on_done = Callable()
	if callback.is_valid():
		callback.call()

# ---------------------------------------------------------------- 正文区

## 正文超出阅读区高度时必须能回看：这是"必要时可滚动"的可测谓词。
##
## 不能用 body.size.y 判断：ScrollContainer 会把子节点的实际尺寸撑到至少等于自己，
## 于是 size.y == 容器高，但文字的真实高度更大——此时内容顶部会被裁掉却"检测不到溢出"。
## 真实内容高度只能取 get_combined_minimum_size()。
func body_content_height() -> float:
	return body.get_combined_minimum_size().y if is_instance_valid(body) else 0.0

func body_overflowing() -> bool:
	return is_instance_valid(scroll) and body_content_height() > scroll.size.y + 0.5

func max_scroll() -> int:
	if not is_instance_valid(scroll):
		return 0
	return maxi(0, int(ceil(body_content_height() - scroll.size.y)))

func scroll_body(step: float) -> bool:
	if not body_overflowing():
		return false
	follow_scroll = false
	scroll.scroll_vertical = clampi(scroll.scroll_vertical + int(step), 0, max_scroll())
	_refresh_hint()
	return true

## 正文被滚动过（上方还有没看到的字）：界面据此给出"上方还有内容"的提示。
func has_hidden_above() -> bool:
	return body_overflowing() and scroll.scroll_vertical > 0

func at_scroll_bottom() -> bool:
	if not body_overflowing():
		return true
	return scroll.scroll_vertical >= max_scroll() - 1

func _refresh_hint() -> void:
	if not is_instance_valid(hint):
		return
	var text := "%s / 鼠标左键 继续 · %s 跳过整段" % [
		Keymap.label_for("dialogue_advance"), Keymap.label_for("pause")]
	if body_overflowing():
		text += " · 滚轮 / 上下键 回看"
		if has_hidden_above():
			text += "（上方还有内容）"
	hint.text = text

func tick(dt: float) -> void:
	if not playing:
		return
	if get_viewport_rect().size != fitted_size:
		fit_to_canvas()
	var reduced: bool = is_instance_valid(world) and bool(world.effects.reduced_motion)
	# 先跟随上一帧的排版结果，再更新文本：同一帧里 Label 的最小高度还没重算。
	if follow_scroll and body_overflowing() and not at_scroll_bottom():
		scroll.scroll_vertical = max_scroll()
		_refresh_hint()
	if shown < full_text.length():
		shown = minf(full_text.length(), shown + (SPEED * 3.0 if reduced else SPEED) * dt)
		body.text = full_text.substr(0, int(shown))
		if shown >= full_text.length():
			_refresh_hint()
	elif full_text != "" and body.text != full_text:
		body.text = full_text

# ---------------------------------------------------------------- 输入

func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			skip_all()
			get_viewport().set_input_as_handled()
		elif event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_RIGHT]:
			advance()
			get_viewport().set_input_as_handled()
		elif event.keycode in [KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN]:
			var step := -SCROLL_STEP if event.keycode in [KEY_UP, KEY_PAGEUP] else SCROLL_STEP
			if event.keycode == KEY_PAGEUP:
				step = -READING_H * 0.8
			elif event.keycode == KEY_PAGEDOWN:
				step = READING_H * 0.8
			if scroll_body(step):
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var step := -SCROLL_STEP if event.button_index == MOUSE_BUTTON_WHEEL_UP else SCROLL_STEP
			if scroll_body(step):
				get_viewport().set_input_as_handled()
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			advance()
			get_viewport().set_input_as_handled()
