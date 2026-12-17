extends "res://scripts/actors/actor_base.gd"
## 子类只决定攻击模式；伤害、弹丸和特效由 world.combat 处理。
var debug_invincible := false
var navigation: RefCounted
var navigation_id := 0
var affix := ""
var facing_direction := Vector2.RIGHT
var slow_time := 0.0
## 场地机制（誓言钟）用的通用字段：channel > 0 时不能移动、不能起手；
## stagger > 0 时受到的伤害提高（被打断后的追击窗口）。其它敌人不用它。
var channel := 0.0
var stagger := 0.0
## 精英协同（C37）：由 SpawnDirector 每帧写入；无精英时为 1.0。
var aura_speed := 1.0
## v0.6.0：aura_damage 从 C37 起就被写入但**从来没有读取点**，data/spawns.json 里
## 声明的 +8% 增伤一直是死数据。现在由 contact() 乘进接触伤害，精英的协同才真的成立。
var aura_damage := 1.0
## 本帧是否处在精英光环里：渲染层据此画一圈连线，让"先杀精英"这件事看得见。
var aura_source := false
## 祭司护佑（v0.6.0）：护佑它的祭司 instance_id；0 表示没有。
## 每帧由 WardLink 重建，节点销毁时字段随之消失，不需要额外的清理路径。
var ward_source := 0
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
## 预警语法（Telegraph Vocabulary）。
##
## 一个圆不能同时表达四种不同的威胁。渲染层按 kind 画出各自的图形，
## 使「预警长什么样」与「接下来会发生什么」永远一致：
##   "area"   真实落点——圆内会被结算（重卫砸圈、爆燃兽自爆、Boss 砸地）
##   "ring"   自自身向四周发散的弹幕——圆内不一定受伤，圆外也不安全
##   "summon" 自身施法、产物出现在**别处**（安全出生距离）——与落点无关
##   "line"   沿用 warning_line 的射线预警（冲锋/扇形/光束）
##
## 为什么需要它：此前所有预警都画成实心红圈，于是召唤师把圈画在自己脚下却
## 在竞技场边缘生成小怪、Boss 的环射画出一个并不代表受击区的圆——
## 预警在说谎。§43：危险提示优先对比与清晰；一个不准确的圆比没有圆更糟。
const KIND_AREA := "area"
const KIND_RING := "ring"
const KIND_SUMMON := "summon"
var warning_kind := KIND_AREA
## 攻击令牌等待标志（RunMetrics 用）：被并发上限挡住时置位，拿到令牌时清零。
## 没有它，被挡住的敌人会每帧重复上报一次，把「排队人数」变成「帧计数」。
var attack_gate_waited := false

## 预警字段的生命周期：开始预警时写字段，解析/取消时必须调用 clear_warning()。
## 真实事故（玩家可见）：冲锋兵/咒师/哨戒在预警结束后只清了 warning_line，
## 留下 warning_radius(250/300/500) 与默认的 warning_position(0,0)，
## 渲染层把它当成圆形预警画在**左上角**；炼狱的方位提示也会指向那个幽灵方向。
func clear_warning() -> void:
	warning_line = false
	warning_radius = 0.0
	warning_position = Vector2.ZERO
	warning_kind = KIND_AREA

## 线状预警：冲锋/扇形/光束的锁线。
func has_line_warning() -> bool:
	return warning_line and warning_radius > 0.0

## 区域预警：**只有真实落点**才画实心圆，且落点必须在竞技场内
## （默认的 (0,0) 视为没有预警）。
func has_area_warning() -> bool:
	return ((not warning_line) and warning_kind == KIND_AREA
		and warning_radius > 0.0 and warning_position != Vector2.ZERO)

## 环射预警：从自身向四周发散，用环+放射刻度表达，不承诺受击区域。
func has_ring_warning() -> bool:
	return (not warning_line) and warning_kind == KIND_RING and warning_radius > 0.0

## 召唤预警：自身施法，产物出现在别处，不承诺任何受击区域。
func has_summon_warning() -> bool:
	return (not warning_line) and warning_kind == KIND_SUMMON and warning_radius > 0.0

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
	var destination: Vector2=navigation.waypoint(navigation_id,position,target) if navigation!=null else target
	facing_direction=(destination-position).normalized()
	velocity = (destination - position).normalized() * move_speed * aura_speed * (0.5 if slow_time > 0 else 1.0)
	position += velocity * dt

## 接触伤害：精英光环的增伤在这里生效（远程弹丸走的是 spawn 时算好的 contact_damage，
## 因此光环对近战更明显——这正好把"贴着精英的怪更危险"变成可读的空间信息）。
func hit_damage() -> float:
	return contact_damage * aura_damage

func contact(world: Node) -> void:
	if position.distance_to(world.player.position) < radius + world.player.radius:
		world.combat.hurt_player(world, hit_damage(), "敌人接触")

## 进入预警：所有敌人都必须走这里设置 windup。
##
## 公平护栏（data/difficulty.json → fairness.reaction_floor）在这里统一生效：
## 预警时长按难度缩放后会**夹到 0.62 秒以上**，因此"后期更难"永远不能通过
## "看不清预警"来实现。取不到 world 时退回原始值（缺环境也要能跑）。
func begin_windup(world: Node, seconds: float) -> float:
	var value := seconds
	if world != null and world.has_method("windup_seconds"):
		value = world.windup_seconds(seconds)
	windup = value
	# 这里是全部蓄力型攻击的唯一咽喉，也是「起手次数」唯一可信的计数点。
	# 计在 can_begin_attack() 会被无冷却守卫的调用方（bomber）按帧放大。
	if world != null and world.metrics != null:
		world.metrics.note_attack_started()
	return value

func _draw() -> void:
	super._draw()
	if elite:
		# 精英：**完整实心环**、较粗、暖金，半径 +5。——「这一只是特殊的，先处理它」。
		draw_arc(Vector2.ZERO, radius + 5, 0, TAU, 32, Color("ffcc77"), 2, true)
	elif aura_source:
		# 被精英光环加持：**虚线弧 + 陈旧琥珀**，半径 +9。——「这只是被加强的」。
		#
		# 两环原先都画在 +4/+5，色相几乎相同（ffcc77 对 ffcc73，差值约 1°），
		# 只有 alpha 与 1px 半径差可辨。玩家在同一丛怪里因此分不清
		# 「哪一只是精英」与「哪些只是被它加持」——而这两者的应对完全不同
		# （先杀精英 vs 先散开避让），属可读性缺陷而非美观问题。
		#
		# 现在按形状与色相双重区分：实心环 vs 虚线弧，暖金(V100) vs 陈旧琥珀(V79)。
		# 琥珀取低亮度、小面积，避免与友方金色形成同样的视觉焦点（分层色语义）。
		var segments := 4
		var step := TAU / float(segments)
		var brass := Color(0.79, 0.54, 0.29, 0.8)
		for i in range(segments):
			draw_arc(Vector2.ZERO, radius + 9, i * step, i * step + step * 0.55, 8, brass, 1.5, true)

func animation_name(moving: bool) -> String:
	if phase=="windup" and not dead and hit_flash<=0: return "special"
	return super.animation_name(moving)

func take_damage(amount: float) -> bool:
	if debug_invincible: return false
	return super.take_damage(amount)
