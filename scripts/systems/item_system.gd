extends RefCounted
## 主动道具系统（v0.4.0 C34/C40）：两个槽位、冷却制、全部参数来自 data/items.json。
##
## 生命周期与清理（必须成立）：
## - 只在 state=="playing" 时 tick/使用；暂停、剧情、升级、结算完全不推进；
## - 换幕/重开/失败一律 clear()：投掷中的炸弹、倒计时的引信、灯标、旋转斩全部清空；
## - 延时炸弹可以“再按一次提前引爆”，也可以自然到时爆炸，两条路径都要能回收。
## 缺图时用程序绘制（draw 由 arena_view 负责），因此没有图片也能玩。
## 场上同时存在的道具效果上限（投掷中的炸弹 + 正在生效的效果）。
##
## **BAL-015 修的是"声明了却没引用"**：这个常量此前叫 `MAX_PENDING` 且**零引用**，
## 于是 `pending` / `actives` 事实上无上限——一个写下来却没生效的护栏，
## 和没有护栏是一样的，但它会让人以为已经有护栏。
##
## 上界取**合并集**而不是只取 `pending`：`pending_count()` 本来就把两者相加，
## 只限 `pending` 会留下"用持续效果绕过上限"的路。名字也随之改准。
## 撞上限时**拒绝使用、且不写冷却、不记 history、不播音效**——
## 否则玩家会为一次没有发生的效果付出代价。
const MAX_ACTIVE_ITEMS := 8
var catalog: Array = []
var owned: Dictionary = {}
var slots: Array[String] = []
var cooldowns: Dictionary = {}
var pending: Array[Dictionary] = []      # 投掷中的炸弹
var actives: Array[Dictionary] = []      # 正在生效的效果（旋转斩/灯标）
var history: Array[String] = []          # 最近使用记录（HUD/成就用）
## 撞上限被拒的次数与是否已提示过。计数是为了**不静默**：
## 一个永远不触发的护栏和一个被触发却没人知道的护栏，都不是好护栏。
var cap_blocked := 0
var _cap_warned := false

func setup(items_data: Variant, slot_count: int = 2) -> void:
	catalog = []
	if items_data is Dictionary:
		catalog = items_data.get("items", [])
	elif items_data is Array:
		catalog = items_data
	owned.clear()
	for entry in catalog:
		if bool(entry.get("start_owned", false)):
			owned[str(entry.id)] = true
		if bool(entry.get("cooldown", 0.0)) and not cooldowns.has(str(entry.id)):
			cooldowns[str(entry.id)] = 0.0
	slots.clear()
	var index := 0
	for entry in catalog:
		if slots.size() >= slot_count:
			break
		if bool(entry.get("start_owned", false)):
			slots.append(str(entry.id))
			index += 1

func definition(id: String) -> Dictionary:
	for entry in catalog:
		if str(entry.id) == id:
			return entry
	return {}

func count_owned() -> int:
	return owned.size()

func owns(id: String) -> bool:
	return bool(owned.get(id, false))

## 商店/奖励获得道具：优先填空槽，否则替换第二个槽（保留第一个槽的直觉）。
func grant(id: String) -> bool:
	if definition(id).is_empty() or owns(id):
		return false
	owned[id] = true
	if slots.size() < 2:
		slots.append(id)
	else:
		slots[1] = id
	if not cooldowns.has(id):
		cooldowns[id] = 0.0
	return true

func cooldown_left(id: String) -> float:
	return maxf(0.0, float(cooldowns.get(id, 0.0)))

func ready(id: String) -> bool:
	return owns(id) and cooldown_left(id) <= 0.0

## 使用槽位（0/1）。返回是否真的用出去了（用于按键盘口）。
func use_slot(world: Node, index: int) -> bool:
	if index < 0 or index >= slots.size():
		return false
	var id: String = slots[index]
	return use(world, id)

func use(world: Node, id: String) -> bool:
	if world.state != "playing" or not ready(id):
		return false
	var entry := definition(id)
	if entry.is_empty():
		return false
	# 延时炸弹的“取消路径”：场上已有自己投出的炸弹时，同键再按 = 提前引爆。
	if str(entry.get("kind", "")) == "bomb":
		# 只引爆“自己这一槽”最早的那一枚；引爆后本次按键就结束，不叠加新炸弹。
		for bomb in pending.duplicate():
			if str(bomb.get("item", "")) == id:
				detonate(world, bomb)
				cooldowns[id] = float(entry.get("cooldown", 8.0))
				history.append(id)
				# 提前引爆是独立成就条件：用 early=true 与自然引爆区分开。
				world.achieve("item_used", {"item_id": id, "early": true, "cleared": 0})
				return true
	# 上限护栏放在**提前引爆之后**：引爆是减少占用，任何时候都该允许；
	# 也放在**写冷却之前**：被拒时不能扣冷却。
	if pending_count() >= MAX_ACTIVE_ITEMS:
		cap_blocked += 1
		if not _cap_warned:
			_cap_warned = true
			world.ui.toast("场上道具已达上限 %d，等它们结算完再用" % MAX_ACTIVE_ITEMS)
		return false
	# 所有道具使用后都进入冷却（投掷炸弹同样受限，否则可以无限投）。
	cooldowns[id] = float(entry.get("cooldown", 6.0))
	match str(entry.get("kind", "")):
		"spin": _use_spin(world, id, entry)
		"bomb":
			pending.append({"item": id, "from": world.player.position, "to": world.aim_position(), "flight": float(entry.get("flight", 0.35)), "flight_total": maxf(0.01, float(entry.get("flight", 0.35))), "fuse": float(entry.get("fuse", 1.6)), "fuse_total": maxf(0.1, float(entry.get("fuse", 1.6))), "radius": float(entry.get("radius", 130.0)), "damage": float(entry.get("damage", 70.0)), "age": 0.0})
			world.ui.toast("%s已投出：落点倒计时结束即爆炸，再按一次可提前引爆" % str(entry.name))
		"flare":
			actives.append({"item": id, "kind": "flare", "p": world.player.position, "radius": float(entry.get("radius", 120.0)), "left": float(entry.get("duration", 6.0))})
			world.ui.toast("%s钉在原地：灯区内敌人迟缓" % str(entry.name))
		"shock":
			_use_shock(world, id, entry)
		_:
			return false
	if str(entry.get("kind", "")) != "bomb":
		cooldowns[id] = float(entry.get("cooldown", 6.0))
	history.append(id)
	world.audio.play_sfx("skill", -5, 0.2, 0.9)
	return true

func _use_spin(world: Node, id: String, entry: Dictionary) -> void:
	actives.append({"item": id, "kind": "spin", "p": world.player.position, "radius": float(entry.get("radius", 118.0)), "left": float(entry.get("duration", 0.55)), "total": float(entry.get("duration", 0.55)), "damage": float(entry.get("damage", 42.0)), "slow": float(entry.get("slow", 2.2))})
	world.effects.ring(world.player.position, float(entry.get("radius", 118.0)), Color("9fe6ff"))
	world.ui.toast("%s：一圈寒光，清弹并冰缓" % str(entry.name))

func _use_shock(world: Node, id: String, entry: Dictionary) -> void:
	var radius := float(entry.get("radius", 150.0))
	world.combat.explode(world, world.player.position, radius, float(entry.get("damage", 55.0)), true)
	for enemy in world.enemies:
		if not enemy.dead and enemy.position.distance_to(world.player.position) <= radius:
			enemy.slow_time = maxf(enemy.slow_time, float(entry.get("slow", 1.6)))
	world.effects.ring(world.player.position, radius, Color("ffdf9f"))

## 提前引爆 / 到时引爆：两条路径共用，保证都能回收。
func detonate(world: Node, bomb: Dictionary) -> void:
	pending.erase(bomb)
	var at: Vector2 = bomb.get("p", bomb.to)
	world.combat.explode(world, at, float(bomb.radius), float(bomb.damage), true)
	world.effects.ring(bomb.to, float(bomb.radius), Color("ff9b52"))
	world.audio.play_sfx("boss", -8, 0.25, 0.8)

## 只在该模拟的时候推进：所有计时都走这里。
func tick(dt: float, world: Node) -> void:
	for id in cooldowns:
		cooldowns[id] = maxf(0.0, float(cooldowns[id]) - dt)
	for i in range(pending.size() - 1, -1, -1):
		var bomb: Dictionary = pending[i]
		bomb.age = float(bomb.age) + dt
		bomb.flight = maxf(0.0, float(bomb.flight) - dt)
		bomb.fuse = float(bomb.fuse) - dt
		# 位置：飞行段按飞行时间插值，落地后停在落点等待引信。
		var progress: float = clampf(1.0 - float(bomb.flight) / float(bomb.flight_total), 0.0, 1.0)
		bomb["p"] = bomb.from.lerp(bomb.to, progress)
		if float(bomb.fuse) <= 0.0:
			detonate(world, bomb)
			world.achieve("item_used", {"item_id": str(bomb.item), "early": false, "cleared": 0})
			if world.state != "playing":
				return
	for i in range(actives.size() - 1, -1, -1):
		var active: Dictionary = actives[i]
		active.left = float(active.left) - dt
		match str(active.kind):
			"spin":
				_apply_spin(world, active)
			"flare":
				for enemy in world.enemies:
					if not enemy.dead and enemy.position.distance_to(active.p) <= float(active.radius):
						enemy.slow_time = maxf(enemy.slow_time, 0.3)
		if float(active.left) <= 0.0:
			if str(active.kind) == "spin":
				# 清弹数量在旋转结束时统计：这才是“一圈寒光”真正清掉的弹药数。
				world.achieve("item_used", {"item_id": str(active.item), "early": false, "cleared": int(active.get("cleared", 0))})
			actives.remove_at(i)

## 旋转斩：清弹 + 伤害 + 冰缓。清弹只清敌方弹丸，不碰友方。
func _apply_spin(world: Node, active: Dictionary) -> void:
	active["cleared"] = int(active.get("cleared", 0))
	for i in range(world.combat.projectiles.size() - 1, -1, -1):
		var bullet: Dictionary = world.combat.projectiles[i]
		if bool(bullet.friendly):
			continue
		if bullet.p.distance_to(active.p) <= float(active.radius):
			world.combat.projectiles.remove_at(i)
			active["cleared"] = int(active["cleared"]) + 1
	if not active.has("hit_ids"):
		active["hit_ids"] = []
	for enemy in world.enemies.duplicate():
		if enemy.dead or enemy.get_instance_id() in active["hit_ids"]:
			continue
		if enemy.position.distance_to(active.p) <= float(active.radius) + enemy.radius:
			active["hit_ids"].append(enemy.get_instance_id())
			world.combat.hurt_enemy(world, enemy, float(active.damage))
			if world.state != "playing":
				return
			enemy.slow_time = maxf(enemy.slow_time, float(active.slow))

## 换幕 / 重开 / 失败：全部清空（含投掷中的炸弹与正在生效的效果）。
func clear() -> void:
	pending.clear()
	actives.clear()
	# 换幕/重开后重新允许提示：上一次的警告不该压住这一局的。
	_cap_warned = false

func pending_count() -> int:
	return pending.size() + actives.size()

## HUD 用的一行状态：两个槽位的名称与冷却。
func status_text() -> String:
	var parts: Array[String] = []
	for i in range(slots.size()):
		var id: String = slots[i]
		var entry := definition(id)
		var left := cooldown_left(id)
		var key := "Z" if i == 0 else "X"
		parts.append("%s %s%s" % [key, str(entry.get("name", id)), "" if left <= 0.0 else "（%.0fs）" % left])
	if pending.size() > 0:
		parts.append("引信 %.1fs" % maxf(0.0, float(pending[0].fuse)))
	return "　".join(parts)

## 商店用：可购买但尚未拥有的道具。
func purchasable() -> Array:
	var result: Array = []
	for entry in catalog:
		if not owns(str(entry.id)) and int(entry.get("price", 0)) > 0:
			result.append(entry)
	return result
