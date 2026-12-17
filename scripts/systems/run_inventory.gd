extends RefCounted
## 本局独立库存：遗物不重复，补给有限，宝箱在每幕只触发一次。
var relics: Array[String] = []
var supplies := {"heal":1, "barrier":1, "bomb":1}
var reserve := {"heal":0, "barrier":0, "bomb":0}
var offers: Array = []
var pickups: Array[Dictionary] = []
var carry_cap:=3
var gold := 0
var chest_spawned := false
var orbit_clock := 0.0
var shield_clock := 12.0

func reset_stage() -> void:
	pickups.clear()
	chest_spawned = false

func roll(pool: Array, rng: RandomNumberGenerator, player: Node2D = null) -> Array:
	var candidates: Array = pool.filter(func(item): return not item.id in relics)
	if player:
		candidates = candidates.filter(func(item): return not (item.id == "prism" and player.pierce >= 4) and not (item.id == "dashfire" and player.dash_burst and player.dash_interval <= 1))
	offers.clear()
	# 无放回抽样：不会将重复或已经拥有的遗物混进同一宝箱。
	while not candidates.is_empty() and offers.size() < 3:
		var index := rng.randi_range(0, candidates.size() - 1)
		offers.append(candidates.pop_at(index))
	return offers

func acquire(id: String, player: Node2D) -> bool:
	if id in relics: return false
	relics.append(id)
	match id:
		"prism":
			player.pierce = mini(4, player.pierce + 2)
			player.damage *= 0.9
		"fang":
			player.kill_heal += 2
			player.max_hp = maxf(1, player.max_hp - 10)
			player.hp = minf(player.hp, player.max_hp)
		"frost": player.frost = true
		"orbit": player.orbitals = 2
		"aegis": player.shield_charges = mini(1, player.shield_charges + 1)
		"dashfire":
			player.dash_burst = true
			player.dash_interval = maxf(1, player.dash_interval - 0.5)
	return true

func use_supply(id: String, world: Node) -> bool:
	if world.state != "playing" or int(supplies.get(id, 0)) <= 0: return false
	if id == "heal" and world.player.hp >= world.player.max_hp: return false
	match id:
		"heal":
			# 恢复预算用尽时**不消耗**补给：东西留在背包里，下一幕预算回满还能用。
			# 这让"什么时候嗑药"变成一个真实的资源抉择，而不是无脑按 Q。
			if world.player.heal(45) <= 0.0:
				world.ui.toast("本幕恢复已用尽：回复药留着，下一幕再用")
				return false
		"barrier": world.player.invulnerable = maxf(world.player.invulnerable, 2.5)
		"bomb":
			# 炸弹先移除敌弹再结算伤害，清屏效果不会删友弹。
			world.combat.projectiles = world.combat.projectiles.filter(func(b): return b.friendly)
			world.combat.explode(world, world.player.position, 240, 85 + world.player.damage, true)
		_: return false
	supplies[id] -= 1
	world.audio.play_sfx("skill", -6, 0.1)
	world.effects.ring(world.player.position, 65, Color("86dfcc"))
	return true

func orbital_positions(player: Node2D) -> Array[Vector2]:
	var result: Array[Vector2] = []
	for i in range(player.orbitals):
		result.append(player.position + Vector2.RIGHT.rotated(orbit_clock * 2.2 + TAU * i / player.orbitals) * 82)
	return result

func tick(dt: float, world: Node) -> void:
	orbit_clock += dt
	shield_clock -= dt
	if "aegis" in relics and shield_clock <= 0:
		world.player.shield_charges = 1
		shield_clock = 12
	if world.player.orbitals > 0 and world.player.orbit_timer <= 0:
		world.player.orbit_timer = 0.6
		for p in orbital_positions(world.player):
			world.combat.explode(world, p, 22, world.player.damage * 0.7, true)
			if world.state != "playing": return
	if not chest_spawned and world.director.elapsed >= 20:
		chest_spawned = true
		pickups.append({"kind":"chest", "p":world.ARENA.get_center() + Vector2(220, 80)})
		world.effects.text(world.ARENA.get_center(), "遗物宝箱出现 · 靠近打开", Color("ffcf86"))
	for i in range(pickups.size() - 1, -1, -1):
		var pickup: Dictionary = pickups[i]
		if pickup.p.distance_to(world.player.position) > 28: continue
		pickups.remove_at(i)
		if pickup.kind == "chest":
			world.audio.play_sfx("rare_pickup",-7,.3)
			world.show_relics()
			return
		else:
			var overflow := stock(str(pickup.kind))
			if overflow>0: world.ui.toast("携行与储备已满：补给折为%d灰币。"%(overflow*2))
			world.audio.play_sfx("pickup", -8)
			world.effects.text(world.player.position, "获得补给", Color("86dfcc"))

func on_kill(world: Node, enemy: Node2D) -> void:
	gold += 5 if enemy.elite else 1
	if not world.player.dead and world.player.kill_heal > 0.0: world.player.heal(world.player.kill_heal)
	if pickups.size() < 24 and enemy.kind != "boss" and world.rng.randf() < 0.12:
		var ids := ["heal", "barrier", "bomb"]
		pickups.append({"kind":ids[world.rng.randi_range(0, 2)], "p":enemy.position})

## 储备不参与战斗快捷键，在安全点转移；两处总量不凭空增加。
const RESERVE_CAP := 12
const SALVAGE_GOLD := 2

## Vector3i(随身增量, 储备增量, 溢出份数)。幕切换可能降低携带上限；
## 已有的超额道具绝不取走，新的份额按同一规则预览并结算。
func stock_split(id: String, amount: int) -> Vector3i:
	if amount <= 0 or not supplies.has(id):
		return Vector3i.ZERO
	var carry := mini(amount, maxi(0, carry_cap - int(supplies[id])))
	var stored := mini(amount - carry, maxi(0, RESERVE_CAP - int(reserve[id])))
	return Vector3i(carry, stored, amount - carry - stored)

func stock(id: String, amount: int = 1) -> int:
	if not supplies.has(id): return 0
	var split := stock_split(id, amount)
	supplies[id] += split.x
	reserve[id] += split.y
	gold += split.z * SALVAGE_GOLD
	return split.z
func restock() -> void:
	for id in supplies:
		var amount := mini(maxi(0, carry_cap-int(supplies[id])),int(reserve[id]))
		supplies[id]+=amount; reserve[id]-=amount
