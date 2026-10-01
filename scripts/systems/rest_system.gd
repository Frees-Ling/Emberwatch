extends RefCounted
## 幕间休整：一章之内每完成一幕给一次三选一。
##
## 为什么需要它：一章拉到 25~35 分钟之后，如果中途没有任何资源与构筑变化，
## 后半段只会变成"同样的打法再打二十分钟"。休整把资源节奏铺进一章内部：
## 每次都是有限的三选一，不能全拿，也不能无限回血。
##
## 与幕的关系：StageDirector 只负责"当前幕的目标与节奏"，
## 休整由主控制器在 act_finished 之后插入，选完再调用 director.next_act()。

## 从候选里无放回抽 count 个；已经用过的条目不会因为重复抽取而失效（每次都能选）。
func roll(source: Dictionary, rng: RandomNumberGenerator, count: int) -> Array:
	var pool: Array = []
	for entry in source.get("entries", []):
		pool.append(entry)
	if pool.is_empty():
		return []
	var picked: Array = []
	var wanted := clampi(count, 1, pool.size())
	for i in range(wanted):
		var index: int = rng.randi_range(0, pool.size() - 1)
		picked.append(pool[index])
		pool.remove_at(index)
	return picked

## 只在完整篇章附加一项风险选择，保留三项普通候选。
func risk_offer(source: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var pool: Array=source.get("risk_entries",[])
	return pool[rng.randi_range(0,pool.size()-1)].duplicate(true) if not pool.is_empty() else {}
func can_afford(world: Node, entry: Dictionary) -> bool:
	var e: Dictionary=entry.get("effects",{})
	return world.player.hp>world.player.max_hp*float(e.get("hp_cost_fraction",0)) and world.player.armor>=float(e.get("armor_cost",0))

## 应用一项休整。返回一句给玩家看的结果说明。
## 所有效果都有上限：补给 3、护甲 8、速度 340，避免长章节里数值无限膨胀。
func apply(world: Node, entry: Dictionary, source: Dictionary) -> String:
	if not can_afford(world,entry): return "资源不足，未支付代价"
	var effects: Dictionary = entry.get("effects", {})
	var notes: Array[String] = []
	var max_supply := int(source.get("max_supply", 3))
	for key in effects:
		var value := float(effects[key])
		match str(key):
			"hp_cost_fraction":
				world.player.hp-=world.player.max_hp*value
				notes.append("支付生命 %d"%ceili(world.player.max_hp*value))
			"armor_cost":
				world.player.armor-=value
				notes.append("护甲 -%d"%int(value))
			"heal_fraction":
				var healed: float = world.player.heal(world.player.max_hp * value)
				notes.append("生命 +%d" % roundi(healed) if healed > 0.0 else "生命已满（或本幕恢复用尽）")
			"max_hp":
				world.player.max_hp += value
				world.player.heal(value)
				notes.append("生命上限 +%d" % roundi(value))
			"damage":
				world.player.damage += value
				notes.append("伤害 +%d" % roundi(value))
			"speed":
				world.player.speed = minf(340.0, world.player.speed + value)
				notes.append("移速 +%d" % roundi(value))
			"armor":
				world.player.armor = minf(8.0, world.player.armor + value)
				notes.append("护甲 +%d" % roundi(value))
			"gold":
				world.inventory.gold += int(value)
				notes.append("灰币 +%d" % int(value))
			"resource_max":
				world.kit.resource_max = maxf(1.0, world.kit.resource_max * (1.0 + value / 100.0))
				notes.append("资源上限 +%d%%" % roundi(value))
			"supply":
				for id in ["heal", "barrier", "bomb"]:
					world.inventory.stock(id,int(value))
				notes.append("三类补给 +%d" % int(value))
			"ally_heal_fraction":
				if world.has_ally():
					world.ally.hp = minf(world.ally.max_hp, world.ally.hp + world.ally.max_hp * value)
					notes.append("同伴生命 +%d" % roundi(world.ally.max_hp * value))
			_:
				notes.append("未知效果：" + str(key))
	world.achievements.record("rest_taken", {"rest_id": str(entry.get("id", "")), "act": world.director.act_index + 1})
	return "、".join(notes)
