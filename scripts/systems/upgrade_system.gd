extends RefCounted
## 升级候选：按当前构筑与角色过滤，滚动三选一。
## v0.4.0：角色专属升级（data 里的 `for` 字段）只对对应角色出现；
## 上限过滤仍然按数值判断，候选池耗尽时会自然给出更少选项。
var offers: Array = []

func roll(pool: Array, player: Node2D, rng: RandomNumberGenerator, character_id: String = "") -> Array:
	offers = []
	for item in pool:
		var owner := str(item.get("for", ""))
		if owner != "" and owner != character_id:
			continue
		if not eligible(item, player):
			continue
		offers.append(item)
	for i in range(offers.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var value = offers[i]
		offers[i] = offers[j]
		offers[j] = value
	offers.resize(mini(3, offers.size()))
	return offers

## 单条候选是否还没到上限（有上限的条目到顶后不再出现）。
func eligible(item: Dictionary, player: Node2D) -> bool:
	match str(item.get("id", "")):
		"wave", "return", "split":
			return not str(item.id) in player.unlocked_patterns
		"ricochet":
			return player.bounces < 2
		"crit":
			return player.crit_chance < 0.6
		"pierce":
			return player.pierce < 4
		"barrier":
			return player.armor < 8
		"dash":
			return player.dash_interval > 1.0
		"shots":
			return player.shots < 5
		"rate":
			return player.interval > 0.15
		"speed":
			return player.speed < 340
		"magnet":
			return player.magnet < 300
		"aura":
			return player.aura < 5
		"skill":
			return player.skill_interval > 4.0
	return true
