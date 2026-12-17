extends RefCounted
const Storage = preload("res://scripts/systems/player_storage.gd")
## 校验包只反序列化纯Variant，不允许Object。写临时文件→轮换备份→原子改名。
## SceneTree节点按数据重建；旧instance_id在恢复后统一映射，避免穿透重复命中和状态丢失。
const ChapterBoss=preload("res://scripts/actors/enemies/chapter_boss.gd")
const SCHEMA := 1
# 保留包格式；窗口字段只交给誓言钟按恢复上下文校验，不做通用反序列化赋值。
const OATH_WINDOW_FIELDS := ["phase", "timer", "break_progress", "break_needed", "last_target_hp", "channel_left", "stagger", "interval", "first_delay", "windup", "break_fraction", "oaths", "adds", "title"]
const MAX_BYTES := 8 * 1024 * 1024
const WORLD_FIELDS := ["kills","elapsed","choices","next_stage","gem_timer","chapter_missions","chapter_rewarded","shop_stock","shop_return_state","equipment_return","rest_offers","ally_order","ally_guard_kind","ally_guard_point","ally_guard_used","blackout","blackout_used","beacon_damaged","hazard_timer"]
const SYSTEMS := ["inventory","director","weapons","expedition","items","kit","recovery","metrics","map_theme","encounters","campaign_world","cargo"]
const OMIT := ["meta","chapters","order","position_cache","enemy_names","levels","catalog","relic_catalog","stages","curve","data","settings","banks","rng","regions","bosses","entry"]
var path := "user://run-v08.save"
var message := ""
var checkpoint_key:=""
func _init(target: String = "") -> void: path=Storage.path("run-v08.save") if target == "" else target
static func script_names(object: Object) -> Array[String]:
	var names: Array[String] = []
	var script: Script=object.get_script()
	while script:
		for entry in script.get_script_property_list():
			var name := str(entry.name)
			if name not in names and name!="script": names.append(name)
		script=script.get_base_script()
	return names
static func capture(object: Object, omit: Array = []) -> Dictionary:
	var result := {}
	for name in script_names(object):
		if name in omit: continue
		var value: Variant=object.get(name)
		if value is Object or value is Callable or value is Signal: continue
		if value is Array or value is Dictionary: result[name]=value.duplicate(true)
		else: result[name]=value
	if object is Node2D: result["position"]=object.position
	return result
static func apply(object: Object, values: Dictionary) -> void:
	var names := script_names(object)
	for name in values:
		if name in names and name not in OMIT and not object.get(name) is Object and not object.get(name) is Callable:
			object.set(name,values[name])
	if object is Node2D and values.get("position") is Vector2: object.position=values.position
static func resume_state(world: Node) -> String:
	var origin: String=world.state
	if origin=="equipment": origin=world.equipment_return
	if origin=="shop": origin=world.shop_return_state
	return "rest" if origin=="rest" else "playing"

func snapshot(world: Node) -> Dictionary:
	var result := {"schema":SCHEMA,"version":Storage.metadata().version,"release_data_generation":Storage.metadata().release_data_generation,"character":world.character_id(),"difficulty":world.director.difficulty,"chapter":world.story.current,"seed":world.metrics.seed_value,"rng_state":world.rng.state,"saved_state":resume_state(world),"world":{},"story":capture(world.story,OMIT),"systems":{},"player":capture(world.player),"enemies":[],"fields":{},"gems":world.gems.duplicate(true),"projectiles":world.combat.projectiles.duplicate(true)}
	for key in WORLD_FIELDS: result.world[key]=world.get(key)
	for key in SYSTEMS: result.systems[key]=capture(world.get(key),OMIT)
	result.systems["reactions"]=capture(world.weapons.react)
	result.systems["terrain"]=capture(world.map_theme.terrain,OMIT)
	for enemy in world.enemies:
		if not enemy.dead:
			var saved := capture(enemy);saved["old_id"]=enemy.get_instance_id();saved["warden"]=enemy==world.warden;saved["duel"]=enemy==world.duel_target
			result.enemies.append(saved)
	for key in ["ally","beacon","oath_bell","altar"]:
		var node: Variant=world.get(key)
		if is_instance_valid(node): result.fields[key]=capture(node)
	if is_instance_valid(world.lamp_chain):
		result.fields["lamps"]=[]
		for lamp in world.lamp_chain.nodes(): result.fields.lamps.append(capture(lamp))
	return result
func save(world: Node, isolated_test: bool = false) -> bool:
	var started:=Time.get_ticks_usec()
	var result:=save_impl(world,isolated_test)
	world.diagnostics.mark("save_io",started)
	world.diagnostics.note("save",{"success":result,"ms":(Time.get_ticks_usec()-started)/1000.0})
	return result
func save_impl(world: Node, isolated_test: bool = false) -> bool:
	if world.debug.session_active or (not world.archive.persist and not isolated_test):
		message="调试会话不写真实续局。";return false
	if not world.depth_enabled or world.player.dead or world.state not in ["playing","paused","rest","shop","equipment","build"]:
		message="只能在交织篇章的存活对局中保存。";return false
	var bytes := var_to_bytes(snapshot(world))
	if bytes.size()>MAX_BYTES: message="存档超出容量，原文件保留。";return false
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if file==null: message="无法写入续局。";return false
	file.store_buffer("EMBRSV08".to_ascii_buffer());file.store_32(bytes.size())
	file.store_buffer(digest(bytes).to_ascii_buffer());file.store_buffer(bytes);file.flush();file.close()
	if _read(path+".tmp",world).is_empty():
		message="新续局校验失败，原档和备份未更改。"
		return false
	var target:=ProjectSettings.globalize_path(path)
	# 只用已通过校验的主档轮换备份。损坏主档不能挤掉最后的有效备份。
	if not _read(path,world).is_empty():
		if DirAccess.rename_absolute(target,target+".bak")!=OK:
			message="无法轮换续局备份，未写入本次进度。"
			return false
	if DirAccess.rename_absolute(target+".tmp",target)!=OK:
		# 主档可能已移到 .bak，保持它在那里，让正常的续局回退读取它。
		message="无法替换主档，未写入本次进度；仍可读取可用的旧档。"
		return false
	message="已保存本局；敌人、冷却、构筑与选择一并保留。";return true
func _read(target: String, world: Node) -> Dictionary:
	if not FileAccess.file_exists(target): return {}
	var f:=FileAccess.open(target,FileAccess.READ)
	if f==null or f.get_length()>MAX_BYTES+1024: return {}
	if f.get_length()<76 or f.get_buffer(8).get_string_from_ascii()!="EMBRSV08": return {}
	var length:=f.get_32()
	if length>MAX_BYTES or length!=f.get_length()-76: return {}
	var checksum:=f.get_buffer(64).get_string_from_ascii()
	var bytes:=f.get_buffer(length)
	if bytes.size()!=length or digest(bytes)!=checksum: return {}
	var d: Variant=bytes_to_var(bytes)
	if not d is Dictionary or int(d.get("schema",0))!=SCHEMA: return {}
	# 即使外部手工放回旧备份，也不能绕过当前发布世代。
	if str(d.get("release_data_generation",""))!=str(Storage.metadata().release_data_generation): return {}
	for key in ["systems","world","player","story","fields"]:
		if not d.get(key) is Dictionary: return {}
	if not world.story.chapters.has(str(d.get("chapter",""))) or str(d.get("character","")) not in ["lan","yin","suo"]: return {}
	if str(d.get("difficulty","")) not in world.director.MODES or not d.get("enemies") is Array or d.enemies.size()>120: return {}
	for key in ["seed","rng_state"]:
		if not d.get(key) is int: return {}
	for key in ["gems","projectiles"]:
		if not d.get(key) is Array: return {}
	if d.gems.size()>256 or d.projectiles.size()>240: return {}
	for gem in d.gems:
		if not gem is Dictionary or not gem.get("p") is Vector2: return {}
	for shot in d.projectiles:
		if not shot is Dictionary: return {}
		for key in ["p","v"]:
			if not shot.get(key) is Vector2: return {}
		if not shot.get("hit_ids") is Array or not shot.get("target_id") is int: return {}
	for key in SYSTEMS:
		if not d.systems.get(key) is Dictionary: return {}
	for enemy in d.enemies:
		if not enemy is Dictionary or str(enemy.get("kind","")) not in world.data.enemies: return {}
		if not enemy.get("position") is Vector2 or not enemy.get("old_id") is int: return {}
		for key in ["elite","warden","duel"]:
			if not enemy.get(key) is bool: return {}
	if d.fields.has("lamps"):
		if not d.fields.lamps is Array or d.fields.lamps.size()>12: return {}
		for lamp in d.fields.lamps:
			if not lamp is Dictionary: return {}
	return d
func exists(world: Node) -> bool: return not _read(path,world).is_empty() or not _read(path+".bak",world).is_empty()
func restore(world: Node) -> bool:
	var started:=Time.get_ticks_usec()
	var result:=restore_impl(world)
	world.diagnostics.mark("restore_io",started)
	world.diagnostics.note("restore",{"success":result,"ms":(Time.get_ticks_usec()-started)/1000.0})
	return result
func restore_impl(world: Node) -> bool:
	if world.debug.session_active: message="请先退出调试沙盒，再恢复真实续局。";return false
	var d:=_read(path,world)
	var used_backup:=d.is_empty()
	if used_backup:
		d=_read(path+".bak",world)
	if d.is_empty(): message="没有可用续局；损坏文件未删除。";return false
	world.selected_mode=world.data.mode_index("interwoven")
	for i in range(world.data.characters.size()):
		if world.data.characters[i].id==d.character: world.selected_character=i
	var persistence: bool=world.archive.persist;world.archive.persist=false
	world.start_run(str(d.difficulty),int(d.seed));world.ui.cancel_transient()
	apply(world.story,d.story)
	for key in WORLD_FIELDS:
		if d.world.has(key): world.set(key,d.world[key])
	world.begin_chapter(str(d.chapter));world.ui.cancel_transient();world.clear_combat_enemies()
	for key in SYSTEMS:
		if d.systems.has(key): apply(world.get(key),d.systems[key])
	for key in WORLD_FIELDS:
		if d.world.has(key): world.set(key,d.world[key])
	world.campaign_world.entry=world.campaign_world.chapters.get(str(d.chapter),{})
	apply(world.player,d.player);apply(world.weapons.react,d.systems.get("reactions",{}));apply(world.map_theme.terrain,d.systems.get("terrain",{}))
	world.campaign_world.navigation.setup(world.ARENA,world.map_theme.terrain.obstacles,world.campaign_world.walls)
	var ids := {}
	var old_id_counts := {}
	var saved_duel_count := 0
	var restored_duel_id := 0
	# begin_chapter 的临时目标可能已 queue_free 但尚未析构；它不是存档里的决斗目标。
	world.duel_target = null
	for record in d.enemies:
		var old_id := int(record.old_id)
		old_id_counts[old_id] = int(old_id_counts.get(old_id, 0)) + 1
		if record.duel: saved_duel_count += 1
		var enemy: Node2D=world.spawn_enemy(str(record.kind),bool(record.elite),record.position)
		if enemy==null: continue
		apply(enemy,record)
		# 旧存档没有新生命池字段，保留原战斗规则，避免载入时突然多出血条。
		if enemy is ChapterBoss and not record.has("phase_hp"):
			enemy.finale=false;enemy.phase_hp.clear()
		enemy.navigation_id=enemy.get_instance_id();ids[int(record.old_id)]=enemy.get_instance_id()
		if record.warden: world.warden=enemy
		if record.duel:
			world.duel_target = enemy
			restored_duel_id = old_id
	var bell_record: Dictionary = {}
	for key in ["ally","beacon","oath_bell","altar"]:
		if not d.fields.has(key) or not is_instance_valid(world.get(key)): continue
		if key == "oath_bell":
			if not d.fields[key] is Dictionary: continue
			bell_record = d.fields[key]
			var safe_fields := bell_record.duplicate()
			for clock_key in OATH_WINDOW_FIELDS: safe_fields.erase(clock_key)
			apply(world.oath_bell, safe_fields)
		else:
			apply(world.get(key), d.fields[key])
	if d.fields.has("lamps") and is_instance_valid(world.lamp_chain):
		var lamps: Array=world.lamp_chain.nodes()
		for i in range(mini(lamps.size(),d.fields.lamps.size())): apply(lamps[i],d.fields.lamps[i])
	world.gems.assign(d.get("gems",[]));world.combat.projectiles.assign(d.get("projectiles",[]))
	for b in world.combat.projectiles:
		b.target_id=int(ids.get(int(b.target_id),0))
		var hits: Array=[]
		for old in b.hit_ids:
			if ids.has(int(old)): hits.append(ids[int(old)])
		b.hit_ids=hits
	for effect in world.items.actives:
		if effect.has("hit_ids"):
			var remapped: Array=[]
			for old in effect.hit_ids:
				if ids.has(int(old)): remapped.append(ids[int(old)])
			effect.hit_ids=remapped
	world.weapons.react.states=_remap(world.weapons.react.states,ids);world.kit.marks=_remap(world.kit.marks,ids)
	for event in world.weapons.react.queued:
		event.target=int(ids.get(int(event.target),0))
	if is_instance_valid(world.oath_bell):
		var active_duel: bool = world.director.is_chronicle() and world.director.phase == "active" and world.director.act_kind() == "duel" and not world.director.target_down
		var expected_target: Dictionary = world.chapter_mission.get("target", {})
		var live_target: bool = is_instance_valid(world.duel_target) and not world.duel_target.is_queued_for_deletion() and not world.duel_target.dead and world.duel_target in world.enemies
		var target_matches: bool = live_target and not expected_target.is_empty() and world.duel_target.kind == str(expected_target.get("kind", "brute"))
		var unique_saved_duel: bool = saved_duel_count == 1 and restored_duel_id > 0 and old_id_counts.get(restored_duel_id, 0) == 1
		var allow_window: bool = active_duel and target_matches and unique_saved_duel and d.get("saved_state", "playing") != "rest"
		world.oath_bell.restore_target(world.duel_target, bell_record, allow_window)
	world.rng.state=int(d.rng_state);world.archive.persist=persistence;world.grid.rebuild(world.enemies)
	world.state="playing";world.ui.panel.hide()
	# 旧档可缺少界面来源；没有明确休整标记时，以暂停确认恢复，绝不直接开战。
	if d.get("saved_state", "playing") == "rest":
		world.show_rest_panel(world.director.act_index, str(world.director.current_act().get("name", "")))
	else: world.open_pause_menu()
	message="主档不可用，已恢复上次备份，确认后继续。" if used_backup else "已恢复本局，确认后继续。"
	return true
static func _remap(values: Dictionary, ids: Dictionary) -> Dictionary:
	var result:={}
	for old in values:
		if ids.has(int(old)): result[ids[int(old)]]=values[old]
	return result
func checkpoint(world: Node,rest: bool=false) -> void:
	if not world.archive.persist or world.debug.session_active: return
	var key: String=world.story.current+":"+str(world.director.act_index)+(":rest" if rest else ":start")
	if key==checkpoint_key: return
	if save(world): checkpoint_key=key

func retire(world: Node) -> void:
	checkpoint_key=""
	if world.debug.session_active or not world.archive.persist: return
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))

static func digest(bytes: PackedByteArray) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256);context.update(bytes)
	return context.finish().hex_encode()
