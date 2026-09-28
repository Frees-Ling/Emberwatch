extends "res://scripts/actors/actor_base.gd"
## 子类只决定攻击模式；伤害、弹丸和特效由 world.combat 处理。
var slow_time := 0.0
var contact_damage := 10.0
var xp_value := 1
var elite := false
var attack_timer := 1.0
var phase := "approach"
var windup := 0.0
var aim := Vector2.ZERO
var warning_position := Vector2.ZERO
var warning_radius := 0.0
var warning_line := false

func setup(enemy_kind: String, stats: Dictionary, texture: Texture2D, scale_factor: float, is_elite: bool = false) -> void:
	kind = enemy_kind
	var values := stats.duplicate()
	values.hp = float(stats.hp) * scale_factor * (2.5 if is_elite else 1.0)
	values.radius = float(stats.radius) * (1.2 if is_elite else 1.0)
	configure(values, texture, {"crawler": Color("b46278"), "runner": Color("e7a266"), "brute": Color("8774bd"), "caster": Color("86cfce"), "boss": Color("d04f63")}.get(kind, Color(stats.get("color", "ad91bf"))))
	contact_damage = float(stats.damage) * (1.25 if is_elite else 1.0)
	xp_value = int(stats.xp) * (3 if is_elite else 1)
	elite = is_elite
	if kind != "crawler" and kind != "runner" and kind != "brute" and kind != "boss":
		sprite.modulate = fallback_color

func tick(dt: float, world: Node) -> void:
	attack_timer -= dt
	# 移动焦点由主控制器决定：守灯任务里近战单位会先扑向灯芯。
	move_to(world.enemy_focus(self), speed, dt)
	animate_tick(dt)

func move_to(target: Vector2, move_speed: float, dt: float) -> void:
	velocity = (target - position).normalized() * move_speed * (0.5 if slow_time > 0 else 1.0)
	position += velocity * dt

func contact(world: Node) -> void:
	if position.distance_to(world.player.position) < radius + world.player.radius:
		world.combat.hurt_player(world, contact_damage)

func _draw() -> void:
	super._draw()
	if elite:
		draw_arc(Vector2.ZERO, radius + 5, 0, TAU, 32, Color("ffcc77"), 2, true)
