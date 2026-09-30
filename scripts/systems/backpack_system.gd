extends RefCounted
## 唯一拥有权与容量判定。UI传入的拖放字典视为请求，必须重新查实际库存。
const CAPACITY := 8
static func entries(world: Node) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in world.weapons.pack: result.append({"kind":"weapon", "id":id})
	for id in world.weapons.relic_pack: result.append({"kind":"relic", "id":id})
	for id in world.items.owned:
		if id not in world.items.slots: result.append({"kind":"active", "id":id})
	for id in world.weapons.cargo: result.append({"kind":world.cargo.kind_of(id), "id":id})
	return result
static func can_move(world: Node, payload: Dictionary, target: String, slot: int, previous: String) -> bool:
	if not world.weapons.can_equip(previous): return false
	var kind := str(payload.get("kind","")); var id := str(payload.get("id",""))
	if target=="weapon": return kind=="weapon" and id in world.weapons.pack and slot>=0 and slot<2
	if target=="active": return kind=="active" and world.items.owns(id) and id not in world.items.slots and slot>=0 and slot<2
	if target=="relic": return kind=="relic" and id in world.weapons.relic_pack and slot>=0 and slot<4
	if target=="pack":
		if entries(world).size()>=CAPACITY: return false
		return (kind=="relic" and id in world.weapons.relics) or (kind=="active" and id in world.items.slots)
	return false
static func move(world: Node, payload: Dictionary, target: String, slot: int, previous: String) -> bool:
	if not can_move(world,payload,target,slot,previous): return false
	var id := str(payload.id)
	match target:
		"weapon": return world.weapons.equip(id,slot,previous)
		"active": world.items.slots[slot]=id
		"relic":
			world.weapons.relic_pack.erase(id)
			if slot<world.weapons.relics.size():
				var old: String=world.weapons.relics[slot]
				world.weapons.relics[slot]=id; world.weapons.relic_pack.append(old)
			else: world.weapons.relics.append(id)
			world.weapons.rebuild_routes()
		"pack":
			if payload.kind=="relic":
				world.weapons.relics.erase(id); world.weapons.relic_pack.append(id); world.weapons.rebuild_routes()
			else: world.items.slots[world.items.slots.find(id)]=""
	return true
static func name_of(world: Node, payload: Dictionary) -> String:
	var id:=str(payload.get("id",""))
	match str(payload.get("kind","")):
		"weapon": return str(world.weapons.catalog.get(id,{}).get("name",id))
		"relic": return str(world.weapons.relic_catalog.get(id,{}).get("name",id))
		"active":
			for entry in world.items.catalog:
				if entry.id==id: return str(entry.name)
	if id in world.weapons.cargo: return id+" ×"+str(world.cargo.counts.get(id,1))
	return id if id!="" else "空位"
