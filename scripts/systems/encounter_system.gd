extends RefCounted
## 噩梦场地打击：锁定坐标→预警→结算。非模拟状态不推进计时。
var hazards: Array[Dictionary] = []
var timer := 9.0
func reset() -> void:
	hazards.clear()
	timer = 9
func tick(dt: float, world: Node) -> void:
	# 炼狱自带周期性落焰；剧情事件也可以在任意难度投放落焰，因此结算部分始终执行。
	if world.director.difficulty == "nightmare":
		timer -= dt
		if timer <= 0 and hazards.size() < 6:
			timer = float(world.campaign_world.rules_for(world.director.difficulty).get("hazard_interval",9))
			hazards.append({"p":world.player.position, "radius":72.0, "delay":1.4})
			world.audio.play_sfx("warning", -6, 0.2)
	for i in range(hazards.size() - 1, -1, -1):
		hazards[i].delay -= dt
		if hazards[i].delay <= 0:
			var hazard: Dictionary = hazards.pop_at(i)
			world.combat.explode(world, hazard.p, hazard.radius, 24 * world.director.damage_scale(), false, "战场落焰")
			if world.state != "playing": return
