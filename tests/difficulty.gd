extends SceneTree
## 难度曲线与新玩法检查（v0.6.0）。
##
## 这一套要回答验收问的四个问题，每个都尽量用**跑出来的数**而不是抄一遍公式：
##   1 曲线真的单调吗？（数据断言）
##   2 反应时间还公平吗？（按每个敌人的真实 windup 逐个夹一遍）
##   3 反滚雪球真的成立吗？（恢复预算语义 + 同一构筑下越往后受伤越多）
##   4 峰谷与新玩法真的接通了吗？（多幕跑测统计 + 祭坛/护佑/共鸣的完整生命周期）
##
## 明确不做的事：**不伪造真人试玩**。第 4 节的"多幕统计"是一个
## 只会"朝最近敌人开火 + 躲预警中心"的机器人跑出来的，它测的是机制是否接通、
## 压力是否随章节上升，不是手感好坏。所有数字在打印时都标注为机器人下限。
var game
var checks := 0
var failures := 0
var curve
var curve_data: Dictionary

const Isolate = preload("res://tests/isolate_guard.gd")
const CurveData = preload("res://scripts/systems/difficulty_curve.gd")
const DIFFICULTIES := ["story", "normal", "nightmare"]
## 本套件的固定种子。走 `start_run(mode, seed)` 传入——写在 start_run 前后都不对，
## 理由见 scripts/main.gd 里 start_run 的注释（事故 BAL-016）。
const FIXED_SEED := 20261006
## 每个敌人的"基础预警秒数"必须与 scripts/actors/enemies/*.gd 里的字面量一致。
## 这里刻意抄一份：抄写本身就是一条断言——有人把敌人预警改短时，
## 必须同时改这里，否则这个套件会失败并强制他重新确认公平性。
const BASE_WINDUP := {
	"runner": 0.7, "caster": 0.8, "brute": 0.9, "bomber": 1.1,
	"sentinel": 1.25, "summoner": 1.3, "boss": 0.85,
}

func _initialize() -> void:
	if not Isolate.require_sandbox("difficulty"):
		return
	call_deferred("run")
	var guard := create_timer(900.0)
	guard.timeout.connect(func():
		push_error("FAIL: difficulty 测试超时")
		print("FAIL: difficulty 测试超时")
		quit(1))

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func load_json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func run() -> void:
	curve_data = load_json("res://data/difficulty.json")
	curve = CurveData.new()
	curve.setup(curve_data)
	check(not curve_data.is_empty(), "读得到 data/difficulty.json")

	# ---------------------------------------------------------- 1 单调性与自检
	print("[difficulty] 1 曲线单调性与自检")
	var issues: Array = curve.validate()
	check(issues.is_empty(), "曲线自检通过：" + str(issues))
	check(curve.positions() == 6, "路线位置数 6（实际 %d）" % curve.positions())
	for difficulty in DIFFICULTIES:
		for key in ["hp", "damage", "budget"]:
			var previous := -1.0
			var monotone := true
			for position in range(1, curve.positions() + 1):
				var value: float = curve.curve_at(key, position)
				if value < previous - 0.0001:
					monotone = false
				previous = value
			check(monotone, "%s 的 %s 随位置单调不减" % [difficulty, key])
		var previous_spawn := 999.0
		var spawn_monotone := true
		for position in range(1, curve.positions() + 1):
			var value: float = curve.curve_at("spawn", position)
			if value > previous_spawn + 0.0001:
				spawn_monotone = false
			previous_spawn = value
		check(spawn_monotone, "%s 的出怪间隔随位置单调不增" % difficulty)
	# 终章必须真的比首章难，否则"依次增长"只是名义上的。
	check(curve.curve_at("damage", 6) >= curve.curve_at("damage", 1) * 1.5,
		"终章伤害倍率 ≥ 首章的 1.5 倍（%.2f）" % curve.curve_at("damage", 6))
	check(curve.curve_at("hp", 6) > curve.curve_at("hp", 1), "终章生命倍率高于首章")
	check(curve.curve_at("budget", 6) > curve.curve_at("budget", 1), "终章同屏预算高于首章")
	# 峰谷：存在至少一个谷，且峰值在收尾幕。
	var shape: Array = (curve_data.get("act_profile", {}) as Dictionary).get("shape", [])
	var valley_at := -1
	for i in range(1, shape.size()):
		if float(shape[i]) < float(shape[i - 1]) - 0.0001 and valley_at < 0:
			valley_at = i
	check(valley_at >= 0, "幕内曲线存在谷（在第 %d 幕）" % (valley_at + 1))
	check(float(shape[shape.size() - 1]) == float(shape.max()), "峰值落在收尾幕")
	check(curve.act_profile(0) < curve.act_profile(1), "开场幕压力低于第二幕")

	# ---------------------------------------------------------- 2 公平反应时间
	print("[difficulty] 2 公平反应时间（预警下限）")
	var floor_seconds := float((curve_data.get("fairness", {}) as Dictionary).get("reaction_floor", 0.62))
	check(floor_seconds >= 0.5, "下限本身不低于 0.5 秒（%.2f）" % floor_seconds)
	for difficulty in DIFFICULTIES:
		var worst := 999.0
		for kind in BASE_WINDUP:
			var value: float = curve.windup_seconds(float(BASE_WINDUP[kind]), difficulty)
			worst = minf(worst, value)
			check(value >= floor_seconds - 0.0001,
				"%s：%s 的预警 %.3f 秒不低于下限 %.2f" % [difficulty, kind, value, floor_seconds])
		print("[difficulty]   %s 最短预警 %.3f 秒" % [difficulty, worst])
	# 人为把预警改短也必须被夹住：这是"以后有人调数据"时的护栏。
	check(is_equal_approx(curve.windup_seconds(0.05, "nightmare"), floor_seconds),
		"0.05 秒的预警会被夹到下限，而不是原样放行")
	# 同时蓄力上限随进度放宽但有硬顶。
	var cap_early: int = curve.windup_cap(1, "normal")
	var cap_late: int = curve.windup_cap(6, "normal")
	check(cap_late > cap_early, "同时蓄力上限随章节放宽（%d → %d）" % [cap_early, cap_late])
	check(cap_late <= int((curve_data.get("fairness", {}) as Dictionary).get("windup_cap_hard", 4)),
		"同时蓄力上限不超过硬顶 %d（实际 %d）" % [int((curve_data.get("fairness", {}) as Dictionary).get("windup_cap_hard", 4)), cap_late])
	check(curve.windup_cap(6, "nightmare") <= 4, "炼狱的同时蓄力上限也受硬顶约束")
	check(curve.windup_cap(1, "nightmare") == 3, "炼狱第 1 章的并发上限基数是 3（实际 %d）" % curve.windup_cap(1, "nightmare"))

	# ---- 旧三幕 / 猎场 / 无尽：上限按**幕序号**走 2/3/4，不套章节曲线。 ----
	# 事故 BAL-013：`route_position()` 对旧模式恒返回 1（避免与 stage.scale 重复计账），
	# 于是把 v0.5.0 的 `2 + director.index` 阶梯一起抹平成了恒定值。
	# 下面三条把它钉住：阶梯存在、逐幕递增、且仍受同一条公平硬顶约束。
	var hard_cap: int = int((curve_data.get("fairness", {}) as Dictionary).get("windup_cap_hard", 4))
	check(curve.legacy_windup_cap(0) == 2, "旧模式第 1 幕的并发上限是 2（实际 %d）" % curve.legacy_windup_cap(0))
	check(curve.legacy_windup_cap(1) == 3, "旧模式第 2 幕的并发上限是 3（实际 %d）" % curve.legacy_windup_cap(1))
	check(curve.legacy_windup_cap(2) == 4, "旧模式第 3 幕的并发上限是 4（实际 %d）" % curve.legacy_windup_cap(2))
	check(curve.legacy_windup_cap(3) == hard_cap,
		"旧模式超过第 3 幕后被硬顶夹住（实际 %d，硬顶 %d）" % [curve.legacy_windup_cap(3), hard_cap])
	check(curve.legacy_windup_cap(99) == hard_cap, "旧模式很靠后的幕仍受硬顶约束")
	# 单调：不允许出现"后面的幕反而更松"。
	for i in range(1, 8):
		check(curve.legacy_windup_cap(i) >= curve.legacy_windup_cap(i - 1),
			"旧模式并发上限随幕单调不减（第 %d 幕 %d < 第 %d 幕 %d）"
			% [i + 1, curve.legacy_windup_cap(i), i, curve.legacy_windup_cap(i - 1)])
	# 旧模式的上限**不随难度变**：v0.5.0 的 `2 + index` 里没有难度项，
	# 恢复原样是修回归，不是调难度。炼狱是否该再加 1 需要真人试玩判断。
	check(curve.legacy_windup_cap(2) == 4 and curve.legacy_windup_cap(2) != curve.windup_cap(1, "nightmare"),
		"旧模式的上限与章节曲线是两条独立口径，不互相代入")

	# ---------------------------------------------------------- 3 恢复预算语义
	print("[difficulty] 3 恢复预算（反滚雪球）")
	var table: Dictionary = (curve_data.get("recovery", {}) as Dictionary).get("per_act_fraction", {})
	check(float(table.story) > float(table.normal) and float(table.normal) > float(table.nightmare),
		"预算随难度单调不增（简单 %.2f / 复杂 %.2f / 炼狱 %.2f）" % [table.story, table.normal, table.nightmare])

	# ---------------------------------------------------------- 4 关卡个性
	print("[difficulty] 4 关卡个性（逐章场地差异）")
	var levels: Dictionary = (load_json("res://data/levels.json") as Dictionary).get("levels", {})
	check(levels.size() == 21, "21 章都有关卡个性（实际 %d）" % levels.size())
	var signature_share := {}
	var distinct_counts := {}
	for id in levels:
		var entry: Dictionary = levels[id]
		var maps: Array = entry.get("maps", [])
		var total := maps.size()
		check(total >= 5, "%s 的幕地图声明齐全（%d 幕）" % [id, total])
		var distinct := {}
		var sig := str(entry.get("signature", ""))
		var sig_count := 0
		for m in maps:
			distinct[str(m)] = true
			if str(m) == sig:
				sig_count += 1
		check(distinct.size() >= 3, "%s 至少轮换 3 种场地主题（实际 %d）" % [id, distinct.size()])
		check(sig_count >= 3, "%s 的签名主题占至少 3 幕（实际 %d）" % [id, sig_count])
		check(str(maps[0]) == sig, "%s 的开场幕落在签名主题上" % id)
		check(str(maps[total - 1]) == sig, "%s 的收尾幕落在签名主题上" % id)
		signature_share[sig] = int(signature_share.get(sig, 0)) + 1
		distinct_counts[distinct.size()] = int(distinct_counts.get(distinct.size(), 0)) + 1
	check(signature_share.size() == 4, "四种场地主题都被用作过签名主题（%s）" % str(signature_share.keys()))
	# 落焰密度随章节位置增长。
	for id in levels:
		var entry: Dictionary = levels[id]
		var position := int(entry.get("position", 1))
		var hazards: Array = entry.get("hazards", [])
		var ash := 0
		for h in hazards:
			if str(h) == "ashfall":
				ash += 1
		if position <= 2:
			check(ash <= 1, "%s（第 %d 位）落焰不超过 1 幕" % [id, position])
		if position >= 5:
			check(ash >= 3, "%s（第 %d 位）落焰至少 3 幕（实际 %d）" % [id, position, ash])
	# 21 章的开场幕场地不能全都一样（v0.5.0 全员 plain）。
	var opening := {}
	for id in levels:
		opening[str((levels[id] as Dictionary).get("signature", ""))] = true
	check(opening.size() >= 4, "21 章的开场场地至少有 4 种（实际 %d）" % opening.size())

	# ---------------------------------------------------------- 5 运行期
	print("[difficulty] 5 运行期：曲线接通")
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.achievements.persist = false
	game.tutorial.persist = false
	game.mark_briefings_seen()
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	# 种子走 start_run 的参数：写在它**之前**会被内部的 rng.randomize() 冲掉
	# （BAL-016），写在它**之后**则覆盖不到 rng 的首次消耗、且与 seed_value 对不上。
	game.start_run("normal", FIXED_SEED)
	fast_forward()
	game.begin_chapter("lan_1_gate")
	fast_forward()
	check(game.state == "playing", "进入 lan_1_gate 战斗状态")
	check(game.director.route_position() == 1, "第一章的位置是 1（实际 %d）" % game.director.route_position())

	# 位置 → 伤害倍率：直接对照运行时读取到的值。
	var by_position := {}
	for chapter_id in ["lan_1_gate", "lan_2_tower", "lan_3_yin", "lan_4_together", "lan_5_gate_of_ash", "lan_6_heart"]:
		game.begin_chapter(chapter_id)
		fast_forward()
		var position: int = game.director.route_position()
		by_position[position] = {"damage": game.director.curve_damage(), "hp": game.director.curve_hp(),
			"pos": position, "id": chapter_id}
		game.state = "playing"
	var previous_damage := 0.0
	var monotone := true
	for position in range(1, 7):
		check(by_position.has(position), "位置 %d 有对应章节" % position)
		if not by_position.has(position):
			continue
		var entry: Dictionary = by_position[position]
		if float(entry.damage) < previous_damage - 0.0001:
			monotone = false
		previous_damage = float(entry.damage)
	check(monotone, "运行期伤害倍率随章节单调不减")
	check(float(by_position[6].damage) >= float(by_position[1].damage) * 1.5,
		"终章敌人伤害倍率 %.2f ≥ 首章 %.2f 的 1.5 倍" % [by_position[6].damage, by_position[1].damage])
	# 同一章的两个分支共享同一个位置（难度只由剧情进度决定）。
	game.begin_chapter("lan_4_together")
	fast_forward()
	var together: int = game.director.route_position()
	game.begin_chapter("lan_4_alone")
	fast_forward()
	var alone: int = game.director.route_position()
	check(together == alone, "第 4 章的两条分支共享同一位置（%d / %d）" % [together, alone])
	# 出怪组合的解锁也挂在 pressure_index 上：终章必须把七套组合全部解锁。
	var early_combos: int = 0
	var late_combos: int = 0
	game.begin_chapter("lan_1_gate")
	early_combos = game.spawner.combos_available(game).size()
	game.begin_chapter("lan_6_heart")
	late_combos = game.spawner.combos_available(game).size()
	check(late_combos > early_combos, "终章解锁的出怪组合多于首章（%d vs %d）" % [late_combos, early_combos])
	check(late_combos >= 6, "终章解锁至少 6 套组合（实际 %d）" % late_combos)
	check(game.pressure_index() >= 6, "终章的压力指数覆盖到 6（实际 %d）" % game.pressure_index())

	# 旧三幕不受曲线影响（AGENTS：新增规则不得破坏旧模式）。
	game.selected_mode = game.data.mode_index("campaign")
	game.start_run("normal")
	game.begin_stage(2)
	check(is_equal_approx(game.director.curve_hp(), 1.0) and is_equal_approx(game.director.curve_damage(), 1.0),
		"旧三幕不吃难度曲线（hp %.2f / damage %.2f）" % [game.director.curve_hp(), game.director.curve_damage()])

	# ---- BAL-013 回归：并发蓄力上限**不该跟着**"不吃曲线"一起被抹平。 ----
	# 它跟 stage.scale 无关，有自己按幕推进的阶梯。上面那条断言只覆盖了
	# hp/damage 两个乘数——而事故恰恰发生在这条断言**没覆盖**的第三个数上：
	# 三者都读 route_position()，前者该恒为 1，后者不该。
	#
	# 这是"接线"断言，不是纯函数断言：纯函数对了、接线错了，一样是回归。
	game.begin_stage(0)
	check(game.director.windup_cap() == 2, "旧三幕第 1 幕并发上限 2（实际 %d）" % game.director.windup_cap())
	game.begin_stage(1)
	check(game.director.windup_cap() == 3, "旧三幕第 2 幕并发上限 3（实际 %d）" % game.director.windup_cap())
	game.begin_stage(2)
	check(game.director.windup_cap() == 4, "旧三幕第 3 幕并发上限 4（实际 %d）" % game.director.windup_cap())
	for mode_id in ["hunt", "endless"]:
		game.selected_mode = game.data.mode_index(mode_id)
		game.start_run("normal")
		game.begin_stage(0)
		var lm0: int = game.director.windup_cap()
		game.begin_stage(1)
		var lm1: int = game.director.windup_cap()
		check(lm1 > lm0, "%s 的并发上限随幕放宽（%d → %d）" % [mode_id, lm0, lm1])
		game.begin_stage(4)
		check(game.director.windup_cap() <= 4,
			"%s 的并发上限受硬顶约束（实际 %d）" % [mode_id, game.director.windup_cap()])
	# 同一个入口回到纪事时必须走曲线那条口径——分流不能只有一半。
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run("normal")
	game.begin_chapter("lan_1_gate")
	fast_forward()
	check(game.director.windup_cap()
		== game.curve.windup_cap(game.director.route_position(), game.director.difficulty),
		"纪事的并发上限仍走章节曲线（%d）" % game.director.windup_cap())

	# ---------------------------------------------------------- 6 涌潮
	print("[difficulty] 6 幕内涌潮")
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run("normal")
	fast_forward()
	game.begin_chapter("lan_1_gate")
	fast_forward()
	var period := float((curve_data.get("surge", {}) as Dictionary).get("period", 26.0))
	var seen := {"calm": false, "warn": false, "surge": false, "lull": false}
	# 注意：GDScript 的 lambda **按值捕获**局部变量，直接 `warned += 1` 不会写回外层。
	# 这里用单元素数组（引用类型）来计数，否则断言永远是 0。
	var warned := [0]
	game.director.surge_warning.connect(func(_left): warned[0] += 1)
	game.player.invulnerable = 100000.0
	# 观察窗口里会穿插升级面板（那会让 simulate 提前返回），所以要像真实循环一样处理它，
	# 而不是一看到非 playing 就退出——否则窗口可能根本走不到涌潮那一段。
	for i in range(int(period * 1.8 * 30.0)):
		if game.state == "upgrade":
			game.choose_upgrade(0)
		if game.state == "rest":
			game.choose_rest(-1)
		if game.state != "playing":
			break
		game.player.xp = 0
		game.simulate(1.0 / 30.0)
		seen[str(game.director.surge.get("phase", "calm"))] = true
	for phase in seen:
		check(bool(seen[phase]), "一幕之内出现过 %s 阶段" % phase)
	check(warned[0] >= 1, "涌潮之前发过预警（%d 次）" % warned[0])
	var surge_state: Dictionary = curve.surge_state(period - 1.0, "normal")
	check(float(surge_state.budget) > 1.0, "涌潮段预算上升（%.2f）" % surge_state.budget)
	var lull_state: Dictionary = curve.surge_state(1.0, "normal")
	check(float(lull_state.budget) < 1.0, "回落段预算下降（%.2f）" % lull_state.budget)
	check(float(curve.surge_state(period - 1.0, "nightmare").budget) >= float(surge_state.budget),
		"炼狱的涌潮不弱于复杂")

	# ---------------------------------------------------------- 7 余烬祭坛
	print("[difficulty] 7 余烬祭坛（风险换收益）")
	game.state = "playing"
	game.begin_chapter("lan_4_alone")
	fast_forward()
	check(is_instance_valid(game.altar), "声明了祭坛的章节生成了祭坛")
	if is_instance_valid(game.altar):
		var altar = game.altar
		check(not altar.spent, "祭坛初始未使用")
		check(is_equal_approx(altar.damage_taken_multiplier(), 1.0), "没在充能时风险倍率为 1.0")
		# 站进去：开始充能，风险倍率上升。
		game.player.position = altar.position
		altar.tick(0.1, game)
		check(altar.charging, "站进符文圈后开始充能")
		check(altar.damage_taken_multiplier() > 1.0, "充能期间受伤倍率上升（%.2f）" % altar.damage_taken_multiplier())
		# 充能的代价真的会引怪。
		game.clear_combat_enemies()
		var before_enemies: int = game.enemies.size()
		altar.emit_timer = 0.0
		altar.tick(0.1, game)
		check(game.enemies.size() > before_enemies, "充能会引来敌人（%d → %d）" % [before_enemies, game.enemies.size()])
		check(altar.emitted > 0, "祭坛记录了引来的数量")
		# 离开：进度回落，而不是一次性判定。
		game.player.position = game.ARENA.get_center() + Vector2(-400, -240)
		var progress_before: float = altar.progress
		altar.tick(0.5, game)
		check(not altar.charging, "离开后停止充能")
		check(altar.progress < progress_before, "离开后进度回落（%.2f → %.2f）" % [progress_before, altar.progress])
		# 充能完成：发奖、变成已用、不再提供风险。
		game.player.position = altar.position
		var damage_before: float = game.player.damage
		altar.progress = 0.999
		altar.tick(0.5, game)
		check(altar.spent, "进度走满后祭坛变为已使用")
		check(is_equal_approx(altar.damage_taken_multiplier(), 1.0), "用过的祭坛不再提供风险倍率")
		check(game.player.damage > damage_before, "祭坛奖励真的生效（伤害 %.1f → %.1f）" % [damage_before, game.player.damage])
		check(altar.status_text() == "", "已熄灭的祭坛不占 HUD 位置")
		check(altar.facts().get("altar_used", false) == true, "章节事实记录祭坛已用")
	# 换幕/重开必须清掉祭坛（场地对象清理路径）。
	game.clear_combat()
	check(not is_instance_valid(game.altar), "clear_combat 回收了祭坛")

	# ---------------------------------------------------------- 7b 事实汇总的接线
	# BAL-020 防的是**整类**缺陷：新系统把事实算出来了，但 `chapter_facts()`
	# 的汇总处忘了接。这类悬挂**读代码看不出来**——`altar.facts()` 一直都在，
	# 也一直算得对，只是没有任何生产代码消费它。
	# 一旦有人写 `altar_used` 的 on_clear 条件或结局分支，它会**静默永不成立**。
	#
	# 因此这里断言的是**键的集合关系**（系统的每个键都在汇总里），
	# 而不是某个具体键——将来新增系统时这条会自动把它一起管住。
	print("[difficulty] 7b 事实汇总的接线（每个 facts() 都要被接上）")
	for spec in [
		{"chapter": "lan_4_alone", "member": "altar", "label": "祭坛"},
		{"chapter": "lan_2_tower", "member": "lamp_chain", "label": "灯链"},
		{"chapter": "lan_3_yin", "member": "oath_bell", "label": "誓言钟"},
		{"chapter": "lan_1_gate", "member": "map_theme", "label": "场地主题"},
	]:
		game.state = "playing"
		game.begin_chapter(str(spec.chapter))
		fast_forward()
		game.state = "playing"
		var sys = game.get(str(spec.member))
		check(is_instance_valid(sys), "%s（%s）已生成" % [spec.label, spec.chapter])
		if not is_instance_valid(sys):
			continue
		var merged: Dictionary = game.chapter_facts()
		var keys: Array = sys.facts().keys()
		check(not keys.is_empty(), "%s 的 facts() 不为空（否则这条断言是空转）" % spec.label)
		for key in keys:
			check(merged.has(key),
				"%s 的事实 `%s` 已被并入 chapter_facts()——否则 on_clear/结局条件读不到它"
				% [spec.label, key])

	# ---------------------------------------------------------- 8 祭司护佑
	print("[difficulty] 8 祭司护佑（怪物协同）")
	game.begin_chapter("lan_1_gate")
	fast_forward()
	game.state = "playing"
	game.clear_combat_enemies()
	check(game.ward.enabled(), "护佑链在数据声明后启用")
	var guardian = game.spawn_enemy("summoner", false, Vector2(600, 400))
	var ward_a = game.spawn_enemy("crawler", false, Vector2(660, 400))
	var ward_b = game.spawn_enemy("crawler", false, Vector2(640, 450))
	game.ward.rebuild(game)
	check(ward_a.ward_source == guardian.get_instance_id(), "近处的敌人被祭司结链")
	check(ward_b.ward_source == guardian.get_instance_id(), "第二个近处敌人也被结链")
	check(game.ward.status_text() != "", "HUD 会显示护佑链行")
	var far_enemy = game.spawn_enemy("crawler", false, Vector2(1100, 660))
	game.ward.rebuild(game)
	check(far_enemy.ward_source == 0, "护佑链有明确半径")
	# 转嫁：打小怪时祭司掉血，且总伤害没有凭空增加。
	var guardian_hp: float = guardian.hp
	var ward_hp: float = ward_a.hp
	game.combat.hurt_enemy(game, ward_a, 30.0)
	check(guardian.hp < guardian_hp, "被护佑者的伤害部分转嫁给祭司（%.1f → %.1f）" % [guardian_hp, guardian.hp])
	check(is_equal_approx((guardian_hp - guardian.hp) + (ward_hp - ward_a.hp), 30.0),
		"转嫁不放大总伤害（祭司 %.1f + 目标 %.1f = 30）" % [guardian_hp - guardian.hp, ward_hp - ward_a.hp])
	# 祭司倒下：链立刻消失，伤害不再转嫁。
	guardian.take_damage(999999.0)
	game.ward.rebuild(game)
	check(ward_b.ward_source == 0, "祭司倒下后链立刻解除")
	check(game.ward.link_positions(game).is_empty(), "渲染层的链位置也清空")
	var ward_hp_before: float = ward_b.hp
	game.combat.hurt_enemy(game, ward_b, 20.0)
	check(is_equal_approx(ward_hp_before - ward_b.hp, 20.0), "没有护佑时伤害全额生效")

	# ---------------------------------------------------------- 9 灯链共鸣
	print("[difficulty] 9 灯链共鸣（场地互动）")
	game.begin_chapter("lan_2_tower")
	fast_forward()
	game.state = "playing"
	check(is_instance_valid(game.lamp_chain) and game.lamp_chain.count() >= 2, "守灯章生成了多盏次灯")
	check(not game.resonance_active, "开场没有共鸣")
	var base_multiplier: float = game.resonance_damage_multiplier()
	check(is_equal_approx(base_multiplier, 1.0), "未共鸣时伤害倍率为 1.0")
	for lamp in game.lamp_chain.nodes():
		lamp.state = lamp.State.LIT
	game._update_resonance()
	check(game.resonance_active, "全部次灯亮起后共鸣生效")
	check(game.resonance_damage_multiplier() > 1.0, "共鸣提高伤害（×%.3f）" % game.resonance_damage_multiplier())
	check(is_equal_approx(game.lamp_chain.halo_multiplier, game.resonance_halo_multiplier()) and game.lamp_chain.halo_multiplier > 1.0,
		"共鸣扩大灯区（×%.2f）" % game.lamp_chain.halo_multiplier)
	game.lamp_chain.nodes()[0].extinguish()
	game._update_resonance()
	check(not game.resonance_active, "任意一盏熄掉立刻中断共鸣")
	check(is_equal_approx(game.resonance_damage_multiplier(), 1.0), "共鸣中断后伤害回到 1.0")
	check(is_equal_approx(game.lamp_chain.halo_multiplier, 1.0), "共鸣中断后灯区回到 1.0")

	# ---------------------------------------------------------- 10 恢复预算
	print("[difficulty] 10 每幕恢复预算")
	game.begin_chapter("lan_1_gate")
	fast_forward()
	game.state = "playing"
	check(game.recovery.enabled, "长夜纪事启用了恢复预算")
	check(game.recovery.capacity > 0.0, "预算按最大生命算出来了（%.1f）" % game.recovery.capacity)
	check(is_equal_approx(game.recovery.capacity, game.curve.recovery_fraction("normal") * game.player.max_hp),
		"预算是最大生命的固定比例")
	# 一次回血最多只能回"当前缺口"，所以预算要靠**多次**回血才会被吃光。
	# 这本身是一个设计事实：复杂档的每幕预算是 1.15 倍最大生命，
	# 单次治疗永远碰不到上限，只有在同一幕里反复回血才会耗尽。
	game.player.hp = 1.0
	game.recovery.spent = 0.0
	var deficit: float = game.player.max_hp - game.player.hp
	var healed: float = game.player.heal(99999.0)
	check(is_equal_approx(healed, minf(deficit, game.recovery.capacity)),
		"一次回血不超过（缺口，预算）的较小者（实际 %.1f）" % healed)
	check(not game.recovery.exhausted(), "一次回血吃不光本幕预算（%.1f / %.1f）" % [game.recovery.spent, game.recovery.capacity])
	# 反复"受伤 → 回血"，直到预算见底。
	var cycles := 0
	while not game.recovery.exhausted() and cycles < 40:
		cycles += 1
		game.player.hp = 1.0
		game.player.heal(99999.0)
	check(game.recovery.exhausted(), "反复回血最终会用尽本幕预算（%d 轮）" % cycles)
	check(game.recovery.spent <= game.recovery.capacity + 0.01,
		"累计回血不超过预算（%.1f ≤ %.1f）" % [game.recovery.spent, game.recovery.capacity])
	game.player.hp = 1.0
	check(is_equal_approx(game.player.heal(50.0), 0.0), "预算用尽后回血为 0")
	# 预算用尽时回复药不被浪费（留在背包里，下一幕还能用）。
	game.inventory.supplies.heal = 3
	check(not game.inventory.use_supply("heal", game), "预算用尽时不能用回复药")
	check(game.inventory.supplies.heal == 3, "回复药没有被消耗")
	# 换幕回满。
	game.director.act_elapsed = 99999.0
	game.director.kills = 999
	game.director.chronicle_tick()
	if game.state == "rest":
		game.choose_rest(-1)
	check(game.recovery.act_index == game.director.act_index, "预算跟着当前幕走")
	check(is_equal_approx(game.recovery.spent, 0.0), "换幕把预算回满")
	check(not game.recovery.exhausted(), "换幕后不再处于耗尽状态")
	# 旧三幕不吃预算。
	game.selected_mode = game.data.mode_index("campaign")
	game.start_run("normal")
	game.begin_stage(0)
	check(not game.health_gate_active(), "旧三幕不启用恢复预算")
	game.selected_mode = game.data.mode_index("chronicle")

	# ---------------------------------------------------------- 11 多幕跑测（机器人下限）
	#
	# **这一节必须重新固定种子**，否则"固定种子跑测"是假的——TEST-001 的真因。
	#
	# 事故链条与 BAL-016 同型，只是高了一层：第 204 行确实用
	# `start_run("normal", FIXED_SEED)` 固定了种子，但第 500 行的旧三幕回归又调了一次
	# `start_run("normal")`——**不带种子**，于是内部 `rng.randomize()` 把固定种子冲掉。
	# 后果：第 11 节全部数字（逐幕同屏/受伤/威胁成本、章节对照）每跑一次都不一样，
	# 「终章威胁成本更高」这类断言便表现为约 9% 的间歇失败。它看上去像"浮点噪声"，
	# 实际是**探针根本没有可复现性**——而不可复现的测量不能作为调参依据。
	game.start_run("normal", FIXED_SEED)
	# 结构性守卫：探针**跑在固定种子上**这件事必须被断言，而不是靠注释保证。
	# 上面那条事故（第 500 行不带种子的 start_run）正是没有任何断言拦住的类型——
	# 它不会让套件变红，只会让所有数字悄悄变得不可复现。
	check(int(game.rng.seed) == FIXED_SEED,
		"第 11 节的探针跑在固定种子上（当前 seed=%d，期望 %d）" % [int(game.rng.seed), FIXED_SEED])
	var chapter_stats := {}
	for chapter_id in ["lan_1_gate", "lan_6_heart"]:
		chapter_stats[chapter_id] = measure_chapter(chapter_id)
	var act_stats: Array = measure_acts("lan_6_heart")
	print("[difficulty]   多幕统计（机器人 · 每幕固定 40 秒 · 同一构筑）")
	print("[difficulty]   幕 | 平均同屏 | 峰值同屏 | 受伤/秒 | 威胁成本 | 击杀 | 窗口长度 | 机器人续命 | 截断")
	var damage_per_second: Array[float] = []
	var truncated_acts: Array = []
	for i in range(act_stats.size()):
		var row: Dictionary = act_stats[i]
		damage_per_second.append(float(row.damage_per_second))
		if str(row.get("truncated", "")) != "":
			truncated_acts.append("%d(%s)" % [i + 1, str(row.truncated)])
		print("[difficulty]   %d  | %6.1f | %6d | %6.2f | %6.1f | %4d | %5.1f 秒 | 补血 %d 次 | %s" % [
			i + 1, row.avg_alive, row.peak_alive, row.damage_per_second, row.spawn_cost, row.kills,
			row.seconds, row.resets, str(row.get("truncated", "")) if str(row.get("truncated", "")) != "" else "—"])
	# 章节对照：同一构筑、同一幕、只换章节 → 差异只可能来自难度曲线。
	print("[difficulty]   章节对照（第 1 幕 · 40 秒 · 同一构筑）")
	for chapter_id in chapter_stats:
		var row: Dictionary = chapter_stats[chapter_id]
		print("[difficulty]   %s | 平均同屏 %.1f | 峰值 %d | 受伤/秒 %.2f | 威胁成本 %.1f | %.1f 秒 | 续命 %d" % [
			chapter_id, row.avg_alive, row.peak_alive, row.damage_per_second, row.spawn_cost, row.seconds, row.resets])
	var early: Dictionary = chapter_stats["lan_1_gate"]
	var late: Dictionary = chapter_stats["lan_6_heart"]
	check(float(late.spawn_cost) > float(early.spawn_cost),
		"终章在同样的 40 秒里投入的威胁成本更高（%.1f vs %.1f）" % [late.spawn_cost, early.spawn_cost])
	check(int(early.deaths) == 0 and int(late.deaths) == 0,
		"对照窗口里机器人没有真的死过（%d / %d）" % [early.deaths, late.deaths])
	check(int(late.peak_alive) >= int(early.peak_alive),
		"终章的同屏峰值不低于首章（%d vs %d）" % [late.peak_alive, early.peak_alive])
	check(float(late.damage_per_second) > float(early.damage_per_second),
		"终章每秒受伤更高（%.2f vs %.2f）" % [late.damage_per_second, early.damage_per_second])
	# 窗口截断必须先被看见，否则一切比较都建在沙子上。
	#
	# TEST-001 的真因就是"静默截断"：`relic` 状态不被识别 → 窗口提前结束 →
	# 那一幕的受伤恒为 0。之前这条只会表现为"收尾幕断言偶发失败"，
	# 而真正的原因（测量窗口不完整）没有任何地方记账。现在它是一条独立断言。
	check(truncated_acts.is_empty(),
		"多幕窗口没有被提前截断（截断的幕：%s）" % ("无" if truncated_acts.is_empty() else str(truncated_acts)))
	# 峰谷：收尾幕的压力高于开场幕。只在**两端都跑满窗口**时比较——
	# 拿一个 7 秒的残窗口去和一个 40 秒的满窗口比，比的不是难度而是测量事故。
	var first_ok: bool = str(act_stats[0].get("truncated", "")) == ""
	var last_row: Dictionary = act_stats[act_stats.size() - 1]
	var last_ok: bool = str(last_row.get("truncated", "")) == ""
	if first_ok and last_ok:
		check(float(last_row.damage_per_second) >= float(act_stats[0].damage_per_second),
			"收尾幕每秒受伤不低于开场幕（%.2f vs %.2f）" % [last_row.damage_per_second, act_stats[0].damage_per_second])
	else:
		check(false, "收尾幕/开场幕至少一端窗口被截断，峰谷比较不成立（这本身就是要修的）")
	check(act_stats.size() == 6, "多幕统计覆盖 6 幕（实际 %d）" % act_stats.size())

	# ---------------------------------------------------------- 12 确定性（BAL-016）
	# 事故：三个套件把 `game.rng.seed = X` 写在 `start_run()` **之前**，
	# 被 `start_run()` 内部的 `rng.randomize()` 冲掉——固定种子是空操作。
	# 危险的地方在于**它看不出来**：套件照样通过，只是不再可复现，
	# 于是"这个套件上次也是这么过的"就不再是证据。
	#
	# 判据：同一颗种子跑两遍，结果必须逐字相同。
	# 注意「不同种子得到不同分布」这一条**单独不足以**证明种子接上了——
	# randomize() 之下两遍本来就不同，那一句会假过。
	# 真正能抓住空操作的只有「同种子两遍必须相同」。
	print("[difficulty] 12 确定性（固定种子真的生效吗）")
	var sig_a: String = seed_signature(FIXED_SEED)
	var sig_b: String = seed_signature(FIXED_SEED)
	check(sig_a == sig_b, "同一固定种子两次开局必须得到完全相同的敌人分布")
	# 防空转：若一幕下来一个敌人都没有，两条签名都是空串，上面那句就成了废话。
	check(sig_a != "", "确定性签名非空（否则这条断言等于没测）")
	var sig_c: String = seed_signature(FIXED_SEED + 1)
	check(sig_c != sig_a, "换一颗种子应得到不同分布——否则种子根本没接上")

	# ---------------------------------------------------------- 13 崩溃与清理
	print("[difficulty] 12 清理与冻结")
	game.begin_chapter("lan_4_alone")
	fast_forward()
	game.state = "playing"
	game.open_pause_menu()
	var position_before: Vector2 = game.player.position
	var enemies_before: int = game.enemies.size()
	game.simulate(3.0)
	check(game.player.position == position_before, "暂停时祭坛章节的战斗不推进")
	check(game.enemies.size() == enemies_before, "暂停时不会引怪")
	game.resume()
	game.open_debug_overlay()
	game.leave_debug_overlay()
	check(game.state == "playing", "调试遮罩开关后回到战斗")

	if failures == 0:
		print("PASS: %d difficulty checks" % checks)
	else:
		print("FAIL: %d checks, %d failures" % [checks, failures])
	print("DIFFICULTY-CLEAN: checks=%d failures=%d" % [checks, failures])
	game.ui.dialogue_layer.cancel()
	game.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- 测量工具

## 把机器人放在固定构筑上：清空经验（不升级）、补满生命、记录生命损失。
## 这样两次测量之间**唯一的差别就是难度曲线**，不是运气或成长。
func reset_bot_build() -> void:
	game.player.xp = 0
	game.player.hp = game.player.max_hp
	game.recovery.spent = 0.0
	game.recovery.begin_act(game.curve.recovery_fraction(game.director.difficulty), game.player.max_hp, game.director.act_index)

## 会**终止**一次测量窗口的状态：跑到这里说明这一局真的结束了，窗口不可继续。
## 与"等待玩家确认"的状态（rest / upgrade / relic / paused / build）相对——
## 后者必须由 settle_transient() 解掉而不是中止测量。
const TERMINAL_STATES := ["lost", "won", "ending", "menu", "quitting", "help"]

## 探针遇到"等待玩家确认"的状态时必须自己解掉，否则窗口会被**静默截断**。
##
## 真实事故（TEST-001 的真因之一，本轮查明）：遗物宝箱在 `director.elapsed >= 20` 时落地，
## 机器人走过去就触发 `show_relics()`，把 `state` 切成 `"relic"`。
## 而 `measure_window` 只认识 `rest`/`upgrade`，遇到 `"relic"` 直接 `break`——
## 那一幕的窗口只剩几秒、受伤恒为 0。断言「收尾幕每秒受伤不低于开场幕」于是在
## 第 6 幕被截断时失败、在第 1 幕被截断时假过，表现为约 9% 的间歇失败。
##
## 教训与 C9/C10 同一条：**静默的降级比报错更难发现**。
## 这里返回终止原因（"" = 正常跑完），截断由调用方显式记账。
func settle_transient() -> String:
	match game.state:
		"playing":
			return ""
		"rest":
			game.choose_rest(-1)
		"upgrade":
			game.choose_upgrade(0)
		"relic":
			# **不领取**遗物：探针要的是同一构筑，发遗物会让两次测量不是同一件事。
			game.resume()
		"paused", "build":
			game.resume()
		_:
			# 终态（lost / won / ending / menu）与未预期状态都交给调用方判断。
			return game.state
	return "" if game.state == "playing" else str(game.state)

## 跑一个固定时长的窗口，返回这段时间的统计。
## hp 低于 25% 时会被补满（并单独计一次），否则机器人会在窗口中途死掉、
## 两次测量就不是同一件事了。补满的部分不计入 damage_taken。
##
## 返回值里的 `truncated` 是**空串表示跑满整个窗口**；非空表示窗口被提前终止，
## 那一行统计不可与跑满的行直接比较（这正是 TEST-001 的教训）。
func measure_window(seconds: float) -> Dictionary:
	var step := 1.0 / 30.0
	var steps := int(seconds / step)
	var damage_taken := 0.0
	var alive_sum := 0
	var peak_alive := 0
	var seen_ids := {}
	var spawned := 0
	# 压力不能只看"生成了几只"：后期预算更高，同样的预算会换成更少但更贵的敌人。
	# 因此这里累计**威胁成本**（与 SpawnDirector.COSTS 同一口径，精英 ×1.5）。
	var spawn_cost := 0.0
	var kills_before: int = game.kills
	var resets := 0
	var deaths := 0
	var simulated := 0.0
	var truncated := ""
	for i in range(steps):
		truncated = settle_transient()
		if truncated != "":
			break
		game.player.xp = 0
		var target = bot_target()
		if is_instance_valid(target):
			game.aim_override = target.position
		var hp_before: float = game.player.hp
		var alive_before: int = game.enemies.size()
		if alive_before > peak_alive:
			peak_alive = alive_before
		game.simulate(step)
		simulated += step
		spawned += maxi(0, game.enemies.size() - alive_before)
		for enemy in game.enemies:
			if not enemy.get_instance_id() in seen_ids:
				seen_ids[enemy.get_instance_id()] = true
				spawn_cost += float(game.spawner.COSTS.get(str(enemy.kind), 1.0)) * (1.5 if enemy.elite else 1.0)
		alive_sum += game.enemies.size()
		# 只有**终态**才终止窗口。等待玩家确认的状态（rest / upgrade / relic / paused）
		# 交给下一轮循环顶部的 settle_transient() 解掉，窗口继续跑满——
		# 这正是 TEST-001 的修法：以前这里对任何非 playing 状态都 break，
		# 于是"宝箱被走过"这种可恢复事件会把整幕的测量变成一段残窗口。
		if game.state != "playing" and game.state in TERMINAL_STATES:
			if game.player.dead or game.state == "lost":
				deaths += 1
			truncated = str(game.state)
			break
		var lost: float = hp_before - game.player.hp
		if lost > 0.0:
			damage_taken += lost
		# 机器人必须在整个窗口里活着，否则两次测量就不是同一件事（死了以后 simulate 直接停摆，
		# 后面的数据全是"尸体在场上"的读数——第一版就是这样，导致第 3~6 幕受伤恒为 0）。
		# 阈值取 50%：单次最重的攻击（重卫砸圈）在复杂档约占最大生命 20%，留足余量。
		# 续命次数会打印出来，让读者一眼看出这个窗口里机器人被救过几次。
		if game.player.dead:
			deaths += 1
			game.player.dead = false
			game.player.hp = game.player.max_hp
			game.player.invulnerable = 0.0
		elif game.player.hp < game.player.max_hp * 0.5:
			resets += 1
			game.player.hp = game.player.max_hp
	return {
		"seconds": simulated,
		"damage_taken": damage_taken,
		"damage_per_second": damage_taken / maxf(1.0, simulated),
		"avg_alive": float(alive_sum) / maxf(1.0, simulated * 30.0),
		"peak_alive": peak_alive,
		"spawned": spawned,
		"spawn_cost": spawn_cost,
		"kills": game.kills - kills_before,
		"resets": resets,
		"deaths": deaths,
		"truncated": truncated,
	}

## 同一构筑下测某一章的第一幕。
func measure_chapter(chapter_id: String) -> Dictionary:
	game.state = "playing"
	game.begin_chapter(chapter_id)
	fast_forward()
	game.clear_combat_enemies()
	game.state = "playing"
	reset_bot_build()
	game.player.invulnerable = 0.0
	game.director.spawn_timer = 0.0
	return measure_window(40.0)

## 同一构筑、同一章，逐幕测固定 40 秒窗口。
func measure_acts(chapter_id: String) -> Array:
	var result: Array = []
	game.state = "playing"
	game.begin_chapter(chapter_id)
	fast_forward()
	for act_index in range(game.director.act_count()):
		if game.director.act_index != act_index:
			break
		game.clear_combat_enemies()
		game.state = "playing"
		reset_bot_build()
		game.player.invulnerable = 0.0
		game.director.spawn_timer = 0.0
		result.append(measure_window(40.0))
		# 显式推进到下一幕：直接达成目标 → 休整 → next_act，
		# 不用"再 tick 一次看状态"的写法（那种写法在幕已经达成时会静默不动）。
		game.state = "playing"
		game.director.act_elapsed = 99999.0
		game.director.kills = 999
		game.director.chronicle_tick()
		if game.state == "rest":
			game.choose_rest(-1)
		elif game.director.phase == "act_clear":
			game.director.next_act()
		game.state = "playing"
	return result

func bot_target():
	var best = null
	var best_distance := INF
	for enemy in game.enemies:
		if enemy.dead:
			continue
		var distance: float = enemy.position.distance_to(game.player.position)
		if distance < best_distance:
			best_distance = distance
			best = enemy
	return best

func fast_forward() -> void:
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()


## 用指定种子开一局、推进固定步数，返回**敌人分布签名**。
##
## 为什么用敌人位置当签名：出怪位置直接由 `rng` 决定，是随机源最直接的产物。
## 若换成计数类（击杀数、出怪次数），短窗口下常常两次都一样，
## 「同种子两遍相同」就会因为**结果本来就不敏感**而假过。
func seed_signature(seed_value: int) -> String:
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("normal", seed_value)
	game.begin_chapter("lan_1_gate")
	fast_forward()
	for i in range(300):      # 30fps 下 10 秒
		if game.state == "upgrade": game.choose_upgrade(0)
		elif game.state == "relic": game.decline_relic()
		elif game.state == "rest": game.choose_rest(-1)
		elif game.state not in ["playing", "lost", "won", "ending", "menu"]:
			game.resume()
		if is_instance_valid(game.player):
			game.player.invulnerable = 999.0
		game.simulate(1.0 / 30.0)
	var parts: Array[String] = []
	for enemy in game.enemies:
		parts.append("%s@%d,%d" % [str(enemy.kind), roundi(enemy.position.x), roundi(enemy.position.y)])
	parts.sort()
	# **签名不能只有敌人位置**：v0.6.0 给廉价小怪加了独立预算之后，首章第 1 幕本来就只有
	# 几只小怪，10 秒窗口完全可能采到"场上恰好没有敌人"的一刻——那时签名是空串，
	# 「同种子两遍相同」会因为两边都空而**假过**，防空转断言反而先失败了。
	# 因此把**确定性的过程量**一并写进签名：击杀数、出怪尝试数、累计时间。
	# 它们由同一颗种子决定，且不依赖采样瞬间的巧合。
	parts.append("kills=%d" % game.kills)
	parts.append("attempts=%d" % game.metrics.spawn_attempts)
	parts.append("t=%.2f" % game.elapsed)
	return "|".join(parts)
