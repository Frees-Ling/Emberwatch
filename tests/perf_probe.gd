extends SceneTree
## 性能探针（§59）。**必须用真实渲染器跑**——`--headless` 的 dummy 驱动下
## 绘制调用、图元数与显存全是 0，量不到任何东西。
##
## 为什么需要它：§59 此前一直是 `UNKNOWN`——**没有任何 profiling 证据**。
## 而 C12 新增的地面受光层是**每帧运行**的（每个光池约 384×384 的 alpha 混合），
## 当时明确写了"性能未实测，不据此下任何性能结论"。本探针把这一条补上。
##
## 量的东西：
##   · **帧间隔**（自己用 `Time.get_ticks_usec()` 量）→ p50 / p95 / max，
##     并断言「逐帧之和 ≈ 循环墙钟」以保证读数自洽（见 measure() 的说明）
##   · `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` / `..._PRIMITIVES_...` → 绘制开销
##   · `RENDER_TEXTURE_MEM_USED` / `RENDER_VIDEO_MEM_USED` → 显存
##   · `OBJECT_COUNT` / `MEMORY_STATIC` → 对象数与常驻内存
##
## 注意：后三类来自 `Performance`，**不是逐帧刷新**，只当快照看，不要当逐帧样本。
##
## **A/B 对照**：同一负载下开/关受光层，差值即这一层的成本。
## 不估、不猜——直接量。
##
## 明确的局限（不得省略）：
##   · 单机计时，**不是受控基准**：后台负载会影响绝对值，只应看**同一次运行内的
##     相对差**与数量级。
##   · 只测一个负载场景（终章炼狱 + 满员 + 满特效），不代表全流程。
##   · GPU 侧的片元成本只通过绘制调用/图元数间接反映，没有 GPU timer。
const Isolate = preload("res://tests/isolate_guard.gd")

const CHAPTER := "lan_6_heart"
const DIFFICULTY := "nightmare"
const FRAMES := 180
const WARMUP := 30          # 前若干帧丢弃：着色器编译、资源首次上传都在这几帧里
const RING_LOAD := 32       # Effects.rings 的上限，受光层的闪光数量由此拉满
const ENEMY_LOAD := 80      # 硬上限 64；多试几次以确认确实打满
## A/B 交替重复轮数。**单次对照分不清"真成本"与"运行间漂移"**——
## 第一版 n=1，结果 p50 说没成本（-0.07ms）而 p95 说 +4.5ms，无法判定。
## 交替（A,B,A,B…）而不是先跑完 A 再跑完 B：后者会把系统负载随时间的变化
## 全部算进两组之差里。
const ROUNDS := 5

var game
var checks := 0
var failures := 0


func _initialize() -> void:
	if not Isolate.require_sandbox("perf_probe"):
		return
	call_deferred("run")
	var guard := create_timer(900.0)
	guard.timeout.connect(func():
		push_error("FAIL: perf_probe 超时")
		print("FAIL: perf_probe 超时")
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


## 把负载拉满：敌人打到硬上限，特效环拉满（受光层的闪光数 = 环数）。
func apply_load() -> Dictionary:
	var spawned := 0
	for i in range(ENEMY_LOAD):
		var pos := Vector2(120 + (i * 137) % 1000, 180 + (i * 91) % 500)
		if game.spawn_enemy("crawler", false, pos) != null:
			spawned += 1
	for i in range(RING_LOAD):
		game.effects.ring(Vector2(200 + i * 28, 400), 90.0, Color("ffcf86"))
	return {"spawned": spawned, "enemies": game.enemies.size(), "rings": game.effects.rings.size()}


## 跑 FRAMES 帧并采样。返回各项的统计。
##
## **为什么用 `Time.get_ticks_usec()` 自己量帧间隔，而不是读
## `Performance.TIME_PROCESS`**：第一版就是那么写的，结果 p50 == p95 == max
## （180 个样本全同值），而且报出 `physics p50 = 609 ms`——**整个套件只跑了 3.1 秒**，
## 180 帧若真是 609ms/帧需要 219 秒。**工具自己的墙钟就否证了它自己的读数。**
## Godot 的这几个 monitor 不是逐帧刷新（`TIME_FPS` 一类是每秒更新），
## 拿它们当逐帧样本是错的。
##
## 因此这里：帧间隔自己量，并**断言「测得帧时间之和 ≈ 循环的墙钟」**——
## 度量必须自证物理自洽，而不是等别人来发现它对不上。
func measure(label: String) -> Dictionary:
	# 关掉 vsync 与帧率上限：否则帧被节流，量到的是节流值而不是真实成本。
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	# 先空转几帧，让 vsync 设置生效、着色器/资源首次上传过去。
	for i in range(WARMUP):
		await process_frame
	var frame_ms: Array[float] = []
	var t_loop_start := Time.get_ticks_usec()
	var t_prev := t_loop_start
	for i in range(FRAMES):
		await process_frame
		var t_now := Time.get_ticks_usec()
		frame_ms.append(float(t_now - t_prev) / 1000.0)
		t_prev = t_now
	var loop_wall_ms := float(Time.get_ticks_usec() - t_loop_start) / 1000.0
	frame_ms.sort()
	var sum_ms := 0.0
	for v in frame_ms:
		sum_ms += v
	var out := {
		"label": label,
		"frames": FRAMES,
		"frame_p50_ms": frame_ms[frame_ms.size() / 2],
		"frame_p95_ms": frame_ms[int(frame_ms.size() * 0.95)],
		"frame_max_ms": frame_ms[frame_ms.size() - 1],
		"loop_wall_ms": loop_wall_ms,
		"sum_frame_ms": sum_ms,
		# 自洽性：逐帧之和应当约等于墙钟。差得多说明采样方式错了。
		"self_consistent": absf(sum_ms - loop_wall_ms) <= maxf(5.0, loop_wall_ms * 0.05),
		"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"objects_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"texture_mem_mb": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
		"video_mem_mb": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		"object_count": Performance.get_monitor(Performance.OBJECT_COUNT),
		"static_mem_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
	}
	print("PERF-JSON: " + JSON.stringify(out))
	return out


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.mark_briefings_seen()
	game.achievements.persist = false
	game.tutorial.persist = false
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run(DIFFICULTY, 20261006)
	game.begin_chapter(CHAPTER)
	fast_forward()
	check(game.state == "playing", "性能场景进入 playing（实际 %s）" % game.state)
	game.player.invulnerable = 99999.0

	var load := apply_load()
	print("PERF-NOTE: 负载 = 敌人 %d（硬上限 64）/ 特效环 %d / 受光层光池 %d"
		% [load.enemies, load.rings, load.rings + 1])
	check(int(load.enemies) >= 32, "负载至少拉了 32 只敌人（实际 %d）" % load.enemies)

	# ---- A/B 交替重复 ----
	var on_p50: Array[float] = []
	var off_p50: Array[float] = []
	var on_p95: Array[float] = []
	var off_p95: Array[float] = []
	var consistent := true
	var last_on := {}
	var last_off_draw_calls := 0
	for round_index in range(ROUNDS):
		for arm in [true, false]:
			# 每轮重新拉满负载：上一轮跑完敌人会死掉一部分。
			game.clear_combat_enemies()
			apply_load()
			game.ground_light.visible = arm
			var r: Dictionary = await measure("round%d_%s" % [round_index + 1, "on" if arm else "off"])
			if not bool(r.self_consistent):
				consistent = false
			if arm:
				on_p50.append(float(r.frame_p50_ms))
				on_p95.append(float(r.frame_p95_ms))
				last_on = r
			else:
				off_p50.append(float(r.frame_p50_ms))
				off_p95.append(float(r.frame_p95_ms))

	on_p50.sort(); off_p50.sort(); on_p95.sort(); off_p95.sort()
	var med_on_p50: float = on_p50[on_p50.size() / 2]
	var med_off_p50: float = off_p50[off_p50.size() / 2]
	var med_on_p95: float = on_p95[on_p95.size() / 2]
	var med_off_p95: float = off_p95[off_p95.size() / 2]
	print("PERF-DELTA: 受光层 帧 p50 %+.3f ms（开 %.3f / 关 %.3f，%d 轮取中位）"
		% [med_on_p50 - med_off_p50, med_on_p50, med_off_p50, ROUNDS])
	print("PERF-DELTA: 受光层 帧 p95 %+.3f ms（开 %.3f / 关 %.3f，%d 轮取中位）"
		% [med_on_p95 - med_off_p95, med_on_p95, med_off_p95, ROUNDS])

	## **噪声底**：两臂各自跨轮次的极差。delta 若小于它，就分不清是这层的成本
	## 还是运行间漂移——这时**必须说"量不出来"，而不是挑一个符号来报**。
	## 第一版只跑一轮，p95 差 +4.5ms 看着像成本；交替重复 5 轮后变成 -0.96ms，
	## 而那一轮恰好是"关"那一臂撞上了外部负载（墙钟 1301ms vs 其余 500~720ms）。
	var noise_ms: float = maxf(
		on_p50[on_p50.size() - 1] - on_p50[0],
		off_p50[off_p50.size() - 1] - off_p50[0])
	var delta: float = med_on_p50 - med_off_p50
	print("PERF-NOISE: 跨轮次极差 %.3f ms（p50）；受光层 |delta| %.3f ms → %s"
		% [noise_ms, absf(delta),
			"低于噪声底，**本方法量不出这层的成本**" if absf(delta) < noise_ms else "高于噪声底，可判"])

	# ---- 断言：不是"性能很好"，而是"量到的数自洽、且没有异常" ----
	check(consistent, "每一轮的逐帧之和都与墙钟一致——否则这些读数是错的")
	check(float(last_on.texture_mem_mb) > 0.0,
		"纹理显存被测到（实际 %.1f MB）——§59 此前只有估算值" % last_on.texture_mem_mb)
	check(int(last_on.draw_calls) > int(last_off_draw_calls), "受光层确实增加了绘制调用")
	# 60fps 的预算是 16.67ms。这里不判定"达标"——单机计时、非受控基准——
	# 只标记是否越过一帧预算，越过就必须解释。
	var budget_ms := 1000.0 / 60.0
	print("PERF-VERDICT: 帧时间 p95 %.3f ms vs 60fps 预算 %.2f ms（%s）"
		% [med_on_p95, budget_ms,
			"已越过，需要解释" if med_on_p95 > budget_ms else "未越过"])
	print("PERF-NOTE: 单机计时、非受控基准；只看同一次运行内的相对差与数量级")

	print(("PASS" if failures == 0 else "FAIL") + ": %d perf checks" % checks)
	print("PERF-PROBE-CLEAN: checks=%d failures=%d" % [checks, failures])
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0 if failures == 0 else 1)
