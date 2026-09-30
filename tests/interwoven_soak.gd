extends SceneTree
## 30分钟逻辑压力模拟：固定种子、无敌测试替身。不是30分钟真人试玩或难度验证。
const Isolate=preload("res://tests/isolate_guard.gd")
var game
var failures:=0
func _initialize() -> void:
	if not Isolate.require_sandbox("interwoven_soak"): return
	call_deferred("run")
	create_timer(240).timeout.connect(func():push_error("FAIL: soak timeout");quit(1))
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.archive.persist=false;game.achievements.persist=false;game.mark_briefings_seen()
	game.selected_mode=game.data.mode_index("interwoven");game.start_run("normal",9007)
	game.ui.skip_transition();game.ui.skip_dialogue();game.ui.panel.hide();game.state="playing"
	# 延长当前目标，连续运行系统；不把自动推进伪装成人类通关。
	game.director.mission=game.director.mission.duplicate(true)
	for act in game.director.mission.get("acts",[]): act.duration=999999;act.kills=999999
	game.weapons.acquire("bloodflame");game.weapons.acquire("fire_spread");game.weapons.acquire("ember_path")
	var simulated:=0.0
	var peak_enemies:=0
	for step in range(20000):
		if simulated>=1800: break
		if game.state=="upgrade":game.choose_upgrade(0)
		if game.state=="relic":game.resume()
		game.player.hp=game.player.max_hp;game.player.invulnerable=10
		game.player.position=Vector2(640+sin(step*.03)*240,430+cos(step*.023)*110)
		if step%100==0:
			while game.enemies.size()<40:
				var e=game.spawn_enemy("brute",false,Vector2(game.rng.randf_range(110,1170),game.rng.randf_range(200,660)))
				if e==null:break
				e.max_hp=3000;e.hp=3000
		if step%200==0:
			game.weapons.swap(game);game.weapons.on_dash(game)
			game.combat.add_projectile(game.player.position+Vector2(80,0),Vector2(-90,0),2,false)
		var before: float=game.elapsed
		game.simulate(.1);simulated+=game.elapsed-before
		peak_enemies=maxi(peak_enemies,game.enemies.size())
		if game.state not in ["playing","upgrade","relic"]:
			push_error("FAIL: unexpected soak state "+game.state);failures+=1;break
		if game.weapons.react.states.size()>128 or game.weapons.react.queued.size()>24 or game.weapons.fields.size()>12:
			push_error("FAIL: new systems exceeded hard bounds");failures+=1;break
		if step%100==0: await process_frame
	if simulated<1800:push_error("FAIL: soak did not reach 1800 logic seconds");failures+=1
	var report:={"seed":9007,"logic_seconds":simulated,"kills":game.kills,"peak_enemies":peak_enemies,"end_states":game.weapons.react.states.size(),"end_queue":game.weapons.react.queued.size(),"failures":failures,"evidence":"automated invulnerable stress, not human gameplay"}
	var file:=FileAccess.open("res://docs/interwoven-soak-v0.7.0.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"  "));file.close()
	print("PASS: interwoven soak "+JSON.stringify(report))
	game.audio.shutdown();await create_timer(.35).timeout;game.queue_free();await process_frame;quit(1 if failures else 0)
