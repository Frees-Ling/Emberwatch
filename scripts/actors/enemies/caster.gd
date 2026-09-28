extends "res://scripts/actors/enemies/enemy_base.gd"
func tick(dt: float, world: Node) -> void:
	attack_timer -= dt
	var distance := position.distance_to(world.player.position)
	if phase == "windup":
		velocity = Vector2.ZERO
		windup -= dt
		attack_pose = 0.1
		if windup <= 0:
			fire_volley(world)
			phase = "approach"
			clear_warning()
			attack_timer = 2.7
	else:
		velocity = Vector2.ZERO
		if distance > 270:
			move_to(world.player.position, speed, dt)
		elif distance < 160:
			move_to(world.player.position, -speed, dt)
		if attack_timer <= 0 and world.can_begin_attack(self) and distance < 450:
			world.audio.play_sfx("warning", -10, 0.25, 0.85)
			phase = "windup"
			begin_windup(world, 0.8)
			aim = (world.player.position - position).normalized()
			warning_line = true
			warning_radius = 300
	position = position.clamp(world.ARENA.position + Vector2.ONE * radius, world.ARENA.end - Vector2.ONE * radius)
	contact(world)
	animate_tick(dt)

func fire_volley(world: Node) -> void:
	world.combat.enemy_shot(world, position, aim, 210, contact_damage)
