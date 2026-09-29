extends SceneTree
## 真实渲染器下隔离测量 0/180 颗结晶的重绘帧间隔；只报告，不凭单机计时宣称达标。
const Isolate = preload("res://tests/isolate_guard.gd")
const ROUNDS := 3
const FRAMES := 120
var game

func _initialize() -> void:
	if not Isolate.require_sandbox("drop_perf"):
		return
	call_deferred("run")

func measure(label: String) -> Dictionary:
	for i in range(20):
		game.view.queue_redraw()
		await process_frame
	var samples: Array[float] = []
	var start := Time.get_ticks_usec()
	var previous := start
	for i in range(FRAMES):
		game.view.queue_redraw()
		await process_frame
		var now := Time.get_ticks_usec()
		samples.append(float(now - previous) / 1000.0)
		previous = now
	var wall := float(Time.get_ticks_usec() - start) / 1000.0
	samples.sort()
	var total := 0.0
	for sample in samples:
		total += sample
	var result := {"label": label, "p50_ms": samples[FRAMES / 2],
		"p95_ms": samples[int(FRAMES * 0.95)], "wall_ms": wall,
		"consistent": absf(total - wall) <= maxf(5.0, wall * 0.05),
		"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)}
	print("DROP-PERF-JSON: " + JSON.stringify(result))
	return result

func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.achievements.persist = false
	game.tutorial.persist = false
	game.mark_briefings_seen()
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run("normal", 20260929)
	game.begin_chapter("lan_1_gate")
	for i in range(8):
		if not game.ui.intro_pending(): break
		game.ui.skip_intro()
	game.resume()
	game.state = "paused"
	var values: Array[float] = []
	var full_p50: Array[float] = []
	var empty_p50: Array[float] = []
	var consistent := true
	for round_index in range(ROUNDS):
		for full in [false, true]:
			game.gems.clear()
			if full:
				for i in range(180):
					game.gems.append({"p": Vector2(80 + (i % 18) * 62, 170 + (i / 18) * 50), "value": 1})
			var result: Dictionary = await measure("round%d_%s" % [round_index + 1, "180" if full else "0"])
			consistent = consistent and bool(result.consistent)
			if full:
				full_p50.append(float(result.p50_ms))
			else:
				empty_p50.append(float(result.p50_ms))
			values.append(float(result.p95_ms))
	full_p50.sort()
	empty_p50.sort()
	print("DROP-PERF-DELTA: 180颗相对0颗 p50 %+.3f ms（各%d轮中位；单机非受控）" % [
		full_p50[ROUNDS / 2] - empty_p50[ROUNDS / 2], ROUNDS])
	print("DROP-PERF-NOTE: 测隔离重绘，不包括拾取、怪物、弹幕；这些负载须另测")
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	print(("PASS" if consistent else "FAIL") + ": drop perf timing self-consistency")
	quit(0 if consistent else 1)
