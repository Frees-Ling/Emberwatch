extends "res://scripts/actors/actor_base.gd"
## 子类只决定攻击模式；伤害、弹丸和特效由 world.combat 处理。
var slow_time := 0.0
## 场地机制（誓言钟）用的通用字段：channel > 0 时不能移动、不能起手；
## stagger > 0 时受到的伤害提高（被打断后的追击窗口）。其它敌人不用它。
var channel := 0.0
var stagger := 0.0
## 精英协同（C37）：由 SpawnDirector 每帧写入；无精英时为 1.0。
var aura_speed := 1.0
var aura_damage := 1.0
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

## 预警字段的生命周期：开始预警时写字段，解析/取消时必须调用 clear_warning()。
## 真实事故（玩家可见）：冲锋兵/咒师/哨戒在预警结束后只清了 warning_line，
## 留下 warning_radius(250/300/500) 与默认的 warning_position(0,0)，
## 渲染层把它当成圆形预警画在**左上角**；炼狱的方位提示也会指向那个幽灵方向。
func clear_warning() -> void:
	warning_line = false
	warning_radius = 0.0
	warning_position = Vector2.ZERO

## 线状预警：冲锋/扇形/光束的锁线。
func has_line_warning() -> bool:
	return warning_line and warning_radius > 0.0

## 区域预警：需要真实落点。落点必须在竞技场内，默认的 (0,0) 视为没有预警。
func has_area_warning() -> bool:
	return (not warning_line) and warning_radius > 0.0 and warning_position != Vector2.ZERO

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
	if channel > 0.0:
		# 唱钟/被震退期间不能移动；由誓言钟负责倒计时。
		velocity = Vector2.ZERO
		return
	velocity = (target - position).normalized() * move_speed * aura_speed * (0.5 if slow_time > 0 else 1.0)
	position += velocity * dt

func contact(world: Node) -> void:
	if position.distance_to(world.player.position) < radius + world.player.radius:
		world.combat.hurt_player(world, contact_damage)

func _draw() -> void:
	super._draw()
	if elite:
		draw_arc(Vector2.ZERO, radius + 5, 0, TAU, 32, Color("ffcc77"), 2, true)
