extends SceneTree
## 长夜纪事经验曲线：核对数据、真实开局注入及旧模式隔离。

const Isolate = preload("res://tests/isolate_guard.gd")
const Player = preload("res://scripts/actors/player.gd")
const FIXED_SEED := 20260929
var checks := 0
var failures := 0

func _initialize() -> void:
	if not Isolate.require_sandbox("progression"):
		return
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: " + detail)

func run() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/progression.json"))
	check(parsed is Dictionary, "经验曲线数据可读取")
	if not parsed is Dictionary:
		quit(1)
		return
	var curve: Dictionary = parsed.get("chronicle_xp", {})
	check(curve.get("knee", -1) == 20, "曲线拐点由数据文件决定")
	var player := Player.new()
	for level in [1, 10, 20, 21, 38, 71]:
		player.level = level
		check(player.xp_needed() == 5 + level * 3, "未注入时保留旧门槛：Lv%d" % level)
	player.xp_curve = curve.duplicate()
	for level in [1, 20, 21, 38, 71]:
		player.level = level
		var late: int = maxi(0, level - 20)
		var expected: int = 5 + 3 * level + ceili(0.18 * late * late)
		check(player.xp_needed() == expected, "纪事门槛：Lv%d 应为 %d" % [level, expected])
	check(player.xp_needed() == 687, "Lv71 门槛由 218 提升至 687")
	player.free()

	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.achievements.persist = false
	game.tutorial.persist = false
	game.mark_briefings_seen()
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run("normal", FIXED_SEED)
	check(game.player.xp_curve == curve, "纪事开局实际注入数据曲线")
	game.player.level = 71
	check(game.player.xp_needed() == 687, "纪事运行期使用新门槛")
	for mode_id in ["campaign", "hunt", "endless"]:
		game.selected_mode = game.data.mode_index(mode_id)
		game.start_run("normal", FIXED_SEED)
		game.player.level = 71
		check(game.player.xp_curve.is_empty(), "%s 没有注入纪事曲线" % mode_id)
		check(game.player.xp_needed() == 218, "%s 运行期保留旧门槛" % mode_id)
	game.ui.dialogue_layer.cancel()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	print(("PASS" if failures == 0 else "FAIL") + ": %d progression checks" % checks)
	quit(0 if failures == 0 else 1)
