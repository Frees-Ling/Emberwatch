extends SceneTree
## v0.3.1 运行期回归：在真实 SceneTree、真实章节流程下驱动 main._physics_process。
##
## 背景（v0.3.0 漏测的真实报错）：
##   SCRIPT ERROR: Invalid access to property or key 'animation' on a base object
##   of type 'Node2D (beacon.gd)' at _physics_process (res://scripts/main.gd:738)
## 冻结循环假定 actors 的每个子节点都是 ActorBase，而守灯灯芯/场地对象是普通 Node2D。
## 该错误会让 _physics_process 提前返回：HUD、视野与重绘都不会刷新，且每帧刷屏。
##
## 本套件同时做两件事：
##   1. 断言每次冻结循环“完整执行”（用 toast_timer / 对话逐字进度这两个副作用作为哨兵）；
##   2. 打印 RUNTIME-CLEAN 标记，供验收端扫描输出中零 SCRIPT ERROR、零 ERROR。
## 单靠 PASS 计数不足以证明没有脚本错误，验收命令必须同时检查日志文本。
const ActorBase = preload("res://scripts/actors/actor_base.gd")
var game
var checks := 0
var failures := 0
var probes := 0

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("runtime"):
		return
	call_deferred("run")
	# 看门狗：脚本错误会中断 run() 且不会抛异常，没有它测试进程会一直挂住。
	var guard := create_timer(120.0)
	guard.timeout.connect(func():
		push_error("FAIL: runtime 测试超时，说明 run() 被脚本错误中断")
		print("FAIL: runtime 测试超时（脚本错误中断了 run()）")
		quit(1))

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

## v0.5：一章有 6 幕，只推一次 elapsed/kills 只会完成第一幕。
## 这里逐幕推进（含休整、升级与守卫），直到章节真正结算。
func clear_chapter_now() -> void:
	for i in range(32):
		if game.state in ["intermission", "lost", "won", "ending", "menu"]:
			return
		if game.state == "rest":
			game.choose_rest(-1)
			continue
		if game.state == "upgrade":
			game.choose_upgrade(0)
			continue
		if game.state != "playing":
			return
		if game.director.act_kind() == "duel":
			game.director.mark_target_down()
		else:
			game.director.act_elapsed = 99999.0
			game.director.kills = 999
			game.director.spawn_timer = 99.0
			game.director.chronicle_tick()
		# 守卫幕：守卫没倒下章节不会结算。
		for j in range(6):
			if game.state != "playing" or not is_instance_valid(game.warden):
				break
			game.on_enemy_died(game.warden)
			game.director.chronicle_tick()
	for i in range(6):
		if game.state != "playing" or not is_instance_valid(game.warden):
			break
		game.on_enemy_died(game.warden)
		game.director.tick(0.01)


## 冻结循环哨兵：toast_tick 位于 ui.refresh() 靠前位置，_physics_process 若中途报错就不会执行到这里。
func probe(label: String, expected_state: String) -> void:
	probes += 1
	game.ui.toast_timer = 2.0
	game.ui.toast_panel.visible = false
	if game.ui.dialogue_layer.playing:
		game.ui.dialogue_layer.shown = 0.0
	game._physics_process(1.0 / 60.0)
	check(game.ui.toast_timer < 2.0, "冻结循环完整执行：" + label)
	check(game.state == expected_state, "状态在冻结循环后保持 [%s]：%s" % [expected_state, label])
	if game.ui.dialogue_layer.playing:
		check(game.ui.dialogue_layer.shown > 0.0, "剧情期间逐字显示仍在推进：" + label)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements.persist = false
	var frozen_elapsed: float

	# ---------------- 1. 守灯章节：灯芯是 Node2D，没有 animation 属性 ----------------
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("story")
	fast_forward()
	game.begin_chapter("lan_2_tower")
	check(is_instance_valid(game.beacon), "守灯章节生成灯芯")
	check(game.actors.get_child_count() > 1, "actors 容器里同时存在玩家与灯芯")
	check(not (game.beacon is ActorBase), "灯芯不是 ActorBase（复现前提）")
	# 剧情冻结：章节卡 → 对话，两个子状态都要驱动冻结循环（v0.3.0 在这里报错）
	check(game.state == "story" and game.ui.transition_pending(), "章节开场先播放可跳过的章节卡")
	probe("守灯章节 · 章节卡", "story")
	game.ui.skip_transition()
	check(game.state == "story" and game.ui.playing_dialogue(), "章节卡之后进入对话层")
	probe("守灯章节 · 剧情对话", "story")
	# 暂停状态：同样是非战斗冻结
	game.resume()
	check(game.state == "playing", "跳过对话后进入战斗")
	game.open_pause_menu()
	probe("守灯章节 · 暂停", "paused")
	# 冻结接口的“效果”也要有断言，不能只断言不报错：挂一个真实的 AnimatedSprite2D 观察 speed_scale。
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.add_frame("idle", ImageTexture.create_from_image(Image.create(4, 4, false, Image.FORMAT_RGBA8)))
	var probe_anim := AnimatedSprite2D.new()
	probe_anim.sprite_frames = frames
	game.player.visual.add_child(probe_anim)
	game.player.animation = probe_anim
	game._physics_process(1.0 / 60.0)
	check(probe_anim.speed_scale == 0.0, "暂停时静态图动作被冻结")
	game.resume()
	var clock_before: float=game.player.pose_clock
	game._physics_process(1.0 / 60.0)
	check(game.player.pose_clock>clock_before and probe_anim.speed_scale==0, "恢复战斗后模拟驱动动作推进，节点不自行播放")
	game.player.animation = null
	probe_anim.queue_free()
	game.open_pause_menu()
	# 升级面板状态
	game.resume()
	game.player.xp = game.player.xp_needed() + 1
	game.level_up()
	check(game.state == "upgrade", "升级面板冻结战斗")
	probe("守灯章节 · 升级面板", "upgrade")
	game.choose_upgrade(0)
	check(game.state == "playing", "选择祝福后恢复战斗")
	# 章节结算（换场转场）状态
	clear_chapter_now()
	check(game.state == "intermission", "守灯目标到时间后进入章节过场")
	probe("守灯章节 · 章节过场（灯芯仍在场）", "intermission")
	# 死亡重开：灯芯被摧毁 → 失败面板 → 重燃本章
	game.ui.skip_transition()
	game.ui.skip_dialogue()
	game.begin_chapter("lan_2_tower")
	fast_forward()
	var broken_beacon = game.beacon
	game.beacon.take_damage(999999)
	check(game.state == "lost", "灯芯被摧毁后进入失败面板")
	check(broken_beacon.hp <= 0 and is_instance_valid(broken_beacon), "破碎的灯芯留在场上作为画面，但不再结算")
	frozen_elapsed = game.elapsed
	game._physics_process(1.0 / 60.0)
	check(game.elapsed == frozen_elapsed, "失败面板期间不发生模拟")
	probe("失败面板（破碎灯芯仍在场）", "lost")

	# ---------------- 2. 决斗章节：决斗目标是敌人，与灯芯混用同一路径 ----------------
	game.restart_chapter()
	check(game.ui.transition_pending(), "重燃本章先播章节卡")
	check(is_instance_valid(game.beacon) and game.beacon != broken_beacon, "重燃本章重建了一盏新灯芯")
	check(count_beacons() == 1, "换幕后场上只保留一盏灯芯（无残留）")
	probe("重燃章节卡（灯芯已重建）", "story")
	fast_forward()
	game.begin_chapter("lan_3_yin")
	fast_forward()
	check(is_instance_valid(game.duel_target) and not is_instance_valid(game.beacon), "切换章节后旧灯芯被回收、决斗目标就位")
	game.open_pause_menu()
	probe("决斗章节 · 暂停", "paused")
	game.resume()

	# ---------------- 3. 同行者 + 灯芯 + 敌人 + 弹丸同时在场的暂停 ----------------
	game.begin_chapter("lan_4_together")
	fast_forward()
	check(game.has_ally(), "同行章节生成同行者")
	game.spawn_enemy("crawler", false, Vector2(420, 330))
	game.spawn_enemy("archer", false, Vector2(900, 560))
	game.ally.shot_timer = 0
	game.simulate(0.05)
	check(game.combat.projectiles.any(func(b): return b.friendly), "同行者射击生成了友方弹丸")
	game.open_pause_menu()
	probe("同行者+灯芯+敌人+弹丸 · 暂停", "paused")
	game.resume()

	# ---------------- 4. 旧三幕（没有灯芯的既有路径）不受影响 ----------------
	game.quit_flow()
	game.selected_mode = game.data.mode_index("campaign")
	game.selected_character = 1
	game.start_run("normal")
	check(game.state == "story" and not game.director.is_chronicle(), "旧三幕战役可开局")
	probe("旧战役 · 剧情对话", "story")
	game.resume()
	game.open_pause_menu()
	probe("旧战役 · 暂停", "paused")
	game.resume()

	# ---------------- 5. 真实引擎帧：让 SceneTree 自己驱动 _physics_process ----------------
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("story")
	fast_forward()
	game.begin_chapter("lan_2_tower")
	fast_forward()
	check(game.state == "playing" and game.has_method("simulate"), "守灯章节进入战斗")
	game.open_pause_menu()
	frozen_elapsed = game.elapsed
	game.set_physics_process(true)
	for i in range(30):
		await physics_frame
	check(game.state == "paused" and game.elapsed == frozen_elapsed, "真实物理帧下暂停保持冻结")
	game.resume()
	frozen_elapsed = game.elapsed
	game.begin_chapter("lan_2_tower")
	# 剧情状态下让引擎连续跑帧：v0.3.0 会在这里每帧刷 SCRIPT ERROR 并打断冻结循环。
	for i in range(30):
		await physics_frame
	check(game.state == "story" and game.elapsed == frozen_elapsed, "真实物理帧下剧情保持冻结")
	# 战斗状态下再让引擎跑一段真实帧：守灯章有灯芯、敌人与同行者同时在场。
	fast_forward()
	check(game.state == "playing" and is_instance_valid(game.beacon), "守灯章节进入真实战斗")
	for i in range(60):
		await physics_frame
	check(game.state == "playing" and game.elapsed > 0.0, "真实物理帧下守灯战斗持续推进")
	check(game.enemies.size() <= 64 and game.combat.projectiles.size() <= 240, "真实帧下容器上限仍然有效")
	game.set_physics_process(false)

	# ---------------- 6. 清理：换幕/重开后不残留场地对象 ----------------
	game.quit_flow()
	game.start_run("story")
	var leftovers := 0
	for child in game.actors.get_children():
		if child == game.player:
			continue
		if str(child.get_script()) == "" or child.get_script() == null:
			leftovers += 1
	check(leftovers == 0, "重开一局后 actors 只剩玩家（无残留场地对象）")

	print(("PASS" if failures == 0 else "FAIL") + ": %d runtime checks, %d freeze probes" % [checks, probes])
	print("RUNTIME-CLEAN: probes=%d checks=%d failures=%d" % [probes, checks, failures])
	# 与游戏退出路径一致：先停音频再释放场景，避免 Ogg 播放资源在退出时残留。
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)

## actors 容器里的灯芯数量（场地对象清理检查）。
func count_beacons() -> int:
	var total := 0
	for child in game.actors.get_children():
		if child.get_script() == preload("res://scripts/systems/beacon.gd"):
			total += 1
	return total

## 跳过章节卡与对话，直达战斗/抉择状态（与玩家按 Esc 跳过是同一路径）。
func fast_forward() -> void:
	# 开场序列：章节卡 → 对话 →（首次）机制说明，一次推到底。
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()
