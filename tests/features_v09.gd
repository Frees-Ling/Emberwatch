extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
var game
var checks:=0
var failures:=0
func _initialize():
 if not Guard.require_sandbox("features_v09"): return
 call_deferred("run")
func check(ok: bool,label: String):
 checks+=1
 if not ok: failures+=1;push_error(label)
func buttons(n: Node) -> Array:
 var result:=[]
 for c in n.get_children():
  if c is Button: result.append(c)
  result.append_array(buttons(c))
 return result
func run():
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.set_physics_process(false);game.archive.persist=false;game.achievements.persist=false;game.mark_briefings_seen()
 game.show_menu()
 var exit_button=buttons(game.ui.footer).filter(func(b):return b.text=="退出游戏")
 check(exit_button.size()==1,"exit always in fixed home footer")
 game.selected_mode=game.data.mode_index("interwoven");game.start_run("normal",90001);game.force_play_state()
 for hero in range(3):
  game.selected_character=hero
  for chapter in game.story.chapters:
   game.begin_chapter(chapter)
   for act in range(6):
    var lines: Array=game.selected_rest_lines(act)
    var who: String=str(game.data.characters[hero].name).split(" · ")[0]
    check(lines.all(func(line):return str(line.who)==who),"rest only selected hero "+chapter)
 game.selected_character=0
 for chapter in game.story.chapters:
  game.begin_chapter(chapter);game.force_play_state();game.player.invulnerable=9999
  game.director.act_index=5;game.campaign_world.setup_act(game);game.clear_combat_enemies()
  var b=game.spawn_enemy("boss",false,Vector2(900,450))
  check(b.finale and b.phase_hp.size()==3,"final boss assembled "+chapter)
  check(b.phase_hp[2]>b.phase_hp[1] and b.phase_hp[1]>b.phase_hp[0],"increasing phase pools")
  var size1: int=b.available_moves().size()
  b.take_damage(b.max_hp*100)
  check(not b.dead and b.pending_stage==2,"burst cannot skip stage2")
  var saved_hp: float=b.hp;b.take_damage(1000);check(b.hp==saved_hp,"pending stage protects health")
  b.tick(.01,game);check(b.stage==2 and b.transition_left>0,"stage2 transition")
  b.take_damage(1000);check(b.hp==saved_hp,"transition protects health")
  b.tick(b.transition_seconds,game)
  check(b.available_moves().size()>size1,"stage2 new attacks")
  check(b.phase_sprite!=null and b.phase_sprite.texture!=null,"stage2 actual new form image")
  b.take_damage(b.max_hp*100);b.tick(.01,game);b.tick(b.transition_seconds,game)
  check(b.stage==3 and not b.dead,"stage3 cannot be skipped")
  check(b.available_moves().size()>size1+1,"stage3 new attacks")
  b.attack={"kind":"spiral"};b.execute(game)
  var shots_before: int=game.combat.projectiles.size();b.attack_timer=999;b.tick(.01,game)
  check(game.combat.projectiles.size()>shots_before and b.barrage_waves==2,"spiral actually emits bounded wave")
  game.warden=b
  var snap: Dictionary=game.run_save.snapshot(game)
  check(snap.enemies[0].phase_hp==b.phase_hp and snap.enemies[0].stage==3,"phase pools captured in save")
  if chapter=="lan_1_gate":
   var old_hp: float=b.hp
   game.run_save.path="user://phase-test.save"
   check(game.run_save.save(game,true),"actual phase save write")
   check(game.run_save.restore(game),"actual phase save restore")
   b=game.warden
   check(is_instance_valid(b) and b.stage==3 and is_equal_approx(b.hp,old_hp) and b.finale,"restored final phase same health")
  b.take_damage(b.max_hp*100);check(b.dead,"only final pool death")
  game.clear_combat_enemies();game.combat.projectiles.clear()
 game.begin_chapter("lan_1_gate");game.force_play_state();game.expedition.progress=game.expedition.needed
 var normal=game.spawn_enemy("brute",false,Vector2(300,300));var hp: float=normal.hp
 game.campaign_balance.data.common_enemy_hp_multiplier=3.5
 var previous=game.spawn_enemy("brute",false,Vector2(900,300));check(is_equal_approx(hp,previous.hp*2.5),"common HP relative to v081 x2.5")
 game.player.hp=game.player.max_hp;game.player.armor=3
 for entry in game.data.rests.risk_entries:
  check(game.rests.can_afford(game,entry),"risk affordable")
  var before_hp: float=game.player.hp;var armor: float=game.player.armor
  game.rests.apply(game,entry,game.data.rests)
  check(game.player.hp<before_hp or game.player.armor<armor,"risk charges actual cost")
 game.player.hp=1;game.player.armor=0
 check(game.data.rests.risk_entries.all(func(e):return not game.rests.can_afford(game,e)),"risk not lethal when unaffordable")
 game.audio.play_music("depth_battle");var music1: String=game.audio.current_asset
 game.audio.rotation_left=.01;game.audio._process(.1)
 check(game.audio.current_asset!=music1 and game.audio.current_track=="depth_battle","actual playlist rotates preserving context")
 var music2: String=game.audio.current_asset;game.audio.play_music("depth_battle")
 check(game.audio.current_asset==music2,"per-frame context does not reset track")
 var sources: Array=JSON.parse_string(FileAccess.get_file_as_string("res://assets/audio/v0.9/sources.json"))
 check(sources.size()==7,"seven additional tracks")
 for item in sources: check(game.audio.tracks.has("cc0_"+str(item.id)),"music imported "+str(item.id))
 game.audio.shutdown();await create_timer(1.0).timeout;game.quit_flow();game.queue_free();await process_frame
 print("PASS: features_v09 ",checks," checks, failures ",failures);quit(1 if failures else 0)
