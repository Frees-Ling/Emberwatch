extends SceneTree
const Backpack=preload("res://scripts/systems/backpack_system.gd")
const Isolate = preload("res://tests/isolate_guard.gd")
const Equipment = preload("res://scripts/ui/equipment_page.gd")
var game
var checks := 0
var failures := 0
func _initialize() -> void:
	if not Isolate.require_sandbox("interwoven"): return
	call_deferred("run")
	create_timer(180).timeout.connect(func(): push_error("FAIL: interwoven timeout"); quit(1))
func check(value: bool, label: String) -> void:
	checks+=1
	if not value: failures+=1; push_error("FAIL: "+label)
func ready_game() -> void:
	game.ui.skip_transition(); game.ui.skip_dialogue(); game.state="playing"; game.ui.panel.hide()
func target() -> Node2D:
	var e: Node2D=game.spawn_enemy("brute",false,game.player.position+Vector2(70,0))
	e.max_hp=10000; e.hp=10000
	game.grid.rebuild(game.enemies)
	return e
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	await process_frame
	game.set_physics_process(false); game.archive.persist=false; game.achievements.persist=false
	game.mark_briefings_seen(); game.selected_mode=game.data.mode_index("interwoven");game.start_run("story",7007);ready_game()
	check(game.depth_enabled and game.director.is_chronicle(),"new mode routes through chronicle")
	check(game.data.builds.weapons.size()==4 and game.data.builds.relics.size()==12 and game.items.catalog.size()==6,"content catalog sizes")
	for id in ["frost","ember","thunder","wind"]:
		game.clear_combat_enemies();game.weapons.slots[0]=id;game.weapons.active=0
		var e:=target(); var hp: float=e.hp
		game.combat.fire(game);game.combat.tick(.25,game)
		check(e.hp<hp,"actual attack hits: "+id)
		check(game.weapons.interval(game)>0,"weapon interval: "+id)
	game.weapons.setup(game.data.builds,"lan")
	check(not game.weapons.equip("wind",0,"playing"),"combat equip blocked")
	check(game.weapons.equip("wind",0,"rest"),"safe equip transfers owned weapon")
	check("frost" in game.weapons.pack and "wind" not in game.weapons.pack,"equipment ownership conserved")
	check(game.weapons.swap(game),"instant switch")
	check(not game.weapons.swap(game),"switch cooldown enforced")
	game.weapons.tick(.8,game);check(game.weapons.swap(game),"switch cooldown advances")
	var pairs := [["ice","heavy","碎裂"],["fire","wind","扩散"],["wet","shock","连锁"],["black","ash","逆燃"],["bleed","fire","血焰"]]
	for pair in pairs:
		game.clear_combat_enemies();game.weapons.react.clear(); var e:=target()
		game.weapons.react.apply(e,pair[0]);game.weapons.react.hit(game,e,pair[1],30)
		check(int(game.weapons.react.reactions.get(pair[2],0))>0,"reaction trigger: "+pair[2])
		if pair[2]=="逆燃":check(not game.weapons.react.has(e,"black") and not game.weapons.react.has(e,"ash"),"inverse burn consumes curse ingredients")
		var before: float=e.hp;game.weapons.react.tick(.01,game)
		check(e.hp<before and game.weapons.react.queued.is_empty(),"reaction settles without recursion: "+pair[2])
	for entry in game.data.builds.relics:
		game.weapons.setup(game.data.builds,"lan")
		check(game.weapons.acquire(entry.id),"behavior relic acquisition "+entry.id)
		check(not game.weapons.acquire(entry.id),"duplicate relic blocked "+entry.id)
	# 行为证据：不以“可获得”代替“改变战斗”。
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("third_frost")
	game.clear_combat_enemies();var probe:=target();game.weapons.hits=2
	game.weapons.fire(game);check(game.weapons.react.has(probe,"frozen"),"third attack actually freezes")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("shatter_chain")
	game.weapons.react.apply(probe,"ice");game.weapons.react.hit(game,probe,"heavy",20)
	check(game.weapons.react.queued.back().spread==2,"shatter relic adds actual spread targets")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("fire_spread")
	game.weapons.react.apply(probe,"fire");game.weapons.react.hit(game,probe,"wind",20)
	check(game.weapons.react.queued.back().spread==4,"fire relic extends spread")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("storm_link")
	game.weapons.react.apply(probe,"wet");game.weapons.react.hit(game,probe,"shock",20)
	check(game.weapons.react.queued.back().spread==4,"storm relic extends chain")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("ember_path");probe.position=game.player.position+Vector2(20,0);game.weapons.on_dash(game)
	check(game.weapons.fields.size()==3,"dash makes three persistent fire trail segments")
	game.weapons.tick(.01,game);check(game.weapons.react.has(probe,"fire"),"trail applies actual fire to pursuing enemy")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("rain_oath");game.weapons.swap(game)
	check(game.weapons.react.has(probe,"wet"),"swap rain wets nearby enemies")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("bloodflame");game.weapons.hit(game,probe,"fire",20)
	check(game.weapons.react.reactions.has("血焰"),"bloodflame supplies reaction ingredient")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("black_contract");game.weapons.hit(game,probe,"ash",20)
	check(game.weapons.react.reactions.has("逆燃"),"black contract supplies reaction ingredient")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("perfect_echo")
	game.combat.add_projectile(game.player.position+Vector2(20,0),Vector2.ZERO,1,false);game.weapons.on_dash(game)
	check(game.weapons.empowered,"near miss empowers actual counterattack")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("storm_charge");game.weapons.hits=2
	game.weapons.fire(game);check(game.weapons.react.has(probe,"shock"),"third attack adds actual shock")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("cold_blood");game.player.hp=game.player.max_hp*.2
	var before_low: float=probe.hp;game.weapons.fire(game)
	check(is_equal_approx(before_low-probe.hp,game.player.damage*2.2*1.4),"low blood modifies damage at actual hit")
	game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("last_ember")
	game.clear_combat_enemies();game.kit.value=40;game.kit.since_gain=20
	game.simulate(.2);check(game.kit.value>=40,"low blood prevents actual resource decay")
	game.player.hp=game.player.max_hp;probe=target()
	game.weapons.setup(game.data.builds,"lan")
	for id in ["ember_path","fire_spread","bloodflame"]:game.weapons.acquire(id)
	game.weapons.react.apply(probe,"fire");game.weapons.hit(game,probe,"fire",20)
	check(game.weapons.react.reactions.has("扩散"),"three-fire route changes repeated fire into spread")
	game.weapons.setup(game.data.builds,"lan")
	for id in ["storm_link","rain_oath","storm_charge"]:game.weapons.acquire(id)
	game.weapons.hit(game,probe,"shock",20)
	check(game.weapons.react.reactions.has("连锁"),"three-storm route creates actual lightning chain")
	game.weapons.setup(game.data.builds,"lan")
	for id in ["third_frost","shatter_chain","cold_blood","rain_oath"]:check(game.weapons.acquire(id),"four relic slots")
	check(not game.weapons.acquire("last_ember"),"relic capacity")
	var e:=target();game.weapons.hit(game,e,"ice",30);check(game.weapons.react.has(e,"frozen"),"ice three-piece changes hit behavior")
	for act in range(1,5):
		game.expedition.setup(act);check(not game.expedition.complete(),"objective gated "+str(act))
		game.player.position=game.expedition.center
		game.expedition.tick(game.expedition.needed+.1,game)
		if act==3:
			for step in range(320):
				game.player.position=game.expedition.center;game.expedition.tick(.1,game)
		check(game.expedition.complete(),"mechanism objective completed "+str(act))
	game.expedition.setup(4);check(game.expedition.blocks_spawn(),"pure avoidance blocks regular spawn")
	check(game.spawn_enemy("crawler")==null,"avoidance rejects actual enemy")
	game.expedition.setup(0);game.weapons.setup(game.data.builds,"lan")
	for id in ["rescue","rift","cache"]:
		game.expedition.events.assign([{"id":id,"p":game.player.position,"left":65.0}])
		check(game.expedition.interact(game),"event interact "+id)
		var clock: float=game.elapsed;game.simulate(.5)
		check(game.elapsed==clock,"choice freezes "+id)
		game.expedition.resolve(game,true)
		check(game.state=="playing" and game.expedition.waiting.is_empty(),"choice restores "+id)
	check(game.expedition.rescued and game.expedition.contract,"consequences carried")
	check(game.weapons.owns("black_contract"),"accepted contract grants actual relic")
	check(game.weapons.cargo.size()==2,"story/curse items actual inventory")
	check(game.supply_price()==9,"rescue changes merchant price")
	game.expedition.contract=true;game.expedition.rescued=false;check(game.supply_price()==12,"merchant baseline without rescue")
	game.expedition.rescued=true
	game.expedition.events.assign([{"id":"cache","p":game.player.position,"left":65.0}]);game.expedition.interact(game)
	game.overlay_return="expedition_choice";game.restore_overlay();check(game.state=="expedition_choice","event page survives help return")
	game.expedition.resolve(game,false)

	# Future gameplay regression: deterministic cache supplies preserve the key and never draw relic RNG.
	var saved_stocks: Dictionary = game.inventory.supplies.duplicate()
	var saved_reserve: Dictionary = game.inventory.reserve.duplicate()
	var saved_gold: int = game.inventory.gold
	var saved_cargo: Array = game.weapons.cargo.duplicate()
	var saved_counts: Dictionary = game.cargo.counts.duplicate()
	game.inventory.supplies.heal = 0
	game.inventory.supplies.barrier = game.inventory.carry_cap
	game.inventory.reserve.barrier = game.inventory.RESERVE_CAP
	if "灯库钥匙" not in game.weapons.cargo: game.weapons.cargo.append("灯库钥匙")
	game.cargo.counts["灯库钥匙"] = 1
	game.expedition.events.assign([{"id":"cache","p":game.player.position,"left":65.0}])
	check(game.expedition.interact(game), "second cache waiting")
	var old_page: Dictionary = game.expedition.waiting.duplicate()
	game.expedition.resolve_from_page(game, old_page, true, true)
	check(game.state == "expedition_choice" and game.inventory.supplies.heal == 0, "stale cache page cannot pay out")
	var wait_page: Dictionary = game.expedition.waiting
	var before_roll: int = game.rng.state
	game.expedition.resolve_from_page(game, wait_page, true, true)
	game.expedition.resolve_from_page(game, wait_page, true, true)
	check(game.state == "playing" and game.expedition.waiting.is_empty() and game.inventory.supplies.heal == 1, "cache supply payout occurs only once")
	check(game.inventory.gold == saved_gold + game.inventory.SALVAGE_GOLD and game.cargo.counts["灯库钥匙"] == 1 and game.rng.state == before_roll, "full supply salvages without opening key compartment or drawing relic RNG")
	game.inventory.supplies = saved_stocks
	game.inventory.reserve = saved_reserve
	game.inventory.gold = saved_gold
	game.weapons.cargo.assign(saved_cargo)
	game.cargo.counts = saved_counts

	Equipment.open(game,"playing");var at: float=game.elapsed;game.simulate(1)
	check(game.elapsed==at,"inventory freezes combat");Equipment.close(game);check(game.state=="playing","inventory restores")
	Equipment.open(game,"playing");game.overlay_return="equipment";game.restore_overlay();check(game.state=="equipment","inventory survives help return");Equipment.close(game)
	game.player.level=1;game.player.xp=game.player.xp_needed();game.level_up();check(game.state=="playing" and game.player.level==2,"minor upgrade does not interrupt")
	game.player.level=4;game.player.xp=game.player.xp_needed();game.level_up();check(game.state=="upgrade","major upgrade prompts")
	game.choose_upgrade(0);check(game.state=="playing","major choice restores")
	game.items.grant("rain_vial");game.items.grant("ember_seed")
	game.items.cooldowns.rain_vial=0;check(game.items.use(game,"rain_vial"),"rain item actual use")
	game.items.cooldowns.ember_seed=0;check(game.items.use(game,"ember_seed"),"ember item actual use")
	game.discovery.observe("crawler",true);game.discovery.flush(false);check(not FileAccess.file_exists("user://discovery.cfg"),"debug-disabled discovery does not save")
	game.discovery.flush(true);check(FileAccess.file_exists("user://discovery.cfg"),"discovery persists in sandbox")
	game.weapons.setup(game.data.builds,"lan")
	for id in ["third_frost","shatter_chain","cold_blood","rain_oath"]:game.weapons.acquire(id)
	while Backpack.entries(game).size()<8: game.weapons.cargo.append("容量探针"+str(game.weapons.cargo.size()))
	game.expedition.contract=false;game.expedition.events.assign([{"id":"rift","p":game.player.position,"left":65.0}]);game.expedition.interact(game)
	game.expedition.resolve(game,true)
	check(game.state=="expedition_choice" and not game.expedition.contract,"full relic slots cannot incur unrewarded curse")
	game.expedition.resolve(game,false);check(game.state=="playing","full-slot event still allows exit")
	game.expedition.contract=true
	game.clear_combat_enemies();var boss=game.spawn_enemy("boss",false,game.player.position+Vector2(250,0));boss.hp=boss.max_hp*.6;boss.tick(.1,game)
	check(boss.stage==2 and boss.depth_exposure>0,"boss phase and exposure")
	boss.attack=boss.moves[0].duplicate();boss.execute(game);check(not game.encounters.hazards.is_empty(),"contract changes actual boss attack")
	boss.hp=boss.max_hp*.2;boss.tick(.1,game);check(boss.stage==3,"boss reaches final phase")
	game.weapons.react.apply(boss,"frozen",.7)
	check(float(game.weapons.react.states[boss.get_instance_id()].frozen)<=.12,"boss resists permanent ice lock")
	game.expedition.contract=false;game.weapons.setup(game.data.builds,"lan");game.weapons.acquire("black_contract")
	var hazards_before: int=game.encounters.hazards.size();boss.execute(game)
	check(game.encounters.hazards.size()>hazards_before,"reward-acquired contract also changes boss attacks")
	game.state="paused";var timers: float=game.weapons.switch_cd;game.simulate(1);check(game.weapons.switch_cd==timers,"paused new systems frozen")
	game.state="playing";game.start_run("story",7007);ready_game();check(not game.expedition.contract and not game.expedition.rescued and game.weapons.cargo.is_empty(),"run reset removes consequences and cargo")
	print("PASS: interwoven %d checks, %d failures"%[checks,failures])
	game.audio.shutdown();await create_timer(.35).timeout
	game.quit_flow();game.queue_free();await process_frame;quit(1 if failures else 0)
