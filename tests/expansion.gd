extends SceneTree
var game
var checks := 0
var failures := 0
const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("expansion"):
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
	game.achievements.persist = false
	var achievements = load("res://scripts/systems/achievement_system.gd").new(game.data.achievements, "user://test-achievements-not-written.cfg")
	achievements.persist = false
	check(achievements.record("enemy_killed", {"difficulty":"story", "mode":"campaign"}) == ["first_blood"], "first kill achievement unlocks once")
	check(achievements.count("hundred_kills") == 1, "cumulative kill progress")
	check(achievements.record("run_won", {"difficulty":"story", "mode":"campaign"}) == ["campaign_victor"], "campaign achievement filters difficulty")
	check(achievements.count("normal_victor") == 0 and achievements.count("nightmare_victor") == 0, "higher difficulty achievements stay locked")
	check(achievements.record("run_won", {"difficulty":"normal", "mode":"campaign"}).has("normal_victor"), "normal achievement")
	check(achievements.record("run_won", {"difficulty":"nightmare", "mode":"campaign"}).has("nightmare_victor"), "nightmare achievement")
	check(achievements.record("run_won", {"difficulty":"nightmare", "mode":"endless"}).is_empty(), "endless cannot duplicate campaign achievements")
	game.simulate(2)
	check(game.state == "menu" and game.elapsed == 0, "home simulation frozen")
	game.selected_mode = game.data.mode_index("campaign")
	game.select_character(1)
	game.launch_run()
	check(game.state=="briefing" and game.ui.briefing_open(),"launch shows illustrated quickstart before prologue")
	game.ui.briefing_layer.close()
	check(game.state == "story" and "yin:intro" in game.archive.memories, "character prologue automatically follows launch")
	game.resume()
	check(game.state == "playing", "story continues to combat")
	for index in range(3):
		game.selected_character = index
		game.selected_mode = game.data.mode_index("campaign")
		game.start_run()
		check(game.player.character_id == game.data.characters[index].id and game.player.hp == game.data.characters[index].hp, "character stats")
	game.selected_character = 1
	game.selected_mode = game.data.mode_index("campaign")
	game.start_run()
	game.resume()
	game.use_skill()
	check(game.combat.projectiles.size() == 7 and game.combat.projectiles.all(func(b): return b.remaining == 5), "Yin piercing active volley")
	check(game.player.pierce == 1 and game.player.crit_chance == 0.15, "marksman signature")
	game.selected_character = 2
	game.selected_mode = game.data.mode_index("campaign")
	game.start_run()
	game.resume()
	game.use_skill()
	check(game.player.shield_charges == 1, "Suo active protective wave")
	game.selected_character = 0
	game.selected_mode = game.data.mode_index("campaign")
	game.start_run()
	game.resume()
	check(game.player.dash_burst, "Lan dash fire")
	game.player.apply_upgrade("split")
	check("split" in game.player.unlocked_patterns, "split pattern unlock")
	game.combat.add_projectile(Vector2(400, 400), Vector2(560, 0), 10, true, 0, false, {"pattern":"split"})
	game.combat.tick(0.46, game)
	check(game.combat.projectiles.size() == 3, "split shot creates two child projectiles")
	check(game.combat.projectiles[1].damage == 5.5 and game.combat.projectiles[2].damage == 5.5, "split damage coefficient")
	check(game.combat.projectiles[1].pattern == "straight" and game.combat.projectiles[2].pattern == "straight", "children cannot split again")
	game.combat.projectiles.clear()
	# 穿透的排序、总命中数量与跨帧去重。
	game.clear_combat()
	var far = game.spawn_enemy("crawler", false, Vector2(650, 400))
	var mid = game.spawn_enemy("crawler", false, Vector2(550, 400))
	var near = game.spawn_enemy("crawler", false, Vector2(450, 400))
	game.grid.rebuild(game.enemies)
	game.combat.add_projectile(Vector2(380, 400), Vector2(10000, 0), 11, true, 1, true)
	game.combat.tick(0.03, game)
	check(near.hp == near.max_hp - 11 and mid.hp == mid.max_hp - 11 and far.hp == far.max_hp, "piercing first two ordered hits")
	check(near.slow_time > 0 and mid.slow_time > 0, "frost on hit")
	game.combat.add_projectile(near.position, Vector2(2, 0), 1, true, 3)
	game.combat.tick(0.01, game)
	var after: float = near.hp
	game.combat.tick(0.01, game)
	check(near.hp == after, "no duplicate hit while overlapping")
	var start: Vector2 = mid.position
	mid.move_to(start + Vector2(100, 0), 60, 1)
	check(is_equal_approx(mid.position.x - start.x, 30), "slow halves movement")
	game.clear_combat()
	game.player.invulnerable = 0
	game.player.armor = 8
	var hp: float = game.player.hp
	game.combat.hurt_player(game, 2)
	check(game.player.hp == hp - 1, "armor damage floor")
	game.player.invulnerable = 0
	game.inventory.acquire("aegis", game.player)
	hp = game.player.hp
	game.combat.hurt_player(game, 50)
	check(game.player.hp == hp and game.player.shield_charges == 0, "shield absorbs one hit")
	game.inventory.tick(12.1, game)
	check(game.player.shield_charges == 1, "aegis recharges")
	game.player.hp = game.player.max_hp
	check(not game.inventory.use_supply("heal", game) and game.inventory.supplies.heal == 1, "full HP does not waste potion")
	game.player.hp -= 50
	check(game.inventory.use_supply("heal", game) and game.inventory.supplies.heal == 0, "potion used once")
	check(not game.inventory.use_supply("heal", game), "empty supply blocked")
	game.combat.add_projectile(Vector2(600, 400), Vector2.ZERO, 3, false)
	game.combat.add_projectile(Vector2(600, 400), Vector2.ZERO, 3, true)
	check(game.inventory.use_supply("bomb", game) and game.combat.projectiles.size() == 1 and game.combat.projectiles[0].friendly, "bomb clears only enemy shots")
	game.state = "paused"
	check(not game.inventory.use_supply("barrier", game), "supplies frozen in pause")
	game.resume()
	game.inventory.acquire("prism", game.player)
	var damage: float = game.player.damage
	check(not game.inventory.acquire("prism", game.player) and game.player.damage == damage, "relic no double apply")
	game.player.pierce = 4
	game.player.dash_interval = 1
	var eligible: Array = game.inventory.roll(game.data.relics, game.rng, game.player)
	check(not eligible.any(func(item): return item.id in ["prism", "dashfire"]), "capped relic effects filtered")
	var offers: Array = game.inventory.roll(game.data.relics, game.rng)
	check(offers.size() == 3 and not offers.any(func(item): return item.id in game.inventory.relics), "relic offers exclude owned")
	game.show_relics()
	var before: float = game.elapsed
	game.simulate(5)
	check(game.elapsed == before and game.state == "relic", "relic screen freezes simulation")
	var count: int = game.inventory.relics.size()
	game.choose_relic("not-an-offer")
	check(game.inventory.relics.size() == count, "invalid relic choice rejected")
	game.choose_relic(game.inventory.offers[0].id)
	check(game.state == "playing" and game.inventory.relics.size() == count + 1, "relic selection resumes")
	game.inventory.gold = 40
	game.show_shop()
	game.buy_supply("heal")
	check(game.inventory.gold == 28 and game.inventory.supplies.heal == 1, "shop cost and item")
	game.buy_supply("heal")
	check(game.inventory.gold == 28, "per-act purchase cap")
	game.resume()
	# 4种新增敌人完整蓄力→结算，不只检查类型常量。
	game.clear_combat()
	var archer = game.spawn_enemy("archer", false, game.player.position + Vector2(230, 0))
	archer.attack_timer = 0
	archer.tick(0.01, game)
	check(archer.warning_line and game.combat.projectiles.is_empty(), "fan telegraph")
	archer.tick(0.81, game)
	check(game.combat.projectiles.size() == 5, "fan releases 5 shots")
	game.clear_combat()
	var summoner = game.spawn_enemy("summoner", false, Vector2(900, 600))
	summoner.attack_timer = 0
	summoner.tick(0.01, game)
	check(summoner.phase == "windup" and game.enemies.size() == 1, "summon telegraph")
	summoner.tick(1.31, game)
	check(game.enemies.size() == 4, "summons 3 minions")
	check(game.enemies.filter(func(e): return e.kind == "crawler").all(func(e): return e.position.distance_to(game.player.position) >= 230), "summons use safe edges")
	game.clear_combat()
	var bomber = game.spawn_enemy("bomber", false, game.player.position + Vector2(70, 0))
	bomber.tick(0.01, game)
	var locked: Vector2 = bomber.warning_position
	game.player.position += Vector2(230, 0)
	bomber.tick(0.5, game)
	check(bomber.warning_position == locked and bomber.position == locked, "bomb locks center")
	bomber.tick(0.61, game)
	check(bomber.dead, "bomber self-destructs")
	game.clear_combat()
	game.player.position = Vector2(700, 400)
	game.player.invulnerable = 0
	game.player.shield_charges = 0
	var sentinel = game.spawn_enemy("sentinel", false, Vector2(400, 400))
	sentinel.attack_timer = 0
	sentinel.tick(0.01, game)
	hp = game.player.hp
	sentinel.tick(0.5, game)
	check(game.player.hp == hp, "beam cannot hurt before windup")
	sentinel.tick(0.76, game)
	check(game.player.hp < hp and sentinel.beam_flash > 0, "beam resolves once")
	game.clear_combat()
	game.director.difficulty = "nightmare"
	game.encounters.timer = 0
	game.player.position = Vector2(640, 400)
	game.encounters.tick(0.01, game)
	var hazard_p: Vector2 = game.encounters.hazards[0].p
	game.player.position += Vector2(200, 0)
	hp = game.player.hp
	game.player.invulnerable = 0
	game.encounters.tick(1.41, game)
	check(game.encounters.hazards.is_empty() and game.player.hp == hp and hazard_p != game.player.position, "nightmare hazard locks and is dodgeable")
	game.selected_mode = game.data.mode_index("hunt")
	game.start_run()
	check(game.director.current().duration == 30 and game.director.current().kills == 12, "hunt objectives")
	game.selected_mode = game.data.mode_index("endless")
	game.start_run()
	game.begin_stage(2)
	game.resume()
	game.stage_cleared()
	check(game.director.cycle == 1 and game.director.index == 0 and game.state == "story", "endless loops third act")
	# 最后一幕Boss被弹丸/范围技能击败时，会清空弹丸与敌人数组，必须立即停止结算。
	game.begin_stage(2)
	game.resume()
	game.clear_combat()
	var loop_boss = game.spawn_enemy("boss", false, Vector2(700, 400))
	game.grid.rebuild(game.enemies)
	game.combat.add_projectile(Vector2(600, 400), Vector2(10000, 0), 99999, true, 2)
	game.combat.tick(0.02, game)
	check(game.director.cycle == 2 and game.state == "story" and game.combat.projectiles.is_empty(), "endless boss projectile transition safe")
	game.begin_stage(2)
	game.resume()
	game.spawn_enemy("boss", false, game.player.position + Vector2(10, 0))
	game.spawn_enemy("crawler", false, game.player.position + Vector2(15, 0))
	game.combat.explode(game, game.player.position, 200, 99999, true)
	check(game.director.cycle == 3 and game.director.kills == 0, "AoE stops after stage transition")
	check(game.director.hp_scale() > game.director.MODES[game.director.difficulty].hp and game.director.damage_scale() > game.director.MODES[game.director.difficulty].damage, "endless scales next cycle")
	game.selected_mode = game.data.mode_index("campaign")
	game.start_run()
	check(game.director.cycle == 0 and game.inventory.relics.is_empty() and game.inventory.gold == 0, "restart resets run-only state")
	# 制导与弹型分别验证，使用注入鼠标坐标，不依赖桌面位置。
	game.resume()
	game.clear_combat()
	game.aim_override = Vector2(640, 650)
	game.director.difficulty = "normal"
	game.combat.add_projectile(Vector2(640, 400), Vector2(560, 0), 1, true, 0, false, {"guidance":"mouse"})
	game.combat.tick(0.1, game)
	var guided: Dictionary = game.combat.projectiles[0]
	check(guided.v.y > 0 and is_equal_approx(guided.v.length(), 560), "mouse guidance turns and preserves speed")
	game.aim_override = Vector2(640, 200)
	var prior_angle: float = guided.v.angle()
	game.combat.tick(0.1, game)
	check(guided.v.angle() < prior_angle, "in-flight missile follows moved mouse")
	game.combat.projectiles.clear()
	game.director.difficulty = "story"
	var seek_target = game.spawn_enemy("crawler", false, Vector2(700, 600))
	game.combat.add_projectile(Vector2(640, 400), Vector2(560, 0), 1, true, 0, false, {"guidance":"enemy"})
	game.combat.tick(0.1, game)
	check(game.combat.projectiles[0].target_id == seek_target.get_instance_id() and game.combat.projectiles[0].v.y > 0, "simple acquires enemy")
	game.combat.projectiles.clear()
	game.combat.add_projectile(Vector2(640, 400), Vector2(200, 0), 1, true, 0, false, {"pattern":"wave"})
	game.combat.tick(0.1, game)
	check(not is_equal_approx(game.combat.projectiles[0].p.y, 400), "wave displacement")
	game.combat.projectiles.clear()
	game.player.position = Vector2(400, 400)
	game.combat.add_projectile(Vector2(800, 400), Vector2(300, 0), 1, true, 0, false, {"pattern":"return"})
	game.combat.tick(0.7, game)
	check(game.combat.projectiles[0].v.x < 0, "boomerang returns toward player after delay")
	game.combat.projectiles.clear()
	game.combat.add_projectile(Vector2(1225, 400), Vector2(300, 0), 1, true, 0, false, {"bounces":1})
	game.combat.tick(0.1, game)
	check(game.combat.projectiles[0].v.x < 0 and game.combat.projectiles[0].bounces == 0, "bounded wall reflection")
	# All coordinates, speeds and time steps are exactly representable.
	game.clear_combat_enemies()
	var bounds: Rect2 = game.ARENA.grow(-4.0)
	for edge in [
		{"p": Vector2(bounds.position.x, 400), "v": Vector2(-256, 0)},
		{"p": Vector2(bounds.end.x, 400), "v": Vector2(256, 0)},
		{"p": Vector2(640, bounds.position.y), "v": Vector2(0, -256)},
		{"p": Vector2(640, bounds.end.y), "v": Vector2(0, 256)},
		{"p": bounds.end, "v": Vector2(256, 256)}
	]:
		game.combat.projectiles.clear()
		game.combat.add_projectile(edge.p - edge.v * 0.125, edge.v, 1, true, 0, false, {"bounces": 2})
		game.combat.tick(0.125, game)
		var bounce: Dictionary = game.combat.projectiles[0]
		check(bounce.p == edge.p and bounce.v == -edge.v and bounce.bounces == 1, "exact wall/corner impact reflects once at " + str(edge.p))
		game.combat.tick(0.125, game)
		check(bounce.bounces == 1, "departure from wall does not consume another bounce")
	game.player.apply_upgrade("wave")
	game.player.apply_upgrade("return")
	game.upgrades.roll(game.data.upgrades, game.player, game.rng)
	check(not game.upgrades.offers.any(func(item): return item.id in ["wave", "return"]), "unlocked trajectory upgrades filtered")
	var banks: Array = []
	for difficulty in ["story", "normal", "nightmare"]:
		game.audio.set_difficulty(difficulty)
		var paths: Array = game.audio.sounds.values().map(func(stream): return stream.resource_path)
		check(paths.size() == 16 and game.audio.sounds.values().all(func(stream): return stream.get_length() > 0), "difficulty audio bank playable")
		banks.append(paths)
	check(not banks[0].any(func(path): return path in banks[1] or path in banks[2]) and not banks[1].any(func(path): return path in banks[2]), "three nonoverlapping sound libraries")
	game.director.difficulty = "nightmare"
	game.state = "playing"
	game.vision.refresh(game)
	check(game.vision.visible and game.vision.layer < game.ui.layer and game.vision.radius == 240, "inferno limited vision leaves HUD above mask")
	# 视野外预警方位提示：只标记正在预警的攻击，不透视普通敌人；画在暗幕之上、界面之下。
	game.clear_combat()
	game.player.position = Vector2(640, 400)
	var hint: Control = game.vision.hint
	game.vision.refresh(game)
	check(hint.visible and hint.marks.is_empty(), "edge hint waits for telegraphs")
	var off_archer = game.spawn_enemy("archer", false, game.player.position + Vector2(0, 300))
	off_archer.attack_timer = 0
	off_archer.tick(0.01, game)
	game.vision.refresh(game)
	check(off_archer.phase == "windup" and hint.marks.size() == 1, "off-vision telegraph shows one edge hint")
	check(absf(angle_difference(hint.marks[0].angle, PI / 2)) < 0.01, "edge hint keeps threat direction")
	check(is_equal_approx(hint.marks[0].point.distance_to(game.player.position), game.vision.radius - 18) and game.ARENA.has_point(hint.marks[0].point), "edge hint rides the vision ring inside the arena")
	var near_archer = game.spawn_enemy("archer", false, game.player.position + Vector2(120, 0))
	near_archer.attack_timer = 0
	near_archer.tick(0.01, game)
	game.spawn_enemy("crawler", false, game.player.position + Vector2(-330, 0))
	game.vision.refresh(game)
	check(near_archer.phase == "windup" and hint.marks.size() == 1, "lit telegraph and plain walkers stay unhinted")
	var Hint = load("res://scripts/systems/threat_hint.gd")
	game.clear_combat()
	for angle in [PI, PI + 0.09]:
		var twin = game.spawn_enemy("crawler", false, game.player.position + Vector2(300, 0).rotated(angle))
		twin.phase = "windup"
		twin.windup = 0.6
	game.vision.refresh(game)
	check(hint.marks.size() == 1, "one edge hint per direction")
	game.clear_combat()
	for angle in [0.0, 0.8, 1.6, 2.4, 3.14, 3.94, 4.7, 5.5]:
		var spread = game.spawn_enemy("crawler", false, game.player.position + Vector2(300, 0).rotated(angle))
		spread.phase = "windup"
		spread.windup = 0.6
	game.vision.refresh(game)
	check(hint.marks.size() == 6, "edge hints are capped")
	check(hint.marks.all(func(mark): return mark.point.distance_to(game.player.position) < game.vision.radius), "edge hints never point past the ring")
	game.effects.reduced_motion = true
	game.vision.refresh(game)
	var steady: float = Hint.pulse_scale(game.elapsed, hint.reduced_motion)
	check(hint.marks.size() == 6 and steady == 1.0 and Hint.pulse_scale(game.elapsed + 0.4, true) == steady, "reduced particles keep edge hints steady")
	check(Hint.pulse_scale(0.0, false) != Hint.pulse_scale(0.3, false), "edge hints pulse only when particles are allowed")
	game.effects.reduced_motion = false
	game.state = "paused"
	game.vision.refresh(game)
	check(not hint.visible and hint.marks.is_empty(), "edge hints freeze with combat")
	game.state = "playing"
	game.director.difficulty = "normal"
	game.vision.refresh(game)
	check(not hint.visible and hint.marks.is_empty(), "edge hints stay nightmare-only")
	game.director.difficulty = "nightmare"
	game.vision.refresh(game)
	check(hint.visible and hint.marks.size() == 6, "edge hints return with nightmare combat")
	game.director.difficulty = "story"
	game.vision.refresh(game)
	check(not game.vision.visible, "simple has full vision")
	# 低生命紧张反馈：阈值、层级、减少粒子与冻结状态；只加光，不遮挡预警与HUD。
	var Vignette = load("res://scripts/ui/low_health_vignette.gd")
	game.director.difficulty = "normal"
	game.state = "playing"
	game.player.dead = false
	game.player.hp = game.player.max_hp
	game.ui.refresh()
	check(not game.ui.vignette.visible and game.ui.vignette.level == 0.0, "healthy player has no danger edge")
	check(game.ui.vignette.get_index() < game.ui.hud.get_index() and game.ui.vignette.get_index() < game.ui.panel.get_index(), "danger edge stays under HUD and panels")
	check(game.ui.vignette.mouse_filter == Control.MOUSE_FILTER_IGNORE, "danger edge ignores mouse")
	game.player.hp = game.player.max_hp * 0.2
	game.ui.refresh()
	var vignette_material: ShaderMaterial = game.ui.vignette.material
	check(game.ui.vignette.visible and game.ui.vignette.level > 0.5 and game.ui.vignette.level <= 1.0, "low health raises the danger edge")
	check(is_equal_approx(vignette_material.get_shader_parameter("intensity"), game.ui.vignette.level), "shader intensity follows health")
	check("blend_add" in vignette_material.shader.code, "danger edge only adds light instead of covering")
	game.effects.reduced_motion = true
	game.ui.refresh()
	check(vignette_material.get_shader_parameter("pulse") == 1.0, "reduced particles keep the edge steady")
	game.effects.reduced_motion = false
	game.ui.refresh()
	var breathing: float = vignette_material.get_shader_parameter("pulse")
	check(breathing >= 0.67 and breathing <= 1.01, "danger edge pulse stays inside its band")
	check(Vignette.pulse_for(0.0, false) != Vignette.pulse_for(0.3, false) and Vignette.pulse_for(0.0, true) == Vignette.pulse_for(0.3, true), "pulse is optional")
	check(Vignette.level_for(0.35, 1.0) == 0.0 and Vignette.level_for(0.1, 1.0) == 1.0 and Vignette.level_for(0.2, 1.0) > 0.5, "danger edge ramps between thresholds")
	check(Vignette.level_for(10, 0) == 0.0, "invalid health is ignored")
	game.player.hp = game.player.max_hp * 0.1
	game.state = "paused"
	game.ui.refresh()
	check(not game.ui.vignette.visible, "danger edge hides while combat is frozen")
	game.state = "playing"
	game.player.dead = true
	game.ui.refresh()
	check(not game.ui.vignette.visible, "fallen player has no danger edge")
	game.player.dead = false
	game.player.hp = game.player.max_hp * 0.1
	game.ui.refresh()
	check(game.ui.vignette.visible, "danger edge returns in combat")
	game.player.hp = game.player.max_hp
	game.ui.refresh()
	check(not game.ui.vignette.visible and game.ui.vignette.level == 0.0, "healing clears the danger edge")
	# 保存只写专用测试路径，不污染玩家故事记录。
	var Archive = load("res://scripts/systems/story_archive.gd")
	var test_path := "user://story-expansion-test.cfg"
	DirAccess.remove_absolute(test_path)
	var archive = Archive.new(test_path)
	archive.remember("lan:gate")
	archive.remember("lan:gate")
	archive.record(true, 3)
	var restored = Archive.new(test_path)
	check(restored.memories.size() == 1 and restored.victories == 1 and restored.best_cycle == 3, "story persistence roundtrip and deduplication")
	DirAccess.remove_absolute(test_path)
	# 全模式组合压力检查，自动处理宝箱与升级，覆盖新内容生命周期。
	for mode in range(game.data.modes.size()):
		game.selected_mode = mode
		game.selected_character = mode % game.data.characters.size()
		game.start_run("nightmare")
		game.rng.seed = 567 + mode
		for i in range(6000):
			if game.state == "relic": game.decline_relic()
			if game.state == "upgrade": game.choose_upgrade(0)
			if game.state == "intermission": game.choose_story("seek")
			if game.state == "choice":
				var choices_now: Array = game.story.options_for(game.story.current)
				if not choices_now.is_empty(): game.choose_story_option(str(choices_now[0].id))
			if game.state == "story":
				game.ui.skip_transition()
				game.ui.skip_dialogue()
				game.resume()
			if game.state == "intermission":
				game.ui.skip_transition()
				game.ui.skip_dialogue()
			if game.state in ["won", "lost"]: break
			game.player.invulnerable = 100
			game.simulate(1.0 / 30)
		check(game.enemies.size() <= 64 and game.inventory.pickups.size() <= 24 and game.combat.projectiles.size() <= 240, "expanded mode bounded simulation")
		check(game.story.ledger().size() <= game.story.meta.flags.size(), "chronicle flags stay bounded")
		check(game.archive.memories.size() <= 96 and game.archive.echoes.size() <= 24, "archive containers are bounded")
	print(("PASS" if failures == 0 else "FAIL") + ": %d expansion checks" % checks)
	if failures == 0 and "--capture" in OS.get_cmdline_user_args(): await capture()
	# 与游戏退出路径一致：先停音频再释放场景，避免 Ogg 播放资源在退出时残留。
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)

func snapshot(path: String) -> void:
	game.ui.refresh()
	game.vision.refresh(game)
	game.view.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func capture() -> void:
	game.show_menu()
	await snapshot("res://docs/home-v0.2.png")
	game.launch_run()
	await snapshot("res://docs/dialogue-v0.2.png")
	game.selected_mode = 0
	game.start_run("nightmare")
	game.resume()
	game.player.invulnerable = 100
	var archer = game.spawn_enemy("archer", false, Vector2(340, 360))
	archer.attack_timer = 0
	archer.tick(0.01, game)
	var sentinel = game.spawn_enemy("sentinel", false, Vector2(950, 350))
	sentinel.attack_timer = 0
	sentinel.tick(0.01, game)
	var bomber = game.spawn_enemy("bomber", false, Vector2(700, 440))
	bomber.tick(0.01, game)
	game.spawn_enemy("summoner", false, Vector2(960, 600))
	game.inventory.acquire("orbit", game.player)
	game.inventory.pickups.append({"kind":"chest", "p":Vector2(430, 560)})
	game.encounters.timer = 0
	game.encounters.tick(0.01, game)
	await snapshot("res://docs/combat-v0.2.png")
	game.show_relics()
	await snapshot("res://docs/relics-v0.2.png")
	# v0.2.1：炼狱视野外预警方位提示与低生命边缘反馈，同一战场取两张对照图。
	game.selected_mode = 0
	game.start_run("nightmare")
	game.resume()
	game.clear_combat()
	game.player.position = Vector2(640, 400)
	game.player.invulnerable = 100
	game.player.hp = game.player.max_hp
	var far_archer = game.spawn_enemy("archer", false, Vector2(640, 706))
	far_archer.phase = "windup"
	far_archer.windup = 0.45
	far_archer.aim = Vector2.UP
	far_archer.warning_line = true
	far_archer.warning_radius = 300
	var far_brute = game.spawn_enemy("brute", false, Vector2(1082, 240))
	far_brute.phase = "windup"
	far_brute.windup = 0.5
	far_brute.warning_position = far_brute.position
	far_brute.warning_radius = 90
	var near_archer = game.spawn_enemy("archer", false, Vector2(770, 400))
	near_archer.phase = "windup"
	near_archer.windup = 0.6
	near_archer.aim = Vector2.LEFT
	near_archer.warning_line = true
	near_archer.warning_radius = 300
	game.spawn_enemy("crawler", false, Vector2(548, 322))
	game.elapsed = 0.3
	await snapshot("res://docs/threat-hint-v0.2.1.png")
	game.player.hp = game.player.max_hp * 0.18
	game.elapsed = 0.65
	await snapshot("res://docs/low-health-v0.2.1.png")
