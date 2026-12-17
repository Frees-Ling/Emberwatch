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
func roll(source: Dictionary, rng: RandomNumberGenerator, count: int, world: Node = null) -> Array:
	var pool: Array = []
	for entry in source.get("entries", []):
		if world == null or benefits_player(world, entry):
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

## 只对首次抽取的普通休整项过滤，无需额外抽签或保存新状态。
## 未识别的正收益保留兼容性；回到同一休整点不重抽。
func benefits_player(world: Node, entry: Dictionary) -> bool:
	var effects: Dictionary = entry.get("effects", {})
	for key in effects:
		if float(effects[key]) <= 0.0: continue
		match str(key):
			"heal_fraction":
				if world.player.hp < world.player.max_hp and (not world.health_gate_active() or world.recovery.remaining() > 0.0): return true
			"ally_heal_fraction":
				if world.has_ally() and world.ally.hp < world.ally.max_hp: return true
			"speed":
				if world.player.speed < 340.0: return true
			"armor":
				if world.player.armor < 8.0: return true
			_:
				return true
	return false

## 只在完整篇章附加一项风险选择，保留三项普通候选。
func risk_offer(source: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var pool: Array=source.get("risk_entries",[])
	return pool[rng.randi_range(0,pool.size()-1)].duplicate(true) if not pool.is_empty() else {}
func can_afford(world: Node, entry: Dictionary) -> bool:
	var e: Dictionary=entry.get("effects",{})
	return world.player.hp>world.player.max_hp*float(e.get("hp_cost_fraction",0)) and world.player.armor>=float(e.get("armor_cost",0))

## 应用一项休整。返回一句给玩家看的结果说明。
## 所有效果都有上限：补给 3、护甲 8、速度 340，避免长章节里数值无限膨胀。
func apply(world: Node, entry: Dictionary, _source: Dictionary) -> String:
	if not can_afford(world,entry): return "资源不足，未支付代价"
	var effects: Dictionary = entry.get("effects", {})
	var notes: Array[String] = []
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
				world.player.hp = minf(world.player.max_hp, world.player.hp + value)
				notes.append("生命及上限 +%d" % roundi(value))
			"damage":
				world.player.damage += value
				notes.append("伤害 +%d" % roundi(value))
			"speed":
				var before: float = world.player.speed
				world.player.speed = maxf(before, minf(340.0, before + value))
				notes.append("移速 +%d" % roundi(world.player.speed - before))
			"armor":
				var before: float = world.player.armor
				world.player.armor = maxf(before, minf(8.0, before + value))
				notes.append("护甲 +%d" % roundi(world.player.armor - before))
			"gold":
				world.inventory.gold += int(value)
				notes.append("灰币 +%d" % int(value))
			"resource_max":
				world.kit.resource_max = maxf(1.0, world.kit.resource_max * (1.0 + value / 100.0))
				notes.append("资源上限 +%d%%" % roundi(value))
			"supply":
				var split := Vector3i.ZERO
				for id in ["heal", "barrier", "bomb"]:
					split += world.inventory.stock_split(id, int(value))
					world.inventory.stock(id, int(value))
				notes.append("随身 +%d · 储备 +%d · 折灰币 +%d" % [split.x, split.y, split.z * world.inventory.SALVAGE_GOLD])
			"ally_heal_fraction":
				if world.has_ally():
					var before: float = world.ally.hp
					world.ally.hp = minf(world.ally.max_hp, before + world.ally.max_hp * value)
					notes.append("同伴生命 +%d" % roundi(world.ally.hp - before))
			_:
				notes.append("未知效果：" + str(key))
	world.achievements.record("rest_taken", {"rest_id": str(entry.get("id", "")), "act": world.director.act_index + 1})
	return "、".join(notes)
