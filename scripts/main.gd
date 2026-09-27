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
const ENEMY_SCRIPTS := {
	"crawler": preload("res://scripts/actors/enemies/chaser.gd"),
	"runner": preload("res://scripts/actors/enemies/charger.gd"),
	"brute": preload("res://scripts/actors/enemies/brute.gd"),
	"caster": preload("res://scripts/actors/enemies/caster.gd"),
	"boss": preload("res://scripts/actors/enemies/boss.gd")
}
var version := "v0.1.0 · 开发版"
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
	combat = Combat.new()
	director = Director.new()
	director.setup(data.stages)
	director.boss_requested.connect(spawn_boss)
	director.elite_requested.connect(spawn_elite)
	upgrades = Upgrades.new()
	grid = Grid.new()
	spawner = Spawner.new()
	for key in ["player", "crawler", "runner", "brute", "caster", "boss", "gem", "bullet", "floor"]:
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
	ui = UI.new()
	ui.setup(self)
	add_child(ui)
	create_player()
	show_menu()

func setup_inputs() -> void:
	var mapping := {"move_left":[KEY_A, KEY_LEFT], "move_right":[KEY_D, KEY_RIGHT], "move_up":[KEY_W, KEY_UP], "move_down":[KEY_S, KEY_DOWN], "dash":[KEY_SPACE], "skill":[KEY_E], "pause":[KEY_ESCAPE]}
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
	player.setup(textures.get("player"))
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
	grid.rebuild(enemies)
	effects.clear()

func show_menu() -> void:
	state = "menu"
	audio.play_music("ambient")
	clear_combat()
	ui.display("余烬守夜人", "三幕灯塔 · 战役开发版\n自动瞄准 / 空格冲刺 / E 焚潮 / Esc 暂停\n选择难度后开始，新一局重置所有本局成长。")
	for mode in ["story", "normal", "hard"]:
		ui.button("%s难度 · 开始守夜" % director.MODES[mode].name, start_run.bind(mode))
	ui.button("声音 / 视觉设置与鸣谢", show_settings)
	ui.button("退出游戏", request_quit)

func show_settings() -> void:
	state = "settings"
	ui.display("声音与视觉", "音效 Kenney · 音乐 SkyleTheFrench / Theodore Kerr
全部音频 CC0；完整来源与许可见项目素材清单。")
	for bus in ["Master", "Music", "SFX"]:
		ui.slider({"Master":"总音量", "Music":"音乐", "SFX":"音效"}[bus], audio.volume[bus], audio.set_volume.bind(bus))
	ui.button("静音：%s" % ("开" if audio.muted else "关"), toggle_mute)
	ui.button("减少粒子：%s" % ("开" if effects.reduced_motion else "关"), toggle_effects)
	ui.button("完整素材与引擎许可", show_credits)
	ui.button("返回标题", show_menu)

func show_credits() -> void:
	ui.display("素材与引擎许可", "音频来源与许可、当前Godot引擎及依赖许可。")
	var text := FileAccess.get_file_as_string("res://assets/licenses/audio-credits.txt")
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

func start_run(mode: String = "normal") -> void:
	clear_combat()
	create_player()
	rng.randomize()
	director.difficulty = mode if director.MODES.has(mode) else "normal"
	kills = 0
	elapsed = 0
	choices.clear()
	gem_timer = 0
	next_stage = 0
	begin_stage(0)

func begin_stage(index: int) -> void:
	clear_combat()
	director.reset_stage(index)
	player.position = ARENA.get_center()
	player.invulnerable = 1.0
	player.dash_time = 0
	player.dash_cd = 0
	player.skill_cd = 0
	state = "story"
	audio.play_music("ambient")
	ui.display(director.current().name, director.current().intro + "\n\n目标：" + director.current().goal)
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
	if state == "playing":
		if event.is_action_pressed("dash") and player.dash():
			effects.burst(player.position, Color("ffcf86"), 10)
			audio.play_sfx("dash", -5)
		if event.is_action_pressed("skill"): use_skill()

func use_skill() -> bool:
	if state != "playing" or player.skill_cd > 0 or player.dead: return false
	audio.play_sfx("skill", -5, 0.3, 0.8)
	player.skill_cd = player.skill_interval
	player.attack_pose = 0.3
	combat.explode(self, player.position, 160, player.damage * 2.5 + 20, true)
	return true

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint(): return
	if state == "playing": simulate(dt)
	if state != "playing":
		for actor in actors.get_children():
			if actor.animation: actor.animation.speed_scale = 0
	ui.refresh()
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
		enemy.tick(dt, self)
		if enemy.phase == "approach":
			enemy.position += grid.separation(enemy) * 45 * dt
			enemy.position = enemy.position.clamp(ARENA.position + Vector2.ONE * enemy.radius, ARENA.end - Vector2.ONE * enemy.radius)
		if state != "playing": return
	grid.rebuild(enemies)
	if player.shot_timer <= 0 and not enemies.is_empty():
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
	effects.tick(dt)
	if player.xp >= player.xp_needed(): level_up()

func can_begin_attack(actor: Node2D) -> bool:
	var count := 0
	for enemy in enemies:
		if enemy != actor and enemy.phase in ["windup", "charge"]: count += 1
	return count < (2 + director.index)

func spawn_enemy(kind: String, elite: bool = false, forced_position: Vector2 = Vector2.INF) -> Node2D:
	if enemies.size() >= 64: return null
	var enemy: Node2D = ENEMY_SCRIPTS[kind].new()
	var stats: Dictionary = data.enemies[kind].duplicate()
	stats.damage = float(stats.damage) * float(director.MODES[director.difficulty].damage)
	var texture = textures.get(str(stats.asset), textures.get(str(stats.get("fallback", ""))))
	enemy.setup(kind, stats, texture, float(director.current().scale) * float(director.MODES[director.difficulty].hp), elite)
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
	if director.index == data.stages.size() - 1:
		finish(true)
		return
	state = "intermission"
	audio.play_music("ambient")
	audio.play_sfx("victory", -5, 0.3)
	# 幕间自动结算散落经验，避免选择剧情时丢失成长收益。
	for gem in gems: player.xp += int(gem.value)
	gems.clear()
	ui.display("灯火重燃", director.current().outro + "\n\n幕间选择：下一幕会保留当前构筑。")
	ui.button("守护故城 · 回复 45 生命", choose_story.bind("protect"))
	ui.button("追索真相 · 弹丸伤害 +8", choose_story.bind("seek"))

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
	audio.play_music("ambient")
	audio.play_sfx("victory" if won else "defeat", -3, 0.2)
	var ending: String = director.current().outro if won else "灯火暂熄。记住敌人的预警，重新组合祝福再试一次。"
	if won:
		ending += "\n\n" + ("岚把余烬留给归来的巡灯队。" if choices.count("protect") >= 1 else "岚带着封城的真相，走向下一座灯塔。")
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
	draw_string(ThemeDB.fallback_font, Vector2(48, 82), "EMBERWATCH / CAMPAIGN PREVIEW / F5 TO PLAY", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("ffcf86"))

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not Engine.is_editor_hint():
		request_quit()

func request_quit() -> void:
	if state == "quitting": return
	state = "quitting"
	if is_instance_valid(audio):
		audio.shutdown()
		audio.queue_free()
		audio = null
	# 音频混音线程释放播放资源后再退出，避免同步退出残留资源。
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()
