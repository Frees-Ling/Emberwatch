extends SceneTree
## 观测探针（v0.6.0）：让困难度报告读**实测值**，而不是只做解析式复算。
##
## 它不平判通过与否，只做两件事：
##   1. 按 难度 × 角色 × 章节阶段 的矩阵各跑一段固定种子模拟
##   2. 每格打印一行 `METRICS-JSON: {...}`，供 tools/difficulty_report.py --observed 解析
## 最后照常打印 PASS 行，好让它能走标准隔离运行器（也就自动获得沙盒保护）。
##
## 口径说明（写进报告，不要静默）
##   · 固定种子在 `start_run()` **之后**设置。`start_run()` 内会调 `rng.randomize()`，
##     在其之前播种会被冲掉——BAL-016 记的就是这个坑，本探针不重蹈。
##   · 矩阵只覆盖三条路线的三个代表章节；不声称覆盖全部 21 章。
##   · 输入是脚本化的保守行为（朝最近敌人开火 + 不做走位决策），
##     它测的是**机制是否接通**，不是手感，也不能冒充真人胜率。
##   · 采样默认关闭；本探针显式打开 detailed，以便报告能算 P90/P95。
const Isolate = preload("res://tests/isolate_guard.gd")

## 章节阶段代表：路线首章 / 中段 / 末章。
const CHAPTERS := [
	{"stage": "early", "id": "lan_1_gate"},
	{"stage": "mid", "id": "lan_4_together"},
	{"stage": "late", "id": "lan_6_heart"},
]
const DIFFICULTIES := ["story", "normal", "nightmare"]
const STEPS := 450              # 30fps 下 15 秒
const SEED := 20261006

var game
var checks := 0
var failures := 0
var emitted := 0


func _initialize() -> void:
	if not Isolate.require_sandbox("metrics_probe"):
		return
	call_deferred("run")
	var guard := create_timer(300.0)
	guard.timeout.connect(func():
		push_error("FAIL: metrics_probe 超时")
		print("FAIL: metrics_probe 超时")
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


## 跑一段并处理途中弹出的面板（不处理就永远停在非 playing 状态）。
func drive(steps: int) -> void:
	for i in range(steps):
		if game.state == "upgrade": game.choose_upgrade(0)
		elif game.state == "relic": game.decline_relic()
		elif game.state == "rest": game.choose_rest(-1)
		game.simulate(1.0 / 30.0)


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.mark_briefings_seen()
	game.achievements.persist = false
	game.tutorial.persist = false
	game.metrics.detailed = true      # 探针显式打开时间序列（正常游玩不开）

	for chapter in CHAPTERS:
		for difficulty in DIFFICULTIES:
			for character in range(3):
				game.selected_mode = game.data.mode_index("chronicle")
				game.selected_character = character
				game.start_run(difficulty)
				# 播种必须在 start_run 之后：它内部会 randomize()。
				game.rng.seed = SEED
				game.metrics.seed_value = SEED
				game.begin_chapter(str(chapter["id"]))
				fast_forward()
				if game.state != "playing":
					check(false, "%s/%s/角色%d 未进入 playing（实际 %s）" % [
						chapter["stage"], difficulty, character, game.state])
					continue
				drive(STEPS)
				var snap: Dictionary = game.metrics.snapshot(game)
				# 采样序列单独带上：snapshot() 只给条数以保持精简，
				# 但报告要算 Cap/Budget 占用率的 P95，必须拿到逐样本的
				# cap 与 budget（它们逐幕变化，事后还原不出来）。
				snap["samples_raw"] = game.metrics.samples
				snap["case"] = {
					"stage": chapter["stage"], "chapter": chapter["id"],
					"difficulty": difficulty, "character": character, "seed": SEED,
				}
				print("METRICS-JSON: " + JSON.stringify(snap))
				emitted += 1
				# 每格都必须留下可解释的痕迹：要么出过怪，要么说明了为什么没出。
				var sp: Dictionary = snap["spawn"]
				check(int(sp["opportunities"]) > 0 or int(sp["attempts"]) > 0,
					"%s/%s/角色%d 应有出怪机会或尝试" % [chapter["stage"], difficulty, character])

	check(emitted == CHAPTERS.size() * DIFFICULTIES.size() * 3,
		"矩阵格数应为 %d，实际 %d" % [CHAPTERS.size() * DIFFICULTIES.size() * 3, emitted])

	print(("PASS" if failures == 0 else "FAIL") + ": %d probe checks, %d cases emitted" % [checks, emitted])
	print("METRICS-PROBE-CLEAN: checks=%d failures=%d cases=%d" % [checks, failures, emitted])
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)
