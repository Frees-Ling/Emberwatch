extends RefCounted
var offers: Array = []
func roll(pool: Array, player: Node2D, rng: RandomNumberGenerator) -> Array:
	offers = []
	for item in pool:
		if item.id in ["wave", "return", "split"] and item.id in player.unlocked_patterns: continue
		if item.id == "ricochet" and player.bounces >= 2: continue
		if item.id == "crit" and player.crit_chance >= 0.6: continue
		if item.id == "pierce" and player.pierce >= 4: continue
		if item.id == "barrier" and player.armor >= 8: continue
		if item.id == "dash" and player.dash_interval <= 1: continue
		if item.id == "shots" and player.shots >= 5: continue
		if item.id == "rate" and player.interval <= 0.15: continue
		if item.id == "speed" and player.speed >= 340: continue
		if item.id == "magnet" and player.magnet >= 300: continue
		if item.id == "aura" and player.aura >= 5: continue
		if item.id == "skill" and player.skill_interval <= 4: continue
		offers.append(item)
	for i in range(offers.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var value = offers[i]
		offers[i] = offers[j]
		offers[j] = value
	offers.resize(mini(3, offers.size()))
	return offers
