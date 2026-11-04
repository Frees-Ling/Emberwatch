extends RefCounted
## 开发动作通过明确指令调度。所有动作先由DebugDirector切入沙盒；不写正式成就/续局。
var flags: Dictionary = {}
var speed := 1.0
var world: Node
func _init(controller: Node) -> void: world=controller
func enabled(key: String) -> bool: return world.debug.session_active and bool(flags.get(key,false))
func tick() -> void:
	if not world.debug.session_active: return
	var p: Node=world.player
	p.debug_invincible=enabled("invincible") or enabled("life")
	if enabled("life"): p.hp=p.max_hp
	if enabled("resource"): world.kit.value=world.kit.resource_max
	if enabled("shield"): p.shield_charges=maxi(3,p.shield_charges)
	for item in ["heal","barrier","bomb"]:
		if enabled(item): world.inventory.supplies[item]=3
	if enabled("skill"): p.skill_cd=0;world.items.cooldowns.clear()
	if enabled("dash"): p.dash_cd=0
	for enemy in world.enemies: enemy.debug_invincible=enabled("enemy_invincible")
func reset() -> void:
	flags.clear();speed=1;world.campaign_world.merchant_override=0
	if is_instance_valid(world.player): world.player.debug_invincible=false
	for enemy in world.enemies: enemy.debug_invincible=false
func execute(command: String) -> String:
	if not preload("res://scripts/systems/player_storage.gd").developer_enabled(): return "正式包禁用开发功能"
	world.debug.enter_session()
	if world.state=="menu": world.start_run("story");world.force_play_state()
	var parts:=command.split(":")
	var key:=parts[0]
	var arg:=parts[1] if parts.size()>1 else ""
	match key:
		"toggle": flags[arg]=not bool(flags.get(arg,false))
		"speed": speed=clampf(float(arg),.5,4)
		"level": world.player.level=clampi(int(arg),1,100);world.player.xp=0
		"xp": world.player.xp+=maxi(0,int(arg))
		"gold": world.inventory.gold+=maxi(0,int(arg))
		"clean": world.player.slow_time=0;world.weapons.react.clear()
		"reset": reset();world.player.hp=world.player.max_hp;world.player.slow_time=0;world.player.dash_cd=0;world.player.skill_cd=0
		"clear": world.clear_combat_enemies()
		"kill":
			var target: Node=world.warden if is_instance_valid(world.warden) else (world.enemies[0] if not world.enemies.is_empty() else null)
			if target: target.debug_invincible=false;target.take_damage(target.max_hp*2)
		"spawn","elite": world.spawn_enemy(arg,key=="elite",Vector2.INF,1,"debug")
		"act":
			world.clear_combat_enemies();world.director._enter_act(clampi(int(arg),0,world.director.act_count()-1));world.force_play_state()
		"next": execute("act:"+str(mini(5,world.director.act_index+1)))
		"event":
			if arg=="tide":
				world.blackout=10
				if "echo" not in world.campaign_world.current_rules: world.campaign_world.current_rules.append("echo")
				world.campaign_world.echo_clock=.1
			elif arg=="rescue" and world.expedition.events.size()<3: world.expedition.events.append({"id":"rescue","p":world.player.position+Vector2(60,0),"left":65.0})
			else: world.expedition.mode=arg;world.expedition.progress=0;world.expedition.center=world.player.position
		"gate":
			if not world.campaign_world.toggle_gate(world): return "落闸内有角色，先移开再关闭"
		"map_reset": world.campaign_world.setup_act(world);world.expedition.setup(world.director.act_index)
		"complete": world.debug.run_combat_action("clear_chapter")
		"weapon":
			if world.weapons.catalog.has(arg):
				if arg not in world.weapons.slots and arg not in world.weapons.pack: world.weapons.pack.append(arg)
				world.weapons.equip(arg,world.weapons.active,"rest")
		"switch": world.weapons.active=1-world.weapons.active;world.charged_attack.cancel()
		"relic": world.weapons.acquire(arg,world)
		"item": world.items.grant(arg)
		"empty": world.weapons.pack.clear();world.weapons.relic_pack.clear();world.weapons.cargo.clear();world.cargo.reset();world.items.owned.clear();world.items.slots.assign(["",""]);world.items.clear()
		"full":
			for id in world.weapons.relic_catalog:
				if preload("res://scripts/systems/backpack_system.gd").entries(world).size()>=8: break
				if not world.weapons.has_relic(id): world.weapons.relic_pack.append(id)
		"flag": world.story.flags[arg]=not bool(world.story.flags.get(arg,false))
		"ally":
			if not world.has_ally() and arg=="up": world.spawn_ally("mi")
			if world.has_ally():
				if arg=="down": world.ally.take_damage(world.ally.max_hp*2)
				else: world.ally.hp=world.ally.max_hp
		"set_flag":
			if parts.size()>=3: world.story.flags[arg]=parts[2]=="true"
		"merchant":
			world.campaign_world.merchant_override=-1 if arg=="off" else 1
			if arg!="off": world.show_shop()
			elif world.state=="shop": world.state=world.shop_return_state;world.ui.panel.hide()
		"music_recover": world.audio.force_recovery()
		"diagnostic_export": return world.diagnostics.export_report(world)
		"status":
			if not world.enemies.is_empty(): world.weapons.react.apply(world.enemies[0],arg)
		"reaction":
			if not world.enemies.is_empty():
				var target: Node2D=world.enemies[0]
				var pair: Array={"shatter":["ice","heavy"],"spread":["fire","wind"],"chain":["wet","shock"],"reverse":["black","ash"],"blood":["bleed","fire"]}.get(arg,[])
				if pair.size()==2: world.weapons.react.apply(target,pair[0]);world.weapons.react.hit(world,target,pair[1],world.player.damage)
		_: return "不支持的开发指令："+command
	tick()
	return "调试沙盒："+command
func snapshot() -> Dictionary:
	var active_sources:=0
	for voice in world.audio.voices+world.audio.music+[world.audio.pressure_layer]:
		if voice.playing: active_sources+=1
	var save_bytes:=0
	if FileAccess.file_exists(world.run_save.path):
		var file:=FileAccess.open(world.run_save.path,FileAccess.READ);save_bytes=file.get_length()
	return {"FPS":Engine.get_frames_per_second(),"敌人":world.enemies.size(),"弹丸":world.combat.projectiles.size(),"掉落":world.gems.size(),"特效":world.effects.particles.size()+world.effects.rings.size()+world.effects.labels.size(),"寻路请求":world.campaign_world.navigation.searches,"音乐":world.audio.current_asset,"音源":active_sources,"存档字节":save_bytes,"场景":world.state,"章节":world.story.current,"幕":world.director.act_index+1,"速度":speed,"诊断":world.diagnostics.snapshot(world)}
