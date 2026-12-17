extends RefCounted
## 普通补给为一份回复药与一份护盾符；钥匙奖励仍走独立的原有路径。
const Inventory = preload("res://scripts/systems/run_inventory.gd")

static func quote(inventory: RefCounted) -> Dictionary:
	var heal: Vector3i = inventory.stock_split("heal", 1)
	var barrier: Vector3i = inventory.stock_split("barrier", 1)
	return {"heal": heal, "barrier": barrier, "gold": (heal.z + barrier.z) * Inventory.SALVAGE_GOLD}

static func describe(world: Node) -> String:
	var plan := quote(world.inventory)
	return "回复药：%s；护盾符：%s" % [_destination(plan.heal), _destination(plan.barrier)]

static func _destination(split: Vector3i) -> String:
	if split.x > 0:
		return "随身 +%d" % split.x
	if split.y > 0:
		return "储备 +%d" % split.y
	if split.z > 0:
		return "溢出折为 %d 灰币" % (split.z * Inventory.SALVAGE_GOLD)
	return "不发放"
