extends RefCounted
const Keymap = preload("res://scripts/systems/keymap_text.gd")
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
## 每个槽位对应的**动作 id**（`data/items.json` 的 `slot_keys`）。
## 存在的唯一理由：HUD 与角色页要显示真实的当前键位。
## 事故 BAL-018：这个数据字段此前**从未被读取**，而三处（本文件的 status_text、
## character_sheet、拾取提示）各自把 "Z"/"X" 写死——玩家一旦改键，三处同时说谎。
## 项目自己早就立了规则（见 keymap_text.gd 与 help_layer.gd）：键位文本只能
## 运行时从 InputMap 读。这里就是那个漏网的地方。
var slot_actions: Array[String] = []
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
	cooldowns.clear()
	history.clear()
	cap_blocked = 0
	_cap_warned = false
	clear()
	if items_data is Dictionary:
		catalog = items_data.get("items", [])
	elif items_data is Array:
		catalog = items_data
	# 槽位动作名来自数据；数据没写就退回默认，绝不在这里再写一份键名（那是文本，不是动作）。
	slot_actions.clear()
	if items_data is Dictionary:
		for action in (items_data.get("slot_keys", []) as Array):
			slot_actions.append(str(action))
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

## 只读：用同一当前槽位的道具 ID 找到最先投出的有效炸弹。
func pending_bomb_for(id: String) -> Dictionary:
	if id.is_empty(): return {}
	for bomb in pending:
		var fuse := float(bomb.get("fuse", 0.0))
		if str(bomb.get("item", "")) == id and is_finite(fuse) and fuse > 0.0:
			return bomb
	return {}

func use(world: Node, id: String) -> bool:
	if world.state != "playing" or world.player.dead or not owns(id):
		return false
	var entry := definition(id)
	var item_kind := str(entry.get("kind", ""))
	if item_kind not in ["spin", "bomb", "flare", "rain", "ember", "shock"]:
		return false
	# 本键先处理在场炸弹，而不是尝试新投放：冷却及满员都不拦截引爆。
	if item_kind == "bomb":
		var bomb := pending_bomb_for(id)
		if not bomb.is_empty():
			detonate(world, bomb)
			history.append(id)
			world.achieve("item_used", {"item_id": id, "early": true, "cleared": 0})
			return true
	if not ready(id):
		return false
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
	match item_kind:
		"spin": _use_spin(world, id, entry)
		"bomb":
			pending.append({"item": id, "from": world.player.position, "to": world.aim_position(), "flight": float(entry.get("flight", 0.35)), "flight_total": maxf(0.01, float(entry.get("flight", 0.35))), "fuse": float(entry.get("fuse", 1.6)), "fuse_total": maxf(0.1, float(entry.get("fuse", 1.6))), "radius": float(entry.get("radius", 130.0)), "damage": float(entry.get("damage", 70.0)), "age": 0.0})
			var binding := key_label_for(id)
			var prompt := "%s已投出：引信走完自动爆炸" % str(entry.name)
			if not binding.is_empty(): prompt += "；再按 %s 可在当前位置引爆" % binding
			world.ui.toast(prompt)
		"flare":
			actives.append({"item": id, "kind": "flare", "p": world.player.position, "radius": float(entry.get("radius", 120.0)), "left": float(entry.get("duration", 6.0))})
			world.vision.refresh(world)
			world.ui.toast("%s钉在原地：照亮灯区并迟缓敌人，持续%.0f秒" % [str(entry.name), float(entry.get("duration", 6.0))])
		"rain", "ember":
			var tag := "wet" if str(entry.kind)=="rain" else "ash"
			for e in world.enemies.duplicate():
				if not e.dead and e.position.distance_to(world.player.position)<float(entry.radius):
					if world.depth_enabled: world.weapons.react.hit(world,e,tag,world.player.damage)
					world.combat.hurt_enemy(world,e,float(entry.damage))
					if world.state!="playing": break
			if tag=="wet": clear_enemy_bullets(world,world.player.position,float(entry.radius))
		"shock":
			_use_shock(world, id, entry)
		_:
			return false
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

## 已飞行的炸弹使用真实位置；首次物理帧或旧档缺 p 时，使用同一飞行插值而不是瞬移到落点。
static func bomb_position(bomb: Dictionary) -> Vector2:
	var destination: Vector2 = bomb.to
	var current: Variant = bomb.get("p")
	if current is Vector2 and current.is_finite(): return current
	var origin: Vector2 = bomb.get("from", destination)
	var total := maxf(0.01, float(bomb.get("flight_total", 0.35)))
	var progress := clampf(1.0 - float(bomb.get("flight", total)) / total, 0.0, 1.0)
	return origin.lerp(destination, progress)

## 提前引爆 / 到时引爆：两条路径共用实际爆心。
func detonate(world: Node, bomb: Dictionary) -> void:
	pending.erase(bomb)
	var at := bomb_position(bomb)
	world.combat.explode(world, at, float(bomb.radius), float(bomb.damage), true)
	world.effects.ring(at, float(bomb.radius), Color("ff9b52"))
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

## 第 index 个槽位绑定的动作 id。缺省为 item_1 / item_2（与 main.gd 的 InputMap 注册一致）。
func action_for_slot(index: int) -> String:
	if index >= 0 and index < slot_actions.size():
		return slot_actions[index]
	return ["item_1", "item_2"][index] if index >= 0 and index < 2 else ""


## 某个道具当前占用槽位的键位文本。不在槽里时返回空串。
func key_label_for(id: String) -> String:
	return Keymap.label_for(action_for_slot(slots.find(id)))


func pending_count() -> int:
	return pending.size() + actives.size()

## HUD 用的一行状态：两个槽位的名称与冷却。
func status_text() -> String:
	var parts: Array[String] = []
	for i in range(slots.size()):
		var id: String = slots[i]
		var entry := definition(id)
		var left := cooldown_left(id)
		# 键位文本运行时读 InputMap，不写死——写死会在玩家改键后说谎。
		var key := Keymap.label_for(action_for_slot(i))
		if key == "":
			key = "?"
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

func clear_enemy_bullets(world: Node, at: Vector2, radius: float) -> void:
	world.combat.projectiles=world.combat.projectiles.filter(func(b): return b.friendly or b.p.distance_to(at)>radius)
