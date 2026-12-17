extends RefCounted
## 噩梦场地打击：锁定坐标→预警→结算。非模拟状态不推进计时。
var hazards: Array[Dictionary] = []
var timer := 9.0
func reset() -> void:
	hazards.clear()
	timer = 9
## 不改变各入口自身的数量护栏或落焰结算；总时长仅供显示。
func queue_warning(point: Vector2, radius: float, delay: float) -> void:
	hazards.append({"p": point, "radius": radius, "delay": delay, "warning_total": delay})

## 预警剩余比例；旧档没有总时长时返回未知，不伪造进度。
static func warning_ratio(hazard: Dictionary) -> float:
	var total: Variant = hazard.get("warning_total")
	var remaining: Variant = hazard.get("delay")
	if not (total is float or total is int) or not (remaining is float or remaining is int):
		return -1.0
	if not is_finite(float(total)) or not is_finite(float(remaining)) or float(total) <= 0.0:
		return -1.0
	return clampf(float(remaining) / float(total), 0.0, 1.0)

func tick(dt: float, world: Node) -> void:
	# 炼狱自带周期性落焰；剧情事件也可以在任意难度投放落焰，因此结算部分始终执行。
	if world.director.difficulty == "nightmare":
		timer -= dt
		if timer <= 0 and hazards.size() < 6:
			timer = float(world.campaign_world.rules_for(world.director.difficulty).get("hazard_interval",9))
			queue_warning(world.player.position, 72.0, 1.4)
			world.audio.play_sfx("warning", -6, 0.2)
	for i in range(hazards.size() - 1, -1, -1):
		hazards[i].delay -= dt
		if hazards[i].delay <= 0:
			var hazard: Dictionary = hazards.pop_at(i)
			world.combat.explode(world, hazard.p, hazard.radius, 24 * world.director.damage_scale(), false, "战场落焰")
			if world.state != "playing": return
