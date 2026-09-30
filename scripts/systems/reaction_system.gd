extends RefCounted
## 状态存储按实例ID索引；换幕清理，死亡回收，最多128目标。
## 反应伤害进入有界队列，下一次 tick 通过 CombatSystem 结算，不允许递归触发。
const COLORS := {"ice":Color("97e7ff"),"fire":Color("ff9452"),"shock":Color("c59fff"),"wet":Color("65bbec"),"ash":Color("f4b66e"),"black":Color("807a9d"),"bleed":Color("d9546c")}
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
	if tag == "heavy" and has(enemy,"ice"):
		reaction = "碎裂"; spread = 2 if world.weapons.owns("shatter_chain") else 0
		states[enemy.get_instance_id()].erase("ice")
	elif tag == "wind" and has(enemy,"fire"):
		reaction = "扩散"; spread = 4 if world.weapons.owns("fire_spread") else 2
	elif (tag == "shock" and has(enemy,"wet")) or (tag == "wet" and has(enemy,"shock")):
		reaction = "连锁"; spread = 4 if world.weapons.owns("storm_link") else 2
	elif (tag == "ash" and has(enemy,"black")) or (tag == "black" and has(enemy,"ash")):
		reaction = "逆燃"; spread = 1
		states[enemy.get_instance_id()].erase("black")
		states[enemy.get_instance_id()].erase("ash")
	elif tag == "fire" and has(enemy,"bleed"):
		reaction = "血焰"; spread = 1
		states[enemy.get_instance_id()].erase("bleed")
	if reaction != "":
		reactions[reaction] = int(reactions.get(reaction,0)) + 1
		world.effects.text(enemy.position, reaction, Color("ffd990"), 21)
		world.effects.ring(enemy.position, 55, Color("ffd990"))
		world.audio.play_sfx("reaction", -7, .18)
		if queued.size() < 24:
			queued.append({"target":enemy.get_instance_id(),"p":enemy.position,"damage":damage*.85,"spread":spread,"tag":"fire" if reaction == "扩散" else ""})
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
	for event in work:
		if world.state != "playing": return
		if alive.has(event.target) and not alive[event.target].dead:
			world.combat.hurt_enemy(world,alive[event.target],event.damage)
		var neighbors: Array = world.enemies.filter(func(e): return not e.dead and e.get_instance_id()!=event.target and e.position.distance_to(event.p)<=130)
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
