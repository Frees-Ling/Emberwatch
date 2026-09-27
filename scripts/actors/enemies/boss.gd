extends "res://scripts/actors/enemies/enemy_base.gd"
var pattern := 0
var enraged := false
func tick(dt: float, world: Node) -> void:
	attack_timer -= dt
	enraged = hp < max_hp * 0.5
	if phase == "windup":
		velocity = Vector2.ZERO
		windup -= dt
		attack_pose = 0.1
		if windup <= 0:
			if pattern % 2 == 0:
				world.combat.explode(world, warning_position, warning_radius, contact_damage, false)
			else:
				var count := 12 if enraged else 8
				for i in range(count):
					world.combat.enemy_shot(world, position, Vector2.RIGHT.rotated(TAU * i / count), 190 if enraged else 155, contact_damage * 0.6)
				world.effects.burst(position, Color("d04f63"), 22)
			pattern += 1
			warning_radius = 0
			phase = "approach"
			attack_timer = 1.7 if enraged else 2.8
	else:
		move_to(world.player.position, speed * (1.35 if enraged else 1), dt)
		if attack_timer <= 0 and world.can_begin_attack(self):
			world.audio.play_sfx("warning", -10, 0.25, 0.85)
			phase = "windup"
			windup = 0.85 if enraged else 1.15
			warning_position = world.player.position if pattern % 2 == 0 else position
			warning_radius = 125 if pattern % 2 == 0 else 85
	contact(world)
	animate_tick(dt)
