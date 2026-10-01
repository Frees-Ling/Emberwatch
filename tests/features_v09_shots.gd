extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
var game
func _initialize():
 if not Guard.require_sandbox("features_v09_shots"):return
 call_deferred("run")
 create_timer(90).timeout.connect(func():push_error("capture timeout");quit(1))
func shot(name: String):
 game.ui.refresh();game.view.queue_redraw();game.depth_ground.queue_redraw();game.depth_view.queue_redraw()
 await process_frame;await process_frame;RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://docs/"+name+"-v0.9.0.png")
func run():
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.set_physics_process(false);game.archive.persist=false;game.achievements.persist=false;game.mark_briefings_seen()
 game.show_menu();await shot("home")
 game.selected_mode=game.data.mode_index("interwoven");game.start_run("normal",9009);game.force_play_state()
 game.on_act_finished(1,"断墙缺口");await shot("rest")
 game.force_play_state();game.director.act_index=5;game.campaign_world.setup_act(game);game.clear_combat_enemies()
 game.spawn_boss();var boss=game.warden;boss.position=Vector2(780,420)
 game.expedition.events.assign([{"id":"rescue","p":Vector2(280,370)},{"id":"rift","p":Vector2(990,540)},{"id":"cache","p":Vector2(1030,300)}])
 for stage in range(1,4):
  boss.stage=stage;boss.hp=boss.remaining_after_stage()+boss.phase_hp[stage-1]*.75;boss.apply_form();await shot("boss-phase"+str(stage))
 game.show_map();await shot("map")
 game.audio.shutdown();await create_timer(1).timeout;game.quit_flow();game.queue_free();await process_frame
 print("PASS: features_v09 screenshots 6");quit()
