extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
const Layout=preload("res://scripts/ui/world_marker_layout.gd")
const Nav=preload("res://scripts/systems/path_network.gd")
var game
var checks:=0
var failures:=0
func _initialize() -> void:
	if not Guard.require_sandbox("features_v012"): return
	call_deferred("run")
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures+=1;push_error(label)
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.mark_briefings_seen();game.selected_mode=game.data.mode_index("interwoven");game.start_run("nightmare",12012);game.force_play_state()
	var audio=game.audio
	for state in audio.director.definition.states:
		audio.set_music_state(state,"features_v012")
		await process_frame
		check(audio.director.state==state,"music semantic state "+state)
		if state!="Silent": check(audio.music.any(func(p):return p.playing and p.volume_db>-40),"audible gain for "+state)
	audio.set_music_state("Silent","explicit_story")
	for i in range(10): audio._process(.1)
	check(not audio.music.any(func(p):return p.playing),"explicit silence never force recovers")
	audio.set_music_state("Combat","resume")
	for i in range(40): audio.play_music(["depth_battle","depth_danger","depth_boss","depth_event"][i%4]);check(audio.music.any(func(p):return p.playing and p.volume_db>-40),"rapid crossfade retains audible gain")
	for p in audio.music: p.stop()
	audio._process(.3)
	check(audio.music[audio.active_music].playing and audio.recovery_count>0,"automatic stop watchdog recovery")
	audio.current_asset="deleted_test_track";audio.force_recovery()
	check(audio.current_asset==audio.director.fallback() and audio.music[audio.active_music].playing,"missing asset uses ambient fallback")
	audio.music[audio.active_music].volume_db=-80
	audio._process(.3)
	check(audio.music[audio.active_music].volume_db>-40,"playing-but-inaudible watchdog recovery")
	var count: int=audio.get_child_count();audio.setup();check(audio.get_child_count()==count and count==19,"setup idempotent fixed voice pool")
	game.player.hp=game.player.max_hp;game.ui.hud.invalidate();game.ui.refresh()
	var before: int=game.ui.hud.refresh_count
	for i in range(200): game.ui.refresh()
	check(game.ui.hud.refresh_count==before,"static HUD does not rebuild 200 frames")
	game.player.hp-=17;game.ui.refresh();check(game.ui.hud.hp_label.text.begins_with(str(ceili(game.player.hp))),"health change immediately updates model")
	check(game.ui.hud.refresh_count==before+1,"one model change yields one full refresh")
	# 冷却最后不足0.1秒仍不可用，归零那一帧必须立刻恢复亮度。
	game.player.skill_cd=.04;game.player.dash_cd=.04;game.ui.hud.invalidate();game.ui.refresh()
	check(game.ui.hud.hotbar.skill.remaining>0 and game.ui.hud.hotbar.dash.remaining>0 and game.ui.hud.hotbar.skill.icon.modulate!=Color.WHITE and game.ui.hud.hotbar.dash.icon.modulate!=Color.WHITE,"positive sub-tenth cooldown is not ready")
	game.player.skill_cd=0;game.player.dash_cd=0;game.ui.refresh()
	check(game.ui.hud.hotbar.skill.remaining==0 and game.ui.hud.hotbar.dash.remaining==0 and game.ui.hud.hotbar.skill.icon.modulate==Color.WHITE and game.ui.hud.hotbar.dash.icon.modulate==Color.WHITE,"zero cooldown immediately lights both slots")
	var item_id: String=game.items.slots[0]
	game.items.cooldowns[item_id]=.04;game.ui.refresh()
	check(game.ui.hud.hotbar.item_1.remaining>0 and game.ui.hud.hotbar.item_1.label.text=="0.1","positive item cooldown displays final tenth")
	game.items.cooldowns[item_id]=0;game.ui.refresh()
	check(game.ui.hud.hotbar.item_1.remaining==0 and game.ui.hud.hotbar.item_1.icon.modulate==Color.WHITE,"zero item cooldown immediately ready")
	# 真实释放的索引对象不能仅靠dead标记保护；换幕到下一次rebuild之间查询仍安全。
	var grid:=preload("res://scripts/systems/spatial_grid.gd").new()
	var stale: Node2D=load("res://scripts/actors/enemies/enemy_base.gd").new()
	stale.position=Vector2(400,400);grid.rebuild([stale]);stale.free()
	check(grid.query_circle(Vector2(400,400),100).is_empty(),"freed actor in prior grid cannot crash query")
	var nav:=Nav.new();nav.setup(game.ARENA,[],[Rect2(600,300,30,100)])
	check(not nav.visible(Vector2(550,350),Vector2(700,350),10),"exact rect LOS blocks crossing")
	check(nav.visible(Vector2(550,260),Vector2(700,260),10),"exact rect LOS preserves open path")
	check(Nav.intersects_rect(Vector2(600,0),Vector2(600,200),Rect2(590,100,20,20)),"parallel slab crossing")
	check(not Nav.intersects_rect(Vector2(500,0),Vector2(500,200),Rect2(590,100,20,20)),"parallel slab misses")
	check(nav.resolve(Vector2(550,350),Vector2(INF,0),16)==Vector2(550,350),"nonfinite movement bounded")
	var layout:=Layout.new();layout.begin(game)
	for i in range(20):
		var entry:=layout.place(Vector2(640,430),"danger","塌落",90)
		if not entry.is_empty():
			check(entry.icon.end.y+Layout.GAP<=entry.text_rect.position.y,"icon text vertical separation")
			check(layout.bounds.encloses(entry.bounds),"marker inside arena")
	for i in range(layout.accepted.size()):
		for j in range(i+1,layout.accepted.size()): check(not layout.accepted[i].bounds.intersects(layout.accepted[j].bounds),"overlapping hazards have separate labels")
	for entry in layout.accepted: check(not entry.bounds.intersects(Rect2(game.player.position+Vector2(-54,-68),Vector2(108,72))),"player head reserved")
	layout.first_seen.danger=Time.get_ticks_msec()-4000;layout.begin(game)
	var entry:=layout.place(Vector2(400,450),"danger","塌落",90)
	check(not entry.is_empty() and entry.label=="","first hint expires leaving icon")
	game.diagnostics.enabled=true
	for i in range(1000): game.diagnostics.note("unit",{"i":i})
	check(game.diagnostics.events.size()<=256,"flight event buffer bounded")
	for i in range(8): game.diagnostics.note("spawn")
	check(game.diagnostics.last_bulk_spawn_msec>0,"eight spawns within 500ms recorded as actual burst")
	game.diagnostics.note("transition")
	var snapshot: Dictionary=game.diagnostics.snapshot(game)
	for key in ["FPS","frame_ms","physics_engine_ms","enemies","projectiles","drops","vfx","audio_players","timers","tweens","navigation_frame","scene","chapter","act","task","memory_static_bytes","last_spawn_msec","last_bulk_spawn_msec","scene_file","last_transition_msec","events_60s","music"]: check(snapshot.has(key),"diagnostic field "+key)
	check(snapshot.audio_players==19,"actual voice count measured")
	check(game.weapons.react.definitions.size()==7,"reaction definitions indexed by incoming element")
	for rule in game.weapons.react.definitions.values(): check(not rule.is_empty(),"reaction table nonempty")
	game.debug.enter_session();game.developer_tools.execute("music_recover")
	var exported: String=game.developer_tools.execute("diagnostic_export")
	check(FileAccess.file_exists(exported),"developer diagnostic export actual file")
	game.audio.shutdown();await create_timer(1).timeout;game.queue_free();await process_frame
	print("PASS: features_v012 %d checks, failures %d"%[checks,failures]);quit(0 if failures==0 else 1)
