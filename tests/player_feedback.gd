extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
const Slot=preload("res://scripts/ui/inventory_slot.gd")
var game
var count:=0
var failures:=0
func _initialize():
 if not Guard.require_sandbox("player_feedback"): return
 call_deferred("run")
func check(ok: bool,text: String):
 count+=1
 if not ok: failures+=1;push_error(text)
func buttons(node: Node) -> Array:
 var out:=[]
 for child in node.get_children():
  if child is Button:out.append(child)
  out.append_array(buttons(child))
 return out
func run():
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.set_physics_process(false);game.archive.persist=false;game.achievements.persist=false;game.mark_briefings_seen()
 check(game.mode_id()=="interwoven","default recommends complete chapter")
 game.show_mode_guide()
 var all:=buttons(game.ui.panel)
 for id in ["interwoven","hunt","campaign","endless","chronicle"]:
  var index: int=game.data.mode_index(id)
  check(str(game.data.modes[index].guide).contains("适合"),"mode guide "+id)
  game.select_mode(index);check(game.mode_id()==id,"mode choice preserved "+id)
 game.selected_mode=game.data.mode_index("interwoven");game.start_run("normal",81101);game.force_play_state()
 check(game.depth_ground.z_index<=game.actors.z_index and game.depth_ground.get_index()<game.actors.get_index(),"scene props below characters")
 check(game.depth_view.z_index>game.actors.z_index,"status and HUD stay visible")
 for kind in ["crawler","runner","brute","caster","archer","bomber","summoner","sentinel","boss"]:
  game.campaign_balance.data.common_enemy_hp_multiplier=1.0
  var a=game.spawn_enemy(kind,false,Vector2(350,300));var hp: float=a.max_hp
  game.campaign_balance.data.common_enemy_hp_multiplier=8.75
  var b=game.spawn_enemy(kind,false,Vector2(950,300))
  check(is_equal_approx(b.max_hp,hp*(1.0 if kind=="boss" else 8.75)),"actual HP factor "+kind)
  game.clear_combat_enemies()
 game.state="rest";game.EquipmentPage.open(game,"rest")
 var cells=buttons(game.ui.panel).filter(func(b):return b is Slot)
 check(cells.size()==16,"inventory has sixteen slots")
 check(buttons(game.ui.panel).all(func(b):return not b.text.begins_with("装备 ") and not b.text.contains("→ 主动槽") and not b.text.begins_with("卸下 ")),"no repetitive equip buttons")
 var id: String=game.weapons.pack[0]
 var target=cells.filter(func(b):return b.target=="weapon" and b.slot==0)[0]
 var source=cells.filter(func(b):return b.target=="pack" and b.payload.get("id","")==id)[0]
 var data={"kind":"weapon","id":id,"_drag_source":weakref(source)}
 check(not target._can_drop_data(Vector2.ZERO,{"kind":"weapon","id":id}),"naked drag payload rejected")
 check(target._can_drop_data(Vector2.ZERO,data),"actual slot accepts owned weapon")
 target._drop_data(Vector2.ZERO,data)
 check(game.weapons.slots[0]==id and game.state=="equipment","drop transfers and refreshes safely")
 var refreshed=buttons(game.ui.panel).filter(func(b):return b is Slot and b.target=="weapon" and b.slot==1)[0]
 check(not refreshed._can_drop_data(Vector2.ZERO,data),"drag from a replaced equipment grid is stale")
 game.EquipmentPage.close(game);check(game.state=="rest","return restores rest")
 game.state="playing";game.EquipmentPage.open(game,"playing")
 cells=buttons(game.ui.panel).filter(func(b):return b is Slot)
 check(not cells[0]._can_drop_data(Vector2.ZERO,{"kind":"weapon","id":game.weapons.pack[0]}),"battle drag blocked")
 game.audio.shutdown();await create_timer(1.0).timeout
 game.quit_flow();game.queue_free();await process_frame
 print("PASS: player feedback ",count," checks, failures ",failures);quit(1 if failures else 0)
