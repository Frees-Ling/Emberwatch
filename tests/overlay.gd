extends SceneTree
## 遮罩层返回回归（v0.4.1 发现、v0.5.0 修复的阻断缺陷）。
##
## 用户报告：最终结算页点"查看章节图 · 因果账本"（印记）后返回**卡死**。
## 实际代码路径：show_map() 会 ui.panel.hide()，而 close_map() 只处理 menu 与 paused 两种 state，
## ending 没有恢复路径——章节图关掉了、结局面板也没回来，页面停在空白，按钮全部失效。
##
## 这份脚本按"先复现再修复"的顺序写：每条断言在旧代码上都会失败（见 docs/qa/测试与试玩.md 的记录）。
## 覆盖：结局页 / 失败页 / 暂停 / 战斗中 / 标题页 打开章节图再返回，
## 以及"返回后按钮仍可用、不重复发奖励、不重复写档案、可反复开关"。
var game
var checks := 0
var failures := 0

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("overlay"):
		return
	call_deferred("run")
	var guard := create_timer(120.0)
	guard.timeout.connect(func():
		push_error("FAIL: overlay 测试超时")
		print("FAIL: overlay 测试超时（脚本错误中断了 run()）")
		quit(1))

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

## 面板上的全部按钮：行动按钮挂在页脚的 HBoxContainer 里，所以要多找一层。
func all_buttons() -> Array:
	var result: Array = []
	for container in [game.ui.box, game.ui.footer]:
		for child in container.get_children():
			if child is Button:
				result.append(child)
			elif child is Container:
				for sub in (child as Container).get_children():
					if sub is Button:
						result.append(sub)
	return result

## 面板上可见按钮的文案（用于断言"按钮回来了、还能用"）。
func button_texts() -> Array[String]:
	var result: Array[String] = []
	for node in all_buttons():
		if (node as Button).is_visible_in_tree():
			result.append((node as Button).text)
	return result

## 真的按下去：走 Button.pressed → 点击音效 → 回调 这条真实路径。
func press_button(fragment: String) -> bool:
	for node in all_buttons():
		var button := node as Button
		if button.is_visible_in_tree() and button.text.contains(fragment):
			button.pressed.emit()
			return true
	return false

func has_button(fragment: String) -> bool:
	for text in button_texts():
		if text.contains(fragment):
			return true
	return false

func panel_visible() -> bool:
	return game.ui.panel.visible and game.ui.panel.is_visible_in_tree()

## 档案与成就的"可见状态"快照：用来证明重画不会重复结算。
func save_snapshot() -> Dictionary:
	return {
		"victories": game.archive.victories,
		"endings": game.archive.endings.duplicate(),
		"echoes": game.archive.echoes.duplicate(),
		"memories": game.archive.memories.size(),
		"unlocked": game.achievements.unlocked_ids.duplicate(),
		"progress": game.achievements.progress.duplicate(),
	}

## 控件在画布坐标系里的矩形：沿父链累加 position（容器在隐藏状态下不排序子节点，
## 用 get_global_rect() 会拿到未布局的最小尺寸）。
func canvas_rect(control: Control) -> Rect2:
	var origin := Vector2.ZERO
	var node: Node = control
	while node is Control:
		origin += (node as Control).position
		node = node.get_parent()
	return Rect2(origin, control.size)

## 行动按钮必须固定在可见区：不能落在滚动区里，也不能被面板裁掉。
##
## 这里刻意分三层断言，因为它们各自能独立失败（真实验收各抓到过一次）：
##   1. 不在滚动区里——旧版按钮排在因果账本后面，要滚动才看得见；
##   2. 完整落在面板内——面板改矮后页脚可能被摆到面板外面（y 超出下沿）；
##   3. 按钮之间有真实尺寸且互不重叠——容器没把尺寸下发时，所有按钮会重叠在 (0,0)，
##      这种状态**同时满足**上面两条断言，只有单独量重叠才抓得到。
func check_actions_visible(label: String) -> void:
	var panel_rect := canvas_rect(game.ui.panel)
	var scroll_rect := canvas_rect(game.ui.scroll)
	var names: Array[String] = []
	var rects: Array[Rect2] = []
	for node in all_buttons():
		var button := node as Button
		if not button.is_visible_in_tree():
			continue
		var rect := canvas_rect(button)
		names.append(button.text.substr(0, 12))
		rects.append(rect)
		check(not scroll_rect.encloses(rect),
			"%s：按钮『%s』不在滚动区里（滚动区 %s，按钮 %s）" % [label, names[-1], str(scroll_rect), str(rect)])
		check(panel_rect.encloses(rect),
			"%s：按钮『%s』完整落在面板内（面板 %s / 按钮 %s）" % [label, names[-1], str(panel_rect), str(rect)])
		check(rect.end.y <= 800.0, "%s：按钮『%s』在屏幕内（下沿 %.0f）" % [label, names[-1], rect.end.y])
	check(rects.size() >= 2, "%s：至少找到 2 个行动按钮（实际 %d）" % [label, rects.size()])
	for i in range(rects.size()):
		check(rects[i].size.x >= 60.0 and rects[i].size.y >= 40.0,
			"%s：按钮『%s』被真实量过尺寸（%.0f×%.0f）" % [label, names[i], rects[i].size.x, rects[i].size.y])
		for j in range(i + 1, rects.size()):
			check(not rects[i].intersects(rects[j]),
				"%s：按钮『%s』与『%s』不重叠（%s / %s）" % [label, names[i], names[j], str(rects[i]), str(rects[j])])

func open_and_close_map(label: String, expect_state: String) -> void:
	var before := save_snapshot()
	check(press_button("章节图"), label + "：结局/面板上的『章节图』按钮可用")
	check(game.state == "map", label + "：打开后进入 map 状态（实际 %s）" % game.state)
	check(game.ui.map_open(), label + "：章节图真的显示了")
	check(not panel_visible(), label + "：打开章节图时原面板让位")
	game.close_map()
	check(game.state == expect_state, label + "：返回后回到 %s（实际 %s）" % [expect_state, game.state])
	check(not game.ui.map_open(), label + "：章节图已关闭")
	check(panel_visible(), label + "：返回后原面板**必须**重新出现（旧版这里是空白页）")
	var after := save_snapshot()
	check(before == after, label + "：开关章节图不会重复结算（档案/成就一致）")

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements.persist = false

	# ---------------------------------------------------------- 1. 先走到结局页
	print("[overlay] 1 结局页 → 章节图 → 返回")
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("story")
	# 用与玩家一致的路径把岚线走完，抵达一个真实结局（不写档）。
	var chapter: String = game.story.start_route("lan")
	var final_ending: Dictionary = {}
	for option in ["carry_mi", "speak_truth", "trust_yin", "keep_memory", "open_gate", "share_ember"]:
		game.story.begin(chapter)
		game.story.finish_chapter(chapter, {"ally_alive": true})
		if game.story.has_choice(chapter):
			game.story.choose(chapter, option, {"ally_alive": true})
		var moved: Dictionary = game.story.advance(chapter)
		chapter = str(moved.next)
		if not moved.ending.is_empty():
			final_ending = moved.ending
		if chapter == "":
			break
	check(not final_ending.is_empty(), "走到一个真实结局：" + str(final_ending.get("id", "")))
	game.show_ending(final_ending)
	check(game.state == "ending", "进入结局页")
	check(panel_visible(), "结局页显示中")
	var ending_buttons := button_texts()
	check(ending_buttons.size() >= 3, "结局页至少 3 个按钮（实际 %d）" % ending_buttons.size())
	check(has_button("章节图"), "结局页有『章节图 · 因果账本』按钮")
	var ending_id := str(final_ending.get("id", ""))

	# 记录结局页建立时的结算结果
	var recorded_victories: int = game.archive.victories
	var recorded_endings: int = game.archive.endings.size()
	check(str(ending_id) in game.archive.endings, "结局已写入档案：" + ending_id)

	# 反复开关三次：旧代码第一次返回就卡死，第三次还能用才算真的修好。
	for i in range(3):
		open_and_close_map("结局页第 %d 次" % (i + 1), "ending")
	check(game.archive.victories == recorded_victories, "反复开关不会重复累计通关次数")
	check(game.archive.endings.size() == recorded_endings, "反复开关不会重复记录结局")
	check(has_button("重走这条线"), "返回后『重走这条线』按钮仍可用")
	check(has_button("切换角色"), "返回后『切换角色』按钮仍可用")
	check(has_button("章节图"), "返回后『章节图』按钮仍可用")
	# 按钮必须在第一屏可见：因果账本再长也不能把按钮推到滚动区底部。
	check_actions_visible("结局页")

	# ---------------------------------------------------------- 2. 返回后按钮真的能按
	print("[overlay] 2 返回后按钮可用性")
	check(press_button("章节图"), "再次点开章节图")
	check(game.state == "map", "第二次进入 map")
	game.close_map()
	check(game.state == "ending" and panel_visible(), "第二次返回仍恢复结局页")
	# 从结局页返回标题，再从标题打开章节图并返回。
	check(press_button("切换角色"), "结局页『切换角色』可用")
	check(game.state == "menu", "回到标题页（实际 %s）" % game.state)
	check(press_button("档案与设置"),"标题页可进入档案")
	check(press_button("章节图"), "标题档案页可打开章节图")
	check(game.state == "map", "标题页打开后进入 map")
	game.close_map()
	check(game.state == "menu" and panel_visible(), "标题页返回后恢复标题页")
	# 重走这条线：结局页的第三个按钮必须真的能开新一局。
	game.show_ending(final_ending)
	check(press_button("重走这条线"), "结局页『重走这条线』可用")
	check(game.state != "ending", "重走后离开结局页（实际 %s）" % game.state)
	check(game.story.current != "", "重走后新一局已经开始：" + game.story.current)

	# ---------------------------------------------------------- 3. 失败页 → 章节图 → 返回
	print("[overlay] 3 失败页 → 章节图 → 返回")
	game.begin_chapter("lan_1_gate")
	# 开场序列：章节卡 → 对话 →（首次）机制说明，一次推到底。
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()
	check(game.state == "playing", "进入战斗")
	game.chronicle_failed("任务失败", "测试用失败")
	check(game.state == "lost", "进入失败页（实际 %s）" % game.state)
	check(has_button("重燃本章"), "失败页有『重燃本章』")
	check(has_button("章节图"), "失败页有『章节图』")
	open_and_close_map("失败页", "lost")
	check(has_button("重燃本章"), "返回后『重燃本章』仍可用")
	check_actions_visible("失败页")

	# ---------------------------------------------------------- 4. 暂停 / 战斗中 / 设置
	print("[overlay] 4 暂停与战斗中的章节图往返")
	game.begin_chapter("lan_1_gate")
	# 开场序列：章节卡 → 对话 →（首次）机制说明，一次推到底。
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()
	check(game.state == "playing", "再次进入战斗")
	game.open_pause_menu()
	check(game.state == "paused", "打开暂停")
	open_and_close_map("暂停页", "paused")
	check(has_button("继续"), "返回后『继续』仍可用")
	# 从战斗中直接按 M 打开章节图（真实按键路径）
	game.resume()
	check(game.state == "playing", "回到战斗")
	game.show_map()
	check(game.state == "map", "战斗中打开章节图")
	game.close_map()
	check(game.state == "playing", "返回后回到战斗（实际 %s）" % game.state)
	check(not panel_visible(), "战斗状态不该弹出面板")

	# ---------------------------------------------------------- 5. 成就页往返
	print("[overlay] 5 成就页与章节图互跳")
	game.show_ending(final_ending)
	check(press_button("章节图"), "结局页开章节图")
	check(game.state == "map", "在 map")
	game.close_map()
	check(game.state == "ending", "回到结局页")
	game.show_achievements()
	check(game.state == "achievements", "打开成就页")
	game.ui.achievement_layer.close()
	check(game.state == "ending", "成就页返回结局页（实际 %s）" % game.state)
	check(panel_visible(), "成就页返回后结局面板还在")
	# 遮罩互相跳转时，恢复点不能被覆盖成 map/achievements
	game.show_map()
	game.close_map()
	check(game.state == "ending", "遮罩互跳后仍然回到结局页")

	# ---------------------------------------------------------- 6. 章节图右栏排版
	# 真实截图抓到过：「……共 N 条」那一行画完没有推进 y，「人物关系」的标题压在这一行上。
	# 右栏是程序绘制的，控件断言管不到，所以把位置抽成纯函数 right_column() 直接量。
	print("[overlay] 6 章节图右栏排版")
	var map_script := load("res://scripts/ui/chapter_map.gd")
	var box_h: float = map_script.LEDGER_RECT.size.y
	for probe in [[0, 4, 3], [5, 4, 3], [10, 4, 3], [11, 4, 3], [15, 4, 3], [20, 4, 3], [40, 4, 3], [15, 0, 0], [12, 2, 1]]:
		var ledger_lines: int = probe[0]
		var relations: int = probe[1]
		var endings: int = probe[2]
		var plan: Dictionary = map_script.right_column(ledger_lines, relations, endings)
		var label := "账本 %d 条 / 关系 %d / 结局 %d" % [ledger_lines, relations, endings]
		check(int(plan.shown) <= ledger_lines, "章节图 %s：画出的行数不超过总数" % label)
		check(float(plan.relations) - float(plan.ledger_bottom) >= 26.0,
			"章节图 %s：账本末行与「人物关系」标题不重叠（间距 %.0f）" % [label, float(plan.relations) - float(plan.ledger_bottom)])
		check(float(plan.endings) - float(plan.relations) >= 26.0,
			"章节图 %s：关系段与「已见结局」标题不重叠" % label)
		check(float(plan.bottom) <= box_h - 4.0,
			"章节图 %s：右栏内容不出框（底 %.0f / 框高 %.0f）" % [label, float(plan.bottom), box_h])
	# 省略号那行必须真的被算进高度：账本放不下时，末行位置要往后挪一行。
	var cut: Dictionary = map_script.right_column(40, 4, 3)
	var full: Dictionary = map_script.right_column(10, 4, 3)
	check(bool(cut.truncated) and not bool(full.truncated), "章节图：截断标记按行数正确给出")
	check(float(cut.ledger_bottom) > float(full.ledger_bottom),
		"章节图：截断时「……共 N 条」占一行高度（%.0f > %.0f）" % [float(cut.ledger_bottom), float(full.ledger_bottom)])

	if failures == 0:
		print("PASS: %d overlay checks" % checks)
	else:
		print("FAIL: %d checks, %d failures" % [checks, failures])
	print("OVERLAY-CLEAN: checks=%d failures=%d" % [checks, failures])
	game.ui.dialogue_layer.cancel()
	game.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	quit(0 if failures == 0 else 1)
