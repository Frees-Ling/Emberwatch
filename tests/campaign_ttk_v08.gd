extends SceneTree
const Isolate=preload("res://tests/isolate_guard.gd")
var game
var failures:=0
var checks:=0
func _initialize() -> void:
	if not Isolate.require_sandbox("campaign_ttk_v08"): return
	call_deferred("run")
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok: failures+=1;push_error("FAIL: "+label)
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.archive.persist=false;game.achievements.persist=false;game.mark_briefings_seen()
	game.selected_mode=game.data.mode_index("interwoven");game.start_run("normal",880103)
	var records: Array=[]
	for id in game.campaign_world.bosses:
		game.begin_chapter("lan_6_heart");game.force_play_state()
		for pending in range(256):
			if game.state!="upgrade": break
			game.choose_upgrade(0)
		game.clear_combat_enemies();game.director.spawn_timer=9999;game.director.act_elapsed=0;game.director.event_index=999;game.director.elite_spawned=true
		game.inventory.chest_spawned=true;game.expedition.mode="";game.expedition.events.clear();game.expedition.event_index=3
		game.player.damage=103;game.player.interval=.15;game.player.shots=5;game.player.crit_chance=0;game.player.pierce=4
		game.player.level=71;game.player.xp=0;game.player.invulnerable=9999
		game.player.position=Vector2(640,430);game.weapons.slots.assign(["wind","ember"]);game.weapons.active=0
		game.campaign_world.entry=game.campaign_world.entry.duplicate(true);game.campaign_world.entry.boss=id;game.campaign_world.act_index=5;game.director.act_index=5
		var boss=game.spawn_enemy("boss",false,Vector2(900,430))
		var hp: float=boss.hp;var phases: Array=[];var duration:=0.0
		for step in range(12000):
			if boss.dead: break
			game.aim_override=boss.position;game.player.invulnerable=9999
			if boss.stage not in phases: phases.append(boss.stage)
			game.simulate(1.0/60);duration+=1.0/60
			if game.state!="playing": break
		records.append({"identity":id,"hp":hp,"seconds":duration,"dead":boss.dead,"phases":phases,"evidence":"fixed high build; no skills, no crit; automated single target, not human balance"})
		check(boss.dead,"high build can finish "+id)
		check(duration>=45,"high-build boss retains meaningful multi-pattern time "+id)
		check(phases==[1,2,3],"actual combat visits all phases "+id)
	print("CAMPAIGN-TTK: "+JSON.stringify(records))
	print("PASS: %d campaign_ttk_v08 checks"%checks if failures==0 else "FAIL: campaign ttk")
	game.audio.shutdown();await create_timer(1.0).timeout;game.queue_free();await process_frame
	await create_timer(1.0).timeout;quit(0 if failures==0 else 1)
