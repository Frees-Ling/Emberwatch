extends SceneTree
const Guard=preload("res://tests/isolate_guard.gd")
var failures:=0
var checks:=0
func _initialize() -> void:
	if not Guard.require_sandbox("music_live_v010"): return
	call_deferred("run")
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures+=1;push_error(label)
func run() -> void:
	print("[music-live] audio_driver="+AudioServer.get_driver_name())
	var audio=preload("res://scripts/systems/audio_system.gd").new();root.add_child(audio);audio.setup();await process_frame
	# 实际墙钟半小时，原生播放器跨越循环点；不把加速模拟当作长时播放。
	var started:=Time.get_ticks_msec()
	var scenes:=["ambient","depth_explore","depth_battle","depth_event","depth_blackout","depth_rest","depth_shop","depth_boss","boss_phase2","boss_phase3","depth_ending"]
	var next_scene:=0;var last_scene:=-1;var max_sources:=0;var interruptions:=0
	while Time.get_ticks_msec()-started<1800000:
		var elapsed: int=int((Time.get_ticks_msec()-started)/1000)
		if int(elapsed/90)>last_scene:
			last_scene=int(elapsed/90)
			audio.play_music(scenes[next_scene%scenes.size()]);next_scene+=1
			audio.pressure=float(next_scene%4)/3.0
			print("[music-live] second=%d context=%s asset=%s"%[elapsed,audio.current_track,audio.current_asset])
		if elapsed>=450*(interruptions+1) and interruptions<2:
			audio.music[audio.active_music].stop();interruptions+=1
		audio.ensure_music()
		check(audio.music.any(func(p):return p.playing),"连续音乐不能出现空播放器")
		var sources: int=audio.music.filter(func(p):return p.playing).size()+(1 if audio.pressure_layer.playing else 0)
		max_sources=maxi(max_sources,sources);check(sources<=3,"音乐池包含双轨与单压力层")
		await create_timer(1).timeout
	check(audio.recovery_count>=2,"真实中断后恢复两次")
	check(audio.silent_seconds<1,"累计断流不足一秒")
	print("[music-live] wall_seconds=%.1f max_sources=%d recoveries=%d"%[(Time.get_ticks_msec()-started)/1000.0,max_sources,audio.recovery_count])
	audio.shutdown();await create_timer(1).timeout;audio.queue_free();await process_frame
	print("PASS: music_live_v010 %d checks, failures %d"%[checks,failures]);quit(0 if failures==0 else 1)
