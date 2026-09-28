extends CanvasLayer
const LowHealth = preload("res://scripts/ui/low_health_vignette.gd")
var world: Node
var hud: Label
var panel: PanelContainer
var box: VBoxContainer
var xp_bar: ProgressBar
var xp_caption: Label
var scroll: ScrollContainer
var vignette: ColorRect

func setup(controller: Node) -> void:
	world = controller
	# 先加入低生命边缘反馈，保证HUD文字、血条与剧情/升级面板都绘制在它之上。
	vignette = LowHealth.new()
	add_child(vignette)
	hud = Label.new()
	hud.position = Vector2(48, 22)
	hud.add_theme_font_size_override("font_size", 17)
	add_child(hud)
	xp_caption = Label.new()
	xp_caption.position = Vector2(48, 100)
	xp_caption.add_theme_font_size_override("font_size", 14)
	xp_caption.add_theme_color_override("font_color", Color("9de8dc"))
	add_child(xp_caption)
	xp_bar = ProgressBar.new()
	xp_bar.position = Vector2(126, 102)
	xp_bar.size = Vector2(1106, 15)
	xp_bar.show_percentage = false
	var xp_track := StyleBoxFlat.new()
	xp_track.bg_color = Color("0c1c26")
	xp_track.border_color = Color("45666c")
	xp_track.set_border_width_all(1)
	xp_track.set_corner_radius_all(6)
	var xp_fill := StyleBoxFlat.new()
	xp_fill.bg_color = Color("69d6c5")
	xp_fill.set_corner_radius_all(5)
	xp_bar.add_theme_stylebox_override("background", xp_track)
	xp_bar.add_theme_stylebox_override("fill", xp_fill)
	add_child(xp_bar)
	panel = PanelContainer.new()
	panel.position = Vector2(330, 130)
	panel.custom_minimum_size = Vector2(620, 560)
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
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)

func display(title: String, detail: String) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	panel.position = Vector2(330, 130)
	panel.custom_minimum_size = Vector2(620, 560)
	panel.size = Vector2(620, 560)
	scroll.scroll_vertical = 0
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
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_font_size_override("font_size", 18)
	box.add_child(text)

func button(value: String, callback: Callable) -> void:
	var control := Button.new()
	control.text = value
	control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	control.custom_minimum_size.y = 48
	control.add_theme_font_size_override("font_size", 18)
	control.pressed.connect(func():
		if world.state == "quitting": return
		world.audio.play_sfx("click", -8)
		callback.call()
	)
	box.add_child(control)

func refresh() -> void:
	if not is_instance_valid(world.player): return
	vignette.refresh(world)
	var in_home: bool = world.state in ["menu", "camp", "dialogue", "codex", "settings", "credits"]
	hud.visible = not in_home
	xp_bar.visible = not in_home
	xp_caption.visible = not in_home
	var p = world.player
	var skill_name: String = {"lan":"焚潮", "yin":"流星弩雨", "suo":"守誓震波"}[p.character_id]
	var stage: Dictionary = world.director.current()
	var objective := "击败本幕守卫" if world.director.boss_active else "时间 %d/%d 秒 · 击败 %d/%d" % [world.director.elapsed, stage.duration, world.director.kills, stage.kills]
	hud.text = "%s  /  %s  /  %s\n生命 %d/%d   等级 %d · 经验 %d/%d   击败 %d   冲刺 %s   E %s %s\n%s" % [stage.name, world.director.MODES[world.director.difficulty].name, world.version, p.hp, p.max_hp, p.level, p.xp, p.xp_needed(), world.kills, "就绪" if p.dash_cd <= 0 else "%.1f秒" % p.dash_cd, skill_name, "就绪" if p.skill_cd <= 0 else "%.1f秒" % p.skill_cd, objective]
	hud.text += "    Q药 %d · R护盾 %d · F炸弹 %d  /  灰币 %d  /  %s · Tab构筑" % [world.inventory.supplies.heal, world.inventory.supplies.barrier, world.inventory.supplies.bomb, world.inventory.gold, world.data.modes[world.selected_mode].name]
	hud.text += "  C:%s" % {"straight":"直线", "wave":"波形", "return":"回旋", "split":"裂变"}[p.shot_pattern]
	xp_bar.value = float(p.xp) / p.xp_needed() * 100
	xp_caption.text = "成长进度"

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
	text.add_theme_color_override("font_readonly_color", Color("d4e1e8"))
	text.custom_minimum_size = Vector2(0, 270)
	text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	text.add_theme_font_size_override("font_size", 18)
	box.add_child(text)

func hero_layout() -> void:
	panel.position = Vector2(730, 155)
	panel.custom_minimum_size = Vector2(480, 580)
	panel.size = Vector2(480, 580)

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
