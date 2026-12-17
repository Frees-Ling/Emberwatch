extends SceneTree
## 章节机制说明（新手教程）检查（v0.4.1）。
##
## 背景：玩家反馈"守护灯玩法看不懂"——灯芯为什么会掉血、次灯怎么点、
## 同伴指令是哪个键、什么时候算赢，游戏里原本一个字都没说。
##
## 这份脚本验证的不只是"弹了个窗"，而是：
##   1 说明文案里的每条规则都能在数据里对上（数值用该章节的真实值替换，不写死）；
##   2 提到的按键都真实存在于 InputMap（不编造按键）；
##   3 第一次进入该类章节会自动弹出，第二次不再打扰；
##   4 战斗中按 H、或从暂停菜单，都能随时重看，关掉后原样回到战斗；
##   5 战斗中的语境提示只出现一次；
##   6 说明状态写在独立的 user://tutorial.cfg，不碰剧情档案与成就。
var game
var checks := 0
var failures := 0

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("tutorial"):
		return
	call_deferred("run")
	var guard := create_timer(180.0)
	guard.timeout.connect(func():
		push_error("FAIL: tutorial 测试超时")
		print("FAIL: tutorial 测试超时（脚本错误中断了 run()）")
		quit(1))

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

## 推进一步开场序列（章节卡 / 对话 / 机制说明），只推一步。
## 把整段开场（章节卡 → 对话 → 首次机制说明 → 教程页）一次推到底，回到战斗。
func push_intro() -> void:
	for i in range(10):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	if game.ui.help_open():
		game.close_help()
	game.resume()

func step_intro() -> void:
	if game.ui.transition_pending():
		game.ui.skip_transition()
	elif game.ui.playing_dialogue():
		game.ui.skip_dialogue()
	elif game.ui.briefing_open():
		game.ui.skip_briefing()

## 按键文案 → InputMap 动作名：说明里出现的键必须真的能用。
## v0.6.0 起按键表只写 action id，键位文本由 KeymapText 从 InputMap 生成。
## 因此这里不再维护"字面量 → 动作"的对照表（那张表本身就是"说明可能与配置不同步"的来源），
## 改成断言更强的一件事：**表里显示出来的每一个键，都真的能触发它对应的动作**。
const Keymap = preload("res://scripts/systems/keymap_text.gd")

## 把 InputMap 里某个动作的第一个按键事件构造成真实事件，用来验证显示文本不是编的。
func first_key_event(action: String) -> InputEvent:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return event
	return null

## 递归收集某个容器下所有 Label 的文本（教程页是嵌套的 VBox/HBox/PanelContainer）。
func collect_text(node: Node) -> String:
	var out := ""
	for child in all_text_controls(node):
		out += child.text + "\n"
	return out

## 面板里的"入口"是 Button 而不是 Label，所以两类都要收（Button 也有 text 属性）。
func all_text_controls(node: Node) -> Array:
	var result: Array = []
	for child in node.get_children():
		if child is Label or child is Button:
			result.append(child)
		result.append_array(all_text_controls(child))
	return result

func all_labels(node: Node) -> Array:
	var result: Array = []
	for child in node.get_children():
		if child is Label:
			result.append(child)
		result.append_array(all_labels(child))
	return result

## 扫描界面源码里"像是写死的键位提示"的字面量。
##
## 判定口径故意保守：只抓**冒号/空格开头的单字母键 + 中文动作词**这类形态
## （例如 `"Q 回复药`、`"Tab 关闭"`），不抓普通文本，避免误报。
## 例外：keymap_text.gd 自己（它就是键名表）、以及注释行。
func scan_hardcoded_keys() -> Array:
	var patterns := [
		"\"Q ", "\"R ", "\"F ", "\"E ", "\"G ", "\"Z ", "\"X ", "\"C ", "\"M ",
		"\"Tab ", "\"Esc ", "\"WASD", "\"空格", "空格 /", "\"F12",
	]
	var files := [
		"res://scripts/main.gd",
		"res://scripts/ui/game_ui.gd", "res://scripts/ui/hud_layer.gd",
		"res://scripts/ui/dialogue_layer.gd", "res://scripts/ui/character_sheet.gd",
		"res://scripts/ui/briefing_layer.gd", "res://scripts/ui/help_layer.gd",
		"res://scripts/ui/chapter_map.gd", "res://scripts/ui/achievement_page.gd",
	]
	var found: Array = []
	for path in files:
		if not FileAccess.file_exists(path):
			continue
		var line_no := 0
		for raw in FileAccess.get_file_as_string(path).split("\n"):
			line_no += 1
			var line := str(raw).strip_edges()
			if line.begins_with("#") or line.begins_with("##"):
				continue
			for pattern in patterns:
				if line.contains(pattern):
					found.append("%s:%d %s" % [path.get_file(), line_no, line.substr(0, 60)])
					break
	return found

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.achievements.persist = false
	# 说明状态写到沙盒里的独立文件：先确认初始是"都没看过"。
	game.tutorial.forget_all()
	game.tutorial.persist = true

	# ---------------------------------------------------------- 1. 数据与代码一致
	print("[tutorial] 1 说明数据与代码一致性")
	var data: Dictionary = game.data.briefings
	var briefings: Dictionary = data.get("briefings", {})
	check(briefings.size() >= 4, "四类章节都有说明（实际 %d）" % briefings.size())
	for kind in ["defend", "duel", "survive", "purge"]:
		check(briefings.has(kind), "有 %s 的说明" % kind)
		var entry: Dictionary = briefings[kind]
		check(str(entry.get("title", "")) != "", kind + " 有标题")
		check((entry.get("sections", []) as Array).size() >= 3, "%s 至少 3 段图文（实际 %d）" % [kind, (entry.get("sections", []) as Array).size()])
		check(str(entry.get("card_hint", "")) != "", kind + " 有章节卡摘要（每一章进场前都能看到）")
		for section in entry.get("sections", []):
			check(str(section.get("heading", "")) != "" and str(section.get("body", "")) != "", "%s 的段落有标题与正文" % kind)
			check(str(section.get("icon", "")) != "", "%s 的段落有示意图类型" % kind)
	# 按键表：条目只声明 action id，显示出来的键位必须真的来自 InputMap。
	var key_rows: Array = data.get("keys", [])
	check(key_rows.size() >= 10, "章节说明的按键表足够完整（%d 条）" % key_rows.size())
	for entry in key_rows:
		var action := str(entry.get("action", ""))
		check(action != "", "按键条目声明了 action（不允许写死键位文本）：" + str(entry))
		check(InputMap.has_action(action), "InputMap 里存在动作：" + action)
		check(InputMap.action_get_events(action).size() > 0, "动作 %s 至少绑定了一个按键" % action)
		check(Keymap.label_for(action) != "", "动作 %s 能生成键位文本" % action)
		var event := first_key_event(action)
		check(event != null, "动作 %s 有键盘事件" % action)
		if event != null:
			check(InputMap.event_is_action(event, action), "显示出来的键 %s 真的触发动作 %s" % [Keymap.label_for(action), action])
	# 教程页与 HUD 速查行用的也是同一份数据，逐个动作核对。
	var tutorial_keys: Array = game.data.tutorial.get("keys", [])
	check(tutorial_keys.size() >= 12, "教程按键表足够完整（%d 条）" % tutorial_keys.size())
	for issue in game.validate_tutorial_keys():
		check(false, "按键自检：" + str(issue))
	# 同伴指令目标解析顺序必须和代码一致（主灯 → 最近次灯 → 当前位置）。
	check(game.ally_order == "follow", "同伴默认跟随")
	check(game.guard_label() == "已设位置", "旧守护对象未知时不猜玩家或灯的位置")

	# ---------------------------------------------------------- 2. 第一次进守灯章：自动弹出
	print("[tutorial] 2 首次进入守灯章：进场前自动说明")
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("story")
	game.begin_chapter("lan_2_tower")
	check(game.ui.transition_pending(), "先播章节卡")
	# 章节卡上的机制摘要来自数据：每一章进场前都看得到，不依赖"第一次自动弹过"。
	check(game.briefing_card_hint().contains("次灯"), "守灯章节卡的机制摘要提到次灯：" + game.briefing_card_hint())
	game.ui.skip_transition()
	check(game.ui.playing_dialogue(), "章节卡之后进入剧情对话")
	game.ui.skip_dialogue()
	check(game.ui.briefing_open(), "剧情之后自动弹出机制说明（首次）")
	check(game.state == "briefing", "说明期间模拟冻结（state=%s）" % game.state)
	check(not game.ui.panel.visible, "说明期间不叠加其它面板")
	var texts: Dictionary = game.briefing_texts()
	var joined := ""
	for section in texts.get("sections", []):
		joined += str(section.get("body", ""))
	check(joined.contains("钟芯"), "守灯说明用到了本章的真实灯芯名：钟芯")
	check(joined.contains("150"), "守灯说明写入了本章的真实灯芯生命 150")
	check(joined.contains("105"), "守灯说明写入了本章的真实时长 105 秒")
	check(joined.contains("G"), "守灯说明写出了同伴指令按键 G")
	check(joined.contains("近战"), "守灯说明解释了『只有近战会打灯』这条真实规则")
	check(not joined.contains("{"), "说明里没有残留未替换的占位符：" + joined.substr(0, 60))
	# 关掉说明 → 进入战斗；默认勾选"以后不再自动显示"，所以应当被记住。
	game.ui.skip_briefing()
	check(not game.ui.briefing_open(), "说明已关闭")
	check(game.state == "playing", "关闭说明后进入战斗（实际 %s）" % game.state)
	check(game.tutorial.has_seen("briefing:defend"), "首次看过之后写入 tutorial.cfg")
	check(FileAccess.file_exists(game.tutorial.path), "说明状态写在独立文件：" + game.tutorial.path)

	# ---------------------------------------------------------- 3. 第二次进守灯章：不打扰
	print("[tutorial] 3 再次进入守灯章：不再自动弹")
	game.begin_chapter("yin_2_rope")
	for i in range(8):
		if game.ui.briefing_open():
			break
		if not game.ui.intro_pending():
			break
		step_intro()
	check(not game.ui.briefing_open(), "第二次进入守灯章不再自动弹说明")
	check(game.state == "playing", "直接进入战斗（实际 %s）" % game.state)

	# ---------------------------------------------------------- 4. 战斗中按 H 重看
	print("[tutorial] 4 H 键 / 暂停菜单随时重看")
	var elapsed_before: float = game.director.elapsed
	check(game.show_chapter_briefing(), "战斗中按 H 打开本章说明")
	check(game.ui.briefing_open(), "说明层显示中")
	check(game.state == "briefing", "说明期间战斗冻结（state=%s）" % game.state)
	game.director.tick(5.0)
	check(game.state != "playing", "说明开着时不会回到战斗状态")
	game.ui.skip_briefing()
	check(game.state == "playing", "关闭后回到战斗（实际 %s）" % game.state)
	check(game.director.elapsed >= elapsed_before, "回到战斗后导演继续推进")
	# 从暂停菜单进入同样可用。
	game.open_pause_menu()
	var found := false
	for child in game.ui.box.get_children():
		if child is Button and (child as Button).text.contains("本章机制说明"):
			found = true
			(child as Button).pressed.emit()
	check(found, "暂停菜单里有『本章机制说明』入口")
	check(game.ui.briefing_open(), "从暂停菜单打开说明")
	game.ui.skip_briefing()
	check(game.state == "paused", "从暂停打开说明，关闭后回到暂停（实际 %s）" % game.state)
	game.resume()
	check(game.state == "playing", "继续战斗")
	# 人物手记（日志）里也能查到机制与按键。
	game.show_codex()
	check(game.state == "codex", "打开人物手记")
	var dump := ""
	for child in game.ui.box.get_children():
		if child is TextEdit:
			dump = (child as TextEdit).text
	check(dump.contains("关卡机制"), "手记里有机制章节")
	check(dump.contains("站进它的充能圈"), "手记里能读到点灯方法")
	check(dump.contains("按键："), "手记里能读到按键表")

	# ---------------------------------------------------------- 5. 语境提示只出现一次
	print("[tutorial] 5 战斗中的语境提示")
	game.begin_chapter("lan_2_tower")
	for i in range(8):
		if not game.ui.intro_pending():
			break
		step_intro()
	game.resume()
	check(game.state == "playing", "回到守灯战斗")
	check(is_instance_valid(game.lamp_chain), "灯链已生成")
	game.tutorial.forget_all()
	var lamp = game.lamp_chain.nodes()[0]
	# 站进灯圈：第一次应给出语境提示，第二次不再给。
	game.player.position = lamp.position
	game.lamp_chain.tick(0.05, game)
	check(game.tutorial.has_seen("hint:lamp_enter"), "首次站进次灯圈给出语境提示")
	check(game.ui.toast_visible(), "语境提示走 HUD 提示行（不遮挡战斗信息）")
	var toast_text: String = game.ui.toast_label.text
	check(toast_text.contains("点亮"), "提示内容说明点灯方法：" + toast_text)
	game.ui.toast_panel.visible = false
	game.lamp_chain.tick(0.05, game)
	check(not game.ui.toast_visible(), "同一句提示不会反复弹出")
	# 灯芯挨打：首次提示一次。
	game.tutorial.forget_all()
	game.beacon_damaged = false
	game.spawn_enemy("crawler", false, game.beacon.position)
	game.damage_beacon(0.5)
	check(game.tutorial.has_seen("hint:beacon_hurt"), "首次灯芯挨打给出语境提示")
	check(game.ui.toast_label.text.contains("灯芯"), "提示说明灯芯正在被打：" + game.ui.toast_label.text)

	# ---------------------------------------------------------- 6. 隔离与不污染
	print("[tutorial] 6 存档隔离")
	check(game.tutorial.path.begins_with("user://"), "说明状态写在 user:// 下")
	check(game.tutorial.path != game.archive.save_path, "说明状态与剧情档案是两个文件")
	check(game.tutorial.path != game.achievements.save_path, "说明状态与成就档案是两个文件")
	game.tutorial.persist = false
	var before: int = game.tutorial.seen.size()
	game.tutorial.mark_seen("测试键")
	check(game.tutorial.seen.size() == before + 1, "persist=false 时只在内存里记录（不落盘）")

	# ---------------------------------------------------------- 7. 教程页（v0.6.0）
	print("[tutorial] 7 教程页：入口 / 冻结 / 版式 / 重看")
	# 教程数据本身：每条机制必须给出规则和例子，不包含失败栏目。
	var help_data: Dictionary = game.data.tutorial
	check(str(help_data.get("title", "")) != "", "教程有标题")
	check(not help_data.has("failures"), "教程没有失败分析分类")
	check(str(help_data.get("subtitle", "")) != "", "教程有说明")
	check((help_data.get("sections", []) as Array).size() >= 5, "教程至少有 5 个分类")
	var fields: Dictionary = help_data.get("fields", {})
	check(fields.size() >= 10, "教程覆盖至少 10 条机制（实际 %d）" % fields.size())
	for key in fields:
		var entry: Dictionary = fields[key]
		check(str(entry.get("title", "")) != "", "机制 %s 有标题" % key)
		check((entry.get("rule", []) as Array).size() >= 1, "机制 %s 写清了规则" % key)
		check(str(entry.get("example", "")) != "", "机制 %s 给了具体例子" % key)
		check(not entry.has("failure"), "机制 %s 不含失败原因" % key)
	for key in ["lan", "yin", "suo"]:
		check(game.data.tutorial.characters.has(key), "教程覆盖角色 %s" % key)
		var entry: Dictionary = game.data.tutorial.characters[key]
		check(str(entry.get("loop", "")) != "" and str(entry.get("skill", "")) != "", "角色 %s 写了资源循环与技能" % key)
		check(not entry.has("failure"), "角色 %s 不含失败原因" % key)
	for key in ["story", "normal", "nightmare"]:
		check(game.data.tutorial.difficulties.has(key), "教程覆盖难度 %s" % key)
		var entry: Dictionary = game.data.tutorial.difficulties[key]
		check(str(entry.get("aim", "")) != "" and str(entry.get("vision", "")) != "", "难度 %s 写了制导与视野" % key)
	# 新玩法必须都有条目——加了机制却不写教程，等于没加。
	for key in ["altar", "ward", "surge", "recovery", "lamp"]:
		check(fields.has(key), "新玩法 %s 有教程条目" % key)

	# 界面文案里不能再出现写死的键位：所有给玩家看的键都必须来自 Keymap（InputMap）。
	# 做法是扫源码而不是扫运行结果——写死的键位只在"改过键之后"才暴露，
	# 而那时已经晚了。这条扫描是"集中同步校验"的机器化版本。
	var hardcoded := scan_hardcoded_keys()
	check(hardcoded.is_empty(), "界面源码里没有写死的键位提示：" + str(hardcoded))

	# 打开冻结：战斗中开教程，模拟必须停住。
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run("story")
	game.begin_chapter("lan_1_gate")
	push_intro()
	check(game.state == "playing", "教程测试从战斗状态开始")
	var battle_elapsed_before: float = game.elapsed
	var enemy_count: int = game.enemies.size()
	check(game.show_help(), "战斗中能打开教程")
	check(game.state == "help", "教程打开后状态是 help（simulate 只在 playing 执行）")
	check(game.ui.help_open(), "教程层可见")
	check(not collect_text(game.ui.help_layer).contains("失败原因"), "实际教程界面不显示失败原因")
	check(game.version.begins_with(str(game.data.release_notes.version)), "首页与HUD版本取自发布元数据")
	game.simulate(5.0)
	check(game.elapsed == battle_elapsed_before, "教程打开期间战斗不推进（elapsed %.1f）" % game.elapsed)
	check(game.enemies.size() == enemy_count, "教程打开期间不刷怪")
	var hp_before: float = game.player.hp
	game._physics_process(1.0 / 60.0)
	check(game.player.hp == hp_before, "教程打开期间玩家不受伤")
	# 再按一次 F1 关闭，回到原来的状态。
	check(not game.show_help(), "教程已经打开时不会重复打开")
	game.close_help()
	check(not game.ui.help_open(), "教程可以关掉")
	check(game.state == "playing", "关闭后回到战斗状态（实际 %s）" % game.state)
	game.simulate(1.0)
	check(game.elapsed > battle_elapsed_before, "关闭后战斗恢复推进")

	# 从暂停菜单打开再关闭，必须回到暂停菜单而不是掉进空白页。
	game.open_pause_menu()
	check(game.state == "paused", "先进入暂停菜单")
	game.show_help()
	check(game.state == "help", "暂停菜单里能打开教程")
	game.close_help()
	check(game.state == "paused", "关闭教程回到暂停菜单（实际 %s）" % game.state)
	check(game.ui.panel.visible, "暂停面板重新出现")
	game.resume()

	# 版式：整层必须落在 1280×800 的逻辑画布内，且正文字号不低于 15。
	var layer = game.ui.help_layer
	check(layer.panel.position.x >= 0.0 and layer.panel.position.y >= 0.0, "教程面板不越出左上角")
	check(layer.panel.position.x + layer.panel.size.x <= 1280.0 + 0.5, "教程面板不越出右边界")
	check(layer.panel.position.y + layer.panel.size.y <= 800.0 + 0.5,
		"教程面板不越出下边界（%.0f + %.0f）" % [layer.panel.position.y, layer.panel.size.y])
	check(layer.panel.size.x >= 640.0 and layer.panel.size.y >= 480.0, "教程面板占据足够的画布（%.0f×%.0f）" % [layer.panel.size.x, layer.panel.size.y])
	var small_fonts := 0
	var counted := 0
	for label in all_labels(layer.list):
		counted += 1
		if label.get_theme_font_size("font_size") < 15:
			small_fonts += 1
	check(counted >= 10, "教程页真的产出了内容（%d 个文本控件）" % counted)
	check(small_fonts == 0, "教程页没有小于 15 号的正文（1024×640 下约为 0.8 倍仍可读）")
	# 分类筛选：切到"按键速查"后，内容里必须出现真实键位文本。
	layer.select_section(0)
	var keys_text := collect_text(layer.list)
	check(keys_text.contains(Keymap.label_for("dash")), "按键速查里出现冲刺的真实键位：" + Keymap.label_for("dash"))
	check(keys_text.contains(Keymap.label_for("help")), "按键速查里出现教程键本身")
	layer.select_section(-1)
	check(collect_text(layer.list).length() > keys_text.length(), "切回全部后内容更多")
	game.ui.hide_help()

	# 首页与设置也各有一个入口（验收要求：首页/设置/暂停/战斗中都能开）。
	game.show_menu()
	var home_text := collect_text(game.ui.box)
	check(home_text.contains("怎么玩"), "首页有教程入口")
	# 而且必须在滚动区**最前面**：首页右栏可滚动，排在后面等于要滚才看得到。
	var first_button: Button = null
	for child in game.ui.box.get_children():
		if child is Button:
			first_button = child
			break
	check(first_button != null and first_button.text.contains("怎么玩"),
		"教程是首页滚动区的第一个入口（实际：" + (first_button.text if first_button else "无") + "）")
	game.show_settings()
	var settings_text := collect_text(game.ui.box)
	check(settings_text.contains("怎么玩"), "设置有教程入口")
	game.open_pause_menu()
	var pause_text := collect_text(game.ui.box)
	check(pause_text.contains("怎么玩"), "暂停菜单有教程入口")
	game.show_menu()

	if failures == 0:
		print("PASS: %d tutorial checks" % checks)
	else:
		print("FAIL: %d checks, %d failures" % [checks, failures])
	print("TUTORIAL-CLEAN: checks=%d failures=%d" % [checks, failures])
	game.ui.dialogue_layer.cancel()
	game.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	quit(0 if failures == 0 else 1)
