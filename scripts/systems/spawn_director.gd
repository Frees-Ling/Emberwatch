extends RefCounted
## 受威胁预算、数量和安全距离共同约束的随机刷新。
const COSTS := {"crawler":1.0, "runner":1.7, "brute":3.0, "caster":2.5, "boss":8.0, "archer":2.5, "bomber":2.0, "summoner":4.0, "sentinel":3.5}
## 上一次 choose_kind 的空池原因（""/ "budget" / "no_pool"）与选中的组合 id。
## 由主控制器读进 RunMetrics——三个出怪闸门此前全静默，「被谁挡住」无从回答。
var last_block := ""
var last_combo := ""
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
##
## v0.6.0 修正：`aura_damage` 从 C37 起就被写入，但**全项目从来没有读取点**——
## data/spawns.json 里声明的 +8% 增伤一直是死数据。现在由 EnemyBase.hit_contact()
## 读取并乘进接触伤害，精英的"协同"才真的同时包含速度与伤害两条。
func apply_elite_aura(world: Node) -> void:
	var aura: Dictionary = world.data.spawns.get("elite_aura", {})
	if aura.is_empty():
		return
	var radius: float = float(aura.get("radius", 190.0))
	for enemy in world.enemies:
		enemy.aura_speed = 1.0
		enemy.aura_damage = 1.0
		enemy.aura_source = false
	for elite in world.enemies:
		if elite.dead or not elite.elite:
			continue
		for enemy in world.enemies:
			if enemy == elite or enemy.dead:
				continue
			if enemy.position.distance_to(elite.position) <= radius:
				enemy.aura_speed = maxf(enemy.aura_speed, float(aura.get("speed", 1.12)))
				enemy.aura_damage = maxf(enemy.aura_damage, float(aura.get("damage", 1.08)))
				enemy.aura_source = true

func choose_kind(world: Node) -> String:
	var stage: Dictionary = world.director.current()
	var pool: Array = stage.pool.duplicate()
	# 组合模板给池子加权：同一章节后期会出现更成体系的敌人搭配。
	var combo: Dictionary = pick_combo(world)
	if not combo.is_empty():
		pool = (combo.get("pool", pool) as Array).duplicate()
		pool = pool.filter(func(kind): return str(kind) in stage.pool)
	# 幕首热身：先让玩家认识这一章的敌人，再混合高级行为。
	#
	# v0.5.0 的写法是「整章的前 10 秒强制 crawler/crawler/runner」，副作用有两个：
	#   1 它同时覆盖掉组合模板与幕的 pool_add，于是**每一章的开局第一波完全一样**——
	#     玩家刚打完第 1 章，第 7 章开门还是同样的三只；
	#   2 它按章计时，第 2 幕之后不再触发，热身实际上只发生在整章开头。
	# 现在改成：按**幕**计时（默认 4 秒），并且从**当前幕自己的池子**里挑最便宜的种类，
	# 热身保留、章节特色不再被抹掉。时长写在 data/spawns.json 的 warmup_seconds。
	if world.director.act_elapsed < warmup_seconds(world):
		var warm := pool.filter(func(kind): return float(COSTS.get(str(kind), 9.0)) <= 2.0)
		pool = warm if not warm.is_empty() else ["crawler"]
	var before_budget: int = pool.size()
	pool = pool.filter(func(kind): return can_afford(world, str(kind)))
	if pool.is_empty():
		# 区分两种空池：预算买不起任何种类，还是池子本身就没有候选。
		# 报告要能回答「是被钱挡住还是被数据挡住」，这两者是不同的修法。
		last_block = "budget" if before_budget > 0 else "no_pool"
		last_combo = ""
		return ""
	last_block = ""
	last_combo = str(combo.get("id", ""))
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

## 幕首热身时长：数据可调，缺省 4 秒。取不到导演数据时返回 0（不热身）。
func warmup_seconds(world: Node) -> float:
	var value: float = float(world.data.spawns.get("warmup_seconds", 4.0))
	return maxf(0.0, value)

## 威胁预算：决定"场上同时能有多少敌人"。这是后期压力的主旋钮。
##
## 三层来历，缺一层都会退化成"后期只变肉不变难"：
##   v0.4.0 用 director.index，长夜纪事恒为 0 → 首章与终章同屏上限一样；
##   v0.4.1 改用 pressure_index()（按章节在路线里的位置），但那只是 per_index=2 的线性项；
##   v0.6.0 把线性项交给 data/difficulty.json 的 chapter_curve.budget（可表格化、可断言），
##          再乘上幕内峰谷与涌潮。同时**cap 仍然生效**：预算是"能花多少"，
##          cap 是"屏幕上最多几只"，两者必须同时满足。
func threat_budget(world: Node) -> float:
	if not world.director.is_chronicle():
		# 旧三幕 / 猎场 / 无尽：完全保留 v0.5.0 的公式与手感（曲线只服务长夜纪事）。
		var legacy_index := float(world.director.index)
		return 12.0 + legacy_index * 7.0 + minf(world.director.elapsed * 0.18, 16.0) + minf(world.director.cycle * 3.0, 12.0)
	var base: float = 12.0 + minf(world.director.elapsed * 0.18, 16.0)
	base *= world.director.curve.budget_multiplier(
		world.director.route_position(), world.director.act_index, world.director.difficulty)
	base *= maxf(0.3, float(world.director.surge.get("budget", 1.0)))
	return base

func can_afford(world: Node, kind: String) -> bool:
	var spent := 0.0
	for enemy in world.enemies:
		if not enemy.dead: spent += float(COSTS[enemy.kind]) * (1.5 if enemy.elite else 1.0)
	return spent + float(COSTS[kind]) <= threat_budget(world)
