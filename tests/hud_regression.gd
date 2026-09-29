extends SceneTree
## 用户截图回归：长章节说明、零击杀目标和角色资源说明不得互相压住。
const Isolate = preload("res://tests/isolate_guard.gd")
const Sheet = preload("res://scripts/ui/character_sheet.gd")
var game
var checks := 0
var failures := 0

func _initialize() -> void:
	if not Isolate.require_sandbox("hud_regression"):
		return
	call_deferred("run")
	create_timer(120.0).timeout.connect(func():
		push_error("FAIL: hud_regression 超时")
		quit(1))

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: " + message)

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
	game.archive.persist = false
	game.achievements.persist = false
	game.mark_briefings_seen()
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run("normal")
	fast_forward()
	game.begin_chapter("lan_3_yin")
	fast_forward()
	game.director._enter_act(2, true)
	game.director.act_elapsed = 60.0
	game.director.kills = 60
	game.ui.hud.refresh()
	await process_frame
	var hud = game.ui.hud
	var center_rows := [hud.title_label, hud.objective_label, hud.changes_label, hud.field_label]
	for row in center_rows:
		check(row.position.x >= 380 and row.position.x + row.size.x <= 900,
			"中栏文字框不进入左右栏：%s" % row.text)
		check(row.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS,
			"长文本有省略兜底：%s" % row.text)
	check(hud.name_label.position.x + hud.name_label.size.x <= 368, "人物名不盖住章节栏")
	check(hud.kit_label.position.x >= 900 and hud.kit_label.position.x + hud.kit_label.size.x <= 1232, "角色资源行不出右栏")
	check(not hud.kit_label.text.contains(game.kit.act_note) or game.kit.act_note == "", "长资源说明不塞实时 HUD")
	if game.kit.act_note != "":
		check(Sheet.sheet_text(game).contains(game.kit.act_note), "完整资源说明可在 Tab 状态页查看")
	check(not hud.objective_label.text.contains("击败 0"), "零击杀目标不显示伪要求")
	check(not hud.objective_label.text.contains("/0 只"), "零击杀进度不显示零分母")
	var capture_path := OS.get_environment("EMBERWATCH_HUD_CAPTURE")
	if capture_path != "":
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(capture_path) == OK, "HUD 截图可保存")
	print(("PASS" if failures == 0 else "FAIL") + ": %d HUD checks" % checks)
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)
