extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
var game
func _initialize() -> void:
	if not Guard.require_sandbox("hotpath_profile_v012"): return
	call_deferred("run")
func run() -> void:
	Engine.max_fps=60
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.mark_briefings_seen();game.selected_mode=game.data.mode_index("interwoven");game.start_run("nightmare",12012);game.force_play_state()
	game.director.spawn_timer=99999;game.director.event_index=999;game.director.elite_spawned=true;game.inventory.chest_spawned=true
	game.player.position=Vector2(1170,690);game.player.magnet=0;game.player.shot_timer=99999;game.player.debug_invincible=true
	game.expedition.mode="";game.expedition.event_index=3
	for i in range(90):
		var enemy=game.spawn_enemy("brute",false,Vector2(140+(i%10)*85,230+(i/10)*30))
		if enemy: enemy.debug_invincible=true
	for i in range(180): game.gems.append({"p":Vector2(80+(i%20)*47,170+(i/20)*40),"value":1})
	var sim: Array[float]=[];var ui: Array[float]=[]
	for i in range(420):
		var start:=Time.get_ticks_usec();game.simulate(1.0/60)
		var middle:=Time.get_ticks_usec();game.ui.refresh()
		if i>=120: sim.append((middle-start)/1000.0);ui.append((Time.get_ticks_usec()-middle)/1000.0)
		await process_frame
	sim.sort();ui.sort()
	var report:={"samples":sim.size(),"fixed_seed":12012,"enemy_cap":game.hard_enemy_cap(),"simulation_p95_ms":sim[int(sim.size()*.95)],"ui_p95_ms":ui[int(ui.size()*.95)],"simulation_p50_ms":sim[sim.size()/2],"ui_p50_ms":ui[ui.size()/2],"measurement":"real same-machine process; fixed scene, no renderer wait inside scoped times; not human play"}
	print("HOTPATH-PROFILE: "+JSON.stringify(report))
	game.audio.shutdown();await create_timer(1).timeout;game.queue_free();await process_frame
	print("PASS: hotpath_profile_v012 scoped profile captured");quit()
