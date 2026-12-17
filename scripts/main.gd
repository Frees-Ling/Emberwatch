@tool
extends Node2D
## 主协调器：生命周期、状态流转、系统连接。不实现具体敌人攻击或绘图。
## v0.3 起同时驱动两类关卡：旧三幕/猎场/无尽（data/stages.json）与长夜纪事章节图（data/story*.json）。
const ARENA := Rect2(48, 126, 1184, 604)
const Storage = preload("res://scripts/systems/player_storage.gd")
const Data = preload("res://scripts/systems/game_data.gd")
const ActorBase = preload("res://scripts/actors/actor_base.gd")
const Player = preload("res://scripts/actors/player.gd")
const Ally = preload("res://scripts/actors/ally.gd")
const Beacon = preload("res://scripts/systems/beacon.gd")
const Combat = preload("res://scripts/systems/combat_system.gd")
const Director = preload("res://scripts/systems/stage_director.gd")
const Upgrades = preload("res://scripts/systems/upgrade_system.gd")
const Effects = preload("res://scripts/systems/effects_system.gd")
const View = preload("res://scripts/systems/arena_view.gd")
const GroundLight = preload("res://scripts/systems/ground_light.gd")
const Audio = preload("res://scripts/systems/audio_system.gd")
const UI = preload("res://scripts/ui/game_ui.gd")
const Grid = preload("res://scripts/systems/spatial_grid.gd")
const Spawner = preload("res://scripts/systems/spawn_director.gd")
const Inventory = preload("res://scripts/systems/run_inventory.gd")
const ExperienceGems = preload("res://scripts/systems/experience_gems.gd")
const Archive = preload("res://scripts/systems/story_archive.gd")
const Achievements = preload("res://scripts/systems/achievement_system.gd")
const Encounters = preload("res://scripts/systems/encounter_system.gd")
const Vision = preload("res://scripts/systems/vision_system.gd")
const Story = preload("res://scripts/systems/story_graph.gd")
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
const DebugDirector = preload("res://scripts/systems/debug_director.gd")
const CharacterKit = preload("res://scripts/systems/character_kit.gd")
const ItemSystem = preload("res://scripts/systems/item_system.gd")
const MapTheme = preload("res://scripts/systems/map_theme.gd")
const Sheet = preload("res://scripts/ui/character_sheet.gd")
const Tutorial = preload("res://scripts/systems/tutorial_state.gd")
const Rests = preload("res://scripts/systems/rest_system.gd")
const LampChain = preload("res://scripts/systems/lamp_chain.gd")
const OathBell = preload("res://scripts/systems/oath_bell.gd")
const Altar = preload("res://scripts/systems/altar.gd")
const WardLink = preload("res://scripts/systems/ward_link.gd")
## 常量名不能叫 Curve：Godot 有同名原生类（shadows a native class）。
const CurveData = preload("res://scripts/systems/difficulty_curve.gd")
const Keymap = preload("res://scripts/systems/keymap_text.gd")
## HUD 层只用于取"底部速查行的动作清单"，避免在 main 里再抄一份。
const HudLayer = preload("res://scripts/ui/hud_layer.gd")
const Recovery = preload("res://scripts/systems/recovery_budget.gd")
const Metrics = preload("res://scripts/systems/run_metrics.gd")
const MELEE_KINDS := ["crawler", "runner", "brute", "bomber", "boss"]
## 全局硬安全上限。与「每幕软上限」（director.current().cap，26~42）不是一回事：
## 软上限是设计参数，硬上限是性能/稳定护栏。频繁撞到硬上限是严重信号，
## 不该被当成难度曲线的一部分。RunMetrics 把两者分开记。
##
## v0.6.0：长夜纪要额外获得 swarm 加成（`hard_enemy_cap()`），因为廉价小怪的
## 独立预算会把同屏数量推高到原来的 64 之上。**加成不是无条件的**：
## 它是曲线里的一个显式数字（data/difficulty.json → swarm.hard_cap_bonus），
## 可以随时调回 0，而旧三幕 / 猎场 / 无尽完全不受影响。
static var HARD_ENEMY_CAP := preload("res://scripts/systems/runtime_budget.gd").value("enemies_base",64)

## 本局的硬上限。敌人数量是性能护栏，不是难度旋钮——这个函数只让**长夜纪事**
## 拿到 swarm 加成，其它模式仍严格等于 HARD_ENEMY_CAP。
func hard_enemy_cap() -> int:
	if not director.is_chronicle():
		return HARD_ENEMY_CAP
	return HARD_ENEMY_CAP + curve.swarm_hard_cap_bonus()

## 软上限闸门（v0.6.0 分层）：`act.cap` 从此只约束**威胁单位**。
##
## 为什么改口径：一个总上限下，廉价小怪与远程/爆燃会互相挤占——
## 要么小怪把预警单位挤掉（屏幕变糊），要么小怪自己进不来（"后期加不了怪"）。
## 拆开之后小怪由 swarm 预算单独供，`act.cap` 的语义变窄也更可解释：
## 「同一时刻最多有几种需要你读预警的敌人」。
func threat_count() -> int:
	var counts: Dictionary = spawner.role_counts(self)
	var total := 0
	for role in counts:
		if str(role) != "swarm":
			total += int(counts[role])
	return total
const ALLY_HP := {"story": 84.0, "normal": 104.0, "nightmare": 140.0}
# 运行时版本来自发布元数据，首页/HUD/更新说明使用同一来源。
var version := "版本加载中"
const Weapons = preload("res://scripts/systems/weapon_system.gd")
const Expedition = preload("res://scripts/systems/expedition_system.gd")
const DepthView = preload("res://scripts/systems/depth_view.gd")
const EquipmentPage = preload("res://scripts/ui/equipment_page.gd")
const CampaignWorld = preload("res://scripts/systems/campaign_world.gd")
const CampaignBalance=preload("res://scripts/systems/campaign_balance.gd")
var campaign_balance:=CampaignBalance.new()
const ChapterBoss = preload("res://scripts/actors/enemies/chapter_boss.gd")
var campaign_world := CampaignWorld.new()
const Cargo=preload("res://scripts/systems/cargo_system.gd")
var cargo:=Cargo.new()
const AudioCues=preload("res://scripts/systems/audio_cues.gd")
var audio_cues:=AudioCues.new()
var weapons := Weapons.new()
var expedition := Expedition.new()
var depth_ground: Node2D
var depth_view: Node2D
var depth_enabled := false
var battlefield_clip: Control
var equipment_return := "playing"
var build_return := "playing"
var depth_relic_offers: Array[String] = []
const RunSave = preload("res://scripts/systems/run_save.gd")
var run_save := RunSave.new()
const Discovery = preload("res://scripts/systems/discovery_archive.gd")
var discovery: Discovery
var inventory: Inventory
var archive: Archive
var achievements: Achievements
var encounters: Encounters
var story: Story
var selected_character := 0
var selected_mode := 0
var selected_difficulty := "story"
var vision: Vision
## 动态受光层（VF-01）：地面上的提灯暖光与爆炸余晖。
var ground_light: Node2D
var aim_override := Vector2.INF
var shop_stock: Dictionary = {}
var shop_return_state := "intermission"
var rng := RandomNumberGenerator.new()
var data: Data
var player: Node2D
var enemies: Array = []
var gems: Array[Dictionary] = []
var textures: Dictionary = {}
var combat: Combat
var director: Director
var upgrades: Upgrades
var grid: Grid
var spawner: Spawner
var effects: Effects
var view: View
var actors: Node2D
var ui: UI
var audio: Audio
var state := "menu":
	set(value):
		if state==value: return
		var previous:=state
		state=value
		if is_instance_valid(diagnostics): diagnostics.note("transition",{"from":previous,"to":value})
		if is_instance_valid(ui) and is_instance_valid(ui.hud): ui.hud.invalidate()
var kills := 0
var elapsed := 0.0
var choices: Array[String] = []
var next_stage := 0
var gem_timer := 0.0
# 长夜纪事专用状态
var chapter_mission: Dictionary = {}
var first_watch_rest_expanded := false
var chapter_missions: Dictionary = {}
var chapter_rewarded: Array[String] = []
var ally: Node2D
var warden: Node2D
var duel_target: Node2D
var beacon: Node2D
var lamp_chain
var oath_bell
## 余烬祭坛（风险换收益）与祭司护佑（怪物协同），只在数据声明时生效。
var altar
var ward
## 灯链共鸣：所有次灯都亮着时给的一次场内增益（离开任何一盏就消失）。
var resonance_active := false
var kit
var items
var map_theme
var item_icons: Dictionary = {}
## 同伴指令：follow 跟随玩家；guard 守在主灯/次灯/指定点。
var ally_order := "follow"
var ally_guard_kind := ""
var ally_guard_point := Vector2.ZERO
var ally_guard_used := false
var blackout := 0.0
var blackout_used := false
var beacon_damaged := false
## 章节场地落焰的倒计时（hazard=ashfall 才有意义）。
var hazard_timer := 0.0
const HAZARD_INTERVAL := 8.0
const HAZARD_FIRST := 12.0
## 遮罩层（章节图 / 成就页）返回时的恢复点。
##
## 真实阻断事故（v0.4.1 验收）：在最终结算页点"查看章节图 · 因果账本"，
## 返回时 close_map() 只处理了 menu 与 paused 两种 state，ending 没有恢复路径：
## 章节图关掉了、结局面板也没回来，页面停在空白，结局按钮全部失效，玩家只能强退。
## 现在返回统一走 restore_overlay()，每个可打开遮罩的 state 都有明确的重建路径，
## 并且重建**只画界面、不重新结算**（不写存档、不重复发成就）。
var overlay_return := "menu"
## 结局页与结算页的重画数据：重画时直接复用，绝不再走一次结算逻辑。
var last_ending: Dictionary = {}
const AllyAid = preload("res://scripts/systems/ally_aid.gd")
const MerchantQuote = preload("res://scripts/systems/merchant_quote.gd")
const RelicOfferView = preload("res://scripts/ui/relic_offer_view.gd")
const DebriefCard = preload("res://scripts/ui/debrief_card.gd")
var debrief := preload("res://scripts/systems/run_debrief.gd").new()
var last_debrief: Dictionary = {}
var last_result := ""
var last_result_title := ""
var last_result_text := ""
const ChargedAttack=preload("res://scripts/systems/charged_attack.gd")
const FirstWatch = preload("res://scripts/systems/first_watch.gd")
var charged_attack:=ChargedAttack.new()
const DeveloperTools=preload("res://scripts/systems/developer_tools.gd")
var developer_tools: DeveloperTools
var debug: DebugDirector
var debug_overlay := false
## 新手说明的"看过就不再自动弹"状态（独立存档，见 tutorial_state.gd）。
var tutorial: Tutorial
## 幕间休整（一章之内每完成一幕给一次三选一）。
var rests: Rests
var rest_offers: Array = []
## 难度曲线与每幕恢复预算（v0.6.0）：定义在 data/difficulty.json，缺数据时全部回落到 1.0。
var curve: CurveData
var recovery: Recovery
## 运行时度量：默认只在内存累加，不落盘（EMBERWATCH_METRICS=1 才开高粒度采样）。
var diagnostics:=preload("res://scripts/systems/runtime_diagnostics.gd").new()
var music_context_left:=0.0
var metrics: Metrics

func _ready() -> void:
	if Engine.is_editor_hint():
		queue_redraw()
		return
	get_tree().auto_accept_quit = false
	var storage_error := Storage.prepare()
	if storage_error != OK:
		push_error("玩家数据世代清理失败，停止启动避免读取旧档：" + str(storage_error))
		get_tree().quit(1)
		return
	print("[Emberwatch] version=%s domain=%s developer_tools=%s"%[Storage.metadata().get("version",""),Storage.domain(),Storage.developer_enabled()])
	discovery = Discovery.new()
	rng.randomize()
	data = Data.new()
	version = str(data.release_notes.get("version", "版本未知")) + " · " + str(data.release_notes.get("title", ""))
	selected_mode=data.mode_index("interwoven")
	campaign_balance.setup(data.read_json("res://data/campaign_balance_v08.json"))
	campaign_balance.load_baselines()
	campaign_world.setup_data(data.read_json("res://data/campaign_v08.json"))
	inventory = Inventory.new()
	archive = Archive.new()
	achievements = Achievements.new(data.achievements)
	achievements.unlocked.connect(on_achievement_unlocked)
	tutorial = Tutorial.new()
	rests = Rests.new()
	encounters = Encounters.new()
	combat = Combat.new()
	curve = CurveData.new()
	curve.load_from()
	# 曲线自检：把"曲线被调平/调反"在启动时就报出来，而不是等玩家发现后期没变难。
	for issue in curve.validate():
		push_warning("难度曲线校验：" + issue)
	recovery = Recovery.new()
	metrics = Metrics.new()
	director = Director.new()
	director.curve = curve
	director.surge_warning.connect(on_surge_warning)
	director.setup(data.stages)
	director.boss_requested.connect(spawn_boss)
	director.elite_requested.connect(spawn_elite)
	director.wave_requested.connect(spawn_wave)
	director.event_requested.connect(handle_event)
	director.act_started.connect(on_act_started)
	director.act_finished.connect(on_act_finished)
	director.mission_finished.connect(chapter_cleared)
	director.mission_failed.connect(on_mission_failed)
	upgrades = Upgrades.new()
	grid = Grid.new()
	spawner = Spawner.new()
	kit = CharacterKit.new()
	items = ItemSystem.new()
	items.setup(data.items)
	ward = WardLink.new()
	ward.setup(data.spawns.get("ward", {}))
	map_theme = MapTheme.new()
	story = Story.new(data.story, archive)
	story.load_routes()
	# 启动时做一次章节图校验（结构、环、可达性、结局可达）：数据改错会立即在控制台报出。
	for issue in story.validate():
		push_warning("章节图校验：" + str(issue))
	# 剧情数据里声明的成就 id 必须能在成就表里找到，避免写错 id 后静默失效。
	for id in story.declared_achievements():
		if not achievements.definition_by_id.has(id):
			push_warning("剧情数据引用了未声明的成就：" + id)
	# 道具图标走 data/items.json 的 icon 字段：缺图时不加载，绘制层自动回退程序图形。
	for entry in data.items.get("items", []):
		var icon := str(entry.get("icon", ""))
		if icon != "":
			item_icons[str(entry.id)] = icon
			if ResourceLoader.exists(icon):
				textures["item_" + str(entry.id)] = load(icon)
	for key in ["player", "crawler", "runner", "brute", "caster", "boss", "gem", "bullet", "floor", "player_yin", "player_suo", "archer", "bomber", "summoner", "sentinel", "home", "chest", "item_heal", "item_barrier", "item_bomb"]:
		var path := "res://assets/generated/%s.png" % key
		if ResourceLoader.exists(path): textures[key] = load(path)
	var folio_path := "res://assets/ui/watchfolio/nightwatch.svg"
	if ResourceLoader.exists(folio_path): textures["watchfolio"] = load(folio_path)
	var pilot_art := {
		"first_watch_cover":"gate-cover.webp", "first_watch_lan":"lan.png",
		"first_watch_crawler":"crawler.png", "first_watch_floor":"gate-floor.png",
	}
	for key in pilot_art:
		var path := "res://assets/generated/first-watch/" + str(pilot_art[key])
		if ResourceLoader.exists(path, "Texture2D"):
			var artwork := load(path) as Texture2D
			if artwork != null: textures[key] = artwork
	load_portraits()
	setup_inputs()
	get_window().focus_exited.connect(charged_attack.cancel)
	# 按键自检必须排在 setup_inputs() 之后：InputMap 里的动作是运行时注册的。
	# （第一次写这段时把它放在 _ready 开头，结果自己的检查报出"InputMap 里没有动作 pause"——
	#   这正是这条自检存在的意义：它会抓住"顺序错了/动作名写错了"这类只看代码看不出来的问题。）
	for issue in validate_tutorial_keys():
		push_warning("教程按键校验：" + issue)
	view = View.new()
	view.world = self
	add_child(view)
	depth_ground = DepthView.new()
	depth_ground.world = self
	depth_ground.ground_only = true
	depth_ground.z_index = 0
	add_child(depth_ground)
	depth_view = DepthView.new()
	depth_view.world = self
	depth_view.z_index = 1
	add_child(depth_view)
	for entry in data.builds.weapons:
		if ResourceLoader.exists(str(entry.icon)): depth_view.icons[str(entry.id)] = load(str(entry.icon))
	weapons.setup(data.builds, character_id())
	setup_depth_assets()
	# 动态受光层夹在场地与角色之间：画在陈设与地标之上、角色之下。
	# 顺序是有意义的——光躺在地上，角色站在光里（§1.5：动态受光不烘焙进 floor）。
	ground_light = GroundLight.new()
	ground_light.world = self
	add_child(ground_light)
	actors = Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	effects = Effects.new()
	add_child(effects)
	battlefield_clip=preload("res://scripts/ui/battlefield_clip.gd").new()
	battlefield_clip.world=self;battlefield_clip.position=ARENA.position;battlefield_clip.size=ARENA.size
	add_child(battlefield_clip)
	for drawing in [view,depth_ground,ground_light,actors,effects,depth_view]: drawing.reparent(battlefield_clip,true)
	audio = Audio.new()
	add_child(audio)
	audio.setup()
	# 连杀合并反馈的音效出口：EffectsSystem 不持有 audio 引用（保持可单测），
	# 由主控制器在装配时注入这一个回调。
	effects.combo_sfx = func(count: int): audio.play_sfx("kill", -7, 0.12)
	vision = Vision.new()
	add_child(vision)
	ui = UI.new()
	ui.layer = 2
	ui.setup(self)
	add_child(ui)
	debug = DebugDirector.new(self)
	developer_tools=DeveloperTools.new(self)
	debug.note("调试侧边栏就绪：F12 开关；跳转使用沙盒存档，不写真实进度")
	create_player()
	show_menu()
	# 原生发行验收显式请求正常退出，避免--quit-after强停混音线程。
	# 仅无窗口且传入专用CLI参数时生效，不开放作弊或开发面板。
	if DisplayServer.get_name()=="headless" and "--release-smoke-exit" in OS.get_cmdline_user_args():
		get_tree().create_timer(3.0).timeout.connect(request_quit)

## 立绘载入（v0.4.1）：优先 assets/generated/portraits/<key>.png，其次沿用旧的 player_<key>.png，
## 再退到主角默认图与程序剪影。**缺图必须能跑**，所以这里只做存在性判断，不写死任何素材。
## 旧 PNG 一律不改名、不覆盖：portraits/ 是新目录，用户把新图放进去即可生效。
const PORTRAIT_KEYS := ["lan", "yin", "suo", "mi"]

func load_portraits() -> void:
	for key in PORTRAIT_KEYS:
		var dedicated := "res://assets/generated/portraits/%s.png" % key
		if ResourceLoader.exists(dedicated):
			textures["portrait_" + key] = load(dedicated)
			continue
		var inherited := "res://assets/generated/player_%s.png" % key
		if ResourceLoader.exists(inherited):
			textures["portrait_" + key] = load(inherited)
			continue
		# 岚没有 player_lan.png，历史上一直复用 player.png；只在存在时才借用。
		if key == "lan" and ResourceLoader.exists("res://assets/generated/player.png"):
			textures["portrait_lan"] = load("res://assets/generated/player.png")

## 说话人信息层的查询入口：数据在 story.json 的 speakers 表里，界面层不写死角色表。
func speaker_info(name: String) -> Dictionary:
	if is_instance_valid(story):
		return story.speaker_info(name)
	return {}

func setup_inputs() -> void:
	# F12 是调试侧边栏的主键；部分 Mac 键盘需要 Fn+F12，因此同时映射 F10 作为后备。
	var mapping := {"weapon_switch":[KEY_V], "backpack":[KEY_I], "interact":[], "charge_attack":[], "move_left":[KEY_A, KEY_LEFT], "move_right":[KEY_D, KEY_RIGHT], "move_up":[KEY_W, KEY_UP], "move_down":[KEY_S, KEY_DOWN], "dash":[KEY_SPACE], "skill":[KEY_E], "pause":[KEY_ESCAPE], "heal":[KEY_Q], "barrier":[KEY_R], "bomb":[KEY_F], "build":[KEY_TAB], "pattern":[KEY_C], "chapter_map":[KEY_M], "ally_order":[KEY_G], "item_1":[KEY_Z], "item_2":[KEY_X], "briefing":[KEY_H], "help":[KEY_F1], "dialogue_advance":[KEY_SPACE, KEY_ENTER, KEY_RIGHT], "debug_menu":[KEY_F12, KEY_F10]}
	for action in mapping:
		if not InputMap.has_action(action): InputMap.add_action(action)
		for code in mapping[action]:
			var event := InputEventKey.new()
			event.physical_keycode = code
			if not InputMap.action_has_event(action, event): InputMap.action_add_event(action, event)

	for action in ["interact","charge_attack"]:
		if InputMap.action_get_events(action).is_empty():
			var mouse:=InputEventMouseButton.new()
			mouse.button_index=MOUSE_BUTTON_RIGHT if action=="interact" else MOUSE_BUTTON_LEFT
			InputMap.action_add_event(action,mouse)

func create_player() -> void:
	if is_instance_valid(player):
		actors.remove_child(player)
		player.queue_free()
	player = Player.new()
	var profile: Dictionary = data.characters[selected_character]
	player.setup(textures.get("player"), profile)
	player.apply_character(profile, textures.get("player_" + str(profile.id), textures.get("player")))
	# 长夜纪事的经验曲线按本局模式注入；旧三幕/猎场/无尽保持原手感。
	if mode_id() in ["chronicle", "interwoven"]:
		player.xp_curve = (data.progression.get("chronicle_xp", {}) as Dictionary).duplicate()
	kit.setup(profile)
	player.position = ARENA.get_center()
	player.died.connect(on_player_died)
	# 恢复预算挂在玩家身上：所有回血路径（击杀/补给/休整/升级/遗物）都必须经过它。
	player.heal_gate = heal_gate
	actors.add_child(player)

## 恢复预算的入口。
##
## 只在长夜纪事生效：旧三幕 / 猎场 / 无尽保持 v0.5.0 的恢复手感不变
## （与"曲线只服务长夜纪事"是同一条取舍，避免新增规则改掉已验证的旧模式）。
## 预算未装配或本章没有幕（退化成一幕）时也直接放行。
func heal_gate(amount: float) -> float:
	if not health_gate_active():
		return amount
	return recovery.request(amount * (.75 if depth_enabled and weapons.owns("cold_blood") else 1.0))

## 恢复预算此刻是否生效。守卫条件集中在这里，避免"界面按 A 判断、结算按 B 判断"。
func health_gate_active() -> bool:
	return recovery != null and recovery.enabled and director.is_chronicle()

## 清理战斗对象：敌人、弹丸、场地、同行者、灯芯与守卫引用一起回收，避免跨章残留。
func clear_combat() -> void:
	weapons.clear_field()
	for enemy in enemies:
		actors.remove_child(enemy)
		enemy.queue_free()
	enemies.clear()
	gems.clear()
	combat.projectiles.clear()
	# 守卫与决斗目标同时也在 enemies 里，避免重复 remove_child。
	var field_nodes: Array = [ally, beacon, warden, duel_target, altar]
	if is_instance_valid(lamp_chain):
		field_nodes.append_array(lamp_chain.nodes())
	if is_instance_valid(oath_bell):
		field_nodes.append(oath_bell)
	for node in field_nodes:
		if is_instance_valid(node) and node.get_parent() == actors:
			actors.remove_child(node)
			node.queue_free()
	ally = null
	beacon = null
	warden = null
	duel_target = null
	lamp_chain = null
	oath_bell = null
	altar = null
	resonance_active = false
	if ward != null:
		ward.clear_marks(self)
	# 换幕/重开/死亡都把同伴指令恢复成默认跟随，避免把上一章的守护点带过去。
	ally_order = "follow"
	ally_guard_kind = ""
	ally_guard_used = false
	# 道具与地图的瞬时状态跨幕必须清空：投掷中的炸弹、灯标、潮水圈、风力都不能带进下一场。
	if items: items.clear()
	if map_theme: map_theme.clear()
	blackout = 0.0
	blackout_used = false
	beacon_damaged = false
	hazard_timer = HAZARD_FIRST
	if inventory: inventory.reset_stage()
	if encounters: encounters.reset()
	grid.rebuild(enemies)
	effects.clear()

# ---------------------------------------------------------------- 标题与设置

func mode_id() -> String:
	return str(data.modes[clampi(selected_mode, 0, data.modes.size() - 1)].id)

func mode_name() -> String:
	return str(data.modes[clampi(selected_mode, 0, data.modes.size() - 1)].name)

func character_id() -> String:
	return str(data.characters[clampi(selected_character, 0, data.characters.size() - 1)].id)

func show_menu() -> void:
	if depth_enabled and state in ["playing","paused","rest","shop","build"]: run_save.save(self)
	state = "menu"
	audio.set_difficulty(selected_difficulty)
	audio.play_music("ambient")
	clear_combat()
	actors.hide()
	# 回到标题前先收掉所有瞬时遮罩：章节卡、对话、机制说明、章节图、成就页、教程页。
	#
	# 真实事故（v0.6.0 截图评审）：生成首页截图时先 start_run() 再 show_menu()，
	# 截出来的首页**背景上还压着上一局的章节卡**（"第一章 · 断灯城门 / 肃清：击败 62 只…"），
	# 看起来像 HUD 没隐藏——实际是章节卡没被取消。
	# 正常流程里玩家要先关掉卡片才能按 Esc，所以平时看不到；但"返回标题"是一个
	# 应该无条件回到干净状态的动作，不该依赖调用顺序。
	ui.cancel_transient()
	ui.hide_map()
	ui.show_home_folio(run_save.exists(self))

func show_mode_guide() -> void:
	state="menu"
	ui.display("选择适合你的玩法","第一次玩或想体验最新内容：选推荐的完整篇章。想快速试操作：选猎场；追求连续挑战：选无尽。")
	for id in ["interwoven","hunt","campaign","endless","chronicle"]:
		var index: int=data.mode_index(id)
		var entry: Dictionary=data.modes[index]
		ui.section(("推荐 · " if id=="interwoven" else "")+str(entry.name))
		ui.label(str(entry.guide))
		ui.button(("当前选择 · " if index==selected_mode else "选择 · ")+str(entry.name),select_mode.bind(index))
	ui.button("保持当前选择 · 返回",show_menu,true)

func show_menu_records() -> void:
	state="menu"
	ui.display("守夜档案与设置","剧情记录、成就和设置集中在这里。返回即可开始主线。")
	var totals: Dictionary=achievements.totals()
	ui.button("成就 · 已解锁 %d/%d" % [totals.unlocked,totals.total],show_achievements)
	ui.button("章节图 · 因果账本",show_map)
	ui.button("设置与手记",show_settings)
	ui.button("版本更新",show_update_notice.bind(true))
	ui.button("返回主界面",show_menu)

## 首页摘要：本机档案里的路线进度、结局与回响，不用打开二级菜单。
func route_progress_text(route_id: String) -> String:
	var total := 0
	var seen := 0
	for id in story.order:
		if story.route_of(id) != route_id: continue
		total += 1
		if str(route_id) + ":" + str(id) in archive.memories: seen += 1
	var ending_total := 0
	var ending_seen := 0
	for ending in story.meta.get("endings", []):
		if str(ending.get("route", "")) != route_id: continue
		ending_total += 1
		if str(ending.get("id", "")) in archive.endings: ending_seen += 1
	return "长夜纪事 %d/%d 章 · 已见结局 %d/%d" % [seen, total, ending_seen, ending_total]

func show_update_notice(from_records := false) -> void:
	var config := ConfigFile.new()
	config.load(Storage.path("updates.cfg"))
	if not from_records and config.get_value("updates", "last_seen", "") == data.release_notes.version: return
	ui.display(data.release_notes.title, data.release_notes.summary)
	for change in data.release_notes.changes:
		ui.label("• " + str(change))
	ui.button("返回档案" if from_records else "了解更新 · 进入游戏", show_menu_records if from_records else acknowledge_update)

func acknowledge_update() -> void:
	var config := ConfigFile.new()
	config.set_value("updates", "last_seen", data.release_notes.version)
	var error := config.save(Storage.path("updates.cfg"))
	if error != OK: push_warning("更新说明状态保存失败：%s" % error)
	show_menu()

func select_character(index: int) -> void:
	selected_character = clampi(index, 0, data.characters.size() - 1)
	if ui.refresh_home_selection():
		view.queue_redraw()
	else:
		show_menu()

func select_mode(index: int) -> void:
	selected_mode = clampi(index, 0, data.modes.size() - 1)
	show_menu()

func select_difficulty(index: int) -> void:
	selected_difficulty = ["story", "normal", "nightmare"][clampi(index, 0, 2)]
	if ui.refresh_home_selection():
		audio.set_difficulty(selected_difficulty)
	else:
		show_menu()

## 打开遮罩前记下"回来时要重建哪个界面"。遮罩自身互相跳转时不覆盖恢复点。
func remember_overlay() -> void:
	if state not in ["map", "achievements"]:
		overlay_return = state

## 章节图需要本局状态；从菜单打开时先建立一张只读的临时图，不改变本局进度。
func show_map() -> void:
	if state in ["quitting", "map"]: return
	remember_overlay()
	state = "map"
	ui.show_map(story, archive, character_id(), close_map)
	ui.panel.hide()

func close_map() -> void:
	ui.hide_map()
	restore_overlay()

## 遮罩关闭后的统一恢复：每个 state 都必须有明确的重建路径，
## 不允许出现"章节图关了、原界面也没回来"的空白页（用户报告的卡死）。
func restore_overlay() -> void:
	var target := overlay_return
	overlay_return = ""
	match target:
		"equipment": EquipmentPage.open(self, equipment_return)
		"expedition_choice": expedition.render_choice(self)
		"paused": open_pause_menu()
		"build": render_build()
		"shop": render_shop()
		"rest": show_rest_panel(director.act_index, director.act_name)
		"relic": reopen_relic()
		"upgrade": reopen_upgrade()
		"choice": reopen_choice()
		"lost", "won": render_result()
		"ending": render_ending()
		"settings", "codex", "credits": show_settings()
		"playing", "story", "intermission":
			# 没有面板的战斗/过场状态：回到原状态即可继续，面板保持隐藏。
			state = target
			ui.panel.hide()
		_: show_menu()

## 独立成就页面：分类筛选、滚动、键鼠操作、返回；打开期间战斗冻结（simulate 只在 playing 执行）。
## 暂停菜单：战斗冻结（simulate 只在 playing 执行），面板由这里统一构建。
func open_pause_menu() -> void:
	state = "paused"
	ui.display("长夜暂歇", "战斗、预警和冷却均已暂停。")
	ui.button("继续", resume)
	if depth_enabled:
		ui.button("保存本局",save_run)
		ui.button("整理行囊",EquipmentPage.open.bind(self,"paused"))
	# 机制说明随时可回看：这是"看不懂守灯"的直接补救入口，不依赖第一次的自动弹出。
	if not briefing_texts().is_empty():
		ui.button("本章机制说明 · 图文（H）", func(): show_chapter_briefing())
	ui.button("怎么玩 · 按键与机制速查（F1）", func(): show_help())
	ui.button("章节图 · 因果账本", show_map)
	ui.button("成就 · 分类与总进度", show_achievements)
	ui.button("本局构筑", show_build)
	ui.button("返回标题", show_menu)

func show_achievements() -> void:
	if state in ["quitting", "achievements"]: return
	remember_overlay()
	state = "achievements"
	ui.show_achievements(achievements, func():
		ui.hide_achievements()
		restore_overlay())

func close_achievements() -> void:
	ui.hide_achievements()

func show_codex() -> void:
	state = "codex"
	var lines := "人物手记 · 长夜纪事\n"
	for profile in data.characters:
		var route_id := str(profile.id)
		lines += "\n%s — %s\n%s\n" % [profile.name, profile.role, profile.intro]
		lines += route_progress_text(route_id) + "\n"
		for id in story.order:
			if story.route_of(id) != route_id: continue
			var known: bool = ("%s:%s" % [route_id, id]) in archive.memories
			lines += ("　已走过：" if known else "　尚未走到：") + story.title_of(id) + "\n"
	lines += "\n回响 · 你在别的路线里留下的痕迹\n"
	var echo_found := 0
	for flag_id in story.meta.get("flags", {}):
		if not story.flag_persists(flag_id): continue
		if bool(archive.echoes.get(str(flag_id), false)):
			lines += "★ %s —— %s\n" % [story.flag_label(str(flag_id)), story.flag_desc(str(flag_id))]
			echo_found += 1
	if echo_found == 0:
		lines += "（还没有回响；三条路线会互相留下痕迹）\n"
	lines += "\n已见结局（本机记录）\n"
	for ending in story.meta.get("endings", []):
		lines += "%s %s · %s（%s）\n" % ["◆" if str(ending.get("id", "")) in archive.endings else "◇", str(ending.get("route", "")), str(ending.get("title", "")), str(ending.get("subtitle", ""))]
	lines += "\n通关记录（含长夜纪事的结局）：%d 次 · 无尽最远轮次：%d\n" % [archive.victories, archive.best_cycle]
	lines += "\n敌人图鉴 · 优先处理支援单位\n"
	var counters := {"crawler":"维持距离", "runner":"锁线后横向闪避", "brute":"离开蓄力红圈", "caster":"躲开锁定弹道", "archer":"从扇形间隙离开", "bomber":"提前击杀或远离自爆圈", "summoner":"优先击杀，阻止新敌人", "sentinel":"不要沿着长预警线跑", "boss":"观察圈与环射交替"}
	for kind in data.enemies:
		lines += "%s：%s\n" % [data.enemies[kind].name, counters[kind]]
	lines += "\n关卡机制（随时可查 · 文中数值取自本章数据）\n"
	for kind in ["defend", "duel", "survive", "purge"]:
		# 手记没有"当前章节"，用 briefing_texts 的缺省值替换占位符，
		# 免得把 {lamp_radius} 这样的记号直接印给玩家。
		var texts := briefing_texts({}, kind)
		if texts.is_empty():
			continue
		lines += "【%s】%s\n" % [str(texts.get("title", kind)), str(texts.get("subtitle", ""))]
		for section in texts.get("sections", []):
			lines += "  · %s：%s\n" % [str(section.get("heading", "")), str(section.get("body", ""))]
	var key_lines: Array[String] = []
	# 键位来自 InputMap，不写字面量；写错 action 会在启动自检里报出来。
	for entry in Keymap.entries(data.briefings.get("keys", [])):
		key_lines.append("%s = %s" % [str(entry.keys), str(entry.label)])
	lines += "按键：" + "；".join(key_lines) + "\n"
	lines += "\n成就 · 本机永久记录，不提供数值强化\n"
	var totals: Dictionary = achievements.totals()
	lines += "总进度 %d / %d（%d%%）；分类与筛选见主菜单“成就”。\n" % [totals.unlocked, totals.total, roundi(float(totals.ratio) * 100)]
	for category in achievements.categories:
		var part: Dictionary = achievements.totals(str(category.id))
		lines += "  %s %d/%d\n" % [str(category.name), part.unlocked, part.total]
	lines += "未解锁的剧透成就在成就页里只显示“？？？”与不剧透提示。\n"
	ui.display("归城档案", "人物旧事随章节推进解锁；敌人反制提示随时可查。")
	ui.document(lines)
	ui.button("返回设置", show_settings)

func show_settings() -> void:
	state = "settings"
	ui.display("声音与视觉", "音效 Kenney · 音乐 SkyleTheFrench / Theodore Kerr\n三套难度音效库、多种探索/战斗/首领/休整曲目与动态压力层。")
	for bus in ["Master", "Music", "SFX"]:
		ui.slider({"Master":"总音量", "Music":"音乐", "SFX":"音效"}[bus], audio.volume[bus], audio.set_volume.bind(bus))
	ui.button("静音：%s" % ("开" if audio.muted else "关"), toggle_mute)
	ui.button("减少粒子与动态：%s" % ("开" if effects.reduced_motion else "关"), toggle_effects)
	ui.button("怎么玩 · 按键与机制速查（F1）", func(): show_help())
	ui.button("人物手记 · 回响 · 结局收集", show_codex)
	ui.button("成就 · 分类与总进度", show_achievements)
	ui.button("章节图 · 因果账本", show_map)
	if Storage.developer_enabled(): ui.button("调试侧边栏 · 仅测试（F12）", open_debug_overlay)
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

# ---------------------------------------------------------------- 开局

func first_watch_active() -> bool:
	return FirstWatch.active(story.current, chapter_mission, depth_enabled)

func first_watch_key(action: String) -> String:
	var keys := Keymap.label_for(action)
	return keys if not keys.is_empty() else "未绑定"

func first_watch_intro_texts() -> Dictionary:
	var movement: Array[String] = []
	for action in ["move_up", "move_left", "move_down", "move_right"]:
		movement.append(first_watch_key(action))
	var attack := "靠近威胁时会自动攻击，先专心走位。" if selected_difficulty == "story" else "用鼠标把弹道引向敌人，移动时留出躲避空间。"
	return {"title":"断灯城门", "subtitle":"先把活着的人叫回来。\n目标：清理城门外沿的散兵。", "sections":[
		{"icon":"goal", "heading":"只记住这三件事", "body":"移动：%s\n冲刺：%s · 技能：%s\n%s\n战斗中可按 %s 看手记，%s 看全部操作。"%[
			" · ".join(movement), first_watch_key("dash"), first_watch_key("skill"), attack, first_watch_key("briefing"), first_watch_key("help")]}
	]}

func launch_run() -> void:
	if ui.briefing_open(): return
	state="briefing"
	if FirstWatch.requested(mode_id(), character_id()):
		ui.panel.hide()
		var intro := first_watch_intro_texts()
		if run_save.exists(self): intro.subtitle += "\n正式开始会替换完整篇章的旧续局和备份。"
		ui.briefing_layer.open(intro, [], func(_skip: bool): start_run(selected_difficulty, 0, true), false, show_menu)
		ui.briefing_layer.start_button.text="踏入城门"
		return
	var profile: Dictionary=data.characters[selected_character]
	var difficulty_name: String={"story":"简单：自动瞄准", "normal":"复杂：鼠标引导弹丸", "nightmare":"炼狱：限制视野与额外战场规则"}.get(selected_difficulty,selected_difficulty)
	var texts: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/run_quickstart.json"))
	texts=texts.duplicate(true)
	texts.subtitle="%s · %s\n先看目标，再选站位和构筑。每次开局显示，可直接开始。"%[str(profile.name),difficulty_name]
	for section in texts.sections:
		for action in ["dash","skill","charge_attack","weapon_switch","interact","item_1","item_2","backpack","help","briefing","build"]:
			section.body=str(section.body).replace("{"+action+"}",Keymap.label_for(action))
	ui.panel.hide()
	ui.briefing_layer.open(texts, [], func(_skip: bool): start_run(selected_difficulty), false, show_menu)
	ui.briefing_layer.start_button.text="知道了 · 开始守夜"

## `seed_override` 非 0 时用它固定本局的随机源。
##
## **为什么种子要做成参数，而不是让调用方在 `start_run()` 之后自己设**：
## `rng.randomize()` 在本函数**内部**，而且紧接着下一段就执行
## `metrics.seed_value = int(rng.seed)`——从外面设，只会覆盖它之后的部分，
## 让"记录下来的种子"和"这一局真正用的种子"对不上，复盘时照着 seed_value
## 重跑也复现不了。
##
## 事故 **BAL-016**：三个套件把 `game.rng.seed = X` 写在 `start_run()` **之前**，
## 被这里的 `randomize()` 冲掉——固定种子成了空操作，而且**看不出来**：
## 套件照样通过，只是不再可复现。`tests/difficulty.gd` 的确定性小节是它的回归。
func start_run(mode: String = "story", seed_override: int = 0, first_watch := false) -> void:
	debrief.reset()
	if mode_id() == "interwoven": run_save.retire(self)
	clear_combat()
	create_player()
	inventory = Inventory.new()
	shop_stock.clear()
	shop_return_state = "intermission"
	chapter_missions.clear()
	chapter_rewarded.clear()
	items.setup(data.items)
	map_theme.setup({})
	rng.randomize()
	# 意图固定时立刻覆盖，让下面记录的 seed_value 与实际使用的一致。
	if seed_override != 0:
		rng.seed = seed_override
	director.cycle = 0
	depth_enabled = mode_id() == "interwoven"
	director.run_mode = "chronicle" if depth_enabled else mode_id()
	weapons.setup(data.builds, character_id())
	weapons.seen = discovery.kills.duplicate()
	cargo.reset()
	audio_cues.reset()
	expedition.reset_run()
	director.objective_gate = expedition.complete if depth_enabled else Callable()
	director.difficulty = mode if director.MODES.has(mode) else "story"
	recovery.setup(curve, director.difficulty)
	# 新的一局：RunMetrics 完整重置，不读上一局。
	metrics.reset()
	metrics.difficulty = director.difficulty
	metrics.character = character_id()
	metrics.seed_value = int(rng.seed)
	audio.set_difficulty(director.difficulty)
	kills = 0
	elapsed = 0
	choices.clear()
	gem_timer = 0
	next_stage = 0
	if mode_id() in ["chronicle","interwoven"]:
		start_chronicle(first_watch and FirstWatch.requested(mode_id(), character_id()))
	else:
		director.set_mission({})
		begin_stage(0)

# ---------------------------------------------------------------- 长夜纪事

func start_chronicle(first_watch := false) -> void:
	var route_id := character_id()
	story.start_route(route_id, archive)
	achieve("chapter_started")
	begin_chapter(story.current, first_watch)

## 结局页重新走一局时，连同构筑、章节任务缓存与局内统计一起重置。
func restart_chronicle() -> void:
	restart_run(director.difficulty)

## 面向玩家的新局入口：重开也先显示图文，start_run只负责实际创建本局。
func restart_run(difficulty: String) -> void:
	selected_difficulty=difficulty
	launch_run()

## 章节开始：解析任务（含条件变体与上一章抉择的战场修正）、布置场上对象、播放章节卡与对话。
func begin_chapter(chapter_id: String, first_watch := false) -> void:
	clear_combat()
	actors.show()
	story.begin(chapter_id)
	if chapter_missions.has(chapter_id):
		# 死亡重燃本章时复用同一任务，避免重复叠加或丢失上一章的战场修正。
		chapter_mission = chapter_missions[chapter_id].duplicate(true)
	else:
		chapter_mission = story.mission_for(chapter_id)
		if first_watch and depth_enabled and chapter_id == FirstWatch.CHAPTER:
			chapter_mission = FirstWatch.prepare(chapter_mission)
		chapter_missions[chapter_id] = chapter_mission.duplicate(true)
	# 难度曲线需要"这一章在路线里的第几位"：由剧情图按 start 链解析，不依赖文件顺序。
	director.story_position = story.position_of(chapter_id)
	metrics.begin_chapter(chapter_id)
	# set_mission 会进入第一幕并发出 act_started，场地主题与角色增益在那里装配。
	# 这里不再重复 setup_map_theme：chapter_mission["map"] 是章节图上的节点坐标，不是主题 id。
	if depth_enabled:
		campaign_world.entry=campaign_world.chapters.get(chapter_id,{})
		if not first_watch_active():
			for act in chapter_mission.get("acts",[]): act["warden_kind"]="boss"
	director.set_mission(chapter_mission)
	player.use_pilot_skin(textures.get("first_watch_lan") if first_watch_active() else null)
	player.position = ARENA.get_center()
	player.invulnerable = 1.0
	player.dash_time = 0
	player.dash_cd = 0
	player.skill_cd = 0
	setup_mission_actors()
	if depth_enabled:
		campaign_world.chapter(self)
		campaign_world.validate_targets(self)
	if not chapter_id in chapter_rewarded:
		chapter_rewarded.append(chapter_id)
		apply_rewards(chapter_mission.get("variant_rewards", {}))
	state = "story"
	audio.play_music("ambient")
	ui.panel.hide()
	archive.remember("%s:%s" % [character_id(), chapter_id])
	var title := story.title_of(chapter_id)
	if first_watch_active():
		# 原开场对白只负责展示；任务、出场回调与档案登记仍走同一条路径。
		resume()
		ui.toast("断灯城门 · " + director.objective_text())
		return
	var brief := director.objective_text()
	if str(chapter_mission.get("objective_note", "")) != "":
		brief += "\n本章变化：" + str(chapter_mission.objective_note)
	# 每一章进场前都给一行机制摘要（H 可看完整图文说明）。
	var hint := briefing_card_hint()
	if hint != "":
		brief += "\n" + hint
	# 开场序列固定为：章节卡 → 剧情对话 →（首次）机制图文说明 → 战斗。
	# 说明放在剧情之后，玩家先知道"为什么打"，再知道"怎么打"。
	ui.card(title, brief, func():
		ui.dialogue(title, story.intro_lines(chapter_id), func():
			open_chapter_briefing(resume)))

# ---------------------------------------------------------------- 章节机制说明

## 机制说明按"目标类型"取：守灯 / 决斗 / 推进 / 肃清各一份，
## 每章的具体数值（灯芯生命、时长、目标名）在运行时替换进去。
func briefing_data(source: Dictionary = {}) -> Dictionary:
	var mission := source if not source.is_empty() else chapter_mission
	var kind := str(mission.get("kind", ""))
	if kind == "":
		return {}
	return (data.briefings.get("briefings", {}) as Dictionary).get(kind, {})

func briefing_key(source: Dictionary = {}) -> String:
	var mission := source if not source.is_empty() else chapter_mission
	return "briefing:" + str(mission.get("kind", ""))

## 把 {beacon_name} / {beacon_hp} / {duration} / {target} 换成该章节的真实数值。
## 说明里的规则必须与代码一致，所以数值不能写死在文案里。
## kind_override：人物手记之类的"没有当前章节"的场景用它指定要展示哪一类说明，
## 数值走缺省（灯链参数仍取自代码常量与 data 缺省值，不会印出占位符）。
func briefing_texts(source: Dictionary = {}, kind_override: String = "") -> Dictionary:
	var mission := source if not source.is_empty() else chapter_mission
	if kind_override != "":
		mission = {"kind": kind_override}
	var entry := briefing_data(mission)
	if entry.is_empty():
		return {}
	# 灯链的参数来自本章数据与代码常量，不写死在文案里：
	# 数据改了说明跟着变，常量改了也不会留下过期的数字。
	var lamps: Array = mission.get("lamps", [])
	var lamp_radius := 96.0
	var lamp_halo := 150.0
	if not lamps.is_empty():
		lamp_radius = float((lamps[0] as Dictionary).get("radius", lamp_radius))
		lamp_halo = float((lamps[0] as Dictionary).get("halo", lamp_halo))
	var values := {
		"{beacon_name}": str(mission.get("beacon_name", "灯芯")),
		"{beacon_hp}": str(roundi(float(mission.get("beacon_hp", 120.0)))),
		"{duration}": str(roundi(float(mission.get("duration", 0.0)))),
		"{target}": str((mission.get("target", {}) as Dictionary).get("name", "对手")),
		"{lamp_radius}": str(roundi(lamp_radius)),
		"{lamp_halo}": str(roundi(lamp_halo)),
		"{lamp_repair}": str(LampChain.REPAIR_PER_LAMP),
	}
	var sections: Array = []
	for section in entry.get("sections", []):
		var text := str(section.get("body", ""))
		for token in values:
			text = text.replace(token, str(values[token]))
		sections.append({"icon": str(section.get("icon", "goal")), "heading": str(section.get("heading", "")), "body": text})
	return {"title": str(entry.get("title", "")), "subtitle": str(entry.get("subtitle", "")), "sections": sections}

## 章节卡上的一行机制摘要：每一章进场前都能看到，不依赖"第一次自動弹过"。
func briefing_card_hint(source: Dictionary = {}) -> String:
	return str(briefing_data(source).get("card_hint", ""))

## 进场前的图文说明：只在第一次遇到该类章节时自动弹出，之后用 H 键或暂停菜单重看。
func open_chapter_briefing(then: Callable) -> void:
	var key := briefing_key()
	var texts := briefing_texts()
	if texts.is_empty() or tutorial.has_seen(key):
		then.call()
		return
	state = "briefing"
	ui.briefing(texts, data.briefings.get("keys", []), func(skip_future: bool):
		if skip_future:
			tutorial.mark_seen(key)
		state = "story"
		then.call())

## 测试与调试用：把机制说明标记为"已看过"，让开场序列回到"章节卡 → 对话 → 战斗"。
##
## 正式流程里只有玩家在说明页点掉"以后不再自动显示"才会写这些键；这里不是给玩家的开关。
## 存在的理由：说明是**首次运行专属**的遮罩，而每个隔离测试沙盒的 user:// 都是全新的，
## 于是所有测试都会被当成首次运行。不针对新手教程的测试用这个方法跳过它，
## 新手说明自身的行为由 tests/tutorial.gd 覆盖（它不调用这个方法）。
func mark_briefings_seen() -> void:
	for kind in data.briefings.get("briefings", {}):
		tutorial.mark_seen("briefing:" + str(kind))

## H 键 / 暂停菜单：随时重看本章说明。没有说明数据的章节是空操作。
func show_chapter_briefing(forced: bool = true) -> bool:
	if state == "quitting" or ui.briefing_open():
		return false
	var texts := briefing_texts()
	if first_watch_active():
		var dialogue: Array[String] = []
		for line in story.intro_lines(story.current):
			dialogue.append("%s：%s" % [str(line.get("who", "")), str(line.get("text", ""))])
		var guide: Array = [
			{"icon":"goal", "heading":str(director.current_act().get("name", "当前目标")), "body":director.objective_text() + "\n" + str(director.current_act().get("brief", ""))},
			{"icon":"goal", "heading":"城门前的对话", "body":"\n".join(dialogue)},
		]
		texts = {"title":"断灯城门 · 手记", "subtitle":"记录原开场对白与当前要做的事。", "sections":guide}
	if texts.is_empty():
		ui.toast("本章没有额外的机制说明：目标见 HUD 顶部")
		return false
	var key := briefing_key()
	if not forced and tutorial.has_seen(key):
		return false
	remember_overlay()
	state = "briefing"
	ui.briefing(texts, data.briefings.get("keys", []), func(skip_future: bool):
		if skip_future:
			tutorial.mark_seen(key)
		restore_overlay())
	return true

## 教程 · 按键与机制速查（v0.6.0）：首页 / 设置 / 暂停 / 战斗中共用同一个入口。
##
## 打开期间 state 被切成 "help"，而 simulate() 只在 "playing" 下执行，
## 因此战斗、预警、冷却、场地全部停住（tests/tutorial.gd 用真实帧断言这一点）。
## 键位文本一律由 KeymapText 在运行时读 InputMap 生成，页面上不存在写死的键名。
func show_help(section_id: String = "") -> bool:
	if state not in ["menu", "settings", "paused", "playing", "rest", "lost", "won", "build", "shop", "equipment", "relic", "upgrade", "choice", "ending", "expedition_choice"]:
		return false
	if debug_overlay or ui.help_open() or ui.briefing_open() or ui.map_open() or ui.achievements_open() or ui.playing_dialogue():
		return false
	# 帮助只是遮罩。保留同一组面板节点，退出时不重建休整、不重抽、不写档。
	var previous := state
	var was_visible: bool = ui.panel.visible
	var old_focus := get_viewport().gui_get_focus_owner()
	var help_data: Dictionary = data.tutorial.duplicate()
	help_data["_practice_role"] = character_id()
	state = "help"
	ui.help(help_data, func():
		if state != "help": return
		state = previous
		ui.panel.visible = was_visible
		if is_instance_valid(old_focus) and old_focus.is_visible_in_tree():
			old_focus.grab_focus(), section_id)
	return true

func close_help() -> void:
	if ui.help_open():
		ui.skip_help()

## 启动自检：教程里声明的每个 action 必须真的存在于 InputMap 且真的绑了键。
## 这条检查的意义是"说明书不可能和输入配置不一致"——写错 action 会在控制台直接报出来。
func validate_tutorial_keys() -> Array[String]:
	var issues: Array[String] = []
	issues.append_array(Keymap.validate(data.tutorial.get("keys", []), "教程按键"))
	issues.append_array(Keymap.validate(data.briefings.get("keys", []), "章节说明按键"))
	issues.append_array(Keymap.validate(HudLayer.HINT_ACTIONS, "HUD 速查按键"))
	return issues


## 战斗中的语境提示：同一句只提示一次，避免反复刷屏。
func tutorial_hint(key: String, text: String) -> void:
	var mission_hints: Dictionary = briefing_data().get("hints", {})
	var line := str(mission_hints.get(key, text))
	if line == "" or not tutorial.first_time("hint:" + key):
		return
	ui.toast(line)
	effects.text(player.position - Vector2(0, 46), line, Color("ffdf9f"), 16)

## 布置灯芯、同行者与决斗目标；这些对象只在战斗允许时 tick。
func setup_mission_actors() -> void:
	if chapter_mission.is_empty(): return
	if str(chapter_mission.get("kind", "")) == "defend":
		beacon = Beacon.new()
		beacon.setup(str(chapter_mission.get("beacon_name", "灯芯")), float(chapter_mission.get("beacon_hp", 120.0)))
		beacon.position = chapter_mission.get("beacon_position", Vector2(640, 430))
		beacon.destroyed.connect(on_beacon_destroyed)
		actors.add_child(beacon)
		# 灯链：只有章节数据声明了 lamps 才生成（数据驱动，旧三幕完全不受影响）。
		if not (chapter_mission.get("lamps", []) as Array).is_empty():
			lamp_chain = LampChain.new()
			lamp_chain.setup(chapter_mission)
			for lamp in lamp_chain.nodes():
				actors.add_child(lamp)
			effects.text(beacon.position - Vector2(0, 96), "点亮次灯：灯下迟缓灰潮，也能修补主灯", Color("ffdf9f"))
	if str(chapter_mission.get("ally", "")) != "":
		spawn_ally(str(chapter_mission.ally))
	if str(chapter_mission.get("kind", "")) == "duel":
		# 誓言钟：决斗章节的专属机制，只有数据里声明了 bell 才生成。
		var bell_data: Dictionary = chapter_mission.get("bell", {})
		if not bell_data.is_empty():
			oath_bell = OathBell.new()
			oath_bell.setup(bell_data)
			actors.add_child(oath_bell)
		spawn_duel_target()
	# 祭坛是**章节级**声明：只在数据里写了 altar 的章节生成，旧三幕完全不受影响。
	var altar_data: Dictionary = chapter_mission.get("altar", {})
	if not altar_data.is_empty():
		spawn_altar(altar_data)

## 生成余烬祭坛。位置可以写在数据里，缺省放在主灯（或场地中心）的对角线上，
## 保证它既不压住任务目标，也不在玩家出生点正下方。
func spawn_altar(data: Dictionary) -> void:
	if is_instance_valid(altar):
		return
	altar = Altar.new()
	var source := data.duplicate(true)
	if not source.has("position"):
		var anchor: Vector2 = beacon.position if is_instance_valid(beacon) else ARENA.get_center()
		source["position"] = (anchor + Vector2(-210, -140)).clamp(
			ARENA.position + Vector2.ONE * 90.0, ARENA.end - Vector2.ONE * 90.0)
	altar.setup(source, self)
	actors.add_child(altar)
	ui.toast("%s：%s" % [altar.title, altar.boon_text if altar.boon_text != "" else "站进去开始充能"])

## 祭坛奖励的统一入口。数据里声明的键与 rest/upgrade 的效果键同名，
## 因此"祭坛给什么"不需要新语法，也不需要新界面。
func apply_boon(boon: Dictionary, source_name: String) -> String:
	if boon.is_empty():
		return ""
	var notes: Array[String] = []
	for key in boon:
		var value := float(boon[key])
		match str(key):
			"damage":
				player.damage += value
				notes.append("伤害 +%d" % roundi(value))
			"max_hp":
				player.max_hp += value
				player.heal(value)
				notes.append("生命上限 +%d" % roundi(value))
			"heal_fraction":
				var got: float = player.heal(player.max_hp * value)
				notes.append("生命 +%d" % roundi(got))
			"armor":
				player.armor = minf(8.0, player.armor + value)
				notes.append("护甲 +%d" % roundi(value))
			"speed":
				player.speed = minf(340.0, player.speed + value)
				notes.append("移速 +%d" % roundi(value))
			"gold":
				inventory.gold += int(value)
				notes.append("灰币 +%d" % int(value))
			"resource_max":
				kit.resource_max = maxf(1.0, kit.resource_max * (1.0 + value / 100.0))
				notes.append("%s上限 +%d%%" % [kit.resource_name, roundi(value)])
			"skill_reset":
				player.skill_cd = 0.0
				notes.append("技能立刻就绪")
			"aid":
				# 立刻补一份三类补给（仍受携带上限 3 约束）。
				for id in ["heal", "barrier", "bomb"]:
					inventory.stock(id,int(value))
				notes.append("三类补给 +%d" % int(value))
			_: notes.append("未知效果：" + str(key))
	if notes.is_empty():
		return ""
	achieve("altar_used", {"altar": source_name})
	return "%s 回应：%s" % [source_name, "、".join(notes)]

## 灯链共鸣（场地互动）：所有次灯同时亮着时，灯区内的玩家获得一次场内增益。
## 只要有一盏被吹熄就立刻失效——这就是守灯章节"把灯都守住"的即时回报，
## 不再只是章节结算时的一次性奖励。
func _update_resonance() -> void:
	var wanted: bool = is_instance_valid(lamp_chain) and lamp_chain.count() > 0 and lamp_chain.all_lit()
	if wanted == resonance_active:
		return
	resonance_active = wanted
	if is_instance_valid(lamp_chain):
		lamp_chain.halo_multiplier = resonance_halo_multiplier()
	if wanted:
		ui.toast("灯链共鸣：全部次灯亮着，你的伤害提高，灯区扩大")
		effects.ring(player.position, 120, Color("ffdf9f"))
		audio.play_sfx("upgrade", -6, 0.2)
	else:
		ui.toast("灯链共鸣中断：有一盏次灯熄了")
		audio.play_sfx("warning", -10, 0.25)

## 共鸣的伤害加成（1.02 是在残灯数 0~1 时的平滑过渡，避免"多一盏灯就跳一大截"）。
func resonance_damage_multiplier() -> float:
	if not resonance_active or not is_instance_valid(lamp_chain):
		return 1.0
	return 1.0 + 0.04 * float(lamp_chain.lit_count())

## 共鸣时灯区扩大：让"守住全部次灯"直接改变走位空间。
func resonance_halo_multiplier() -> float:
	return 1.18 if resonance_active else 1.0

## 地图主题：章节/幕数据里写 `map`（id），这里只做查表与装配，机制在 MapTheme 里。
func setup_map_theme(source: Dictionary) -> void:
	var wanted := str(source.get("map", ""))
	if wanted == "":
		map_theme.setup({})
		return
	for entry in data.maps.get("maps", []):
		if str(entry.id) == wanted:
			# 传入 self：场地实体（障碍/踩踏地块/风险收益点）的放置需要
			# **玩家位置与任务目标**来排除禁区，否则会有几率把地块压在灯芯上。
			map_theme.setup(entry, self)
			if map_theme.active():
				ui.toast("地图·%s：%s" % [map_theme.name, str(entry.get("description", ""))])
			return
	map_theme.setup({})

## 把地图主题的效果装配到玩家身上（速度倍率/外力/惯性）；主循环与测试共用同一条路径。
func apply_map_to_player() -> void:
	player.speed_multiplier = map_theme.speed_multiplier(player.position)
	# 遮风：障碍物的**背风面**把推力打折。系数由 Terrain 按几何给出，
	# 这里只做一次乘法——"站到掩体后面"因此是一条可读的走位规则。
	player.external_push = map_theme.push_vector() * map_theme.wind_shield_at(player.position, map_theme.wind_dir)
	player.inertia = map_theme.uses_inertia()
	player.inertia_accel = map_theme.accel()
	player.inertia_friction = map_theme.friction()

## 后期压力指数（C37/C39）：章节序号（长夜纪事用章节在路线里的位置）与无尽轮次共同推进。
## v0.6.0：长夜纪事的"位置"改由剧情图自己解析（`story.position_of`），
## 不再用 `story.order.find(id) % 7`——后者依赖"每条路线恰好 7 章且连续存放"，
## 任何一条路线加到第 8 章就会静默错位，而且是**往低报**（后期被当成前期）。
## 同时它把同一章的两个分支算成不同位置（lan_4_together=3、lan_4_alone=4），
## 现在两条分支共享同一个位置，难度只由剧情进度决定，不由走哪条分支决定。
## 返回值同时被 data/spawns.json 的 combos[].from_index 使用（解锁出怪组合），
## 所以它必须覆盖到 6 —— 否则终章会**少解锁一组组合**（曲线一共只有 6 个位置，直接用
## route_position()-1 只能到 5）。这里把 6 个位置线性铺到 0..6：
## 位置 1→0、2→1、3→2、4→4、5→5、6→6（只有 3 被跳过，代价是一组组合晚一章出现）。
func pressure_index() -> int:
	if director.is_chronicle():
		var span := maxi(1, curve.positions() - 1)
		var scaled := roundi(float(director.route_position() - 1) * 6.0 / float(span))
		return clampi(scaled, 0, 9)
	return clampi(director.index + mini(director.cycle, 3), 0, 9)

## 敌人移动倍率：霜原让敌人也打滑（只改速度系数，不改它们的决策）。
func enemy_speed_multiplier() -> float:
	if map_theme.mechanic == "ice":
		return 0.9
	return 1.0

func spawn_ally(ally_id: String) -> void:
	ally = Ally.new()
	ally.setup(ally_id, story.ally_label(ally_id), textures.get("player_" + ally_id, textures.get("player")), float(ALLY_HP.get(director.difficulty, 100.0)), player.damage * 0.45 + 4.0)
	ally.position = player.position + Vector2(-70, 40)
	ally.downed.connect(on_ally_downed)
	actors.add_child(ally)
	effects.text(ally.position - Vector2(0, 60), story.ally_label(ally_id) + "同行", Color("ffdf9f"))

func on_ally_downed(_node: Node2D) -> void:
	ally_order = "follow"
	ally_guard_kind = ""
	effects.text(player.position, "同行者倒下了", Color("ff8b89"))
	audio.play_sfx("defeat", -8, 0.2)
	ui.toast("同行者倒下：这一章仍然继续，但结局线索已经改变")

func on_beacon_destroyed(_node: Node2D) -> void:
	if state != "playing": return
	chronicle_failed("灯火熄灭", "%s被灰潮压碎。守夜人没能替它挡住这一夜。" % str(chapter_mission.get("beacon_name", "灯芯")), "beacon")

func on_mission_failed(reason: String) -> void:
	if state != "playing": return
	chronicle_failed("任务失败", reason)

## 剧情战斗失败：保留旗标与构筑，可以只重燃本章。
func chronicle_failed(title: String, detail: String, reason: String = "") -> void:
	# `lost_choice` 曾在这里，但它**全仓库没有任何写入点**（BAL-017 的幽灵状态值）。
	# 它使这个守卫永远为真地多出一个恒假的分支，读代码的人却会以为那条路活着。
	# 由 `tests/state_vocab.gd` 静态守卫保证不再出现（读到的值必须先被写过）。
	if state in ["lost", "won", "ending"]: return
	last_debrief = {} if reason == "internal" else debrief.snapshot(self, reason)
	archive.record(false, 0)
	audio.play_music("ambient")
	audio.play_sfx("defeat", -3, 0.2)
	last_result = "chronicle_lost"
	last_result_title = title
	last_result_text = detail + "\n\n重燃本章会保留本局已作出的选择。"
	render_result()

func restart_chapter() -> void:
	if state == "quitting": return
	if story.current == "" or not director.is_chronicle():
		restart_run(director.difficulty)
		return
	# 重燃本章：run 级累计**不重置**，只推进尝试序号——否则报告分不出
	# 「一次通过」与「重打三次」。
	metrics.begin_attempt()
	begin_chapter(story.current)

## 章节战斗目标达成：先收经验、结算 on_clear，再播过场；抉择在过场之后。
func chapter_cleared() -> void:
	if state != "playing": return
	state = "intermission"
	achieve("chapter_cleared", chapter_facts())
	drain_story_achievements()
	archive.remember("%s:%s" % [character_id(), story.current])
	for gem in gems: player.xp += int(gem.value)
	gems.clear()
	audio.play_music("ambient")
	audio.play_sfx("victory", -5, 0.3)
	# 结算上下文用完整事实（同伴生死、灯链、誓言钟、守护指令）：
	# on_clear 的条件分支（例如“灯链全亮”才写的旗标）依赖这些事实。
	var context := chapter_facts()
	# 灯链奖励：每盏亮着的次灯给少量灰币；全亮时额外回复生命（写进章节结算提示）。
	var bonus_gold := 0
	var keep_text := ""
	if is_instance_valid(lamp_chain) and lamp_chain.count() > 0:
		bonus_gold = 6 * lamp_chain.lit_count()
		inventory.gold += bonus_gold
		keep_text = "灯链奖励：%d 盏次灯亮着（+%d 灰币）" % [lamp_chain.lit_count(), bonus_gold]
		if lamp_chain.all_lit():
			player.heal(15)
			keep_text += "，全亮再修复 15 生命"
	var outcome: Dictionary = story.finish_chapter(story.current, context)
	if keep_text != "":
		ui.toast(keep_text)
	apply_rewards(outcome.rewards)
	var lines: Array = []
	lines.append(str(story.chapter(story.current).get("outcome", "")))
	lines.append_array(story.chapter(story.current).get("outcome_lines", []))
	# 收尾幕的节拍接在章节结尾：这一幕（守卫战）改变了什么，在这里收束。
	lines.append_array(act_after_lines(director.act_index))
	lines.append_array(act_after_variants(director.act_index))
	if not outcome.messages.is_empty():
		lines.append("本章写入：" + "、".join(outcome.messages))
	ui.card("章节完成", director.objective_text(), func():
		ui.dialogue(story.title_of(story.current), lines, after_chapter_outcome))

func after_chapter_outcome() -> void:
	if state == "quitting": return
	if story.has_choice(story.current):
		reopen_choice()
		return
	advance_story()

## 抉择面板重画：选项由旗标条件实时过滤，重画不会重复应用效果。
func reopen_choice() -> void:
	state = "choice"
	var choice_data: Dictionary = story.chapter(story.current).get("choice", {})
	ui.choice(str(choice_data.get("prompt", "选择")), story.options_for(story.current), choose_story_option)

func choose_story_option(option_id: String) -> void:
	if state != "choice": return
	var outcome: Dictionary = story.choose(story.current, option_id, {"ally_alive": has_ally()})
	if outcome.is_empty(): return
	achieve("choice_made", {"choice_id": option_id, "chapter_id": story.current, "route": story.route_of(story.current)})
	drain_story_achievements()
	apply_rewards(outcome.rewards)
	if not outcome.messages.is_empty():
		ui.toast("写入旗标：" + "、".join(outcome.messages))
	advance_story()

func advance_story() -> void:
	var result: Dictionary = story.advance(story.current)
	if not result.ending.is_empty():
		show_ending(result.ending)
		return
	if str(result.next) != "":
		begin_chapter(str(result.next))
		return
	show_ending({})

func show_ending(ending_data: Dictionary) -> void:
	if depth_enabled: run_save.retire(self)
	state = "ending"
	var persist_keys: Array = []
	for item in story.ledger(true):
		persist_keys.append(item.id)
	var fresh_echoes: Array = archive.record_echoes(persist_keys)
	for echo_id in fresh_echoes:
		achieve("echo_written", {"echo_id": str(echo_id)})
	if not ending_data.is_empty():
		archive.record_ending(str(ending_data.get("id", "")))
		archive.record(true, 0)
		achieve("ending_seen", {"ending_id": str(ending_data.get("id", "")), "kind": str(ending_data.get("kind", "")), "route": story.route})
	drain_story_achievements()
	audio.play_music("depth_ending" if depth_enabled else "ambient")
	var tragic := str(ending_data.get("kind", "")) == "tragedy"
	audio.play_sfx("defeat" if tragic else "victory", -3, 0.2)
	last_ending = ending_data
	render_ending()

## 结局页重画：只画界面，不做任何结算。
## 从结局页开章节图再返回时走这里，因此不会重复写结局、回响或成就。
func render_ending() -> void:
	state = "ending"
	var ending_data := last_ending
	if ending_data.is_empty():
		ending_data = {"title": "长夜未尽", "subtitle": "停顿", "text": "这一局的路径没有收束成结局，故事停在这里。", "coda": "可以换一组抉择再走一次。"}
	var buttons: Array = [
		{"label": "重走这条线 · 换一组抉择", "callback": restart_chronicle},
		{"label": "切换角色 · 看另一条线", "callback": show_menu},
		{"label": "查看章节图 · 因果账本", "callback": show_map}
	]
	ui.ending(ending_data, story.ledger(), story.relation_snapshot(), buttons)

## 测试与调试用：把当前章节流程干净结束（不写旗标），回到可继续的状态。
func quit_flow() -> void:
	if state in ["quitting", "menu"]: return
	state = "menu"

func has_ally() -> bool:
	return is_instance_valid(ally) and not ally.dead

## 同伴指令：跟随 ⇄ 守护。守护目标解析顺序：主灯（灯芯）→ 最近的次灯 → 玩家按下指令时所在的位置。
## 没有同伴时这是完全的空操作：不改状态、不弹提示、不消耗任何东西。
func toggle_ally_order() -> bool:
	if not has_ally():
		return false
	if ally_order == "follow":
		ally_order = "guard"
		ally_guard_used = true
		if is_instance_valid(beacon):
			ally_guard_kind = "beacon"
			ally_guard_point = beacon.position + Vector2(0, 52)
		elif is_instance_valid(lamp_chain) and lamp_chain.count() > 0:
			var lamp: Node2D = lamp_chain.nearest_lamp(player.position)
			ally_guard_kind = "lamp"
			ally_guard_point = lamp.position + Vector2(0, 44)
		else:
			ally_guard_kind = "point"
			ally_guard_point = player.position
		ally.set_order("guard", ally_guard_point)
		var status: Dictionary = ally.guard_status(self)
		var binding := Keymap.label_for("ally_order")
		var recall := "（%s 收回）" % binding if not binding.is_empty() else ""
		ui.toast("%s：守护%s · %s%s" % [ally.title, guard_label(), "已就位" if status.get("arrived", false) else "未就位", recall])
	else:
		ally_order = "follow"
		ally_guard_kind = ""
		ally.set_order("follow", Vector2.ZERO)
		ui.toast("%s改为跟随" % ally.title)
	audio.play_sfx("click", -6)
	return true

func guard_label() -> String:
	match ally_guard_kind:
		"beacon": return "主灯"
		"lamp": return "已选次灯"
		"point": return "下令地点"
	return "已设位置"

## HUD 用：同伴指令状态（没有同伴时返回空串，HUD 不显示这一行）。
func ally_order_text() -> String:
	if not has_ally():
		return ""
	var status: Dictionary = ally.guard_status(self)
	var note := "跟随" if status.is_empty() else "守护%s · %s" % [guard_label(), "已就位" if status.get("arrived", false) else "未就位"]
	var binding := Keymap.label_for("ally_order")
	return "%s：%s%s" % [ally.title, note, "（%s）" % binding if not binding.is_empty() else ""]

## HUD 用：场地机制状态（灯链 / 誓言钟），没有场地机制时为空串。
func field_status_text() -> String:
	return "　·　".join(field_status_parts())

## HUD 场地行：机制一多就塞不下了（v0.6.0 一次加了祭坛、护佑、共鸣、涌潮、恢复预算五项），
## 所以这里按**紧急程度**排序后只取前 3 段，而不是把所有状态拼成一行。
## 排序口径：需要玩家立刻反应的在最前（涌潮预警、祭坛充能），其次是玩家自己设的（同伴指令），
## 然后是"正在吃紧"的资源提示，最后才是持续状态的场地机制。
## tests/dialogue_ui.gd 断言这一行不超过 3 段且单行高度。
func field_status_parts() -> Array[String]:
	var urgent: Array[String] = []
	var actionable: Array[String] = []
	var ambient: Array[String] = []
	var tide := surge_status_text()
	if tide != "":
		urgent.append(tide)
	if is_instance_valid(altar) and altar.status_text() != "":
		urgent.append(altar.status_text())
	var order_text := ally_order_text()
	if order_text != "":
		actionable.append(order_text)
	if recovery != null and recovery.status_text() != "":
		actionable.append(recovery.status_text())
	if is_instance_valid(ward) and ward.status_text() != "":
		ambient.append(ward.status_text())
	if is_instance_valid(lamp_chain) and lamp_chain.status_text() != "":
		ambient.append(lamp_chain.status_text())
	if is_instance_valid(oath_bell) and oath_bell.status_text() != "":
		ambient.append(oath_bell.status_text())
	if map_theme.status_text() != "":
		ambient.append(map_theme.status_text())
	if map_theme.terrain.status_text() != "":
		ambient.append(map_theme.terrain.status_text())
	var result: Array[String] = []
	for group in [urgent, actionable, ambient]:
		for part in group:
			if result.size() >= MAX_FIELD_SEGMENTS:
				return result
			result.append(part)
	return result

## 场地行最多显示几段。取 3 是因为四条 14 号中文在 1184 宽里还能一眼读完，
## 再多就只能靠省略号，反而看不出哪一项在变化。
const MAX_FIELD_SEGMENTS := 3

## HUD 用：本帧的涌潮阶段。
func surge_status_text() -> String:
	match str(director.surge.get("phase", "calm")):
		"warn": return "灰潮将涌 %.1fs" % float(director.surge.get("warn_left", 0.0))
		"surge": return "涌潮 +35%"
		"lull": return "退潮"
	return ""

## HUD 用：角色资源（余温/弩势/灯愿）。
func kit_text() -> String:
	return kit.text()

## HUD 用：本幕的角色资源增益说明（挂在"这一幕改了什么"那一行）。
func kit_act_note() -> String:
	return kit.act_note_text()

## HUD 用：资源行的别名（界面层按语义取名，避免两处叫法不同）。
func kit_resource_text() -> String:
	return kit.text()

## HUD 用：本章机制摘要（常驻一行，不依赖"第一次自動弹过"）。
func mechanic_line() -> String:
	if state in ["menu", "settings", "codex", "credits"]:
		return ""
	return briefing_card_hint()

## 章节结束时的事实快照，供成就条件判定（同一局内不重复结算）。
func chapter_facts() -> Dictionary:
	var facts := {
		"chapter_id": story.current,
		"route": story.route_of(story.current),
		"objective": str(chapter_mission.get("kind", "")),
		"branch": str(story.chapter(story.current).get("branch", "")),
		"beacon_intact": str(chapter_mission.get("kind", "")) == "defend" and not beacon_damaged,
		"blackout_survived": blackout_used,
		"ally_survived": has_ally(),
		# ally_alive 是剧情数据一直使用的键名（on_clear 条件与结局判定都读它），
		# 因此章节结算上下文必须继续提供它，不能只留新的 ally_survived。
		"ally_alive": has_ally(),
		"had_ally": str(chapter_mission.get("ally", "")) != "",
		"ally_guard_used": ally_guard_used
	}
	if is_instance_valid(lamp_chain):
		for key in lamp_chain.facts():
			facts[key] = lamp_chain.facts()[key]
	if is_instance_valid(oath_bell):
		for key in oath_bell.facts():
			facts[key] = oath_bell.facts()[key]
	# BAL-020：祭坛的 facts **此前没被并进来**——它算得对（tests 直接断言过 altar.facts()），
	# 但生产代码从不消费，于是"祭坛已用"这类事实在章节结算上下文里根本不存在。
	# 一旦有人写 `altar_used` 的 on_clear 条件或结局分支，它会**静默永不成立**。
	# 这种"算出来了但没接上"的悬挂接口，靠读代码看不出来——靠 tests/acts.gd 的汇总断言兜底。
	if is_instance_valid(altar):
		for key in altar.facts():
			facts[key] = altar.facts()[key]
	if map_theme != null:
		for key in map_theme.terrain.facts():
			facts[key] = map_theme.terrain.facts()[key]
	for key in map_theme.facts():
		facts[key] = map_theme.facts()[key]
	facts["character_id"] = character_id()
	facts["kit"] = kit.kit
	return facts

func apply_rewards(rewards: Dictionary) -> void:
	if rewards.is_empty(): return
	for key in rewards:
		var value := float(rewards[key])
		match key:
			"hp": player.heal(value)
			"max_hp":
				player.max_hp += value
				player.heal(value)
			"damage": player.damage += value
			"gold": inventory.gold += int(value)
			"speed": player.speed = minf(340, player.speed + value)
			"armor": player.armor = minf(8, player.armor + value)
	effects.text(player.position, "获得成长", Color("86dfcc"))

## 统一事件上报：难度/模式自动带上，其余上下文由调用点补充。
func achieve(event: String, extra: Dictionary = {}) -> Array[String]:
	var context := {"difficulty": director.difficulty, "mode": mode_id()}
	for key in extra:
		context[key] = extra[key]
	var gained: Array = achievements.record(event, context)
	report_unlocks(gained)
	return gained

## 领取剧情数据声明的成就（StoryGraph 只在效果真正应用时才会把它放进队列）。
func drain_story_achievements() -> void:
	var pending: Array = story.take_achievements()
	var gained: Array[String] = []
	for id in pending:
		if achievements.grant(str(id)):
			gained.append(str(id))
	report_unlocks(gained)

## 解锁反馈保持克制：战斗与章节过场里只给一行HUD提示，不做特效爆发、不推进模拟。
func report_unlocks(gained: Array) -> void:
	for id in gained:
		var entry: Dictionary = achievements.definition(str(id))
		if is_instance_valid(ui):
			ui.toast("成就解锁：" + str(entry.get("name", id)))
		if is_instance_valid(effects) and state == "playing":
			effects.text(Vector2(520, 210), "成就：" + str(entry.get("name", id)), Color("ffdf9f"), 19)

# ---------------------------------------------------------------- 旧三幕 / 猎场 / 无尽

func begin_stage(index: int) -> void:
	debrief.reset()
	clear_combat()
	actors.show()
	director.reset_stage(index)
	setup_map_theme(director.current())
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
	# 角色档案里的"谁：台词"整段拆成结构化行：有说话人的行进信息层，其余才是旁白。
	var lines: Array = speaker_lines(personal)
	lines.append({"who": "", "text": director.current().intro.replace("岚", str(profile.name).split(" · ")[0])})
	lines.append({"who": "", "text": "目标：" + director.current().goal})
	ui.dialogue(director.current().name, lines, resume)

## 把"谁：台词"格式的多行文本拆成 {who, text}；拆不出来的整行按旁白处理。
## 只识别行首 1~6 个字且不含中文标点的前缀，避免把"今晚只能选一个："这类句子误判成说话人。
func speaker_lines(block: String) -> Array:
	var result: Array = []
	for raw in block.split("\n", false):
		var line := str(raw).strip_edges()
		if line == "":
			continue
		var cut := line.find("：")
		var head := line.substr(0, cut) if cut > 0 else ""
		if cut > 0 and cut <= 6 and not head.contains("，") and not head.contains("。") and not head.contains("！"):
			result.append({"who": head, "text": line.substr(cut + 1)})
		else:
			result.append({"who": "", "text": line})
	return result

func resume() -> void:
	# 只允许从“等待玩家确认”的状态回到战斗，避免过场/结算被误跳过。
	if not state in ["story", "paused", "build", "upgrade", "relic"]: return
	if ui.map_open(): return
	if ui.playing_dialogue():
		ui.skip_dialogue()
		return
	# 机制说明还开着时 resume 只负责关掉它：说明关闭后的回调会再走一次 resume，
	# 这样"说明还没读完就按继续"不会跳过战斗准备。
	if ui.briefing_open():
		ui.skip_briefing()
		return
	state = "playing"
	audio.play_music("depth_battle" if depth_enabled else "battle")
	ui.panel.hide()
	if depth_enabled and director.act_elapsed<1: run_save.checkpoint(self)
	if player.xp >= player.xp_needed(): level_up()

# ---------------------------------------------------------------- 调试侧边栏（仅测试）

## 打开调试侧边栏：暂停整棵场景树（Tween/动画/模拟一起停），这样剧情卡与战斗都不会在调试期间继续。
## 关闭由侧边栏自己做（它是 PROCESS_MODE_ALWAYS，暂停时仍能接收 F12/Esc）。
func open_debug_overlay() -> void:
	if not Storage.developer_enabled() or state == "quitting" or debug_overlay: return
	debug_overlay = true
	ui.show_debug()
	get_tree().paused = true

## 关闭遮罩并恢复运行；state 从未被改动，因此关闭后回到打开前的状态。
func leave_debug_overlay() -> void:
	if not debug_overlay: return
	debug_overlay = false
	ui.hide_debug()
	get_tree().paused = false

## 调试用：把游戏强制归位到可战斗状态（清理面板/转场/对话后直接进入 playing）。
## 正常流程不会调用它，避免绕过剧情与结算的状态机。
func force_play_state() -> void:
	if state == "quitting": return
	ui.cancel_transient()
	state = "playing"
	audio.play_music("battle")
	if player.xp >= player.xp_needed(): level_up()

## 调试用：只清空敌人与弹丸，保留灯芯/次灯/同伴等场地对象。
func clear_combat_enemies() -> void:
	for enemy in enemies.duplicate():
		actors.remove_child(enemy)
		enemy.queue_free()
	enemies.clear()
	combat.projectiles.clear()
	grid.rebuild(enemies)

func _unhandled_key_input(event: InputEvent) -> void:
	handle_action_input(event)

func handle_action_input(event: InputEvent) -> void:
	if debug_overlay: return
	if not Engine.is_editor_hint() and not event.is_echo() and handle_charge_input(event): return
	if Engine.is_editor_hint() or not event.is_pressed() or event.is_echo(): return
	if event.is_action_pressed("debug_menu"):
		open_debug_overlay()
		return
	# F1 必须排在"遮罩已打开就直接返回"之前：否则教程打开后就再也关不掉了
	# （返回分支会先吃掉这个按键，玩家只能去点关闭按钮）。
	if event.is_action_pressed("help"):
		if ui.help_open(): close_help()
		else: show_help()
		return
	if depth_enabled and event.is_action_pressed("backpack"):
		if state == "equipment": EquipmentPage.close(self)
		elif state in ["playing","paused","rest","shop","build"]: EquipmentPage.open(self,state)
		return
	if ui.map_open() or ui.achievements_open() or ui.briefing_open() or ui.help_open(): return
	if ui.playing_dialogue(): return
	# H：随时重看本章机制说明（战斗中打开会冻结模拟，关掉后原样继续）。
	if event.is_action_pressed("briefing") and state in ["playing", "paused", "intermission"]:
		show_chapter_briefing()
		return
	if event.is_action_pressed("pause") and state in ["playing", "paused", "equipment", "shop", "build"]:
		match state:
			"playing": open_pause_menu()
			"paused": resume()
			"equipment": EquipmentPage.close(self)
			"shop": return_from_shop()
			"build": close_build()
		return
	if state == "upgrade" and event is InputEventKey and event.keycode in [KEY_1, KEY_2, KEY_3]:
		choose_upgrade(int(event.keycode - KEY_1))
	# 休整面板与升级面板一样支持数字键，长章节里可以一路 1/2/3 选下去。
	if state == "rest" and (not first_watch_active() or first_watch_rest_expanded) and event is InputEventKey and event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4]:
		var pick := int(event.keycode - KEY_1)
		if pick < rest_offers.size():
			choose_rest(pick)
	if state == "choice" and event is InputEventKey and event.keycode in [KEY_1, KEY_2, KEY_3]:
		var options: Array = story.options_for(story.current)
		var picked := int(event.keycode - KEY_1)
		if picked >= 0 and picked < options.size():
			choose_story_option(str(options[picked].id))
	if event.is_action_pressed("chapter_map") and state in ["playing", "paused"]:
		show_map()
	if event.is_action_pressed("build"):
		if state == "playing":
			show_build()
			return
		elif state == "build":
			close_build()
			return
	if state == "playing":
		if depth_enabled:
			if event.is_action_pressed("weapon_switch"):
				if campaign_world.switch_allowed(): weapons.swap(self)
				else: ui.toast("本幕武器封印：完成地图目标后解除。")
			if event.is_action_pressed("interact"):
				player.interact_pose=.4
				expedition.interact(self)
			if state != "playing": return
		for slot_index in range(2):
			var action: String = items.action_for_slot(slot_index)
			if not action.is_empty() and InputMap.has_action(action) and event.is_action_pressed(action):
				items.use_slot(self, slot_index)
				if state != "playing": return
		if event.is_action_pressed("ally_order"): toggle_ally_order()
		if event.is_action_pressed("pattern"): player.shot_pattern = player.unlocked_patterns[(player.unlocked_patterns.find(player.shot_pattern) + 1) % player.unlocked_patterns.size()]
		for id in ["heal", "barrier", "bomb"]:
			if event.is_action_pressed(id): inventory.use_supply(id, self)
		if event.is_action_pressed("dash") and player.dash():
			effects.burst(player.position, Color("ffcf86"), 10)
			audio.play_sfx("dash", -5)
			if depth_enabled: weapons.on_dash(self)
			if player.dash_burst: combat.explode(self, player.position, 95, player.damage * 0.9, true)
		if event.is_action_pressed("skill"): use_skill()

func use_skill() -> bool:
	if state != "playing" or player.skill_cd > 0 or player.dead: return false
	audio.play_sfx("skill", -5, 0.3, 0.8)
	player.skill_cd = player.skill_interval
	player.cast_pose = 0.4
	player.attack_pose = 0.3
	# 角色资源循环：技能消耗全部资源，消耗量决定强度（0 也能放，只是最小效果）。
	var spent: float = kit.spend_all()
	combat.cast_skill(self, spent)
	if spent > 0.0:
		achieve("kit_spent", {"kit": kit.kit, "spent": spent, "character_id": character_id()})
	return true

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint() or state == "quitting": return
	if state == "playing": simulate(dt)
	else: charged_attack.cancel()
	# actors 混装 ActorBase 与场地对象（灯芯/次灯/誓言钟/守卫引用）：遍历必须做类型判断，禁止属性探测。
	# 非模拟帧冻结 ActorBase 动画，恢复模拟时还原播放速度；场地对象没有动画接口，不受影响。
	# 背景：v0.3.0 的 `actor.animation` 属性探测在守灯章节每帧抛 SCRIPT ERROR，并让本函数提前返回
	# （HUD/视野/重绘全部停摆）。修复走 ActorBase 的显式接口，v0.4 起由 tests/runtime.gd 与
	# tests/runtime_freeze.gd 双重回归。
	var animation_frozen := state != "playing" or developer_tools.enabled("freeze")
	# 动画可在同一冻结状态中被替换，不能只在状态切换时约束。容器受敌人预算限制。
	for actor in actors.get_children():
		if actor is ActorBase: actor.set_animation_frozen(animation_frozen)
	var ui_start:=Time.get_ticks_usec()
	ui.refresh()
	diagnostics.mark("ui",ui_start)
	if state!="playing": audio.update_context(self,"state_transition")
	vision.refresh(self)
	view.queue_redraw()
	depth_view.queue_redraw()
	depth_ground.queue_redraw()
	# 注意：受光层不在这里重绘。它自己走 `_process`（见 ground_light.gd 的注释）——
	# 挂在这里的话，截图脚本 `set_physics_process(false)` 一冻结，它就永远不画。

func simulate(dt: float) -> void:
	var started:=Time.get_ticks_usec()
	_simulate(dt)
	diagnostics.finish(started,self)

func _simulate(dt: float) -> void:
	if state != "playing": return
	developer_tools.tick()
	if developer_tools.enabled("freeze"): return
	if debug.session_active: dt*=developer_tools.speed
	charged_attack.tick(dt,self)
	if depth_enabled and weapons.impact > 0:
		weapons.impact = maxf(0, weapons.impact-dt)
		dt *= .2
	effects.auto_reduce=Engine.get_frames_per_second()>0 and Engine.get_frames_per_second()<preload("res://scripts/systems/runtime_budget.gd").value("lod_particles_from_fps",40)
	audio.pressure=clampf(float(enemies.size())/maxf(1,float(director.current().cap)),0,1)
	music_context_left-=dt
	if music_context_left<=0:
		music_context_left=.25;audio.update_context(self,"simulation_context")
	elapsed += dt
	if depth_enabled:
		campaign_world.tick(dt,self)
		expedition.tick(dt,self)
		if state != "playing": return
		discovery.tick(dt,archive.persist and not debug.session_active)
		var reaction_start:=Time.get_ticks_usec()
		weapons.tick(dt,self)
		diagnostics.mark("weapon_status_reactions",reaction_start)
		if state != "playing": return
	# 人口采样固定 0.5 秒一次（不逐帧记录）。峰值始终记；时间序列只在
	# EMBERWATCH_METRICS=1 时累积，且环形缓冲有上限。
	if depth_enabled: audio_cues.tick(self)
	metrics.sample(dt, self)
	blackout = maxf(0.0, blackout - dt)
	apply_map_to_player()
	var player_before: Vector2=player.position
	player.tick(dt, ARENA, Input.get_vector("move_left", "move_right", "move_up", "move_down"))
	# 玩家同样被障碍物推出（软推挤，不阻挡移动输入）。
	player.position = campaign_world.navigation.resolve(player_before,player.position,player.radius) if depth_enabled else map_theme.resolve(player.position, player.radius)
	var kit_before: float = kit.value
	kit.tick(dt, self)
	if depth_enabled and weapons.owns("last_ember") and player.hp<player.max_hp*.35: kit.value=maxf(kit.value,kit_before)
	kit_near_controlled()
	items.tick(dt, self)
	map_theme.tick(dt, self)
	audio.footsteps(dt, player.velocity.length() > 5, player.dash_time > 0)
	var should_spawn: bool = director.tick(dt)
	if should_spawn and not (depth_enabled and expedition.blocks_spawn()):
		# 一次出怪机会 → 恰好一条终止记录（口径互斥，见 run_metrics.gd）。
		# 三个闸门此前全是静默的，于是「被谁挡住」无从回答。
		metrics.note_spawn_opportunity()
		if threat_count() >= int(director.current().cap):
			metrics.note_spawn("director", Metrics.SPAWN_BLOCKED_SOFT_CAP)
		else:
			var kind: String = spawner.choose_kind(self)
			if kind == "":
				# choose_kind 会写明是配额挡住、预算买不起，还是池子本身为空。
				# 三者是**不同的修法**，所以必须分开记，不能都算成"被挡住"。
				var reason := Metrics.SPAWN_NO_VALID_KIND
				if spawner.last_quota_block != "":
					reason = Metrics.SPAWN_BLOCKED_QUOTA
				elif spawner.last_block == "budget":
					reason = Metrics.SPAWN_BLOCKED_BUDGET
				metrics.note_spawn("director", reason)
			elif spawn_director_batch(kind) > 0:
				metrics.note_spawn("director", Metrics.SPAWN_SUCCESS, kind, spawner.last_combo)
			# 0 表示整批被硬上限或安全落点拦住，批次已记录其原因，
			# 这里不再补记——每次尝试只允许一条终止记录。
	if state != "playing": return
	var ai_start:=Time.get_ticks_usec()
	grid.rebuild(enemies)
	spawner.apply_elite_aura(self)
	for enemy in enemies.duplicate():
		if enemy.dead or developer_tools.enabled("pause_ai"): continue
		var enemy_before: Vector2=enemy.position
		enemy.slow_time = maxf(0, enemy.slow_time - dt)
		# 地图主题对敌人同样生效：风道推动、灰潮圈内迟缓（冰面用速度系数近似）。
		var push: Vector2 = map_theme.push_vector()
		if push != Vector2.ZERO:
			# 敌人同样吃遮风：障碍物对双方是对称的（AGENTS：场地机制不做单方面偏袒）。
			push *= map_theme.wind_shield_at(enemy.position, map_theme.wind_dir)
			enemy.position += push * 0.75 * dt
		if map_theme.speed_multiplier(enemy.position) < 1.0:
			enemy.slow_time = maxf(enemy.slow_time, 0.25)
		if not (depth_enabled and weapons.react.has(enemy,"frozen")): enemy.tick(dt, self)
		if enemy.phase == "approach":
			enemy.position += grid.separation(enemy) * 45 * dt
			enemy.position = enemy.position.clamp(ARENA.position + Vector2.ONE * enemy.radius, ARENA.end - Vector2.ONE * enemy.radius)
		# 交织篇章使用缓存A*与分段扫掠；旧模式保留软推挤作为对照。
		enemy.position = campaign_world.navigation.resolve(enemy_before,enemy.position,enemy.radius) if depth_enabled else map_theme.resolve(enemy.position, enemy.radius)
		if state != "playing": return
	diagnostics.mark("ai_navigation",ai_start)
	if is_instance_valid(beacon):
		beacon.tick(dt)
		damage_beacon(dt)
	if is_instance_valid(lamp_chain):
		lamp_chain.tick(dt, self)
	if is_instance_valid(oath_bell):
		oath_bell.tick(dt, self)
	if is_instance_valid(altar):
		altar.tick(dt, self)
	if state != "playing": return
	# 护佑链每帧从存活敌人重建：不持有持久引用，因此换幕/重开不需要额外清理路径。
	ward.rebuild(self)
	_update_resonance()
	if has_ally():
		ally.tick(dt, self)
	grid.rebuild(enemies)
	if not charged_attack.holding and player.shot_timer <= 0 and (not enemies.is_empty() or director.difficulty != "story"):
		var targeting_start:=Time.get_ticks_usec()
		combat.fire(self)
		diagnostics.mark("target_selection_fire",targeting_start)
		player.shot_timer = weapons.interval(self) if depth_enabled else player.interval
	if player.aura > 0 and player.aura_timer <= 0:
		player.aura_timer = 1.8
		combat.explode(self, player.position, 95 + player.aura * 15, player.aura * 13, true)
		if state != "playing": return
	var projectile_start:=Time.get_ticks_usec()
	combat.tick(dt, self)
	diagnostics.mark("projectiles",projectile_start)
	if state != "playing": return
	var loot_start:=Time.get_ticks_usec()
	var collected: Dictionary = ExperienceGems.collect(gems, player.position, player.magnet, dt)
	if int(collected.count) > 0:
		player.xp += int(collected.xp)
		# 同帧拾取再多结晶也只触发一组反馈，经验值仍逐颗求和。
		effects.burst(player.position, Color("64dfce"), mini(8, 2 + int(collected.count)))
		audio.play_sfx("pickup", -10, 0.08)
	diagnostics.mark("loot",loot_start)
	inventory.tick(dt, self)
	if state != "playing": return
	tick_mission_hazard(dt)
	encounters.tick(dt, self)
	if state != "playing": return
	var vfx_start:=Time.get_ticks_usec()
	effects.tick(dt)
	diagnostics.mark("vfx",vfx_start)
	if player.xp >= player.xp_needed(): level_up()

## 朔的被动（characters.json 写着"贴近被迟缓的敌人或原地站稳都能积攒灯愿"）：
## 上半句从 v0.4.0 起就**没有被任何地方调用过**——`CharacterKit.near_controlled()`
## 只有定义，没有调用点，等于那位角色的被动少了一半。
## 这里按 2.5 秒一次的口径喂给它（与原地积攒同一节奏，避免贴脸时积攒过快）。
const NEAR_CONTROLLED_INTERVAL := 2.5
var near_controlled_timer := 0.0

func kit_near_controlled() -> void:
	if kit.kit != "vow" or not is_instance_valid(player) or player.dead:
		return
	near_controlled_timer -= get_physics_process_delta_time()
	if near_controlled_timer > 0.0:
		return
	for enemy in enemies:
		if enemy.dead or enemy.slow_time <= 0.0:
			continue
		if enemy.position.distance_to(player.position) <= 130.0:
			near_controlled_timer = NEAR_CONTROLLED_INTERVAL
			kit.near_controlled()
			effects.ring(player.position, 34, Color("cc9de5"))
			return

## 守灯任务里，近战单位贴着灯芯持续造成伤害；远程与支援单位仍然盯着玩家。
func damage_beacon(dt: float) -> void:
	if not is_instance_valid(beacon) or beacon.hp <= 0: return
	for enemy in enemies:
		if enemy.dead or not str(enemy.kind) in MELEE_KINDS: continue
		if enemy.position.distance_to(beacon.position) < beacon.radius + enemy.radius:
			beacon.take_damage(enemy.contact_damage * dt * 0.55)
			if not beacon_damaged:
				tutorial_hint("beacon_hurt", "灯芯正在被啃：把贴灯的近战引开或杀掉")
			beacon_damaged = true
			if beacon.hp <= 0: return

## 敌人在守灯任务里的移动焦点。
func enemy_focus(enemy: Node2D) -> Vector2:
	if director.is_chronicle() and str(chapter_mission.get("kind", "")) == "defend" and is_instance_valid(beacon) and beacon.hp > 0:
		if str(enemy.kind) in MELEE_KINDS:
			return beacon.position
	return player.position

func can_begin_attack(actor: Node2D) -> bool:
	# 誓言钟的唱钟窗口与被震退期间，目标不能起手（由誓言钟负责倒计时）。
	if actor.channel > 0.0:
		if not actor.attack_gate_waited:
			actor.attack_gate_waited = true
			metrics.note_attack_blocked(Metrics.ATTACK_BLOCKED_OTHER)
		return false
	var count := 0
	for enemy in enemies:
		if enemy != actor and enemy.phase in ["windup", "charge"]: count += 1
	# 同时蓄力上限由 director.windup_cap() 给出——**两条进度口径分开走**：
	# 长夜纪事按章节位置走难度曲线（基数按难度，每 3 章 +1，硬顶 4）；
	# 旧三幕/猎场/无尽按幕序号走它们原有的 2/3/4 阶梯（事故 BAL-013 的修复）。
	# 这条上限本来是"不许无预警齐射"的公平护栏，但它顺手也把"后期更密集"关掉了；
	# 现在护栏本身随进度放宽，既保留公平底线，又让后期真的更紧。
	#
	# 注意：这是**攻击调度**约束，不是出怪约束。它单独记在 attack_* 里，
	# 绝不出现在 spawn_blocked_* 中——两者回答的是不同问题：
	# 「为什么场上的怪没继续增加」vs「为什么怪很多但攻击压力没上来」。
	var admitted: bool = count < director.windup_cap()
	if admitted:
		actor.attack_gate_waited = false
		# 这里**不**计起手：问许可 ≠ 真的起手。
		# `bomber.gd:14` 在 110px 内每帧都问一次（没有 attack_timer 守卫），
		# 计在这里会把吞吐放大到物理上不可能的值。真正的起手在
		# EnemyBase.begin_windup() 里计数——那是全部蓄力型攻击的唯一咽喉。
	else:
		# 去重：等待中的敌人只上报一次，否则每帧一次会把「排队人数」变成「帧计数」。
		if not actor.attack_gate_waited:
			actor.attack_gate_waited = true
			metrics.note_attack_blocked(Metrics.ATTACK_BLOCKED_CONCURRENCY)
	return admitted

## 预警时长：按难度缩放并夹到公平线下限之上（见 difficulty_curve.windup_seconds）。
func windup_seconds(base: float) -> float:
	return curve.windup_seconds(base, director.difficulty)

## 涌潮预警：加压前给一次可读的预告（HUD 一行 + 音效），不做无声加压。
func on_surge_warning(warn_left: float) -> void:
	if state != "playing":
		return
	ui.toast("灰潮涌上：%.1f 秒后场上压力上升" % maxf(0.0, warn_left))
	audio.play_sfx("warning", -8, 0.3)

## source 区分出怪来源：director / summoner / boss / altar / bell / story / debug。
## **debug 来源不计入平衡统计**——否则固定种子报告会被调试工具污染。
func spawn_enemy(kind: String, elite: bool = false, forced_position: Vector2 = Vector2.INF, hp_scale: float = 1.0, source: String = "director") -> Node2D:
	if depth_enabled and expedition.blocks_spawn() and kind != "boss": return null
	if enemies.size() >= hard_enemy_cap():
		# 全局硬上限是安全护栏，不是难度曲线的一部分：频繁撞到它说明设计或性能有问题。
		if source != "debug":
			metrics.note_spawn(source, Metrics.SPAWN_BLOCKED_HARD_CAP)
		return null
	if not ENEMY_SCRIPTS.has(kind): return null
	if depth_enabled and source=="director" and not elite and kind in ["brute","archer","caster","sentinel"]:
		var row: Dictionary=campaign_balance.act_baseline(story.current,director.act_index)
		elite=rng.randf()<float(row.get("elite_rate",0))
	var enemy: Node2D = ChapterBoss.new() if depth_enabled and kind=="boss" and not campaign_world.boss_entry().is_empty() else ENEMY_SCRIPTS[kind].new()
	var stats: Dictionary = campaign_balance.enemy_stats(kind,self)
	stats.damage = float(stats.damage) * director.damage_scale() * director.mission_damage_scale()
	var texture = textures.get(str(stats.asset), textures.get(str(stats.get("fallback", ""))))
	enemy.setup(kind, stats, texture, float(director.current().scale) * director.hp_scale() * director.mission_hp_scale() * hp_scale, elite)
	if kind == "crawler" and first_watch_active():
		enemy.use_pilot_skin(textures.get("first_watch_crawler"))
	enemy.position = spawner.position_for(self, enemy.radius) if forced_position == Vector2.INF else forced_position
	if depth_enabled:
		enemy.max_hp *= campaign_balance.role_hp_multiplier(kind,director.story_position)
		enemy.hp = enemy.max_hp
	if depth_enabled:
		enemy.navigation=campaign_world.navigation
		enemy.navigation_id=enemy.get_instance_id()
		campaign_world.enemy_modifier(enemy,self)
		enemy.position=campaign_world.navigation.astar.get_point_position(campaign_world.navigation.closest_open(campaign_world.navigation.cell(enemy.position)))
		if enemy is ChapterBoss: enemy.configure_identity(campaign_world.boss_id(),campaign_world.boss_entry(),self)
		var minimum: float=campaign_balance.hp_floor(kind,director.story_position,director.act_index,float(director.MODES[director.difficulty].hp),elite)
		if kind=="boss": minimum*=float(campaign_world.boss_entry().get("hp",1.0))
		enemy.max_hp=maxf(enemy.max_hp,minimum)
		if kind!="boss": enemy.max_hp*=float(campaign_balance.data.get("common_enemy_hp_multiplier",1.0))
		enemy.hp=enemy.max_hp
		if enemy is ChapterBoss: enemy.configure_finale(self)
	diagnostics.note("spawn",{"kind":kind,"population":enemies.size(),"source":source})
	enemy.died.connect(on_enemy_died)
	actors.add_child(enemy)
	enemies.append(enemy)
	if depth_enabled: discovery.observe(kind)
	return enemy

## 一次出怪机会实际放出几只。返回成功数（0 = 一只都没放下，例如撞到硬上限）。
##
## 成群入场（v0.6.0）：后期的一次机会不再只放一只，而是从**同一条边**放一小队。
## 为什么不是"多抽几次 choose_kind"：那样每只都会重新挑边、重新挑种类，
## 读起来是"同时刷了几只"而不是"一队压上来"——队形协同与压迫站位就没了。
## 这里统一决定边与种类，成员只沿该边做**固定间距**偏移。
func spawn_director_batch(kind: String) -> int:
	var capacity := hard_enemy_cap() - enemies.size()
	if capacity <= 0:
		metrics.note_spawn("director", Metrics.SPAWN_BLOCKED_HARD_CAP)
		return 0
	var count := mini(capacity, spawner.batch_size(self, kind))
	var stats := campaign_balance.enemy_stats(kind, self)
	# 可能晋升精英的单位预留其真实放大半径；其余小怪不受影响。
	var could_promote := depth_enabled and kind in ["brute", "archer", "caster", "sentinel"]
	var radius := float(stats.get("radius", 20.0)) * (1.2 if could_promote else 1.0)
	var sites := spawner.squad_sites(self, count, radius)
	if sites.is_empty():
		metrics.note_spawn("director", Metrics.SPAWN_BLOCKED_SPACE)
		return 0
	var spawned := 0
	for site in sites:
		# 首只已过 choose_kind。每个追加成员仍要付费，不能以一只的预算刷四只。
		if spawned > 0:
			if not spawner.can_afford(self, kind) or not spawner.quota_allows(self, kind): break
			if spawner.role_of(self, kind) != "swarm" and threat_count() >= int(director.current().cap): break
		if spawn_enemy(kind, false, site, 1.0, "director") == null: break
		spawned += 1
	return spawned

func spawn_elite() -> void:
	var kinds := ["runner", "brute", "caster", "sentinel"]
	var kind: String = kinds[rng.randi_range(0, kinds.size() - 1)] if director.is_chronicle() else ("runner" if director.index == 0 else "brute")
	spawn_enemy(kind, true)
	effects.text(Vector2(540, 170), "精英灰影出现", Color("ffcf86"))

## 章节事件：一波指定敌群。
func spawn_wave(pool: Array, count: int, text: String) -> void:
	if state != "playing": return
	for i in range(count):
		if enemies.size() >= hard_enemy_cap(): break
		var kind := str(pool[rng.randi_range(0, maxi(0, pool.size() - 1))]) if not pool.is_empty() else "crawler"
		spawn_enemy(kind)
	ui.toast(text)
	effects.text(Vector2(540, 176), text, Color("ff9b8d"))

## 幕开始：换场地机关、更新提示。第一幕由章节卡与机制说明交代，不再叠提示。
func on_act_started(index: int, name: String, brief: String) -> void:
	apply_act_environment()
	if state != "playing" or index == 0:
		return
	var line := "第 %d 幕 · %s" % [index + 1, name]
	if brief != "":
		line += " —— " + brief
	ui.toast(line)
	effects.text(Vector2(520, 176), line, Color("ffcf96"), 18)
	audio.play_sfx("warning", -11, 0.25)

## 幕的场地机关切换：地图主题、周期落焰、角色资源增益每幕都可以不同。
## 灯芯与次灯是章节级的场上对象，不在幕间重建 —— 中途换对象正是 AGENTS.md 里
## 反复出问题的那类清理路径，收益也小于风险。
func apply_act_environment() -> void:
	debrief.reset()
	if depth_enabled:
		expedition.setup(director.act_index)
		weapons.clear_field()
		if expedition.blocks_spawn(): clear_combat_enemies()
	var act: Dictionary = director.current_act()
	setup_map_theme({"map": str(act.get("map", chapter_mission.get("map", "")))})
	hazard_timer = HAZARD_FIRST
	kit.set_act_modifier(act.get("kit", {}))
	metrics.begin_act(director.act_index)
	reset_act_field(act)
	# 每幕恢复预算：进入新的一幕就按**当前**最大生命重算并回满。
	# 放在这里而不是 begin_chapter，是因为 max_hp 会在幕间休整/升级后变高，
	# 只在章节开头算一次会让后面几幕的预算按旧上限缩水。
	if recovery != null and is_instance_valid(player):
		var baseline: Dictionary=campaign_balance.act_baseline(story.current,director.act_index) if depth_enabled else {}
		var drops: Dictionary=baseline.get("drop_budget",{})
		ExperienceGems.MAX_GEMS=mini(preload("res://scripts/systems/runtime_budget.gd").value("gems",180),int(drops.get("gems",180)))
		ExperienceGems.trim_budget(gems)
		inventory.carry_cap=clampi(int(drops.get("supplies_each",3)),1,3)
		var fractions: Dictionary=baseline.get("recovery_fraction",{})
		recovery.begin_act(float(fractions.get(director.difficulty,curve.recovery_fraction(director.difficulty))), player.max_hp, director.act_index)
	campaign_world.setup_act(self)
	if depth_enabled:
		for enemy in enemies: enemy.navigation=campaign_world.navigation

## 幕切换时的现场复位。三件事必须做，否则后面几幕会卡住或变成"已经赢过一遍"：
##  1 守卫：上一幕的守卫引用要清空，避免被当成"本幕守卫已经倒下"；
##  2 决斗目标：目标可能在前面几幕就被打死了，决斗幕必须重新立一个，
##    否则 objective_met() 永远等不到 target_down，章节会卡在 act_clear 之前的死状态；
##  3 灯芯：幕间是休整时间，灯芯修回满血——否则六幕下来它必碎，守灯幕变成必败。
func reset_act_field(act: Dictionary) -> void:
	warden = null
	if str(act.get("kind", "")) == "duel" and not (is_instance_valid(duel_target) and not duel_target.dead):
		spawn_duel_target()
	if is_instance_valid(beacon):
		beacon.hp = beacon.max_hp

## 重新立一个决斗目标（章节里声明了 target 才有意义）。
func spawn_duel_target() -> void:
	var target: Dictionary = chapter_mission.get("target", {})
	if target.is_empty():
		return
	duel_target = spawn_enemy(str(target.get("kind", "brute")), true, Vector2.INF, float(target.get("hp_scale", 2.0)))
	if duel_target == null:
		return
	if is_instance_valid(oath_bell):
		oath_bell.bind_target(duel_target)
	duel_target.contact_damage *= 1.1
	effects.text(duel_target.position - Vector2(0, 80), str(target.get("name", "目标")), Color("ff9b8d"))

## 一幕达成：插入休整三选一，玩家选完再进下一幕。
func on_act_finished(index: int, name: String) -> void:
	if state != "playing":
		return
	state = "rest"
	audio.play_music("ambient")
	audio.play_sfx("victory", -8, 0.25)
	rest_offers = rests.roll(data.rests, rng, int(data.rests.get("offers", 3)), self)
	if depth_enabled:
		var risk: Dictionary=rests.risk_offer(data.rests,rng)
		if not risk.is_empty(): rest_offers.append(risk)
	show_rest_panel(index, name)
	# 只有真正完成一幕时建立休整检查点；重画和读档不旋转备份。
	if depth_enabled: run_save.checkpoint(self, true)

## 从行商返回时重画同一组候选，避免重复抽奖和重复推进幕。
func show_rest_panel(index: int, name: String, expanded := false) -> void:
	if depth_enabled: audio.play_music("depth_rest")
	state = "rest"
	var pilot := first_watch_active()
	first_watch_rest_expanded = pilot and expanded
	ui.display("幕间休整 · 第 %d/%d 幕完成" % [index + 1, director.act_count()],
		"刚打完：%s · 本章还剩 %d 幕" % [name, director.act_count() - index - 1])
	var acts := director.acts()
	if pilot and not first_watch_rest_expanded:
		if index + 1 < acts.size():
			var next: Dictionary = acts[index + 1]
			ui.section("下一幕 · " + str(next.get("name", "前路")))
			ui.label(str(next.get("brief", director.objective_for_act(next))))
		ui.button("查看休整奖励、补给与行囊", show_rest_panel.bind(index, name, true))
		var onward: Button = ui.button("继续守夜 · 不取本次休整奖励", choose_rest.bind(-1), true)
		ui.settle_panel()
		onward.grab_focus()
		return
	if pilot: ui.button("收起休整详情", show_rest_panel.bind(index, name, false))
	if index + 1 < acts.size():
		var next_act: Dictionary = acts[index + 1]
		ui.section("探路手记 · 下一幕")
		ui.label("%s　｜　%s" % [str(next_act.get("name", "前路")), director.objective_for_act(next_act)])
		var order := Expedition.scout_order(index + 1) if depth_enabled else ""
		if order != "": ui.subtitle(order)
		if str(next_act.get("hazard", director.mission.get("hazard", "none"))) == "ashfall": ui.subtitle("落焰天气 · 地面亮圈出现后离开落点。")
		if str(next_act.get("warden_kind", "none")) != "none": ui.subtitle("守卫会在目标完成后现身，保留一份应急补给。")
	# 这一幕改变了什么：数据里的 act.after / act.after_if。只读，不写旗标。
	var beats := selected_rest_lines(index)
	if not beats.is_empty():
		ui.section("这一幕改变了什么（可直接跳过）")
		for line in beats:
			ui.speaker_line(str(line.get("who", "")), str(line.get("text", "")))
	ui.section("选一项带进下一幕 · 风险选择会支付代价" if depth_enabled else "选一项带进下一幕")
	for i in range(rest_offers.size()):
		var offer: Dictionary = rest_offers[i]
		var preview := rest_preview(offer)
		var choice_button=ui.button("%d  %s\n%s\n%s" % [i + 1, str(offer.get("name", "")), str(offer.get("detail", "")), preview], choose_rest.bind(i))
		choice_button.disabled=not rests.can_afford(self,offer)
	if depth_enabled and has_ally():
		var aid := AllyAid.quote(self)
		var aid_text := str(aid.block)
		if aid_text.is_empty():
			aid_text = "生命 %s → %s · 回复 %s；不动储备" % [Sheet.format_value("heal", float(aid.before)), Sheet.format_value("heal", float(aid.after)), ally_aid_amount(float(aid.amount))]
		var aid_button := ui.button("给%s包扎 · 用一份随身回复药，替代本幕奖励\n%s" % [str(ally.title), aid_text], choose_ally_aid.bind(rest_offers))
		aid_button.disabled = not str(aid.block).is_empty()
	if depth_enabled:
		ui.action_row([{"label":"行商 · %d灰币"%inventory.gold,"callback":visit_shop},{"label":"整理行囊","callback":EquipmentPage.open.bind(self,"rest")},{"label":"跳过奖励 · 继续","callback":choose_rest.bind(-1)}])
	else:
		ui.button("拜访行商 · 花费灰币补给（持有%d）" % inventory.gold, visit_shop)
		ui.button("什么都不要 · 直接继续", choose_rest.bind(-1))

## 休整展示只保留所选主角；剧情原始数据与旗标不变。
func selected_rest_lines(index: int) -> Array:
	var name: String=str(data.characters[selected_character].name).split(" · ")[0]
	var all_lines := act_after_lines(index)
	all_lines.append_array(act_after_variants(index))
	return all_lines.filter(func(line): return str(line.get("who",""))==name)

## 取某一幕"打完之后"的剧情节拍。只读数据，不写旗标、不改关系，
## 因此不可能影响九种结局的可达性（tests/acts.gd 会断言这一点）。
func act_after_lines(index: int) -> Array:
	var acts: Array = director.acts()
	if index < 0 or index >= acts.size():
		return []
	var result: Array = []
	for line in (acts[index] as Dictionary).get("after", []):
		if line is Dictionary:
			result.append(line)
	return result

## 条件变体：只有做过对应抉择的玩家才会读到（条件语法与章节图一致）。
func act_after_variants(index: int) -> Array:
	var acts: Array = director.acts()
	if index < 0 or index >= acts.size():
		return []
	var result: Array = []
	for variant in (acts[index] as Dictionary).get("after_if", []):
		if variant is Dictionary and story.test(variant.get("if", {})):
			for line in variant.get("lines_add", []):
				if line is Dictionary:
					result.append(line)
	return result

## 休整选项的"当前 → 之后"预览：与升级面板一样，选择前先看到数值变化。
func rest_preview(offer: Dictionary) -> String:
	var effects: Dictionary = offer.get("effects", {})
	var parts: Array[String] = []
	for key in effects:
		var value := float(effects[key])
		match str(key):
			"hp_cost_fraction": parts.append("支付生命 %d"%ceili(player.max_hp*value))
			"armor_cost": parts.append("护甲 %d → %d"%[int(player.armor),int(player.armor-value)])
			"heal_fraction":
				# 预览必须反映恢复预算：否则玩家会看到"生命 40 → 90"却只回了 12 点，
				# 那是"界面在骗人"，比不给预览更糟。
				var wanted: float = minf(player.max_hp * value, player.max_hp - player.hp)
				var allowed: float = wanted
				if health_gate_active():
					allowed = minf(wanted * (.75 if depth_enabled and weapons.owns("cold_blood") else 1.0), recovery.remaining())
				parts.append("生命 %d → %d" % [ceili(player.hp), ceili(player.hp + maxf(0.0, allowed))])
			"max_hp":
				parts.append("生命上限 %d → %d" % [roundi(player.max_hp), roundi(player.max_hp + value)])
			"damage":
				parts.append("伤害 %d → %d" % [roundi(player.damage), roundi(player.damage + value)])
			"speed":
				parts.append("移速 %d → %d" % [roundi(player.speed), roundi(maxf(player.speed, minf(340.0, player.speed + value)))])
			"armor":
				parts.append("护甲 %d → %d" % [roundi(player.armor), roundi(maxf(player.armor, minf(8.0, player.armor + value)))])
			"gold":
				parts.append("灰币 %d → %d" % [inventory.gold, inventory.gold + int(value)])
			"resource_max":
				parts.append("%s上限 %d → %d" % [kit.resource_name, roundi(kit.resource_max), roundi(kit.resource_max * (1.0 + value / 100.0))])
			"supply":
				var split := Vector3i.ZERO
				for item_id in ["heal", "barrier", "bomb"]:
					split += inventory.stock_split(item_id, int(value))
				parts.append("随身 +%d 份 · 储备 +%d 份" % [split.x, split.y])
				if split.z > 0: parts.append("溢出折为 %d 灰币" % (split.z * Inventory.SALVAGE_GOLD))
			"ally_heal_fraction":
				if has_ally():
					parts.append("同伴生命 %d → %d" % [ceili(ally.hp), ceili(minf(ally.max_hp, ally.hp + ally.max_hp * value))])
	return "　".join(parts)

## 选择休整（仅 -1 是明确放弃），然后进入下一幕或结算本章。
func choose_rest(index: int) -> void:
	if state != "rest" or index < -1 or index >= rest_offers.size():
		return
	var note := "放弃休整"
	if index >= 0 and index < rest_offers.size():
		if not rests.can_afford(self,rest_offers[index]): return
		note = rests.apply(self, rest_offers[index], data.rests)
	finish_rest(note)

func choose_ally_aid(expected_offers: Array) -> void:
	if state != "rest" or not is_same(expected_offers, rest_offers): return
	var healed := AllyAid.apply(self)
	if healed <= 0.0: return
	finish_rest("%s恢复 %s 生命（用掉一份随身回复药）" % [str(ally.title), ally_aid_amount(healed)])

func ally_aid_amount(healed: float) -> String:
	return "不足 0.1" if healed > 0.0 and healed < 0.1 else Sheet.format_value("heal", healed)

## 休整奖励、包扎或跳过共用单次推进；不追加候选，也不叠发另一份奖励。
func finish_rest(note: String) -> void:
	if state != "rest": return
	rest_offers.clear()
	audio.play_sfx("upgrade", -6, 0.2)
	ui.toast("休整：" + note)
	state = "playing"
	# 离开休整态必须收起休整面板，与 resume() 收暂停/升级面板是同一条规矩。
	# 不收起的话面板会**留在屏幕上而状态已经是 playing**：面板上的按钮与数字键
	# 都只认 state == "rest"，于是它变成一个"看得见、点不动、按键也没反应"的死界面，
	# 而幕其实已经在后台跑起来了——玩家看到的就是界面卡死。
	# 实机截图证据：v0.5.0 第一章第 2/6 幕，面板还停在**第 1 幕**的幕间节拍上，
	# 而 HUD 已经在跑第 2 幕（15/285 秒）。回归见 tests/acts.gd 第 2b 节。
	ui.panel.hide()
	# next_act() 会发 act_started → on_act_started 里已经装配过场地，
	# 这里不再重复调用，避免同一幕装配两次。
	if not director.next_act():
		# 没有下一幕：导演自己会 finish_mission，这里只保证状态不悬空。
		if director.phase == "done":
			return
		chronicle_failed("章节异常", "幕推进失败：没有下一幕但章节没有结算。", "internal")

## 章节场地事件（hazard=ashfall）：周期性落焰，先预警后结算。
## 这是 v0.4.0 就写进章节数据、但一直没有任何系统读取的字段；v0.4.1 才真正接上。
func tick_mission_hazard(dt: float) -> void:
	if str(director.act_value("hazard", "none")) != "ashfall":
		return
	hazard_timer -= dt
	if hazard_timer > 0.0 or encounters.hazards.size() >= 6:
		return
	hazard_timer = HAZARD_INTERVAL
	encounters.queue_warning(player.position + Vector2(rng.randf_range(-150, 150), rng.randf_range(-120, 120)), 72.0, 1.5)
	audio.play_sfx("warning", -12, 0.2)

## 章节事件总入口：wave / blackout / hazard / ember / shout。
func handle_event(event: Dictionary) -> void:
	if state != "playing": return
	var kind := str(event.get("kind", "shout"))
	match kind:
		"wave":
			spawn_wave(event.get("pool", ["crawler"]), int(event.get("count", 3)), str(event.get("text", "灰潮涌动")))
		"blackout":
			blackout = maxf(blackout, float(event.get("duration", 4.0)))
			blackout_used = true
			ui.toast(str(event.get("text", "灰雾收紧视野")))
			audio.play_sfx("warning", -6, 0.3)
		"hazard":
			for i in range(int(event.get("count", 1))):
				if encounters.hazards.size() >= 6: break
				encounters.queue_warning(player.position + Vector2(rng.randf_range(-140, 140), rng.randf_range(-110, 110)), 72.0, 1.3)
			ui.toast(str(event.get("text", "落焰砸下")))
			audio.play_sfx("warning", -5, 0.2)
		"ember":
			for i in range(int(event.get("charges", 1))):
				if inventory.pickups.size() >= 24: break
				inventory.pickups.append({"kind": "heal", "p": player.position + Vector2(rng.randf_range(-160, 160), rng.randf_range(-120, 120))})
			ui.toast(str(event.get("text", "补给落地")))
		_:
			ui.toast(str(event.get("text", "")))

func spawn_boss() -> void:
	var kind := "boss"
	var label := "守卫降临 · 清除全部威胁"
	var hp_scale := 0.75 if director.index == 0 else (1.0 if director.index == 1 else 1.25)
	if director.is_chronicle():
		kind = str(director.current_act().get("warden_kind", chapter_mission.get("warden_kind", "boss")))
		label = "%s 出现" % str(chapter_mission.get("warden_name", "守卫"))
		# 章节数据可以给守卫单独加耐久：v0.4.0 固定 1.0，守卫常常四秒就倒，收尾没有分量。
		hp_scale = float(director.act_value("warden_hp", chapter_mission.get("warden_hp", 1.0)))
	if depth_enabled and not campaign_world.boss_entry().is_empty():
		kind="boss"
		label=str(campaign_world.boss_entry().name)+" 出现"
	warden = spawn_enemy(kind, false, Vector2.INF, hp_scale)
	if warden:
		# 旧三幕按幕序号给 boss 加减耐久；长夜纪事的 index 恒为 0，
		# 若沿用这条分支，终章守卫会被静默削弱 25%。只在旧三幕生效。
		if kind == "boss" and not director.is_chronicle():
			warden.max_hp *= 0.75 if director.index == 0 else (1.0 if director.index == 1 else 1.25)
			warden.hp = warden.max_hp
		if depth_enabled: audio.play_music("depth_boss")
		audio.play_sfx("boss", -3, 0.3, 0.65)
		effects.ring(warden.position, 100, Color("d04f63"))
		effects.text(Vector2(510, 170), label, Color("ff9b8d"))
		ui.toast(label + " · " + str(chapter_mission.get("warden_name", "")) if director.is_chronicle() else label)

## 升级项里带有角色专属效果时，写回角色循环的参数（数据驱动，不写死具体升级 id）。
func apply_character_upgrade(effects: Dictionary) -> void:
	if effects.is_empty():
		return
	for key in effects:
		match str(key):
			"resource_max":
				kit.resource_max = maxf(1.0, kit.resource_max + float(effects[key]))
			"kit_decay":
				kit.params["decay"] = maxf(1.0, float(kit.params.get("decay", 4.0)) + float(effects[key]))
			"gain_interval":
				kit.params["gain_interval"] = maxf(0.8, float(kit.params.get("gain_interval", 2.5)) + float(effects[key]))
			"long_range":
				kit.params["long_range"] = maxf(120.0, float(kit.params.get("long_range", 320.0)) + float(effects[key]))
			"mark_bonus":
				kit.params["mark_bonus"] = float(kit.params.get("mark_bonus", 1.15)) + float(effects[key])
			"skill_power":
				player.skill_power = float(player.skill_power) + float(effects[key])
			"shield_per_vow":
				player.shield_per_vow = int(effects[key])
			_: pass

func on_enemy_died(enemy: Node2D) -> void:
	if depth_enabled:
		if enemy.elite:
			cargo.award(self,"灰烬碎片",1)
			if kills%7==0: cargo.award(self,"灯库钥匙",1)
		if enemy.affix=="volatile" and encounters.hazards.size()<6:
			encounters.queue_warning(enemy.position, 65.0, 1.5)
			ui.toast("爆燃异变：尸体位置1.5秒后爆炸，离开红圈。")
		discovery.observe(str(enemy.kind),true)
		weapons.seen = discovery.kills.duplicate()
	inventory.on_kill(self, enemy)
	achieve("enemy_killed", {"enemy_kind": str(enemy.kind)})
	if enemy.elite:
		achieve("elite_killed", {"enemy_kind": str(enemy.kind)})
	if director.run_mode == "hunt": enemy.xp_value *= 2
	audio.play_sfx("kill", -9, 0.08)
	# 连杀合并（v0.6.0）：这里只**累加**，合并反馈由 EffectsSystem 按窗口播出一次。
	# 后期一次涌潮能同时死十几只，逐个播完整死亡特效既糊又卡。
	if depth_enabled:
		effects.death_echo(enemy)
		if enemy is ChapterBoss: achieve("chapter_boss_defeated",{"identity":enemy.identity})
	effects.note_kill(enemy.position, enemy.elite)
	kills += 1
	director.kills += 1
	kit.on_kill(self)
	effects.burst(enemy.position, enemy.fallback_color, 18 if enemy.elite or enemy.kind == "boss" else 8)
	ExperienceGems.deposit(gems, enemy.position, enemy.xp_value)
	var was_duel: bool = enemy == duel_target
	var was_warden: bool = enemy == warden
	enemies.erase(enemy)
	enemy.queue_free()
	if was_duel:
		duel_target = null
		effects.text(Vector2(540, 186), "目标倒下", Color("ffdf9f"))
	if was_warden:
		warden = null
		if director.is_chronicle():
			director.mark_warden_down()
			return
	if enemy.kind == "boss" and not director.is_chronicle():
		stage_cleared()
		return
	if was_duel:
		director.mark_target_down()

func on_player_died(_actor: Node2D) -> void:
	if depth_enabled: run_save.retire(self)
	if director.is_chronicle():
		chronicle_failed("火种暂熄", "生命耗尽，本章未完成。")
		return
	finish(false)

func stage_cleared() -> void:
	achieve("stage_cleared")
	archive.remember("%s:%s" % [character_id(), director.current().id])
	if director.run_mode == "endless" and director.index == data.stages.size() - 1:
		director.cycle += 1
		achieve("endless_cycle", {"cycle": director.cycle})
		archive.record(false, director.cycle + 1)
		player.heal(45)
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
	show_stage_intermission()

## 从行商返回只重画选择，不重复结算经验、成就或胜利音效。
func show_stage_intermission() -> void:
	state = "intermission"
	ui.display("灯火重燃", director.current().outro.replace("岚", str(data.characters[selected_character].name).split(" · ")[0]) + "\n\n幕间选择：下一幕会保留当前构筑。")
	ui.button("守护故城 · 回复 45 生命", choose_story.bind("protect"))
	ui.button("追索真相 · 弹丸伤害 +8", choose_story.bind("seek"))
	ui.button("拜访行商 · 花费灰币补给（持有%d）" % inventory.gold, visit_shop)

func choose_story(choice: String) -> void:
	if state != "intermission": return
	choices.append(choice)
	if choice == "protect": player.heal(45)
	else: player.damage += 8
	begin_stage(director.index + 1)

func level_up() -> void:
	player.xp -= player.xp_needed()
	player.level += 1
	audio.play_sfx("upgrade", -5, 0.3)
	if depth_enabled and player.level % 5 != 0:
		player.damage += 1
		effects.text(player.position,"成长 +1 · Lv.%d" % player.level,Color("95dccc"))
		return
	upgrades.roll(data.upgrades, player, rng, character_id())
	reopen_upgrade()

## 升级面板重画：候选已经由 upgrades.roll 抽好并存在 upgrades.offers 里，
## 重画不会重新抽卡，也不会改变玩家看到的三选一。
func upgrade_offer_available(offer: Dictionary) -> bool:
	var owner := str(offer.get("for", ""))
	return (owner.is_empty() or owner == character_id()) and upgrades.eligible(offer, player)

func reopen_upgrade() -> void:
	state = "upgrade"
	ui.display("余烬觉醒 · Lv.%d" % player.level, "选项显示当前构筑下的变化。按对应数字或点击按钮。")
	var available := 0
	for i in range(upgrades.offers.size()):
		var offer: Dictionary = upgrades.offers[i]
		var can_choose := upgrade_offer_available(offer)
		var preview: String = Sheet.upgrade_preview(self, offer) if can_choose else "无法选择：不适用于当前角色，或已解锁／达到上限。"
		var button := ui.button("%d  %s\n%s\n%s" % [i + 1, offer.name, offer.description, preview], choose_upgrade.bind(i))
		button.disabled = not can_choose
		if can_choose: available += 1
	if available == 0:
		ui.button("无可选强化 · 继续", resume)

func choose_upgrade(index: int) -> void:
	if state != "upgrade" or index < 0 or index >= upgrades.offers.size(): return
	var offer: Dictionary = upgrades.offers[index]
	# 键盘与点击同一资格判断；不消耗选择、不重抽。
	if not upgrade_offer_available(offer): return
	player.apply_upgrade(str(offer.id))
	# 角色专属效果由数据声明，写回角色循环参数（不写死升级 id）。
	apply_character_upgrade(offer.get("effects", {}))
	resume()

func finish(won: bool) -> void:
	if state in ["won", "lost", "ending"]: return
	last_debrief = {} if won else debrief.snapshot(self, "")
	if won: achieve("run_won")
	archive.record(won, director.cycle + 1 if director.run_mode == "endless" else 0)
	audio.play_music("ambient")
	audio.play_sfx("victory" if won else "defeat", -3, 0.2)
	var ending: String = director.current().outro.replace("岚", str(data.characters[selected_character].name).split(" · ")[0]) if won else "灯火暂熄。记住敌人的预警，重新组合祝福再试一次。"
	if won:
		ending += "\n\n" + data.characters[selected_character].ending
	last_result = "won" if won else "lost"
	last_result_title = "长夜破晓" if won else "火种暂熄"
	last_result_text = ending
	render_result()

## 结算/失败页重画：只画界面，不再结算（不重复写档案、不重复发成就）。
func render_result() -> void:
	state = "won" if last_result == "won" else "lost"
	ui.display(last_result_title, last_result_text)
	ui.label("战斗 %d 秒 · 等级 %d · 击败 %d" % [elapsed, player.level, kills])
	if last_result != "won":
		DebriefCard.render(self, last_debrief)
		ui.button("查看角色练习手册", show_help.bind("role_practice"))
	# 行动按钮固定在页脚，与结局页一致：正文长度不该决定按钮在不在第一屏。
	var actions: Array = []
	if last_result == "chronicle_lost":
		actions = [
			{"label": "重燃本章 · 保留旗标与构筑", "callback": restart_chapter},
			{"label": "查看章节图 · 因果账本", "callback": show_map},
			{"label": "返回标题", "callback": show_menu},
		]
	else:
		actions = [
			{"label": "重新守夜", "callback": restart_run.bind(director.difficulty)},
			{"label": "返回标题", "callback": show_menu},
		]
	ui.action_row(actions, actions.size())

func request_quit() -> void:
	if state == "quitting": return
	# 正常退出的原有保存规则按打开帮助前的状态判断。
	if state == "help": close_help()
	if depth_enabled and state in ["playing","paused","rest","shop","build","equipment"]: run_save.save(self)
	state = "quitting"
	discovery.flush(archive.persist and not debug.session_active)
	ui.panel.hide()
	if is_instance_valid(audio):
		audio.shutdown()
		audio.queue_free()
		audio = null
	# 音频混音线程释放播放资源后再退出，避免同步退出残留资源。
	await get_tree().create_timer(1.0).timeout
	get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not Engine.is_editor_hint():
		request_quit()

func on_achievement_unlocked(_definition: Dictionary) -> void:
	# 反馈统一由 report_unlocks 输出，避免同一解锁弹两次。
	pass

func show_relics() -> void:
	state = "relic"
	if depth_enabled:
		show_depth_relics()
		return
	inventory.roll(data.relics, rng, player)
	reopen_relic()

func choose_relic(id: String) -> void:
	if state != "relic" or not inventory.offers.any(func(item): return item.id == id): return
	if not inventory.acquire(id, player): return
	audio.play_sfx("upgrade", -4, 0.2)
	resume()

func decline_relic() -> void:
	if state != "relic": return
	player.heal(20)
	resume()

func show_build() -> void:
	if state not in ["playing", "paused"]: return
	build_return = state
	render_build()

func close_build() -> void:
	if state != "build": return
	if build_return == "paused":
		open_pause_menu()
	else:
		resume()

func render_build() -> void:
	state = "build"
	# 角色完整状态由 CharacterSheet 生成：main 只负责流程，数值展示属于界面层。
	var detail: String = Sheet.sheet_text(self)
	if depth_enabled:
		detail += "\n\n" + weapons.ledger(self)
		ui.display("角色状态 · 守夜回响", "%s 返回；%s 查看行囊。"%[Keymap.label_for("build"),Keymap.label_for("backpack")])
		ui.document(detail)
		ui.button("返回暂停" if build_return == "paused" else "继续守夜", close_build)
		return
	if director.is_chronicle():
		detail += "\n\n本章任务：" + director.objective_text()
		detail += "\n本章变化：" + (str(chapter_mission.get("objective_note", "")) if str(chapter_mission.get("objective_note", "")) != "" else "无")
		detail += "\n因果账本（%d 条旗标）：" % story.ledger().size()
		for item in story.ledger():
			detail += "\n· " + str(item.label)
		detail += "\n本机回响 %d 条 · 已见结局 %d/%d" % [archive.echo_count(), archive.endings.size(), story.meta.get("endings", []).size()]
	ui.display("角色状态 · 因果账本", "%s 关闭；%s 章节图；%s / %s 主动道具；%s / %s / %s 补给（每类最多 3 份）。" % [
		Keymap.label_for("build"), Keymap.label_for("chapter_map"),
		Keymap.label_for("item_1"), Keymap.label_for("item_2"),
		Keymap.label_for("heal"), Keymap.label_for("barrier"), Keymap.label_for("bomb")])
	ui.document(detail)
	ui.button("返回暂停" if build_return == "paused" else "继续守夜", close_build)
	if build_return == "paused":
		ui.button("返回标题", show_menu)

func shop_stock_key(id: String) -> String:
	if director.is_chronicle():
		return "chronicle:%s:%d:%s" % [story.current, director.act_index, id]
	return "%d:%d:%s" % [director.cycle, director.index, id]

## 普通界面入口拒绝上一页残留的导航请求，调试入口仍可显式展示。
func visit_shop() -> void:
	if state in ["rest", "intermission"]:
		show_shop()

func show_shop() -> void:
	if state != "shop":
		shop_return_state = "rest" if state == "rest" else "intermission"
	render_shop()

func render_shop() -> void:
	if depth_enabled: audio.play_music("depth_shop")
	state = "shop"
	if not MerchantQuote.available(self):
		ui.display("行商暂时避开了这条路", "此前隐瞒真相让来客失去信任。完成一次救援后，弥会重新引来行商；当前仍可用储备补给。")
		ui.button("整理行囊与补给", EquipmentPage.open.bind(self,"shop"))
		ui.button("返回休整" if shop_return_state == "rest" else "返回幕间抉择", return_from_shop, true)
		return
	ui.display("行商 · 灰币补给", "持有 %d 灰币；每种补给每幕限购一次，当前携带上限 %d。灰币仅本局有效。" % [inventory.gold, inventory.carry_cap])
	if depth_enabled and expedition.rescued: ui.label("弥的回信带来援助；补给按下列实际价格出售。")
	if depth_enabled and "blood_price" in campaign_world.current_rules:
		ui.label("血价：每笔交易累计一轮首领预警攻击（当前 %d/5）。折扣只适用于补给。" % campaign_world.tolls)
	for id in MerchantQuote.SUPPLY_NAMES:
		var quote := MerchantQuote.supply(self, id)
		var status: String = quote.result if quote.block.is_empty() else quote.block
		var button := ui.button("%s · %d 灰币\n%s" % [MerchantQuote.SUPPLY_NAMES[id], quote.price, status], buy_supply.bind(id))
		button.disabled = not quote.block.is_empty()
	for item in items.purchasable():
		var quote := MerchantQuote.item(self, str(item.id))
		var status: String = quote.result if quote.block.is_empty() else quote.block
		var button := ui.button("%s · %d 灰币\n%s\n%s" % [str(item.name), quote.price, str(item.description), status], buy_item.bind(str(item.id)))
		button.disabled = not quote.block.is_empty()
	ui.button("返回休整" if shop_return_state == "rest" else "返回幕间抉择", return_from_shop, true)

func return_from_shop() -> void:
	if state != "shop": return
	if shop_return_state == "rest":
		show_rest_panel(director.act_index, director.act_name)
	else:
		show_stage_intermission()

## 行商购买主动道具：买下后占用第二个槽位（保留第一个槽的直觉），本局有效。
func buy_item(id: String) -> void:
	if state != "shop": return
	var quote := MerchantQuote.item(self, id)
	if not quote.block.is_empty(): return
	# 不先扣钱；没有实际发放就不收费或产生血价。
	if not items.grant(id): return
	inventory.gold -= int(quote.price)
	if depth_enabled: campaign_world.purchase(self)
	ui.toast("获得道具：%s（%s 使用）" % [str(quote.entry.name), items.key_label_for(id)])
	render_shop()

func supply_price() -> int:
	var price := 9 if depth_enabled and expedition.rescued else 12
	return maxi(1,roundi(price*campaign_world.price_multiplier())) if depth_enabled else price

func buy_supply(id: String) -> void:
	if state != "shop": return
	var quote := MerchantQuote.supply(self, id)
	if not quote.block.is_empty(): return
	inventory.gold -= int(quote.price)
	inventory.supplies[id] += 1
	if depth_enabled: campaign_world.purchase(self)
	shop_stock[quote.stock_key] = true
	render_shop()

func aim_position() -> Vector2:
	# 测试注入坐标与运行时鼠标读取共用一条制导路径。
	return get_global_mouse_position().clamp(ARENA.position, ARENA.end) if aim_override == Vector2.INF else aim_override

## HUD 用的一行目标描述：章节任务与旧三幕共用。
func objective_line() -> String:
	if director.is_chronicle():
		return "%s · %s" % [director.objective_text(), director.progress_text()]
	var stage: Dictionary = director.current()
	if director.boss_active:
		return "击败本幕守卫"
	return "时间 %d/%d 秒 · 击败 %d/%d" % [director.elapsed, stage.duration, director.kills, stage.kills]

func objective_note() -> String:
	if not director.is_chronicle(): return ""
	return str(chapter_mission.get("objective_note", ""))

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
	draw_string(load("res://assets/fonts/NotoSansSC-VF.ttf"), Vector2(48, 82), "余烬守夜人 / 长夜纪事章节图 / F5 开始", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("ffcf86"))

func show_depth_relics() -> void:
	depth_relic_offers.clear()
	var candidates: Array=data.builds.relics.filter(func(e): return not weapons.has_relic(str(e.id)))
	while not candidates.is_empty() and depth_relic_offers.size()<3:
		depth_relic_offers.append(str(candidates.pop_at(rng.randi_range(0,candidates.size()-1)).id))
	reopen_relic()

func reopen_relic() -> void:
	state="relic"
	if not depth_enabled:
		ui.display("封存遗物", "遗物只在本局生效。返回说明不会重抽候选。")
		if inventory.offers.is_empty(): ui.label("本次没有可用遗物。")
		for item in inventory.offers: ui.button(item.name+" — "+item.description,choose_relic.bind(str(item.id)))
		var heal := 0.0 if player.dead else clampf(player.max_hp - player.hp, 0.0, 20.0)
		if health_gate_active(): heal = minf(heal, recovery.remaining())
		ui.button("不取遗物 · 恢复最多 20 生命（当前可恢复 %s）" % Sheet.format_value("heal", heal), decline_relic)
		return
	ui.display("构筑回响", "装备栏 %d/4。装不下先入行囊；行囊里的遗物不生效。可以不选。" % weapons.relics.size())
	if depth_relic_offers.is_empty(): ui.label("本次没有新增遗物可选。")
	for raw_id in depth_relic_offers:
		var id := str(raw_id)
		var entry: Dictionary = weapons.relic_catalog.get(id, {"id": id, "name": "不可用遗物"})
		var status: StringName = weapons.acquisition_status(id, self)
		var button := ui.button(RelicOfferView.describe(self, entry, status), choose_depth_relic.bind(id))
		button.disabled = status not in [&"equipped", &"packed"]
	ui.button("不取遗物 · 继续", resume)

func choose_depth_relic(id: String) -> void:
	if state != "relic" or id not in depth_relic_offers: return
	var entry: Dictionary = weapons.relic_catalog.get(id, {})
	var family := str(entry.get("family", ""))
	var before := int(weapons.routes.get(family, 0))
	if not weapons.acquire(id, self): return
	var formed := family in ["ice", "fire", "storm"] and before < 3 and int(weapons.routes.get(family, 0)) >= 3
	depth_relic_offers.clear()
	effects.ring(player.position,100,Color("ffd990"))
	audio.play_sfx("build_complete" if formed else "upgrade",-6,.2)
	resume()

func setup_depth_assets() -> void:
	for source in [{"path":"res://assets/generated/v0.7/relic-atlas.png","columns":4,"rows":3,"ids":data.builds.relics.map(func(e):return str(e.id))},{"path":"res://assets/generated/v0.7/item-atlas-final.png","columns":3,"rows":2,"ids":data.items.items.map(func(e):return str(e.id))}]:
		if not ResourceLoader.exists(source.path): continue
		var atlas: Texture2D=load(source.path)
		var cell:=Vector2(atlas.get_width()/float(source.columns),atlas.get_height()/float(source.rows))
		for i in range(source.ids.size()):
			var icon:=AtlasTexture.new()
			icon.atlas=atlas
			icon.filter_clip=true
			icon.region=Rect2(Vector2(i%int(source.columns),i/int(source.columns))*cell,cell)
			depth_view.icons[str(source.ids[i])]=icon
	var region:="res://assets/generated/v0.7/ruined-watchhouse.png"
	if ResourceLoader.exists(region): textures["depth_floor"]=load(region)

## 场景被编辑器或流程直接移除时，同样停止音频，避免混音线程持有旧资源。
func _exit_tree() -> void:
	if is_instance_valid(audio): audio.shutdown()

func save_run() -> void:
	run_save.save(self)
	ui.toast(run_save.message)
func restore_run() -> void:
	if run_save.restore(self):
		# 续局进入暂停或营地。将结果留在面板顶部，备份回退不依赖短暂的浮条。
		ui.subtitle(run_save.message)
		ui.box.move_child(ui.box.get_child(-1), 1)
	else:
		ui.toast(run_save.message)

func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not charged_attack.holding: return
	var token := charged_attack.release_token(event)
	if token < 0: return
	# 原始输入只安全取消，不消费 GUI 事件，不从界面上发射。
	# 正常玩法松手会先在 unhandled 路径结束蓄力，延后回调只处理被吞的同一次按住。
	if event.is_canceled(): charged_attack.cancel_if_token(token)
	else: charged_attack.cancel_if_token.call_deferred(token)

func handle_charge_input(event: InputEvent) -> bool:
	if not event.is_action("charge_attack"): return false
	if not event.is_canceled():
		if event.is_action_pressed("charge_attack"): charged_attack.begin(self, event)
		elif event.is_action_released("charge_attack"): charged_attack.release(self, event)
	get_viewport().set_input_as_handled()
	return true
func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or event is InputEventKey: return
	handle_action_input(event)
