extends SceneTree
## 复现脚本：幕间休整面板"选完之后不关闭"——面板留在屏幕上，而 state 已经是 playing，
## 于是面板看得见、点不动、数字键也没反应（用户实机截图：第一章第 2/6 幕时界面卡死）。
##
## 用法（必须隔离）：
##   python3 tools/test_isolated.py --suites repro_rest
##
## 这个脚本只做"观察与记录"，不做修复断言：它先证明问题存在，
## 修复后再用 tests/acts.gd 的幕间休整小节断言。
##
## 与前几个复现脚本一样，输入走**真实事件注入**（Viewport.push_input），
## 而不是 button.pressed.emit()——后者绕过了鼠标命中判定，
## 正是这条缺陷能从既有断言里漏过去的原因之一。
var game

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("repro_rest"):
		return
	call_deferred("run")
	var guard := create_timer(180.0)
	guard.timeout.connect(func():
		print("FAIL: repro_rest 超时（脚本错误中断了 run()）")
		quit(1))

func report(tag: String) -> void:
	print("[repro_rest] === %s ===" % tag)
	print("[repro_rest]   state=%s  act=%d/%d  phase=%s  playing=%s" % [
		game.state, game.director.act_index + 1, game.director.act_count(),
		game.director.phase, str(game.state == "playing")])
	print("[repro_rest]   休整面板 visible=%s in_tree=%s 子按钮=%d 候选=%d 面板矩形=%s" % [
		str(game.ui.panel.visible), str(game.ui.panel.is_visible_in_tree()),
		count_buttons(), game.rest_offers.size(), str(game.ui.panel.get_global_rect())])
	print("[repro_rest]   HUD visible=%s（state 不属于面板态时才该可见）" % str(game.ui.hud.visible))
	var titles: Array[String] = []
	for node in buttons():
		titles.append((node as Button).text.split("\n")[0])
	print("[repro_rest]   按钮首行：%s" % str(titles))

func buttons() -> Array[Node]:
	return game.ui.box.get_children().filter(func(node): return node is Button)

func count_buttons() -> int:
	return buttons().size()

## 真实鼠标点击：走 Viewport 的命中判定 → Button → pressed 信号 → 回调。
func click(control: Control) -> void:
	var point: Vector2 = control.get_global_rect().get_center()
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = point
	press.global_position = point
	root.push_input(press, true)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = point
	release.global_position = point
	root.push_input(release, true)

## 真实按键：走 Window → Viewport → _unhandled_key_input（main.gd 的数字键分支）。
func press_key(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event, true)

func fast_forward() -> void:
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()

## 渲染预览：headless 的 dummy 渲染器不会发 frame_post_draw，因此只在真实渲染时截图。
## 图片写到沙盒的 res://docs/，**不回写仓库**——这个脚本是诊断用的，不是交付物。
func snapshot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	game.ui.refresh()
	game.view.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path := "res://docs/" + name
	root.get_texture().get_image().save_png(path)
	print("[repro_rest] 截图 %s" % path)

## 把当前幕直接推到达成（与 tests/acts.gd 的 force_meet_act 同款，不改幕的其它状态）。
func force_meet_act() -> void:
	game.director.act_elapsed = 99999.0
	game.director.kills = 999
	game.director.spawn_timer = 99.0
	game.director.chronicle_tick()

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.mark_briefings_seen()
	game.achievements.persist = false
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("normal")
	fast_forward()
	game.begin_chapter("lan_1_gate")
	fast_forward()
	print("[repro_rest] 章节已开始：state=%s" % game.state)

	# --- 1. 第一幕达成 → 休整面板 ---
	force_meet_act()
	await process_frame
	report("第一幕达成后（应为 rest + 面板可见）")
	await snapshot("repro-rest-panel.png")

	# --- 2. 用真实鼠标点击第一个候选 ---
	# 先确认"点得到"：面板在屏幕上、按钮也在屏幕上，点击应当能命中。
	var first: Button = buttons()[0] if count_buttons() > 0 else null
	if first == null:
		print("FAIL: 休整面板里没有按钮，无法复现点击路径")
		quit(1)
		return
	var before_act: int = game.director.act_index
	print("[repro_rest] 点击第一个候选，按钮矩形=%s" % str(first.get_global_rect()))
	click(first)
	await process_frame
	report("点击第一个候选之后（act %d → %d）" % [before_act + 1, game.director.act_index + 1])

	# --- 3. 面板还在吗？数字键还有反应吗？ ---
	var stale: bool = game.ui.panel.is_visible_in_tree()
	if stale:
		var offer_count: int = game.rest_offers.size()
		press_key(KEY_2)
		await process_frame
		print("[repro_rest]   面板仍在：按数字键 2 之后 state=%s（候选已被清空=%s，键位分支要求 state==rest）"
			% [game.state, str(offer_count == 0 and game.rest_offers.size() == 0)])
		# 再点一次倒数第一个按钮（"什么都不要 · 直接继续"），验证点击同样无效。
		var all := buttons()
		if all.size() > 0:
			click(all[all.size() - 1] as Button)
			await process_frame
			report("再点「什么都不要 · 直接继续」之后")

	# --- 4. 让它真的跑一会儿：模拟玩家在面板下面继续战斗 ---
	print("[repro_rest] 面板未关闭：让模拟继续 0.5 秒，看 state 与面板是否仍然脱节")
	game.director.spawn_timer = 0.1
	var frames := 0
	while frames < 30:
		await physics_frame
		frames += 1
	report("0.5 秒之后")

	print("[repro_rest] 结论行：state=%s panel_in_tree=%s（若 state=playing 且 panel_in_tree=true 即复现）"
		% [game.state, str(game.ui.panel.is_visible_in_tree())])
	await snapshot("repro-rest-after-choose.png")
	# 与其它套件一致的收尾：只 quit 会把字体等常驻资源留到退出时，报出
	# "resources still in use at exit" 的 ERROR 行（诊断套件按错误判定，会误判成失败）。
	game.ui.dialogue_layer.cancel()
	game.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	quit(0)
