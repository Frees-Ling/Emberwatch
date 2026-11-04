extends RefCounted
## 状态存储按实例ID索引；换幕清理，死亡回收，最多128目标。
## 反应伤害进入有界队列，下一次 tick 通过 CombatSystem 结算，不允许递归触发。
const COLORS := {"ice":Color("97e7ff"),"fire":Color("ff9452"),"shock":Color("c59fff"),"wet":Color("65bbec"),"ash":Color("f4b66e"),"black":Color("807a9d"),"bleed":Color("d9546c")}
var definitions: Dictionary={}
var max_queue:=24
func _init() -> void:
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/reactions.json"))
	max_queue=int(data.max_queue)
	for rule in data.rules:
		if not definitions.has(rule.incoming): definitions[rule.incoming]=[]
		definitions[rule.incoming].append(rule)
var states: Dictionary = {}
var queued: Array[Dictionary] = []
var reactions: Dictionary = {}
var pulse := 0.0

func clear() -> void:
	states.clear()
	queued.clear()
	pulse = 0.0

func has(enemy: Node2D, tag: String) -> bool:
	return float(states.get(enemy.get_instance_id(), {}).get(tag, 0.0)) > 0.0

func apply(enemy: Node2D, tag: String, duration: float = 4.0) -> void:
	if enemy.dead or (states.size() >= 128 and not states.has(enemy.get_instance_id())): return
	if enemy.kind=="boss" and tag=="frozen": duration=minf(duration,.12)
	var record: Dictionary = states.get(enemy.get_instance_id(), {})
	record[tag] = maxf(float(record.get(tag, 0)), duration)
	states[enemy.get_instance_id()] = record
	if tag == "ice": enemy.slow_time = maxf(enemy.slow_time, 1.5)

func hit(world: Node, enemy: Node2D, tag: String, damage: float) -> void:
	if tag == "" or enemy.dead: return
	var reaction := ""
	var spread := 0
	var spread_tag:=""
	for rule in definitions.get(tag,[]):
		if not has(enemy,str(rule.requires)): continue
		reaction=str(rule.name)
		spread=int(rule.relic_spread) if str(rule.relic)!="" and world.weapons.owns(str(rule.relic)) else int(rule.spread)
		spread_tag=str(rule.spread_tag)
		for consumed in rule.consume: states[enemy.get_instance_id()].erase(str(consumed))
		break
	if reaction != "":
		reactions[reaction] = int(reactions.get(reaction,0)) + 1
		world.effects.text(enemy.position, reaction, Color("ffd990"), 21)
		world.effects.ring(enemy.position, 55, Color("ffd990"))
		world.audio.play_sfx("reaction", -7, .18)
		if queued.size() < max_queue:
			queued.append({"target":enemy.get_instance_id(),"p":enemy.position,"damage":damage*.85,"spread":spread,"tag":spread_tag})
		world.weapons.impact = .035
	if tag in COLORS and reaction!="逆燃":
		if not has(enemy,tag) and tag in ["ice","fire"]: world.audio.play_sfx("freeze" if tag=="ice" else "burn",-13,.3)
		apply(enemy,tag)

func tick(dt: float, world: Node) -> void:
	var alive: Dictionary = {}
	for enemy in world.enemies:
		if not enemy.dead: alive[enemy.get_instance_id()] = enemy
	for id in states.keys():
		if not alive.has(id): states.erase(id); continue
		var record: Dictionary = states[id]
		for tag in record.keys():
			record[tag] = maxf(0, float(record[tag])-dt)
			if record[tag] <= 0: record.erase(tag)
		if record.is_empty(): states.erase(id)
	var work := queued.duplicate()
	queued.clear()
	# 反应在本帧AI重建前结算；换幕和死亡可能释放旧索引对象。仅有队列工作时重建。
	if not work.is_empty(): world.grid.rebuild(world.enemies)
	for event in work:
		if world.state != "playing": return
		if alive.has(event.target) and not alive[event.target].dead:
			world.combat.hurt_enemy(world,alive[event.target],event.damage)
		var neighbors: Array = world.grid.query_circle(event.p,210).filter(func(e): return not e.dead and e.get_instance_id()!=event.target and e.position.distance_squared_to(event.p)<=16900)
		neighbors.sort_custom(func(a,b): return a.position.distance_squared_to(event.p)<b.position.distance_squared_to(event.p))
		for i in range(mini(int(event.spread),neighbors.size())):
			if world.state != "playing": return
			world.combat.hurt_enemy(world,neighbors[i],event.damage*.55)
			if event.tag!="" and not neighbors[i].dead: apply(neighbors[i],event.tag)
	pulse += dt
	if pulse >= .5:
		pulse = fmod(pulse,.5)
		for id in states.keys():
			if world.state != "playing": return
			if not alive.has(id) or alive[id].dead: continue
			if has(alive[id],"fire") or has(alive[id],"bleed"):
				world.combat.hurt_enemy(world,alive[id],world.player.damage*.12)
