extends "res://scripts/actors/enemies/enemy_base.gd"
const Metrics = preload("res://scripts/systems/run_metrics.gd")
## 支援型：召唤仍受普通预算、软上限与安全出生距离限制。
func tick(dt: float, world: Node) -> void:
	attack_timer -= dt
	if phase == "windup":
		velocity = Vector2.ZERO
		windup -= dt
		attack_pose = 0.1
		if windup <= 0:
			for i in range(3):
				# 召唤物走独立来源标记：报告要能区分"谁在撞上限"，
				# 而不是把召唤与导演出怪混成一笔账。
				if world.enemies.size() >= int(world.director.current().cap):
					world.metrics.note_spawn("summoner", Metrics.SPAWN_BLOCKED_SOFT_CAP)
					break
				if not world.spawner.can_afford(world, "crawler"):
					world.metrics.note_spawn("summoner", Metrics.SPAWN_BLOCKED_BUDGET)
					break
				if world.spawn_enemy("crawler", false, Vector2.INF, 1.0, "summoner") == null:
					break   # 硬上限那条记录由 spawn_enemy 内部写入
				world.metrics.note_spawn("summoner", Metrics.SPAWN_SUCCESS, "crawler")
			world.effects.ring(position, 55, Color("73d4af"))
			phase = "approach"
			clear_warning()
			attack_timer = 6
	else:
		var distance := position.distance_to(world.player.position)
		if distance > 290: move_to(world.player.position, speed, dt)
		elif distance < 200: move_to(world.player.position, -speed, dt)
		else: velocity = Vector2.ZERO
		if attack_timer <= 0 and world.can_begin_attack(self):
			phase = "windup"
			begin_windup(world, 1.3)
			# 召唤产物走 spawn_enemy 的**安全出生距离**（竞技场边缘），不会出现在
			# 自己脚下。因此这里不能画落点圈——那会承诺一个并不存在的受击区，
			# 玩家站到圈外以为安全，而小怪从别处来。
			warning_kind = KIND_SUMMON
			warning_position = position
			warning_radius = 55
			world.audio.play_sfx("warning", -10, 0.3)
	position = position.clamp(world.ARENA.position + Vector2.ONE * radius, world.ARENA.end - Vector2.ONE * radius)
	contact(world)
	animate_tick(dt)
