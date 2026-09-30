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
func craft(world: Node,previous: String) -> bool:
	if not world.weapons.can_equip(previous) or not consume(world,"灰烬碎片",3): return false
	world.inventory.stock("heal",1);world.inventory.stock("barrier",1)
	world.audio.play_sfx("craft",-6,.2);world.achieve("camp_crafted")
	world.ui.toast("三片灰烬织成一份回复药与护盾符；超出携行的部分进入储备。")
	return true
func unlock_cache(world: Node) -> bool:
	if not consume(world,"灯库钥匙",1): return false
	world.inventory.stock("bomb",2);world.inventory.gold+=8;world.achieve("cache_key_used")
	world.ui.toast("灯库钥匙打开了额外夹层：两份爆燃瓶与8灰币。")
	return true
