extends RefCounted
## 灯链：守灯章节的场地机制管理（次灯充能 / 灯区迟缓 / 主灯修复 / 吹熄与打灭）。
##
## 规则（数据驱动，只在声明了 `lamps` 的章节生成）：
## - 玩家站进次灯半径内充能，充满即点亮；离开则进度缓慢回落；
## - 点亮后：灯区内近战敌人迟缓，主灯缓慢回血（这是本章唯一的恢复手段）；
## - 近战敌人停在灯旁会累积“吹熄”，进度条走完灯就熄灭；杀掉敌人则进度回落；
## - 预警攻击（范围爆炸、光束）落在灯区会立刻打灭次灯：不要把重击引进灯下。
## 失败/恢复语义：次灯熄灭不是任务失败，只是失去迟缓和修复；可以重新点亮。
const Lamp = preload("res://scripts/systems/lamp.gd")
const MELEE := ["crawler", "runner", "brute", "bomber", "boss"]
const REPAIR_PER_LAMP := 1.2
## 吹熄发生在整盏灯的半径内：灰潮“压在灯下”就会把灯闷熄，
## 而不是只擦边路过；配合灯区迟缓，玩家有足够时间在灯下把它们清掉。
const SNUFF_RADIUS_RATIO := 1.0
const SNUFF_PER_ENEMY := 1.0
const SNUFF_CAP := 2.6
const MAX_LAMPS := 4

var lamps: Array = []
var elapsed := 0.0
var snuffed_total := 0
var relit_total := 0
var snuff_time := 3.2
var charge_mult := 1.0
var last_event := ""
## 灯链共鸣（v0.6.0）：全部次灯亮着时由主控制器把灯区放大。
## 灯链本身不判断共鸣，避免场地对象反向依赖主控制器的状态。
var halo_multiplier := 1.0

func setup(mission: Dictionary) -> void:
	lamps.clear()
	charge_mult = maxf(0.3, float(mission.get("lamp_charge", 1.0)))
	snuff_time = maxf(1.0, float(mission.get("snuff_time", 1.0)) * 3.2)
	var index := 0
	for entry in mission.get("lamps", []):
		if lamps.size() >= MAX_LAMPS:
			break
		var lamp: Node2D = Lamp.new()
		var data: Dictionary = (entry as Dictionary).duplicate(true)
		data["charge"] = float(data.get("charge", 2.4)) * charge_mult
		data["name"] = str(data.get("name", "次灯%d" % (index + 1)))
		lamp.setup(data)
		lamps.append(lamp)
		index += 1

func nodes() -> Array:
	return lamps.duplicate()

func count() -> int:
	return lamps.size()

func lit_count() -> int:
	var total := 0
	for lamp in lamps:
		if lamp.is_lit():
			total += 1
	return total

func all_lit() -> bool:
	return not lamps.is_empty() and lit_count() == lamps.size()

func any_lit() -> bool:
	return lit_count() > 0

func nearest_lamp(from: Vector2) -> Node2D:
	var best: Node2D = null
	for lamp in lamps:
		if best == null or from.distance_squared_to(lamp.position) < from.distance_squared_to(best.position):
			best = lamp
	return best

func tick(dt: float, world: Node) -> void:
	if lamps.is_empty():
		return
	elapsed += dt
	for lamp in lamps:
		lamp.tick(dt)
		_charge_lamp(lamp, dt, world)
		_snuff_lamp(lamp, dt, world)
		_apply_halo(lamp, world)
	_repair_beacon(dt, world)

func _charge_lamp(lamp: Node2D, dt: float, world: Node) -> void:
	var in_range: bool = is_instance_valid(world.player) and not world.player.dead and lamp.position.distance_to(world.player.position) <= lamp.radius
	# 玩家第一次站进次灯圈时给一次语境提示：这是"守灯要怎么玩"最关键的一步。
	if in_range and not lamp.is_lit():
		world.tutorial_hint("lamp_enter", "站进次灯圈内不要离开：进度条走满就会点亮")
	if lamp.charge_tick(dt, in_range):
		relit_total += 1
		last_event = "%s点亮" % lamp.title
		world.effects.ring(lamp.position, lamp.radius * 0.7, Color("ffcf86"))
		world.audio.play_sfx("pickup", -8, 0.2)
		world.ui.toast("%s亮起：灯区迟缓灰潮，并缓慢修补主灯" % lamp.title)

## 近战敌人站在灯旁会吹熄它；只有近战会这么做（远程与支援仍然盯着玩家）。
func _snuff_lamp(lamp: Node2D, dt: float, world: Node) -> void:
	if not lamp.is_lit() or not is_instance_valid(world.beacon):
		return
	var pressure := 0.0
	var inside := 0
	var radius: float = lamp.radius * SNUFF_RADIUS_RATIO
	for enemy in world.enemies:
		if enemy.dead or not str(enemy.kind) in MELEE:
			continue
		if enemy.position.distance_to(lamp.position) <= radius:
			inside += 1
	if inside > 0:
		pressure = minf(SNUFF_CAP, SNUFF_PER_ENEMY * inside) / snuff_time
		if not lamp.snuff_warned:
			lamp.snuff_warned = true
			world.ui.toast("%s被灰潮按住：杀掉落单的敌人，或点亮别的灯" % lamp.title)
			world.audio.play_sfx("warning", -8, 0.25)
	if lamp.snuff_tick(dt, pressure):
		snuffed_total += 1
		world.tutorial_hint("lamp_snuffed", "次灯被吹熄了：先杀掉灯下的近战，再重新点一次")
		last_event = "%s被吹熄" % lamp.title
		world.effects.burst(lamp.position, Color("8b7a6a"), 14)
		world.audio.play_sfx("defeat", -10, 0.2)

## 灯区：亮着的次灯让灯区内的近战敌人迟缓（复用已有的减速字段，不新增敌人状态）。
func _apply_halo(lamp: Node2D, world: Node) -> void:
	if not lamp.is_lit():
		return
	var halo: float = lamp.halo * halo_multiplier
	for enemy in world.enemies:
		if enemy.dead or not str(enemy.kind) in MELEE:
			continue
		if enemy.position.distance_to(lamp.position) <= halo:
			enemy.slow_time = maxf(enemy.slow_time, 0.2)

## 主灯缓慢修复：守灯章里唯一的恢复手段，代价是要花时间点灯。
func _repair_beacon(dt: float, world: Node) -> void:
	var lit := lit_count()
	if lit <= 0 or not is_instance_valid(world.beacon) or world.beacon.hp <= 0.0:
		return
	if world.beacon.hp >= world.beacon.max_hp:
		return
	world.beacon.hp = minf(world.beacon.max_hp, world.beacon.hp + REPAIR_PER_LAMP * lit * dt)

## 预警攻击结算命中灯区：立刻打灭（由 CombatSystem 在爆炸/光束结算时调用）。
func extinguish_in(p: Vector2, radius: float) -> int:
	var count := 0
	for lamp in lamps:
		if not lamp.is_lit():
			continue
		if lamp.position.distance_to(p) <= radius + lamp.radius:
			lamp.extinguish()
			snuffed_total += 1
			last_event = "%s被冲击打灭" % lamp.title
			count += 1
	return count

func extinguish_on_beam(start: Vector2, end: Vector2, radius: float) -> int:
	var count := 0
	for lamp in lamps:
		if not lamp.is_lit():
			continue
		if _point_segment_distance(lamp.position, start, end) <= radius + lamp.radius:
			lamp.extinguish()
			snuffed_total += 1
			last_event = "%s被光束打灭" % lamp.title
			count += 1
	return count

static func _point_segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var length_sq := ab.length_squared()
	if length_sq <= 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / length_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)

## HUD 用的一行状态：亮灯数 + 最危急的吹熄进度。
func status_text() -> String:
	if lamps.is_empty():
		return ""
	var worst := 0.0
	for lamp in lamps:
		worst = maxf(worst, lamp.snuff)
	var text := "次灯 %d/%d 亮" % [lit_count(), lamps.size()]
	if worst > 0.01:
		text += " 熄%d%%" % roundi(worst * 100)
	return text

## 章节结算事实：供 on_clear 的条件旗标使用。
func facts() -> Dictionary:
	return {"lamps_all_lit": all_lit(), "lamps_any_lit": any_lit(), "lamps_snuffed": snuffed_total}
