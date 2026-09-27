extends "res://scripts/actors/actor_base.gd"
var damage := 18.0
var interval := 0.55
var shots := 1
var magnet := 90.0
var aura := 0
var level := 1
var xp := 0
var invulnerable := 0.0
var dash_cd := 0.0
var dash_time := 0.0
var skill_cd := 0.0
var skill_interval := 8.0
var facing := Vector2.RIGHT
var shot_timer := 0.0
var aura_timer := 0.0

func setup(texture: Texture2D) -> void:
	kind = "player"
	configure({"hp": 110, "speed": 220, "radius": 17}, texture, Color("efcf92"))

func tick(dt: float, arena: Rect2, direction: Vector2) -> void:
	invulnerable = maxf(0, invulnerable - dt)
	dash_cd = maxf(0, dash_cd - dt)
	skill_cd = maxf(0, skill_cd - dt)
	dash_time = maxf(0, dash_time - dt)
	shot_timer -= dt
	aura_timer -= dt
	if direction != Vector2.ZERO:
		facing = direction.normalized()
	velocity = facing * 760 if dash_time > 0 else direction.normalized() * speed
	position += velocity * dt
	position = position.clamp(arena.position + Vector2.ONE * 20, arena.end - Vector2.ONE * 20)
	animate_tick(dt)
	visual.visible = invulnerable <= 0 or int(invulnerable * 20) % 2 == 0

func dash() -> bool:
	if dead or dash_cd > 0:
		return false
	dash_time = 0.18
	dash_cd = 2.5
	invulnerable = maxf(invulnerable, 0.3)
	return true

func take_damage(amount: float) -> bool:
	if invulnerable > 0:
		return false
	var accepted := super.take_damage(amount)
	if accepted:
		invulnerable = 0.8
	return accepted

func xp_needed() -> int:
	return 5 + level * 3

func apply_upgrade(id: String) -> void:
	match id:
		"damage": damage += 6
		"rate": interval = maxf(0.15, interval * 0.85)
		"speed": speed = minf(340, speed + 20)
		"shots": shots = mini(5, shots + 1)
		"magnet": magnet = minf(300, magnet + 40)
		"health":
			max_hp += 20
			hp = minf(max_hp, hp + 35)
		"aura": aura = mini(5, aura + 1)
		"skill": skill_interval = maxf(4, skill_interval - 1)
