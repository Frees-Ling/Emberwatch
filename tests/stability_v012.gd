extends SceneTree
## 原生实际墙钟长玩：正常1小时、高压半小时分别运行；不把加速逻辑时间或无敌替身当真人难度结论。
const Guard=preload("res://tests/isolate_guard.gd")
const Budget=preload("res://scripts/systems/runtime_budget.gd")
var game
var checks:=0
var failures:=0
var stress:=false
var started:=0
var peak:={"enemies":0,"projectiles":0,"drops":0,"vfx":0,"memory":0}
var frame_samples: Array[float]=[]
var frame_histogram: Array[int]=[]
var frame_count:=0
var frame_max_ms:=0.0
var reports: Array[Dictionary]=[]
func _initialize() -> void:
	if not Guard.require_sandbox("stability_v012"): return
	call_deferred("run")
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures+=1;push_error(label)
func boot() -> void:
	game.mark_briefings_seen();game.selected_mode=game.data.mode_index("interwoven");game.start_run("nightmare" if stress else "normal",120120);game.force_play_state()
	game.player.debug_invincible=true
	game.diagnostics.enabled=true
	if stress:
		game.debug.enter_session();game.developer_tools.speed=4;game.developer_tools.flags.life=true;game.developer_tools.flags.enemy_invincible=true
		game.director.mission=game.director.mission.duplicate(true)
		for act in game.director.mission.get("acts",[]): act.duration=999999;act.kills=999999
func run() -> void:
	stress=OS.get_environment("EMBERWATCH_SOAK_MODE")=="stress"
	var duration:=1800 if stress else 3600
	var override:=OS.get_environment("EMBERWATCH_SOAK_SECONDS")
	if override!="": duration=int(override) # 短调试仅标为短探针，不得写成60分钟证据。
	Engine.max_fps=60;DisplayServer.window_set_size(Vector2i(960,600))
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	check(AudioServer.get_driver_name()=="CoreAudio","actual native audio driver")
	for method in ["open_pause_menu","resume","show_rest_panel","choose_rest","show_shop","show_menu","on_player_died","restart_chapter","clear_combat_enemies","spawn_boss","force_play_state"]:
		check(game.has_method(method),"fixture API exists: "+method)
	if failures>0: game.queue_free();await process_frame;quit(1);return
	frame_histogram.resize(500);frame_histogram.fill(0)
	var fixture_period:=120000
	var fixture_override:=OS.get_environment("EMBERWATCH_SOAK_FIXTURE_SECONDS")
	if fixture_override!="": fixture_period=maxi(1000,int(fixture_override)*1000) # 快速测试仅验证过渡，正式长时不设置此项。
	boot();started=Time.get_ticks_msec()
	var last_sample:=started;var last_log:=started;var last_transition:=started;var last_recovery:=started;var previous_frame:=Time.get_ticks_usec()
	var tick_previous:=0;var transition_cursor:=0;var recovery_tests:=0
	while Time.get_ticks_msec()-started<duration*1000 and failures==0:
		var now:=Time.get_ticks_msec();var frame_now:=Time.get_ticks_usec()
		var frame_ms: float=(frame_now-previous_frame)/1000.0
		frame_samples.append(frame_ms);previous_frame=frame_now
		frame_histogram[mini(499,maxi(0,int(frame_ms)))]+=1;frame_count+=1;frame_max_ms=maxf(frame_max_ms,frame_ms)
		if frame_samples.size()>3600: frame_samples.pop_front()
		game.player.debug_invincible=true
		if game.state=="upgrade": game.choose_upgrade(0)
		elif game.state=="rest": game.choose_rest(-1);game.force_play_state()
		elif game.state in ["relic","equipment","paused","build"]: game.resume();game.force_play_state()
		elif game.state in ["lost","won","ending","choice","intermission","menu"]: boot()
		elif game.state!="playing": game.force_play_state()
		var elapsed: float=(now-started)/1000.0
		var target: Vector2=game.expedition.center if game.expedition.mode in ["escort","ritual","shelter"] else Vector2(640+sin(elapsed*.09)*280,430+cos(elapsed*.13)*150)
		var direction: Vector2=(target-game.player.position).normalized()
		Input.action_press("move_right",maxf(0,direction.x));Input.action_press("move_left",maxf(0,-direction.x))
		Input.action_press("move_down",maxf(0,direction.y));Input.action_press("move_up",maxf(0,-direction.y))
		if stress and now-last_sample>=500:
			for i in range(maxi(0,90-game.enemies.size())):
				var enemy=game.spawn_enemy(["brute","caster","archer","sentinel"][i%4],false,Vector2(140+(i%10)*90,230+(i/10)*35),1,"soak")
				if enemy: enemy.debug_invincible=true
			if not is_instance_valid(game.warden): game.director.act_index=5;game.spawn_boss()
			if is_instance_valid(game.warden): game.warden.debug_invincible=true
			for i in range(240-game.combat.projectiles.size()): game.combat.add_projectile(Vector2(300+i%16*30,220+i%10*30),Vector2(70,35).rotated(i*.31),1,i%2==0,0,false)
			for i in range(180-game.gems.size()): game.gems.append({"p":Vector2(80+i%20*47,170+i%10*42),"value":1})
			game.effects.burst(game.player.position,Color("ffd990"),320-game.effects.particles.size())
		if now-last_sample>=1000:
			last_sample=now
			var sample: Dictionary=game.diagnostics.snapshot(game)
			peak.enemies=maxi(peak.enemies,sample.enemies);peak.projectiles=maxi(peak.projectiles,sample.projectiles);peak.drops=maxi(peak.drops,sample.drops);peak.vfx=maxi(peak.vfx,sample.vfx);peak.memory=maxi(peak.memory,sample.memory_static_bytes)
			check(sample.enemies<=game.hard_enemy_cap() and sample.projectiles<=240 and sample.drops<=180,"bounded population/projectiles/drops")
			check(sample.audio_players==19 and sample.timers<8 and sample.tweens<20,"bounded audio/Timer/Tween")
			check(sample.music.max_silent_seconds<=2 and sample.music.max_signal_gap_seconds<2,"no unexpected music blank over 2 seconds")
			check(sample.ticks>tick_previous,"physics heartbeat advances without permanent block");tick_previous=sample.ticks
		if now-last_transition>=fixture_period:
			last_transition=now;transition_cursor+=1
			match transition_cursor%7:
				0: game.open_pause_menu();game.resume()
				1: game.show_rest_panel(0,"长时验收");game.choose_rest(-1);game.force_play_state()
				2: game.show_shop();game.force_play_state()
				3:
					if not stress:
						game.archive.persist=true;check(game.run_save.save(game,true),"isolated real save");check(game.run_save.restore(game),"isolated real restore");game.archive.persist=false;game.force_play_state()
				4: game.show_menu();boot()
				5: game.on_player_died(game.player);game.restart_chapter();game.force_play_state();game.player.debug_invincible=true
				6:
					game.clear_combat_enemies();game.director.act_index=5;game.spawn_boss();game.force_play_state()
			game.diagnostics.note("soak_fixture",{"index":transition_cursor})
		if now-last_recovery>=300000:
			last_recovery=now;recovery_tests+=1
			for player in game.audio.music: player.stop()
		if now-last_log>=30000:
			last_log=now
			var sample: Dictionary=game.diagnostics.snapshot(game);reports.append(sample)
			print("SOAK-HEARTBEAT: "+JSON.stringify({"mode":"stress4x" if stress else "normal1x","wall_seconds":elapsed,"ticks":sample.ticks,"enemies":sample.enemies,"projectiles":sample.projectiles,"drops":sample.drops,"memory":sample.memory_static_bytes,"music":sample.music,"profile":sample.profile}))
		await process_frame
	for action in ["move_left","move_right","move_up","move_down"]: Input.action_release(action)
	frame_samples.sort()
	var cumulative:=0;var full_p95:=0.0
	for i in range(frame_histogram.size()):
		cumulative+=frame_histogram[i]
		if cumulative>=ceili(frame_count*.95): full_p95=float(i+1);break
	var report:={"mode":"stress4x" if stress else "normal1x","actual_wall_seconds":(Time.get_ticks_msec()-started)/1000.0,"required_wall_seconds":duration,"checks":checks,"failures":failures,"peak":peak,"frame_p95_ms":full_p95,"frame_max_ms":frame_max_ms,"frame_count":frame_count,"frame_histogram_ms":frame_histogram,"fixture_period_seconds":fixture_period/1000.0,"frame_last_window_p95_ms":frame_samples[int(frame_samples.size()*.95)] if not frame_samples.is_empty() else 0,"recovery_tests":recovery_tests,"music":game.audio.diagnostics(),"samples":reports,"evidence":"native rendered automated scene/input, invulnerable test player, periodic scene/save fixtures; actual wall clock; not human gameplay or subjective balance"}
	var file:=FileAccess.open("res://docs/v012-soak-"+("stress" if stress else "normal")+".json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
	print("SOAK-FINAL: "+JSON.stringify(report))
	game.audio.shutdown();await create_timer(1).timeout;game.queue_free();await process_frame
	print("PASS: stability_v012 %d checks, failures %d"%[checks,failures]);quit(0 if failures==0 else 1)
