extends RefCounted
## 有界内存飞行记录器。正常每0.5秒采样，不逐帧写盘；导出必须由开发者显式触发。
const Budget=preload("res://scripts/systems/runtime_budget.gd")
var events: Array[Dictionary]=[]
var samples: Array[Dictionary]=[]
var scopes: Dictionary={}
var last_spawn_msec:=0
var last_bulk_spawn_msec:=0
var spawn_window_msec:=0
var spawn_window_count:=0
var last_transition_msec:=0
var last_heartbeat_msec:=0
var physics_ms:=0.0
var tick_count:=0
var sample_left:=0.0
var last_snapshot: Dictionary={}
var enabled:=false
func note(kind: String, details: Dictionary={}) -> void:
	var now:=Time.get_ticks_msec()
	if kind=="spawn":
		last_spawn_msec=now
		if now-spawn_window_msec>500: spawn_window_msec=now;spawn_window_count=0
		spawn_window_count+=1
		if spawn_window_count>=8: last_bulk_spawn_msec=now
	if kind=="transition": last_transition_msec=now
	if not enabled: return
	events.append({"msec":now,"kind":kind,"details":details.duplicate()})
	trim_events(now)
func trim_events(now: int) -> void:
	while not events.is_empty() and (events.size()>Budget.value("diagnostic_events",256) or now-int(events[0].msec)>60000): events.pop_front()
func mark(scope: String, start_usec: int) -> void:
	if not enabled: return
	if not scopes.has(scope): scopes[scope]=[]
	var values: Array=scopes[scope]
	values.append((Time.get_ticks_usec()-start_usec)/1000.0)
	if values.size()>240: values.pop_front()
func finish(start_usec: int, world: Node) -> void:
	physics_ms=(Time.get_ticks_usec()-start_usec)/1000.0
	last_heartbeat_msec=Time.get_ticks_msec();tick_count+=1
	mark("simulation",start_usec)
	enabled=world.debug.session_active or OS.get_environment("EMBERWATCH_DIAGNOSTICS")=="1"
	sample_left-=world.get_physics_process_delta_time()
	if enabled and sample_left<=0:
		sample_left=.5;last_snapshot=snapshot(world)
		samples.append(last_snapshot.duplicate(true))
		if samples.size()>Budget.value("diagnostic_samples",120): samples.pop_front()
		if physics_ms>100: note("slow_frame",{"ms":physics_ms})
func snapshot(world: Node) -> Dictionary:
	var nodes: Array[Node]=[world];var timers:=0;var sources:=0;var playing:=0;var scanned:=0
	while not nodes.is_empty() and scanned<4096:
		var node: Node=nodes.pop_back();scanned+=1
		if node is Timer: timers+=1
		if node is AudioStreamPlayer:
			sources+=1
			if node.playing: playing+=1
		for child in node.get_children(): nodes.append(child)
	var now:=Time.get_ticks_msec();trim_events(now)
	var profile:={}
	for key in scopes:
		var values: Array=scopes[key].duplicate();values.sort()
		if not values.is_empty(): profile[key]={"samples":values.size(),"p50_ms":values[values.size()/2],"p95_ms":values[mini(values.size()-1,int(values.size()*.95))],"max_ms":values[-1]}
	return {"wall_msec":now,"FPS":Engine.get_frames_per_second(),"frame_ms":Performance.get_monitor(Performance.TIME_PROCESS)*1000,"physics_engine_ms":Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,"simulation_ms":physics_ms,"enemies":world.enemies.size(),"projectiles":world.combat.projectiles.size(),"drops":world.gems.size(),"vfx":world.effects.particles.size()+world.effects.rings.size()+world.effects.labels.size()+world.effects.death_echoes.size(),"audio_players":sources,"audio_playing":playing,"timers":timers,"tweens":world.get_tree().get_processed_tweens().size(),"navigation_frame":world.campaign_world.navigation.LIMIT-world.campaign_world.navigation.frame_budget,"navigation_total":world.campaign_world.navigation.searches,"navigation_cache":world.campaign_world.navigation.cache.size(),"memory_static_bytes":int(Performance.get_monitor(Performance.MEMORY_STATIC)),"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),"scene":world.state,"scene_file":world.scene_file_path,"chapter":world.story.current,"act":world.director.act_index+1,"task":world.expedition.mode if world.depth_enabled else str(world.chapter_mission.get("kind","")),"last_spawn_msec":last_spawn_msec,"last_bulk_spawn_msec":last_bulk_spawn_msec,"last_transition_msec":last_transition_msec,"heartbeat_msec":last_heartbeat_msec,"ticks":tick_count,"music":world.audio.diagnostics(),"profile":profile,"events_60s":events.duplicate(true)}
func export_report(world: Node) -> String:
	if not world.debug.session_active: return "需先进入调试沙盒"
	var path:="user://diagnostics-v012.json"
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if file==null: return "诊断导出失败"
	file.store_string(JSON.stringify({"current":snapshot(world),"samples":samples},"\t"))
	return ProjectSettings.globalize_path(path)
