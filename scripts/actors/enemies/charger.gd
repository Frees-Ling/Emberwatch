extends "res://scripts/actors/enemies/enemy_base.gd"
## 朝向在预警开始时锁定；玩家可横向闪避。
func tick(dt: float, world: Node) -> void:
	attack_timer -= dt
	match phase:
		"approach":
			move_to(world.player.position, speed, dt)
			if attack_timer <= 0 and world.can_begin_attack(self) and position.distance_to(world.player.position) < 360:
				world.audio.play_sfx("warning", -10, 0.25, 0.85)
				phase = "windup"
				begin_windup(world, 0.7)
				aim = (world.player.position - position).normalized()
				warning_line = true
				warning_radius = 250
		"windup":
			velocity = Vector2.ZERO
			windup -= dt
			attack_pose = 0.1
			if windup <= 0:
				phase = "charge"
				windup = 0.65
				# 锁线结束即进入真实位移，预警字段必须整体清空（否则留下半径会画成幽灵红圈）。
				clear_warning()
		"charge":
			velocity = aim * 385
			position += velocity * dt
			windup -= dt
			if windup <= 0:
				phase = "approach"
				attack_timer = 2.8
	position = position.clamp(world.ARENA.position + Vector2.ONE * radius, world.ARENA.end - Vector2.ONE * radius)
	contact(world)
	animate_tick(dt)
