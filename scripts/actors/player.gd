extends "res://scripts/actors/actor_base.gd"
var debug_invincible := false
var shot_pattern := "straight"
var unlocked_patterns: Array[String] = ["straight"]
var bounces := 0
var character_id := "lan"
var crit_chance := 0.0
var pierce := 0
var armor := 0.0
var kill_heal := 0.0
var frost := false
var orbitals := 0
var orbit_timer := 0.0
var shield_charges := 0
var dash_burst := false
var dash_interval := 2.5
var damage := 18.0
var interval := 0.55
var shots := 1
var magnet := 90.0
var aura := 0
var level := 1
var xp := 0
## 只有长夜纪事注入升级曲线；其它模式保留原来的 5 + 3×等级。
var xp_curve: Dictionary = {}
var invulnerable := 0.0
var dash_cd := 0.0
var dash_time := 0.0
var skill_cd := 0.0
var skill_interval := 8.0
## 角色专属升级写入：技能强度系数与“每 2 灯愿额外护盾层数”。
var skill_power := 0.0
var shield_per_vow := 0
var facing := Vector2.RIGHT
var shot_timer := 0.0
var aura_timer := 0.0
## 场地与受伤带来的移动修正（v0.4.0 C36/C39）：
## speed_multiplier 由地图主题（灰潮圈）给出；slow_time 是受伤后的短时减速；
## external_push 是风道推力；inertia 打开后移动有加速/摩擦（霜原滑地）。
var speed_multiplier := 1.0
var slow_time := 0.0
var slow_factor := 0.62
var slow_duration := 1.1
var external_push := Vector2.ZERO
var inertia := false
var inertia_accel := 5.2
var inertia_friction := 1.9
var move_velocity := Vector2.ZERO

func setup(texture: Texture2D, profile: Dictionary = {}) -> void:
	kind = "player" if profile.get("id", "lan") == "lan" else "player_" + str(profile.id)
	configure({"hp": 110, "speed": 220, "radius": 17}, texture, Color("efcf92"))

func tick(dt: float, arena: Rect2, direction: Vector2) -> void:
	slow_time = maxf(0.0, slow_time - dt)
	invulnerable = maxf(0, invulnerable - dt)
	dash_cd = maxf(0, dash_cd - dt)
	orbit_timer -= dt
	skill_cd = maxf(0, skill_cd - dt)
	dash_time = maxf(0, dash_time - dt)
	shot_timer -= dt
	aura_timer -= dt
	if direction != Vector2.ZERO:
		facing = direction.normalized()
	var move_speed := speed * speed_multiplier * (slow_factor if slow_time > 0.0 else 1.0)
	var desired := direction.normalized() * move_speed
	if dash_time > 0:
		move_velocity = facing * 760
	elif inertia:
		# 霜原：先加速到目标速度，松手后滑行；冲刺仍然瞬间结算，保证逃生手段不受影响。
		if direction == Vector2.ZERO:
			move_velocity = move_velocity.lerp(Vector2.ZERO, clampf(inertia_friction * dt, 0.0, 1.0))
		else:
			move_velocity = move_velocity.lerp(desired, clampf(inertia_accel * dt, 0.0, 1.0))
	else:
		move_velocity = desired
	velocity = move_velocity + external_push
	position += velocity * dt
	position = position.clamp(arena.position + Vector2.ONE * 20, arena.end - Vector2.ONE * 20)
	animate_tick(dt)
	visual.visible = invulnerable <= 0 or int(invulnerable * 20) % 2 == 0

func dash() -> bool:
	if dead or dash_cd > 0:
		return false
	dash_time = 0.18
	dash_cd = dash_interval
	invulnerable = maxf(invulnerable, 0.3)
	return true

## 所有回血都必须走这里。main 在开局时把每幕恢复预算挂上来，
## 于是"击杀回血 / 回复药 / 幕间休整 / 升级回血 / 遗物回血"共享同一个上限，
## 而不是各自为政（那正是 v0.5.0 "每幕补满、站着打"的根因）。
## 没有挂 gate 时（旧测试、纯 Player 单测）行为与以前完全一致：直接回血。
var heal_gate := Callable()

## 返回**实际回复**的生命值。预算不足时可能小于 amount，甚至为 0。
## 只申请"真正缺的那部分"，所以满血时不会白白吃掉预算。
func heal(amount: float) -> float:
	if amount <= 0.0 or dead:
		return 0.0
	var needed: float = minf(amount, max_hp - hp)
	if needed <= 0.0:
		return 0.0
	var allowed := needed
	if heal_gate.is_valid():
		allowed = clampf(float(heal_gate.call(needed)), 0.0, needed)
	if allowed <= 0.0:
		return 0.0
	var before := hp
	hp = minf(max_hp, hp + allowed)
	return hp - before

func take_damage(amount: float) -> bool:
	return take_damage_with_receipt(amount)

func take_damage_with_receipt(amount: float, receipt: Callable = Callable()) -> bool:
	if debug_invincible or invulnerable > 0:
		return false
	if shield_charges > 0:
		shield_charges -= 1
		invulnerable = 0.5
		return false
	var accepted := _apply_damage(maxf(1, amount - armor), receipt)
	if accepted:
		invulnerable = 0.9
		# 受伤短时减速：制造压力，但减速幅度与时长都保证还能走出下一次预警（见 tests/v040.gd）。
		slow_time = slow_duration
	return accepted

func xp_needed() -> int:
	if xp_curve.is_empty():
		return 5 + level * 3
	var base: int = maxi(1, int(xp_curve.get("base", 5)))
	var linear: int = maxi(0, int(xp_curve.get("linear", 3)))
	var knee: int = maxi(1, int(xp_curve.get("knee", 20)))
	var bend: float = maxf(0.0, float(xp_curve.get("quadratic", 0.0)))
	var late: int = maxi(0, level - knee)
	return base + linear * level + ceili(bend * late * late)

func apply_upgrade(id: String) -> void:
	match id:
		"wave", "return", "split":
			if not id in unlocked_patterns: unlocked_patterns.append(id)
			shot_pattern = id
		"ricochet": bounces = mini(2, bounces + 1)
		"crit": crit_chance = minf(0.6, crit_chance + 0.1)
		"pierce": pierce = mini(4, pierce + 1)
		"barrier": armor = minf(8, armor + 2)
		"dash": dash_interval = maxf(1, dash_interval - 0.3)
		"damage": damage += 6
		"rate": interval = maxf(0.15, interval * 0.85)
		"speed": speed = minf(340, speed + 20)
		"shots": shots = mini(5, shots + 1)
		"magnet": magnet = minf(300, magnet + 40)
		"health":
			# 上限提升是构筑，不受恢复预算限制；回复的那 35 点算恢复，走 heal()。
			max_hp += 20
			heal(35)
		"aura": aura = mini(5, aura + 1)
		"skill": skill_interval = maxf(4, skill_interval - 1)

func apply_character(profile: Dictionary, texture: Texture2D = null) -> void:
	character_id = profile.id
	max_hp = float(profile.hp)
	hp = max_hp
	speed = float(profile.speed)
	damage = float(profile.damage)
	interval = float(profile.interval)
	shots = int(profile.shots)
	aura = int(profile.aura)
	crit_chance = float(profile.crit)
	pierce = int(profile.pierce)
	dash_burst = bool(profile.dash_burst)
	fallback_color = Color(profile.color)
	if texture: sprite.texture = texture
	sprite.modulate = fallback_color
	if sprite.texture:
		sprite.scale = Vector2.ONE * radius * 4.5 / maxf(sprite.texture.get_width(), sprite.texture.get_height())

func animation_name(moving: bool) -> String:
	if dash_time>0 and not dead and hit_flash<=0: return "dash"
	return super.animation_name(moving)
