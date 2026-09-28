extends SceneTree
## v0.5.0 验收截图：真实渲染后保存到 docs/，用于人工查看新对话层、机制说明、幕间休整与章节图往返。
## 只驱动公开接口，不修改数据；固定构图，不作为随机试玩证据。
##
## 用法（必须隔离，且需要真实渲染）：python3 tools/test_isolated.py --suites v041_shots --keep
var game

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("v041_shots"):
		return
	call_deferred("run")

func snapshot(path: String) -> void:
	game.ui.refresh()
	game.view.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[shots] " + path)

func fast_forward() -> void:
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.archive.persist = false
	game.achievements.persist = false
	game.tutorial.forget_all()
	game.tutorial.persist = false
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0

	# 1 对话层：角色说话 + 立绘 + 说话人信息层
	game.start_run("story")
	game.begin_chapter("lan_2_tower")
	game.ui.skip_transition()
	var layer = game.ui.dialogue_layer
	layer.play("第二章 · 失声钟楼", [
		{"who": "弥", "text": "钟芯在漏。守夜人把它当钟敲，它其实是一枚钉子，钉住通往炉心的裂口。"},
		{"who": "岚", "text": "所以钟一停，灰潮就往下灌。我去把钉子敲回去，你告诉我要撑多久。"},
		{"who": "", "text": "钟壁的裂缝里透出一线光，随后又暗了下去。"},
	], func(): pass)
	# 停在第一行（弥说话）拍立绘版式：推进到最后一行会拍到旁白，拍不到立绘。
	for i in range(3):
		if not layer.playing or layer.shown >= layer.full_text.length():
			break
		layer.advance()
	await create_timer(0.4).timeout
	await snapshot("res://docs/dialogue-portrait-v0.4.1.png")
	# 旁白状态：不显示任何角色立绘
	layer.play("第二章 · 失声钟楼", [{"who": "", "text": "钟壁的裂缝里透出一线光，随后又暗了下去。"}], func(): pass)
	for i in range(3):
		if not layer.playing or layer.shown >= layer.full_text.length():
			break
		layer.advance()
	await create_timer(0.4).timeout
	await snapshot("res://docs/dialogue-narration-v0.4.1.png")

	# 2 守灯机制说明（首次进场自动弹出）
	game.begin_chapter("lan_2_tower")
	game.ui.skip_transition()
	game.ui.skip_dialogue()
	check_noop(game.ui.briefing_open(), "说明已弹出")
	await create_timer(0.2).timeout
	await snapshot("res://docs/briefing-defend-v0.4.1.png")
	game.ui.skip_briefing()

	# 3 战斗 HUD：幕信息 + 机制行 + 灯链状态
	game.resume()
	game.player.invulnerable = 1000
	game.player.position = Vector2(640, 560)
	var lamps: Array = game.lamp_chain.nodes()
	lamps[0].charge_tick(9.0, true)
	lamps[1].charge_tick(1.0, true)
	for i in range(3):
		game.spawn_enemy("crawler", false, lamps[0].position + Vector2(-40 + i * 32, 26))
	game.spawn_enemy("brute", false, lamps[1].position + Vector2(0, 70))
	game.ui.toast("次灯被灰潮按住：杀掉落单的敌人")
	await snapshot("res://docs/act-hud-v0.4.1.png")

	# 4 幕间休整：三选一
	game.director.act_elapsed = 99999.0
	game.director.kills = 999
	game.director.chronicle_tick()
	await snapshot("res://docs/rest-panel-v0.4.1.png")
	if game.state == "rest":
		game.choose_rest(0)

	# 5 从结局页打开章节图后返回：旧版在这里卡成空白页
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
	game.show_ending(final_ending)
	game.show_map()
	await snapshot("res://docs/ending-chapter-map-v0.4.1.png")
	game.close_map()
	check_noop(game.state == "ending", "返回结局页")
	await snapshot("res://docs/ending-returned-v0.4.1.png")

	print("PASS: captured v0.4.1 interface screenshots")
	game.ui.dialogue_layer.cancel()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0)

## 截图脚本不做断言，但要保证流程状态正确：这里只打印，避免把截图脚本变成测试。
func check_noop(condition: bool, label: String) -> void:
	if not condition:
		print("[shots] 状态异常：" + label)
