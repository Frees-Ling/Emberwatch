extends SceneTree
## 四主题战场截图：为 §52（Art）与 §66（不在白底上验收战斗资产）提供
## **逐主题的目视验收物**。
##
## 为什么需要它：环境陈设与大型地标都是按 `map_theme.id` 分支的，
## 而既有的 `capture.gd` 只落在单一主题上——**四个主题里只有一个被真正看过**。
## 「其余三主题未验收」因此一直是 §52 的一个盲区（C9 已如实登记）。
##
## 构图**固定**：同样的敌群、同样的玩家位置、同样的预警状态，
## 四张图之间**只有主题不同**，差异可直接归因，不需要靠记忆比对。
##
## 构图里有两处是刻意安排的：
##   · 玩家脚下画一圈**友方核心金**（`ffcf86`）——用来当场判断
##     「地标/陈设有没有和友方金撞读」（§1.3）
##   · 一只**近黑的 `archer` 站在地标正上方**——`archer` 是全 roster 亮度最低的
##     （GAP-13），若地标太暗就会把敌人读没。这是对地标 alpha 上界的实地检验。
##
## 本套件只驱动公开接口，不修改数据；固定构图，不作为随机试玩证据。
var game

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("theme_shots"):
		return
	call_deferred("run")


func snapshot(path: String) -> void:
	game.ui.refresh()
	game.vision.refresh(game)
	game.view.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.archive.persist = false
	game.mark_briefings_seen()
	game.achievements.persist = false
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("story")
	game.ui.skip_transition()
	game.ui.skip_dialogue()
	game.resume()
	game.player.invulnerable = 100
	game.player.position = Vector2(640, 470)

	# 固定敌群：只摆一次，之后循环里只换主题。
	game.spawn_enemy("crawler", false, Vector2(330, 300))
	game.spawn_enemy("brute", false, Vector2(830, 260))
	# 线状预警：与地标的「直线段禁令」直接对照（这条是合法的机制预警）。
	var shooter = game.spawn_enemy("archer", false, Vector2(1005, 300))
	shooter.attack_timer = 0
	shooter.tick(0.01, game)
	# 近黑敌人压在地标上：检验地标是否把敌人读没。
	var dark = game.spawn_enemy("archer", false, Vector2(212, 600))
	dark.attack_timer = 99
	# 友方核心金参照物。
	game.effects.ring(game.player.position, 90, Color("ffcf86"))
	game.effects.tick(0.05)

	for theme in ["plain", "frostfield", "mire", "wind"]:
		game.setup_map_theme({"map": theme})
		await create_timer(0.2).timeout
		await snapshot("res://docs/theme-%s-v0.6.png" % theme)

	print("PASS: 四主题战场截图 %d 张（固定构图，仅主题不同）" % 4)
	print("THEME-SHOTS-CLEAN: themes=plain,frostfield,mire,wind")
	# 收尾必须显式释放主场景：不释放会在退出时留下
	# `ERROR: N resources still in use at exit`，而本套件的判定是
	# 「exit==0 且 0 个 ERROR 行」——那条退出期错误会把一次成功的截图判成失败。
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
