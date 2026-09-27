extends RefCounted
var offers: Array = []
func roll(pool: Array, player: Node2D, rng: RandomNumberGenerator) -> Array:
	offers = []
	for item in pool:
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
