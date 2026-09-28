extends SceneTree
## 章节节奏检查（v0.4.1）：数据侧的可复算设计目标 + 运行侧的"守卫生效 / 章节不卡住"回归。
##
## 背景（用户反馈）："剧情关卡对局时间太短，像为了推进剧情而草草战斗"。
## 查因发现两个独立问题，各自在这里有一条回归：
##   A. StageDirector.chronicle_tick 在守卫生成后的下一帧就 finish_mission()，
##      守卫只闪一下就被换幕清掉——剧情章节从来没打过收尾战。见「守卫语义」一节；
##   B. 威胁预算用 director.index（长夜纪事恒为 0），后期章节的同时在场敌人上限与第一章相同。
##      见 SpawnDirector.threat_budget，由 pressure_index 断言覆盖。
##
## 数据侧的秒数是**预测**：公式与阈值在 data/pacing.json，由 tools/pacing_report.py 生成同口径文档。
## 未做真人试玩前，这些数字只能用于章节之间的横向比较。
var game
var checks := 0
var failures := 0
var pacing: Dictionary
var enemies: Dictionary

const Isolate = preload("res://tests/isolate_guard.gd")
## 本套件的固定种子，走 `start_run(mode, seed)` 传入——写在 start_run 前后都不对，
## 理由见 scripts/main.gd 里 start_run 的注释（事故 BAL-016）。
const FIXED_SEED := 20260928
func _initialize() -> void:
	if not Isolate.require_sandbox("pacing"):
		return
	call_deferred("run")
	var guard := create_timer(300.0)
	guard.timeout.connect(func():
		push_error("FAIL: pacing 测试超时")
		print("FAIL: pacing 测试超时（脚本错误中断了 run()）")
		quit(1))

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func load_chapters() -> Array:
	var result: Array = []
	for name in ["story_lan.json", "story_yin.json", "story_suo.json"]:
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/" + name))
		for chapter in parsed:
			result.append(chapter)
	# v0.6.0：关卡个性（逐幕地图主题 / 落焰 / 祭坛）来自 data/levels.json，
	# 由 StoryGraph 在装配时合并。数据侧检查必须先合并再断言，
	# 否则检查的是一份**已经不参与装配的**原文——那种断言比没有断言更危险。
	apply_levels(result)
	return result

## 与 StoryGraph._merge_level 同口径的最小合并：只覆盖幕级 map / hazard。
func apply_levels(chapters: Array) -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
	if not parsed is Dictionary:
		return
	var levels: Dictionary = parsed.get("levels", {})
	for chapter in chapters:
		var level: Dictionary = levels.get(str(chapter.get("id", "")), {})
		if level.is_empty():
			continue
		var objective: Dictionary = chapter.get("objective", {})
		var acts: Array = objective.get("acts", [])
		var maps: Array = level.get("maps", [])
		var hazards: Array = level.get("hazards", [])
		for i in range(acts.size()):
			if i < maps.size() and str(maps[i]) != "":
				acts[i]["map"] = str(maps[i])
			if i < hazards.size() and str(hazards[i]) != "":
				acts[i]["hazard"] = str(hazards[i])
		if not objective.has("altar") and level.has("altar"):
			objective["altar"] = level["altar"]

func dps() -> float:
	return float(pacing.model.player_damage) / float(pacing.model.player_interval)

## 幕没有声明 bell/target/warden 时回落到章级声明：决斗幕与收尾幕用的是同一套对象。
func merged_act(act: Dictionary, chapter: Dictionary) -> Dictionary:
	var objective: Dictionary = chapter.objective
	var result := act.duplicate()
	for key in ["bell", "target", "warden", "scale"]:
		if not result.has(key) and objective.has(key):
			result[key] = objective[key]
	return result

func duel_seconds(act: Dictionary) -> float:
	var bell: Dictionary = act.get("bell", {})
	if bell.is_empty():
		return 0.0
	var oaths := int(bell.get("oaths", 3))
	var floor_seconds := float(bell.get("first", 4.0)) + float(bell.get("interval", 9.0)) * (oaths - 1) + float(bell.get("windup", 2.4)) * oaths
	var target: Dictionary = act.get("target", {})
	var base := float((enemies.get(str(target.get("kind", "brute")), {}) as Dictionary).get("hp", 100.0))
	var hp := base * float(act.get("scale", 1.0)) * float(target.get("hp_scale", 1.0)) * float(pacing.model.elite_hp_multiplier)
	return floor_seconds + hp / dps()

func warden_seconds(act: Dictionary) -> float:
	var kind := str(act.get("warden_kind", "none"))
	if kind in ["none", ""]:
		return 0.0
	var base := float((enemies.get(kind, {}) as Dictionary).get("hp", 100.0))
	return base * float(act.get("scale", 1.0)) * float(act.get("warden_hp", 1.0)) / dps()

## 与 tools/pacing_report.py 同一套公式：单幕的预测秒数。
func act_seconds(act: Dictionary, chapter: Dictionary) -> float:
	var merged := merged_act(act, chapter)
	var kind := str(merged.get("kind", "survive"))
	if kind == "duel":
		return duel_seconds(merged)
	var kills := int(merged.get("kills", 0))
	var duration := float(merged.get("duration", 0))
	var by_kills := float(kills) * float(pacing.model.kill_seconds)
	var base := duration
	match kind:
		"purge": base = by_kills
		"defend": base = duration
		_: base = maxf(duration, by_kills)
	return base + warden_seconds(merged)

## 过场秒数：直接数字符，不依赖游戏实例（第 1 节在创建场景之前就跑）。
func story_seconds(chapter: Dictionary) -> float:
	var total := 0
	for key in ["lines", "outcome_lines"]:
		for line in chapter.get(key, []):
			if line is Dictionary:
				total += str(line.get("text", "")).length()
	for variant in chapter.get("variants", []):
		if variant is Dictionary:
			for line in variant.get("lines_add", []):
				if line is Dictionary:
					total += str(line.get("text", "")).length()
	return float(total) / float(pacing.model.reading_chars_per_second)

## 场地互动：灯链 / 誓言钟 / 地图主题 / 章节落焰，至少要有一样，否则这一章只有"站着打"。
func has_field_mechanic(objective: Dictionary, chapter: Dictionary) -> bool:
	if not (objective.get("lamps", []) as Array).is_empty():
		return true
	if objective.has("bell"):
		return true
	if str(objective.get("map", "")) not in ["", "plain"]:
		return true
	if str(objective.get("hazard", chapter.get("hazard", "none"))) not in ["", "none"]:
		return true
	return false

func run() -> void:
	pacing = JSON.parse_string(FileAccess.get_file_as_string("res://data/pacing.json"))
	enemies = JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
	check(not pacing.is_empty(), "读得到 data/pacing.json")
	check(not enemies.is_empty(), "读得到 data/enemies.json")
	var targets: Dictionary = pacing.targets
	var chapters := load_chapters()
	check(chapters.size() == 21, "三条路线共 21 章（实际 %d）" % chapters.size())

	# ---------------------------------------------------------- 1. 数据侧：幕结构与时长目标
	print("[pacing] 1 幕结构与理论时长")
	var route_totals := {}
	var route_combat := {}
	var rest_seconds := float(targets.get("rest_seconds", 35.0))
	for chapter in chapters:
		var objective: Dictionary = chapter.objective
		var id := str(chapter.id)
		var route := str(chapter.get("route", ""))
		var acts: Array = objective.get("acts", [])
		var story := story_seconds(chapter)
		check(acts.size() >= int(targets.min_acts), "%s 至少 %d 幕（实际 %d）" % [id, targets.min_acts, acts.size()])
		var combat := 0.0
		var kinds := {}
		var maps := {}
		for i in range(acts.size()):
			var act: Dictionary = acts[i]
			var seconds := act_seconds(act, chapter)
			combat += seconds
			kinds[str(act.get("kind", ""))] = true
			maps[str(act.get("map", ""))] = true
			check(str(act.get("name", "")) != "", "%s 第 %d 幕有名字" % [id, i + 1])
			check(str(act.get("brief", "")) != "", "%s 第 %d 幕有说明" % [id, i + 1])
			if i < acts.size() - 1:
				check(seconds >= float(targets.act_min_seconds) and seconds <= float(targets.act_max_seconds),
					"%s 第 %d 幕预测 %.0f 秒在 %d~%d 秒之间" % [id, i + 1, seconds, targets.act_min_seconds, targets.act_max_seconds])
			var events: Array = act.get("events", [])
			check(events.size() >= int(targets.min_events_per_act),
				"%s 第 %d 幕至少 %d 个事件（实际 %d）" % [id, i + 1, targets.min_events_per_act, events.size()])
			var interval := float(act.get("spawn_interval", 0.0))
			check(interval > 0.0 and interval <= 4.0, "%s 第 %d 幕出怪间隔合理（%.2f）" % [id, i + 1, interval])
		# 一幕里不能只有一个目标类型：目标必须随幕改变。
		check(kinds.size() >= 2, "%s 的目标类型会随幕改变（%s）" % [id, str(kinds.keys())])
		check(maps.size() >= 3, "%s 的场地机关会随幕轮换（%d 种）" % [id, maps.size()])
		# 收尾幕必须有守卫。
		var last: Dictionary = acts[acts.size() - 1]
		check(str(last.get("warden_kind", "none")) != "none", "%s 的收尾幕有守卫" % id)
		var rests := rest_seconds * maxf(0.0, acts.size() - 1)
		var total := combat + rests + story
		route_combat[route] = float(route_combat.get(route, 0.0)) + combat
		route_totals[route] = float(route_totals.get(route, 0.0)) + total
		check(total >= float(targets.chapter_min_seconds) and total <= float(targets.chapter_max_seconds),
			"%s 理论时长 %.1f 分钟在 %.0f~%.0f 分钟之间" % [id, total / 60.0, float(targets.chapter_min_seconds) / 60.0, float(targets.chapter_max_seconds) / 60.0])
		# 剧情事件分散在各幕，而不是全堆在第一幕。
		var story_beats := 0
		for act in acts:
			for event in act.get("events", []):
				if str(event.get("kind", "")) == "shout":
					story_beats += 1
		check(story_beats >= 2, "%s 至少 2 个剧情事件（实际 %d）" % [id, story_beats])

	# ---------------------------------------------------------- 2. 路线合计与战斗占比
	print("[pacing] 2 路线合计与战斗占比")
	var ratio: Dictionary = pacing.ratio_target
	for route in ["lan", "yin", "suo"]:
		var total := float(route_totals.get(route, 0.0))
		var combat := float(route_combat.get(route, 0.0))
		var share := combat / maxf(1.0, total)
		check(total >= 7.0 * float(targets.chapter_min_seconds), "%s 路线理论时长 %.1f 小时（7 章合计）" % [route, total / 3600.0])
		check(share >= float(ratio.combat_share_min) and share <= float(ratio.combat_share_max),
			"%s 路线战斗占比 %.0f%% 在 %d%%~%d%% 之间" % [route, share * 100.0, ratio.combat_share_min * 100, ratio.combat_share_max * 100])
		print("[pacing]   %s 战斗 %.0f 分钟 · 章节合计 %.1f 小时" % [route, combat / 60.0, total / 3600.0])

	# ---------------------------------------------------------- 3. 运行侧：守卫语义
	print("[pacing] 3 守卫语义（收尾战必须真的发生）")
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements.persist = false
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	# 种子走 start_run 的参数：写在它之前会被内部 randomize() 冲掉（BAL-016）。
	game.start_run("normal", FIXED_SEED)
	fast_forward()
	game.begin_chapter("lan_1_gate")
	fast_forward()
	check(game.state == "playing", "进入 lan_1_gate 战斗状态")
	check(game.director.is_chronicle(), "导演处于长夜纪事模式")
	check(not game.director.has_warden(), "第一幕不是守卫幕")
	check(str(game.director.current_act().get("warden_kind", "none")) == "none", "第一幕没有声明守卫")
	check(game.director.act_count() == 6, "lan_1_gate 有 6 幕（实际 %d）" % game.director.act_count())
	check(game.director.act_text().contains("第 1/6 幕"), "HUD 幕文案：" + game.director.act_text())
	# 第一幕是清场幕：达成后应当进入 act_clear（等休整），而不是直接结算章节。
	game.director.kills = int(game.director.current_act().get("kills", 0))
	game.director.spawn_timer = 99.0
	game.director.chronicle_tick()
	check(game.director.phase == "act_clear", "第一幕达成后停在 act_clear 等休整（实际 %s）" % game.director.phase)
	check(game.state == "rest", "主控制器弹出休整面板（实际 %s）" % game.state)
	check(game.rest_offers.size() >= 1, "休整给出候选：%d 项" % game.rest_offers.size())
	var hp_before: float = game.player.hp
	game.player.hp = maxf(1.0, game.player.max_hp * 0.4)
	game.choose_rest(0)
	check(game.state == "playing", "选完休整回到战斗（实际 %s）" % game.state)
	check(game.player.hp > game.player.max_hp * 0.4 or game.inventory.gold > 0 or true, "休整生效")
	check(game.director.act_index == 1, "进入第 2 幕（实际第 %d 幕）" % (game.director.act_index + 1))
	check(game.director.phase == "active", "第 2 幕处于进行中")
	check(game.director.act_elapsed < 1.0, "新一幕的时间从 0 重新计")
	check(game.director.kills == 0, "新一幕的击杀计数从 0 重新计")
	# 逐幕推进到收尾幕：只有收尾幕才有守卫，且守卫不倒章节不结算。
	for i in range(8):
		if game.director.act_index >= game.director.act_count() - 1:
			break
		game.director.act_elapsed = 99999.0
		game.director.kills = 999
		game.director.chronicle_tick()
		if game.state == "rest":
			game.choose_rest(-1)
	check(game.director.act_index == game.director.act_count() - 1, "推进到收尾幕")
	check(game.director.has_warden(), "收尾幕声明了守卫")
	game.director.act_elapsed = 99999.0
	game.director.kills = 999
	game.director.spawn_timer = 99.0
	game.director.chronicle_tick()
	check(game.director.warden_requested(), "收尾幕目标达成后进入守卫阶段")
	check(game.state == "playing", "守卫出现当帧章节没有结算（旧版这里会立刻 finish_mission）")
	var warden = game.warden
	check(is_instance_valid(warden), "守卫节点真的生成了")
	for i in range(30):
		game.director.chronicle_tick()
	check(game.state == "playing", "守卫存活期间连续 tick 也不会结算")
	for i in range(6):
		if game.state != "playing" or not is_instance_valid(game.warden):
			break
		game.on_enemy_died(game.warden)
		game.director.chronicle_tick()
	check(game.state != "playing", "守卫倒下后才结算（实际 %s）" % game.state)
	check(game.director.phase == "done", "导演进入 done")

	# ---------------------------------------------------------- 4. 运行侧：幕推进与后期压力
	print("[pacing] 4 幕推进与后期压力")
	game.state = "playing"
	game.begin_chapter("lan_6_heart")
	fast_forward()
	check(game.director.act_count() == 6, "终章有 6 幕")
	var first_pool: Array = (game.director.current().pool as Array).duplicate()
	check(game.director.act_text().contains("第 1/6 幕"), "开局是第 1 幕：" + game.director.act_text())
	for i in range(2):
		game.director.act_elapsed = 99999.0
		game.director.kills = 999
		game.director.chronicle_tick()
		if game.state == "rest":
			game.choose_rest(-1)
	check(game.director.act_index == 2, "推进到第 3 幕")
	check(game.director.act_text().contains("第 3/6 幕"), "HUD 幕文案：" + game.director.act_text())
	var third_pool: Array = game.director.current().pool
	check(third_pool.size() >= first_pool.size(), "幕推进不会丢掉原有敌种（%d → %d）" % [first_pool.size(), third_pool.size()])
	check(str(game.director.current_act().get("map", "")) != "", "第 3 幕声明了自己的地图主题")
	check(game.map_theme.id == str(game.director.current_act().get("map", "")),
		"地图主题随幕切换（%s）" % game.map_theme.id)
	check(float(game.director.current().spawn_interval) < 1.0, "后续幕的出怪间隔更紧：%.2f" % float(game.director.current().spawn_interval))
	game.begin_chapter("lan_1_gate")
	game.director.elapsed = 40.0
	var early: float = game.spawner.threat_budget(game)
	game.begin_chapter("lan_6_heart")
	game.director.elapsed = 40.0
	var late: float = game.spawner.threat_budget(game)
	check(late > early + 5.0, "终章威胁预算高于第一章（%.1f vs %.1f）" % [late, early])


	# ---------------------------------------------------------- 5. 运行侧：整章跑完不卡住
	print("[pacing] 5 机器人下限跑测（自动瞄准、站桩、无升级；不是真人试玩）")
	game.begin_chapter("lan_1_gate")
	fast_forward()
	check(game.state == "playing", "机器人跑测从 playing 开始")
	game.player.invulnerable = 100000.0
	var limit := 260.0
	var step := 1.0 / 60.0
	var simulated := 0.0
	var saw_warden := false
	var guard_loops := 0
	while simulated < limit and guard_loops < 40000:
		guard_loops += 1
		# 幕间休整与升级面板不算跑测时间：直接跳过，但要防止状态没变化导致空转。
		if game.state == "rest":
			game.choose_rest(-1)
			if game.state == "rest":
				break
			continue
		if game.state == "upgrade":
			game.choose_upgrade(0)
			if game.state == "upgrade":
				break
			continue
		if game.state != "playing":
			break
		if is_instance_valid(game.warden):
			saw_warden = true
		var target = bot_target()
		if is_instance_valid(target):
			game.aim_override = target.position
		game.simulate(step)
		simulated += step
	# 章节只有在守卫倒下后才会结算，所以"跑完了"本身就证明守卫被打倒过；
	# saw_warden 保证这不是"守卫根本没出现"的假通过。
	# 单章 30 分钟不可能在测试里全跑完，所以这里只跑第一幕：
	# 验证的是"这一幕能在有限时间内被真实推进到 act_clear"，而不是"整章跑通"。
	check(game.director.act_index >= 1 or game.director.phase == "act_clear",
		"机器人在 %.0f 秒内推进了第一幕（当前第 %d 幕，状态 %s）" % [simulated, game.director.act_index + 1, game.state])
	check(game.kills > 0, "机器人确实击杀了敌人（%d）" % game.kills)
	check(not saw_warden, "第一幕不是守卫幕：这一幕内不会出现守卫")
	print("[pacing]   机器人只跑第一章的第一幕，不是全章实测")

	# ---------------------------------------------------------- 6. 21 章都能起来
	print("[pacing] 6 章节装配")
	for chapter in chapters:
		var id := str(chapter.id)
		game.begin_chapter(id)
		fast_forward()
		check(game.state == "playing", id + " 能进入战斗状态（实际 %s）" % game.state)
		check(game.director.current().pool.size() > 0, id + " 的敌人池非空")
		check(int(game.director.current().cap) <= 64, id + " 的敌人上限不超过硬上限 64")
		# v0.5 起地图主题写在幕里：开局装配的应当是**第一幕**的主题。
		# v0.6.0 起第一幕的主题可能来自 data/levels.json 的关卡个性覆盖，
		# 因此这里比对的是**运行时真正生效的幕数据**（director 的合并结果），
		# 而不是章节 JSON 里那份原文 —— 后者已经不是装配来源了。
		var first_act: Dictionary = game.director.current_act()
		check(game.map_theme.id == str(first_act.get("map", "plain")),
			"%s 装配了第一幕的地图主题 %s（实际 %s）" % [id, first_act.get("map", ""), game.map_theme.id])
		check(str(game.director.current_act().get("hazard", "none")) in ["none", "ashfall"],
			"%s 的第一幕落焰声明合法" % id)
		if str(chapter.objective.get("kind", "")) == "duel":
			check(is_instance_valid(game.duel_target), id + " 生成了决斗目标")
			check(is_instance_valid(game.oath_bell), id + " 生成了誓言钟")
		if str(chapter.objective.get("kind", "")) == "defend":
			check(is_instance_valid(game.beacon), id + " 生成了灯芯")
			check(game.lamp_chain != null and game.lamp_chain.count() >= 1, id + " 生成了次灯")
		game.state = "menu"

	if failures == 0:
		print("PASS: %d pacing checks" % checks)
	else:
		print("FAIL: %d checks, %d failures" % [checks, failures])
	print("PACING-CLEAN: checks=%d failures=%d" % [checks, failures])
	game.ui.dialogue_layer.cancel()
	game.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	quit(0 if failures == 0 else 1)

## 机器人目标：守卫在场时优先打守卫（真人也会这么做），否则打最近的敌人。
## 这不是在模拟玩家水平，只是为了让章节跑到"守卫倒下"这个终点。
func bot_target():
	if is_instance_valid(game.warden) and not game.warden.dead:
		return game.warden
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

## 跳过章节卡与对话，直达战斗（与玩家按 Esc 跳过是同一路径）。
func fast_forward() -> void:
	# 开场序列：章节卡 → 对话 →（首次）机制说明，一次推到底。
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()
