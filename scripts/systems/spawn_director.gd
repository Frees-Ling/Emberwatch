extends RefCounted
## 受威胁预算、数量和安全距离共同约束的随机刷新。
const COSTS := {"crawler":1.0, "runner":1.7, "brute":3.0, "caster":2.5, "boss":8.0, "archer":2.5, "bomber":2.0, "summoner":4.0, "sentinel":3.5}
## 出怪组合（C37）：按章节序号/轮次解锁模板，模板只改“出什么”，预算与安全出生仍然照旧。
func combos_available(world: Node) -> Array:
	var index: int = world.pressure_index()
	var result: Array = []
	for combo in world.data.spawns.get("combos", []):
		if int(combo.get("from_index", 0)) <= index:
			result.append(combo)
	return result

func pick_combo(world: Node) -> Dictionary:
	var pool := combos_available(world)
	if pool.is_empty():
		return {}
	var total: int = 0
	for combo in pool:
		total += maxi(1, int(combo.get("weight", 1)))
	var roll: int = world.rng.randi_range(1, total)
	for combo in pool:
		roll -= maxi(1, int(combo.get("weight", 1)))
		if roll <= 0:
			return combo
	return pool[pool.size() - 1]

## 精英协同（C37）：精英给附近敌人小幅加速/增伤，逼迫玩家先处理精英，而不是无脑绕圈。
func apply_elite_aura(world: Node) -> void:
	var aura: Dictionary = world.data.spawns.get("elite_aura", {})
	if aura.is_empty():
		return
	var radius: float = float(aura.get("radius", 190.0))
	for enemy in world.enemies:
		enemy.aura_speed = 1.0
		enemy.aura_damage = 1.0
	for elite in world.enemies:
		if elite.dead or not elite.elite:
			continue
		for enemy in world.enemies:
			if enemy == elite or enemy.dead:
				continue
			if enemy.position.distance_to(elite.position) <= radius:
				enemy.aura_speed = maxf(enemy.aura_speed, float(aura.get("speed", 1.12)))
				enemy.aura_damage = maxf(enemy.aura_damage, float(aura.get("damage", 1.08)))

func choose_kind(world: Node) -> String:
	var stage: Dictionary = world.director.current()
	var pool: Array = stage.pool.duplicate()
	# 组合模板给池子加权：同一章节后期会出现更成体系的敌人搭配。
	var combo: Dictionary = pick_combo(world)
	if not combo.is_empty():
		pool = (combo.get("pool", pool) as Array).duplicate()
		pool = pool.filter(func(kind): return str(kind) in stage.pool)
	# 每幕前 10 秒先让玩家认识基础敌人，再混合高级行为。
	if world.director.elapsed < 10:
		pool = ["crawler", "crawler", "runner"]
	pool = pool.filter(func(kind): return can_afford(world, str(kind)))
	if pool.is_empty(): return ""
	return str(pool[world.rng.randi_range(0, pool.size() - 1)])
func position_for(world: Node, radius: float) -> Vector2:
	var best := Vector2.ZERO
	var best_distance := -1.0
	for i in range(16):
		var candidate: Vector2
		match world.rng.randi_range(0, 3):
			0: candidate = Vector2(world.ARENA.position.x + radius, world.rng.randf_range(155, 700))
			1: candidate = Vector2(world.ARENA.end.x - radius, world.rng.randf_range(155, 700))
			2: candidate = Vector2(world.rng.randf_range(80, 1200), world.ARENA.position.y + radius)
			_: candidate = Vector2(world.rng.randf_range(80, 1200), world.ARENA.end.y - radius)
		var distance := candidate.distance_to(world.player.position)
		if distance > best_distance:
			best = candidate
			best_distance = distance
		if distance >= 230: return candidate
	return best

## 威胁预算：决定"场上同时能有多少敌人"。这是后期压力的主旋钮。
##
## v0.4.0 的写法用 director.index，而长夜纪事的章节永远把 index 重置成 0，
## 于是第 1 章和第 7 章的同时在场敌人上限完全一样——后期只有血量和间隔在变，
## 玩家感受到的是"更肉的同样的怪"，而不是"更难的战场"。v0.4.1 改用 pressure_index()，
## 长夜纪事按章节在路线里的位置从 0 递增到 6。旧三幕仍按幕序号（0/1/2）保持不变。
func threat_budget(world: Node) -> float:
	var per_index := 2.0
	var index := float(world.pressure_index())
	if not world.director.is_chronicle():
		per_index = 7.0
		index = float(world.director.index)
	return 12.0 + index * per_index + minf(world.director.elapsed * 0.18, 16.0) + minf(world.director.cycle * 3.0, 12.0)

func can_afford(world: Node, kind: String) -> bool:
	var spent := 0.0
	for enemy in world.enemies:
		if not enemy.dead: spent += float(COSTS[enemy.kind]) * (1.5 if enemy.elite else 1.0)
	return spent + float(COSTS[kind]) <= threat_budget(world)
