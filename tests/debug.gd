extends SceneTree
## v0.3.1 调试侧边栏专项检查：开关与冻结、搜索与筛选、跳转（含前置回放）、
## 沙盒隔离（不写真实档案/成就）、三级重置与危险确认、面板不遮 HUD。
## 安全约定：本测试永不触碰 user://story.cfg 与 user://achievements.cfg —— 真实系统的
## 文件路径在测试里被换到 user://test-debug-* 临时文件，测试结束前删除。
var game
var checks := 0
var failures := 0
const Archive = preload("res://scripts/systems/story_archive.gd")
const Achievements = preload("res://scripts/systems/achievement_system.gd")

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("debug"):
		return
	call_deferred("run")
	var guard := create_timer(180.0)
	guard.timeout.connect(func():
		push_error("FAIL: debug 测试超时")
		print("FAIL: debug 测试超时（脚本错误可能中断了 run()）")
		quit(1))

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements.persist = false
	# 真实系统换到临时路径：clear_real_progress 这类危险动作只允许作用在临时文件上。
	var backups_baseline: Array = game.debug.list_backups()
	var real_story_before := FileAccess.file_exists("user://story.cfg")
	var real_ach_before := FileAccess.file_exists("user://achievements.cfg")
	var temp_story := "user://test-debug-real-story.cfg"
	var temp_ach := "user://test-debug-real-achievements.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_story))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_ach))
	var temp_archive = Archive.new(temp_story)
	temp_archive.remember("lan:lan_1_gate")
	temp_archive.record_ending("lan_quiet")
	var temp_achievements = Achievements.new(game.data.achievements, temp_ach)
	temp_achievements.grant("first_blood")
	# 真实系统整体换成临时文件（game.archive/achievements 也要换，因为
	# DebugDirector.enter_session() 会以 world 当前的系统作为“真实系统”）。
	game.archive = temp_archive
	game.achievements = temp_achievements
	game.debug.real_archive = temp_archive
	game.debug.real_achievements = temp_achievements
	check(str(game.debug.real_archive.save_path) == temp_story, "测试用的真实系统指向临时文件")
	check(str(game.debug.real_achievements.save_path) == temp_ach, "测试用的真实成就指向临时文件")

	# ---------------- 1. 输入映射与默认关闭 ----------------
	check(InputMap.has_action("debug_menu"), "调试侧边栏有独立输入动作")
	var f12 := false
	for event in InputMap.action_get_events("debug_menu"):
		if event is InputEventKey and event.physical_keycode == KEY_F12:
			f12 = true
	check(f12, "F12 映射到调试侧边栏")
	check(not game.ui.debug_open(), "调试侧边栏默认关闭（不影响正常模式）")
	check(game.debug.session_active == false, "默认不在调试会话中")

	# ---------------- 2. 从战斗中打开：冻结、层级、不遮 HUD ----------------
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("story")
	fast_forward()
	game.begin_chapter("lan_2_tower")
	fast_forward()
	check(game.state == "playing" and is_instance_valid(game.beacon), "守灯章节进入战斗")
	var elapsed_before: float = game.elapsed
	game.open_debug_overlay()
	var sidebar = game.ui.debug_layer
	check(game.ui.debug_open() and sidebar.visible, "F12 打开调试侧边栏")
	check(game.get_tree().paused, "打开侧边栏时整棵场景树暂停（剧情/战斗都不会继续）")
	check(sidebar.process_mode == Node.PROCESS_MODE_ALWAYS, "侧边栏在暂停时仍可操作")
	var rect: Rect2 = sidebar.PANEL_RECT
	check(rect.position.y >= 116.0 and rect.end.y <= 736.0, "调试面板不覆盖顶部 HUD 与底部按键提示")
	check(rect.size.x <= 1184.0 and rect.size.y <= 610.0, "调试面板不超出 1280x800 布局")
	check(sidebar.search != null and sidebar.scroll != null and sidebar.list != null, "侧边栏有搜索框、滚动容器与列表")
	# 用真实引擎帧验证冻结：SceneTree 暂停时 main._physics_process 根本不会被调用。
	game.set_physics_process(true)
	for i in range(12):
		await physics_frame
	game.set_physics_process(false)
	check(game.elapsed == elapsed_before, "侧边栏打开时战斗不推进（真实引擎帧）")

	# ---------------- 3. 覆盖范围：三角色/21章节/9结局/旧模式/难度/战斗/成就/存档 ----------------
	check(sidebar.rows.size() >= 60, "侧边栏条目覆盖全部内容：" + str(sidebar.rows.size()))
	var counts := {}
	for row in sidebar.rows:
		counts[str(row.category)] = int(counts.get(str(row.category), 0)) + 1
	check(counts.get("chapter", 0) == game.story.order.size() and counts.chapter == 21, "章节条目覆盖全部 21 个节点")
	check(counts.get("ending", 0) == 9, "结局条目覆盖九种结局")
	check(counts.get("route", 0) == 3, "路线条目覆盖三位角色")
	check(counts.get("legacy", 0) >= 3, "旧模式条目覆盖战役/猎场/无尽")
	check(counts.get("difficulty", 0) == 3, "难度条目覆盖三档")
	check(counts.get("combat", 0) >= 15, "关键战斗状态条目：" + str(counts.get("combat", 0)))
	check(counts.get("achieve", 0) >= 2 and counts.get("save", 0) >= 4, "成就与存档/重置条目存在")

	# ---------------- 4. 搜索与筛选 ----------------
	sidebar.search.text = "钟楼"
	sidebar.apply_filter()
	check(sidebar.visible_rows().size() >= 1 and sidebar.visible_rows().size() < sidebar.rows.size(), "搜索按标题/说明过滤：" + str(sidebar.visible_rows().size()))
	check(sidebar.visible_rows().any(func(row): return "失声钟楼" in str(row.title)), "搜索命中章节标题")
	sidebar.search.text = "lan_3_yin"
	sidebar.apply_filter()
	check(sidebar.visible_rows().any(func(row): return "lan_3_yin" in str(row.tags)), "搜索支持章节 id")
	sidebar.search.text = "不存在的词"
	sidebar.apply_filter()
	check(sidebar.visible_rows().is_empty(), "无结果时列表为空")
	sidebar.search.text = ""
	sidebar.apply_filter()
	sidebar.select_category("ending")
	check(sidebar.visible_rows().size() == 9, "分类筛选只显示结局")
	sidebar.select_category("all")
	check(sidebar.visible_rows().size() == sidebar.rows.size(), "全部类别显示所有条目")

	# ---------------- 5. 关闭后回到原状态 ----------------
	var state_before_close: String = game.state
	sidebar.close_sidebar()
	check(not game.ui.debug_open(), "侧边栏可以关闭")
	check(not game.get_tree().paused, "关闭后恢复运行")
	check(game.state == state_before_close and game.elapsed == elapsed_before, "关闭后回到打开前的状态，战斗时间不变")

	# ---------------- 6. 跳转章节：路径回放+前置注入，进入沙盒 ----------------
	var real_snapshot := snapshot_real()
	check(game.debug.find_path("lan_4_together").found, "条件章节能找到回放路径")
	sidebar.jump_chapter("lan_4_together")
	check(game.debug.session_active, "跳转后进入调试会话")
	check(game.archive == game.debug.sandbox_archive, "调试会话使用沙盒存档")
	check(game.story.current == "lan_4_together", "跳转到指定章节")
	check(game.story.flags.get("lan_yin_trusted", false), "回放路径带上了分支前置")
	check(game.state == "story" and game.ui.transition_pending(), "跳转走正常章节流程（章节卡）")
	check(game.director.mission.get("chapter_id", "") == "lan_4_together", "关卡导演收到目标章节任务")
	var leftovers := 0
	for child in game.actors.get_children():
		if child.get_script() == preload("res://scripts/systems/beacon.gd") and game.story.chapter("lan_4_together").get("objective", {}).get("kind", "") != "defend":
			leftovers += 1
	check(leftovers == 0, "跳转会清理上一个章节的场地对象")
	check(not game.ui.debug_open(), "跳转后自动关闭侧边栏")

	# ---------------- 7. 全部 21 章节与 9 结局都可跳转 ----------------
	for chapter_id in game.story.order:
		var found: Dictionary = game.debug.find_path(chapter_id)
		check(bool(found.found), "章节有可达路径：" + str(chapter_id))
		sidebar.jump_chapter(chapter_id)
		check(game.story.current == str(chapter_id), "跳转后当前章节正确：" + str(chapter_id))
		check(game.state == "story", "跳转后回到章节开场状态：" + str(chapter_id))
		check(game.chapter_missions.size() == 1, "跳转清理了章节任务缓存：" + str(chapter_id))
	var ending_ids: Array[String] = []
	for ending in game.data.story.get("endings", []):
		ending_ids.append(str(ending.id))
		var found: Dictionary = game.debug.find_ending_path(str(ending.route), str(ending.id))
		check(bool(found.found), "结局有回放路径：" + str(ending.id))
	var injected_before: int = game.debug.injected_flags.size()
	for ending_id in ending_ids:
		sidebar.jump_ending(ending_id)
		check(game.state == "ending", "跳转结局进入结局页：" + ending_id)
		check(game.ui.debug_banner_row.visible, "结局页显示调试横幅：" + ending_id)
	check(game.debug.injected_flags.size() == injected_before, "九种结局都靠回放达成，不需要额外注入条件")

	# ---------------- 8. 旧模式与难度跳转 ----------------
	sidebar.jump_legacy("campaign", "nightmare", 2)
	check(not game.director.is_chronicle() and game.director.index == 2, "跳到旧三幕第三幕")
	check(game.director.difficulty == "nightmare", "跳过难度即时生效")
	sidebar.jump_legacy("endless", "normal", 0, 2)
	check(game.director.run_mode == "endless" and game.director.cycle == 2, "跳到无尽长夜第 3 轮")
	sidebar.jump_legacy("hunt", "story", 0)
	check(game.director.run_mode == "hunt" and game.director.current().duration == 30, "跳到守卫猎场")
	sidebar.set_difficulty("nightmare")
	check(game.director.difficulty == "nightmare", "难度切换动作生效")
	sidebar.set_difficulty("story")

	# ---------------- 9. 关键战斗状态动作 ----------------
	sidebar.jump_chapter("lan_2_tower")
	fast_forward()
	sidebar.run_action("low_health")
	check(is_equal_approx(game.player.hp, game.player.max_hp * 0.18), "低生命动作")
	sidebar.run_action("heal_full")
	check(game.player.hp == game.player.max_hp, "满生命动作")
	sidebar.run_action("supplies")
	check(game.inventory.supplies.heal == 3 and game.inventory.supplies.bomb == 3, "补给动作")
	sidebar.run_action("elite")
	check(game.enemies.any(func(enemy): return enemy.elite), "生成精英动作")
	sidebar.jump_chapter("lan_2_tower")
	fast_forward()
	sidebar.run_action("wave")
	check(game.enemies.size() == 6, "一波敌人动作")
	sidebar.run_action("hazard")
	check(game.encounters.hazards.size() == 3, "落焰动作")
	sidebar.run_action("blackout")
	check(game.blackout > 0.0, "黑场动作")
	sidebar.run_action("kill_all")
	check(game.enemies.is_empty() and is_instance_valid(game.beacon), "清空敌人但保留灯芯")
	sidebar.run_action("boss")
	# v0.4.1 起守灯章节也声明了自己的守卫；这里断言"生成的是本章声明的那一个"，
	# 而不是笼统地找一只 boss（那会漏掉 brutes/sentinel 类型的守卫）。
	check(is_instance_valid(game.warden) and game.warden.kind == str(game.chapter_mission.get("warden_kind", "")),
		"召唤守卫动作生成的是本章声明的守卫：" + str(game.chapter_mission.get("warden_name", "")))
	sidebar.jump_chapter("lan_6_heart")
	fast_forward()
	sidebar.run_action("boss")
	check(is_instance_valid(game.warden), "声明了守卫的章节走正常守卫流程")
	sidebar.jump_chapter("lan_2_tower")
	fast_forward()
	sidebar.run_action("level_up_panel")
	check(game.state == "upgrade", "升级面板动作")
	sidebar.run_action("cooldowns")
	sidebar.run_action("relic_offer")
	check(game.state == "relic", "遗物面板动作")
	sidebar.run_action("shop")
	check(game.state == "shop" and game.inventory.gold >= 50, "行商动作")
	sidebar.run_action("fail_chapter")
	check(game.state == "lost", "强制失败动作进入失败面板")
	sidebar.jump_chapter("lan_2_tower")
	fast_forward()
	sidebar.run_action("time_skip")
	check(game.director.elapsed >= 20.0, "章节计时动作")
	sidebar.run_action("clear_chapter")
	check(game.state == "intermission", "立即完成本章动作")

	# ---------------- 10. 沙盒隔离：真实档案与成就不被写入 ----------------
	sidebar.jump_chapter("lan_1_gate")
	fast_forward()
	for i in range(12):
		game.spawn_enemy("crawler", false, Vector2(300 + i * 40, 300))
	for enemy in game.enemies.duplicate():
		enemy.take_damage(999999)
	check(game.kills >= 12, "调试会话内可以正常击杀")
	check(game.debug.sandbox_progress_summary().achievements != "0/%d" % game.data.achievements.achievements.size() or game.debug.sandbox_achievements.count("first_blood") == 1, "沙盒成就记录了调试达成")
	var now_snapshot := snapshot_real()
	check(str(now_snapshot) == str(real_snapshot), "调试过程没有写入真实档案与成就")
	check(snapshot_real().temp_story == real_snapshot.temp_story, "真实存档文件内容未被调试写入改动")

	# ---------------- 11. 结束会话 ----------------
	sidebar.invoke(func(): return game.debug.exit_session())
	check(not game.debug.session_active, "结束调试会话")
	check(game.archive == game.debug.real_archive and game.achievements == game.debug.real_achievements, "会话结束后换回真实系统")

	# ---------------- 12. 重置：本局 / 沙盒 / 真实（危险确认） ----------------
	sidebar.jump_chapter("lan_1_gate")
	fast_forward()
	sidebar.reset_run()
	check(game.state == "story" and game.story.current == "lan_1_gate", "重置本局：回到当前路线第一章")
	check(FileAccess.file_exists(temp_story), "重置本局不影响真实存档文件")
	# 沙盒重置
	check(FileAccess.file_exists(str(game.debug.sandbox_archive.save_path)), "沙盒存档存在")
	sidebar.reset_sandbox()
	check(not FileAccess.file_exists(str(game.debug.sandbox_archive.save_path)), "重置沙盒删除沙盒存档")
	check(FileAccess.file_exists(temp_story) and FileAccess.file_exists(temp_ach), "重置沙盒不动真实档案")
	# 危险操作：先武装，再确认
	sidebar.arm_danger()
	check(sidebar.pending_danger == "clear_real" and sidebar.danger_row.visible, "真实进度重置需要二次确认（已武装）")
	check(FileAccess.file_exists(temp_story), "仅武装时不会删除任何档案")
	sidebar.confirm_danger()
	check(not FileAccess.file_exists(temp_story) and not FileAccess.file_exists(temp_ach), "确认后清空真实进度")
	var backups: Array = game.debug.list_backups()
	check(backups.size() >= 2, "清空前自动备份了真实档案：" + str(backups.size()))
	var backup_text := ""
	for path in backups:
		backup_text += FileAccess.get_file_as_string(path)
	check(backup_text.find("lan_1_gate") >= 0, "备份内容包含清空前的数据（可恢复）")
	sidebar.restore_backup()
	check(FileAccess.file_exists(temp_story) and FileAccess.file_exists(temp_ach), "从备份恢复真实档案")
	check(FileAccess.get_file_as_string(temp_story).find("lan_1_gate") >= 0, "恢复后的档案内容正确")

	# ---------------- 13. 正常模式不受调试功能影响 ----------------
	sidebar.invoke(func(): return game.debug.exit_session())
	check(not game.get_tree().paused and not game.ui.debug_open(), "调试功能不残留暂停或面板")
	game.show_menu()
	check(game.state == "menu" and not game.ui.debug_banner_row.visible, "返回标题后调试横幅消失（会话已结束）")
	game.selected_mode = game.data.mode_index("campaign")
	game.start_run("normal")
	game.resume()
	check(game.state == "playing" and not game.debug.session_active, "正常模式照常开局")
	game.open_pause_menu()
	check(game.state == "paused" and not game.get_tree().paused, "正常暂停不依赖调试遮罩")

	# ---------------- 14. 清理测试用文件 ----------------
	for path in [temp_story, temp_ach]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	# 只删除本次运行新建的备份：用户/其它会话留下的备份一律不动。
	for row in game.debug.list_backups():
		if not row in backups_baseline:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(row))
	check(FileAccess.file_exists("user://story.cfg") == real_story_before, "测试没有改动真实 user://story.cfg 的存在状态")
	check(FileAccess.file_exists("user://achievements.cfg") == real_ach_before, "测试没有改动真实 user://achievements.cfg 的存在状态")

	print(("PASS" if failures == 0 else "FAIL") + ": %d debug checks" % checks)
	print("DEBUG-CLEAN: checks=%d failures=%d" % [checks, failures])
	# 与游戏退出路径一致：先停音频再释放场景，否则 Ogg 播放资源会在退出时残留
	# （隔离运行里实测到 16 个 AudioStreamOggVorbis / OggPacketSequencePlayback 泄漏）。
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)

## 真实进度与文件的快照，用于验证沙盒隔离。
func snapshot_real() -> Dictionary:
	var archive = game.debug.real_archive
	return {
		"memories": archive.memories.duplicate(),
		"endings": archive.endings.duplicate(),
		"echoes": archive.echoes.duplicate(),
		"victories": archive.victories,
		"achievements": game.debug.real_achievements.progress.duplicate(),
		"unlocked": game.debug.real_achievements.unlocked_ids.duplicate(),
		"temp_story": FileAccess.get_file_as_string(str(archive.save_path)) if FileAccess.file_exists(str(archive.save_path)) else ""
	}

func fast_forward() -> void:
	# 开场序列：章节卡 → 对话 →（首次）机制说明，一次推到底。
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()
