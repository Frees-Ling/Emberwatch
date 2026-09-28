extends "res://scripts/actors/actor_base.gd"
## 同行者：跟随玩家、自动射击最近的敌人，可以被敌方弹丸/范围攻击击倒。
## 生死只写成一条“同行者是否活着”的事实，交给剧情旗标处理，不影响玩家数值。
signal downed(ally: Node2D)

var ally_id := "mi"
var title := "弥"
var interval := 1.3
var shot_timer := 1.2
var damage := 9.0
var range := 340.0
var fire_offset := 26.0
var follow := Vector2(-58, 34)
var elapsed := 0.0

func setup(id: String, display_name: String, texture: Texture2D, hp_value: float, shot_damage: float) -> void:
	ally_id = id
	title = display_name
	kind = "ally_" + id
	configure({"hp": hp_value, "speed": 210, "radius": 15}, texture, fallback_tint(id))
	damage = shot_damage
	if sprite and sprite.texture:
		sprite.modulate = fallback_tint(id)

static func fallback_tint(id: String) -> Color:
	return {"mi": Color("f0d6a8"), "lan": Color("efcf92"), "yin": Color("89cbed"), "suo": Color("cc9de5")}.get(id, Color("f0d6a8"))

func tick(dt: float, world: Node) -> void:
	elapsed += dt
	shot_timer -= dt
	var goal: Vector2 = world.player.position + follow
	var distance := position.distance_to(goal)
	if distance > 6.0:
		var speed_now := speed * (2.6 if distance > 220 else 1.0)
		velocity = (goal - position).normalized() * speed_now
		position += velocity * dt
		position = position.clamp(world.ARENA.position + Vector2.ONE * radius, world.ARENA.end - Vector2.ONE * radius)
	else:
		velocity = Vector2.ZERO
	if shot_timer <= 0.0 and world.state == "playing":
		shot_timer = interval
		fire(world)
	animate_tick(dt)

func fire(world: Node) -> void:
	var target: Node2D = null
	for enemy in world.enemies:
		if enemy.dead:
			continue
		var distance := position.distance_to(enemy.position)
		if distance > range:
			continue
		if target == null or distance < position.distance_to(target.position):
			target = enemy
	if target == null:
		return
	var direction := (target.position - position).normalized()
	world.combat.add_projectile(position + direction * fire_offset, direction * 460, damage, true, 0, false, {"guidance": "none"})
	attack_pose = 0.15
	world.effects.burst(position + direction * fire_offset, fallback_tint(ally_id), 2)

func take_damage(amount: float) -> bool:
	var accepted := super.take_damage(amount)
	if accepted and dead:
		downed.emit(self)
	return accepted

func _draw() -> void:
	super._draw()
	draw_arc(Vector2.ZERO, radius + 6, 0, TAU, 28, Color(0.95, 0.85, 0.6, 0.45), 1.5, true)
	draw_string(preload("res://assets/fonts/NotoSansSC-VF.ttf"), Vector2(0, -radius - 20), title, HORIZONTAL_ALIGNMENT_CENTER, -1, 14, fallback_tint(ally_id))
