extends RefCounted
## 蓄力是独立状态机：锁定按下时的武器、暂停/换装取消、按松开时瞄准方向释放。
## 不改飞行中弹丸；伤害及元素反应仍进入CombatSystem，预算由其统一约束。
var holding := false
var elapsed := 0.0
var weapon_id := ""
var recovery := 0.0
var configs: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/charged_attacks.json"))
var _hold_token := 0
var _hold_input: InputEvent

func cancel() -> void:
	holding = false
	elapsed = 0
	weapon_id = ""
	_hold_input = null

func begin(world: Node, event: InputEvent = null) -> bool:
	if world.state!="playing" or world.debug_overlay or recovery>0 or world.player.dead: return false
	if event != null and (holding or not _tracked_input(event)):
		return false
	_hold_token += 1
	_hold_input = event
	holding=true;elapsed=0;weapon_id=str(world.weapons.current().id) if world.depth_enabled else "legacy"
	return true
func tick(dt: float,world: Node) -> void:
	recovery=maxf(0,recovery-dt)
	if not holding: return
	if world.state!="playing" or world.player.dead or (world.depth_enabled and weapon_id!=str(world.weapons.current().id)): cancel();return
	elapsed=minf(float(configs[weapon_id].duration),elapsed+dt)
func ratio() -> float:
	return clampf(elapsed/float(configs.get(weapon_id,{"duration":1}).duration),0,1) if holding else 0
## 原始事件只提供延迟取消用票据；真正射击仍由未处理的游戏输入触发。
func release_token(event: InputEvent) -> int:
	if not holding or event == null or (event.is_pressed() and not event.is_canceled()) or not _matches_hold_input(event):
		return -1
	return _hold_token

func cancel_if_token(token: int) -> void:
	if holding and token >= 0 and token == _hold_token:
		cancel()

static func _tracked_input(event: InputEvent) -> bool:
	return event is InputEventMouseButton or event is InputEventKey or event is InputEventJoypadButton or event is InputEventAction

func _matches_hold_input(event: InputEvent) -> bool:
	if _hold_input == null or event == null or _hold_input.device != event.device:
		return false
	if _hold_input is InputEventMouseButton and event is InputEventMouseButton:
		return (_hold_input as InputEventMouseButton).button_index == event.button_index
	if _hold_input is InputEventJoypadButton and event is InputEventJoypadButton:
		return (_hold_input as InputEventJoypadButton).button_index == event.button_index
	if _hold_input is InputEventAction and event is InputEventAction:
		return (_hold_input as InputEventAction).action == event.action
	if _hold_input is InputEventKey and event is InputEventKey:
		var original := _hold_input as InputEventKey
		if original.physical_keycode != 0 and event.physical_keycode != 0:
			return original.physical_keycode == event.physical_keycode and original.location == event.location
		return original.keycode != 0 and original.keycode == event.keycode and original.location == event.location
	return false

func release(world: Node, event: InputEvent = null) -> bool:
	if not holding: return false
	if event == null and _hold_input != null: return false
	if event != null:
		if release_token(event) < 0 or event.is_pressed(): return false
		if event.is_canceled():
			cancel()
			return false
	if world.state!="playing" or world.debug_overlay or world.player.dead or (world.depth_enabled and weapon_id!=str(world.weapons.current().id)): cancel();return false
	var id:=weapon_id
	var amount_ratio:=ratio()
	cancel()
	var entry: Dictionary=configs[id]
	if amount_ratio<float(entry.minimum): return false
	recovery=float(entry.recovery)
	var amount: float=world.player.damage*(float(entry.power_min)+amount_ratio*float(entry.power_gain))
	var dir: Vector2=(world.aim_position()-world.player.position).normalized()
	if dir==Vector2.ZERO: dir=world.player.facing
	world.player.attack_pose=.35;world.player.cast_pose=.25
	var color:=Color(entry.color)
	world.effects.ring(world.player.position,45+amount_ratio*45,color)
	world.audio.play_sfx("weapon_"+id if id!="legacy" else "skill",-5,.15)
	match id:
		"frost":
			var radius: float=120+100*amount_ratio
			for enemy in world.enemies.duplicate():
				if not enemy.dead and enemy.position.distance_to(world.player.position)<=radius+enemy.radius:
					world.combat.hurt_enemy(world,enemy,amount,false,"ice")
					if not enemy.dead: world.weapons.react.apply(enemy,"frozen",.45+amount_ratio*.7)
			world.combat.projectiles=world.combat.projectiles.filter(func(b):return b.friendly or b.p.distance_to(world.player.position)>radius)
			world.effects.ring(world.player.position,radius,color)
		"thunder":
			var center: Vector2=world.player.position+dir*(90+amount_ratio*90)
			world.combat.explode(world,center,70+amount_ratio*75,amount,true)
			for enemy in world.enemies.duplicate():
				if not enemy.dead and enemy.position.distance_to(center)<120: world.weapons.react.hit(world,enemy,"shock",amount)
		"ember","wind","legacy":
			var count:=3 if id=="ember" else (1 if id=="wind" else 2)
			for i in range(count):
				var style:={"element":"fire" if id=="ember" else ("wind" if id=="wind" else ""),"life":2.0,"pattern":"straight","guidance":"none"}
				world.combat.add_projectile(world.player.position,dir.rotated((i-(count-1)*.5)*.13)*(730 if id=="wind" else 520),amount,true,4 if id=="wind" else 1,false,style)
	world.player.shot_timer=maxf(world.player.shot_timer,recovery)
	return true
