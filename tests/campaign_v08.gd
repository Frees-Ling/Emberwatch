extends SceneTree
const Isolate=preload("res://tests/isolate_guard.gd")
const Backpack=preload("res://scripts/systems/backpack_system.gd")
const Save=preload("res://scripts/systems/run_save.gd")
const Paths=preload("res://scripts/systems/path_network.gd")
const Boss=preload("res://scripts/actors/enemies/chapter_boss.gd")
var game
var checks:=0
var failures:=0
func _initialize() -> void:
	if not Isolate.require_sandbox("campaign_v08"): return
	call_deferred("run")
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok: failures+=1;push_error("FAIL: "+label)
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game)
	await process_frame
	game.set_physics_process(false);game.archive.persist=false;game.mark_briefings_seen()
	game.selected_mode=game.data.mode_index("interwoven");game.start_run("normal",81001);game.force_play_state()
	check(game.campaign_world.active,"navigation connected")
	check(game.campaign_balance.hp_floor("crawler",6,5,1)==0,"swarm retains burst clear, not all HP walls")
	check(game.campaign_balance.hp_floor("summoner",6,5,1)>2000,"late support survives projected burst")
	check(game.campaign_balance.hp_floor("boss",6,5,1)>20000,"late boss has fixed multi-phase damage budget")
	var fixed_floor: float=game.campaign_balance.hp_floor("boss",6,5,1)
	game.player.damage=999
	check(game.campaign_balance.hp_floor("boss",6,5,1)==fixed_floor,"difficulty does not rubber-band to current player damage")
	game.items.grant("rain_bell");game.items.cooldowns[game.items.slots[0]]=9
	game.start_run("normal",81001);game.force_play_state()
	check(game.items.cooldown_left(game.items.slots[0])==0,"new run resets active cooldowns")
	check(game.items.count_owned()==game.items.catalog.filter(func(e):return e.get("start_owned",false)).size(),"new run clears acquired items")
	game.state="equipment";game.equipment_return="shop";game.shop_return_state="rest"
	check(Save.resume_state(game)=="rest","nested equipment/shop saves rest origin")
	game.state="playing"
	var identities: Array=[]
	for index in range(6):
		game.campaign_world.act_index=index;identities.append(game.campaign_world.boss_id())
	check(identities.size()==6 and identities.all(func(id):return identities.count(id)==1),"six act bosses have distinct identities")
	var paths:=Paths.new();paths.setup(game.ARENA,[],[Rect2(600,250,30,280)])
	var start:=Vector2(550,400);var result:=paths.resolve(start,Vector2(700,400),16)
	check(result.x<584,"dash cannot tunnel thin wall")
	check(not paths.visible(start,Vector2(700,400)),"wall blocks direct path")
	var target:=Vector2(710,400)
	var actor:=start
	for step in range(600):
		paths.frame_budget=6
		var point:=paths.waypoint(1,actor,target)
		actor=paths.resolve(actor,actor.move_toward(point,8),16)
	check(actor.distance_to(target)<65,"Astar goes around barrier")
	game.inventory.supplies.heal=2;game.inventory.reserve.heal=0;game.inventory.stock("heal",5)
	check(game.inventory.supplies.heal==3 and game.inventory.reserve.heal==4,"supply total conserved")
	game.inventory.supplies.heal=0;game.inventory.restock()
	check(game.inventory.supplies.heal==3 and game.inventory.reserve.heal==1,"reserve refill conserved")
	game.inventory.reserve.heal=12
	var before_gold: int=game.inventory.gold
	check(game.inventory.stock("heal",4)==4 and game.inventory.gold==before_gold+8,"full reserve rewards convert visibly rather than disappear")
	check(game.cargo.award(game,"灰烬碎片",3),"material awarded")
	check(game.cargo.craft(game,"rest") and game.cargo.counts.get("灰烬碎片",0)==0,"camp crafting consumes material once")
	check(not Backpack.move(game,{"kind":"weapon","id":"wind"},"weapon",0,"playing"),"battle equipment readonly")
	check(Backpack.move(game,{"kind":"weapon","id":game.weapons.pack[0]},"weapon",0,"rest"),"camp swap transfers ownership")
	game.weapons.acquire("third_frost");game.weapons.relic_pack.append("cold_blood")
	check(Backpack.move(game,{"kind":"relic","id":"cold_blood"},"relic",0,"rest"),"relic swap actual inventory")
	check("third_frost" in game.weapons.relic_pack and game.weapons.owns("cold_blood"),"no lost swapped relic")
	game.clear_combat_enemies()
	for id in game.campaign_world.bosses:
		game.campaign_world.entry.boss=id;game.campaign_world.act_index=5
		game.spawn_boss()
		check(game.warden is Boss and game.warden.identity==id,"chapter boss identity "+id)
		var boss=game.warden
		check(boss.animation!=null and boss.animation.sprite_frames.has_animation("death"),"boss atlas "+id)
		for attack in boss.moves:
			game.state="playing";boss.attack=attack.duplicate();boss.warning_position=Vector2(800,400);boss.warning_radius=attack.radius;boss.aim=Vector2.RIGHT
			boss.execute(game)
		check(game.combat.projectiles.size()<=240 and game.encounters.hazards.size()<=6,"bounded moves "+id)
		game.clear_combat_enemies();game.encounters.hazards.clear()
	game.campaign_world.entry=game.campaign_world.chapters.get(game.story.current,{}).duplicate(true)
	game.state="playing";game.elapsed=130;game.player.hp=57;game.kit.params["test_value"]=17.0
	var enemy=game.spawn_enemy("crawler",false,Vector2(220,240));enemy.hp=123;enemy.phase="approach"
	game.combat.add_projectile(Vector2(340,340),Vector2.RIGHT*100,11,true,2,false,{"target_id":enemy.get_instance_id()})
	game.combat.projectiles[-1].hit_ids=[enemy.get_instance_id()]
	game.weapons.react.states[enemy.get_instance_id()]={"wet":2.0}
	game.weapons.react.queued.append({"target":enemy.get_instance_id(),"p":enemy.position,"damage":7.0,"spread":false,"tag":""})
	var save:=Save.new("user://v08-test.save")
	check(save.save(game,true),"atomic checkpoint written: "+save.message)
	var expected_rng: int=game.rng.state
	game.player.hp=1;game.elapsed=1
	check(save.restore(game),"restore checkpoint: "+save.message)
	check(game.player.hp==57 and game.elapsed==130,"player and world restored")
	check(game.kit.params.get("test_value")==17.0,"upgrade kit parameters restored")
	check(game.rng.state==expected_rng,"random sequence restored")
	check(game.enemies.size()==1 and game.enemies[0].hp==123,"enemy snapshot restored")
	if not game.enemies.is_empty():
		var restored_id: int=game.enemies[0].get_instance_id()
		check(game.enemies[0].navigation_id==restored_id,"restored navigation uses new entity id")
		check(game.combat.projectiles[0].target_id==restored_id and game.combat.projectiles[0].hit_ids==[restored_id],"projectile ids remapped")
		check(game.weapons.react.states.has(restored_id) and game.weapons.react.queued[0].target==restored_id,"reaction ids remapped")
	game.force_play_state();check(save.save(game,true),"second save retains backup")
	var broken:=FileAccess.open(save.path,FileAccess.WRITE);broken.store_string("bad data");broken.close()
	check(save.restore(game),"corrupt primary restores backup")
	var profile:=Save.new("user://debug-must-not-write.save")
	game.debug.session_active=true
	check(not profile.save(game,true) and not FileAccess.file_exists(profile.path),"debug rejected")
	game.debug.session_active=false
	game.ui.cancel_transient();game.queue_free();await process_frame
	print("PASS: %d campaign_v08 checks, failures %d"%[checks,failures] if failures==0 else "FAIL: campaign_v08 %d"%failures)
	call_deferred("complete",0 if failures==0 else 1)
func complete(code: int) -> void:
	await create_timer(1.0).timeout
	quit(code)
