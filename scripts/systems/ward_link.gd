extends RefCounted
## 祭司护佑（v0.6.0）：把"优先处理支援单位"从一句提示变成一条看得见的规则。
##
## 为什么需要它：v0.5.0 的支援单位（唤灰祭司、断光哨戒）和普通敌人之间**没有任何关系**，
## 玩家把它们当"血多一点的怪"处理就行；data/briefings.json 里写着"优先击杀祭司"，
## 但游戏里没有任何机制支持这句话。护佑把这句话变成真的：
##
## 规则（数据驱动，见 data/spawns.json → ward）：
##   1 每个存活的祭司/哨戒最多结 {max_links} 条护佑链，链向半径 {radius} 内、
##      优先级最高（离祭司最近）的非支援敌人；
##   2 被结链的敌人受到的伤害有 {transfer} 比例**转移给祭司**（先扣祭司的血，再扣自己）；
##      因此无脑打小怪会先把祭司"打醒"，而不是白打；
##   3 祭司倒下时链立刻消失（每帧重算，不留状态）；
##   4 结链/断链都有可读反馈：画一条发光链 + 结链瞬间的一次提示与音效；
##   5 容器语义：链是**每帧从存活敌人派生的**，不持有引用、不进任何持久容器，
##      因此换幕/重开/死亡不需要额外清理路径，也不会出现悬空引用。
##
## 公平性：护佑只改"先打谁"，不改伤害数值上限；转移比例 ≤ 0.5，
## 且祭司自己不会因此回血（不是治疗，是转嫁）。

const DEFAULT := {"radius": 230.0, "max_links": 4, "transfer": 0.3, "sources": ["summoner", "sentinel"]}

var radius := 230.0
var max_links := 4
var transfer := 0.3
var sources: Array = ["summoner", "sentinel"]
## 当前帧的链：{source_id: {target_id: true}}，渲染层只读。
var links: Dictionary = {}
var last_event := ""
var link_events := 0
var _previous_total := 0

func setup(config: Dictionary) -> void:
	var merged: Dictionary = DEFAULT.duplicate()
	for key in config:
		merged[key] = config[key]
	radius = maxf(60.0, float(merged.get("radius", 230.0)))
	max_links = clampi(int(merged.get("max_links", 4)), 0, 6)
	transfer = clampf(float(merged.get("transfer", 0.3)), 0.0, 0.5)
	sources = (merged.get("sources", ["summoner", "sentinel"]) as Array).duplicate()
	links.clear()

func enabled() -> bool:
	return max_links > 0 and transfer > 0.0 and not sources.is_empty()

## 每个敌人被谁护佑（instance_id → 祭司 instance_id）。每帧重建，不做增量。
func rebuild(world: Node) -> void:
	links.clear()
	if not enabled():
		return
	var guardians: Array = []
	var wards: Array = []
	for enemy in world.enemies:
		# 链是**每帧派生**的状态：先把上一帧的标记全部清掉再重建。
		# 不这样做的话，祭司被打倒的那一帧，被护佑者身上还留着指向已死祭司的 id，
		# 直到它下一次挨打才会被清掉（渲染层也会多画一帧幽灵链）。
		enemy.ward_source = 0
		if enemy.dead:
			continue
		if str(enemy.kind) in sources:
			guardians.append(enemy)
		else:
			wards.append(enemy)
	if guardians.is_empty() or wards.is_empty():
		return
	var previous := _previous_total
	_previous_total = 0
	for guardian in guardians:
		var near: Array = wards.filter(func(w): return w.position.distance_to(guardian.position) <= radius)
		# 只在候选真的多于上限时才排序：sort_custom 的比较器是脚本调用，
		# 每帧对每个祭司排一次在敌人多的时候是白花的开销。
		if near.size() > max_links:
			near.sort_custom(func(a, b): return a.position.distance_squared_to(guardian.position) < b.position.distance_squared_to(guardian.position))
		var linked: Array = []
		for ward in near:
			if linked.size() >= max_links:
				break
			# 一个目标只跟一个祭司结链：避免多个祭司叠乘转移比例，让伤害计算不可解释。
			if int(ward.ward_source) != 0:
				continue
			ward.ward_source = guardian.get_instance_id()
			linked.append(ward.get_instance_id())
		if not linked.is_empty():
			links[guardian.get_instance_id()] = linked
			_previous_total += linked.size()
	if _previous_total != previous:
		last_event = "护佑链 %d 条" % _previous_total
		if _previous_total > previous:
			link_events += 1

## 在敌人被清除或被击杀之后调用一次，清掉它留下的 ward_source 标记。
## 由于 EnemyBase.ward_source 随节点一起销毁，这里只需要在**换幕前**把还活着的敌人清干净。
func clear_marks(world: Node) -> void:
	for enemy in world.enemies:
		enemy.ward_source = 0
	links.clear()
	_previous_total = 0

## 伤害结算入口：amount 打在被护佑的敌人身上时，返回 {to_target, to_guardian}。
## guardian 无效（已死/已释放）时全额给目标，不会凭空吃掉伤害。
func split(world: Node, enemy: Node2D, amount: float) -> Dictionary:
	if not enabled() or int(enemy.ward_source) == 0:
		return {"to_target": amount, "to_guardian": 0.0, "guardian": null}
	var guardian = instance_from_id(int(enemy.ward_source))
	if not is_instance_valid(guardian) or guardian.dead or not str(guardian.kind) in sources:
		enemy.ward_source = 0
		return {"to_target": amount, "to_guardian": 0.0, "guardian": null}
	var moved: float = amount * transfer
	return {"to_target": amount - moved, "to_guardian": moved, "guardian": guardian}

## HUD 用：只在场上有链时才显示。
func status_text() -> String:
	if _previous_total <= 0:
		return ""
	return "护佑 %d 链" % _previous_total

## 渲染用：返回 [[祭司位置, 被护佑者位置], ...]。渲染层只读，不改状态。
func link_positions(world: Node) -> Array:
	var result: Array = []
	for id in links:
		var guardian = instance_from_id(int(id))
		if not is_instance_valid(guardian) or guardian.dead:
			continue
		for target_id in links[id]:
			var target = instance_from_id(int(target_id))
			if is_instance_valid(target) and not target.dead:
				result.append([guardian.position, target.position])
	return result
