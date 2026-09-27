extends CanvasLayer
var world: Node
var hud: Label
var panel: PanelContainer
var box: VBoxContainer
var xp_bar: ProgressBar

func setup(controller: Node) -> void:
	world = controller
	hud = Label.new()
	hud.position = Vector2(48, 22)
	hud.add_theme_font_size_override("font_size", 20)
	add_child(hud)
	xp_bar = ProgressBar.new()
	xp_bar.position = Vector2(48, 108)
	xp_bar.size = Vector2(1184, 8)
	xp_bar.show_percentage = false
	add_child(xp_bar)
	panel = PanelContainer.new()
	panel.position = Vector2(330, 175)
	panel.custom_minimum_size = Vector2(620, 440)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("14232f")
	style.border_color = Color("daaa61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

func display(title: String, detail: String) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	panel.size = Vector2(620, 440)
	panel.show()
	var heading := Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 30)
	heading.add_theme_color_override("font_color", Color("ffcf86"))
	box.add_child(heading)
	label(detail)

func label(value: String) -> void:
	var text := Label.new()
	text.text = value
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 560
	text.add_theme_font_size_override("font_size", 18)
	box.add_child(text)

func button(value: String, callback: Callable) -> void:
	var control := Button.new()
	control.text = value
	control.custom_minimum_size.y = 48
	control.add_theme_font_size_override("font_size", 18)
	control.pressed.connect(func():
		world.audio.play_sfx("click", -8)
		callback.call()
	)
	box.add_child(control)

func refresh() -> void:
	if not is_instance_valid(world.player): return
	var p = world.player
	var stage: Dictionary = world.director.current()
	var objective := "击败本幕守卫" if world.director.boss_active else "时间 %d/%d 秒 · 击败 %d/%d" % [world.director.elapsed, stage.duration, world.director.kills, stage.kills]
	hud.text = "%s  /  %s  /  %s\n生命 %d/%d   Lv.%d · %d/%d XP   击败 %d   冲刺 %s   E 焚潮 %s\n%s" % [stage.name, world.director.MODES[world.director.difficulty].name, world.version, p.hp, p.max_hp, p.level, p.xp, p.xp_needed(), world.kills, "就绪" if p.dash_cd <= 0 else "%.1fs" % p.dash_cd, "就绪" if p.skill_cd <= 0 else "%.1fs" % p.skill_cd, objective]
	xp_bar.value = float(p.xp) / p.xp_needed() * 100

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
	text.custom_minimum_size = Vector2(560, 260)
	text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	box.add_child(text)
