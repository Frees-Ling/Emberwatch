extends "res://scripts/actors/enemies/enemy_base.gd"
var pattern := 0
var enraged := false
## 阶段（v0.4.0 C33）：1 环射/砸圈交替；2 加入扫射与召唤；3 狂暴。
## 阶段只由血量阈值驱动，切换时给一次可读的长预警，不会在无敌帧外秒杀玩家。
var stage := 1
var stage_flash := 0.0
const STAGE_THRESHOLD_2 := 0.66
const STAGE_THRESHOLD_3 := 0.33

func stage_for_ratio(ratio: float) -> int:
	if ratio <= STAGE_THRESHOLD_3:
		return 3
	if ratio <= STAGE_THRESHOLD_2:
		return 2
	return 1

## 阶段切换：清场式环波（有预警）＋ 一次明确的文字与音效反馈。
func enter_stage(world: Node, next_stage: int) -> void:
	stage = next_stage
	stage_flash = 0.8
	pattern = 0
	world.effects.ring(position, 140 + stage * 40, Color("ff9b8d"))
	world.effects.text(position - Vector2(0, radius + 26), "第 %d 阶段" % stage, Color("ffdf9f"), 20)
	world.audio.play_sfx("boss", -4, 0.4, 0.7)
	world.ui.toast("守卫进入第 %d 阶段：招式组合变化，注意新的预警" % stage)
	world.achieve("boss_stage", {"stage": stage, "enemy_kind": kind})
	# 短暂停顿给玩家反应时间：用攻击计时器而不是 channel —— channel 归誓言钟管理，
	# 谁都能写就会互相打架（这里曾经把 Boss 永久冻住）。
	attack_timer = 1.0
	phase = "approach"
	clear_warning()
func tick(dt: float, world: Node) -> void:
	attack_timer -= dt
	stage_flash = maxf(0.0, stage_flash - dt)
	enraged = hp < max_hp * 0.5
	var want_stage: int = stage_for_ratio(hp / maxf(1.0, max_hp))
	if want_stage != stage:
		enter_stage(world, want_stage)
	if phase == "windup":
		velocity = Vector2.ZERO
		windup -= dt
		attack_pose = 0.1
		if windup <= 0:
			match stage:
				3:
					# 第三阶段：环射 + 扇形扫射混合，仍然先预警后结算。
					if pattern % 2 == 0:
						var ring_count: int = 16
						for i in range(ring_count):
							world.combat.enemy_shot(world, position, Vector2.RIGHT.rotated(TAU * i / ring_count + pattern * 0.2), 205, contact_damage * 0.6)
					else:
						for i in range(3):
							var dir: Vector2 = (world.player.position - position).normalized().rotated((i - 1) * 0.34)
							world.combat.enemy_shot(world, position, dir, 235, contact_damage * 0.7)
					world.effects.burst(position, Color("ff6b81"), 26)
				2:
					if pattern % 3 == 0:
						world.combat.explode(world, warning_position, warning_radius, contact_damage, false)
					elif pattern % 3 == 1:
						var count2: int = 12
						for i in range(count2):
							world.combat.enemy_shot(world, position, Vector2.RIGHT.rotated(TAU * i / count2), 185, contact_damage * 0.6)
					else:
						# 召唤：受敌人上限与预算约束（不会无限增兵）。
						if world.enemies.size() < int(world.director.current().cap):
							world.spawn_enemy("runner")
							world.spawn_enemy("crawler")
					world.effects.burst(position, Color("d04f63"), 22)
				_:
					if pattern % 2 == 0:
						world.combat.explode(world, warning_position, warning_radius, contact_damage, false)
					else:
						var count1: int = 12 if enraged else 8
						for i in range(count1):
							world.combat.enemy_shot(world, position, Vector2.RIGHT.rotated(TAU * i / count1), 190 if enraged else 155, contact_damage * 0.6)
					world.effects.burst(position, Color("d04f63"), 22)
			pattern += 1
			clear_warning()
			phase = "approach"
			attack_timer = 1.7 if enraged else 2.8
	else:
		move_to(world.player.position, speed * (1.0 + 0.12 * (stage - 1) + (0.2 if enraged else 0.0)), dt)
		if attack_timer <= 0 and world.can_begin_attack(self):
			world.audio.play_sfx("warning", -10, 0.25, 0.85)
			phase = "windup"
			# 阶段越高，预警越长（更凶但更可读），绝不做无预警即死。
			begin_windup(world, (0.85 + 0.06 * stage) if enraged else (1.15 + 0.08 * stage))
			warning_position = world.player.position if pattern % 2 == 0 else position
			warning_radius = 125 if pattern % 2 == 0 else 85
	contact(world)
	animate_tick(dt)
