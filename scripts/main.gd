@tool
extends Node2D
## 主协调器：生命周期、状态流转、系统连接。不实现具体敌人攻击或绘图。
const ARENA := Rect2(48, 126, 1184, 604)
const Data = preload("res://scripts/systems/game_data.gd")
const Player = preload("res://scripts/actors/player.gd")
const Combat = preload("res://scripts/systems/combat_system.gd")
const Director = preload("res://scripts/systems/stage_director.gd")
const Upgrades = preload("res://scripts/systems/upgrade_system.gd")
const Effects = preload("res://scripts/systems/effects_system.gd")
const View = preload("res://scripts/systems/arena_view.gd")
const Audio = preload("res://scripts/systems/audio_system.gd")
const UI = preload("res://scripts/ui/game_ui.gd")
const Grid = preload("res://scripts/systems/spatial_grid.gd")
const Spawner = preload("res://scripts/systems/spawn_director.gd")
const Inventory = preload("res://scripts/systems/run_inventory.gd")
const Archive = preload("res://scripts/systems/story_archive.gd")
const Achievements = preload("res://scripts/systems/achievement_system.gd")
const Encounters = preload("res://scripts/systems/encounter_system.gd")
const Vision = preload("res://scripts/systems/vision_system.gd")
const ENEMY_SCRIPTS := {
	"crawler": preload("res://scripts/actors/enemies/chaser.gd"),
	"runner": preload("res://scripts/actors/enemies/charger.gd"),
	"brute": preload("res://scripts/actors/enemies/brute.gd"),
	"caster": preload("res://scripts/actors/enemies/caster.gd"),
	"archer": preload("res://scripts/actors/enemies/archer.gd"),
	"bomber": preload("res://scripts/actors/enemies/bomber.gd"),
	"summoner": preload("res://scripts/actors/enemies/summoner.gd"),
	"sentinel": preload("res://scripts/actors/enemies/sentinel.gd"),
	"boss": preload("res://scripts/actors/enemies/boss.gd")
}
var version := "v0.2.0 · 长夜与归人"
var inventory: RefCounted
var archive: RefCounted
var achievements: RefCounted
var encounters: RefCounted
var selected_character := 0
var selected_mode := 0
var selected_difficulty := "story"
var vision: CanvasLayer
var aim_override := Vector2.INF
var shop_stock: Dictionary = {}
var rng := RandomNumberGenerator.new()
var data: RefCounted
var player: Node2D
var enemies: Array = []
var gems: Array[Dictionary] = []
var textures: Dictionary = {}
var combat: RefCounted
var director: RefCounted
var upgrades: RefCounted
var grid: RefCounted
var spawner: RefCounted
var effects: Node2D
var view: Node2D
var actors: Node2D
var ui: CanvasLayer
var audio: Node
var state := "menu"
var kills := 0
var elapsed := 0.0
var choices: Array[String] = []
var next_stage := 0
var gem_timer := 0.0

func _ready() -> void:
	if Engine.is_editor_hint():
		queue_redraw()
		return
	get_tree().auto_accept_quit = false
	rng.randomize()
	data = Data.new()
	inventory = Inventory.new()
	archive = Archive.new()
	achievements = Achievements.new(data.achievements)
	achievements.unlocked.connect(on_achievement_unlocked)
	encounters = Encounters.new()
	combat = Combat.new()
	director = Director.new()
	director.setup(data.stages)
	director.boss_requested.connect(spawn_boss)
	director.elite_requested.connect(spawn_elite)
	upgrades = Upgrades.new()
	grid = Grid.new()
	spawner = Spawner.new()
	for key in ["player", "crawler", "runner", "brute", "caster", "boss", "gem", "bullet", "floor", "player_yin", "player_suo", "archer", "bomber", "summoner", "sentinel", "home", "chest", "item_heal", "item_barrier", "item_bomb"]:
		var path := "res://assets/generated/%s.png" % key
		if ResourceLoader.exists(path): textures[key] = load(path)
	setup_inputs()
	view = View.new()
	view.world = self
	add_child(view)
	actors = Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	effects = Effects.new()
	add_child(effects)
	audio = Audio.new()
	add_child(audio)
	audio.setup()
	vision = Vision.new()
	add_child(vision)
	ui = UI.new()
	ui.layer = 2
	ui.setup(self)
	add_child(ui)
	create_player()
	show_menu()
	show_update_notice()

func setup_inputs() -> void:
	var mapping := {"move_left":[KEY_A, KEY_LEFT], "move_right":[KEY_D, KEY_RIGHT], "move_up":[KEY_W, KEY_UP], "move_down":[KEY_S, KEY_DOWN], "dash":[KEY_SPACE], "skill":[KEY_E], "pause":[KEY_ESCAPE], "heal":[KEY_Q], "barrier":[KEY_R], "bomb":[KEY_F], "build":[KEY_TAB], "pattern":[KEY_C]}
	for action in mapping:
		if not InputMap.has_action(action): InputMap.add_action(action)
		for code in mapping[action]:
			var event := InputEventKey.new()
			event.physical_keycode = code
			if not InputMap.action_has_event(action, event): InputMap.action_add_event(action, event)

func create_player() -> void:
	if is_instance_valid(player):
		actors.remove_child(player)
		player.queue_free()
	player = Player.new()
	var profile: Dictionary = data.characters[selected_character]
	player.setup(textures.get("player"), profile)
	player.apply_character(profile, textures.get("player_" + str(profile.id), textures.get("player")))
	player.position = ARENA.get_center()
	player.died.connect(on_player_died)
	actors.add_child(player)

func clear_combat() -> void:
	for enemy in enemies:
		actors.remove_child(enemy)
		enemy.queue_free()
	enemies.clear()
	gems.clear()
	combat.projectiles.clear()
	if inventory: inventory.reset_stage()
	if encounters: encounters.reset()
	grid.rebuild(enemies)
	effects.clear()

func show_menu() -> void:
	state = "menu"
	audio.set_difficulty(selected_difficulty)
	audio.play_music("ambient")
	clear_combat()
	actors.hide()
	ui.display("长夜与归人", "选择后直接启程，人物故事随关卡推进。\n简单追踪敌人 / 复杂鼠标制导 / 炼狱窄视野")
	ui.hero_layout()
	ui.selector("守夜人", data.characters.map(func(item): return item.name), selected_character, select_character)
	ui.selector("玩法", data.modes.map(func(item): return item.name), selected_mode, select_mode)
	var modes := ["story", "normal", "nightmare"]
	ui.selector("难度", modes.map(func(id): return director.MODES[id].name), modes.find(selected_difficulty), select_difficulty)
	ui.button("点亮灯塔 · 开始游戏", launch_run)
	ui.button("设置与手记", show_settings)

func show_update_notice() -> void:
	var config := ConfigFile.new()
	config.load("user://updates.cfg")
	if config.get_value("updates", "last_seen", "") == data.release_notes.version: return
	ui.display(data.release_notes.title, data.release_notes.summary)
	for change in data.release_notes.changes:
		ui.label("• " + str(change))
	ui.button("了解更新 · 进入游戏", acknowledge_update)

func acknowledge_update() -> void:
	var config := ConfigFile.new()
	config.set_value("updates", "last_seen", data.release_notes.version)
	var error := config.save("user://updates.cfg")
	if error != OK: push_warning("更新说明状态保存失败：%s" % error)
	show_menu()

func select_character(index: int) -> void:
	selected_character = clampi(index, 0, data.characters.size() - 1)
	show_menu()

func select_mode(index: int) -> void:
	selected_mode = clampi(index, 0, data.modes.size() - 1)
	show_menu()

func select_difficulty(index: int) -> void:
	selected_difficulty = ["story", "normal", "nightmare"][clampi(index, 0, 2)]
	show_menu()

func launch_run() -> void:
	start_run(selected_difficulty)

func show_codex() -> void:
	state = "codex"
	var lines := "人物手记\n"
	for profile in data.characters:
		lines += "\n%s — %s\n%s\n" % [profile.name, profile.role, profile.intro]
		for i in range(data.stages.size()):
			var id := "%s:%s" % [profile.id, data.stages[i].id]
			lines += ("已解锁：" + data.stages[i].outro if id in archive.memories else "尚未寻回：" + data.stages[i].name) + "\n"
	lines += "\n敌人图鉴 · 优先处理支援单位\n"
	var counters := {"crawler":"维持距离", "runner":"锁线后横向闪避", "brute":"离开蓄力红圈", "caster":"躲开锁定弹道", "archer":"从扇形间隙离开", "bomber":"提前击杀或远离自爆圈", "summoner":"优先击杀，阻止新敌人", "sentinel":"不要沿着长预警线跑", "boss":"观察圈与环射交替"}
	for kind in data.enemies:
		lines += "%s：%s\n" % [data.enemies[kind].name, counters[kind]]
	lines += "\n通关记录：%d · 无尽最远轮次：%d\n手记保存在本机，不提供永久数值强化。" % [archive.victories, archive.best_cycle]
	lines += "\n\n成就 · 本机永久记录，不提供数值强化\n"
	for achievement in data.achievements:
		lines += "%s %s：%s（%d/%d）\n" % ["◆" if achievements.count(achievement.id) >= int(achievement.target) else "◇", achievement.name, achievement.description, achievements.count(achievement.id), achievement.target]
	ui.display("归城档案", "人物旧事随战役推进解锁；敌人反制提示随时可查。")
	ui.document(lines)
	ui.button("返回设置", show_settings)

func show_settings() -> void:
	state = "settings"
	ui.display("声音与视觉", "音效 Kenney · 音乐 SkyleTheFrench / Theodore Kerr
48个CC0音效分三套难度音效库，2首循环音乐。")
	for bus in ["Master", "Music", "SFX"]:
		ui.slider({"Master":"总音量", "Music":"音乐", "SFX":"音效"}[bus], audio.volume[bus], audio.set_volume.bind(bus))
	ui.button("静音：%s" % ("开" if audio.muted else "关"), toggle_mute)
	ui.button("减少粒子：%s" % ("开" if effects.reduced_motion else "关"), toggle_effects)
	ui.button("人物手记与敌人图鉴", show_codex)
	ui.button("完整素材与引擎许可", show_credits)
	ui.button("退出游戏", request_quit)
	ui.button("返回标题", show_menu)

func show_credits() -> void:
	ui.display("素材与引擎许可", "音频来源与许可、当前Godot引擎及依赖许可。")
	var text := FileAccess.get_file_as_string("res://assets/licenses/audio-credits.txt")
	text += "\n\nNoto Sans SC · Google / Noto contributors · SIL Open Font License 1.1\n"
	text += FileAccess.get_file_as_string("res://assets/fonts/OFL-NotoSansSC.txt")
	text += "\n\nGodot Engine\n" + Engine.get_license_text()
	text += "\n\nDependencies\n" + JSON.stringify(Engine.get_copyright_info(), "\t")
	text += "\n\nDependency licenses\n" + JSON.stringify(Engine.get_license_info(), "\t")
	ui.document(text)
	ui.button("返回设置", show_settings)

func toggle_mute() -> void:
	audio.set_muted(not audio.muted)
	show_settings()

func toggle_effects() -> void:
	effects.reduced_motion = not effects.reduced_motion
	show_settings()

func start_run(mode: String = "story") -> void:
	clear_combat()
	create_player()
	inventory = Inventory.new()
	shop_stock.clear()
	rng.randomize()
	director.cycle = 0
	director.run_mode = data.modes[selected_mode].id
	director.difficulty = mode if director.MODES.has(mode) else "story"
	audio.set_difficulty(director.difficulty)
	kills = 0
	elapsed = 0
	choices.clear()
	gem_timer = 0
	next_stage = 0
	begin_stage(0)

func begin_stage(index: int) -> void:
	clear_combat()
	actors.show()
	director.reset_stage(index)
	player.position = ARENA.get_center()
	player.invulnerable = 1.0
	player.dash_time = 0
	player.dash_cd = 0
	player.skill_cd = 0
	state = "story"
	audio.play_music("ambient")
	var profile: Dictionary = data.characters[selected_character]
	archive.remember(str(profile.id) + ":intro")
	var personal: String = (profile.intro + "\n\n" + profile.dialogue[0]) if index == 0 else (profile.dialogue[1] if index == 1 else "织灯人弥：这一次，带着你自己的答案走进炉心。")
	ui.display(director.current().name, "人物故事随关卡推进 · 继续后开始战斗。")
	ui.document(personal + "\n\n" + "%s\n\n" % data.characters[selected_character].name + director.current().intro.replace("岚", str(data.characters[selected_character].name).split(" · ")[0]) + "\n\n目标：" + director.current().goal)
	ui.button("举灯前行", resume)

func resume() -> void:
	state = "playing"
	audio.play_music("battle")
	ui.panel.hide()
	if player.xp >= player.xp_needed(): level_up()

func _unhandled_key_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not event is InputEventKey or not event.pressed or event.echo: return
	if event.is_action_pressed("pause"):
		if state == "playing":
			state = "paused"
			ui.display("长夜暂歇", "战斗、预警和冷却均已暂停。")
			ui.button("继续", resume)
			ui.button("返回标题", show_menu)
		elif state == "paused": resume()
	if state == "upgrade" and event.keycode in [KEY_1, KEY_2, KEY_3]:
		choose_upgrade(int(event.keycode - KEY_1))
	if event.is_action_pressed("build"):
		if state == "playing": show_build()
		elif state == "build": resume()
	if state == "playing":
		if event.is_action_pressed("pattern"): player.shot_pattern = player.unlocked_patterns[(player.unlocked_patterns.find(player.shot_pattern) + 1) % player.unlocked_patterns.size()]
		for id in ["heal", "barrier", "bomb"]:
			if event.is_action_pressed(id): inventory.use_supply(id, self)
		if event.is_action_pressed("dash") and player.dash():
			effects.burst(player.position, Color("ffcf86"), 10)
			audio.play_sfx("dash", -5)
			if player.dash_burst: combat.explode(self, player.position, 95, player.damage * 0.9, true)
		if event.is_action_pressed("skill"): use_skill()

func use_skill() -> bool:
	if state != "playing" or player.skill_cd > 0 or player.dead: return false
	audio.play_sfx("skill", -5, 0.3, 0.8)
	player.skill_cd = player.skill_interval
	player.attack_pose = 0.3
	combat.cast_skill(self)
	return true

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint(): return
	if state == "playing": simulate(dt)
	if state != "playing":
		for actor in actors.get_children():
			if actor.animation: actor.animation.speed_scale = 0
	ui.refresh()
	vision.refresh(self)
	view.queue_redraw()

func simulate(dt: float) -> void:
	if state != "playing": return
	elapsed += dt
	player.tick(dt, ARENA, Input.get_vector("move_left", "move_right", "move_up", "move_down"))
	audio.footsteps(dt, player.velocity.length() > 5, player.dash_time > 0)
	if director.tick(dt) and enemies.size() < int(director.current().cap):
		var kind: String = spawner.choose_kind(self)
		if kind != "": spawn_enemy(kind)
	grid.rebuild(enemies)
	for enemy in enemies.duplicate():
		if enemy.dead: continue
		enemy.slow_time = maxf(0, enemy.slow_time - dt)
		enemy.tick(dt, self)
		if enemy.phase == "approach":
			enemy.position += grid.separation(enemy) * 45 * dt
			enemy.position = enemy.position.clamp(ARENA.position + Vector2.ONE * enemy.radius, ARENA.end - Vector2.ONE * enemy.radius)
		if state != "playing": return
	grid.rebuild(enemies)
	if player.shot_timer <= 0 and (not enemies.is_empty() or director.difficulty != "story"):
		combat.fire(self)
		player.shot_timer = player.interval
	if player.aura > 0 and player.aura_timer <= 0:
		player.aura_timer = 1.8
		combat.explode(self, player.position, 95 + player.aura * 15, player.aura * 13, true)
		if state != "playing": return
	combat.tick(dt, self)
	if state != "playing": return
	for i in range(gems.size() - 1, -1, -1):
		var gem: Dictionary = gems[i]
		if gem.p.distance_to(player.position) < player.magnet:
			gem.p = gem.p.move_toward(player.position, 400 * dt)
		if gem.p.distance_to(player.position) < 20:
			player.xp += int(gem.value)
			gems.remove_at(i)
			effects.burst(player.position, Color("64dfce"), 2)
			audio.play_sfx("pickup", -10, 0.08)
	inventory.tick(dt, self)
	if state != "playing": return
	encounters.tick(dt, self)
	if state != "playing": return
	effects.tick(dt)
	if player.xp >= player.xp_needed(): level_up()

func can_begin_attack(actor: Node2D) -> bool:
	var count := 0
	for enemy in enemies:
		if enemy != actor and enemy.phase in ["windup", "charge"]: count += 1
	return count < (2 + director.index + (1 if director.difficulty == "nightmare" else 0))

func spawn_enemy(kind: String, elite: bool = false, forced_position: Vector2 = Vector2.INF) -> Node2D:
	if enemies.size() >= 64: return null
	var enemy: Node2D = ENEMY_SCRIPTS[kind].new()
	var stats: Dictionary = data.enemies[kind].duplicate()
	stats.damage = float(stats.damage) * director.damage_scale()
	var texture = textures.get(str(stats.asset), textures.get(str(stats.get("fallback", ""))))
	enemy.setup(kind, stats, texture, float(director.current().scale) * director.hp_scale(), elite)
	enemy.position = spawner.position_for(self, enemy.radius) if forced_position == Vector2.INF else forced_position
	enemy.died.connect(on_enemy_died)
	actors.add_child(enemy)
	enemies.append(enemy)
	return enemy

func spawn_elite() -> void:
	spawn_enemy("runner" if director.index == 0 else "brute", true)
	effects.text(Vector2(540, 170), "精英灰影出现", Color("ffcf86"))

func spawn_boss() -> void:
	var boss := spawn_enemy("boss")
	if boss:
		audio.play_sfx("boss", -3, 0.3, 0.65)
		boss.max_hp *= 0.75 if director.index == 0 else (1.0 if director.index == 1 else 1.25)
		boss.hp = boss.max_hp
		effects.ring(boss.position, 100, Color("d04f63"))
		effects.text(Vector2(510, 170), "守卫降临 · 清除全部威胁", Color("ff9b8d"))

func on_enemy_died(enemy: Node2D) -> void:
	inventory.on_kill(self, enemy)
	achievements.record("enemy_killed", {"difficulty":director.difficulty, "mode":director.run_mode})
	if director.run_mode == "hunt": enemy.xp_value *= 2
	audio.play_sfx("kill", -9, 0.08)
	kills += 1
	director.kills += 1
	effects.burst(enemy.position, enemy.fallback_color, 18 if enemy.elite or enemy.kind == "boss" else 8)
	if gems.size() < 180:
		gems.append({"p": enemy.position, "value": enemy.xp_value})
	else:
		# 上限时合并到现有结晶，保留经验总量。
		gems[0].value += enemy.xp_value
	enemies.erase(enemy)
	enemy.queue_free()
	if enemy.kind == "boss": stage_cleared()

func on_player_died(_actor: Node2D) -> void:
	finish(false)

func stage_cleared() -> void:
	achievements.record("stage_cleared", {"difficulty":director.difficulty, "mode":director.run_mode})
	archive.remember("%s:%s" % [data.characters[selected_character].id, director.current().id])
	if director.run_mode == "endless" and director.index == data.stages.size() - 1:
		director.cycle += 1
		archive.record(false, director.cycle + 1)
		player.hp = minf(player.max_hp, player.hp + 45)
		begin_stage(0)
		return
	if director.index == data.stages.size() - 1:
		finish(true)
		return
	state = "intermission"
	audio.play_music("ambient")
	audio.play_sfx("victory", -5, 0.3)
	# 幕间自动结算散落经验，避免选择剧情时丢失成长收益。
	for gem in gems: player.xp += int(gem.value)
	gems.clear()
	ui.display("灯火重燃", director.current().outro.replace("岚", str(data.characters[selected_character].name).split(" · ")[0]) + "\n\n幕间选择：下一幕会保留当前构筑。")
	ui.button("守护故城 · 回复 45 生命", choose_story.bind("protect"))
	ui.button("追索真相 · 弹丸伤害 +8", choose_story.bind("seek"))
	ui.button("拜访行商 · 花费灰币补给（持有%d）" % inventory.gold, show_shop)

func choose_story(choice: String) -> void:
	if state != "intermission": return
	choices.append(choice)
	if choice == "protect": player.hp = minf(player.max_hp, player.hp + 45)
	else: player.damage += 8
	begin_stage(director.index + 1)

func level_up() -> void:
	player.xp -= player.xp_needed()
	player.level += 1
	state = "upgrade"
	audio.play_sfx("upgrade", -5, 0.3)
	var offers: Array = upgrades.roll(data.upgrades, player, rng)
	ui.display("余烬觉醒 · Lv.%d" % player.level, "选择本局祝福。按 1 / 2 / 3 或点击按钮。")
	for i in range(offers.size()):
		ui.button("%d  %s — %s" % [i + 1, offers[i].name, offers[i].description], choose_upgrade.bind(i))

func choose_upgrade(index: int) -> void:
	if state != "upgrade" or index < 0 or index >= upgrades.offers.size(): return
	player.apply_upgrade(upgrades.offers[index].id)
	resume()

func finish(won: bool) -> void:
	state = "won" if won else "lost"
	if won: achievements.record("run_won", {"difficulty":director.difficulty, "mode":director.run_mode})
	archive.record(won, director.cycle + 1 if director.run_mode == "endless" else 0)
	audio.play_music("ambient")
	audio.play_sfx("victory" if won else "defeat", -3, 0.2)
	var ending: String = director.current().outro.replace("岚", str(data.characters[selected_character].name).split(" · ")[0]) if won else "灯火暂熄。记住敌人的预警，重新组合祝福再试一次。"
	if won:
		ending += "\n\n" + data.characters[selected_character].ending
	ui.display("长夜破晓" if won else "火种暂熄", ending)
	ui.label("战斗 %d 秒 · 等级 %d · 击败 %d" % [elapsed, player.level, kills])
	ui.button("重新守夜", start_run.bind(director.difficulty))
	ui.button("返回标题", show_menu)

func _draw() -> void:
	if not Engine.is_editor_hint(): return
	# 独立静态预览，不运行系统，不修改资源，不创建战斗节点。
	draw_rect(Rect2(0, 0, 1280, 800), Color("0c141e"))
	var floor_path := "res://assets/generated/floor.png"
	if ResourceLoader.exists(floor_path):
		draw_texture_rect(load(floor_path), ARENA, true, Color(0.7, 0.7, 0.7))
	else: draw_rect(ARENA, Color("17252b"))
	var entries := {"player":Vector3(640, 420, 58), "crawler":Vector3(340, 320, 48), "runner":Vector3(880, 300, 44), "brute":Vector3(400, 560, 82), "boss":Vector3(1000, 540, 145)}
	for key in entries:
		var path := "res://assets/generated/%s.png" % key
		var point: Vector3 = entries[key]
		if ResourceLoader.exists(path):
			draw_texture_rect(load(path), Rect2(point.x - point.z / 2, point.y - point.z / 2, point.z, point.z), false)
	draw_rect(ARENA, Color("5b797c"), false, 2)
	draw_string(load("res://assets/fonts/NotoSansSC-VF.ttf"), Vector2(48, 82), "余烬守夜人 / 三幕预览 / F5 开始", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("ffcf86"))

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not Engine.is_editor_hint():
		request_quit()

func request_quit() -> void:
	if state == "quitting": return
	state = "quitting"
	ui.panel.hide()
	if is_instance_valid(audio):
		audio.shutdown()
		audio.queue_free()
		audio = null
	# 音频混音线程释放播放资源后再退出，避免同步退出残留资源。
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()

func on_achievement_unlocked(definition: Dictionary) -> void:
	if is_instance_valid(effects):
		effects.text(Vector2(520, 185), "成就：" + str(definition.name), Color("ffdf9f"))

func show_relics() -> void:
	state = "relic"
	var offers: Array = inventory.roll(data.relics, rng, player)
	ui.display("封存遗物", "遗物只在本局生效。同一遗物不会重复出现，取舍会改变你的构筑。")
	for item in offers:
		ui.button(item.name + " — " + item.description, choose_relic.bind(str(item.id)))
	ui.button("留下遗物 · 回复20生命", decline_relic)

func choose_relic(id: String) -> void:
	if state != "relic" or not inventory.offers.any(func(item): return item.id == id): return
	inventory.acquire(id, player)
	audio.play_sfx("upgrade", -4, 0.2)
	resume()

func decline_relic() -> void:
	if state != "relic": return
	player.hp = minf(player.max_hp, player.hp + 20)
	resume()

func show_build() -> void:
	state = "build"
	var detail := "%s\n伤害 %.1f · 攻击间隔 %.2f · 暴击 %d%%\n额外穿透 %d · 护甲 %.0f · 火环 %d\n灰币 %d · 遗物 %d/6\n" % [data.characters[selected_character].name, player.damage, player.interval, player.crit_chance * 100, player.pierce, player.armor, player.aura, inventory.gold, inventory.relics.size()]
	for item in data.relics:
		if item.id in inventory.relics: detail += "\n" + item.name + "：" + item.description
	ui.display("本局构筑 · 战斗已暂停", "Tab可快速关闭。Q回复药 / R护盾符 / F爆燃瓶，补给每类最多3份。")
	ui.document(detail)
	ui.button("继续守夜", resume)

func show_shop() -> void:
	state = "shop"
	ui.display("行商 · 灰币补给", "持有%d灰币；每类每幕限购一次，携带上限3。\n灰币随敌人击败获得，仅本局有效。" % inventory.gold)
	for id in ["heal", "barrier", "bomb"]:
		var key := "%d:%d:%s" % [director.cycle, director.index, id]
		if not shop_stock.has(key):
			ui.button("%s · 12灰币（携带%d/3）" % [{"heal":"回复药 Q", "barrier":"护盾符 R", "bomb":"爆燃瓶 F"}[id], inventory.supplies[id]], buy_supply.bind(id))
	ui.button("返回幕间抉择", stage_cleared)

func buy_supply(id: String) -> void:
	if state != "shop" or inventory.gold < 12 or inventory.supplies[id] >= 3: return
	var key := "%d:%d:%s" % [director.cycle, director.index, id]
	if shop_stock.has(key): return
	inventory.gold -= 12
	inventory.supplies[id] += 1
	shop_stock[key] = true
	show_shop()

func aim_position() -> Vector2:
	# 测试注入坐标与运行时鼠标读取共用一条制导路径。
	return get_global_mouse_position().clamp(ARENA.position, ARENA.end) if aim_override == Vector2.INF else aim_override
