extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
var game
func _initialize():
 if not Guard.require_sandbox("features_v010_shots"):return
 call_deferred("run")
 create_timer(90).timeout.connect(func():push_error("capture timeout");quit(1))
func shot(name: String):
 game.ui.refresh();game.vision.refresh(game);game.view.queue_redraw();game.depth_ground.queue_redraw();game.depth_view.queue_redraw()
 await process_frame;await process_frame;RenderingServer.force_draw(false)
 var image: Image=root.get_texture().get_image()
 image.save_png("res://docs/"+name+"-v0.10.0.png")
 return image
func run():
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.set_physics_process(false);game.archive.persist=false;game.achievements.persist=false;game.mark_briefings_seen()
 game.show_menu();await shot("home")
 game.selected_mode=game.data.mode_index("interwoven");game.selected_difficulty="nightmare";game.launch_run();await shot("quickstart")
 game.ui.briefing_layer.close();game.force_play_state();game.player.position=Vector2(990,530)
 var dark: Image=await shot("lamp-dark")
 game.items.grant("ward_flare");game.items.slots[0]="ward_flare";game.player.position=Vector2(260,350);game.items.use_slot(game,0);game.player.position=Vector2(990,530)
 var lit: Image=await shot("lamp-lit")
 var a: Color=dark.get_pixel(260,350);var b: Color=lit.get_pixel(260,350)
 if b.r+b.g+b.b<=a.r+a.g+a.b+.08:
  push_error("lamp did not brighten actual rendered darkness");quit(1);return
 game.items.slots[1]="ice_sword";game.items.cooldowns.ice_sword=7
 game.player.skill_cd=4.2;game.player.dash_cd=.8;await shot("cooldown")
 game.selected_mode=game.data.mode_index("interwoven");game.start_run("normal",9009);game.force_play_state()
 game.on_act_finished(1,"断墙缺口");await shot("rest")
 game.force_play_state();game.director.act_index=5;game.campaign_world.setup_act(game);game.clear_combat_enemies()
 game.spawn_boss();var boss=game.warden;boss.position=Vector2(780,420)
 game.expedition.events.assign([{"id":"rescue","p":Vector2(280,370)},{"id":"rift","p":Vector2(990,540)},{"id":"cache","p":Vector2(1030,300)}])
 for stage in range(1,4):
  boss.stage=stage;boss.hp=boss.remaining_after_stage()+boss.phase_hp[stage-1]*.75;boss.apply_form();await shot("boss-phase"+str(stage))
 game.show_map();await shot("map")
 game.force_play_state();game.open_debug_overlay();await shot("developer")
 game.audio.shutdown();await create_timer(1).timeout;game.quit_flow();game.queue_free();await process_frame
 print("PASS: features_v010 screenshots 11, actual lamp brightness verified");quit()
