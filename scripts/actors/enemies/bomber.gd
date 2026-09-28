extends "res://scripts/actors/enemies/enemy_base.gd"
## 近身后锁定自身位置；红圈内蓄力1.1秒，自爆可提前击杀取消。
func tick(dt: float, world: Node) -> void:
	if phase == "windup":
		velocity = Vector2.ZERO
		windup -= dt
		attack_pose = 0.1
		if windup <= 0:
			world.combat.explode(world, warning_position, warning_radius, contact_damage, false)
			take_damage(max_hp + 1)
			return
	else:
		move_to(world.player.position, speed, dt)
		if position.distance_to(world.player.position) < 110 and world.can_begin_attack(self):
			phase = "windup"
			begin_windup(world, 1.1)
			warning_position = position
			warning_radius = 105
			world.audio.play_sfx("warning", -9, 0.2)
	animate_tick(dt)
