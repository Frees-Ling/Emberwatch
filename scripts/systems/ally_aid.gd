extends RefCounted
## 仅幕间存活同伴可接受治疗；不动玩家、储备与复活状态。
const HEAL_MAX := 45.0

static func quote(world: Node) -> Dictionary:
	if not world.depth_enabled or world.state != "rest" or world.director.phase != "act_clear":
		return _result("仅能在幕间休整时治疗同伴")
	if not world.has_ally():
		return _result("没有存活的同伴")
	var before: float = world.ally.hp
	var max_hp: float = world.ally.max_hp
	if not is_finite(before) or not is_finite(max_hp):
		return _result("同伴生命状态不可用")
	if before <= 0.0:
		return _result("同伴已倒下", before)
	var after := minf(max_hp, before + HEAL_MAX)
	if after <= before:
		return _result("同伴生命已满", before)
	if int(world.inventory.supplies.get("heal", 0)) < 1:
		return _result("随身没有回复药；可先在行囊从储备补给", before)
	return {"block": "", "amount": after - before, "before": before, "after": after}

static func apply(world: Node) -> float:
	var plan := quote(world)
	var amount: float = plan.amount
	if amount <= 0.0:
		return 0.0
	world.inventory.supplies.heal -= 1
	world.ally.hp = plan.after
	return amount

static func _result(block: String, before: float = 0.0) -> Dictionary:
	return {"block": block, "amount": 0.0, "before": before, "after": before}
