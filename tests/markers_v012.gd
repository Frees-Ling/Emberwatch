extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
const Gem=preload("res://scripts/systems/experience_gems.gd")
const Budget=preload("res://scripts/systems/runtime_budget.gd")
var game
var failures:=0
var checks:=0
func _initialize() -> void:
	if not Guard.require_sandbox("markers_v012"): return
	call_deferred("run")
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures+=1;push_error(label)
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
	var viewport:=SubViewport.new();viewport.size=Vector2i(1280,800);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.size_2d_override=Vector2i(1280,800);viewport.size_2d_override_stretch=true;root.add_child(viewport)
	game=load("res://scenes/main.tscn").instantiate();viewport.add_child(game);await process_frame
	game.set_physics_process(false);game.mark_briefings_seen();game.selected_mode=game.data.mode_index("interwoven");game.start_run("nightmare",101014);game.force_play_state()
	game.director.spawn_timer=9999;game.director.elite_spawned=true;game.director.event_index=999;game.inventory.chest_spawned=true
	game.player.shot_timer=9999;game.player.magnet=0;game.player.position=Vector2(1190,700);game.expedition.mode="collapse";game.expedition.needed=99999;game.expedition.event_index=3
	game.expedition.warning.assign([{"p":Vector2(580,390),"radius":90.0,"left":9000.0},{"p":Vector2(610,420),"radius":90.0,"left":9000.0},{"p":Vector2(650,430),"radius":90.0,"left":9000.0}])
	for i in range(130):
		var enemy=game.spawn_enemy("brute" if i%2==0 else "sentinel",false,Vector2(150+(i%10)*95,230+(i/10)*30))
		if enemy: enemy.hp=999999;enemy.max_hp=999999
	for i in range(2500): Gem.deposit(game.gems,Vector2(70+(i%24)*46,160+(i%10)*50),2)
	check(game.gems.size()==Budget.value("gems",180),"overflow merged at configured gem cap")
	var reports: Array=[]
	for size in [Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]:
		# 游戏保持16:10，宽屏两侧留黑；4K屏幕游戏区域为3456×2160，避免macOS窗口尺寸限制。
		var game_area:=Vector2i(int(size.y*1.6),size.y)
		viewport.size=game_area;await process_frame;await process_frame
		var samples: Array[float]=[]
		for frame in range(120):
			game.player.invulnerable=9999;game.player.skill_cd=4.2;game.player.dash_cd=.8
			game.effects.burst(game.player.position,Color("e8b56b"),12)
			game.combat.add_projectile(Vector2(300,350),Vector2(120,0),1,true,0,false)
			var start:=Time.get_ticks_usec();game.simulate(1.0/60);game.ui.refresh();game.depth_view.queue_redraw();game.depth_ground.queue_redraw();game.view.queue_redraw();game.effects.queue_redraw()
			RenderingServer.force_draw(false);await process_frame
			if frame>=20:samples.append((Time.get_ticks_usec()-start)/1000.0)
		samples.sort()
		var image: Image=viewport.get_texture().get_image();image.save_png("res://docs/readability-%d-v0.12.0.png"%size.x)
		var accepted: Array=game.depth_ground.markers.accepted
		for i in range(accepted.size()):
			check(accepted[i].icon.end.y+8<=accepted[i].text_rect.position.y,"icon text gap remains at render scale")
			for j in range(i+1,accepted.size()): check(not accepted[i].bounds.intersects(accepted[j].bounds),"rendered markers never overlap")
		check(image.get_width()==game_area.x and image.get_height()==game_area.y,"actual requested resolution rendered "+str(size))
		check(game.state=="playing","pressure remains valid battle state")
		check(game.enemies.size()<=game.hard_enemy_cap() and game.combat.projectiles.size()<=Budget.value("projectiles",240),"actual enemies/projectiles bounded")
		check(game.effects.particles.size()<=Budget.value("particles",320) and game.gems.size()<=Budget.value("gems",180),"actual effects and gems bounded")
		check(samples[int(samples.size()*.95)]<50,"p95 frame below 50ms on this test machine "+str(size))
		reports.append({"screen_resolution":str(size),"rendered_game_area":str(game_area),"samples":samples.size(),"p50_ms":samples[samples.size()/2],"p95_ms":samples[int(samples.size()*.95)],"enemies":game.enemies.size(),"gems":game.gems.size(),"projectiles":game.combat.projectiles.size(),"particles":game.effects.particles.size(),"evidence":"Apple M4 real renderer; bounded stress; not human play or Windows benchmark"})
	# 检查新增诊断文字真实排版，而非只断言字典字段存在。
	game.open_debug_overlay()
	game.ui.debug_layer._process(.6)
	RenderingServer.force_draw(false);await process_frame;await process_frame
	viewport.get_texture().get_image().save_png("res://docs/debug-diagnostics-v0.12.0.png")
	var panel_rect: Rect2=game.ui.debug_layer.panel.get_global_rect()
	var status_rect: Rect2=game.ui.debug_layer.status_label.get_global_rect()
	check(Rect2(0,0,1280,800).encloses(panel_rect),"diagnostics panel stays inside logical viewport")
	check(panel_rect.encloses(status_rect),"actual multiline diagnostics stay inside panel")
	check(game.ui.debug_layer.status_label.text.contains("Timer") and game.ui.debug_layer.status_label.text.contains("音乐"),"real panel displays resource and music fields")
	game.leave_debug_overlay()
	print("READABILITY-PERF: "+JSON.stringify(reports))
	game.audio.shutdown();await create_timer(1).timeout;game.quit_flow();game.queue_free();await process_frame
	print("PASS: markers_v012 %d checks, failures %d"%[checks,failures]);quit(0 if failures==0 else 1)
