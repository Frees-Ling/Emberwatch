extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
const Storage=preload("res://scripts/systems/player_storage.gd")
var game
var checks:=0
var failures:=0
func _initialize() -> void:
	if not Guard.require_sandbox("features_v010"): return
	call_deferred("run")
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures+=1;push_error(label)
func run() -> void:
	check(Storage.domain()=="automated_test","test domain derived from physical sandbox, not forged env")
	var folder:="user://epoch-probe"
	DirAccess.make_dir_recursive_absolute(folder+"/debug/backup")
	for name in ["story.cfg","run.save.bak","debug/backup/old.save"]:
		var file:=FileAccess.open(folder+"/"+name,FileAccess.WRITE);file.store_string("old progress");file.close()
	check(Storage.prepare(folder,"release","test-r1")==OK,"first release initializes clean epoch")
	check(not FileAccess.file_exists(folder+"/story.cfg") and not FileAccess.file_exists(folder+"/debug/backup/old.save"),"all legacy and nested debug backups erased")
	var file:=FileAccess.open(folder+"/domains/release/current.save",FileAccess.WRITE);file.store_string("current");file.close()
	check(Storage.prepare(folder,"release","test-r1")==OK and FileAccess.file_exists(folder+"/domains/release/current.save"),"same generation preserves progress")
	check(Storage.prepare(folder,"debug","test-r2")==OK and FileAccess.file_exists(folder+"/domains/release/current.save"),"debug domain does not wipe release")
	check(Storage.prepare(folder,"release","test-r2")==OK and not FileAccess.file_exists(folder+"/domains/release/current.save"),"new generation resets every old current save")
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.mark_briefings_seen();game.start_run("normal",101001);game.force_play_state()
	check(game.campaign_balance.baselines.acts.size()==126,"all 126 act baselines compiled")
	for chapter in game.campaign_balance.baselines.acts:
		var row: Dictionary=game.campaign_balance.baselines.acts[chapter]
		check(row.has("recovery_fraction") and row.has("drop_budget") and not row.enemies.is_empty(),"complete encounter baseline "+chapter)
	var real_progress: Variant=game.archive
	game.show_menu();game.selected_mode=game.data.mode_index("interwoven");game.selected_difficulty="nightmare"
	game.selected_character=1
	game.launch_run()
	check(game.state=="briefing" and game.ui.briefing_open(),"other routes retain quickstart before combat")
	check(not game.ui.briefing_layer.always_button.visible,"quickstart cannot permanently suppress itself")
	check(game.ui.briefing_layer.list.get_child_count()==5,"other routes keep five illustrated quickstart steps")
	game.ui.briefing_layer.cancel()
	check(game.state=="menu" and not game.ui.briefing_open(),"legacy quickstart cancel returns without starting")
	game.selected_character=0
	game.launch_run()
	check(game.state=="briefing" and game.ui.briefing_layer.list.get_child_count()==1,"first-watch route has one compact opening card")
	game.ui.briefing_layer.close()
	check(game.state=="playing" and game.first_watch_active(),"first-watch route starts directly, without blocking chapter layers")
	check(game.director.difficulty=="nightmare" and game.depth_enabled,"tutorial continue preserves chosen mode and difficulty")
	check(game.director.act_count()==6 and game.director.kill_target()==18 and not game.director.has_warden(),"pilot chapter retains six acts and starts with 18 kills, not a boss")
	game.force_play_state()
	check(game.items.grant("ward_flare"),"lamp acquired")
	game.items.slots[0]="ward_flare";game.player.position=Vector2(260,350)
	check(game.items.use_slot(game,0),"actual lamp use")
	game.player.position=Vector2(990,530);game.vision.refresh(game)
	check(game.vision.visible and game.vision.flare_lights.size()==1,"inferno mask receives independent lamp source")
	check(game.vision.flare_lights[0]==Vector3(260,350,120),"lamp stays at use position after player leaves")
	check(game.vision.material.get_shader_parameter("flare_count")==1,"actual shader light count updated")
	game.items.tick(6.1,game);game.vision.refresh(game)
	check(game.vision.flare_lights.is_empty() and game.vision.material.get_shader_parameter("flare_count")==0,"expired light removed from actual darkness mask")
	game.items.cooldowns.clear();game.items.use_slot(game,0);game.items.clear();game.vision.refresh(game)
	check(game.vision.flare_lights.is_empty(),"cleared act cannot carry light forward")
	game.player.skill_cd=4.2;game.player.dash_cd=.8;game.ui.refresh()
	check(game.ui.hud.icon_controls.skill.label.text=="4.2","skill remaining seconds visible")
	check(game.ui.hud.icon_controls.skill.label.get_theme_font_size("font_size")>=22,"large skill countdown")
	game.player.skill_cd=0;game.ui.refresh()
	check(game.ui.hud.icon_controls.skill.label.text=="" and game.ui.hud.hotbar.skill.available,"ready state uses bright icon without redundant text")
	for weapon in ["frost","thunder","ember","wind"]:
		game.clear_combat_enemies();game.player.position=Vector2(640,400)
		game.weapons.slots[0]=weapon;game.weapons.active=0;game.charged_attack.recovery=0
		var direction: Vector2=(game.aim_position()-game.player.position).normalized()
		var enemy: Node=game.spawn_enemy("brute",false,game.player.position+direction*(180 if weapon=="thunder" else 90))
		enemy.hp=99999;enemy.max_hp=99999;game.grid.rebuild(game.enemies)
		check(game.charged_attack.begin(game),"charge begins "+weapon)
		game.charged_attack.tick(10,game)
		check(game.charged_attack.ratio()==1,"charge growth capped "+weapon)
		check(game.charged_attack.release(game),"charged release "+weapon)
		game.combat.tick(.5,game)
		check(enemy.hp<99999,"actual charged attack hits "+weapon)
	game.clear_combat_enemies()
	game.charged_attack.recovery=0;game.charged_attack.begin(game);game.charged_attack.tick(.6,game);game.state="paused"
	check(not game.charged_attack.release(game) and not game.charged_attack.holding,"paused charge cannot attack")
	game.force_play_state()
	game.developer_tools.execute("toggle:invincible")
	check(game.debug.session_active and game.archive!=real_progress,"developer action swaps to isolated sandbox before mutation")
	var hp: float=game.player.hp
	game.player.take_damage(99999)
	check(game.player.hp==hp and not game.player.dead,"invincibility rejects lethal damage")
	game.developer_tools.execute("toggle:heal");game.inventory.supplies.heal=0;game.developer_tools.tick()
	check(game.inventory.supplies.heal==3,"infinite supply reapplied")
	game.developer_tools.execute("level:70");check(game.player.level==70,"set level")
	game.developer_tools.execute("gold:123");check(game.inventory.gold>=123,"add gold")
	game.developer_tools.execute("spawn:caster");check(not game.enemies.is_empty(),"specified enemy")
	game.developer_tools.execute("toggle:enemy_invincible")
	var e: Node=game.enemies.back();var eh: float=e.hp;e.take_damage(e.max_hp*2)
	check(e.hp==eh,"enemy invincibility")
	game.developer_tools.execute("item:frost_sword")
	game.developer_tools.execute("toggle:skill");game.developer_tools.tick()
	check(game.player.skill_cd==0,"unlimited skill")
	game.developer_tools.execute("reaction:chain");check(int(game.weapons.react.reactions.get("连锁",0))>0,"actual reaction pipeline")
	game.developer_tools.execute("speed:4");check(game.developer_tools.speed==4,"sim speed control")
	game.debug.exit_session();check(not game.player.debug_invincible and game.developer_tools.speed==1,"debug flags removed on exit")
	for key in game.audio.tracks:
		var stream: AudioStream=game.audio.tracks[key]
		if stream is AudioStreamWAV:
			var samples: int=stream.data.size() / ((2 if stream.format==AudioStreamWAV.FORMAT_16_BITS else 1) * (2 if stream.stereo else 1))
			check(stream.loop_end==samples,"WAV loop uses frames not scalar samples "+key)
	game.audio.play_music("depth_battle");game.audio.music[game.audio.active_music].stop();game.audio.ensure_music()
	check(game.audio.music[game.audio.active_music].playing and game.audio.recovery_count>0,"music resumes on unexpected stop")
	game.audio.play_music("depth_rest");check(game.audio.current_track=="depth_rest" and game.audio.music[game.audio.active_music].playing,"rest music live")
	game.audio.shutdown();await create_timer(1.0).timeout;game.quit_flow();game.queue_free();await process_frame
	print("PASS: features_v010 %d checks, %d failures"%[checks,failures]);quit(0 if failures==0 else 1)
