extends Control
## 调试侧边栏（仅测试）：中文、可滚动、可搜索/筛选，F12（或 F10）开关。
##
## 设计约束：
## - 面板只占竞技场区域（y 从 126 到 724），不遮住顶部 HUD 与底部按键提示；
## - 打开期间整棵场景树暂停（process_mode=ALWAYS 让自己仍可操作），因此暂停/剧情不会继续战斗；
## - 所有跳转、重置动作都交给 DebugDirector，界面自己不碰存档；
## - 跳转/执行后自动关闭侧边栏，回到原状态（state 从未被界面改动）。
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const DebugDirectorStatic = preload("res://scripts/systems/debug_director.gd")
const PANEL_RECT := Rect2(48, 126, 1184, 598)
const CATEGORIES := [
	{"id": "all", "name": "全部"},
	{"id": "route", "name": "路线"},
	{"id": "chapter", "name": "章节"},
	{"id": "ending", "name": "结局"},
	{"id": "legacy", "name": "旧模式"},
	{"id": "difficulty", "name": "难度"},
	{"id": "combat", "name": "战斗与状态"},
	{"id": "achieve", "name": "成就"},
	{"id": "save", "name": "存档与重置"},
	{"id":"player","name":"玩家"}, {"id":"map_tools","name":"地图机关"}, {"id":"build_tools","name":"构筑"}, {"id":"story_tools","name":"剧情因果"}, {"id":"performance","name":"性能"}, {"id":"time","name":"时间"}
]
var world: Node
var backdrop: ColorRect
var panel: PanelContainer
var title_label: Label
var badge: Label
var search: LineEdit
var category_row: HFlowContainer
var list: VBoxContainer
var scroll: ScrollContainer
var status_label: Label
var danger_row: VBoxContainer
var danger_label: Label
var confirm_button: Button
var selected_category := "all"
var rows: Array[Dictionary] = []
var pending_danger := ""

func setup(controller: Node) -> void:
	world = controller
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop = ColorRect.new()
	backdrop.color = Color(0.01, 0.02, 0.04, 0.62)
	backdrop.size = Vector2(1280, 800)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(backdrop)
	panel = PanelContainer.new()
	panel.position = PANEL_RECT.position
	panel.custom_minimum_size = PANEL_RECT.size
	panel.size = PANEL_RECT.size
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.07, 0.10, 0.97)
	style.border_color = Color("b3323f")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	column.add_child(build_header())
	column.add_child(build_toolbar())
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	list = VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	column.add_child(build_footer())

func build_header() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var strip := ColorRect.new()
	strip.color = Color("b3323f")
	strip.custom_minimum_size = Vector2(6, 30)
	strip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(strip)
	title_label = Label.new()
	title_label.text = "调试侧边栏 · 仅测试（不写真实进度）"
	title_label.add_theme_font_size_override("font_size", 20)
	title_label.add_theme_color_override("font_color", Color("ff9b8d"))
	row.add_child(title_label)
	badge = Label.new()
	badge.add_theme_font_size_override("font_size", 15)
	badge.add_theme_color_override("font_color", Color("ffdf9f"))
	row.add_child(badge)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	row.add_child(make_button("关闭（F12 / Esc）", func(): close_sidebar()))
	return row

func build_toolbar() -> VBoxContainer:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	search = LineEdit.new()
	search.placeholder_text = "搜索：章节名 / 结局 / 模式 / 状态 / 重置…"
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.custom_minimum_size = Vector2(320, 32)
	search.add_theme_font_size_override("font_size", 15)
	search.text_changed.connect(func(_text): apply_filter())
	row.add_child(search)
	category_row = HFlowContainer.new()
	category_row.add_theme_constant_override("separation", 4)
	row.add_child(category_row)
	for entry in CATEGORIES:
		var control := make_button(str(entry.name), func(): select_category(str(entry.id)))
		control.add_theme_font_size_override("font_size", 14)
		control.custom_minimum_size = Vector2(0, 32)
		category_row.add_child(control)
	return row

func build_footer() -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 14)
	status_label.add_theme_color_override("font_color", Color("dfeaf0"))
	row.add_child(status_label)
	row.add_child(make_button("结束调试会话 · 返回标题", func(): end_session()))
	column.add_child(row)
	danger_row = VBoxContainer.new()
	danger_row.add_theme_constant_override("separation", 6)
	danger_label = Label.new()
	danger_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	danger_label.add_theme_font_size_override("font_size", 15)
	danger_label.add_theme_color_override("font_color", Color("ff9b8d"))
	danger_row.add_child(danger_label)
	confirm_button = make_button("我确认：先备份，再清空真实进度", func(): confirm_danger())
	confirm_button.add_theme_font_size_override("font_size", 15)
	danger_row.add_child(confirm_button)
	danger_row.visible = false
	column.add_child(danger_row)
	return column

func make_button(text: String, callback: Callable) -> Button:
	var control := Button.new()
	control.text = text
	control.focus_mode = Control.FOCUS_ALL
	control.add_theme_font_size_override("font_size", 16)
	control.pressed.connect(func():
		if world.state != "quitting":
			world.audio.play_sfx("click", -10)
		callback.call())
	return control

# ---------------------------------------------------------------- 开关

func open() -> void:
	visible = true
	selected_category = "all"
	pending_danger = ""
	danger_row.visible = false
	rebuild()
	search.text = ""
	search.grab_focus()
	world.debug.note("打开调试侧边栏（战斗与剧情已冻结）")
	refresh_status()

func close_sidebar() -> void:
	if not visible:
		return
	visible = false
	world.leave_debug_overlay()

func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.is_action_pressed("debug_menu") or event.keycode == KEY_ESCAPE:
		close_sidebar()
		get_viewport().set_input_as_handled()

# ---------------------------------------------------------------- 列表构建

func select_category(id: String) -> void:
	selected_category = id
	apply_filter()

func apply_filter() -> void:
	var query := search.text.strip_edges().to_lower()
	for row in rows:
		var haystack: String = str(row.title).to_lower() + " " + str(row.subtitle).to_lower() + " " + str(row.tags).to_lower()
		var category_ok: bool = selected_category == "all" or str(row.category) == selected_category
		var query_ok: bool = query == "" or haystack.find(query) >= 0
		(row.node as Control).visible = category_ok and query_ok
	scroll.scroll_vertical = 0
	refresh_status()

func visible_rows() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in rows:
		if (row.node as Control).visible:
			result.append(row)
	return result

func add_row(category: String, title: String, subtitle: String, tags: String, actions: Array) -> void:
	var container := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("0d1a22")
	style.border_color = Color("2c4450")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	container.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	container.add_child(row)
	var text_column := VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 1)
	var name_label := Label.new()
	name_label.text = title
	name_label.add_theme_font_size_override("font_size", 16)
	name_label.add_theme_color_override("font_color", Color("e6eef2"))
	text_column.add_child(name_label)
	if subtitle != "":
		var detail_label := Label.new()
		detail_label.text = subtitle
		detail_label.add_theme_font_size_override("font_size", 13)
		detail_label.add_theme_color_override("font_color", Color("93aec0"))
		detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_column.add_child(detail_label)
	row.add_child(text_column)
	for action in actions:
		var control := make_button(str(action.get("label", "执行")), action.get("callback", func(): pass))
		control.custom_minimum_size = Vector2(104, 30)
		control.add_theme_font_size_override("font_size", 14)
		row.add_child(control)
	list.add_child(container)
	rows.append({"category": category, "title": title, "subtitle": subtitle, "tags": tags, "node": container})

func rebuild() -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	rows.clear()
	build_route_rows()
	build_chapter_rows()
	build_ending_rows()
	build_legacy_rows()
	build_difficulty_rows()
	build_combat_rows()
	build_developer_rows()
	build_achievement_rows()
	build_save_rows()
	apply_filter()

func build_route_rows() -> void:
	for profile in world.data.characters:
		var route := str(profile.id)
		var progress: String = str(world.route_progress_text(route))
		var subtitle: String = str(world.story.route_meta(route).get("subtitle", ""))
		add_row("route", "%s · %s" % [str(profile.name), str(profile.role)], "%s｜%s" % [progress, subtitle], route,
			[{"label": "跳到第一章", "callback": func(): jump_chapter(world.story.current_of_route(route))}])

func build_chapter_rows() -> void:
	for chapter_id in world.story.order:
		var entry: Dictionary = world.story.chapter(chapter_id)
		var objective: Dictionary = entry.get("objective", {})
		var detail := "目标：%s" % kind_label(str(objective.get("kind", "")))
		if entry.has("branch"):
			detail += " · 分支 %s" % {"alone": "独行", "together": "同行"}.get(str(entry.branch), str(entry.branch))
		if not entry.get("choice", {}).get("options", []).is_empty():
			detail += " · 本章含抉择"
		detail += " · %s" % str(entry.get("id", ""))
		var id: String = str(chapter_id)
		add_row("chapter", "%s · %s" % [str(entry.get("route", "")), str(world.story.title_of(id))], detail, "章节 " + id,
			[{"label": "跳转", "callback": func(): jump_chapter(id)}])

func build_ending_rows() -> void:
	for ending in world.data.story.get("endings", []):
		var id := str(ending.get("id", ""))
		var kind: String = str({"complete": "圆满", "quiet": "平淡", "tragedy": "悲剧"}.get(str(ending.get("kind", "")), str(ending.get("kind", ""))))
		add_row("ending", "%s · %s" % [kind, str(ending.get("title", id))], "%s｜%s" % [str(ending.get("subtitle", "")), str(ending.get("route", ""))], "结局 " + id,
			[{"label": "回放结局", "callback": func(): jump_ending(id)}])

func build_legacy_rows() -> void:
	for mode in world.data.modes:
		var id := str(mode.id)
		if id == "chronicle":
			continue
		var detail := str(mode.description)
		var actions: Array = [{"label": "开始", "callback": func(): jump_legacy(id, world.selected_difficulty, 0)}]
		actions.append({"label": "跳到第3幕", "callback": func(): jump_legacy(id, world.selected_difficulty, world.data.stages.size() - 1)})
		if id == "endless":
			actions.append({"label": "第2轮", "callback": func(): jump_legacy(id, world.selected_difficulty, 0, 1)})
		add_row("legacy", "%s · %s" % [str(mode.name), id], detail, "旧模式 " + id, actions)

func build_difficulty_rows() -> void:
	var descriptions := {
		"story": "简单：自动追敌，敌人数值降低，适合看剧情",
		"normal": "复杂：鼠标持续制导，标准敌人数值",
		"nightmare": "炼狱：窄视野 240，落焰锁点，视野边界显示预警方位"
	}
	for id in ["story", "normal", "nightmare"]:
		var key := str(id)
		add_row("difficulty", "难度 · %s" % str(world.director.MODES[key].name), str(descriptions[key]), "难度 " + key,
			[{"label": "切换", "callback": func(): set_difficulty(key)}])

func build_combat_rows() -> void:
	var state_detail := "当前状态：%s" % state_label(world.state)
	for entry in DebugDirectorStatic.combat_actions():
		var id := str(entry.id)
		add_row("combat", str(entry.name), "%s｜%s" % [str(entry.detail), state_detail], "战斗状态 " + id,
			[{"label": "执行", "callback": func(): run_action(id)}])

func build_achievement_rows() -> void:
	var real: Dictionary = world.debug.real_progress_summary()
	var sandbox: Dictionary = world.debug.sandbox_progress_summary()
	add_row("achieve", "真实成就（本机永久）", "已解锁 %s｜存档 %s" % [str(real.achievements), str(real.achievements_path)], "成就 真实",
		[{"label": "打开成就页", "callback": func(): open_achievements()}])
	add_row("achieve", "调试沙盒成就", "已解锁 %s｜调试会话中解锁的成就只写沙盒" % str(sandbox.achievements), "成就 沙盒",
		[{"label": "查看沙盒", "callback": func(): open_achievements()}])
	add_row("achieve", "本会话调试记录", "最近 %d 条：%s" % [world.debug.session_log.size(), "；".join(world.debug.session_log.slice(maxi(0, world.debug.session_log.size() - 3)))], "调试记录",
		[{"label": "刷新", "callback": func(): refresh_all()}])

func build_save_rows() -> void:
	var real: Dictionary = world.debug.real_progress_summary()
	var sandbox: Dictionary = world.debug.sandbox_progress_summary()
	add_row("save", "真实用户进度", "章节记忆 %d · 结局 %d · 回响 %d · 通关 %d · 可恢复备份 %d 份" % [int(real.memories), int(real.endings), int(real.echoes), int(real.victories), int(real.backups)], "存档 真实",
		[{"label": "列出备份", "callback": func(): list_backups()}, {"label": "从备份恢复", "callback": func(): restore_backup()}])
	add_row("save", "调试沙盒存档", "章节记忆 %d · 结局 %d · 回响 %d｜%s" % [int(sandbox.memories), int(sandbox.endings), int(sandbox.echoes), str(sandbox.story_path)], "存档 沙盒",
		[{"label": "重置沙盒", "callback": func(): reset_sandbox()}])
	add_row("save", "重置本局状态", "重新开始当前模式与角色（只影响这一局；沙盒内）", "重置 本局",
		[{"label": "重置本局", "callback": func(): reset_run()}])
	add_row("save", "重置真实用户进度（危险）", "需要二次确认；会先把 story.cfg 与 achievements.cfg 备份到 user://debug-backup/", "重置 真实 危险",
		[{"label": "危险操作…", "callback": func(): arm_danger()}])

# ---------------------------------------------------------------- 动作

func jump_chapter(chapter_id: String) -> void:
	invoke(func(): return world.debug.jump_chapter(chapter_id))

func jump_ending(ending_id: String) -> void:
	invoke(func(): return world.debug.jump_ending(ending_id))

func jump_legacy(mode_id: String, difficulty: String, stage_index: int, cycle: int = 0) -> void:
	invoke(func(): return world.debug.jump_legacy(mode_id, difficulty, stage_index, cycle))

func set_difficulty(difficulty: String) -> void:
	invoke(func(): return world.debug.set_difficulty(difficulty))

func run_action(action_id: String) -> void:
	invoke(func(): return world.debug.run_combat_action(action_id))

func reset_run() -> void:
	invoke(func(): return world.debug.reset_run())

func reset_sandbox() -> void:
	invoke(func(): return world.debug.reset_sandbox())

func restore_backup() -> void:
	invoke(func(): return world.debug.restore_latest_backup())

func list_backups() -> void:
	var backups: Array = world.debug.list_backups()
	world.debug.note("备份（%d）：%s" % [backups.size(), "；".join(backups) if not backups.is_empty() else "暂无"])
	refresh_all()

func open_achievements() -> void:
	invoke(func():
		world.show_achievements()
		return "打开成就页（调试会话内为沙盒成就）")

func end_session() -> void:
	invoke(func():
		world.debug.exit_session()
		world.show_menu()
		return "结束调试会话并返回标题（真实进度未被改动）")

## 危险操作的两步确认：第一次点击只是“武装”，必须再点确认按钮才会执行。
func arm_danger() -> void:
	pending_danger = "clear_real"
	danger_row.visible = true
	danger_label.text = "危险：这会清空真实进度（%s 与 %s）。先自动备份到 user://debug-backup/，可在本页“从备份恢复”。" % [str(world.debug.real_progress_summary().story_path), str(world.debug.real_progress_summary().achievements_path)]
	confirm_button.grab_focus()

func confirm_danger() -> void:
	if pending_danger != "clear_real":
		return
	pending_danger = ""
	danger_row.visible = false
	invoke(func(): return world.debug.clear_real_progress())

func invoke(action: Callable) -> void:
	# 先关掉侧边栏并恢复运行，再执行动作：这样动作里的转场/面板能正常播放。
	world.leave_debug_overlay()
	visible = false
	var result = action.call()
	if result is String and result != "":
		world.ui.toast("调试：" + str(result))
	refresh_all()

func refresh_all() -> void:
	if visible:
		rebuild()

func refresh_status() -> void:
	if not is_instance_valid(world) or world.debug == null:
		return
	var mode := "沙盒（不写真实进度）" if world.debug.session_active else "未开始（打开跳转即进入沙盒）"
	badge.text = "调试会话：%s" % mode
	var shown := visible_rows().size()
	status_label.text = "共 %d 项，当前显示 %d 项｜最近：%s" % [rows.size(), shown, world.debug.last_result]
	status_label.text += "｜真实进度：%s" % str(world.debug.real_progress_summary().achievements)

func state_label(state: String) -> String:
	return {"playing": "战斗中（打开侧边栏时已冻结）", "paused": "暂停", "story": "剧情/章节卡", "menu": "标题", "lost": "失败", "won": "通关", "ending": "结局", "upgrade": "升级面板", "relic": "遗物面板", "shop": "行商", "map": "章节图", "achievements": "成就页", "choice": "抉择", "intermission": "幕间/章节结算", "build": "构筑面板", "debug": "调试"}.get(state, state)

func kind_label(kind: String) -> String:
	return {"survive": "生存", "purge": "肃清", "defend": "守灯", "duel": "决斗"}.get(kind, kind)

func tool_action(command: String) -> void:
	invoke(func(): return world.developer_tools.execute(command))

func build_developer_rows() -> void:
	for pair in [["等级（1～100）","level",100],["经验增量","xp",100000],["灰币增量","gold",100000]]:
		add_row("player",pair[0],"输入精确数值，再点击应用；操作进入独立沙盒",pair[1],[])
		var line: HBoxContainer=rows.back().node.get_child(0)
		var input:=SpinBox.new();input.min_value=1 if pair[1]=="level" else 0;input.max_value=pair[2];input.value=1 if pair[1]=="level" else 100;input.custom_minimum_size=Vector2(110,32)
		line.add_child(input)
		line.add_child(make_button("应用",func(): tool_action(str(pair[1])+":"+str(int(input.value)))))
	add_row("story_tools","设置任意因果Flag","输入英文内部标识，勾选=真；应用后写入调试沙盒","因果 Flag",[])
	var flag_row: HBoxContainer=rows.back().node.get_child(0)
	var flag_input:=LineEdit.new();flag_input.placeholder_text="例如 lan_truth_public";flag_input.max_length=64;flag_input.custom_minimum_size=Vector2(140,32)
	var flag_value:=CheckButton.new();flag_value.text="真";flag_value.button_pressed=true
	flag_row.add_child(flag_input);flag_row.add_child(flag_value)
	flag_row.add_child(make_button("应用",func():
		var id:=flag_input.text.strip_edges()
		if id!="" and not id.contains(":"): tool_action("set_flag:"+id+":"+str(flag_value.button_pressed))))
	var toggles := {"invincible":"无敌", "life":"无限生命", "resource":"无限角色资源", "shield":"无限护盾", "heal":"无限药剂", "bomb":"无限炸弹", "barrier":"无限护盾符", "skill":"无限技能与主动道具", "dash":"无限冲刺", "enemy_invincible":"敌人无敌", "pause_ai":"暂停敌人AI", "freeze":"冻结全场", "collisions":"显示碰撞", "paths":"显示路径", "aggro":"显示锁定/仇恨"}
	for id in toggles:
		add_tool(str(toggles[id])+ (" · 已开" if world.developer_tools.enabled(id) else " · 已关"),"toggle:"+str(id))
	for scale in [.5,1.0,2.0,4.0]: add_tool("模拟速度 "+str(scale)+"倍","speed:"+str(scale))
	for level in [1,10,30,70,100]: add_tool("设置等级 "+str(level),"level:"+str(level))
	for pair in [["经验+100","xp:100"],["灰币+100","gold:100"],["清除负面状态","clean"],["重置玩家","reset"],["清场","clear"],["击杀当前目标/消耗首领一阶段","kill"],["下一幕","next"],["动态封路切换","gate"],["重置地图机关","map_reset"],["完成目标","complete"],["切换武器","switch"],["填满行囊","full"],["清空行囊","empty"],["同伴倒下","ally:down"],["同伴恢复","ally:up"],["商人出现","merchant:on"],["商人离开","merchant:off"]]: add_tool(pair[0],pair[1])
	for kind in world.ENEMY_SCRIPTS:
		add_tool("生成 "+str(kind),"spawn:"+str(kind));add_tool("生成精英 "+str(kind),"elite:"+str(kind))
	for act in range(6): add_tool("跳到第%d幕"%(act+1),"act:"+str(act))
	for event in ["escort","ritual","collapse","rescue","tide"]: add_tool("触发事件 "+event,"event:"+event)
	for id in world.story.flags: add_tool("剧情旗标 "+str(id),"flag:"+str(id))
	for id in world.weapons.catalog: add_tool("获得并装备 "+str(world.weapons.catalog[id].name),"weapon:"+str(id))
	for id in world.weapons.relic_catalog: add_tool("获得遗物 "+str(world.weapons.relic_catalog[id].name),"relic:"+str(id))
	for entry in world.data.items.items: add_tool("获得道具 "+str(entry.name),"item:"+str(entry.id))
	for id in ["ice","fire","shock","wet","ash","black","bleed","frozen"]: add_tool("给当前敌人添加状态 "+id,"status:"+id)
	for id in ["shatter","spread","chain","reverse","blood"]: add_tool("强制元素反应 "+id,"reaction:"+id)
	add_tool("强制恢复音乐","music_recover")
	add_tool("导出最近60秒诊断","diagnostic_export")
	add_row("performance","运行时性能快照",str(world.developer_tools.snapshot()),"性能 FPS 音源 存档",[{"label":"刷新","callback":rebuild}])
func add_tool(title: String, command: String) -> void:
	var kind: String=command.split(":")[0]
	var category: String="combat"
	if kind in ["level","xp","gold","clean","reset"] or (kind=="toggle" and command.split(":")[1] not in ["pause_ai","enemy_invincible","freeze","collisions","paths","aggro"]): category="player"
	if kind in ["act","next","event","gate","map_reset","complete"]: category="map_tools"
	if kind in ["weapon","switch","relic","item","empty","full","status","reaction"]: category="build_tools"
	if kind in ["flag","set_flag","ally","merchant"]: category="story_tools"
	if kind=="speed": category="time"
	if kind in ["music_recover","diagnostic_export"]: category="performance"
	add_row(category,title,"独立调试沙盒；正式成就及统计不记录",command,[{"label":"执行/切换","callback":tool_action.bind(command)}])

var monitor_left:=0.0
func _process(dt: float) -> void:
	if not visible or not is_instance_valid(world.developer_tools): return
	monitor_left-=dt
	if monitor_left>0: return
	monitor_left=.5
	var metrics: Dictionary=world.developer_tools.snapshot()
	status_label.text="FPS %d · 敌人 %d · 弹丸 %d · 掉落 %d · VFX %d · 寻路 %d · 音源 %d · 存档 %d字节 · 幕%d · %.1f倍"%[metrics.FPS,metrics["敌人"],metrics["弹丸"],metrics["掉落"],metrics["特效"],metrics["寻路请求"],metrics["音源"],metrics["存档字节"],metrics["幕"],metrics["速度"]]
	var detail: Dictionary=metrics["诊断"]
	var music: Dictionary=detail.music
	status_label.text+="\n帧 %.1fms · 物理 %.1fms · 内存 %.1fMB · Timer %d / Tween %d · 音源总数 %d"%[detail.frame_ms,detail.physics_engine_ms,float(detail.memory_static_bytes)/1048576,detail.timers,detail.tweens,detail.audio_players]
	status_label.text+="\n%s / %s / 幕%d / 任务 %s · 批量Spawn %.1f秒前 / 切换 %.1f秒前"%[detail.scene,detail.chapter,detail.act,detail.task,(detail.wall_msec-detail.last_bulk_spawn_msec)/1000.0 if detail.last_bulk_spawn_msec>0 else -1.0,(detail.wall_msec-detail.last_transition_msec)/1000.0]
	status_label.text+="\n音乐 %s · %s · %.1fs · %.1fdB · %s · 淡化 %s · 来源 %s"%[music.state,music.track,music.position,music.volume_db,music.bus,str(music.crossfade),music.source]
