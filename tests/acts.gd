extends SceneTree
## 多幕结构与幕间休整检查（v0.5）。
##
## 用户要求：每章 25~35 分钟，由多个 4~6 分钟的阶段组成，各阶段的目标/出怪/场地机关/
## 事件/角色能力协同/休整抉择都要变，逐步升级到首领；不能只改 duration，也不能让玩家原地等。
##
## 这份脚本验证结构真的在跑，而不是只存在于 JSON 里：
##   1 每章都有 6 幕，目标类型与地图主题随幕改变，收尾幕才有守卫；
##   2 一幕达成 → 休整三选一 → 选完进下一幕，计数与节拍都重置；
##   3 休整是有限资源（补给上限、护甲上限），不是无限回血；
##   4 幕切换时现场复位：灯芯修满、决斗目标重立、上一幕守卫引用清空；
##   5 固定种子下休整候选可复现；
##   6 只有打完收尾幕的守卫，章节才结算。
var game
var checks := 0
var failures := 0

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("acts"):
		return
	call_deferred("run")
	var guard := create_timer(240.0)
	guard.timeout.connect(func():
		push_error("FAIL: acts 测试超时")
		print("FAIL: acts 测试超时（脚本错误中断了 run()）")
		quit(1))

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func fast_forward() -> void:
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()

## 休整面板里的按钮（"选一项带进下一幕"与"什么都不要 · 直接继续"）。
func rest_buttons() -> Array[Button]:
	var result: Array[Button] = []
	for child in game.ui.box.get_children():
		if child is Button:
			result.append(child as Button)
	return result

## 真实鼠标点击：走 Viewport 的命中判定 → Button → pressed 信号 → 回调。
##
## 刻意不用 `button.pressed.emit()`：合成信号会绕过命中判定，于是"按钮被别的层盖住"
## 与"按钮其实已经不在屏幕上"这两件事都测不出来。用户报告的正是"面板看得见但点不动"，
## 只有真实事件才覆盖得到这条路径。
func click(control: Control) -> void:
	var point: Vector2 = control.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = point
		event.global_position = point
		root.push_input(event, true)

## 真实按键：Window → Viewport → main.gd 的 `_unhandled_key_input` 数字键分支。
## 直接调 `game._unhandled_key_input(...)` 会跳过"事件到底有没有被上层遮罩吃掉"，
## 而 F1 教程层遮罩恰好就在那条链上（见 main.gd 里那段注释）。
func press_key(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event, true)

## 幕间休整面板是否留在屏幕上。
##
## 断言的是这个，而不是"幕有没有推进"：面板不关的时候幕照样推进
## （正是线上那一版），所以只看 act_index 的断言会**完全通过**。
func rest_panel_showing() -> bool:
	return game.ui.panel.is_visible_in_tree()

## 推进一幕：达成 → 休整 → 用指定的真实输入选完 → 进下一幕。
## `how` 取值：`mouse_offer`（鼠标点候选）/ `mouse_skip`（鼠标点"什么都不要"）/
## `key_1` / `key_2` / `key_3`。
func advance_act_by_input(how: String) -> void:
	var before: int = game.director.act_index
	force_meet_act()
	check(game.state == "rest", "%s：幕达成后进入休整（实际 %s）" % [how, game.state])
	check(rest_panel_showing(), "%s：休整态下面板可见" % how)
	var buttons: Array[Button] = rest_buttons()
	check(buttons.size() == game.rest_offers.size() + 2,
		"%s：面板按钮数 = 候选数 + 行商 + 跳过（%d vs %d）" % [how, buttons.size(), game.rest_offers.size()])
	match how:
		"mouse_offer":
			click(buttons[0])
		"mouse_skip":
			click(buttons[buttons.size() - 1])
		"key_1": press_key(KEY_1)
		"key_2": press_key(KEY_2)
		"key_3": press_key(KEY_3)
	check(game.director.act_index > before, "%s：输入真的推进了幕（%d → %d）" % [how, before + 1, game.director.act_index + 1])
	check(game.state == "playing", "%s：选完回到战斗（实际 %s）" % [how, game.state])
	# 这一条是本次实机缺陷的回归：面板必须跟着状态一起收起。
	# 面板上的按钮与数字键都只认 state == "rest"，留在屏幕上就是一个
	# "看得见、点不动、按键也没反应"的死界面（用户截图：第一章第 2/6 幕卡死）。
	check(not rest_panel_showing(), "%s：离开休整态后休整面板不再显示" % how)

## 把当前幕直接推到达成（不改变幕的其它状态）。
func force_meet_act() -> void:
	game.director.act_elapsed = 99999.0
	game.director.kills = 999
	game.director.spawn_timer = 99.0
	game.director.chronicle_tick()

## 推进一幕：达成 → 休整 → 进下一幕。返回是否成功推进。
func advance_act(choice: int = -1) -> bool:
	var before: int = game.director.act_index
	force_meet_act()
	if game.state == "rest":
		game.choose_rest(choice)
	return game.director.act_index > before

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.mark_briefings_seen()
	game.achievements.persist = false
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0

	# ---------------------------------------------------------- 1. 结构
	print("[acts] 1 幕结构")
	var chapters: Array = []
	for name in ["story_lan.json", "story_yin.json", "story_suo.json"]:
		chapters.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://data/" + name)))
	check(chapters.size() == 21, "21 章")
	for chapter in chapters:
		var acts: Array = chapter.objective.get("acts", [])
		check(acts.size() >= 6, "%s 至少 6 幕（实际 %d）" % [chapter.id, acts.size()])
		var kinds := {}
		var maps := {}
		for i in range(acts.size()):
			var act: Dictionary = acts[i]
			kinds[str(act.get("kind", ""))] = true
			maps[str(act.get("map", ""))] = true
			check(str(act.get("brief", "")) != "", "%s 第 %d 幕有说明" % [chapter.id, i + 1])
		check(kinds.size() >= 2, "%s 目标类型随幕改变" % chapter.id)
		check(maps.size() >= 3, "%s 地图主题随幕轮换" % chapter.id)
		check(str((acts[acts.size() - 1] as Dictionary).get("warden_kind", "none")) != "none",
			"%s 收尾幕有守卫" % chapter.id)
		# 幕级"角色能力协同"必须说的是**这条路线主角**的资源，
		# 否则 HUD 会出现"岚的章节写着灯愿积攒更快"这类张冠李戴（截图验收抓到过一次）。
		var wanted_resource: String = {"lan": "余温", "yin": "弩势", "suo": "灯愿"}.get(str(chapter.get("route", "")), "")
		var other_resources: Array = ["余温", "弩势", "灯愿"].filter(func(name): return name != wanted_resource)
		for act in acts:
			var kit: Dictionary = (act as Dictionary).get("kit", {})
			if kit.is_empty():
				continue
			var note := str(kit.get("note", ""))
			for other in other_resources:
				check(not note.contains(str(other)),
					"%s 第 %s 幕的能力协同说的是本路线资源（不该出现「%s」）：%s" % [chapter.id, str((act as Dictionary).get("name", "")), other, note])
		for i in range(acts.size() - 1):
			check(str((acts[i] as Dictionary).get("warden_kind", "none")) == "none",
				"%s 第 %d 幕不是守卫幕（守卫只出现在收尾）" % [chapter.id, i + 1])

	# ---------------------------------------------------------- 1b. 幕间故事节拍
	print("[acts] 1b 幕间节拍：逐章专属、只读、可跳过")
	var beats: Array[String] = []
	var variant_count := 0
	for chapter in chapters:
		var acts: Array = chapter.objective.get("acts", [])
		var chapters_beats: Array[String] = []
		for i in range(acts.size()):
			var act: Dictionary = acts[i]
			var lines: Array = act.get("after", [])
			# 中段幕 = 三条（战斗行为的后果 / 旁人回应 / 伏笔推进），收尾幕 = 一条收束。
			# 验收反馈"故事太短"之前每幕只有一条，30 分钟一章里叙事确实撑不住。
			var want := 1 if i == acts.size() - 1 else 3
			check(lines.size() >= want, "%s 第 %d 幕的幕间节拍不少于 %d 条（实际 %d）" % [chapter.id, i + 1, want, lines.size()])
			var speakers_in_act := {}
			for line in lines:
				var text := str(line.get("text", ""))
				chapters_beats.append(text)
				beats.append(text)
				check(text.length() >= 15, "%s 第 %d 幕的节拍不是占位符（%d 字）" % [chapter.id, i + 1, text.length()])
				check(text.length() <= 150, "%s 第 %d 幕的节拍在单行预算内" % [chapter.id, i + 1])
				var who := str(line.get("who", ""))
				if who != "":
					speakers_in_act[who] = true
					check(game.data.story.get("speakers", {}).has(who),
						"%s 第 %d 幕的节拍说话人已登记：%s" % [chapter.id, i + 1, who])
			if lines.size() >= 3:
				# 三条节拍不能是一个人的独白：至少要有一个别人接话，
				# 否则"旁人回应"这一项名义上有、实际上没有。
				check(speakers_in_act.size() >= 2,
					"%s 第 %d 幕的三条节拍里有不止一个说话人（%d 个）" % [chapter.id, i + 1, speakers_in_act.size()])
			# 只读：节拍所在的那一幕不得带任何写状态的键。
			for key in ["flag", "clear_flag", "relation", "reward", "battle"]:
				check(not act.has(key), "%s 第 %d 幕的节拍不写状态（不该有 %s）" % [chapter.id, i + 1, key])
			variant_count += (act.get("after_if", []) as Array).size()
		check(chapters_beats.size() >= 5, "%s 至少 5 条幕间节拍（实际 %d）" % [chapter.id, chapters_beats.size()])
		# 同一章内不能重复用同一句。
		var unique_chapter := {}
		for text in chapters_beats:
			unique_chapter[text] = true
		check(unique_chapter.size() == chapters_beats.size(), "%s 章节内部的节拍不重复" % chapter.id)
	# 全局唯一：21 章不能共用模板句。
	var unique_all := {}
	for text in beats:
		unique_all[text] = true
	check(unique_all.size() == beats.size(), "幕间节拍全局唯一，21 章不共用模板句（%d / %d）" % [unique_all.size(), beats.size()])
	check(beats.size() >= 315, "幕间节拍总数不少于 315 条（实际 %d）" % beats.size())
	check(variant_count >= 6, "抉择回响变体不少于 6 条（实际 %d）" % variant_count)

	# ---------------------------------------------------------- 2. 幕间休整
	print("[acts] 2 幕间休整是有限资源")
	var rests: Dictionary = game.data.rests
	check((rests.get("entries", []) as Array).size() >= 6, "休整候选池至少 6 条")
	game.start_run("normal")
	fast_forward()
	game.begin_chapter("lan_1_gate")
	fast_forward()
	check(game.state == "playing", "进入战斗")
	check(game.director.act_count() == 6, "章节有 6 幕")
	check(game.director.act_text().contains("第 1/6 幕"), "HUD 显示当前幕：" + game.director.act_text())
	force_meet_act()
	check(game.state == "rest", "第一幕达成后弹出休整（实际 %s）" % game.state)
	check(game.rest_offers.size() == int(rests.get("offers", 3)), "休整给 3 个候选（实际 %d）" % game.rest_offers.size())
	var ids := {}
	for offer in game.rest_offers:
		ids[str(offer.get("id", ""))] = true
	check(ids.size() == game.rest_offers.size(), "候选不重复")
	var saved_ids: Array = game.rest_offers.map(func(offer): return str(offer.get("id", "")))
	game.inventory.supplies.barrier = 0
	game.inventory.gold = 50
	var first_stock_key: String = game.shop_stock_key("barrier")
	game.show_shop()
	check(game.state == "shop" and game.shop_return_state == "rest", "纪事幕间可以拜访行商")
	game.buy_supply("barrier")
	check(game.inventory.supplies.barrier == 1 and game.inventory.gold == 38 and game.shop_stock.has(first_stock_key), "购买与本幕库存生效")
	game.buy_supply("barrier")
	check(game.inventory.supplies.barrier == 1 and game.inventory.gold == 38, "同一幕同类补给不能重复购买")
	game.return_from_shop()
	check(game.state == "rest" and game.director.act_index == 0, "返回原幕休整而不推进")
	check(game.rest_offers.map(func(offer): return str(offer.get("id", ""))) == saved_ids, "返回时不重抽休整奖励")
	# 补给上限：连选三次"清点补给"，每种补给不得超过 3。
	game.inventory.supplies.heal = 3
	game.inventory.supplies.barrier = 3
	game.inventory.supplies.bomb = 3
	var supply_offer: Dictionary = {}
	for offer in rests.get("entries", []):
		if str(offer.get("id", "")) == "supplies":
			supply_offer = offer
	game.rests.apply(game, supply_offer, rests)
	check(game.inventory.supplies.heal == 3 and game.inventory.supplies.bomb == 3, "补给在上限处不再增加")
	# 护甲与移速上限
	game.player.armor = 8.0
	for offer in rests.get("entries", []):
		if str(offer.get("id", "")) == "plate":
			game.rests.apply(game, offer, rests)
	check(game.player.armor <= 8.0, "护甲不超过上限 8（实际 %.1f）" % game.player.armor)
	game.player.speed = 340.0
	for offer in rests.get("entries", []):
		if str(offer.get("id", "")) == "spring":
			game.rests.apply(game, offer, rests)
	check(game.player.speed <= 340.0, "移速不超过上限 340（实际 %.0f）" % game.player.speed)
	# 选择之后进入下一幕，计数与节拍重置。
	# 休整候选是随机的，回血要专门选"就地包扎"这一条来验。
	game.player.hp = game.player.max_hp * 0.5
	var patch: Dictionary = {}
	for offer in rests.get("entries", []):
		if str(offer.get("id", "")) == "patch":
			patch = offer
	var patch_note: String = game.rests.apply(game, patch, rests)
	check(game.player.hp > game.player.max_hp * 0.5, "休整确实回了血（%.0f → %.0f，%s）" % [game.player.max_hp * 0.5, game.player.hp, patch_note])
	game.choose_rest(0)
	check(game.state == "playing", "选完休整回到战斗")
	check(game.director.act_index == 1, "进入第 2 幕")
	check(game.director.kills == 0, "新一幕的击杀计数从 0 重新计")
	check(game.director.act_elapsed < 1.0, "新一幕的时间从 0 重新计")
	check(game.director.phase == "active", "新一幕处于进行中")
	check(game.rest_offers.is_empty(), "候选清空，不会带到下一幕")

	# ---------------------------------------------------------- 2b. 休整面板必须随状态一起收起
	print("[acts] 2b 休整面板随状态收起（真实鼠标 / 数字键 / 跳过）")
	# 上面那句 `choose_rest(0)` 是直接调用的，它证明不了"在界面上点得动"。
	# 用户实机截图（第一章第 2/6 幕）暴露的正是这一段：幕推进了，休整面板却留在屏幕上，
	# 而面板按钮与数字键都只认 state == "rest" —— 于是面板看得见、点不动、按键没反应。
	# 这里换成**真实鼠标事件与真实按键**走一遍，并把"离开休整态 ⇒ 面板不可见"写成断言。
	game.begin_chapter("lan_1_gate")
	fast_forward()
	check(game.director.act_index == 0, "重新开始本章：回到第 1 幕")
	advance_act_by_input("mouse_offer")  # 1 → 2：鼠标点第一个候选
	advance_act_by_input("mouse_skip")   # 2 → 3：鼠标点「什么都不要 · 直接继续」
	advance_act_by_input("key_1")        # 3 → 4
	advance_act_by_input("key_2")        # 4 → 5
	advance_act_by_input("key_3")        # 5 → 6（收尾幕，由守卫战结算，不再有休整）
	check(game.director.act_index == 5, "五次输入把六幕走到收尾幕（实际第 %d 幕）" % (game.director.act_index + 1))
	check(not rest_panel_showing(), "走到收尾幕时屏幕上没有残留面板")

	# 休整页真的把"这一幕改变了什么"渲染出来（不是只存在数据里）。
	game.begin_chapter("lan_1_gate")
	fast_forward()
	force_meet_act()
	check(game.state == "rest", "幕间休整面板已打开")
	var rest_text := ""
	for child in game.ui.box.get_children():
		if child is Label:
			rest_text += (child as Label).text + "\n"
		elif child is HBoxContainer:
			for sub in child.get_children():
				if sub is Label:
					rest_text += (sub as Label).text + " "
			rest_text += "\n"
	var first_beat := str((game.director.acts()[0] as Dictionary).get("after", [{}])[0].get("text", ""))
	check(first_beat != "" and rest_text.contains(first_beat),
		"休整页渲染了刚打完那一幕的节拍：" + first_beat.substr(0, 20))
	check(rest_text.contains("这一幕改变了什么"), "休整页有明确的节拍分区")
	check(rest_text.contains("直接跳过") or rest_text.contains("什么都不要"), "节拍可以直接跳过，不强制阅读")
	# 条件变体：做过对应抉择时才出现。
	var tower_acts: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/story_lan.json")).filter(
		func(c): return str(c.id) == "lan_2_tower")[0].objective.acts
	var variant_line := ""
	var variant_flag := ""
	for act in tower_acts:
		for variant in act.get("after_if", []):
			variant_flag = str((variant.get("if", {}).get("flags", [""]))[0])
			variant_line = str(variant.get("lines_add", [{}])[0].get("text", ""))
	check(variant_flag != "" and variant_line != "", "找到一条抉择回响：" + variant_flag)
	# 回响挂在具体某一幕上，所以要先切到那一章再验。
	game.begin_chapter("lan_2_tower")
	fast_forward()
	game.story.flags[variant_flag] = false
	check(game.act_after_variants(3).is_empty(), "没做过那个抉择时读不到回响")
	game.story.flags[variant_flag] = true
	var got: Array = game.act_after_variants(3)
	check(got.size() >= 1 and str(got[0].get("text", "")) == variant_line, "做过抉择后回响出现")
	game.story.flags[variant_flag] = false
	# 节拍只读：读一遍不会改变任何旗标或关系。
	var flag_snapshot: Dictionary = game.story.flags.duplicate()
	var relation_snapshot: Dictionary = game.story.relations.duplicate()
	for i in range(game.director.act_count()):
		game.act_after_lines(i)
		game.act_after_variants(i)
	check(game.story.flags == flag_snapshot, "读幕间节拍不会写旗标")
	check(game.story.relations == relation_snapshot, "读幕间节拍不会改关系")

	# ---------------------------------------------------------- 3. 幕切换的现场复位
	print("[acts] 3 幕切换时的现场复位")
	game.begin_chapter("lan_2_tower")
	fast_forward()
	check(is_instance_valid(game.beacon), "守灯章有灯芯")
	game.beacon.take_damage(game.beacon.max_hp * 0.6)
	var hurt_hp: float = game.beacon.hp
	advance_act(-1)
	check(game.beacon.hp >= game.beacon.max_hp - 0.01,
		"幕间休整把灯芯修满（%.0f → %.0f）" % [hurt_hp, game.beacon.hp])
	# 决斗幕：目标在前面几幕被打死时，决斗幕必须重新立一个，否则章节会卡住。
	game.begin_chapter("lan_3_yin")
	fast_forward()
	var duel_act := -1
	for i in range(game.director.act_count()):
		if str((game.director.acts()[i] as Dictionary).get("kind", "")) == "duel":
			duel_act = i
			break
	check(duel_act >= 0, "lan_3_yin 有决斗幕（第 %d 幕）" % (duel_act + 1))
	if is_instance_valid(game.duel_target):
		game.duel_target.take_damage(999999)
	check(not is_instance_valid(game.duel_target) or game.duel_target.dead, "决斗目标在前面的幕被打死")
	while game.director.act_index < duel_act:
		advance_act(-1)
	check(game.director.act_index == duel_act, "推进到决斗幕")
	check(is_instance_valid(game.duel_target) and not game.duel_target.dead,
		"决斗幕重新立了目标，不会卡在等一个已经死掉的对象上")
	check(game.director.has_warden() == false, "决斗幕本身不是守卫幕")
	game.duel_target.take_damage(999999)
	check(game.state == "rest", "打倒决斗目标后进入休整（实际 %s）" % game.state)

	# ---------------------------------------------------------- 4. 固定种子可复现
	print("[acts] 4 固定种子下的休整候选")
	var first: Array = []
	var second: Array = []
	for round_index in range(2):
		game.rng.seed = 20260928
		var offers: Array = game.rests.roll(game.data.rests, game.rng, 3)
		var names: Array[String] = []
		for offer in offers:
			names.append(str(offer.get("id", "")))
		if round_index == 0:
			first = names
		else:
			second = names
	check(first == second, "同一 seed 抽到同一组候选：%s / %s" % [str(first), str(second)])
	check(first.size() == 3, "抽满 3 项")

	# ---------------------------------------------------------- 5. 只有打完守卫才结算
	print("[acts] 5 收尾幕与守卫")
	game.begin_chapter("lan_1_gate")
	fast_forward()
	while game.director.act_index < game.director.act_count() - 1:
		if not advance_act(-1):
			break
	check(game.director.act_index == game.director.act_count() - 1, "推进到收尾幕")
	check(game.director.has_warden(), "收尾幕有守卫")
	force_meet_act()
	check(game.director.warden_requested(), "收尾幕目标达成后进入守卫阶段")
	check(game.state == "playing", "守卫出现时章节没有结算")
	check(is_instance_valid(game.warden), "守卫生成")
	for i in range(20):
		game.director.chronicle_tick()
	check(game.state == "playing", "守卫存活期间不结算")
	game.on_enemy_died(game.warden)
	check(game.state != "playing", "打倒守卫后章节才结算（实际 %s）" % game.state)
	check(game.director.phase == "done", "导演进入 done")

	# ---------------------------------------------------------- 6. 角色能力协同随幕改变
	print("[acts] 6 幕级角色能力协同")
	game.begin_chapter("lan_1_gate")
	fast_forward()
	var notes: Array[String] = []
	var boosted := 0
	for i in range(game.director.act_count()):
		var act: Dictionary = game.director.acts()[i]
		if act.has("kit"):
			var kit: Dictionary = act["kit"]
			notes.append(str(kit.get("note", "")))
			check(str(kit.get("note", "")) != "", "第 %d 幕的能力协同有说明" % (i + 1))
			check(float(kit.get("gain", 1.0)) >= 1.0, "第 %d 幕的资源倍率不小于 1" % (i + 1))
			if float(kit.get("gain", 1.0)) > 1.0:
				boosted += 1
	check(notes.size() >= 2, "至少两幕带角色能力协同（实际 %d）" % notes.size())
	check(boosted >= 2, "至少两幕真的提高资源积攒速度（实际 %d）" % boosted)
	# 切到带增益的那一幕：倍率必须真的写进角色循环，并且 HUD 有说明。
	game.begin_chapter("lan_1_gate")
	fast_forward()
	var boosted_act := -1
	for i in range(game.director.act_count()):
		var act: Dictionary = game.director.acts()[i]
		if act.has("kit") and float((act["kit"] as Dictionary).get("gain", 1.0)) > 1.0:
			boosted_act = i
			break
	var expected := float((game.director.acts()[boosted_act]["kit"] as Dictionary).get("gain", 1.0))
	while game.director.act_index < boosted_act:
		advance_act(-1)
	check(game.director.act_index == boosted_act, "推进到带能力协同的那一幕")
	check(is_equal_approx(game.kit.act_gain_multiplier, expected),
		"切幕后角色资源倍率真的生效：%.2f（应为 %.2f）" % [game.kit.act_gain_multiplier, expected])
	# 本幕增益说明放在 C 键状态页：右栏和中栏都无法完整容纳长句。
	# 此处核对数据入口；状态页的实际显示由 tests/dialogue_ui.gd 检查。
	check(not game.kit.text().contains("·"), "HUD 资源行只放数值，不再被长句撑破：" + game.kit.text())
	check(game.kit_act_note() != "", "本幕增益说明有独立入口：" + game.kit_act_note())
	check(game.kit_act_note() == str((game.director.acts()[boosted_act]["kit"] as Dictionary).get("note", "")),
		"状态页可读取本幕增益说明：" + game.kit_act_note())

	if failures == 0:
		print("PASS: %d acts checks" % checks)
	else:
		print("FAIL: %d checks, %d failures" % [checks, failures])
	print("ACTS-CLEAN: checks=%d failures=%d" % [checks, failures])
	game.ui.dialogue_layer.cancel()
	game.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	quit(0 if failures == 0 else 1)
