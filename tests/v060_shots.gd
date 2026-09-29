extends SceneTree
## v0.6.0 验收截图：真实渲染后保存到 docs/。
##
## 拍的是**本轮新增或改动过的界面**：教程页（含 1024×640 变窄窗口）、
## 祭坛、护佑链、灯链共鸣、以及战斗 HUD 上新增的涌潮/恢复预算行。
## 只驱动公开接口，不修改数据；固定构图，不作为随机试玩证据。
##
## 用法（必须隔离，且需要真实渲染）：
##   python3 tools/test_isolated.py --suites v060_shots --keep
var game

const Isolate = preload("res://tests/isolate_guard.gd")
## 本套件的固定种子，走 `start_run(mode, seed)` 传入——写在 start_run 前后都不对，
## 理由见 scripts/main.gd 里 start_run 的注释（事故 BAL-016）。
const FIXED_SEED := 20261006
func _initialize() -> void:
	if not Isolate.require_sandbox("v060_shots"):
		return
	call_deferred("run")

func snapshot(path: String) -> void:
	game.ui.refresh()
	game.view.queue_redraw()
	# 截图前把"这一刻的界面不变量"打印出来：截图是给人看的，但断言是给机器看的。
	# v0.6.0 的一次截图里首页背景上透出了战斗 HUD 的文字，靠打印才分清是
	# "HUD 真的没隐藏"还是"抓住了上一帧的画面"。
	print("[shots] %s state=%s hud_visible=%s panel_visible=%s" % [
		path.get_file(), game.state, (game.ui.hud as Control).visible, game.ui.panel.visible])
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
	game.tutorial.persist = false
	game.tutorial.forget_all()
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	# 种子走 start_run 的参数：写在它之前会被内部 randomize() 冲掉（BAL-016）。
	game.start_run("normal", FIXED_SEED)

	# ---------------------------------------------------------- 1 教程页（1280×800）
	game.show_menu()
	await create_timer(0.2).timeout
	await snapshot("res://docs/help-menu-v0.6.0.png")
	game.show_help()
	await create_timer(0.3).timeout
	await snapshot("res://docs/help-keys-v0.6.0.png")
	# 分类切换：场地机制与新玩法（本轮新增的条目都在这里）
	var layer = game.ui.help_layer
	for i in range(layer.sections.size()):
		if str((layer.sections[i] as Dictionary).get("id", "")) == "fields":
			layer.select_section(i)
			break
	await create_timer(0.3).timeout
	await snapshot("res://docs/help-fields-v0.6.0.png")
	# 角色与难度两页
	for i in range(layer.sections.size()):
		if str((layer.sections[i] as Dictionary).get("id", "")) == "characters":
			layer.select_section(i)
			break
	await create_timer(0.3).timeout
	await snapshot("res://docs/help-characters-v0.6.0.png")
	for i in range(layer.sections.size()):
		if str((layer.sections[i] as Dictionary).get("id", "")) == "difficulties":
			layer.select_section(i)
			break
	await create_timer(0.3).timeout
	await snapshot("res://docs/help-difficulties-v0.6.0.png")
	# 失败原因一页
	for i in range(layer.sections.size()):
		if str((layer.sections[i] as Dictionary).get("id", "")) == "failures":
			layer.select_section(i)
			break
	await create_timer(0.3).timeout
	await snapshot("res://docs/help-failures-v0.6.0.png")
	game.close_help()

	# ---------------------------------------------------------- 2 变窄窗口下的可读性（1024×640）
	# 画布用 canvas_items 拉伸，窗口变窄时逻辑画布仍是 1280×800 并整体缩放 0.8；
	# 这张图是给人工确认"缩小后还读得清"用的。
	var window := DisplayServer.window_get_size()
	DisplayServer.window_set_size(Vector2i(1024, 640))
	await create_timer(0.4).timeout
	game.show_help()
	await create_timer(0.4).timeout
	await snapshot("res://docs/help-1024x640-v0.6.0.png")
	game.close_help()
	DisplayServer.window_set_size(window)
	await create_timer(0.4).timeout

	# ---------------------------------------------------------- 3 祭坛（风险换收益）
	game.begin_chapter("lan_4_alone")
	fast_forward()
	game.state = "playing"
	game.clear_combat_enemies()
	game.player.position = game.altar.position
	game.altar.tick(0.1, game)
	game.altar.progress = 0.45
	game.altar.emit_timer = 0.0
	game.altar.tick(0.1, game)
	game.simulate(0.05)
	await create_timer(0.3).timeout
	await snapshot("res://docs/altar-charging-v0.6.0.png")
	# 未使用 / 已熄灭：只留一圈灰痕
	game.altar.progress = 0.999
	game.altar.tick(0.5, game)
	game.simulate(0.05)
	await create_timer(0.3).timeout
	await snapshot("res://docs/altar-spent-v0.6.0.png")

	# ---------------------------------------------------------- 4 祭司护佑（护佑链）
	game.begin_chapter("lan_6_heart")
	fast_forward()
	game.state = "playing"
	game.clear_combat_enemies()
	var guardian = game.spawn_enemy("summoner", false, Vector2(520, 380))
	for i in range(4):
		game.spawn_enemy("crawler", false, Vector2(560 + i * 46, 420 + (i % 2) * 40))
	game.spawn_enemy("runner", false, Vector2(430, 470))
	game.ward.rebuild(game)
	game.simulate(0.05)
	await create_timer(0.3).timeout
	await snapshot("res://docs/ward-links-v0.6.0.png")

	# ---------------------------------------------------------- 5 灯链共鸣 + HUD 新行
	game.begin_chapter("lan_2_tower")
	fast_forward()
	game.state = "playing"
	game.clear_combat_enemies()
	for lamp in game.lamp_chain.nodes():
		lamp.state = lamp.State.LIT
	game._update_resonance()
	game.recovery.spent = game.recovery.capacity * 0.9
	# 把玩家放到主灯旁，让灯区与共鸣光环都在画面里
	game.player.position = game.beacon.position + Vector2(-150, 40)
	game.director.act_elapsed = 17.0
	game.simulate(0.05)
	await create_timer(0.3).timeout
	await snapshot("res://docs/resonance-hud-v0.6.0.png")

	# ---------------------------------------------------------- 6 更新说明（v0.6.0）
	game.show_menu()
	game.ui.display(game.data.release_notes.title, game.data.release_notes.summary)
	for change in game.data.release_notes.changes:
		game.ui.label("• " + str(change))
	game.ui.button("了解更新 · 进入游戏", func(): pass)
	await create_timer(0.3).timeout
	await snapshot("res://docs/update-v0.6.0.png")

	print("[shots] v0.6.0 截图完成")
	game.ui.dialogue_layer.cancel()
	game.queue_free()
	await process_frame
	await create_timer(0.5).timeout
	print("PASS: v0.6.0 rendered screenshots")
	quit(0)
