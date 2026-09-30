extends SceneTree
const Isolate = preload("res://tests/isolate_guard.gd")
var game
func _initialize() -> void:
	if not Isolate.require_sandbox("campaign_v08_shots"): return
	call_deferred("run")
	create_timer(90).timeout.connect(func():push_error("FAIL: screenshot timeout");quit(1))
func shot(name: String) -> void:
	game.ui.refresh();game.view.queue_redraw();game.depth_view.queue_redraw()
	await process_frame;await process_frame;RenderingServer.force_draw(false)
	var image:=root.get_texture().get_image()
	image.save_png("res://docs/"+name+".png")
	print("SHOT: %s window=%s viewport=%s"%[name,str(root.size),str(image.get_size())])
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.set_physics_process(false);game.archive.persist=false;game.achievements.persist=false;game.mark_briefings_seen()
	game.selected_mode=game.data.mode_index("interwoven");game.start_run("story",7007)
	game.ui.skip_transition();game.ui.skip_dialogue();game.state="playing";game.ui.panel.hide()
	game.expedition.setup(3);game.weapons.acquire("third_frost");game.weapons.acquire("ember_path")
	for i in range(8):
		var e=game.spawn_enemy("sentinel" if i%3==0 else "crawler",false,Vector2(270+i*85,350+i%2*110))
		game.weapons.react.apply(e,"ice" if i%2==0 else "fire")
	await shot("interwoven-battle-v0.8.0")
	game.state="rest";game.EquipmentPage.open(game,"rest");await shot("interwoven-backpack-v0.8.0")
	root.size=Vector2i(1280,720);await shot("interwoven-backpack-720-v0.8.0")
	game.EquipmentPage.close(game);game.ui.panel.hide();game.state="playing"
	root.size=Vector2i(1920,1080);await shot("interwoven-battle-1080-v0.8.0")
	game.EquipmentPage.close(game);game.ui.panel.hide();game.state="playing"
	root.size=Vector2i(1920,1080)
	game.campaign_world.act_index=5
	game.spawn_boss()
	await shot("campaign-boss-v0.8.0")
	game.audio.shutdown();await create_timer(1.0).timeout
	game.quit_flow();game.queue_free();await process_frame
	print("PASS: campaign v08 screenshots 5");quit()
