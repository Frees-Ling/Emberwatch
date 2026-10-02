extends SceneTree
var game
var checks := 0
var failures := 0
const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("smoke"):
		return
	call_deferred("run")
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
	# 测试不得写真实成就档：此前 smoke 会推进本机 achievements.cfg（如精英击杀计数）。
	game.achievements.persist = false
	check(game.state == "menu", "title")
	check(game.selected_mode==game.data.mode_index("interwoven") and game.data.mode_index("chronicle") == 0 and game.data.mode_index("campaign") == 1, "交织篇章为默认入口且旧模式保留")
	check(game.story.order.size() == 21 and game.story.validate().is_empty(), "章节图随游戏加载并通过校验")
	game.selected_mode = game.data.mode_index("campaign")
	check(game.audio.sounds.size() == 16 and game.audio.tracks.size() >= 13, "original and licensed audio assets loaded")
	check(game.audio.voices.size() == 16 and game.audio.music.size() == 2, "bounded audio pools")
	game.audio.play_sfx("click", -10, 10)
	var click_count: int = game.audio.played_events.get("click", 0)
	game.audio.play_sfx("click", -10, 10)
	check(game.audio.played_events.get("click", 0) == click_count, "audio event rate limiter")
	var old_volume: float = game.audio.volume.Music
	game.audio.set_volume(0, "Music", false)
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "zero volume mutes bus")
	game.audio.set_volume(old_volume, "Music", false)
	check(game.audio.current_track == "ambient", "menu music")
	for stream in game.audio.sounds.values(): check(stream.get_length() > 0, "SFX duration")
	for stream in game.audio.tracks.values():
		var looped: bool=stream.loop_mode==AudioStreamWAV.LOOP_FORWARD if stream is AudioStreamWAV else stream.loop
		check(looped and stream.get_length()>1,"music looping/duration")
	game.start_run()
	check(game.state == "story", "intro freezes combat")
	game.simulate(1.0)
	check(game.elapsed == 0, "no simulation during story")
	game.resume()
	check(game.state == "playing" and game.player.hp == 110, "start")
	check(game.player.dash(), "dash ready")
	check(not game.player.dash(), "dash cooldown")
	game.player.tick(0.1, game.ARENA, Vector2.ZERO)
	check(game.player.position != game.ARENA.get_center(), "dash moves on last facing")
	game.player.invulnerable = 0
	game.combat.hurt_player(game, 10)
	var hp: float = game.player.hp
	game.combat.hurt_player(game, 10)
	check(game.player.hp == hp, "damage invulnerability")
	game.clear_combat()
	check(game.combat.swept_circle_time(Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 2) == 0, "sweep starts inside")
	check(game.combat.swept_circle_time(Vector2.ZERO, Vector2.ZERO, Vector2(10, 0), 2) < 0, "zero segment no hit")
	check(game.combat.swept_circle_time(Vector2.ZERO, Vector2(10, 0), Vector2(5, 2), 2) == 0.5, "tangent sweep")
	var far_enemy = game.spawn_enemy("crawler", false, Vector2(580, 400))
	var near_enemy = game.spawn_enemy("crawler", false, Vector2(470, 400))
	game.grid.rebuild(game.enemies)
	game.combat.add_projectile(Vector2(400, 400), Vector2(10000, 0), 99, true)
	game.combat.tick(0.03, game)
	check(near_enemy.dead and not far_enemy.dead, "earliest hit independent of insertion order")
	game.clear_combat()
	game.kills = 0
	game.player.position = Vector2(300, 400)
	var enemy = game.spawn_enemy("crawler", false, Vector2(500, 400))
	game.grid.rebuild(game.enemies)
	game.combat.add_projectile(Vector2(400, 400), Vector2(10000, 0), 99, true)
	game.combat.tick(0.03, game)
	check(enemy.dead and game.kills == 1, "swept collision does not tunnel")
	check(game.gems.size() == 1, "death drops XP")
	enemy.take_damage(100)
	check(game.kills == 1, "death emitted once")
	game.gems[0].p = game.player.position
	game.simulate(0.01)
	check(game.player.xp == 1 and game.gems.is_empty(), "pickup value")
	game.player.xp = game.player.xp_needed() + 2
	game.level_up()
	check(game.state == "upgrade" and game.player.xp == 2, "XP overflow retained")
	var offer_ids: Array = game.upgrades.offers.map(func(item): return item.id)
	check(offer_ids.size() == 3 and offer_ids[0] != offer_ids[1] and offer_ids[1] != offer_ids[2], "unique offers")
	game.choose_upgrade(0)
	check(game.state == "playing", "upgrade resume")
	game.player.shots = 5
	game.upgrades.roll(game.data.upgrades, game.player, game.rng)
	check(not game.upgrades.offers.any(func(item): return item.id == "shots"), "capped upgrade excluded")
	game.clear_combat()
	var runner = game.spawn_enemy("runner", false, game.player.position + Vector2(180, 0))
	runner.attack_timer = 0
	runner.tick(0.01, game)
	check(runner.phase == "windup" and runner.warning_line, "charge telegraph")
	runner.tick(0.71, game)
	check(runner.phase == "charge" and not runner.warning_line, "charge after telegraph")
	game.clear_combat()
	var caster = game.spawn_enemy("caster", false, game.player.position + Vector2(230, 0))
	caster.attack_timer = 0
	caster.tick(0.01, game)
	check(game.combat.projectiles.is_empty(), "caster does not shoot before windup")
	caster.tick(0.81, game)
	check(game.combat.projectiles.size() == 1 and not game.combat.projectiles[0].friendly, "ranged shot")
	game.clear_combat()
	var brute = game.spawn_enemy("brute", false, game.player.position + Vector2(60, 0))
	brute.attack_timer = 0
	game.player.invulnerable = 100
	brute.tick(0.01, game)
	check(brute.phase == "windup" and brute.warning_radius == 90, "heavy slam telegraph")
	brute.tick(0.91, game)
	check(brute.phase == "approach" and not game.effects.rings.is_empty(), "heavy slam resolves")
	game.clear_combat()
	var boss = game.spawn_enemy("boss", false, Vector2(900, 500))
	boss.hp = boss.max_hp * 0.4
	boss.pattern = 1
	boss.attack_timer = 0
	boss.tick(0.01, game)
	# v0.4.0：Boss 改为分阶段，阶段切换会给一次可读停顿，然后才进入新招式。
	check(boss.stage == 2 and boss.phase == "approach", "boss switches to stage 2 without instant damage")
	check(game.combat.projectiles.is_empty(), "stage change pause produces no unavoidable hit")
	# 阶段内的招式顺序由 stage 决定（2 阶段是 砸圈→环射→召唤），这里直接验证环射那一招。
	boss.pattern = 1
	boss.attack_timer = 0
	boss.tick(1.1, game)
	boss.tick(1.1, game)
	check(boss.enraged and boss.stage == 2 and game.combat.projectiles.size() == 12, "stage 2 enraged radial pattern")
	game.clear_combat()
	var victim = game.spawn_enemy("crawler", false, game.player.position + Vector2(50, 0))
	check(game.use_skill() and victim.dead, "active nova damage")
	check(not game.use_skill(), "skill cooldown")
	# 空间哈希结果与暴力距离判断对照；固定 RNG 保证重复。
	game.clear_combat()
	game.rng.seed = 77
	for i in range(50):
		game.spawn_enemy("crawler", false, Vector2(game.rng.randf_range(80, 1200), game.rng.randf_range(160, 700)))
	game.grid.rebuild(game.enemies)
	for i in range(60):
		var p := Vector2(game.rng.randf_range(0, 1280), game.rng.randf_range(0, 800))
		var radius: float = game.rng.randf_range(1, 300)
		var expected: Array = game.enemies.filter(func(actor): return p.distance_squared_to(actor.position) <= radius * radius)
		var actual: Array = game.grid.query_circle(p, radius)
		check(actual.size() == expected.size() and expected.all(func(actor): return actor in actual), "grid matches oracle")
	for i in range(50):
		check(game.spawner.position_for(game, 16).distance_to(game.player.position) >= 230, "safe spawn")
	game.clear_combat()
	game.director.elapsed = 60
	game.director.kills = 23
	game.director.tick(0)
	check(not game.director.boss_active, "boss requires both time and kills")
	game.director.kills = 24
	game.director.tick(0)
	check(game.director.boss_active and game.enemies.any(func(actor): return actor.kind == "boss"), "boss objective trigger")
	var guardian = game.enemies.filter(func(actor): return actor.kind == "boss")[0]
	guardian.take_damage(99999)
	check(game.state == "intermission", "act completion")
	var carried_damage: float = game.player.damage
	game.choose_story("seek")
	check(game.director.index == 1 and game.state == "story" and game.player.damage == carried_damage + 8, "act carryover and story reward")
	game.begin_stage(2)
	game.resume()
	game.spawn_boss()
	game.enemies[0].take_damage(99999)
	check(game.state == "won", "campaign win")
	game.start_run()
	game.resume()
	game.player.invulnerable = 0
	game.player.take_damage(99999)
	check(game.state == "lost", "loss")
	game.start_run()
	check(game.player.shots == 1 and game.player.damage == 18 and game.choices.is_empty(), "restart clears build")
	# 240 秒压力模拟：测试存活保护不用于平衡结论。
	game.resume()
	game.rng.seed = 42
	for i in range(14400):
		if game.state == "relic": game.decline_relic()
		if game.state == "upgrade": game.choose_upgrade(0)
		if game.state == "intermission": game.choose_story("seek")
		if game.state == "story": game.resume()
		if game.state in ["won", "lost"]:
			game.start_run()
			game.resume()
		game.player.invulnerable = 100
		game.simulate(1.0 / 60)
	check(game.elapsed > 0, "240s continuous multi-act simulation")
	# 长夜纪事的战斗HUD与目标行（不影响旧战役断言）
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run()
	game.ui.skip_transition()
	game.resume()
	game.ui.refresh()
	check(game.state == "playing" and game.ui.hud.visible, "chronicle battle HUD visible")
	check(game.objective_line().length() > 6 and not game.ui.hud.objective_label.text.is_empty() and game.ui.hud.objective_label.tooltip_text == game.objective_line(), "HUD objective follows the chapter")
	check(game.ui.hud.get_index() > game.ui.vignette.get_index(), "HUD stays above the danger edge")
	check(game.enemies.size() <= 64 and game.gems.size() <= 180 and game.combat.projectiles.size() <= 240, "bounded containers")
	print(("PASS" if failures == 0 else "FAIL") + ": %d checks; combat, FSM attacks, swept collision, spatial oracle, safe spawn, progression, campaign, restart, soak" % checks)
	if failures == 0 and "--capture" in OS.get_cmdline_user_args():
		await capture()
	# 与游戏退出路径一致：先停音频再释放场景，避免 Ogg 播放资源在退出时残留。
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)

func capture() -> void:
	game.start_run()
	game.resume()
	game.begin_stage(1)
	game.resume()
	game.director.elapsed = 40
	game.player.level = 7
	game.player.damage = 30
	game.kills = 70
	game.spawn_enemy("crawler", false, Vector2(390, 270))
	game.spawn_enemy("crawler", false, Vector2(510, 570))
	var runner = game.spawn_enemy("runner", false, Vector2(340, 400))
	runner.attack_timer = 0
	runner.tick(0.01, game)
	var brute = game.spawn_enemy("brute", false, Vector2(700, 480))
	brute.attack_timer = 0
	brute.tick(0.01, game)
	var caster = game.spawn_enemy("caster", false, Vector2(900, 320))
	caster.attack_timer = 0
	caster.tick(0.01, game)
	game.spawn_enemy("boss", false, Vector2(1030, 540))
	for i in range(12): game.gems.append({"p": Vector2(220 + i * 60, 630), "value": 1})
	game.combat.enemy_shot(game, Vector2(820, 300), Vector2.LEFT, 180, 12)
	game.effects.ring(Vector2(640, 420), 160, Color("ffcf86"))
	game.effects.burst(Vector2(640, 420), Color("ffcf86"), 20)
	game.effects.tick(0.1)
	game.ui.refresh()
	game.view.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/campaign-preview.png")
	game.begin_stage(0)
	game.ui.refresh()
	game.view.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/story-preview.png")
	game.show_menu()
	game.ui.refresh()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/menu-preview.png")
	game.show_settings()
	game.ui.refresh()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/settings-preview.png")
