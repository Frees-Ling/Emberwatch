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
	# 角色配额闸门（v0.6.0 分层）。**先于预算**判定：两者是不同的修法
	# （配额是"这一类同时最多几只"，预算是"这一帧还买不买得起"），
	# 先记配额才能回答"是被类别挡住还是被钱挡住"。
	var before_quota: int = pool.size()
	pool = pool.filter(func(kind): return quota_allows(world, str(kind)))
	last_quota_block = ""
	if pool.is_empty():
		last_quota_block = "quota" if before_quota > 0 else ""
		last_block = "no_pool"
		last_combo = ""
		return ""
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
const SAFE_ENTRY_DISTANCE := 230.0

func position_for(world: Node, radius: float) -> Vector2:
	var bounds: Rect2 = world.ARENA.grow(-radius)
	var best := bounds.position
	var best_sq := -1.0
	for attempt in range(16):
		var candidate: Vector2
		match world.rng.randi_range(0, 3):
			0: candidate = Vector2(bounds.position.x, world.rng.randf_range(bounds.position.y, bounds.end.y))
			1: candidate = Vector2(bounds.end.x, world.rng.randf_range(bounds.position.y, bounds.end.y))
			2: candidate = Vector2(world.rng.randf_range(bounds.position.x, bounds.end.x), bounds.position.y)
			_: candidate = Vector2(world.rng.randf_range(bounds.position.x, bounds.end.x), bounds.end.y)
		var sq := candidate.distance_squared_to(world.player.position)
		if sq >= SAFE_ENTRY_DISTANCE * SAFE_ENTRY_DISTANCE: return candidate
		if sq > best_sq:
			best = candidate
			best_sq = sq
	# 随机候选全在玩家身边时，四个角中最远的点仍有确定解。
	for corner: Vector2 in [bounds.position, bounds.end, Vector2(bounds.position.x, bounds.end.y), Vector2(bounds.end.x, bounds.position.y)]:
		var sq := corner.distance_squared_to(world.player.position)
		if sq > best_sq:
			best = corner
			best_sq = sq
	return best

## 一次机会只从一边进场。先在边上整体平移队形，再投到真实导航格；
## 不足以容纳整队就少出几只，绝不把贴角成员钳到同一点或刷到脚下。
func squad_sites(world: Node, count: int, radius: float) -> Array[Vector2]:
	var sites: Array[Vector2] = []
	var spread := maxf(radius * 2.0, squad_spread(world))
	var bounds: Rect2 = world.ARENA.grow(-radius)
	var span := spread * float(count - 1) * 0.5
	for attempt in range(3):
		var anchor := position_for(world, radius)
		var vertical := is_equal_approx(anchor.x, bounds.position.x) or is_equal_approx(anchor.x, bounds.end.x)
		var axis := 1 if vertical else 0
		var half := minf(span, bounds.size[axis] * 0.5)
		anchor[axis] = clampf(anchor[axis], bounds.position[axis] + half, bounds.end[axis] - half)
		for offset: float in squad_offsets(count, spread):
			var site := anchor
			site[axis] += offset
			if site[axis] < bounds.position[axis] or site[axis] > bounds.end[axis]: continue
			if world.depth_enabled:
				var nav = world.campaign_world.navigation
				if not nav.initialized: continue
				var cell: Vector2i = nav.closest_open(nav.cell(site))
				if nav.astar.is_point_solid(cell): continue
				site = nav.astar.get_point_position(cell)
				if not nav.walkable(site, radius): continue
			if site.distance_squared_to(world.player.position) < SAFE_ENTRY_DISTANCE * SAFE_ENTRY_DISTANCE: continue
			var overlaps := false
			for other in sites:
				if other.distance_squared_to(site) < 4.0 * radius * radius:
					overlaps = true
					break
			if not overlaps: sites.append(site)
		if not sites.is_empty(): break
	return sites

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
	if role_of(world, kind) == "swarm":
		# 廉价小怪走**独立预算**，不与远程/爆燃/精英争抢额度。
		return swarm_spent(world) + cost_of(kind) <= swarm_budget(world)
	var spent := 0.0
	for enemy in world.enemies:
		if not enemy.dead: spent += cost_of(str(enemy.kind)) * (1.5 if enemy.elite else 1.0)
	return spent + cost_of(kind) <= threat_budget(world)

# ---------------------------------------------------------------- 分层：角色、配额、成群

## 威胁成本：表里没有的 kind 回落到 1.0，而不是抛 KeyError。
## `charger` 就是这种情况——它在 COSTS 里没有条目，但脚本存在且可被 summoner 之外的路径生成。
func cost_of(kind: String) -> float:
	return float(COSTS.get(kind, 1.0))

## 角色分工。数据来自 data/spawns.json → roles.assign；缺数据时回落到「按成本二分」
## ——只用 COSTS 也能得出合理分组，保证没有 spawns.json 时行为不变。
func role_of(world: Node, kind: String) -> String:
	var assign: Dictionary = (world.data.spawns.get("roles", {}) as Dictionary).get("assign", {})
	if assign.has(kind):
		return str(assign[kind])
	var kinds: Array = world.director.curve.swarm_kinds()
	if kind in kinds:
		return "swarm"
	return "heavy"

## 某一角色的同屏配额（按章节位置）。返回 0 表示**不设配额**（由 `quota_allows` 显式放行）。
func role_quota(world: Node, role: String) -> int:
	var table: Dictionary = (world.data.spawns.get("roles", {}) as Dictionary).get("quotas", {})
	var list = table.get(role, null)
	if not list is Array or list.is_empty():
		return 0
	var position: int = world.director.route_position() if world.director.is_chronicle() else 1
	return maxi(0, int(list[clampi(position - 1, 0, list.size() - 1)]))

## 场上各角色的存活数。一次遍历，O(n)。
func role_counts(world: Node) -> Dictionary:
	var counts: Dictionary = {}
	for enemy in world.enemies:
		if enemy.dead:
			continue
		var role := role_of(world, str(enemy.kind))
		counts[role] = int(counts.get(role, 0)) + 1
	return counts

## 配额闸门：**只约束威胁类角色**，swarm 不占配额（配额 0 = 不设限）。
##
## 为什么 swarm 不设配额：它的规模由 swarm 预算决定，而预算已经随章节曲线增长——
## 再加一道固定配额，等于用一个常数去卡一条曲线，后期会先把小怪卡死，
## 那正是"怪潮加不上去"的老问题换了个位置复发。
func quota_allows(world: Node, kind: String) -> bool:
	var role := role_of(world, kind)
	var quota := role_quota(world, role)
	if quota <= 0:
		return true
	return int(role_counts(world).get(role, 0)) < quota

## swarm 预算：base × 章节曲线 × 幕内峰谷 × 涌潮。与威胁预算同源同形，只是池子分开。
func swarm_budget(world: Node) -> float:
	if not world.director.is_chronicle():
		# 旧三幕 / 猎场 / 无尽：保留 v0.5.0 手感，swarm 不单独供（回落到威胁预算即可）。
		return threat_budget(world)
	var base: float = float(world.director.curve.swarm_budget_base())
	# 走**专用曲线** chapter_curve.swarm（0.2→1.6），不是 budget（1.0→1.4）。
	# 用 budget 的后果实测过：首章第 1 幕的同屏数从 6.3 直接翻到 12.6，
	# 而终章只多 40%——首章堆满、终章没变，方向正好与需求相反。
	base *= world.director.curve.curve_at("swarm", world.director.route_position())
	base *= world.director.curve.act_profile(world.director.act_index)
	base *= maxf(0.3, float(world.director.surge.get("budget", 1.0)))
	return base

func swarm_spent(world: Node) -> float:
	var spent := 0.0
	for enemy in world.enemies:
		if enemy.dead:
			continue
		if role_of(world, str(enemy.kind)) == "swarm":
			spent += cost_of(str(enemy.kind)) * (1.5 if enemy.elite else 1.0)
	return spent

## 一次出怪机会应该放几只。威胁单位恒为 1（每条预警都要能被单独读到）；
## swarm 角色在后期成群入场，从**同一条边**进来，形成压迫站位而不是四面均匀刷新。
func batch_size(world: Node, kind: String) -> int:
	var cfg: Dictionary = world.data.spawns.get("squads", {})
	if cfg.is_empty():
		return 1
	var position: int = world.director.route_position() if world.director.is_chronicle() else 1
	if position < int(cfg.get("from_position", 3)):
		return 1
	if bool(cfg.get("swarm_only", true)) and role_of(world, kind) != "swarm":
		return 1
	var sizes: Array = cfg.get("size", [])
	if not sizes is Array or sizes.is_empty():
		return 1
	return maxi(1, int(sizes[clampi(position - 1, 0, sizes.size() - 1)]))

func squad_spread(world: Node) -> float:
	return maxf(0.0, float(world.data.spawns.get("squads", {}).get("spread", 0.0)))

## 同一条边上的小队成员偏移：沿出生边排列，不是随机散布——
## 队形协同要"看起来像一队"，随机散布会读成"同时刷了几只"。
##
## 边与轴向由 `position_for` 决定，所以这里只给一个沿边的标量偏移，由主控制器施加。
func squad_offsets(count: int, spread: float) -> Array:
	var result: Array = []
	if count <= 1:
		return [0.0]
	var span: float = spread * float(count - 1)
	for i in range(count):
		result.append(float(i) * spread - span * 0.5)
	return result

## 上一次 choose_kind 是否被角色配额挡住（RunMetrics 用）。
## 与 `last_block` 分开：配额挡和预算挡是**不同的修法**（改配额 vs 改预算）。
var last_quota_block := ""
