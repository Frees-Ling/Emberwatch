extends RefCounted
## 章节身份、可见因果和动态通路。数据在campaign_v08.json，旧模式不装配。
const Paths=preload("res://scripts/systems/path_network.gd")
var difficulty_rules: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/difficulty_rules.json"))
var navigation:=Paths.new()
var chapters: Dictionary={}
var regions: Dictionary={}
var bosses: Dictionary={}
var entry: Dictionary={}
var walls: Array[Rect2]=[]
var active:=false
var opened:=false
var gate_left:=6.0
var gate: Rect2=Rect2()
var tolls:=0
var merchant_override:=0
var current_rules: Array[String]=[]
var explained_rules: Array[String]=[]
var consequences: Array[String]=[]
var echo_clock:=12.0
func setup_data(source: Dictionary) -> void:
	chapters=source.get("chapters",{});regions=source.get("regions",{});bosses=source.get("bosses",{})
func chapter(world: Node) -> void:
	entry=chapters.get(world.story.current,{});consequences.clear();tolls=0
	for consequence in entry.get("consequences",[]):
		if world.story.test(consequence.get("if",{})):
			consequences.append(str(consequence.text))
			if consequence.get("cargo","")!="" and consequence.cargo not in world.weapons.cargo: world.cargo.award(world,str(consequence.cargo))
			if consequence.get("ally","")!="" and not world.has_ally(): world.spawn_ally(str(consequence.ally))
			if bool(consequence.get("loss",false)) and world.has_ally():
				world.ally.hp=maxf(1,world.ally.max_hp*.55)
	for line in consequences: world.ui.toast(line)
func setup_act(world: Node) -> void:
	active=world.depth_enabled;walls.clear();opened=false;gate_left=6;echo_clock=12
	if not active: return
	act_index=world.director.act_index;act_total=world.director.act_count()
	var region: Dictionary=regions.get(str(entry.get("region","gate")),{})
	for wall in region.get("walls",[]):
		var rect:=Rect2(float(wall[0]),float(wall[1]),float(wall[2]),float(wall[3]))
		if not rect.grow(65).has_point(world.player.position): walls.append(rect)
	current_rules.clear()
	var rule: Dictionary=rules_for(world.director.difficulty)
	if world.director.story_position>=int(rule.get("from_position",1)): current_rules.assign(rule.get("fixed",[]))
	var rotating: Array=rule.get("rotating",[])
	if not rotating.is_empty(): current_rules.append(str(rotating[world.director.act_index%rotating.size()]))
	var new_rules: Array[String]=[]
	for id in current_rules:
		if id not in explained_rules:
			explained_rules.append(id);new_rules.append(preload("res://scripts/ui/icon_vocabulary.gd").description(id))
	if not new_rules.is_empty(): world.ui.toast("新战场规则 · "+"  ".join(new_rules))
	echo_clock=float(rule.get("echo_interval",12))
	# 路闸先预警，6秒后启用；始终保留上下两条绕路，不围住目标。
	gate=Rect2(430,300,28,140) if world.director.act_index%2==1 else Rect2()
	navigation.setup(world.ARENA,world.map_theme.terrain.obstacles,walls)
	validate_targets(world)
	if "famine" in current_rules:
		world.recovery.capacity=world.recovery.fraction*world.player.max_hp*float(rule.get("recovery_multiplier",1))
	if "seal" in current_rules and world.expedition.mode=="": world.expedition.mode="ritual";world.expedition.needed=12
	if "seal" in current_rules: world.ui.toast("封印：本幕次武器切换受限；完成祭印或坍塌目标解除。")
func validate_targets(world: Node) -> void:
	# 所有必需目标必须可达；若作者布置封死目标，本幕舍弃墙体而非继续造死局。
	var origin:=navigation.closest_open(navigation.cell(world.player.position))
	var targets: Array[Vector2]=[world.expedition.center,Vector2(280,270),Vector2(1000,580)]
	for node in [world.beacon,world.altar,world.oath_bell,world.ally]:
		if is_instance_valid(node): targets.append(node.position)
	if is_instance_valid(world.lamp_chain):
		for lamp in world.lamp_chain.nodes(): targets.append(lamp.position)
	for target in targets:
		var destination:=navigation.closest_open(navigation.cell(target))
		if navigation.astar.get_id_path(origin,destination).is_empty(): walls.clear();world.map_theme.terrain.obstacles.clear();navigation.setup(world.ARENA,[],walls);break

func tick(dt: float,world: Node) -> void:
	if not active: return
	navigation.begin_frame(world.enemies)
	if "echo" in current_rules:
		echo_clock-=dt
		if echo_clock<=0 and world.encounters.hazards.size()<6:
			echo_clock=float(rules_for(world.director.difficulty).get("echo_interval",12))
			world.encounters.hazards.append({"p":world.player.position,"radius":86.0,"delay":2.4})
			world.ui.toast("幻影回响：你的旧位置即将被黑潮追上，移动离开。")
	if gate.size!=Vector2.ZERO and not opened:
		gate_left-=dt
		if gate_left<=0:
			opened=true
			if not gate.grow(60).has_point(world.player.position) and not world.enemies.any(func(e):return gate.grow(e.radius+10).has_point(e.position)):
				walls.append(gate);navigation.setup(world.ARENA,world.map_theme.terrain.obstacles,walls)
				world.ui.toast("落闸已封：从上下通路绕行，完成本幕目标后重开。")
	if world.expedition.complete() and walls.has(gate):
		walls.erase(gate);navigation.setup(world.ARENA,world.map_theme.terrain.obstacles,walls)
		world.audio.play_sfx("gate",-8,.8);world.ui.toast("目标已完成：落闸重新开启。")
	if world.expedition.complete() and "seal" in current_rules: current_rules.erase("seal");world.ui.toast("封印解除：双武器恢复。")
func switch_allowed() -> bool: return "seal" not in current_rules

func toggle_gate(world: Node) -> bool:
	if gate.size==Vector2.ZERO: gate=Rect2(430,300,28,140)
	if walls.has(gate): walls.erase(gate)
	else:
		if gate.grow(world.player.radius).has_point(world.player.position) or world.enemies.any(func(e):return gate.grow(e.radius).has_point(e.position)): return false
		walls.append(gate)
	opened=true;gate_left=0
	navigation.setup(world.ARENA,world.map_theme.terrain.obstacles,walls)
	return true
var act_index:=0
var act_total:=6
func boss_id() -> String:
	var principal:=str(entry.get("boss","gate"))
	if act_index>=act_total-1: return principal
	var others: Array=["gate","tower","list","oath","ash","loom","heart"]
	others.erase(principal)
	return str(others[act_index%others.size()])
func boss_entry() -> Dictionary: return bosses.get(boss_id(),{})
func shop_available(world: Node) -> bool:
	if world.debug.session_active and merchant_override!=0: return merchant_override>0
	return not (world.story.flags.get("lan_truth_hidden",false) and world.director.story_position>=4 and not world.expedition.rescued)
func price_multiplier() -> float: return .65 if "blood_price" in current_rules else 1.0
func purchase(world: Node) -> void:
	if "blood_price" in current_rules:
		tolls=mini(5,tolls+1);world.ui.toast("血价账已记下：本章首领增加一轮预警攻击，最多五轮。")
func enemy_modifier(enemy: Node2D,world: Node) -> void:
	if "mutation" in current_rules and enemy.elite:
		var row: Dictionary=world.campaign_balance.act_baseline(world.story.current,world.director.act_index)
		var pool: Array=row.get("elite_affixes",difficulty_rules.elite_affixes)
		enemy.affix=str(pool[world.rng.randi_range(0,pool.size()-1)])
		if enemy.affix=="swift": enemy.speed*=float(difficulty_rules.swift_multiplier)
func region_color() -> Color: return Color(regions.get(str(entry.get("region","gate")),{}).get("color","547d89"))

func rules_for(difficulty: String) -> Dictionary:
	return difficulty_rules.get("rules",{}).get(difficulty,{})
