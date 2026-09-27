extends RefCounted
## 统一伤害与弹丸管理。每发弹丸记录发射时伤害，升级不改变飞行中弹丸。
var projectiles: Array[Dictionary] = []
const MAX_PROJECTILES := 240

func fire(world: Node) -> void:
	var target: Node2D = null
	for enemy in world.enemies:
		if not enemy.dead and (target == null or world.player.position.distance_squared_to(enemy.position) < world.player.position.distance_squared_to(target.position)):
			target = enemy
	if target == null:
		return
	var direction: Vector2 = (target.position - world.player.position).normalized()
	for i in range(world.player.shots):
		add_projectile(world.player.position, direction.rotated((i - (world.player.shots - 1) / 2.0) * 0.14) * 560, world.player.damage, true)
	world.audio.play_sfx("shot", -12, 0.08)
	world.player.attack_pose = 0.12
	world.effects.burst(world.player.position + direction * 18, Color("ffcf86"), 3)

func add_projectile(p: Vector2, v: Vector2, damage: float, friendly: bool) -> void:
	if projectiles.size() < MAX_PROJECTILES:
		projectiles.append({"p": p, "v": v, "damage": damage, "friendly": friendly, "life": 1.8 if friendly else 4.0, "radius": 4.0 if friendly else 7.0})

func enemy_shot(_world: Node, p: Vector2, direction: Vector2, speed: float, damage: float) -> void:
	_world.audio.play_sfx("enemy_shot", -10, 0.1)
	add_projectile(p, direction * speed, damage, false)

func hurt_enemy(world: Node, enemy: Node2D, amount: float) -> void:
	if enemy.take_damage(amount):
		world.audio.play_sfx("hit", -12, 0.08)
		world.effects.text(enemy.position - Vector2(0, enemy.radius), str(int(amount)), Color("ffdf9f"))
		world.effects.burst(enemy.position, Color("efcf92"), 5)

func hurt_player(world: Node, amount: float) -> void:
	if world.player.take_damage(amount):
		world.audio.play_sfx("hurt", -4, 0.12)
		world.effects.text(world.player.position, "-%d" % amount, Color("ff8b89"))
		world.effects.burst(world.player.position, Color("ff8b89"), 10)

func explode(world: Node, p: Vector2, radius: float, amount: float, friendly: bool) -> void:
	if not friendly: world.audio.play_sfx("skill", -9, 0.2, 0.65)
	world.effects.ring(p, radius, Color("ffcf86") if friendly else Color("ef6b77"))
	world.effects.burst(p, Color("ffcf86") if friendly else Color("ef6b77"), 16)
	if friendly:
		for enemy in world.enemies.duplicate():
			if not enemy.dead and enemy.position.distance_to(p) < radius + enemy.radius:
				hurt_enemy(world, enemy, amount)
	else:
		if world.player.position.distance_to(p) < radius + world.player.radius:
			hurt_player(world, amount)

func tick(dt: float, world: Node) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var bullet: Dictionary = projectiles[i]
		var previous: Vector2 = bullet.p
		bullet.p += bullet.v * dt
		bullet.life -= dt
		var hit := false
		if bullet.friendly:
			var first: Node2D = null
			var first_t := INF
			for enemy in world.grid.query_rect(Rect2(previous, Vector2.ZERO).expand(bullet.p).grow(80)):
				var contact_t := swept_circle_time(previous, bullet.p, enemy.position, enemy.radius + bullet.radius)
				if not enemy.dead and contact_t >= 0 and contact_t < first_t:
					first = enemy
					first_t = contact_t
			if first:
				hurt_enemy(world, first, bullet.damage)
				hit = true
		else:
			if swept_circle_time(previous, bullet.p, world.player.position, world.player.radius + bullet.radius) >= 0:
				hurt_player(world, bullet.damage)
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
