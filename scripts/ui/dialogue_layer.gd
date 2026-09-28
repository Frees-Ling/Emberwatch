extends Control
## 剧情对话层：说话人、逐字显示、可跳过、可减少动态、键鼠都能推进。
## 文本始终由 Control 绘制；缺角色立绘时用程序绘制的剪影与色块回退。
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const SPEED := 46.0
const Portrait = preload("res://scripts/ui/dialogue_portrait.gd")
const COLORS := {"岚": "efcf92", "砚": "89cbed", "朔": "cc9de5", "弥": "f0d6a8", "织灯人弥": "f0d6a8"}
var world: Node
var lines: Array = []
var index := 0
var full_text := ""
var shown := 0.0
var on_done := Callable()
var playing := false
var scrim: ColorRect
var panel: PanelContainer
var portrait: Control
var speaker: Label
var body: Label
var hint: Label
var title_label: Label
var progress: Label

func setup(controller: Node) -> void:
	world = controller
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	scrim = ColorRect.new()
	scrim.color = Color(0.02, 0.03, 0.05, 0.55)
	scrim.size = Vector2(1280, 800)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)
	panel = PanelContainer.new()
	panel.position = Vector2(150, 430)
	panel.custom_minimum_size = Vector2(980, 300)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.09, 0.13, 0.96)
	style.border_color = Color("daaa61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	panel.add_child(row)
	portrait = Portrait.new()
	portrait.world = controller
	portrait.custom_minimum_size = Vector2(150, 190)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(column)
	title_label = make_label(20, Color("a7bec8"))
	speaker = make_label(26, Color("ffdf9f"))
	body = make_label(19, Color("e6eef2"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(750, 130)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint = make_label(15, Color("8fa9ad"))
	progress = make_label(15, Color("8fa9ad"))
	var footer := HBoxContainer.new()
	footer.add_child(progress)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	var skip := Button.new()
	skip.text = "跳过这段（Esc）"
	skip.focus_mode = Control.FOCUS_ALL
	skip.add_theme_font_size_override("font_size", 15)
	skip.pressed.connect(func():
		if world.state != "quitting":
			world.audio.play_sfx("click", -8)
		skip_all())
	footer.add_child(skip)
	for node in [title_label, speaker, body]:
		column.add_child(node)
	column.add_child(footer)
	footer.add_child(hint)
	hide()

func make_label(size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

## 播放一组对话行；行结构为 {who, text}。结束后调用 on_finish。
func play(title: String, line_data: Array, on_finish: Callable) -> void:
	lines = []
	for line in line_data:
		if line is Dictionary:
			lines.append({"who": str(line.get("who", "")), "text": str(line.get("text", ""))})
		elif str(line) != "":
			lines.append({"who": "", "text": str(line)})
	if lines.is_empty():
		on_done = on_finish
		on_done.call()
		return
	on_done = on_finish
	index = -1
	playing = true
	title_label.text = title
	show()
	_apply_motion()
	advance()

func _apply_motion() -> void:
	if not is_instance_valid(world):
		return
	var reduced: bool = bool(world.effects.reduced_motion)
	panel.modulate = Color(1, 1, 1, 0) if not reduced else Color.WHITE
	panel.position.y = 470 if not reduced else 430
	if not reduced:
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(panel, "modulate", Color.WHITE, 0.25)
		tween.tween_property(panel, "position:y", 430, 0.25)

func advance() -> void:
	if not playing:
		return
	if shown < full_text.length():
		shown = full_text.length()
		body.text = full_text
		return
	index += 1
	if index >= lines.size():
		finish()
		return
	var line: Dictionary = lines[index]
	full_text = str(line.text)
	speaker.text = str(line.who)
	speaker.visible = str(line.who) != ""
	progress.text = "%d / %d" % [index + 1, lines.size()]
	shown = 0.0
	body.text = ""
	portrait.set_speaker(str(line.who))
	hint.text = "空格 / 回车 / 鼠标左键 继续 · Esc 跳过整段"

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
	body.text = ""
	hide()

func finish() -> void:
	playing = false
	hide()
	var callback := on_done
	on_done = Callable()
	if callback.is_valid():
		callback.call()

func tick(dt: float) -> void:
	if not playing:
		return
	var reduced: bool = is_instance_valid(world) and bool(world.effects.reduced_motion)
	if shown < full_text.length():
		shown = minf(full_text.length(), shown + (SPEED * 3.0 if reduced else SPEED) * dt)
		body.text = full_text.substr(0, int(shown))
	elif full_text != "" and body.text != full_text:
		body.text = full_text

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
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance()
		get_viewport().set_input_as_handled()
