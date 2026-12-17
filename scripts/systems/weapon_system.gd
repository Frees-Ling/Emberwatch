extends RefCounted
const Backpack = preload("res://scripts/systems/backpack_system.gd")
const Reactions = preload("res://scripts/systems/reaction_system.gd")
var react := Reactions.new()
var catalog: Dictionary = {}
var relic_catalog: Dictionary = {}
var slots: Array[String] = ["frost","ember"]
var active := 0
var pack: Array[String] = ["thunder","wind"]
var relics: Array[String] = []
var relic_pack: Array[String] = []
var hits := 0
var switch_cd := 0.0
var empowered := false
var echo_ready := true
var impact := 0.0
var routes: Dictionary = {}
var fields: Array[Dictionary] = []
var cargo: Array[String] = []
var seen: Dictionary = {}

func setup(source: Dictionary, character: String) -> void:
	catalog.clear(); relic_catalog.clear()
	for entry in source.weapons: catalog[str(entry.id)] = entry
	for entry in source.relics: relic_catalog[str(entry.id)] = entry
	slots.assign(["wind","thunder"] if character == "yin" else (["thunder","frost"] if character == "suo" else ["frost","ember"]))
	pack.clear()
	for id in catalog:
		if id not in slots: pack.append(str(id))
	cargo.clear(); relic_pack.clear(); active=0; relics.clear(); hits=0; switch_cd=0; empowered=false; echo_ready=true; routes.clear(); seen.clear()
	clear_field()

func clear_field() -> void:
	react.clear(); fields.clear(); impact=0

func owns(id: String) -> bool: return id in relics
func current() -> Dictionary: return catalog[slots[active]]
func can_equip(state: String) -> bool: return state in ["rest","shop","intermission","menu"]

func equip(id: String, slot: int, state: String) -> bool:
	if not can_equip(state) or not id in pack or slot<0 or slot>1: return false
	var old := slots[slot]
	pack.erase(id); pack.append(old); slots[slot]=id
	return true

func has_relic(id: String) -> bool: return owns(id) or id in relic_pack

## 预览与发放共用同一判定；此处不改装备、物品或套装状态。
func acquisition_status(id: String, world: Node = null) -> StringName:
	if not relic_catalog.has(id): return &"unknown"
	if has_relic(id): return &"duplicate"
	if relics.size() < 4: return &"equipped"
	if world == null or Backpack.entries(world).size() >= Backpack.CAPACITY:
		return &"full"
	return &"packed"

func acquire(id: String, world: Node = null) -> bool:
	var destination := acquisition_status(id, world)
	if destination == &"packed":
		relic_pack.append(id);world.ui.toast("遗物装备已满，新遗物放进行囊；安全点可交换。")
		return true
	if destination != &"equipped": return false
	relics.append(id)
	var family := str(relic_catalog[id].family)
	routes[family] = int(routes.get(family,0))+1
	return true

func swap(world: Node) -> bool:
	if world.state != "playing" or switch_cd>0 or (world.depth_enabled and not world.campaign_world.switch_allowed()): return false
	active=1-active; switch_cd=.75; empowered=true
	# 切换立即终止旧武器的蓄力，不能在同一帧松开时释放旧武器攻击。
	world.charged_attack.cancel()
	world.player.shot_timer=minf(world.player.shot_timer,.1)
	world.effects.ring(world.player.position,95,Color("86dce8"))
	world.audio.play_sfx("weapon_switch",-8,.1)
	if owns("rain_oath"):
		for e in world.enemies:
			if not e.dead and e.position.distance_to(world.player.position)<180: react.hit(world,e,"wet",world.player.damage)
	world.tutorial_hint("depth_switch","切换蓄势：下一击更强。冰剑→重锤碎裂，火杖→风弩扩散。")
	return true

func direction(world: Node) -> Vector2:
	if world.director.difficulty != "story": return (world.aim_position()-world.player.position).normalized()
	var nearest: Node2D = null
	for e in world.enemies:
		if not e.dead and (nearest==null or e.position.distance_squared_to(world.player.position)<nearest.position.distance_squared_to(world.player.position)): nearest=e
	return (nearest.position-world.player.position).normalized() if nearest else world.player.facing

func fire(world: Node) -> void:
	var entry := current()
	var dir := direction(world)
	if dir == Vector2.ZERO: dir=world.player.facing
	hits+=1
	var tag := str(entry.element)
	if owns("third_frost") and hits%3==0: tag="ice"
	if owns("storm_charge") and hits%3==0: tag="shock"
	var thunder_charged: bool=entry.id=="thunder" and empowered
	var amount: float = world.player.damage*float(entry.power)*(1.55 if empowered else 1)
	if owns("cold_blood") and world.player.hp<world.player.max_hp*.35: amount*=1.4
	var family := "ice" if entry.id=="frost" else ("fire" if entry.id=="ember" else "storm")
	if int(routes.get(family,0))>=3: amount*=1.35
	if entry.kind=="melee":
		world.effects.ring(world.player.position,float(entry.radius),Color("97e7ff") if entry.id=="frost" else Color("c59fff"))
		for e in world.enemies.duplicate():
			if e.dead: continue
			var delta: Vector2=e.position-world.player.position
			if delta.length()<=float(entry.radius)+e.radius and (delta.length()<25 or delta.normalized().dot(dir)>float(entry.arc)):
				world.combat.hurt_enemy(world,e,amount,false,tag)
				if thunder_charged and not e.dead: react.hit(world,e,"shock",amount)
				if not e.dead and entry.id=="thunder": e.position+=dir*24
				if world.state!="playing": break
	else:
		for i in range(world.player.shots):
			var style: Dictionary = world.combat.shot_style(world,null)
			style.element=tag
			var crit: bool=world.rng.randf()<world.player.crit_chance
			style.critical=crit
			world.combat.add_projectile(world.player.position,dir.rotated((i-(world.player.shots-1)/2.0)*.14)*560,amount*(1.75 if crit else 1),true,world.player.pierce+int(entry.id=="wind"),false,style)
	empowered=false
	world.player.attack_pose=.15
	world.audio.play_sfx("weapon_"+str(entry.id),-11,.08)

func interval(world: Node) -> float: return world.player.interval*float(current().interval)

func hit(world: Node, enemy: Node2D, tag: String, amount: float) -> void:
	if int(routes.get("ice",0))>=3 and tag=="ice": react.apply(enemy,"frozen",.7)
	if int(routes.get("fire",0))>=3 and tag=="fire" and react.has(enemy,"fire"): react.hit(world,enemy,"wind",amount)
	if int(routes.get("storm",0))>=3 and tag=="shock": react.apply(enemy,"wet")
	if owns("bloodflame"): react.apply(enemy,"bleed")
	if owns("black_contract"): react.apply(enemy,"black")
	if owns("third_frost") and hits%3==0: react.apply(enemy,"frozen",.7)
	react.hit(world,enemy,tag,amount)

func on_dash(world: Node) -> void:
	if owns("ember_path"):
		for i in range(3):
			if fields.size()>=12: break
			fields.append({"p":world.player.position-world.player.facing*float(i*35),"life":3.0,"clock":0.0})
	if owns("perfect_echo") and echo_ready:
		for b in world.combat.projectiles:
			if not b.friendly and b.p.distance_to(world.player.position)<80:
				empowered=true; echo_ready=false; world.effects.text(world.player.position,"擦身反击",Color("ffd990")); break

func tick(dt: float, world: Node) -> void:
	switch_cd=maxf(0,switch_cd-dt)
	if not echo_ready:
		echo_ready=not world.combat.projectiles.any(func(b): return not b.friendly and b.p.distance_to(world.player.position)<80)
	react.tick(dt,world)
	for i in range(fields.size()-1,-1,-1):
		var f: Dictionary=fields[i]; f.life-=dt; f.clock-=dt
		if f.clock<=0:
			f.clock=.5
			for e in world.enemies:
				if not e.dead and e.position.distance_to(f.p)<55: react.apply(e,"fire")
		if f.life<=0: fields.remove_at(i)

func ledger(world: Node) -> String:
	var lines := PackedStringArray(["已发生：今晚守夜已击败 %d 个敌人。" % world.kills,"人物关系："+str(world.data.characters[world.selected_character].name)+"与同伴的同行记录。","未解线索：灰潮里留下的名字仍待回应。"])
	for item in world.story.ledger(): lines.append("回响："+str(item.label))
	if world.expedition.rescued: lines.append("已兑现：获救者重开行商道路，首领召唤被削弱。")
	if world.expedition.contract: lines.append("已兑现：裂隙契约带来稀有奖励，也唤醒首领更强招式。")
	return "\n".join(lines)

func rebuild_routes() -> void:
	routes.clear()
	for id in relics:
		var family := str(relic_catalog[id].family)
		routes[family]=int(routes.get(family,0))+1
