extends "res://scripts/actors/enemies/enemy_base.gd"
func tick(dt: float, world: Node) -> void:
	attack_timer -= dt
	if phase == "windup":
		velocity = Vector2.ZERO
		windup -= dt
		attack_pose = 0.1
		if windup <= 0:
			world.combat.explode(world, warning_position, warning_radius, contact_damage, false)
			phase = "approach"
			clear_warning()
			attack_timer = 2.5
	else:
		move_to(world.player.position, speed, dt)
		if attack_timer <= 0 and world.can_begin_attack(self) and position.distance_to(world.player.position) < 125:
			world.audio.play_sfx("warning", -10, 0.25, 0.85)
			phase = "windup"
			begin_windup(world, 0.9)
			warning_position = position
			warning_radius = 90
	contact(world)
	animate_tick(dt)
