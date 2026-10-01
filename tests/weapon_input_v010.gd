extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
var game
var checks:=0
var failures:=0
func _initialize() -> void:
	if not Guard.require_sandbox("weapon_input_v010"): return
	call_deferred("run")
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures+=1;push_error(label)
func press_v() -> void:
	var event:=InputEventKey.new()
	event.keycode=KEY_V;event.physical_keycode=KEY_V;event.pressed=true
	Input.parse_input_event(event)
	await process_frame
	event=InputEventKey.new();event.keycode=KEY_V;event.physical_keycode=KEY_V;event.pressed=false
	Input.parse_input_event(event)
	await process_frame
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.mark_briefings_seen()
	game.selected_mode=game.data.mode_index("interwoven")
	for character in ["lan","yin","suo"]:
		game.selected_character=["lan","yin","suo"].find(character);game.start_run("story",10018);game.force_play_state()
		check(game.player.character_id==character,"requested character really instantiated: "+character)
		game.campaign_world.current_rules.clear()
		check(game.depth_enabled and game.elapsed==0,"fresh interwoven run: "+character)
		var first: String=str(game.weapons.current().id)
		await press_v()
		check(str(game.weapons.current().id)!=first,"actual V input switches at zero seconds: "+character)
		var second: String=str(game.weapons.current().id)
		await press_v()
		check(str(game.weapons.current().id)==second,"repeat input respects cooldown: "+character)
		game.weapons.tick(.8,game);await press_v()
		check(str(game.weapons.current().id)==first,"switch back after cooldown: "+character)
		game.weapons.tick(.8,game);game.state="paused";await press_v()
		check(str(game.weapons.current().id)==first,"paused input cannot switch: "+character)
		game.force_play_state();game.campaign_world.current_rules.assign(["seal"])
		await press_v();check(str(game.weapons.current().id)==first,"seal blocks switching: "+character)
		game.campaign_world.current_rules.clear()
		check(game.charged_attack.begin(game),"charge starts before switch: "+character)
		game.charged_attack.tick(.8,game);await press_v()
		check(str(game.weapons.current().id)==second,"switch resumes after seal removed: "+character)
		check(not game.charged_attack.holding and not game.charged_attack.release(game),"switch immediately cancels old charge: "+character)
	game.audio.shutdown();await create_timer(1).timeout
	game.quit_flow();game.queue_free();await process_frame
	print("PASS: weapon_input_v010 %d checks, %d failures"%[checks,failures])
	quit(0 if failures==0 else 1)
