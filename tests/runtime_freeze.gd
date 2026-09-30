extends SceneTree
## 真实 SceneTree 回归测试（v0.3.0 hotfix）：actors 异构容器与非战斗冻结循环。
##
## 复现的真实错误（修复前每个物理帧一条，真实日志出处）：
##   SCRIPT ERROR: Invalid access to property or key 'animation' on a base object
##   of type 'Node2D' (beacon.gd) at: _physics_process (res://scripts/main.gd:738)
## 原因：actors 容器同时装着 ActorBase 与纯 Node2D 场地对象（灯芯）；守灯章节卡/剧情/暂停/
##      升级/结算等非 playing 状态下直接读取 actor.animation，在没有该属性的灯芯上抛错，
##      并让 _physics_process 在灯芯处中断（其后的节点不冻结、HUD 与视野刷新被跳过）。
## 现行规则（AGENTS.md）：遍历 actors 必须做类型判断、禁止属性探测；
##      ActorBase 提供显式 set_animation_frozen(frozen) 冻结/还原接口。
##
## 覆盖：守灯章节卡、守灯剧情对话、暂停、升级、换章（结算→抉择→下一章）、死亡重开；
##      同时核对冻结语义（有动画者停帧、恢复模拟时还原、灯芯不 tick、模拟不推进）
##      与真实存档零写入。错误只在真实物理帧里出现，旧测试全部关掉了物理处理。
## 运行：python3 tools/test_isolated.py --suites runtime_freeze
##      （测试必须在隔离沙盒里跑；直接 --script 会被上方护栏拒绝，避免读到真实 user:// 存档。）
##      tools/build.py 默认会连同全部套件断言 0 SCRIPT ERROR / 0 ERROR。

const SAVE_FILES: Array[String] = ["user://story.cfg", "user://achievements.cfg", "user://audio.cfg", "user://updates.cfg"]
const DEFEND_CHAPTER := "lan_2_tower"
const DEFEND_CHAPTER_LATE := "lan_4_together"

var game
var checks := 0
var failures := 0
var hashes_before: Dictionary = {}

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("runtime_freeze"):
		return
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func file_md5(path: String) -> String:
	if not FileAccess.file_exists(path):
		return "<missing>"
	return FileAccess.get_file_as_string(path).md5_text()

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame

## 走真实路径回到战斗：跳过章节卡 → 剧情里按“跳过/继续”（与玩家 Esc 同一条 resume 通道）。
func to_playing() -> void:
	for i in range(4):
		if game.state == "playing":
			return
		game.ui.skip_transition()
		game.resume()

func check_advances(actor: Node,label: String) -> void:
	var before: float=actor.pose_clock
	await frames(2)
	check(actor.pose_clock>before and actor.animation.speed_scale==0,label)

func run() -> void:
	for path in SAVE_FILES:
		hashes_before[path] = file_md5(path)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	# 先关持久化，再让任何流程运行：本测试只读真实档案，不写 story.cfg / achievements.cfg。
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements.persist = false
	await process_frame
	check(game.state == "menu", "开场处于标题")

	# ---------------------------------------------------------------- 1. 守灯章节卡
	game.selected_character = 0  # 岚：lan_2_tower 属于岚线
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run()
	check(game.state == "story", "开局进入章节卡状态")
	check(not is_instance_valid(game.beacon), "非守灯章节没有灯芯")
	# 探针：给玩家挂一个真实 AnimatedSprite2D，验证“冻结循环”对有动画者仍然生效。
	# 当前源树没有 assets/animations/*.tres，正式包里部分角色会带动画；两态都必须正确。
	# 注意 start_run() 会重建玩家，探针必须在它之后挂。
	var probe := AnimatedSprite2D.new()
	probe.sprite_frames = SpriteFrames.new()
	game.player.animation = probe
	await frames(3)
	check(probe.speed_scale == 0.0, "章节卡期间角色动画停帧")

	game.begin_chapter(DEFEND_CHAPTER)
	check(game.state == "story", "守灯章节进入章节卡")
	check(game.ui.transition_pending(), "守灯章节卡已挂起")
	check(is_instance_valid(game.beacon), "守灯章节生成了灯芯")
	check(game.beacon.get_parent() == game.actors, "灯芯与 ActorBase 同处 actors 异构容器")
	check(game.player.has_method("set_animation_frozen"), "ActorBase 提供显式冻结接口")
	check(not game.beacon.has_method("set_animation_frozen"), "灯芯不是 ActorBase：冻结循环必须靠类型判断跳过")
	var beacon_card_start: float = game.beacon.elapsed
	await frames(5)  # 修复前：这里每个物理帧一条 SCRIPT ERROR（beacon.gd / main.gd:738）
	check(game.beacon.elapsed == beacon_card_start, "章节卡期间灯芯不 tick")
	check(probe.speed_scale == 0.0, "灯芯在场时角色动画仍停帧")

	# ---------------------------------------------------------------- 2. 剧情对话
	game.ui.skip_transition()
	check(game.ui.playing_dialogue(), "章节卡结束后进入剧情对话")
	await frames(3)
	check(game.state == "story", "剧情播放期间没有进入战斗")
	check(game.beacon.elapsed == beacon_card_start, "剧情期间模拟与灯芯冻结")

	game.resume()  # 剧情里 resume = 跳过整段（内部 skip_dialogue → 继续）
	check(game.state == "playing", "剧情跳过后回到战斗")
	await frames(3)
	check(game.beacon.elapsed > beacon_card_start, "战斗中灯芯正常 tick")
	await check_advances(game.player,"战斗中角色动作由模拟推进")

	# ---------------------------------------------------------------- 3. 暂停
	# 敌人探针加在灯芯之后：修复前循环会在灯芯处中断，灯芯之后的节点不会被冻结。
	game.spawn_enemy("crawler")
	var last_enemy = game.enemies.back()
	check(is_instance_valid(last_enemy), "战斗中可生成敌人")
	var enemy_probe := AnimatedSprite2D.new()
	enemy_probe.sprite_frames = SpriteFrames.new()
	last_enemy.animation = enemy_probe
	await frames(2)
	await check_advances(last_enemy,"战斗中敌人动作由模拟推进")
	var freeze_pose: float=game.player.pose_clock
	var freeze_elapsed: float = game.elapsed
	var freeze_beacon: float = game.beacon.elapsed
	game.open_pause_menu()
	check(game.state == "paused", "暂停面板打开")
	await frames(4)
	check(game.elapsed == freeze_elapsed, "暂停期间模拟不推进")
	check(game.player.pose_clock==freeze_pose,"暂停期间动作时钟不推进")
	check(game.beacon.elapsed == freeze_beacon, "暂停期间灯芯不 tick")
	check(probe.speed_scale == 0.0, "暂停期间角色动画停帧")
	check(enemy_probe.speed_scale == 0.0, "暂停期间敌人（灯芯之后入容器）动画停帧")
	game.resume()
	check(game.state == "playing", "暂停恢复回到战斗")
	await frames(2)
	await check_advances(game.player,"暂停恢复后角色动作推进")
	await check_advances(last_enemy,"暂停恢复后敌人动作推进")

	# ---------------------------------------------------------------- 4. 升级
	game.player.xp = game.player.xp_needed()
	game.level_up()
	check(game.state == "upgrade", "升级面板打开")
	var upgrade_elapsed: float = game.elapsed
	await frames(3)
	check(game.elapsed == upgrade_elapsed, "升级期间模拟不推进")
	check(probe.speed_scale == 0.0, "升级期间角色动画停帧")
	check(enemy_probe.speed_scale == 0.0, "升级期间敌人动画停帧")
	check(game.upgrades.offers.size() > 0, "升级有可选祝福")
	game.choose_upgrade(0)
	check(game.state == "playing", "选择升级后回到战斗")
	await frames(2)
	await check_advances(game.player,"升级结束后动作推进")

	# ---------------------------------------------------------------- 5. 换章
	var old_beacon = game.beacon
	var finished_chapter: String = game.story.current
	game.director.finish_mission()
	check(game.state == "intermission", "守灯目标达成进入章节结算")
	await frames(3)
	check(is_instance_valid(old_beacon), "结算帧里旧灯芯仍在场（异构容器遍历）")
	check(probe.speed_scale == 0.0, "结算期间角色动画停帧")
	check(enemy_probe.speed_scale == 0.0, "结算期间敌人动画停帧")
	game.ui.skip_transition()
	check(game.ui.playing_dialogue(), "章节完成卡进入结局对话")
	game.ui.skip_dialogue()
	check(game.state == "choice", "守灯章节结算后有抉择")
	var options: Array = game.story.options_for(game.story.current)
	check(options.size() > 0, "抉择有选项")
	game.choose_story_option(str(options[0].id))
	check(game.story.current != finished_chapter, "抉择后推进到下一章")
	check(game.state == "story", "下一章回到章节卡")
	await frames(2)
	check(not is_instance_valid(old_beacon), "换章后旧灯芯已释放")

	# ---------------------------------------------------------------- 6. 死亡重开
	game.begin_chapter(DEFEND_CHAPTER_LATE)
	check(is_instance_valid(game.beacon), "另一守灯章节灯芯在场")
	to_playing()
	check(game.state == "playing", "守灯章节进入战斗")
	await frames(2)
	var late_beacon = game.beacon
	game.player.invulnerable = 0.0
	game.player.take_damage(999999.0)
	check(game.state == "lost", "玩家阵亡进入失败面板")
	await frames(4)
	check(is_instance_valid(late_beacon), "失败面板期间灯芯仍在场")
	check(probe.speed_scale == 0.0, "失败面板期间角色动画停帧")
	game.restart_chapter()
	check(game.state == "story", "重燃本章回到章节卡")
	check(game.story.current == DEFEND_CHAPTER_LATE, "重燃的是同一章")
	check(is_instance_valid(game.beacon) and game.beacon != late_beacon, "重燃后灯芯重建")
	check(game.chapter_missions.has(DEFEND_CHAPTER_LATE), "重燃复用章节任务缓存")
	check(str(game.chapter_mission.get("kind", "")) == "defend", "重燃任务仍是守灯")
	await frames(3)
	check(not is_instance_valid(late_beacon), "旧灯芯已释放")
	to_playing()
	check(game.state == "playing", "重燃后可以再次回到战斗")
	await frames(2)
	await check_advances(game.player,"重燃后动作推进")

	# ---------------------------------------------------------------- 7. 清理与存档核对
	# 探针是测试自建的 AnimatedSprite2D：显式释放，避免引擎在退出时报告资源泄漏。
	game.player.animation = null
	probe.free()
	if is_instance_valid(last_enemy):
		last_enemy.animation = null
	enemy_probe.free()
	var dirty: Array[String] = []
	for path in SAVE_FILES:
		if file_md5(path) != hashes_before[path]:
			dirty.append(path)
	check(dirty.is_empty(), "测试未写入真实存档：" + str(dirty))

	if failures > 0:
		print("FAIL: runtime freeze checks=%d failures=%d" % [checks, failures])
		quit(1)
		return
	print("PASS: %d runtime-freeze checks; defend card, story, pause, upgrade, chapter change, death restart (real SceneTree frames)" % checks)
	# 走游戏自己的退出清理（停音频→0.3秒→quit），避免退出时残留音频资源被引擎计为泄漏。
	game.request_quit()
