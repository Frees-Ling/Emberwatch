extends "res://scripts/actors/enemies/enemy_base.gd"
## 断光束：蓄力时锁方向，解析线段/膨胀圆交点结算一次。
var beam_flash := 0.0
func tick(dt: float, world: Node) -> void:
	attack_timer -= dt
	beam_flash = maxf(0, beam_flash - dt)
	if phase == "windup":
		velocity = Vector2.ZERO
		windup -= dt
		attack_pose = 0.1
		if windup <= 0:
			world.combat.enemy_beam(world, position, position + aim * 500, 10, contact_damage)
			beam_flash = 0.25
			phase = "approach"
			clear_warning()
			attack_timer = 3.6
	else:
		move_to(world.player.position, speed, dt)
		if attack_timer <= 0 and world.can_begin_attack(self):
			phase = "windup"
			begin_windup(world, 1.25)
			aim = (world.player.position - position).normalized()
			warning_line = true
			warning_radius = 500
			world.audio.play_sfx("warning", -8, 0.3)
	contact(world)
	animate_tick(dt)
