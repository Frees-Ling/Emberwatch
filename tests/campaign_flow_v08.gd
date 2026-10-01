extends SceneTree
const Isolate=preload("res://tests/isolate_guard.gd")
var game
var checks:=0
var failures:=0
func _initialize() -> void:
	if not Isolate.require_sandbox("campaign_flow_v08"): return
	call_deferred("run")
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok: failures+=1;push_error("FAIL: "+label+" ["+str(game.story.current)+", "+str(game.state)+", "+str(game.director.phase)+", act="+str(game.director.act_index)+"]")
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.archive.persist=false;game.achievements.persist=false;game.mark_briefings_seen()
	game.selected_mode=game.data.mode_index("interwoven");game.start_run("nightmare",880021)
	for chapter_id in game.story.chapters:
		game.begin_chapter(str(chapter_id));game.force_play_state()
		for pending in range(256):
			if game.state!="upgrade": break
			game.choose_upgrade(0)
		var identities: Array=[]
		for index in range(6):
			check(game.director.act_index==index,"correct act "+str(chapter_id)+":"+str(index))
			check(game.director.has_warden(),"each act requires boss "+str(chapter_id)+":"+str(index))
			game.expedition.progress=game.expedition.needed
			game.director.act_elapsed=99999;game.director.kills=99999;game.director.event_index=999;game.director.elite_spawned=true
			if game.director.act_kind()=="duel": game.director.mark_target_down()
			else: game.director.chronicle_tick()
			check(is_instance_valid(game.warden),"goal requests boss "+str(chapter_id)+":"+str(index))
			if not is_instance_valid(game.warden): break
			identities.append(game.warden.identity)
			var boss=game.warden
			if boss.finale:
				for phase_index in range(3):
					boss.take_damage(boss.hp+1)
					if not boss.dead: boss.tick(boss.transition_seconds,game)
			else: boss.take_damage(boss.hp+1)
			if index<5:
				check(game.state=="rest","boss death enters rest")
				game.show_shop();game.return_from_shop();check(game.state=="rest","merchant return preserves rest")
				game.choose_rest(-1);check(game.state=="playing" and not game.ui.panel.visible,"rest continue has no stuck overlay")
			else: check(game.state=="intermission","last boss reaches chapter choice")
		check(identities.size()==6 and identities.all(func(id):return identities.count(id)==1),"chapter six distinct bosses "+str(chapter_id))
	game.show_ending({});game.show_map();game.restore_overlay()
	check(game.state=="ending","ending ledger return remains ending")
	game.show_menu();check(game.state=="menu","ending can return title")
	game.audio.shutdown();await create_timer(1.0).timeout
	game.ui.cancel_transient();game.queue_free();await process_frame
	print("PASS: %d campaign_flow_v08 checks"%checks if failures==0 else "FAIL: campaign_flow_v08 %d"%failures)
	await create_timer(1.0).timeout;quit(0 if failures==0 else 1)
