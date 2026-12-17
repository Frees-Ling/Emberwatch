extends RefCounted
## 小型物品生态：材料可叠99，钥匙开物资，剧情物只能持有不能丢弃。
const Backpack=preload("res://scripts/systems/backpack_system.gd")
var counts: Dictionary={}
var log: Array[String]=[]
func reset() -> void: counts.clear();log.clear()
func kind_of(id: String) -> String:
	return "material" if id=="灰烬碎片" else ("key" if id=="灯库钥匙" else "story")
func award(world: Node,id: String,amount: int=1) -> bool:
	if amount<=0: return false
	if id not in world.weapons.cargo and Backpack.entries(world).size()>=8:
		world.inventory.gold+=2*amount
		world.ui.toast("行囊已满："+id+"折为灰币；剧情后果仍保留在账本。")
		return false
	if id not in world.weapons.cargo: world.weapons.cargo.append(id)
	counts[id]=mini(99,int(counts.get(id,0))+amount)
	if log.size()<64: log.append("获得 "+id+" ×"+str(amount))
	return true
func consume(world: Node,id: String,amount: int) -> bool:
	if int(counts.get(id,0))<amount or amount<=0: return false
	counts[id]-=amount
	if int(counts[id])==0: counts.erase(id);world.weapons.cargo.erase(id)
	return true
const CRAFT_COST := 3
const CRAFT_MATERIAL := "灰烬碎片"
const Inventory = preload("res://scripts/systems/run_inventory.gd")

## 预览不扣材料，也不发道具；点击时重新检查同一计划。
func craft_plan(world: Node, previous: String) -> Dictionary:
	var reason := ""
	var remaining := int(counts.get(CRAFT_MATERIAL, 0))
	if not world.weapons.can_equip(previous):
		reason = "只能在安全点合成"
	elif remaining < CRAFT_COST:
		reason = "还缺 %d 片灰烬碎片" % (CRAFT_COST - remaining)
	var heal := Vector3i.ZERO
	var barrier := Vector3i.ZERO
	if reason.is_empty():
		heal = world.inventory.stock_split("heal", 1)
		barrier = world.inventory.stock_split("barrier", 1)
	return {"ok": reason.is_empty(), "reason": reason, "cost": CRAFT_COST,
		"heal": heal, "barrier": barrier, "gold": (heal.z + barrier.z) * Inventory.SALVAGE_GOLD}

func craft(world: Node, previous: String) -> bool:
	var plan := craft_plan(world, previous)
	if not bool(plan.ok) or not consume(world, CRAFT_MATERIAL, CRAFT_COST):
		return false
	world.inventory.stock("heal", 1)
	world.inventory.stock("barrier", 1)
	world.audio.play_sfx("craft",-6,.2);world.achieve("camp_crafted")
	if int(plan.gold) > 0:
		world.ui.toast("合成完成：携行和储备超出的部分已折为 %d 灰币。" % int(plan.gold))
	elif plan.heal.y > 0 or plan.barrier.y > 0:
		world.ui.toast("合成完成：超出携行的部分已放入储备。")
	else:
		world.ui.toast("合成完成：随身获得一份回复药和一份护盾符。")
	return true
func unlock_cache(world: Node) -> bool:
	if not consume(world,"灯库钥匙",1): return false
	world.inventory.stock("bomb",2);world.inventory.gold+=8;world.achieve("cache_key_used")
	world.ui.toast("灯库钥匙打开了额外夹层：两份爆燃瓶与8灰币。")
	return true
