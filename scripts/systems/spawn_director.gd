extends RefCounted
## 受威胁预算、数量和安全距离共同约束的随机刷新。
const COSTS := {"crawler":1.0, "runner":1.7, "brute":3.0, "caster":2.5, "boss":8.0, "archer":2.5, "bomber":2.0, "summoner":4.0, "sentinel":3.5}
func choose_kind(world: Node) -> String:
	var stage: Dictionary = world.director.current()
	var pool: Array = stage.pool.duplicate()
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

func can_afford(world: Node, kind: String) -> bool:
	var spent := 0.0
	for enemy in world.enemies:
		if not enemy.dead: spent += float(COSTS[enemy.kind]) * (1.5 if enemy.elite else 1.0)
	var budget: float = 12.0 + world.director.index * 7.0 + minf(world.director.elapsed * 0.18, 16) + minf(world.director.cycle * 3, 12)
	return spent + float(COSTS[kind]) <= budget
