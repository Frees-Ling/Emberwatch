extends SceneTree
## RunMetrics 不变量（v0.6.0）。
##
## 这些断言保护的是**口径**，不是平衡结果：
##   · 一次出怪机会只产生一条终止记录（互斥），失败原因之和 == 尝试数
##   · 软上限（每幕声明）与硬上限（全局 64）分开记——前者是设计参数，
##     后者是性能护栏，撞到后者的含义完全不同
##   · **同时蓄力上限属于攻击调度，不是出怪约束**——两者回答不同问题：
##     「为什么场上的怪没继续增加」vs「为什么怪很多但攻击压力没上来」
##   · debug 来源不进入平衡统计（否则固定种子报告被调试工具污染）
##   · 重燃本章不重置 run 级累计，只推进尝试序号
##   · 默认不写盘、不碰 user://
##
## 注意：本套件**不断言**「后章应该更难」这类尚未验证的平衡结论。
## 测试保护规则；报告验证趋势；真人验证体验。
const Isolate = preload("res://tests/isolate_guard.gd")
const Metrics = preload("res://scripts/systems/run_metrics.gd")

var game
var checks := 0
var failures := 0


func _initialize() -> void:
	if not Isolate.require_sandbox("metrics"):
		return
	call_deferred("run")
	var guard := create_timer(120.0)
	guard.timeout.connect(func():
		push_error("FAIL: metrics 测试超时")
		print("FAIL: metrics 测试超时（脚本错误可能中断了 run()）")
		quit(1))


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)


## 开场序列：章节卡 → 对话 →（首次）机制说明，一次推到底。
## 与其它套件一致——不推完就永远进不了 "playing"，simulate() 一步都不会走。
func fast_forward() -> void:
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()


## 终止记录之和必须等于尝试数：这是"互斥"的可执行定义。
func terminal_sum(m) -> int:
	return m.spawn_success + m.spawn_blocked_soft_cap + m.spawn_blocked_hard_cap \
		+ m.spawn_blocked_budget + m.spawn_blocked_quota + m.spawn_blocked_space + m.spawn_no_valid_kind


func run() -> void:
	# ---------------- 1. 纯单元：口径互斥与计数 ----------------
	var m = Metrics.new()
	check(m.spawn_attempts == 0 and terminal_sum(m) == 0, "新建实例所有计数为 0")

	m.note_spawn_opportunity()
	m.note_spawn_opportunity()
	check(m.spawn_opportunities == 2, "机会计数独立于尝试计数")
	check(m.spawn_attempts == 0, "只有机会、没有尝试时尝试数为 0")

	m.note_spawn("director", Metrics.SPAWN_SUCCESS, "crawler", "basic")
	m.note_spawn("director", Metrics.SPAWN_BLOCKED_SOFT_CAP)
	m.note_spawn("director", Metrics.SPAWN_BLOCKED_HARD_CAP)
	m.note_spawn("director", Metrics.SPAWN_BLOCKED_BUDGET)
	m.note_spawn("director", Metrics.SPAWN_NO_VALID_KIND)
	check(m.spawn_attempts == 5, "五次尝试记五次")
	check(terminal_sum(m) == m.spawn_attempts, "终止记录之和 == 尝试数（互斥口径）")
	check(int(m.spawn_by_kind.get("crawler", 0)) == 1, "成功出怪按种类计数")
	check(str(m.spawn_by_combo.get("basic", "")) == "1", "成功出怪按组合计数")
	check(int(m.spawn_by_source.get("director", 0)) == 5, "按来源计数")

	# ---------------- 2. 攻击闸门独立于出怪闸门 ----------------
	# 起手在 begin_windup() 计；被挡在 can_begin_attack() 计（去重后）。
	m.note_attack_started()
	m.note_attack_blocked(Metrics.ATTACK_BLOCKED_CONCURRENCY)
	m.note_attack_blocked(Metrics.ATTACK_BLOCKED_OTHER)
	check(m.attack_started == 1, "起手计数")
	check(m.attack_blocked_concurrency == 1, "并发上限挡住的次数")
	check(m.attack_blocked_other == 1, "其它攻击闸门（如唱钟窗口）单独计数")
	check(m.attack_attempts_total() == 3, "尝试数由三部分推导，不单独累加")
	check(m.spawn_attempts == 5, "**攻击计数不得污染出怪计数**")

	# ---------------- 3. 分段与重燃语义 ----------------
	m.begin_chapter("lan_1_gate")
	check(m.chapter_id == "lan_1_gate" and m.attempt_index == 1, "进入章节：尝试序号归 1")
	m.begin_attempt()
	m.begin_attempt()
	check(m.attempt_index == 3, "重燃推进尝试序号")
	check(m.spawn_attempts == 5, "**重燃不重置 run 级累计**——否则分不出一次通过与重打三次")
	m.begin_act(4)
	check(m.act_index == 4, "幕分段")
	m.reset()
	check(m.spawn_attempts == 0 and m.attack_attempts_total() == 0 and m.chapter_id == "", "新的一局完整重置")
	check(m.run_index == 1, "重置推进 run 序号（保留跨局可辨识）")
	# RefCounted 由引用计数回收，不能 free()。

	# ---------------- 4. 集成：真实运行里驱动出怪与攻击闸门 ----------------
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.mark_briefings_seen()
	game.achievements.persist = false
	game.tutorial.persist = false
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("normal",806011)
	game.begin_chapter("lan_1_gate")
	fast_forward()
	check(game.state == "playing", "进入 lan_1_gate 战斗状态（实际 %s）" % game.state)
	game.player.shot_timer=60 # 保留敌人足够久以观察真实攻击起手，避免随机清场令统计断言漂移。
	check(game.metrics.spawn_attempts == 0, "刚进章还没跑模拟时无出怪记录")

	for i in range(600):        # 约 20 秒
		# 期间可能弹出升级/遗物/休整面板（不处理就永远停在非 playing 状态）。
		if game.state == "upgrade": game.choose_upgrade(0)
		elif game.state == "relic": game.decline_relic()
		elif game.state == "rest": game.choose_rest(-1)
		game.simulate(1.0 / 30.0)
	var mm = game.metrics
	check(mm.spawn_attempts > 0, "跑一段时间后确有出怪尝试：" + str(mm.spawn_attempts))
	check(terminal_sum(mm) == mm.spawn_attempts,
		"真实运行下终止记录之和仍等于尝试数（%d vs %d）" % [terminal_sum(mm), mm.spawn_attempts])
	check(mm.spawn_opportunities >= mm.spawn_attempts,
		"机会数不少于尝试数（软上限挡住的没有进入决策流程）")
	check(int(mm.spawn_by_source.get("director", 0)) == mm.spawn_attempts,
		"本段全部来自导演出怪")
	check(mm.attack_started > 0, "跑一段时间后确有攻击真正起手")
	check(mm.attack_attempts_total() >= mm.attack_started, "尝试数不少于起手数")

	var snap: Dictionary = mm.snapshot(game)
	check(snap.has("segment") and snap.has("spawn") and snap.has("population") and snap.has("attack"),
		"snapshot 含四个分区")
	# 硬上限从 v0.6.0 起**分层**：长夜纪事在 64 之上叠加 swarm 加成（廉价小怪的独立预算
	# 会把同屏数量推高），旧三幕 / 猎场 / 无尽仍严格等于 64。
	# 断言因此不能写死一个常数——那会在调整加成时变成"改了数据就得改测试"，
	# 而它真正要守的是**分层语义**：基数照旧，只有纪事拿加成。
	check(int(snap["population"]["hard_cap"]) == game.hard_enemy_cap(),
		"snapshot 报告的硬上限与 world.hard_enemy_cap() 一致（%d）" % int(snap["population"]["hard_cap"]))
	check(game.director.is_chronicle() and game.hard_enemy_cap() > Metrics.HARD_CAP,
		"长夜纪事的硬上限高于基数 %d（实际 %d）" % [Metrics.HARD_CAP, game.hard_enemy_cap()])
	# 临时摘掉 mission 来观察"非纪事"的一侧，然后**原样放回**：
	# 这一段之后还有出怪与攻击队列的断言，状态被改动会让它们测到别的东西。
	var saved_mission: Dictionary = game.director.mission
	game.director.mission = {}
	check(game.hard_enemy_cap() == Metrics.HARD_CAP,
		"非纪事模式的硬上限严格等于基数 %d，不吃 swarm 加成" % Metrics.HARD_CAP)
	game.director.mission = saved_mission
	check(game.hard_enemy_cap() > Metrics.HARD_CAP, "放回 mission 后重新吃加成（状态已还原）")
	check(int(snap["population"]["soft_cap"]) > 0, "snapshot 报告本幕软上限")
	check(float(snap["population"]["threat_budget"]) > 0.0, "snapshot 报告当时的威胁预算")

	# ---------------- 5. debug 来源不污染平衡统计 ----------------
	var before_attempts: int = mm.spawn_attempts
	game.spawn_enemy("crawler", false, Vector2.INF, 1.0, "debug")
	check(mm.spawn_attempts == before_attempts, "debug 出怪不进入平衡统计")

	# ---------------- 5b. 攻击队列去重（口径正确性） ----------------
	# 真实事故：被并发上限挡住的敌人 attack_timer 仍 <= 0，下一帧会再调一次，
	# 一直空转到成功。按调用次数统计会得到「98% 被挡」这种被放大成假象的数字
	# （实测某格 12184 次调用 / 1200 帧 ≈ 10 次/帧，而全屏才 27 只敌人）。
	# 因此每个等待中的敌人只允许上报一次，拿到令牌时清零。
	game.clear_combat_enemies()
	# 走 director.windup_cap()（唯一入口），不自己重算——否则门槛一改，
	# 这个套件就会用旧口径铺名额，测的东西和实现不是同一件事。
	var cap: int = game.director.windup_cap()
	var blockers: Array = []
	for i in range(cap):
		var b = game.spawn_enemy("brute", false, Vector2(220 + i * 40, 300))
		if b != null:
			b.phase = "windup"
			blockers.append(b)
	var waiter = game.spawn_enemy("brute", false, Vector2(640, 300))
	check(blockers.size() == cap, "已铺满 %d 个同时蓄力名额" % cap)
	var blocked0: int = mm.attack_blocked_concurrency
	var started0: int = mm.attack_started
	for i in range(10):
		game.can_begin_attack(waiter)
	check(mm.attack_blocked_concurrency - blocked0 == 1,
		"被挡住的敌人在连续 10 次调用中只上报 1 次（实际 %d）" % (mm.attack_blocked_concurrency - blocked0))
	check(mm.attack_started == started0, "被挡住时不计入起手")
	# 让出一个名额：再次调用应放行，并清掉等待标志
	blockers[0].phase = "approach"
	check(game.can_begin_attack(waiter), "有令牌时放行")
	check(mm.attack_started == started0,
		"**问许可不计入起手**——起手只在 begin_windup() 里计，否则无冷却守卫的调用方会按帧放大")
	check(mm.attack_blocked_concurrency - blocked0 == 1, "放行不额外增加被挡计数")
	game.clear_combat_enemies()

	# ---------------- 6. 采样有界、不写盘 ----------------
	check(mm.samples.size() <= Metrics.SAMPLE_CAP, "时间序列有上限，不会无限增长")
	check(mm.peak_enemy_count >= 0 and mm.peak_projectiles >= 0, "峰值已记录")
	var user_dir := OS.get_user_data_dir()
	check(user_dir.begins_with("/") or user_dir.contains(":"), "user:// 路径可解析")
	check(mm.detailed == (OS.get_environment("EMBERWATCH_METRICS") == "1"),
		"高粒度采样仅由 EMBERWATCH_METRICS=1 开启，默认关闭")

	print(("PASS" if failures == 0 else "FAIL") + ": %d metrics checks" % checks)
	print("METRICS-CLEAN: checks=%d failures=%d" % [checks, failures])
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)
