extends SceneTree
## 场地原型的实际结算回归：预警、一次进入伤害、护盾、奖励、推挤与清理。
const Isolate = preload("res://tests/isolate_guard.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	if not Isolate.require_sandbox("terrain"):
		return
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(detail)

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	game.achievements.persist = false
	game.tutorial.persist = false
	game.start_run("normal", 20260929)
	var terrain = game.map_theme.terrain
	terrain.clear()
	terrain.enabled = true
	terrain.params = {"hazards": {"warn": 0.5, "active": 3.0, "rest": 1.0,
		"damage_fraction": 0.1, "interval": 2.0}}
	var p: Vector2 = game.player.position
	terrain.hazards.append({"p": p, "radius": 45.0, "phase": "idle", "timer": 0.0, "armed": false})
	game.player.invulnerable = 0
	var start_hp: float = game.player.hp
	terrain.tick(0.1, game)
	check(terrain.hazards[0].phase == "warn" and game.player.hp == start_hp, "踩踏必须先预警")
	terrain.tick(0.5, game)
	check(terrain.hazards[0].phase == "active" and game.player.hp == start_hp, "预警结束才进入生效期")
	terrain.tick(0.1, game)
	var after_hit: float = game.player.hp
	check(after_hit < start_hp and terrain.last_damage > 0, "首次踏入会结算实际伤害")
	game.player.invulnerable = 0
	terrain.tick(0.1, game)
	check(game.player.hp == after_hit, "站在同一区域不会逐帧扣血")
	game.player.position = p + Vector2(300, 0)
	terrain.tick(0.1, game)
	game.player.position = p
	game.player.invulnerable = 0
	terrain.tick(0.1, game)
	check(game.player.hp < after_hit, "离开再进入可以再次受伤")
	var gold_before: int = game.inventory.gold
	terrain.rewards.append({"p": p, "radius": 30.0, "kind": "gold", "value": 7, "taken": false, "timer": 0.0})
	terrain.tick(0.1, game, false)
	check(game.inventory.gold == gold_before, "奖励关闭时不领取")
	terrain.tick(0.1, game, true)
	check(game.inventory.gold == gold_before + 7, "风险奖励打开后只发一次")
	terrain.tick(0.1, game, true)
	check(game.inventory.gold == gold_before + 7, "奖励不能重复领")
	terrain.obstacles.append({"p": Vector2(500, 400), "radius": 40.0, "wind_shield": 0.8})
	check(terrain.resolve(Vector2(500, 400), 12).distance_to(Vector2(500, 400)) >= 51.99,
		"重叠时软推挤到障碍外")
	check(terrain.wind_shield_at(Vector2(545, 400), Vector2.RIGHT) < 1.0,
		"障碍下风侧可以遮风")
	check(is_equal_approx(terrain.wind_shield_at(Vector2(455, 400), Vector2.RIGHT), 1.0),
		"障碍上风侧不遮风")
	terrain.clear()
	check(terrain.hazards.is_empty() and terrain.rewards.is_empty() and terrain.obstacles.is_empty(), "换幕清理全部实体")
	# start_run 会创建开场对白；退出前取消延迟对白回调，避免资源仍被 SceneTree 引用。
	game.ui.dialogue_layer.cancel()
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	print(("PASS" if failures == 0 else "FAIL") + ": %d terrain checks" % checks)
	quit(0 if failures == 0 else 1)
