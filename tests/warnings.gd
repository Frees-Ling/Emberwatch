extends SceneTree
## 预警字段生命周期回归（玩家可见 bug：左上角红圈）。
##
## 事故：charger/caster/sentinel 的预警结束后只清 warning_line，
## 留下 warning_radius(250/300/500) 与默认 warning_position(0,0)；
## ArenaView 把 (0,0) 当圆心画圆形预警 → 左上角出现红圈；炼狱方位提示也会指向幽灵方向。
##
## 本套件对每个使用预警的敌人跑完整的“出现→解析”周期，断言字段全部归零，
## 并验证渲染/提示层的谓词在残留数据下也不会画出来。
const Isolate = preload("res://tests/isolate_guard.gd")
var game
var checks := 0
var failures := 0

func _initialize() -> void:
	if not Isolate.require_sandbox("warnings"):
		return
	call_deferred("run")
	var guard := create_timer(180.0)
	guard.timeout.connect(func():
		push_error("FAIL: warnings 测试超时")
		print("FAIL: warnings 测试超时（脚本错误可能中断了 run()）")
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
	game.selected_mode = game.data.mode_index("campaign")
	game.selected_character = 0
	game.start_run("normal")
	game.resume()
	game.player.invulnerable = 100

	# ---------------- 1. 出生即无预警 ----------------
	for kind in ["runner", "caster", "sentinel", "brute", "bomber", "summoner", "archer", "boss"]:
		game.clear_combat()
		var enemy = game.spawn_enemy(kind, false, game.player.position + Vector2(240, 0))
		check(not enemy.has_line_warning() and not enemy.has_area_warning(), "%s：出生时没有预警" % kind)
		check(enemy.warning_radius == 0.0 and enemy.warning_position == Vector2.ZERO, "%s：初始预警字段为零值" % kind)

	# ---------------- 2. 冲锋兵：锁线→冲锋，冲锋期间不能留下圆形预警 ----------------
	game.clear_combat()
	var charger = game.spawn_enemy("runner", false, game.player.position + Vector2(300, 0))
	charger.attack_timer = 0
	charger.tick(0.01, game)
	check(charger.phase == "windup" and charger.has_line_warning(), "冲锋兵蓄力时是线状预警")
	check(charger.warning_radius == 250.0, "冲锋兵锁线长度正确")
	charger.tick(0.75, game)
	check(charger.phase == "charge", "冲锋兵进入冲锋")
	check(not charger.has_line_warning() and not charger.has_area_warning(), "冲锋期间没有线状/区域预警")
	check(charger.warning_radius == 0.0 and charger.warning_position == Vector2.ZERO, "冲锋期间预警字段已全部归零（左上角红圈的根因）")
	charger.tick(0.7, game)
	check(charger.phase == "approach" and charger.warning_radius == 0.0, "冲锋结束后仍然没有残留预警")
	# 二次蓄力：字段能重新正确写入（不是永久失效）
	charger.attack_timer = 0
	charger.tick(0.01, game)
	check(charger.has_line_warning() and charger.warning_radius == 250.0, "冲锋兵第二次蓄力仍然正常")

	# ---------------- 3. 咒师 / 哨戒：解析后字段归零 ----------------
	game.clear_combat()
	var caster = game.spawn_enemy("caster", false, game.player.position + Vector2(300, 0))
	caster.attack_timer = 0
	caster.tick(0.01, game)
	check(caster.phase == "windup" and caster.has_line_warning(), "咒师锁定线状预警")
	caster.tick(0.85, game)
	check(caster.phase == "approach" and game.combat.projectiles.size() == 1, "咒师开火")
	check(not caster.has_line_warning() and not caster.has_area_warning() and caster.warning_radius == 0.0, "咒师开火后预警字段归零")
	game.clear_combat()
	var sentinel = game.spawn_enemy("sentinel", false, game.player.position + Vector2(320, 0))
	sentinel.attack_timer = 0
	sentinel.tick(0.01, game)
	check(sentinel.has_line_warning() and sentinel.warning_radius == 500.0, "哨戒锁定长光束预警")
	sentinel.tick(1.3, game)
	check(sentinel.phase == "approach" and sentinel.beam_flash > 0.0, "哨戒结算光束")
	check(not sentinel.has_line_warning() and not sentinel.has_area_warning() and sentinel.warning_radius == 0.0, "哨戒结算后预警字段归零")

	# ---------------- 4. 区域预警的完整周期（重卫/祭司/自爆兽/守卫） ----------------
	game.clear_combat()
	var brute = game.spawn_enemy("brute", false, game.player.position + Vector2(80, 0))
	brute.attack_timer = 0
	brute.tick(0.01, game)
	check(brute.phase == "windup" and brute.has_area_warning(), "重卫的砸击是区域预警")
	check(game.ARENA.has_point(brute.warning_position), "区域预警落点在竞技场内")
	brute.tick(1.0, game)
	check(brute.phase == "approach" and not brute.has_area_warning() and brute.warning_radius == 0.0, "重卫结算后区域预警清空")
	game.clear_combat()
	var summoner = game.spawn_enemy("summoner", false, game.player.position + Vector2(260, 0))
	summoner.attack_timer = 0
	summoner.tick(0.01, game)
	# 召唤是**召唤预警**，不是落点圈：产物走 spawn_enemy 的安全出生距离
	# （竞技场边缘），自己脚下不会结算任何伤害。旧断言用 has_area_warning()
	# 作探针，把"圆内会受伤"这个错误承诺固化了下来。
	check(summoner.has_summon_warning(), "祭司的召唤是召唤预警")
	check(not summoner.has_area_warning(), "召唤不得伪装成落点圈——圈内不会受伤")
	summoner.tick(1.4, game)
	check(not summoner.has_summon_warning() and not summoner.has_area_warning() and summoner.warning_radius == 0.0, "祭司召唤后预警清空")
	game.clear_combat()
	var bomber = game.spawn_enemy("bomber", false, game.player.position + Vector2(60, 0))
	bomber.tick(0.01, game)
	check(bomber.has_area_warning(), "自爆兽锁定自爆圈")
	bomber.tick(1.2, game)
	check(bomber.dead, "自爆兽结算后死亡（对象回收，不存在残留字段）")
	game.clear_combat()
	var boss = game.spawn_enemy("boss", false, Vector2(900, 500))
	boss.attack_timer = 0
	boss.tick(0.01, game)
	check(boss.has_area_warning() or boss.has_line_warning(), "守卫起手会写预警")
	# 只观察到“第一次解析之后”，避免守卫开始第二次蓄力时被误判成残留。
	var resolved := false
	for i in range(20):
		boss.tick(0.1, game)
		if boss.phase == "approach" and boss.warning_radius == 0.0:
			resolved = true
			break
	check(resolved, "守卫完成一次攻击解析")
	check(not boss.has_area_warning() and boss.warning_position == Vector2.ZERO, "守卫解析后不会留下区域预警")

	# ---------------- 4b. Telegraph 词汇：预警类型必须与后续招式逐格一致 ----------------
	# 回归：预警原按 pattern % 2 判定，结算却按 stage 再分 %2 / %3，两套判据不一致。
	# 后果是第 3 阶段的环射拿到玩家位置上的**落点圈**（承诺一个不存在的受击区），
	# 第 2 阶段的召唤也拿到与召唤无关的圈。预警在说谎，比没有预警更糟。
	var expect := {
		"1/0": "area", "1/1": "ring",
		"2/0": "area", "2/1": "ring", "2/2": "summon",
		"3/0": "ring", "3/1": "ring",
	}
	for key in expect:
		var parts: PackedStringArray = key.split("/")
		boss.stage = int(parts[0])
		boss.pattern = int(parts[1])
		var got: String = boss.next_attack_kind()
		check(got == expect[key], "招式类型 %s 应为 %s（实际 %s）" % [key, expect[key], got])

	# 端到端：真把 Boss 推到第 3 阶段，它给出的必须是环射预警而非落点圈。
	game.clear_combat()
	var boss3 = game.spawn_enemy("boss", false, Vector2(900, 500))
	boss3.hp = boss3.max_hp * 0.2      # 低于 0.33 → 第 3 阶段
	boss3.tick(0.01, game)             # 触发 enter_stage(3)，它会把 attack_timer 重置成 1.0
	check(boss3.stage == 3, "Boss 进入第 3 阶段")
	boss3.attack_timer = 0
	boss3.tick(0.01, game)
	check(boss3.has_ring_warning(), "第 3 阶段起手给出环射预警")
	check(not boss3.has_area_warning(), "第 3 阶段没有砸地技，不得给出落点圈")
	game.clear_combat()

	# ---------------- 5. 残留数据也画不出来（渲染 + 炼狱方位提示） ----------------
	game.director.difficulty = "nightmare"
	game.clear_combat()
	var ghost = game.spawn_enemy("crawler", false, Vector2(300, 300))
	# 人为构造旧版本的残留状态：这正是 v0.3.0 冲锋兵冲锋时的字段组合。
	ghost.warning_line = false
	ghost.warning_radius = 250.0
	ghost.warning_position = Vector2.ZERO
	check(not ghost.has_area_warning(), "落点在 (0,0) 的残留半径不算区域预警（渲染谓词）")
	check(not ghost.has_line_warning(), "没有锁线的残留半径不算线状预警")
	var collected: Array = game.vision.hint.collect(game.player.position, [ghost], 100.0, game.ARENA, 200.0, 6)
	check(collected.is_empty(), "炼狱方位提示不会为残影生成指向左上角的标记")
	# 正常预警仍然会被提示出来（谓词不是一刀切禁用）
	var archer = game.spawn_enemy("archer", false, game.player.position + Vector2(0, 400))
	archer.attack_timer = 0
	archer.tick(0.01, game)
	var fresh: Array = game.vision.hint.collect(game.player.position, [archer], 100.0, game.ARENA, 200.0, 6)
	check(fresh.size() == 1 and absf(angle_difference(fresh[0].angle, PI / 2)) < 0.01, "正常预警仍然生成方位提示")
	game.director.difficulty = "normal"

	# ---------------- 6. 状态机压力：连续 60 秒不出现幽灵预警 ----------------
	game.clear_combat()
	game.rng.seed = 20260928
	for kind in ["runner", "caster", "sentinel", "brute", "bomber", "summoner"]:
		for i in range(2):
			game.spawn_enemy(kind, false, Vector2(300 + i * 260, 300 + (i * 90) % 300))
	var ghosts := 0
	for i in range(1800):
		game.player.invulnerable = 100
		game.simulate(1.0 / 30.0)
		for enemy in game.enemies:
			if enemy.dead:
				continue
			if enemy.phase == "approach" and (enemy.warning_line or enemy.warning_radius > 0.0):
				ghosts += 1
		if game.state != "playing":
			break
	check(ghosts == 0, "30 秒压力模拟里没有“待机却带着预警字段”的敌人：" + str(ghosts))
	check(game.enemies.all(func(enemy): return not enemy.has_area_warning() or game.ARENA.has_point(enemy.warning_position)), "任何区域预警的落点都在竞技场内")

	print(("PASS" if failures == 0 else "FAIL") + ": %d warning lifecycle checks" % checks)
	print("WARNINGS-CLEAN: checks=%d failures=%d" % [checks, failures])
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)
