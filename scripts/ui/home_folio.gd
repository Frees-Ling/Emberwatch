extends RefCounted
## 标题页的守夜名册。纯 UI：实际选人、难度、续局、新局与退出仍经主控制器原入口。
const Keymap = preload("res://scripts/systems/keymap_text.gd")
const EMBLEMS := {
	"lan": "res://assets/ui/watchfolio/route_lan.svg",
	"yin": "res://assets/ui/watchfolio/route_yin.svg",
	"suo": "res://assets/ui/watchfolio/route_suo.svg",
}
const DIFFICULTY_ORDER := ["story", "normal", "nightmare"]
const DIFFICULTY_NOTES := {
	"story": "自动瞄准；专心走位、冲刺和看剧情。",
	"normal": "鼠标引导弹丸；走位时也需要照顾瞄准方向。",
	"nightmare": "视野受限，敌人更强；留意声音和地上的预警。",
}

static func build(world: Node, has_save: bool, focus_override: String = "") -> void:
	var ui: CanvasLayer = world.ui
	var previous_focus: Control = ui.get_viewport().gui_get_focus_owner()
	var focus_id := focus_override
	if focus_id.is_empty() and previous_focus != null and ui.panel.is_ancestor_of(previous_focus):
		focus_id = str(previous_focus.get_meta("folio_key", ""))
	var expanded := bool(ui.panel.get_meta("folio_setup_open", false))
	ui.display("守夜名册", "")
	ui.hero_layout()
	ui.scroll.follow_focus = true
	var targets: Dictionary = {}
	var profile: Dictionary = world.data.characters[world.selected_character]
	var difficulty: String = str(world.director.MODES[world.selected_difficulty].name)
	var route := str(profile.name).split(" · ", true, 1)[0]
	ui.subtitle("为长夜留住一盏灯。")
	if has_save:
		ui.label("上次守夜仍在等你。")
	else:
		ui.label("%s · %s" % [route, world.mode_name()])
		ui.subtitle(difficulty + "　｜　" + str(DIFFICULTY_NOTES.get(world.selected_difficulty, "")))

	var setup_row := make_row(ui.box)
	var setup := row_button(ui, setup_row, "收起新局设置" if expanded else "新局设置", toggle_setup.bind(world, has_save, not expanded))
	setup.tooltip_text = "角色、难度与其他玩法。这里的选择不会改变已有续局。"
	remember(targets, "setup", setup)
	if expanded:
		build_setup(world, ui, targets)
		if has_save:
			remember(targets, "new", row_button(ui, make_row(ui.box), "另开新局", request_new.bind(world)))

	var help_key := Keymap.label_for("help")
	var help_label := "怎么玩"
	if not help_key.is_empty():
		help_label += "（%s）" % help_key
	var help: Button = ui.button(help_label, func(): world.show_help())
	help.tooltip_text = "查按键或了解战斗机制。现在不必读完。"
	remember(targets, "help", help)
	var utility := make_row(ui.box)
	remember(targets, "records", row_button(ui, utility, "档案与设置", world.show_menu_records))
	remember(targets, "quit", row_button(ui, utility, "退出游戏", world.request_quit))

	var actions := make_row(ui.footer)
	var primary := row_button(ui, actions, "继续守夜" if has_save else "开始守夜", resume_saved.bind(world) if has_save else request_new.bind(world))
	primary.tooltip_text = "读取上次保存的完整篇章" if has_save else "进入当前选择的玩法"
	primary.custom_minimum_size.y = 58
	primary.add_theme_font_size_override("font_size", 20)
	ui.style_button(primary, Color("304841"))
	remember(targets, "primary", primary)
	ui.settle_panel()
	# 重建标题或展开设置时，都还给玩家原来的焦点，不误触开始或退出。
	var focus_target: Button = targets.get(focus_id, primary)
	focus_target.grab_focus()

static func toggle_setup(world: Node, has_save: bool, expanded: bool) -> void:
	if world.state != "menu" or not world.ui.folio_visible:
		return
	world.ui.panel.set_meta("folio_setup_open", expanded)
	build(world, has_save, "setup")

static func build_setup(world: Node, ui: CanvasLayer, targets: Dictionary) -> void:
	ui.section("守夜人")
	var routes := make_row(ui.box)
	for index in range(world.data.characters.size()):
		var profile: Dictionary = world.data.characters[index]
		var route_id := str(profile.id)
		var chosen: bool = index == world.selected_character
		var name_short := str(profile.name).split(" · ", true, 1)[0]
		var route_button := row_button(ui, routes, name_short, world.select_character.bind(index))
		route_button.tooltip_text = "%s｜%s" % [profile.name, profile.role]
		var path := str(EMBLEMS.get(route_id, ""))
		if not path.is_empty() and ResourceLoader.exists(path, "Texture2D"):
			route_button.icon = ResourceLoader.load(path, "Texture2D") as Texture2D
			route_button.add_theme_constant_override("icon_max_width", 40)
		choose_style(route_button, chosen)
		remember(targets, "route_" + route_id, route_button)
	var selected: Dictionary = world.data.characters[world.selected_character]
	ui.label("%s · %s" % [selected.name, selected.role])
	ui.subtitle(str(selected.passive))
	ui.subtitle(world.route_progress_text(str(selected.id)))

	ui.section("难度")
	var levels := make_row(ui.box)
	for index in range(DIFFICULTY_ORDER.size()):
		var id: String = DIFFICULTY_ORDER[index]
		var level := row_button(ui, levels, str(world.director.MODES[id].name), world.select_difficulty.bind(index))
		level.tooltip_text = str(DIFFICULTY_NOTES[id])
		choose_style(level, id == world.selected_difficulty)
		remember(targets, "level_" + id, level)
	ui.subtitle(str(DIFFICULTY_NOTES.get(world.selected_difficulty, "")))

	ui.section("玩法")
	var mode: Dictionary = world.data.modes[world.selected_mode]
	ui.subtitle(str(mode.name) + "　｜　" + str(mode.get("home_hint", mode.description)))
	remember(targets, "modes", row_button(ui, make_row(ui.box), "查看其他玩法", world.show_mode_guide))

static func make_row(parent: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row)
	return row

static func row_button(ui: CanvasLayer, row: HBoxContainer, caption: String, callback: Callable) -> Button:
	var control := Button.new()
	control.text = caption
	control.focus_mode = Control.FOCUS_ALL
	control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.custom_minimum_size.y = 48
	control.add_theme_font_size_override("font_size", 16)
	ui.style_button(control, Color("12212c"))
	control.pressed.connect(func():
		if ui.world.state == "quitting": return
		ui.world.audio.play_sfx("click", -8)
		callback.call())
	row.add_child(control)
	return control

static func remember(targets: Dictionary, id: String, control: Button) -> void:
	control.set_meta("folio_key", id)
	targets[id] = control

static func choose_style(control: Button, selected: bool) -> void:
	if not selected:
		return
	control.text = "◆ " + control.text
	var style := control.get_theme_stylebox("normal").duplicate() as StyleBoxFlat
	style.bg_color = Color("253c40")
	style.border_color = Color("e8bc77")
	style.set_border_width_all(2)
	control.add_theme_stylebox_override("normal", style)

## 显示继续按钮使用的是进入首页时的快照，真正恢复时由 RunSave 再次校验主档和备份。
## 文件被外部移动或损坏时仍停留在菜单；菜单不显示战斗 toast，单独保留错误说明。
static func resume_saved(world: Node) -> void:
	world.restore_run()
	if world.state == "menu":
		world.ui.display("这次没有读到续局", str(world.run_save.message))
		var back: Button = world.ui.button("返回名册", world.show_menu, true)
		world.ui.settle_panel()
		back.grab_focus()

## 别把「新局」与「继续」做成相邻的静默改档操作；其他不写续局槽的模式无需确认。
static func request_new(world: Node) -> void:
	if world.mode_id() != "interwoven" or not world.run_save.exists(world):
		world.launch_run()
		return
	var ui: CanvasLayer = world.ui
	ui.display("另开一段长夜？", "现有续局属于完整篇章。正式开始新完整篇章时，上次续局及其备份将被清除。现在返回不会改动续局。")
	var back: Button = ui.button("返回名册 · 保留续局", world.show_menu, true)
	ui.button("仍然开始新局", world.launch_run, true)
	ui.settle_panel()
	back.grab_focus()
