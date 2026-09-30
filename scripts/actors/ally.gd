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
## 指令：follow 跟随玩家；guard 守在指定点（主灯/次灯/玩家下达指令时所在位置）。
var order := "follow"
var guard_point := Vector2.ZERO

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

## 下达指令：silent 为真时不弹提示（换幕/清理用）。
func set_order(new_order: String, point: Vector2) -> void:
	order = "guard" if new_order == "guard" else "follow"
	guard_point = point if order == "guard" else Vector2.ZERO
	queue_redraw()

func goal_point(world: Node) -> Vector2:
	var want: Vector2 = guard_point if order == "guard" else world.player.position + follow
	# 守护点必须落在竞技场内，避免任何情况下把同伴推向边界外卡住。
	return want.clamp(world.ARENA.position + Vector2.ONE * (radius + 6.0), world.ARENA.end - Vector2.ONE * (radius + 6.0))

func tick(dt: float, world: Node) -> void:
	elapsed += dt
	shot_timer -= dt
	var before: Vector2=position
	var goal: Vector2 = goal_point(world)
	if world.depth_enabled: goal=world.campaign_world.navigation.waypoint(get_instance_id(),position,goal)
	var distance := position.distance_to(goal)
	if distance > 6.0:
		var speed_now := speed * (2.6 if distance > 220 else 1.0)
		velocity = (goal - position).normalized() * speed_now
		position += velocity * dt
		position = position.clamp(world.ARENA.position + Vector2.ONE * radius, world.ARENA.end - Vector2.ONE * radius)
	else:
		velocity = Vector2.ZERO
	if world.depth_enabled: position=world.campaign_world.navigation.resolve(before,position,radius)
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
	if order == "guard":
		# 守护中：外圈加一圈虚线感的方框，和“跟随”状态在形状上就能区分。
		draw_arc(Vector2.ZERO, radius + 11, 0, TAU, 28, Color("ffcf86"), 1.5, true)
		draw_rect(Rect2(-radius - 13, -radius - 13, (radius + 13) * 2, (radius + 13) * 2), Color(1.0, 0.81, 0.52, 0.35), false, 1.0)
	draw_string(preload("res://assets/fonts/NotoSansSC-VF.ttf"), Vector2(0, -radius - 20), title + ("（守）" if order == "guard" else ""), HORIZONTAL_ALIGNMENT_CENTER, -1, 14, fallback_tint(ally_id))
