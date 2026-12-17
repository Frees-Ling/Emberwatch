extends "res://scripts/actors/enemies/enemy_base.gd"
const Telegraph = preload("res://scripts/systems/boss_telegraph.gd")
const Phase=preload("res://scripts/systems/boss_phase.gd")
var pattern:=0
var stage:=1
var stage_flash:=0.0
var depth_exposure:=0.0
var depth_hazard_clock:=6.5
var charges_spent:=0
## 七种首领通过招式数据组合，预警与结算共用已锁定的attack字典，不会说谎。
var difficulty_extra_moves: Array=[]
var identity := "gate"
var title := "断链门卫"
var moves: Array=[]
var attack: Dictionary={}
var weak_spots: Array[Vector2]=[]
var weak_hits:=0
var guard_active:=false
var add_charge:=0
var combo_data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/boss_combos.json"))
var combo_queue: Array[Dictionary]=[]
var combo_name := ""
var combo_started := 0
var combo_steps := 0
func configure_identity(id: String,profile: Dictionary,world: Node) -> void:
	difficulty_extra_moves=world.campaign_world.rules_for(world.director.difficulty).get("boss_extra_moves",[]).duplicate(true)
	identity=id;title=str(profile.get("name",id));moves=profile.get("moves",[]).duplicate(true)
	add_charge=world.campaign_world.tolls
	var frames: SpriteFrames=AnimationAtlas.boss_frames(id)
	if frames!=null:
		if animation==null:
			animation=AnimatedSprite2D.new();animation.material=hit_material;visual.add_child(animation)
		animation.sprite_frames=frames;animation.speed_scale=0;animation.play("idle");sprite.hide()
		var first:=frames.get_frame_texture("idle",0)
		animation.scale=Vector2.ONE*radius*3.4/maxf(first.get_width(),first.get_height())
	fallback_color=Color(profile.get("color","d04f63"));sprite.modulate=fallback_color
	max_hp*=float(profile.get("hp",1));hp=max_hp
	weak_spots.assign([Vector2(280,270),Vector2(1000,580)])
	world.ui.toast(title+"："+str(profile.get("counter","观察预警后反击")))
## 终幕生命池累计存储，伤害钳在阶段边界；保存总血量即可恢复，不会重复回血。
var barrage_waves := 0
var barrage_clock := 0.0
var phase_sprite: Sprite2D
var finale := false
var phase_hp: Array[float]=[]
var transition_left := 0.0
var pending_stage := 0
var transition_seconds := 2.0
func configure_finale(world: Node) -> void:
	finale=world.director.act_index>=world.director.act_count()-1
	if not finale: return
	var baseline:=max_hp
	var row: Dictionary=world.campaign_balance.act_baseline(world.story.current,world.director.act_index).get("boss_parameters",{})
	phase_hp.clear()
	for factor in row.get("phase_hp",world.campaign_balance.data.get("finale_phase_hp",[1.0,1.4,1.8])): phase_hp.append(baseline*float(factor))
	max_hp=phase_hp.reduce(func(total,value):return total+value,0.0);hp=max_hp
	transition_seconds=float(row.get("transition_seconds",world.campaign_balance.data.get("finale_transition_seconds",2.0)))
	world.ui.toast("章节终幕 · "+title+"：三阶段生命依次耗尽；转阶段期间暂时不能造成伤害。")
func remaining_after_stage() -> float:
	var total:=0.0
	for i in range(stage,phase_hp.size()): total+=phase_hp[i]
	return total
func phase_ratio() -> float:
	return clampf((hp-remaining_after_stage())/maxf(1,phase_hp[stage-1]),0,1) if finale else hp/maxf(1,max_hp)
func take_damage(amount: float) -> bool:
	if debug_invincible: return false
	if not finale: return super.take_damage(amount)
	if dead or amount<=0 or transition_left>0 or pending_stage>0: return false
	if stage>=3: return super.take_damage(amount)
	var boundary:=remaining_after_stage()
	hp=maxf(boundary,hp-amount);hit_flash=.15
	if hp<=boundary: pending_stage=stage+1
	return true
func available_moves() -> Array:
	if not finale: return moves.duplicate(true)+difficulty_extra_moves
	var result: Array=moves.slice(0,mini(moves.size(),2 if stage==1 else moves.size())).duplicate(true)
	if stage>=2: result.append({"kind":"ring","warning":"ring","radius":150,"count":10,"windup":1.35,"recovery":2.5})
	if stage>=3: result.append({"kind":"spiral","warning":"ring","radius":180,"count":14,"windup":1.6,"recovery":3.0})
	if stage>=3: result.append({"kind":"fan","warning":"fan","radius":220,"count":9,"windup":1.2,"recovery":1.9})
	result.append_array(difficulty_extra_moves)
	return result

func stage_for_ratio(ratio: float) -> int: return Phase.for_ratio(ratio)
func enter_stage(world: Node,next_stage: int) -> void:
	barrage_waves=0
	combo_queue.clear();combo_name=""
	stage=next_stage;stage_flash=.8;pattern=0;depth_exposure=2.5
	attack_timer=1.0;phase="approach";clear_warning()
	world.effects.ring(position,140+stage*40,Color("ff9b8d"))
	world.effects.text(position-Vector2(0,95),"第%d阶段 · 弱点2.5秒"%stage,Color("97e7ff"),18)
	world.ui.toast(title+"进入第%d阶段；弱点窗口开启，观察下一次起手。"%stage)
	world.achieve("boss_stage",{"stage":stage,"enemy_kind":kind})

func next_attack_kind() -> String:
	return str(attack.get("warning",KIND_AREA))
func tick(dt: float,world: Node) -> void:
	depth_exposure=maxf(0,depth_exposure-dt)
	if stage>=2 and world.expedition.rescued:
		depth_hazard_clock-=dt
		if depth_hazard_clock<=0:
			depth_hazard_clock=6.5
			if world.player.position.distance_to(world.expedition.center)<140: world.player.invulnerable=maxf(.5,world.player.invulnerable)
	stage_flash=maxf(0,stage_flash-dt);attack_timer-=dt
	if finale and pending_stage>0:
		enter_stage(world,pending_stage);pending_stage=0;transition_left=transition_seconds
		world.audio.play_sfx("boss_phase",-4,.6)
	if finale and transition_left>0:
		transition_left=maxf(0,transition_left-dt);velocity=Vector2.ZERO;animate_tick(dt);apply_form();return
	var next:=stage if finale else stage_for_ratio(hp/maxf(1,max_hp))
	if next!=stage:
		enter_stage(world,next);world.audio.play_sfx("boss_phase",-4,.6)
		world.audio.play_music("boss_phase2" if stage==2 else "boss_phase3")
	if barrage_waves>0:
		barrage_clock-=dt
		if barrage_clock<=0:
			barrage_clock=.4;barrage_waves-=1
			for i in range(2,14):
				world.combat.enemy_shot(world,position,Vector2.RIGHT.rotated(TAU*i/14.0+pattern*.18+barrage_waves*.12),210,contact_damage*.8)
	guard_active=identity=="gate" and phase=="approach" and depth_exposure<=0
	if phase=="windup":
		velocity=Vector2.ZERO;windup-=dt
		if windup<=0:
			execute(world);pattern+=1;phase="approach";clear_warning();attack_pose=.3
			if not combo_queue.is_empty():
				attack_timer=float(combo_data.between_attacks)
				combo_steps+=1
			else:
				attack_timer=maxf(float(combo_data.after_combo) if combo_name!="" else 1.2,float(attack.get("recovery",2.8))-.22*(stage-1))
				combo_name=""
			depth_exposure=1.5 if weak_hits>0 else .8
	else:
		move_to(world.player.position,speed*(.8+.12*stage),dt)
		if attack_timer<=0 and world.can_begin_attack(self) and not moves.is_empty():
			attack=select_attack()
			phase="windup";begin_windup(world,maxf(1.0,float(attack.get("windup",1.4))))
			aim=(world.player.position-position).normalized()
			warning_kind=str(attack.get("warning",KIND_AREA));warning_line=warning_kind in ["line","fan"]
			warning_position=world.player.position if warning_kind==KIND_AREA else position
			# 方位提示不应把尚未锁定的回响或召唤误认成已锁定的圆形落点。
			var attack_kind := str(attack.get("kind", ""))
			if attack_kind == "echo": warning_kind = "echo"
			elif attack_kind == "summon": warning_kind = KIND_SUMMON
			elif attack_kind == "tide": warning_kind = "tide"
			warning_radius=float(attack.get("radius",110))
			world.audio.play_sfx("warning",-7,.3)
	for p in weak_spots:
		if phase=="windup" and world.player.position.distance_to(p)<42:
			weak_hits=mini(2,weak_hits+1);depth_exposure=3;world.effects.text(p,"场地锁印已碎",Color("86dfcc"));world.achieve("boss_lock_broken",{"identity":identity});weak_spots.erase(p);break
	contact(world);animate_tick(dt);apply_form()

## 连招是有上限的顺序队列：每一步重新锁位置、申请预警名额，再结算。
## 不把多种伤害同帧叠到玩家身上；转阶段清队列，末步提供反击恢复窗口。
func select_attack() -> Dictionary:
	if not combo_queue.is_empty(): return combo_queue.pop_front()
	if pattern%int(combo_data.cadence)==int(combo_data.cadence)-1:
		var options: Array=combo_data.identities.get(identity,[]).filter(func(c): return stage>=int(c.min_stage))
		if not options.is_empty():
			var combo: Dictionary=options[combo_started%options.size()]
			combo_started+=1;combo_name=str(combo.name)
			for kind in combo.sequence.slice(0,int(combo_data.max_chain)):
				combo_queue.append(combo_data.templates[kind].duplicate(true))
			return combo_queue.pop_front()
	var pool:=available_moves()
	return pool[(pattern+stage if stage>=2 and identity=="heart" else pattern)%pool.size()].duplicate(true)
## 同一个终点供预警和实际冲锋使用，包含地图阻挡。沿用出手时当前位置，不改变移动规则。
func charge_end(world: Node) -> Vector2:
	return world.campaign_world.navigation.resolve(position, position + aim * warning_radius, radius)

func telegraph_geometry(world: Node) -> Dictionary:
	if dead or phase != "windup" or attack.is_empty(): return {}
	var attack_kind := str(attack.get("kind", ""))
	match attack_kind:
		"charge":
			return {"kind": "charge", "from": position, "to": charge_end(world), "radius": radius + world.player.radius}
		"fan":
			return {"kind": "fan", "from": position, "directions": Telegraph.fan_directions(aim, int(attack.get("count", 3)), stage)}
		"tide":
			return {"kind": "tide", "zones": Telegraph.tide_zones(warning_position, stage)}
		"echo", "summon":
			# 回响出手才读取玩家位置；召唤使用实际生成规则。都不承诺某一块地面会受击。
			return {"kind": attack_kind, "from": position}
	return {}

func execute(world: Node) -> void:
	var amount:=contact_damage*(1+.12*(stage-1))
	match str(attack.get("kind","area")):
		"spiral":
			barrage_waves=3;barrage_clock=0
			world.effects.text(position-Vector2(0,70),"三轮织潮 · 穿过留白",Color("ffcf86"),16)
		"area": world.combat.explode(world,warning_position,warning_radius,amount,false)
		"ring":
			var count:=int(attack.get("count",8))+2*(stage-1)
			for i in range(count): world.combat.enemy_shot(world,position,Vector2.RIGHT.rotated(TAU*i/count+pattern*.19),165+stage*15,amount*.65)
		"fan":
			for direction in Telegraph.fan_directions(aim, int(attack.get("count", 3)), stage):
				world.combat.enemy_shot(world, position, direction, 230, amount * 0.7)
		"charge":
			# 连续扫掠线段距离，伤害范围与锁线一致；落点由地图碰撞裁剪。
			var end := charge_end(world)
			var point: Vector2=Geometry2D.get_closest_point_to_segment(world.player.position,position,end)
			if point.distance_to(world.player.position)<radius+world.player.radius: world.combat.hurt_player(world,amount,"首领冲锋")
			position=end;world.effects.ring(position,55,fallback_color)
		"summon":
			var adds: Array=attack.get("pool",["runner"])
			var count:=mini(4,stage-(1 if world.expedition.rescued else 0))
			for i in range(maxi(1,count)):
				if world.enemies.size()<int(world.director.current().cap): world.spawn_enemy(str(adds[i%adds.size()]),false,Vector2.INF,1,"boss")
		"tide":
			for zone in Telegraph.tide_zones(warning_position, stage):
				if world.encounters.hazards.size() >= 6: break
				world.encounters.hazards.append({"p": zone.p, "radius": zone.radius, "delay": 1.6})
		"echo":
			for i in range(2):
				if world.encounters.hazards.size()<6: world.encounters.hazards.append({"p":world.player.position+Vector2(-110 if i==0 else 110,0),"radius":90.0,"delay":2.0})
	if charges_spent<add_charge and stage>=2 and world.encounters.hazards.size()<6:
		charges_spent+=1
		world.encounters.hazards.append({"p":world.player.position,"radius":75.0,"delay":2.4})
		world.ui.toast("血价兑现：追加落点已锁定，2.4秒后爆发。")
	world.effects.burst(position,fallback_color,18)
	if world.expedition.contract or world.weapons.owns("black_contract"):
		if stage>=2 and world.encounters.hazards.size()<6: world.encounters.hazards.append({"p":world.player.position,"radius":72.0,"delay":2.0})
func incoming_multiplier(world: Node) -> float:
	if guard_active:
		var angle: Vector2=(world.player.position-position).normalized()
		if angle.dot(facing_direction)>.25: return .45
	return 1.4 if depth_exposure>0 else 1.0

## 保留碰撞体，视觉阶段变化仅作用在美术节点；冠片/肩翼使轮廓也不同。
func apply_form() -> void:
	if not finale: return
	var form: Texture2D=AnimationAtlas.boss_form(identity,stage)
	if form!=null:
		if phase_sprite==null:
			phase_sprite=Sprite2D.new();phase_sprite.material=hit_material;visual.add_child(phase_sprite)
		phase_sprite.texture=form;phase_sprite.scale=Vector2.ONE*radius*3.4/maxf(form.get_width(),form.get_height())
		phase_sprite.flip_h=sprite.flip_h;phase_sprite.show();sprite.hide()
		if animation!=null: animation.hide()
	else:
		if phase_sprite!=null: phase_sprite.hide()
		if animation!=null: animation.show()
	visual.modulate=Color.WHITE if form!=null else [Color.WHITE,Color("ffd098"),Color("ff8aa0")][stage-1]
	visual.scale=Vector2.ONE*(1.0+.12*(stage-1))
	queue_redraw()
func _draw() -> void:
	super._draw()
	if not finale or stage<2 or dead or phase_sprite!=null: return
	var color:=Color("ffcf86") if stage==2 else Color("f37c99")
	for side in [-1,1]:
		var wing:=PackedVector2Array([Vector2(side*radius,-15),Vector2(side*(radius+18*stage),-35),Vector2(side*(radius+12),12)])
		draw_colored_polygon(wing,Color(color,.25));draw_polyline(wing,color,2,true)
	if stage==3:
		for i in range(5):
			var x:=float(i-2)*12
			draw_line(Vector2(x,-radius-12),Vector2(x,-radius-27-absf(x)*.25),color,3,true)
