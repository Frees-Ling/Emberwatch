extends SceneTree
const Isolate=preload("res://tests/isolate_guard.gd")
var game
var failed:=false
func _initialize() -> void:
	if not Isolate.require_sandbox("campaign_perf_v08"): return
	call_deferred("run")
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.archive.persist=false;game.achievements.persist=false;game.mark_briefings_seen()
	game.selected_mode=game.data.mode_index("interwoven");game.start_run("nightmare",880080);game.force_play_state()
	game.director.spawn_timer=9999;game.director.event_index=999;game.director.elite_spawned=true;game.inventory.chest_spawned=true
	game.player.shot_timer=9999
	for i in range(80):
		var e=game.spawn_enemy("brute" if i%2==0 else "sentinel",false,Vector2(150+(i%10)*95,230+(i/10)*45))
		if e!=null: e.hp=99999;e.max_hp=99999
	for i in range(240): game.gems.append({"p":Vector2(60+(i%24)*48,150+(i/24)*52),"value":2,"phase":0.0})
	var samples: Array[float]=[]
	for i in range(200):
		game.player.invulnerable=9999
		var start:=Time.get_ticks_usec()
		game.simulate(1.0/60);game.ui.refresh();game.view.queue_redraw();game.depth_view.queue_redraw()
		RenderingServer.force_draw(false);await process_frame
		if i>=20: samples.append((Time.get_ticks_usec()-start)/1000.0)
		if game.state!="playing": failed=true
	samples.sort()
	var report:={"frames":samples.size(),"p50_ms":samples[samples.size()/2],"p95_ms":samples[int(samples.size()*.95)],"enemies":game.enemies.size(),"gems":game.gems.size(),"navigation_searches":game.campaign_world.navigation.searches,"evidence":"single-machine real render with simulation; not controlled benchmark or Windows evidence"}
	print("CAMPAIGN-PERF: "+JSON.stringify(report))
	if failed: push_error("FAIL: campaign perf left battle state")
	else: print("PASS: campaign real-render performance sample, no state/error failure; timings descriptive")
	game.audio.shutdown();await create_timer(1.0).timeout;game.queue_free();await process_frame;await create_timer(1.0).timeout
	quit(1 if failed else 0)
