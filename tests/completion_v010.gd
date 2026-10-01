extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
const Budget=preload("res://scripts/systems/runtime_budget.gd")
const Boss=preload("res://scripts/actors/enemies/chapter_boss.gd")
var game
var checks:=0
var failures:=0
func _initialize() -> void:
	if not Guard.require_sandbox("completion_v010"): return
	call_deferred("run")
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures+=1;push_error(label)
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.mark_briefings_seen();game.selected_mode=game.data.mode_index("interwoven");game.start_run("nightmare",10020);game.force_play_state()
	game.player.invulnerable=10000
	await process_frame
	check(game.battlefield_clip.clip_contents and game.actors.global_position==Vector2.ZERO,"world clipping preserves actor coordinate origin")
	for key in game.campaign_balance.baselines.acts:
		var row: Dictionary=game.campaign_balance.baselines.acts[key]
		check(row.count>0 and row.spawn_interval>0 and row.elite_rate>=0 and row.elite_rate<=.12,"fixed population/rate "+key)
		check(row.boss_parameters.profile.moves.size()>0 and row.boss_parameters.phase_hp.size()==3,"boss actual profile "+key)
	var objective: Dictionary={"enemy_hp":1.0,"enemy_damage":1.0,"pool":["crawler"],"acts":[{"enemy_hp":1.0,"enemy_damage":1.0,"spawn_interval":1.0,"pool":["crawler"]}]}
	var changes: Array=[];game.story._merge_objective(objective,{"enemy_hp":1.5,"enemy_damage":1.2,"spawn_interval":.8,"pool_add":["caster"]},changes)
	check(is_equal_approx(objective.acts[0].enemy_hp,1.5) and is_equal_approx(objective.acts[0].enemy_damage,1.2) and is_equal_approx(objective.acts[0].spawn_interval,.8) and "caster" in objective.acts[0].pool,"story choice modifiers survive compiled baseline")
	check(game.director.current().cap==game.campaign_balance.act_baseline(game.story.current,0).count,"actual first act consumes compiled population")
	for id in ["gate","tower","list","oath","ash","loom","heart"]:
		game.clear_combat_enemies();game.expedition.mode="";game.campaign_world.entry["boss"]=id;game.campaign_world.act_index=5
		var boss: Node=game.spawn_enemy("boss",false,Vector2(620,400));boss.finale=false;boss.hp=boss.max_hp;boss.stage=1;boss.pattern=2;boss.attack_timer=0
		boss.tick(.01,game)
		check(boss.phase=="windup" and not boss.combo_queue.is_empty(),"actual combo windup "+id)
		check(boss.windup>=1 and boss.warning_radius>0,"each combo has real warning "+id)
		var planned: int=boss.combo_queue.size()+1
		var started_pattern: int=boss.pattern
		for i in range(500):
			boss.tick(.03,game)
			if boss.pattern>=started_pattern+planned: break
		check(boss.pattern>=started_pattern+planned and boss.combo_queue.is_empty(),"actual combo steps execute "+id)
		check(boss.attack_timer>=2.9,"combo ends with safe recovery window "+id)
		boss.pattern=2;boss.select_attack();boss.enter_stage(game,3)
		check(boss.combo_queue.is_empty() and boss.combo_name=="" and boss.barrage_waves==0,"transition cancels all old attacks "+id)
	game.clear_combat_enemies();game.campaign_world.setup_act(game)
	game.player.position=Vector2(200,200)
	check(game.campaign_world.toggle_gate(game),"close gate actual action")
	check(game.campaign_world.walls.has(game.campaign_world.gate) and not game.campaign_world.navigation.walkable(game.campaign_world.gate.get_center(),10),"closed gate changes actual collision grid")
	check(game.campaign_world.toggle_gate(game) and not game.campaign_world.walls.has(game.campaign_world.gate),"gate reopens actual route")
	game.player.position=game.campaign_world.gate.get_center()
	check(not game.campaign_world.toggle_gate(game),"gate closure cannot trap player")
	game.expedition.setup(1);game.expedition.hurt_escort(game,10)
	check(is_equal_approx(game.expedition.escort_hp,108),"nightmare actual cart injury x1.2")
	game.expedition.hurt_escort(game,10);check(game.expedition.escort_hp==108,"cart independent damage cooldown")
	game.player.position=game.expedition.center;game.inventory.supplies.heal=2
	check(game.expedition.interact(game) and game.expedition.escort_hp==120 and game.inventory.supplies.heal==1,"right-interact actual repair consumes medicine")
	# 走真实按钮回调，防止循环闭包把三个输入框都绑定到灰币。
	game.open_debug_overlay()
	for spec in [["等级（1～100）",27],["经验增量",123],["灰币增量",456]]:
		var row: Dictionary=game.ui.debug_layer.rows.filter(func(r):return r.title==spec[0])[0]
		var line: HBoxContainer=row.node.get_child(0)
		for node in line.get_children():
			if node is SpinBox: node.value=spec[1]
		var before: int=game.inventory.gold
		for node in line.get_children():
			if node is Button and node.text=="应用":node.pressed.emit()
		if spec[0].begins_with("等级"):check(game.player.level==27,"actual level SpinBox callback")
		elif spec[0].begins_with("经验"):check(game.player.xp==123,"actual xp SpinBox callback")
		else:check(game.inventory.gold==before+456,"actual gold SpinBox callback")
	game.developer_tools.execute("set_flag:probe_flag:true");check(game.story.flags.probe_flag,"custom story flag true")
	game.developer_tools.execute("set_flag:probe_flag:false");check(not game.story.flags.probe_flag,"custom story flag false")
	game.developer_tools.execute("full");check(preload("res://scripts/systems/backpack_system.gd").entries(game).size()==8,"fill actual eight cargo cells")
	game.cargo.counts["灰烬碎片"]=5;game.developer_tools.execute("empty")
	check(preload("res://scripts/systems/backpack_system.gd").entries(game).is_empty() and game.cargo.counts.is_empty(),"clear bag includes material stacks")
	game.developer_tools.execute("toggle:freeze");var elapsed: float=game.elapsed;game.simulate(.1)
	check(game.elapsed==elapsed,"freeze stops gameplay timers")
	game.developer_tools.execute("toggle:freeze")
	game.effects.clear();game.effects.reduced_motion=true;game.effects.burst(Vector2.ZERO,Color.WHITE,200)
	check(game.effects.particles.size()<=2,"low frame rate only reduces visual particles")
	game.effects.reduced_motion=false;game.effects.burst(Vector2.ZERO,Color.WHITE,10000)
	check(game.effects.particles.size()<=Budget.value("particles",320),"particle cap actual saturation")
	for i in range(1000): game.effects.ring(Vector2.ZERO,10,Color.WHITE);game.effects.text(Vector2.ZERO,"test",Color.WHITE)
	check(game.effects.rings.size()<=Budget.value("rings",32) and game.effects.labels.size()<=Budget.value("labels",60),"ring and labels actual caps")
	game.ui.refresh();check(game.ui.hud.rule_controls.size()==5,"rule hover overlays bounded")
	game.debug.exit_session();game.audio.shutdown();await create_timer(1).timeout;game.quit_flow();game.queue_free();await process_frame
	print("PASS: completion_v010 %d checks, failures %d"%[checks,failures]);quit(0 if failures==0 else 1)
