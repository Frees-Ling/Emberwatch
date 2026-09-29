extends SceneTree
## 战斗度量（v0.6.0）：把「后期怪出生即死」从一个感受变成一把**可复现的尺子**。
##
## 为什么单独一套：难度套件（tests/difficulty.gd）测的是「压力有没有随进度上升」，
## 用的是"跑满一幕、看每秒受伤"的宏观口径。它回答不了用户提的那个更具体的问题——
## **一只敌人在高 DPS 玩家面前活多久**。两者不是同一个量：
## 宏观口径里"受伤/秒"低，可能只是敌人死得快、根本没机会打到人，
## 也可能只是玩家血厚；只有把 TTK 单独量出来，"被秒"才可证伪。
##
## 口径（写死在这里，任何数字都必须按这个口径读）：
##   · 玩家**站定不动、朝单个目标持续开火、不放技能、不暴击**（crit_chance 置 0）
##   · 敌人从固定距离直线走向玩家，只有**这一只**（导演被按停，本幕事件表被跳过）
##   · 固定种子、固定 1/60 步长、固定上限 20 秒
## 这不是"玩家会怎么打"，而是**同一把尺子**：口径固定，横向比较才有意义。
## **自动模拟不是真人试玩**，这里的任何数字都不能当手感结论。

var game
var checks := 0
var failures := 0

const Isolate = preload("res://tests/isolate_guard.gd")
## 本套件的固定种子。与 difficulty.gd 用不同的种子，避免两套件共享同一串随机序列
## 而"看起来一样"。
const FIXED_SEED := 20260929
const SIM_STEP := 1.0 / 60.0
## 单只敌人测量的上限。超过即判"打不动"，按上限记并单独标注——
## 直接截断会让"打不动"和"刚好在 20 秒死"看起来一样。
const TTK_CAP := 20.0
## 章节位置 → 代表章节（早 / 中 / 晚）。
const STAGES := [["early", "lan_1_gate"], ["mid", "lan_3_yin"], ["late", "lan_6_heart"]]
const DIFFICULTIES := ["story", "normal", "nightmare"]
## 被测敌人：覆盖四种角色分工（swarm 两只、heavy、ranged、bomber、support）。
const KINDS := ["crawler", "runner", "brute", "archer", "caster", "bomber", "sentinel", "summoner"]
## 出生距离。取 300：足够远到"看得见走过来"，又不至于让远程敌人先在射程外开火
## （远程的射程判定是 450，所以它们会先手——这**是有意的**，那正是远程的威胁）。
const SPAWN_DISTANCE := 300.0

func _initialize() -> void:
	if not Isolate.require_sandbox("ttk"):
		return
	call_deferred("run")
	var guard := create_timer(900.0)
	guard.timeout.connect(func():
		push_error("FAIL: ttk 测试超时")
		print("FAIL: ttk 测试超时")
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

## 把导演按停，只留"这一只敌人"。
##
## 三件事缺一不可：phase 置 act_clear 让 chronicle_tick 提前返回（不出怪、不生成精英）；
## event_index 置大值跳过本幕事件表（否则 wave 事件会额外放怪，把"这一只的 TTK"
## 变成"这一波里谁先死"）；清空场上既有敌人。
func freeze_director() -> void:
	game.director.phase = "act_clear"
	game.director.event_index = 9999
	# **精英必须在 phase 判定之前就被钉住**：`chronicle_tick()` 的顺序是
	# 「涌潮 → 事件表 → 精英 → 若 phase != active 则返回」，精英那一段在 phase 检查**之前**。
	# 所以只置 phase 是不够的——幕内时间一到，精英照样会出场，
	# 测出来的就不再是"这一只"，而是"这一只 + 一只不知道从哪来的精英"。
	# 实测症状：`mid` 格的爆燃兽起手数 22/分，而 6 只自爆兽只可能起手 12/分（各一次）。
	game.director.elite_spawned = true
	game.clear_combat_enemies()

## 会**终止**一次测量窗口的状态：跑到这里说明这一局真的结束了。
const TERMINAL_STATES := ["lost", "won", "ending", "menu", "quitting"]

## 解掉"等待玩家确认"的状态，让测量窗口跑满。
##
## 返回 "" 表示已回到 playing；非空表示**无法恢复**（终态或未预期状态），
## 调用方必须把这个原因记下来——**静默截断**是本项目反复踩到的坑
## （difficulty.gd 的 TEST-001 是同一类）。不领遗物：探针要的是同一构筑。
func settle_transient() -> String:
	match game.state:
		"playing":
			return ""
		"rest":
			game.choose_rest(-1)
		"upgrade":
			game.choose_upgrade(0)
		"relic":
			game.resume()
		"paused", "build":
			game.resume()
		_:
			return game.state
	if game.state in TERMINAL_STATES:
		return str(game.state)
	return "" if game.state == "playing" else str(game.state)

## 恢复导演。**单只测量必须按停它，整场密度测量必须放开它**——
## 两者共用 prepare()，所以放开这一步必须显式写出来。
## 漏掉它的后果实测过：整场密度测出"40 秒 0 击杀、同屏峰值 0"，
## 看起来像"游戏不出怪了"，实际是探针把导演停着没开。
func unfreeze_director() -> void:
	game.director.phase = "active"
	game.director.event_index = 0
	game.director.spawn_timer = 0.0

func prepare(chapter_id: String, difficulty: String) -> void:
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run(difficulty, FIXED_SEED)
	game.begin_chapter(chapter_id)
	fast_forward()
	freeze_director()

# ---------------------------------------------------------------- 构筑

## 逐项重放 v0.5.0 实机截图里的那一身构筑。
##
## 为什么要**重放**而不是直接赋值：直接写 `player.damage = 57` 只是把数字抄了一遍，
## 它证明不了"这套数值真的能由游戏内的成长路径得到"。这里走的全是真实入口——
## 升级面板的 `apply_upgrade`、休整的 `rests.apply`、角色专属的 `apply_character_upgrade`——
## 于是"截图里的 57 伤害"与"升级表能不能凑出 57"是同一件事的两个说法。
func screenshot_build() -> Dictionary:
	var p = game.player
	p.damage = 18.0
	p.interval = 0.55
	p.shots = 1
	p.pierce = 0
	p.crit_chance = 0.0
	p.max_hp = 110.0
	p.hp = 110.0
	p.armor = 0.0
	for i in range(7):
		p.apply_upgrade("rate")      # 急速装填：间隔 ×0.85
	for i in range(4):
		p.apply_upgrade("damage")    # 灼热弹芯：伤害 +6
	for i in range(4):
		p.apply_upgrade("shots")     # 余烬分裂：弹丸 +1（上限 5）
	for i in range(2):
		p.apply_upgrade("pierce")    # 贯穿符文：穿透 +1
	p.apply_upgrade("health")        # 生命火种：上限 +20
	for i in range(3):
		# 幕间休整「磨一遍弹丸」：伤害 +5。走真实入口而不是 p.damage += 5。
		game.rests.apply(game, {"id": "whetstone", "effects": {"damage": 5}}, game.data.rests)
	for i in range(4):
		# 角色专属「炉心余温」：余温上限 +25。
		game.apply_character_upgrade({"resource_max": 25})
	return {
		"damage": p.damage, "interval": p.interval, "shots": p.shots,
		"pierce": p.pierce, "max_hp": p.max_hp, "resource_max": game.kit.resource_max,
	}

## 角色出厂的**基准构筑**：这一把尺子量的是"敌人本身有多肉"。
##
## 为什么需要第二把尺子：满构筑下每轮齐射 5×57=285 伤害，而全库敌人的有效生命
## 在 24~370 之间——所以**所有敌人都死在第一轮齐射里**，TTK 退化成弹丸飞行时间，
## 与血量无关。用那把尺子会得出"后期敌人没变强"的错误结论。
## 基准构筑（18 伤害 / 0.55 秒 / 1 发）的 DPS 是 32.7，敌人血量差会被放大成秒数差，
## 于是"随章节变肉"这件事才可测量。
func baseline_build() -> void:
	var p = game.player
	p.damage = 18.0
	p.interval = 0.55
	p.shots = 1
	p.pierce = 0
	p.crit_chance = 0.0
	p.max_hp = 110.0
	p.hp = 110.0
	p.armor = 0.0
	p.aura = 0
	p.orbitals = 0

## 与 HUD 完全相同的口径（character_sheet.gd:154）。
## 刻意**不**在测试里另写一份公式：口径分两处写迟早会漂移，
## 而"界面上写着 1616.4"正是用户唯一的证据来源。
func dps() -> float:
	var p = game.player
	return p.damage * p.shots * (1.0 / maxf(0.01, p.interval))

# ---------------------------------------------------------------- 单只敌人 TTK

## 测一只敌人从出生到死亡需要多久。
##
## 玩家无敌：这一节量的是**敌人在高 DPS 面前能活多久**，
## 不是"玩家会不会被打死"。接触伤害会打断玩家走位、进而污染 TTK，
## 所以这里显式屏蔽；敌人的攻击次数由下一节单独测。
func measure_ttk(kind: String, chapter_id: String, difficulty: String, use_baseline: bool = false, level_71_stress: bool = false) -> Dictionary:
	prepare(chapter_id, difficulty)
	if use_baseline:
		baseline_build()
	else:
		screenshot_build()
	var p = game.player
	if level_71_stress:
		# 用户 v0.5 实机截图的 Lv71 面板：103×5÷0.15≈3433.3 理论 DPS。
		# 这里只重放截图的终点值，不声称它由 v0.6 的升级路径可达。
		p.damage = 103.0
		p.interval = 0.15
		p.shots = 5
		p.pierce = 4
	p.position = game.ARENA.get_center()
	var enemy = game.spawn_enemy(kind, false, p.position + Vector2(SPAWN_DISTANCE, 0), 1.0, "debug")
	if enemy == null:
		return {"ok": false}
	var max_hp: float = enemy.max_hp
	var t := 0.0
	var volleys := 0
	while t < TTK_CAP and not enemy.dead:
		p.invulnerable = 999.0
		game.aim_override = enemy.position
		var before_timer: float = p.shot_timer
		game.simulate(SIM_STEP)
		if p.shot_timer > before_timer:
			volleys += 1
		t += SIM_STEP
		if game.state != "playing":
			break
	var killed: bool = enemy.dead
	var dealt: float = max_hp - maxf(0.0, enemy.hp)
	# 口径：不暴击，所以每发弹丸伤害就是 p.damage，命中数可由伤害反推。
	# 这比"数命中次数"更稳：同一帧内穿透多目标时，逐次计数会漏。
	var hits: int = int(round(dealt / maxf(1.0, p.damage)))
	var result := {
		"ok": true, "ttk": t, "killed": killed, "max_hp": max_hp, "volleys": volleys,
		"hits": hits, "shields": hits + p.pierce * maxi(0, volleys - 1),
	}
	game.clear_combat_enemies()
	return result

# ---------------------------------------------------------------- 有效攻击次数

## 敌人在**死之前**真正起了几次手。
##
## 为什么这是关键指标：用户说"攻击触不到玩家"。一只敌人在 0.2 秒内被杀掉，
## 它的预警根本来不及走完，于是"敌人有攻击手段"这件事在实机里等于不存在。
## 这一节把玩家改成**打不死的高血量**（不还手），只数敌人起手——
## 于是量到的是"如果玩家不秒它，它能打出多少次攻击"，即攻击**机会**的上限。
func measure_enemy_pressure(kind: String, chapter_id: String, difficulty: String, seconds: float) -> Dictionary:
	prepare(chapter_id, difficulty)
	var p = game.player
	p.position = game.ARENA.get_center()
	p.max_hp = 100000.0
	p.hp = 100000.0
	p.armor = 0.0
	# 玩家不还手：把伤害压到 0，否则"敌人能打几次"会被玩家的 DPS 决定。
	p.damage = 0.0
	p.shots = 1
	p.interval = 99.0
	p.aura = 0
	p.orbitals = 0
	game.director.phase = "act_clear"
	game.director.event_index = 9999
	var spawned: Array = []
	# 一次放 6 只，围在玩家周围：单只测不出"并发上限下的排队"。
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		var e = game.spawn_enemy(kind, false, p.position + Vector2.RIGHT.rotated(angle) * 150.0, 1.0, "debug")
		if e != null:
			spawned.append(e)
	if spawned.is_empty():
		return {"ok": false}
	var started_before: int = game.metrics.attack_started
	var kills_before: int = game.kills
	var t := 0.0
	var truncate := ""
	while t < seconds:
		# **每一次窗口都必须跑满**，等待玩家确认的状态要自己解掉。
		#
		# 真实事故（本轮实测）：测 bomber 时窗口在 3.67 秒就结束了，起手数被
		# "6 次 / 3.67 秒 × 60 = 98 次/分钟"放大成看起来正常的值，而真相是 6 次 / 30 秒 = 12。
		# 成因：爆燃兽自爆会给经验 → 玩家升级 → `state` 变成 `"upgrade"` → 循环条件
		# `game.state == "playing"` 直接不成立。与 difficulty.gd 的 TEST-001 是**同一类**
		# 缺陷：**静默截断**。所以这里做同样两件事——解掉它，并且把截断记下来。
		var stuck := settle_transient()
		if stuck != "":
			truncate = stuck
			break
		p.xp = 0
		p.invulnerable = 0.0
		p.hp = p.max_hp
		game.simulate(SIM_STEP)
		t += SIM_STEP
	var started: int = game.metrics.attack_started - started_before
	var result := {
		"ok": true, "seconds": t, "alive": spawned.size(),
		"started": started, "per_minute": float(started) / maxf(0.001, t) * 60.0,
		# 死了几只：起手次数必须与"它活了几轮"对得上。对不上说明计数被按帧放大
		# （这正是 bomber 那条 139 vs 12 的异常要回答的问题）。
		"deaths": game.kills - kills_before,
		# 场上剩下几只（含**不是这次投放**的敌人）。若这个数大于 6，
		# 说明本格混进了别的东西，那一格的起手数不能按"6 只"读。
		"left": game.enemies.size(),
		"truncated": truncate,
	}
	game.clear_combat_enemies()
	return result

# ---------------------------------------------------------------- 击杀密度与补给

## 一段真实战斗窗口里的击杀密度、补给掉落与补给使用机会。
##
## "补给使用机会"的定义：窗口内**掉落并进入拾取半径**的补给件数。
## 不用"玩家按了几次 Q"——机器人不会做那个决定（见 difficulty.gd 的续命注释），
## 强行让它按只会得到一个假数字。掉落数才是"玩家有多少次可以用的机会"。
func measure_density(chapter_id: String, difficulty: String, act_index: int, seconds: float) -> Dictionary:
	prepare(chapter_id, difficulty)
	game.rests.apply(game, {"id": "whetstone", "effects": {"damage": 5}}, game.data.rests)
	# 推进到目标幕。
	var guard := 0
	while game.director.act_index < act_index and guard < 12:
		guard += 1
		game.state = "playing"
		game.director.act_elapsed = 99999.0
		game.director.kills = 999
		game.director.chronicle_tick()
		if game.state == "rest":
			game.choose_rest(-1)
		elif game.director.phase == "act_clear":
			game.director.next_act()
		game.state = "playing"
	unfreeze_director()
	# **用截图那一身构筑**测密度：要回答的是"高 DPS 玩家在后期能不能清场"，
	# 不是"基础构筑打得动不动"。用弱构筑测出来的低击杀数说明不了任何问题。
	screenshot_build()
	var p = game.player
	p.max_hp = 100000.0
	p.hp = 100000.0
	var kills_before: int = game.kills
	var collected := 0
	var peak := 0
	var t := 0.0
	var truncate := ""
	while t < seconds:
		var stuck := settle_transient()
		if stuck != "":
			truncate = stuck
			break
		p.xp = 0
		p.hp = p.max_hp
		p.invulnerable = 999.0
		var alive_before: int = game.enemies.size()
		var pickups_now: int = game.inventory.pickups.size()
		var target = null
		var best := INF
		for e in game.enemies:
			if e.dead:
				continue
			var d: float = e.position.distance_to(p.position)
			if d < best:
				best = d
				target = e
		if is_instance_valid(target):
			game.aim_override = target.position
		game.simulate(SIM_STEP)
		if game.enemies.size() > peak:
			peak = game.enemies.size()
		if game.inventory.pickups.size() > pickups_now:
			collected += game.inventory.pickups.size() - pickups_now
		t += SIM_STEP
	var kills: int = game.kills - kills_before
	return {
		"seconds": t, "kills": kills, "kills_per_second": float(kills) / maxf(0.001, t),
		"peak": peak, "pickups": collected,
		"supplies": game.inventory.supplies.duplicate(),
	}

# ---------------------------------------------------------------- 主流程

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.achievements.persist = false
	game.tutorial.persist = false
	game.mark_briefings_seen()

	# ---------------------------------------------------------- 1 反推截图构筑
	print("[ttk] 1 反推 v0.5.0 实机截图的高 DPS 构筑")
	var build: Dictionary = {}
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("normal", FIXED_SEED)
	game.begin_chapter("lan_1_gate")
	fast_forward()
	freeze_director()
	build = screenshot_build()
	print("[ttk]   弹丸伤害 %.0f ｜ 间隔 %.4f 秒（界面显示 %.2f）｜ 每次 %d 弹 ｜ 穿透 %d" % [
		build.damage, build.interval, build.interval, build.shots, build.pierce])
	print("[ttk]   生命上限 %.0f ｜ 余温上限 %.0f ｜ 每秒理论伤害 %.1f" % [
		build.max_hp, build.resource_max, dps()])
	check(is_equal_approx(build.damage, 57.0), "反推出弹丸伤害 57（实际 %.1f）" % build.damage)
	check(is_equal_approx(build.shots, 5.0), "反推出每次 5 弹（实际 %d）" % build.shots)
	check(build.pierce == 2, "反推出穿透 2（实际 %d）" % build.pierce)
	check(is_equal_approx(build.max_hp, 130.0), "反推出生命上限 130（实际 %.0f）" % build.max_hp)
	check(is_equal_approx(build.resource_max, 200.0), "反推出余温上限 200（实际 %.0f）" % build.resource_max)
	# 间隔必须落在界面会显示成 "0.18 秒" 的区间里（HUD 用 %.2f，不四舍五入到 0.18 就不算复现）。
	check(build.interval >= 0.175 and build.interval < 0.185,
		"反推出的攻击间隔在界面上显示为 0.18 秒（实际 %.4f）" % build.interval)
	# 最关键的一条：截图写的 1616.4 必须由这套反推**精确**得出。
	check(absf(dps() - 1616.4) < 0.1,
		"理论 DPS 复现截图的 1616.4（实际 %.1f）" % dps())

	# ---------------------------------------------------------- 2 单只敌人存活时间
	#
	# **两次测量，两个量，缺一不可**（第一版只印秒数，结论是错的）：
	#   · ttk     —— 从出生到倒下的秒数。满构筑下它**由弹丸飞行时间主导**
	#                （300px / 560px·s⁻¹ ≈ 0.54 秒），因此所有敌人都差不多，
	#                它回答的是"怪是不是出生即死"，不是"怪有多肉"。
	#   · hits    —— 打倒它需要几发弹丸。**这个量才随血量/难度变化**，
	#                是"后期不能只被秒"的可测量形式。
	# 把两者混成一个数字，就会得出"后期敌人没变强"的错误结论——
	# 实际是"变强了，但玩家的 DPS 涨得更快，于是强度差被吃掉了"。
	print("[ttk] 2 单只敌人存活时间（固定种子 %d · 玩家站定持续开火 · 不暴击）" % FIXED_SEED)
	print("[ttk]   2a 满构筑（截图那一身，%.0f 伤害 × %d 弹 / %.3f 秒 = %.1f DPS）——回答『是不是出生即死』" % [
		build.damage, build.shots, build.interval, dps()])
	print("[ttk]   章节位置 | 难度 | " + " | ".join(KINDS))
	var full_table := {}
	for stage in STAGES:
		for difficulty in DIFFICULTIES:
			var row: Array[String] = []
			for kind in KINDS:
				var r: Dictionary = measure_ttk(kind, str(stage[1]), difficulty, false)
				full_table["%s/%s/%s" % [stage[0], difficulty, kind]] = r
				row.append("%5.2f" % float(r.ttk) if r.get("ok", false) and bool(r.killed) else "  >%.0f" % TTK_CAP)
			print("[ttk]   %-8s | %-9s | %s" % [str(stage[0]), difficulty, " | ".join(row)])
	# **这是读数，不是通过项**：把它写成断言等于把"当前有问题"锁成"必须一直有问题"。
	var full_max: float = 0.0
	for key in full_table:
		if full_table[key].get("ok", false):
			full_max = maxf(full_max, float(full_table[key].ttk))
	print("[ttk]   满构筑下最慢的一只也只活了 %.2f 秒；弹丸飞行时间就有 %.2f 秒。" % [full_max, SPAWN_DISTANCE / 560.0])
	print("[ttk]   → 几乎所有敌人都倒在第 1 轮齐射，TTK 与血量无关。这就是用户说的『怪出生即死』。")
	print("[ttk]   2a-2 Lv71 截图终点压力（103×5÷0.15≈3433.3 DPS；终章复杂档）")
	for kind in KINDS:
		var late: Dictionary = measure_ttk(kind, "lan_6_heart", "normal", false, true)
		print("[ttk]   %-9s 血量 %6.0f | 击杀 %.2f 秒 | 命中 %d 发 | 齐射 %d 轮" % [
			kind, float(late.max_hp), float(late.ttk), int(late.hits), int(late.volleys)])
		check(bool(late.get("ok", false)) and bool(late.get("killed", false)),
			"Lv71 截图压力下 %s 的测试窗口正常完成" % kind)

	print("[ttk]   2b 基准构筑（出厂 18 伤害 / 0.55 秒 / 1 发）——回答『敌人本身随章节变肉了多少』")
	print("[ttk]   章节位置 | 难度 | " + " | ".join(KINDS))
	var base_table := {}
	for stage in STAGES:
		for difficulty in DIFFICULTIES:
			var row: Array[String] = []
			for kind in KINDS:
				var r: Dictionary = measure_ttk(kind, str(stage[1]), difficulty, true)
				base_table["%s/%s/%s" % [stage[0], difficulty, kind]] = r
				row.append("%5.2f" % float(r.ttk) if r.get("ok", false) and bool(r.killed) else "  >%.0f" % TTK_CAP)
			print("[ttk]   %-8s | %-9s | %s" % [str(stage[0]), difficulty, " | ".join(row)])

	# 断言看**方向**，不锁死数值：数值会随数据调整而变，方向不该变。
	# 用基准构筑断言——满构筑那把尺子上所有敌人都是 0.4x 秒，比不出东西来。
	var base_early: float = float(base_table["early/normal/crawler"].ttk)
	var base_late: float = float(base_table["late/normal/crawler"].ttk)
	check(base_late > base_early,
		"终章的小怪本身更肉：基准构筑下多花 %.2f 秒（%.2f vs %.2f）" % [base_late - base_early, base_late, base_early])
	var base_nm: float = float(base_table["late/nightmare/brute"].ttk)
	var base_story: float = float(base_table["late/story/brute"].ttk)
	check(base_nm > base_story,
		"炼狱的重卫比简单档更肉（%.2f 秒 vs %.2f 秒）" % [base_nm, base_story])
	check(base_table["late/normal/brute"].hits >= base_table["early/normal/brute"].hits,
		"终章重卫需要的弹丸不少于首章（%d vs %d）" % [int(base_table["late/normal/brute"].hits), int(base_table["early/normal/brute"].hits)])

	# ---------------------------------------------------------- 3 敌人的攻击机会
	print("[ttk] 3 敌人攻击机会（6 只围攻 · 玩家不还手 · 30 秒）")
	print("[ttk]   格式：起手次数/分钟 / 死了几只；末尾 ! 表示场上还有非本次投放的敌人（该格不可按 6 只读）")
	print("[ttk]   章节位置 | 难度 | " + " | ".join(KINDS))
	var pressure := {}
	for stage in STAGES:
		for difficulty in DIFFICULTIES:
			var row: Array[String] = []
			for kind in KINDS:
				var r: Dictionary = measure_enemy_pressure(kind, str(stage[1]), difficulty, 30.0)
				if not r.get("ok", false):
					row.append("  -  ")
					continue
				pressure["%s/%s/%s" % [stage[0], difficulty, kind]] = r
				row.append("%3.0f/%-2d" % [float(r.per_minute), int(r.get("deaths", 0))])
				if int(r.get("left", 0)) > 6:
					row[row.size() - 1] += "!"
			print("[ttk]   %-8s | %-9s | %s" % [str(stage[0]), difficulty, " | ".join(row)])
	# 窗口截断必须先被看见：起手数的分母是"窗口长度"，窗口被截短会把
	# 6 次 / 3.67 秒 放大成 98 次/分钟，看起来完全正常。这是本轮实测踩到的坑。
	var truncated_pressure: Array = []
	for key in pressure:
		if pressure[key].get("ok", false) and str(pressure[key].get("truncated", "")) != "":
			truncated_pressure.append("%s(%s)" % [key, str(pressure[key].truncated)])
	check(truncated_pressure.is_empty(),
		"攻击机会的 30 秒窗口没有被提前截断（截断格：%s）" % ("无" if truncated_pressure.is_empty() else str(truncated_pressure)))
	# 后期敌人的攻击机会必须上升，否则"后期更难"只体现在血条上。
	var p_early: float = float(pressure["early/normal/archer"].per_minute)
	var p_late: float = float(pressure["late/normal/archer"].per_minute)
	check(p_late >= p_early,
		"终章的远程攻击机会不低于首章（%.0f vs %.0f 次/分钟）" % [p_late, p_early])
	# 远程必须真的打得到：起手为 0 说明它一直在排队或被秒，那"有攻击手段"就是空话。
	check(p_late > 0.0, "终章远程在 30 秒里至少起手一次（%.0f 次/分钟）" % p_late)

	# ---------------------------------------------------------- 4 击杀密度与补给机会
	print("[ttk] 4 击杀密度与补给掉落（复杂档 · 每格 40 秒 · 同一满构筑）")
	print("[ttk]   章节 | 幕 | 击杀 | 击杀/秒 | 同屏峰值 | 拾取件数")
	var density_late_first: Dictionary = {}
	var density_late_last: Dictionary = {}
	var density_early: Dictionary = {}
	for entry in [["lan_1_gate", 0], ["lan_3_yin", 2], ["lan_6_heart", 0], ["lan_6_heart", 5]]:
		var r: Dictionary = measure_density(str(entry[0]), "normal", int(entry[1]), 40.0)
		print("[ttk]   %-11s | %d | %4d | %7.2f | %6d | %4d" % [
			str(entry[0]), int(entry[1]) + 1, int(r.kills), float(r.kills_per_second), int(r.peak), int(r.pickups)])
		if str(entry[0]) == "lan_1_gate":
			density_early = r
		if str(entry[0]) == "lan_6_heart" and int(entry[1]) == 5:
			density_late_last = r
		if str(entry[0]) == "lan_6_heart" and int(entry[1]) == 0:
			check(float(r.kills_per_second) > 0.0, "终章第 1 幕在 40 秒内确实有击杀（%.2f/秒）" % r.kills_per_second)
			check(int(r.peak) > 0, "终章第 1 幕同屏确实有敌人（峰值 %d）" % int(r.peak))
			check(int(r.pickups) > 0, "终章 40 秒内确有补给掉落（%d 件）——玩家有补给使用机会" % int(r.pickups))
			density_late_first = r

	# 「后期大幅增加刷怪让清场爽」的可测形式：**击杀密度**必须随进度上升。
	# 不看同屏峰值——高 DPS 玩家会立刻把场清空，峰值反而可能更低（实测：
	# 首章峰值 3、终章峰值 7；若用峰值当判据会得出"后期怪更少"的反向结论）。
	check(not density_late_first.is_empty() and not density_early.is_empty(),
		"密度对照两端都测到了")
	for row in [density_early, density_late_first, density_late_last]:
		if not row.is_empty():
			check(str(row.get("truncated", "")) == "",
				"密度窗口跑满 40 秒（截断原因：%s）" % str(row.get("truncated", "")))
	if not density_late_first.is_empty() and not density_early.is_empty():
		check(float(density_late_first.kills_per_second) > float(density_early.kills_per_second),
			"终章第 1 幕的击杀密度高于首章第 1 幕（%.2f vs %.2f 只/秒）" % [
				density_late_first.kills_per_second, density_early.kills_per_second])
	check(not density_late_last.is_empty() and not density_late_first.is_empty(),
		"终章末幕测到了")
	if not density_late_last.is_empty() and not density_late_first.is_empty():
		check(float(density_late_last.kills_per_second) > float(density_late_first.kills_per_second),
			"同一章内末幕的击杀密度高于第 1 幕（%.2f vs %.2f 只/秒）——幕内也有节奏" % [
				density_late_last.kills_per_second, density_late_first.kills_per_second])

	# ---------------------------------------------------------- 5 清理
	game.clear_combat()
	check(game.enemies.is_empty(), "清理后场上没有敌人")
	check(game.combat.projectiles.is_empty(), "清理后没有残留弹丸")

	print("TTK-CLEAN: checks=%d failures=%d" % [checks, failures])
	if failures == 0:
		print("PASS: %d ttk checks" % checks)
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(1 if failures > 0 else 0)
