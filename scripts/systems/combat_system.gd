extends RefCounted
## 统一伤害与弹丸管理。每发弹丸记录发射时伤害，升级不改变飞行中弹丸。
const RicochetGeometry = preload("res://scripts/systems/ricochet_geometry.gd")
const ChapterBoss=preload("res://scripts/actors/enemies/chapter_boss.gd")
var projectiles: Array[Dictionary] = []
static var MAX_PROJECTILES := preload("res://scripts/systems/runtime_budget.gd").value("projectiles",240)

func fire(world: Node) -> void:
	if world.depth_enabled:
		world.weapons.fire(world)
		return
	var target: Node2D = null
	for enemy in world.enemies:
		if not enemy.dead and (target == null or world.player.position.distance_squared_to(enemy.position) < world.player.position.distance_squared_to(target.position)):
			target = enemy
	if target == null and world.director.difficulty == "story": return
	var direction: Vector2 = (target.position - world.player.position).normalized() if target else world.player.facing
	if world.director.difficulty != "story": direction = (world.aim_position() - world.player.position).normalized()
	if direction == Vector2.ZERO: direction = world.player.facing
	for i in range(world.player.shots):
		var critical: bool = world.rng.randf() < world.player.crit_chance
		var style := shot_style(world, target)
		style.critical = critical
		add_projectile(world.player.position, direction.rotated((i - (world.player.shots - 1) / 2.0) * 0.14) * 560, world.player.damage * (1.75 if critical else 1.0), true, world.player.pierce, world.player.frost, style)
	world.audio.play_sfx("shot", -12, 0.08)
	world.player.attack_pose = 0.12
	world.effects.burst(world.player.position + direction * 18, Color("ffcf86"), 3)

func add_projectile(p: Vector2, v: Vector2, damage: float, friendly: bool, pierce: int = 0, frost: bool = false, style: Dictionary = {}) -> void:
	if projectiles.size() < MAX_PROJECTILES:
		# 弹丸寿命（C40）：默认友方 1.8 秒 / 敌方 4.0 秒；样式与道具可以覆盖。
		# life_total 用来画“临近过期”的淡出，因此必须与 life 同时写入。
		var life := float(style.get("life", 1.8 if friendly else 4.0))
		projectiles.append({"element":str(style.get("element","")), "p": p, "v": v, "damage": damage, "friendly": friendly, "age":0.0, "guidance":style.get("guidance", "none"), "pattern":style.get("pattern", "straight"), "bounces":int(style.get("bounces", 0)), "target_id":int(style.get("target_id", 0)), "remaining":pierce + 1, "hit_ids":[], "frost":frost, "critical":bool(style.get("critical", false)), "split_done":false, "life": life, "life_total": maxf(0.05, life), "radius": 4.0 if friendly else 7.0})

func enemy_shot(_world: Node, p: Vector2, direction: Vector2, speed: float, damage: float) -> void:
	_world.audio.play_sfx("enemy_shot", -10, 0.1)
	add_projectile(p, direction * speed, damage, false)

func hurt_enemy(world: Node, enemy: Node2D, amount: float, critical: bool = false, element: String = "") -> void:
	if enemy.dead: return
	if world.depth_enabled and element != "": world.weapons.hit(world,enemy,element,amount)
	# 被誓言钟震退的目标在短窗口内承受更高伤害（打断的奖励，不是对玩家的惩罚）。
	if enemy is ChapterBoss: amount*=enemy.incoming_multiplier(world)
	elif world.depth_enabled and enemy.kind=="boss" and enemy.depth_exposure>0: amount*=1.4
	if enemy.affix=="armored": amount*=.75
	if enemy.stagger > 0.0:
		amount *= 1.25
	# 角色循环：砚对被标印的目标造成额外伤害（其它角色为 1.0）。
	var kit = world.kit
	var multiplier: float = kit.damage_multiplier(enemy) if is_instance_valid(enemy) else 1.0
	amount *= multiplier
	# 灯链共鸣（v0.6.0）：全部次灯亮着时玩家的伤害提高。守灯章节的即时回报。
	amount *= world.resonance_damage_multiplier()
	var distance: float = world.player.position.distance_to(enemy.position) if is_instance_valid(world.player) else 0.0
	# 祭司护佑（v0.6.0）：被结链的敌人把一部分伤害转嫁给祭司——
	# 于是"先杀祭司"从一句提示变成一条真的规则。转嫁部分先扣祭司，祭司不会因此回血。
	if is_instance_valid(world.ward) and world.ward.enabled():
		var split: Dictionary = world.ward.split(world, enemy, amount)
		amount = float(split.to_target)
		var guardian = split.guardian
		if is_instance_valid(guardian) and float(split.to_guardian) > 0.0:
			guardian.take_damage(float(split.to_guardian))
			world.effects.text(guardian.position - Vector2(0, guardian.radius + 10),
				"护佑 -%d" % roundi(float(split.to_guardian)), Color("73d4af"), 15)
	if enemy.dead:
		return
	if enemy.take_damage(amount):
		if is_instance_valid(kit):
			kit.on_hit(world, enemy, distance)
		world.audio.play_sfx("hit", -12, 0.08)
		# 伤害数字走**可合并**通道（v0.6.0）：高 DPS 下每帧都有命中，
		# 逐次新增浮字会在几帧内填满 60 条上限，把暴击这类真正要读的信息淹掉。
		world.effects.damage_number(enemy.position - Vector2(0, enemy.radius), amount, critical)
		world.effects.burst(enemy.position, Color("ffdb73") if critical else Color("efcf92"), 10 if critical else 5)

func hurt_player(world: Node, amount: float, source: String = "") -> void:
	# 祭坛风险（v0.6.0）：充能期间受到的伤害放大。放大发生在护甲/无敌判定之前，
	# 因此它不会绕过无敌帧——玩家仍然可以靠冲刺取消掉这一下。
	if is_instance_valid(world.altar):
		amount *= world.altar.damage_taken_multiplier()
	var shield_before: int=world.player.shield_charges
	var receipt := Callable()
	if world.state == "playing":
		var label := source if not source.is_empty() else "战场伤害"
		receipt = func(lost_hp: float): world.debrief.note_hit(label, lost_hp)
	var accepted: bool=world.player.take_damage_with_receipt(amount, receipt)
	if world.depth_enabled and shield_before>world.player.shield_charges:
		world.audio.play_sfx("shield_absorb",-6,.2)
		world.effects.ring(world.player.position,36,Color("88dced"))
	if accepted:
		world.audio.play_sfx("hurt", -4, 0.12)
		world.effects.text(world.player.position, "-%d" % amount, Color("ff8b89"))
		world.effects.burst(world.player.position, Color("ff8b89"), 10)

func hurt_ally(world: Node, amount: float) -> void:
	if not world.has_ally(): return
	if world.ally.take_damage(amount):
		world.audio.play_sfx("hurt", -8, 0.12)
		world.effects.text(world.ally.position, "-%d" % amount, Color("ffb3a7"))

func explode(world: Node, p: Vector2, radius: float, amount: float, friendly: bool, source: String = "敌方范围攻击") -> void:
	if not friendly: world.audio.play_sfx("skill", -9, 0.2, 0.65)
	world.effects.ring(p, radius, Color("ffcf86") if friendly else Color("ef6b77"))
	world.effects.burst(p, Color("ffcf86") if friendly else Color("ef6b77"), 16)
	# 预警攻击（敌方范围/落焰）落在灯区会立刻打灭次灯：守灯必须管住重击的位置。
	if not friendly and is_instance_valid(world.lamp_chain):
		world.lamp_chain.extinguish_in(p, radius)
	if friendly:
		for enemy in world.enemies.duplicate():
			if not enemy.dead and enemy.position.distance_to(p) < radius + enemy.radius:
				hurt_enemy(world, enemy, amount)
				if world.state != "playing": return
	else:
		if world.depth_enabled and p.distance_to(world.expedition.center)<radius+30: world.expedition.hurt_escort(world,amount)
		if world.player.position.distance_to(p) < radius + world.player.radius:
			hurt_player(world, amount, source)
		if world.has_ally() and world.ally.position.distance_to(p) < radius + world.ally.radius:
			hurt_ally(world, amount)

func tick(dt: float, world: Node) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var bullet: Dictionary = projectiles[i]
		var previous: Vector2 = bullet.p
		bullet.age += dt
		guide(bullet, dt, world)
		bullet.p += bullet.v * dt
		if bullet.friendly and bullet.pattern == "split" and bullet.age >= 0.45 and not bullet.split_done:
			bullet.split_done = true
			for angle in [-0.52, 0.52]:
				add_projectile(bullet.p, bullet.v.rotated(angle) * 0.9, bullet.damage * 0.55, true, 0, bullet.frost, {"element":bullet.element, "guidance":bullet.guidance, "target_id":bullet.target_id, "critical":bullet.critical})
			world.effects.burst(bullet.p, Color("ffab77"), 5)
		if bullet.pattern == "wave":
			bullet.p += bullet.v.normalized().orthogonal() * cos(bullet.age * 10) * 240 * dt
		if bullet.friendly and bullet.bounces > 0:
			var bounds: Rect2 = world.ARENA.grow(-bullet.radius)
			var axes := RicochetGeometry.hit_axes(previous, bullet.p, bounds)
			if axes != Vector2i.ZERO:
				# 各轴由同一判定决定，角落同时翻转也只用一次反弹。
				if axes.x != 0: bullet.v.x = -bullet.v.x
				if axes.y != 0: bullet.v.y = -bullet.v.y
				bullet.p = bullet.p.clamp(bounds.position, bounds.end)
				bullet.bounces -= 1
		bullet.life -= dt
		var hit := false
		if bullet.friendly:
			var contacts: Array[Dictionary] = []
			for enemy in world.grid.query_rect(Rect2(previous, Vector2.ZERO).expand(bullet.p).grow(80)):
				if enemy.dead or enemy.get_instance_id() in bullet.hit_ids: continue
				var contact_t := swept_circle_time(previous, bullet.p, enemy.position, enemy.radius + bullet.radius)
				if contact_t >= 0: contacts.append({"enemy":enemy, "t":contact_t})
			# 单步可穿透多个目标，按最早接触排序；实例ID防止下一帧重复命中。
			contacts.sort_custom(func(a, b): return a.t < b.t)
			for contact in contacts:
				var enemy: Node2D = contact.enemy
				if enemy.dead: continue
				bullet.hit_ids.append(enemy.get_instance_id())
				if bullet.frost: enemy.slow_time = maxf(enemy.slow_time, 1.5)
				hurt_enemy(world, enemy, bullet.damage, bullet.critical, str(bullet.get("element","")))
				if world.state != "playing": return
				bullet.remaining -= 1
				if bullet.remaining <= 0:
					hit = true
					break
				if world.state != "playing": break
		else:
			if world.depth_enabled and world.expedition.mode=="escort" and not world.expedition.complete() and swept_circle_time(previous,bullet.p,world.expedition.center,30+bullet.radius)>=0:
				world.expedition.hurt_escort(world,bullet.damage);hit=true
			if swept_circle_time(previous, bullet.p, world.player.position, world.player.radius + bullet.radius) >= 0:
				hurt_player(world, bullet.damage, "敌方投射物")
				hit = true
		if hit or bullet.life <= 0 or not world.ARENA.grow(40).has_point(bullet.p):
			projectiles.remove_at(i)
		if world.state != "playing":
			return

static func swept_circle_time(start: Vector2, end: Vector2, center: Vector2, radius: float) -> float:
	# 求线段进入膨胀圆的最早 t，t∈[0,1]；Minkowski 和将两圆化为点与圆。
	var offset := start - center
	var delta := end - start
	var c := offset.length_squared() - radius * radius
	if c <= 0: return 0.0
	var a := delta.length_squared()
	if a <= 0.000001: return -1.0
	var b := 2.0 * offset.dot(delta)
	var discriminant := b * b - 4.0 * a * c
	if discriminant < 0: return -1.0
	var t := (-b - sqrt(discriminant)) / (2.0 * a)
	return t if t >= 0 and t <= 1 else -1.0

func enemy_beam(world: Node, start: Vector2, end: Vector2, radius: float, damage: float) -> void:
	world.audio.play_sfx("enemy_shot", -6, 0.1)
	if is_instance_valid(world.lamp_chain):
		world.lamp_chain.extinguish_on_beam(start, end, radius)
	if swept_circle_time(start, end, world.player.position, world.player.radius + radius) >= 0:
		hurt_player(world, damage, "敌方光束")
	elif world.has_ally() and swept_circle_time(start, end, world.ally.position, world.ally.radius + radius) >= 0:
		hurt_ally(world, damage)

## 主动技能：`spent` 是本次消耗的角色资源（岚余温/砚弩势/朔灯愿）。
## 0 资源也能释放（最小效果），资源越多效果越强——这让“积攒→消耗”的循环有手感差异。
func cast_skill(world: Node, spent: float = 0.0) -> void:
	var p = world.player
	match p.character_id:
		"yin":
			var direction: Vector2 = p.facing
			var nearest: Node2D = null
			for enemy in world.enemies:
				if not enemy.dead and (nearest == null or p.position.distance_squared_to(enemy.position) < p.position.distance_squared_to(nearest.position)):
					nearest = enemy
			if nearest: direction = (nearest.position - p.position).normalized()
			# 弩势每层追加一支穿透弩矢，并让箭雨更密。
			var bolts: int = 7 + int(spent)
			var damage: float = (p.damage * 2.0 + 20 + spent * 3.0) * (1.0 + p.skill_power)
			for i in range(bolts):
				var spread := (i - (bolts - 1) / 2.0) * (0.14 - minf(0.06, spent * 0.012))
				add_projectile(p.position, direction.rotated(spread) * 650, damage, true, 4, p.frost, shot_style(world, nearest))
			world.effects.ring(p.position, 55 + spent * 6, Color("89cbed"))
		"suo":
			# 灯愿：每两层多一层护盾，并扩大震波与冰缓时间（守位换生存）。
			p.shield_charges = 1 + int(spent / 2.0) * (1 + p.shield_per_vow)
			var wave: float = 190.0 + spent * 26.0
			for enemy in world.enemies:
				if enemy.position.distance_to(p.position) < wave + enemy.radius:
					enemy.slow_time = maxf(enemy.slow_time, 2.5 + spent * 0.3)
			explode(world, p.position, wave, p.damage * 2.0 + 20 + spent * 6.0, true)
		_:
			# 岚·余温：半径与伤害随余温提升，并把余温点燃成持续火环（复用已有的火环机制）。
			var heat_radius: float = 160.0 + spent * 1.1
			explode(world, p.position, heat_radius, (p.damage * 2.5 + 20 + spent * 0.9) * (1.0 + p.skill_power), true)
			if spent >= 20.0:
				p.aura = mini(5, maxi(p.aura, int(spent / 25.0)))
				p.aura_timer = 0.0
				world.effects.ring(p.position, heat_radius * 0.8, Color("ff9b52"))

func shot_style(world: Node, target: Node2D = null) -> Dictionary:
	return {"guidance":"enemy" if world.director.difficulty == "story" else "mouse", "target_id":target.get_instance_id() if target else 0, "pattern":world.player.shot_pattern, "bounces":world.player.bounces}

func guide(bullet: Dictionary, dt: float, world: Node) -> void:
	if not bullet.friendly: return
	var target_position := Vector2.INF
	var returning: bool = bullet.pattern == "return" and bullet.age >= 0.65
	if returning:
		target_position = world.player.position
	elif bullet.guidance == "mouse":
		target_position = world.aim_position()
	elif bullet.guidance == "enemy":
		var target: Node2D = instance_from_id(bullet.target_id) if bullet.target_id != 0 else null
		if not is_instance_valid(target) or target.dead or bullet.target_id in bullet.hit_ids:
			target = null
			for enemy in world.enemies:
				if enemy.dead or enemy.get_instance_id() in bullet.hit_ids: continue
				if target == null or bullet.p.distance_squared_to(enemy.position) < bullet.p.distance_squared_to(target.position): target = enemy
			bullet.target_id = target.get_instance_id() if target else 0
		if target: target_position = target.position
	if target_position == Vector2.INF or bullet.p.distance_squared_to(target_position) < 1: return
	var desired: Vector2 = target_position - bullet.p
	var angle := wrapf(desired.angle() - bullet.v.angle(), -PI, PI)
	var limit: float = (7.0 if returning else 4.8) * dt
	bullet.v = bullet.v.rotated(clampf(angle, -limit, limit))
