extends SceneTree
## 观测探针（v0.6.0）：让难度报告读**实测值**，而不是只做解析式复算。
##
## 两段扫描，回答两个不同的问题：
##   A. 用例扫描（`METRICS-JSON`）：3 难度 × 3 角色 × 3 章节阶段 × 15 秒。
##      看不同角色/难度下的闸门占用与出怪结果。
##   B. 幕扫描（`METRICS-ACT-JSON`）：3 难度 × 3 章节阶段 × 全部 6 幕 × **整幕**。
##      看**同一章内逐幕**与**跨章节**的人口与压力趋势——这才是「后期是否更密」
##      真正需要的数据。窗口由**幕的自然边界**切，不由步数切（C14 改）。
##
## 口径说明（写进报告，不要静默）
##   · 固定种子走 `start_run(mode, seed)` 的**参数**。`start_run()` 内会调
##     `rng.randomize()`：在它之前播种会被冲掉（BAL-016 就是这个坑），
##     在它之后播种则覆盖不到 rng 的首次消耗、且与 `metrics.seed_value` 对不上。
##   · 幕是**自然推进**的：把当前幕跑完（`drive_act`）→ `complete_act()` 里
##     处理休整面板 → 休整里的 `next_act()` 进入下一幕。因此整章是**连续的一局**，
##     跨幕状态（抉择后果、资源累积、升级）都真实保留。
##     （早期版本曾用 `director._enter_act(n)` 直接跳幕，那份说明已过时——C14 更正。）
##     **代价**：幕内没跑完就被安全阀截断的幕（见 PROBE-NOTE）窗口偏短，
##     报告必须按实际秒数归一，不能假定每幕时长相同。
##   · 每幕开跑前只清**统计窗口**（`metrics.begin_act` + `samples.clear()`），
##     不动战场——上一幕残留的敌人会算进本幕开头的同屏数，这是有意的：
##     真实游玩里幕与幕之间也不是"场地瞬间清空"。
##   · 输入是脚本化的保守行为（朝最近敌人开火、不做走位决策）。它测的是
##     **机制是否接通**，不是手感，也不能冒充真人胜率。
##   · **灯芯血量被钉住**（与玩家无敌同类）：防御幕的「能不能守住」本探针测不了。
##     保留 hp>0 是为了不改变近战敌人的索敌目标，从而不改变其走位。
const Isolate = preload("res://tests/isolate_guard.gd")

const STAGES := [
	{"stage": "early", "id": "lan_1_gate"},
	{"stage": "mid", "id": "lan_4_together"},
	{"stage": "late", "id": "lan_6_heart"},
]
const DIFFICULTIES := ["story", "normal", "nightmare"]
const CASE_STEPS := 450          # A 段：30fps 下 15 秒
## B 段每幕的**步数安全阀**：最长的一幕 315 秒 = 9450 步，留出余量。
## 正常路径不是"跑满这个数"，而是"幕自己结束"（见 drive_act）——
## 撞到上限意味着这一幕不会自然收束，会记一条 PROBE-NOTE。
const ACT_STEP_CAP := 12000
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


## 钉住灯芯血量。**与"玩家无敌"是同一类取舍**（见下），但它多解决一个具体问题。
##
## 事故：`mid` 章档（`lan_4_together`）只采到 1 幕，长期登记为"defend 幕不守灯"。
## C15 查因发现**登记的位置是错的**：那一章的**章节级** `kind` 是 `defend`，
## 于是 `setup_mission_actors()` 在**章节开局**就放下了灯芯（`弩位灯`，hp 130），
## **与当前第几幕无关**——第 1、2 幕明明是 `purge`/`survive`，灯芯却一直在场上。
## 被动机器人不守灯，灯芯被打掉 → 任务失败 → `lost`，采样在第 2 幕前就断了。
##
## 钉住 hp（而不是删掉灯芯）保留了它的**索敌作用**：近战敌人的目标判定是
## `beacon.hp > 0` 时打灯芯，所以敌人的走位与真实游玩一致，只是不会把任务打输。
## 代价明确：**防御幕的"能不能守住"本探针测不了**，与"测不了死亡率"同一条边界。
func pin_beacon() -> void:
	if is_instance_valid(game.beacon):
		game.beacon.hp = maxf(game.beacon.hp, 100000.0)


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
		pin_beacon()
		game.simulate(1.0 / 30.0)


## 把**当前这一幕跑完**，返回实际步数。
##
## **为什么不再采固定 40 秒**：幕长 240–315 秒（且第 1 幕是 0 秒的击杀幕），
## 40 秒窗口只覆盖幕首的爬升段，会把开头那一段的斜率当成整幕的水平——
## C6 的结论有一半就是这么错掉的，C7 把窗口从 15 秒扩到 40 秒
## 只是把偏差改小，没有消除。
##
## 现在**窗口由玩法事件定义，不由步数定义**：幕结束（`phase` 离开 active）、
## 幕号变化、或离开可玩状态就停。
##
## 返回实际步数供报告做速率归一——原先一律除 40 秒，
## 对提前结束的幕（防御幕信标被打掉、清剿幕提前达标）是错的。
func drive_act(cap: int) -> int:
	var start_act: int = game.director.act_index
	var n := 0
	while n < cap:
		if game.state == "upgrade": game.choose_upgrade(0)
		elif game.state == "relic": game.decline_relic()
		elif game.state == "rest": break        # 幕已自然结束，推进交给 complete_act
		elif game.state not in ["playing", "lost", "won", "ending", "menu"]:
			game.resume()                       # 兜底：其它面板态拉回战斗
		if game.state in ["lost", "won", "ending", "menu"]: break
		if game.director.act_index != start_act: break
		if game.director.phase != "active": break
		if is_instance_valid(game.player):
			game.player.invulnerable = 999.0
		pin_beacon()
		game.simulate(1.0 / 30.0)
		n += 1
	return n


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
				game.start_run(difficulty, SEED)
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
			game.start_run(difficulty, SEED)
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
				var used: int = drive_act(ACT_STEP_CAP)   # 本幕跑完，不是跑固定时长
				var natural: bool = used < ACT_STEP_CAP
				if not natural:
					print("PROBE-NOTE: %s/%s 第%d幕未在 %d 步内自然收束（kind=%s），窗口被安全阀截断"
						% [stage["stage"], difficulty, cur + 1, ACT_STEP_CAP, game.director.act_kind()])
				var snap2: Dictionary = game.metrics.snapshot(game)
				print("METRICS-ACT-JSON: " + JSON.stringify({
					"stage": stage["stage"], "chapter": stage["id"],
					"difficulty": difficulty, "act": cur, "act_total": act_total,
					"seed": SEED,
					"seconds": used / 30.0,
					"steps": used,
					"natural": natural,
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
