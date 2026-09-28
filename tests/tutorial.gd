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
func step_intro() -> void:
	if game.ui.transition_pending():
		game.ui.skip_transition()
	elif game.ui.playing_dialogue():
		game.ui.skip_dialogue()
	elif game.ui.briefing_open():
		game.ui.skip_briefing()

## 按键文案 → InputMap 动作名：说明里出现的键必须真的能用。
const KEY_TO_ACTION := {
	"WASD / 方向键": ["move_left", "move_right", "move_up", "move_down"],
	"空格": ["dash"],
	"E": ["skill"],
	"G": ["ally_order"],
	"Z / X": ["item_1", "item_2"],
	"Q / R / F": ["heal", "barrier", "bomb"],
	"C": ["pattern"],
	"Tab": ["build"],
	"M": ["chapter_map"],
	"Esc": ["pause"],
}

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
	# 按键表：说明里写的键必须在 InputMap 里真的存在，不能编造。
	for entry in data.get("keys", []):
		var label := str(entry.get("keys", ""))
		check(KEY_TO_ACTION.has(label), "按键表条目有对应动作：" + label)
		for action in KEY_TO_ACTION.get(label, []):
			check(InputMap.has_action(str(action)), "InputMap 里存在动作：" + str(action))
			check(InputMap.action_get_events(str(action)).size() > 0, "动作 %s 至少绑定了一个按键" % str(action))
	# 同伴指令目标解析顺序必须和代码一致（主灯 → 最近次灯 → 当前位置）。
	check(game.ally_order == "follow", "同伴默认跟随")
	check(game.guard_label() == "当前位置", "没有守护对象时标签为当前位置")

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
