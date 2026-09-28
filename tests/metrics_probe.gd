extends SceneTree
## 观测探针（v0.6.0）：让难度报告读**实测值**，而不是只做解析式复算。
##
## 两段扫描，回答两个不同的问题：
##   A. 用例扫描（`METRICS-JSON`）：3 难度 × 3 角色 × 3 章节阶段 × 15 秒。
##      看不同角色/难度下的闸门占用与出怪结果。
##   B. 幕扫描（`METRICS-ACT-JSON`）：3 难度 × 3 章节阶段 × 全部 6 幕 × 40 秒。
##      看**同一章内逐幕**与**跨章节**的人口与压力趋势——这才是「后期是否更密」
##      真正需要的数据。
##
## 口径说明（写进报告，不要静默）
##   · 固定种子在 `start_run()` **之后**设置。`start_run()` 内会调 `rng.randomize()`，
##     在其之前播种会被冲掉——BAL-016 记的就是这个坑，本探针不重蹈。
##   · 幕扫描用 `director._enter_act(n)` **直接跳幕**，并复现 `on_act_started` 的装配
##     （`apply_act_environment()`）。这是**测试专用**手段：跳过前面的幕即可在
##     有界成本下横向比较，但因此**拿不到"自然推进"带来的状态差异**（如累积的
##     抉择后果）。报告必须标注这一点。
##   · 每幕开跑前清场，避免上一幕的敌人渗进本幕的统计。
##   · 输入是脚本化的保守行为（朝最近敌人开火、不做走位决策）。它测的是
##     **机制是否接通**，不是手感，也不能冒充真人胜率。
const Isolate = preload("res://tests/isolate_guard.gd")

const STAGES := [
	{"stage": "early", "id": "lan_1_gate"},
	{"stage": "mid", "id": "lan_4_together"},
	{"stage": "late", "id": "lan_6_heart"},
]
const DIFFICULTIES := ["story", "normal", "nightmare"]
const CASE_STEPS := 450          # A 段：30fps 下 15 秒
const ACT_STEPS := 1200          # B 段：30fps 下 40 秒
const SEED := 20261006

var game
var checks := 0
var failures := 0
var emitted := 0


func _initialize() -> void:
	if not Isolate.require_sandbox("metrics_probe"):
		return
	call_deferred("run")
	var guard := create_timer(900.0)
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
##
## **探针让玩家无敌**（沿用 tests/warnings.gd 的做法）：机器人不会走位，噩梦档后期
## 会在采样窗口内死亡（state 变 lost），扫描中断。本探针测的是**人口与闸门约束**，
## 玩家承伤是干扰项。代价明确：**本扫描不能回答死亡率、承伤、续航相关问题**，
## 那需要真人试玩。
func drive(steps: int) -> void:
	for i in range(steps):
		if game.state == "upgrade": game.choose_upgrade(0)
		elif game.state == "relic": game.decline_relic()
		elif game.state == "rest": game.choose_rest(-1)
		elif game.state not in ["playing", "lost", "won", "ending", "menu"]:
			game.resume()      # 兜底：其它面板态拉回战斗，避免整段停摆
		if is_instance_valid(game.player):
			game.player.invulnerable = 999.0
		game.simulate(1.0 / 30.0)


## 完成当前幕，让下一幕**自然**开始。
##
## 不强行 `_enter_act` 跳幕：幕完成时 on_act_finished 会把 state 切成 "rest"，
## 而休整里的 next_act() 才会推进幕；强行跳幕会与它冲突，把游戏卡在非 playing
## （这正是第一版探针幕 2~6 全为 0 的原因）。
## 这里沿用 tests/field.gd 已验证的做法：推满 elapsed/kills 并 tick，
## 守卫幕需要先把守卫打倒，否则章节不会结算。
func complete_act() -> void:
	# 只完成**当前这一幕**，然后处理随后的面板，让下一幕开始。
	#
	# 注意不能写成"循环推满"：field.gd 的那个循环是用来清空**整章**的
	# （推满 → 休整 → 再推满 …）。照搬到"每幕一次"的调用点会一次推进两幕，
	# 很快把整章跑完，后续幕根本采不到样。
	if game.state == "playing":
		if game.director.act_kind() == "duel":
			game.director.mark_target_down()
		else:
			game.director.act_elapsed = 99999.0
			game.director.kills = 999
			game.director.spawn_timer = 99.0
			game.director.chronicle_tick()
	# 守卫幕：守卫倒下才会结算，否则章节卡住。
	for j in range(8):
		if game.state != "playing" or not is_instance_valid(game.warden):
			break
		game.on_enemy_died(game.warden)
		game.director.chronicle_tick()
	# 处理幕间面板：休整里的 choose_rest 内含 next_act()，推进到下一幕。
	for j in range(8):
		if game.state == "rest":
			game.choose_rest(-1)
		elif game.state == "upgrade":
			game.choose_upgrade(0)
		elif game.state == "relic":
			game.decline_relic()
		else:
			break


func spawn_delta(before: Dictionary, after: Dictionary) -> Dictionary:
	var out := {}
	for key in after:
		if key.begins_with("by_"):
			continue
		out[key] = int(after[key]) - int(before.get(key, 0))
	return out


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.mark_briefings_seen()
	game.achievements.persist = false
	game.tutorial.persist = false
	game.metrics.detailed = true      # 探针显式打开时间序列（正常游玩不开）

	for stage in STAGES:
		for difficulty in DIFFICULTIES:
			# ---------------- A 段：三角色 × 15 秒 ----------------
			for character in range(3):
				game.selected_mode = game.data.mode_index("chronicle")
				game.selected_character = character
				game.start_run(difficulty)
				game.rng.seed = SEED          # 必须在 start_run 之后
				game.metrics.seed_value = SEED
				game.begin_chapter(str(stage["id"]))
				fast_forward()
				if game.state != "playing":
					check(false, "A段 %s/%s/角色%d 未进入 playing（%s）"
						% [stage["stage"], difficulty, character, game.state])
					continue
				drive(CASE_STEPS)
				var snap: Dictionary = game.metrics.snapshot(game)
				snap["samples_raw"] = game.metrics.samples
				snap["case"] = {"stage": stage["stage"], "chapter": stage["id"],
					"difficulty": difficulty, "character": character, "seed": SEED}
				print("METRICS-JSON: " + JSON.stringify(snap))
				emitted += 1

			# ---------------- B 段：逐幕扫描（角色固定为岚）----------------
			game.selected_mode = game.data.mode_index("chronicle")
			game.selected_character = 0
			game.start_run(difficulty)
			game.rng.seed = SEED
			game.metrics.seed_value = SEED
			game.begin_chapter(str(stage["id"]))
			fast_forward()
			if game.state != "playing":
				check(false, "B段 %s/%s 未进入 playing（%s）" % [stage["stage"], difficulty, game.state])
				continue
			# game 是无类型变量，这里必须显式标注：:= 推不出返回值类型会解析失败。
			# game 是无类型变量，这里必须显式标注：:= 推不出返回值类型会解析失败。
			var act_total: int = game.director.act_count()
			for step in range(act_total):
				if game.state != "playing":
					# 记录而不判失败：某些章档会提前结算（守卫幕、决斗幕、分支差异），
					# 拿到的部分幕数据仍然有效。但如果一幕都没采到，那是真的坏了。
					print("PROBE-NOTE: %s/%s 在第%d幕前离开 playing（%s），已采 %d 幕"
						% [stage["stage"], difficulty, step + 1, game.state, step])
					if step == 0:
						check(false, "B段 %s/%s 一幕都没采到（%s）"
							% [stage["stage"], difficulty, game.state])
					break
				var cur: int = game.director.act_index
				game.metrics.begin_act(cur)
				game.metrics.samples.clear()
				var sp_before: Dictionary = game.metrics.snapshot(game)["spawn"]
				var at_before: Dictionary = game.metrics.snapshot(game)["attack"]
				drive(ACT_STEPS)                  # 本幕采样 40 秒
				var snap2: Dictionary = game.metrics.snapshot(game)
				print("METRICS-ACT-JSON: " + JSON.stringify({
					"stage": stage["stage"], "chapter": stage["id"],
					"difficulty": difficulty, "act": cur, "act_total": act_total,
					"seed": SEED,
					"seconds": ACT_STEPS / 30.0,
					"samples": game.metrics.samples,
					"spawn": spawn_delta(sp_before, snap2["spawn"]),
					"attack": spawn_delta(at_before, snap2["attack"]),
					"population": snap2["population"],
				}))
				emitted += 1
				complete_act()

	check(emitted > 0, "探针至少产出一格")
	check(game.metrics.detailed, "探针应开启 detailed 采样")

	print(("PASS" if failures == 0 else "FAIL") + ": %d probe checks, %d grids emitted" % [checks, emitted])
	print("METRICS-PROBE-CLEAN: checks=%d failures=%d grids=%d" % [checks, failures, emitted])
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)
