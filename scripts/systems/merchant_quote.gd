extends RefCounted
## 行商的展示和提交共用同一份实时只读报价。
const Backpack = preload("res://scripts/systems/backpack_system.gd")
const SUPPLY_NAMES := {"heal": "回复药", "barrier": "护盾符", "bomb": "爆燃瓶"}

static func available(world: Node) -> bool:
	return not world.depth_enabled or world.campaign_world.shop_available(world)

static func supply(world: Node, id: String) -> Dictionary:
	var price: int = world.supply_price()
	var stock_key: String = world.shop_stock_key(id)
	var current := int(world.inventory.supplies.get(id, 0))
	var cap: int = world.inventory.carry_cap
	var block := ""
	if not SUPPLY_NAMES.has(id) or not world.inventory.supplies.has(id): block = "该补给不出售"
	elif not available(world): block = "行商当前不营业"
	elif world.shop_stock.has(stock_key): block = "本幕已买过"
	elif current >= cap: block = "随身已满（%d/%d）" % [current, cap]
	elif world.inventory.gold < price: block = "灰币差 %d" % (price - world.inventory.gold)
	return {"price": price, "stock_key": stock_key, "block": block,
		"result": "随身 %d → %d / %d · 购买后剩 %d 灰币" % [current, current + 1, cap, world.inventory.gold - price] if block.is_empty() else ""}

static func item(world: Node, id: String) -> Dictionary:
	var entry: Dictionary = world.items.definition(id)
	var price := int(entry.get("price", 0))
	var slot := mini(1, world.items.slots.size())
	var displaced := str(world.items.slots[1]) if world.items.slots.size() >= 2 else ""
	if not displaced.is_empty() and (not world.items.owns(displaced) or str(world.items.slots[0]) == displaced):
		displaced = ""
	var block := ""
	if price <= 0: block = "该道具不出售"
	elif not available(world): block = "行商当前不营业"
	elif world.items.owns(id): block = "已经拥有"
	elif world.inventory.gold < price: block = "灰币差 %d" % (price - world.inventory.gold)
	elif world.depth_enabled and not displaced.is_empty() and Backpack.entries(world).size() >= Backpack.CAPACITY:
		block = "行囊已满，无法收回槽位 2 的道具"
	var result := ""
	if block.is_empty():
		result = "装入槽位 %d · 购买后剩 %d 灰币" % [slot + 1, world.inventory.gold - price]
		if not displaced.is_empty():
			var old: Dictionary = world.items.definition(displaced)
			result += "；%s%s" % [str(old.get("name", displaced)), "收回行囊" if world.depth_enabled else "仍保留，但不再装在槽位 2"]
	return {"price": price, "block": block, "result": result, "entry": entry}
