extends Node
const Storage = preload("res://scripts/systems/player_storage.gd")
## 有限音效池、重复限流、独立总线、双轨淡入淡出与本地设置。
const MusicDirector=preload("res://scripts/systems/music_director.gd")
const MusicSignalGuard = preload("res://scripts/systems/music_signal_guard.gd")
var director:=MusicDirector.new()
var signal_guard := MusicSignalGuard.new()
var initialized:=false
var watchdog_left:=0.0
var signal_silent_seconds:=0.0
var signal_peak_db:=-80.0
var signal_gap:=0.0
var max_signal_gap:=0.0
var max_silent_seconds:=0.0
var silence_streak:=0.0
var banks: Dictionary = {}
var current_bank := "story"
var sounds: Dictionary = {}
var depth_sounds: Dictionary = {}
var tracks: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var music: Array[AudioStreamPlayer] = []
var active_music := 0
var current_track := ""
var current_asset := ""
var playlists: Dictionary={}
var playlist_cursor: Dictionary={}
var rotation_left := 90.0
var recovery_count := 0
var transport_retry_asset := ""
var silent_seconds := 0.0
var pressure_layer: AudioStreamPlayer
var pressure := 0.0
var fade: Tween
var last_played: Dictionary = {}
var played_events: Dictionary = {}
var volume := {"Master":0.75, "Music":0.45, "SFX":0.7}
var muted := false
var step_timer := 0.0
var step_index := 0

func setup() -> void:
	if initialized: return
	initialized=true
	process_mode=Node.PROCESS_MODE_ALWAYS
	name="MusicDirector"
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	var config = JSON.parse_string(FileAccess.get_file_as_string("res://data/audio.json"))
	banks = config.banks
	playlists=config.get("playlists",{})
	for key in config.get("depth_sfx",{}): depth_sounds[key]=load(config.depth_sfx[key])
	set_difficulty("story")
	for key in config.music:
		var path := str(config.music[key])
		if not ResourceLoader.exists(path): continue
		var stream := load(path) as AudioStream
		if stream == null: continue
		if stream is AudioStreamOggVorbis: stream.loop = true
		elif stream is AudioStreamWAV:
			stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
			var bytes_per_sample := 2 if stream.format == AudioStreamWAV.FORMAT_16_BITS else 1
			stream.loop_end=stream.data.size() / (bytes_per_sample * (2 if stream.stereo else 1))
		tracks[key] = stream
	for i in range(16):
		var voice := AudioStreamPlayer.new()
		voice.bus = "SFX"
		add_child(voice)
		voices.append(voice)
	for i in range(2):
		var player := AudioStreamPlayer.new()
		player.bus = "Music"
		add_child(player)
		music.append(player)
	pressure_layer=AudioStreamPlayer.new()
	pressure_layer.bus="Music"
	pressure_layer.stream=tracks.get("danger_layer")
	pressure_layer.volume_db=-48
	add_child(pressure_layer)
	var settings := ConfigFile.new()
	if settings.load(Storage.path("audio.cfg")) == OK:
		for bus in volume:
			volume[bus] = clampf(float(settings.get_value("audio", bus, volume[bus])), 0, 1)
		muted = bool(settings.get_value("audio", "mute", false))
	for bus in volume: apply_bus(bus)

func apply_bus(bus: String) -> void:
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.0001, float(volume[bus]))))
	AudioServer.set_bus_mute(index, (bus == "Master" and muted) or float(volume[bus]) <= 0)

func set_volume(value: float, bus: String, save: bool = true) -> void:
	volume[bus] = clampf(value, 0, 1)
	apply_bus(bus)
	if save: save_settings()

func set_muted(value: bool) -> void:
	muted = value
	apply_bus("Master")
	save_settings()

func save_settings() -> void:
	var settings := ConfigFile.new()
	for bus in volume: settings.set_value("audio", bus, volume[bus])
	settings.set_value("audio", "mute", muted)
	settings.save(Storage.path("audio.cfg"))

func play_sfx(key: String, gain_db: float = 0.0, cooldown: float = 0.06, pitch: float = 1.0) -> void:
	if not sounds.has(key) and not depth_sounds.has(key): return
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(last_played.get(key, -100.0)) < cooldown: return
	var voice: AudioStreamPlayer = null
	for candidate in voices:
		if not candidate.playing:
			voice = candidate
			break
	if voice == null: return
	last_played[key] = now
	voice.stream = depth_sounds[key] if depth_sounds.has(key) else sounds[key]
	voice.volume_db = gain_db
	voice.pitch_scale = pitch
	voice.play()
	played_events[key] = int(played_events.get(key, 0)) + 1

## current_track保存情境，current_asset保存具体曲目，避免每帧重置播放列表。
func play_music(key: String, source: String = "legacy_transition") -> void:
	if not initialized: return
	director.transition(str(MusicDirector.ALIASES.get(key,"Exploration")),source)
	if key==current_track: return
	current_track=key;rotation_left=90.0
	start_playlist_asset(key,true)
func set_music_state(state: String, source: String) -> void:
	director.transition(state,source)
	if state=="Silent":
		signal_guard.reset()
		if fade: fade.kill();fade=null
		for player in music: player.stop()
		if pressure_layer: pressure_layer.stop()
		return
	var key:=director.requested_track
	if current_track!=key:
		current_track=key;rotation_left=90;start_playlist_asset(key,true)
	else: ensure_music()
func update_context(world: Node, source: String="world_state") -> void:
	var next:=director.select(world)
	if next!=director.state: set_music_state(next,source)
func diagnostics() -> Dictionary:
	var active: AudioStreamPlayer=music[active_music] if not music.is_empty() else null
	return {"state":director.state,"track":current_asset,"context":current_track,"position":active.get_playback_position() if active!=null else 0.0,"volume_db":active.volume_db if active!=null else -80.0,"bus":"Music","crossfade":fade!=null and fade.is_running(),"players":music.size()+(1 if pressure_layer else 0),"source":director.source,"changed_msec":director.changed_msec,"recoveries":recovery_count,"max_silent_seconds":max_silent_seconds,"signal_peak_db":signal_peak_db,"signal_gap_seconds":signal_gap,"max_signal_gap_seconds":max_signal_gap,"intentional_silence":director.state=="Silent" or muted or float(volume.Music)<=0 or float(volume.Master)<=0 or (active != null and active.stream_paused)}
func force_recovery() -> void:
	if director.state=="Silent": return
	# 显式恢复可再试；低电平自动调用受另一条信号锁限制。
	transport_retry_asset = ""
	for player in music: player.stop()
	ensure_music()
func _track_available(key: String) -> bool:
	return tracks.get(key) is AudioStream

func _playlist_assets(key: String) -> Array:
	var candidates: Array = playlists.get(key, [key])
	return candidates.filter(func(asset): return _track_available(str(asset)))

func _fallback_asset() -> String:
	var fallback_key := director.fallback()
	if _track_available(fallback_key): return fallback_key
	var candidates := _playlist_assets(fallback_key)
	return str(candidates[0]) if not candidates.is_empty() else ""

func start_playlist_asset(key: String, advance: bool) -> void:
	var candidates := _playlist_assets(key)
	var asset := ""
	if candidates.is_empty():
		asset = _fallback_asset()
	else:
		var cursor := int(playlist_cursor.get(key, 0))
		asset = str(candidates[posmod(cursor, candidates.size())])
		if advance: playlist_cursor[key] = cursor + 1
	if not _track_available(asset): return
	if asset==current_asset:
		ensure_music()
		return
	current_asset=asset
	transport_retry_asset = ""
	if fade: fade.kill()
	var previous:=music[active_music]
	active_music=1-active_music
	var next:=music[active_music]
	# 快速切换时保留现有混音音量，避免两轨反复从-48dB起步造成“播放中但听不见”。
	var outgoing_gain:=maxf(previous.volume_db,next.volume_db)
	previous.volume_db=maxf(-18.0,outgoing_gain)
	next.stop();next.stream=tracks[asset];next.volume_db=-18;next.play()
	fade=create_tween().set_parallel(true)
	fade.tween_property(next,"volume_db",-7.0,float(director.definition.crossfade_seconds))
	fade.tween_property(previous,"volume_db",-48.0,float(director.definition.crossfade_seconds))
	fade.chain().tween_callback(previous.stop)
func _process(dt: float) -> void:
	if not initialized or tracks.is_empty() or director.state=="Silent":
		signal_gap=0.0
		silence_streak=0.0
		return
	watchdog_left-=dt
	if watchdog_left<=0:
		watchdog_left=float(director.definition.watchdog_seconds)
		ensure_music()
	var bus := AudioServer.get_bus_index("Music")
	var master := AudioServer.get_bus_index("Master")
	var active: AudioStreamPlayer = music[active_music] if not music.is_empty() else null
	# 不把淡入、主动静音、极低音量或无处测量误判为音轨失效。
	var measurable: bool = AudioServer.get_driver_name() != "Dummy" and not muted \
		and float(volume.Music) > 0.03 and float(volume.Master) > 0.03 \
		and bus >= 0 and master >= 0 and not AudioServer.is_bus_mute(bus) and not AudioServer.is_bus_mute(master) \
		and is_instance_valid(active) and active.playing and not active.stream_paused and _track_available(current_asset) \
		and active.stream == tracks.get(current_asset) and active.volume_db > -40.0 \
		and (fade == null or not fade.is_running())
	if measurable:
		signal_peak_db = maxf(AudioServer.get_bus_peak_volume_left_db(bus, 0), AudioServer.get_bus_peak_volume_right_db(bus, 0))
	else:
		signal_peak_db = -80.0
	var retry := signal_guard.sample(dt, measurable, signal_peak_db, current_track + ":" + current_asset)
	signal_gap = signal_guard.gap
	max_signal_gap = maxf(max_signal_gap, signal_gap)
	if retry:
		# 仅重试当前已选曲目。低电平并不意味着该曲目缺失，不能擅自换成菜单音乐。
		force_recovery()
		signal_silent_seconds += signal_gap
	if pressure_layer and pressure_layer.stream:
		var gain: float=director.pressure_gain()
		var target: float=gain+pressure*8 if gain>-48 and pressure>.15 else -48.0
		pressure_layer.volume_db=move_toward(pressure_layer.volume_db,target,dt*12)
		if target>-48 and not pressure_layer.playing: pressure_layer.play()
		elif target<=-48 and pressure_layer.volume_db<=-47: pressure_layer.stop()
	var audible := music.any(func(player): return player.playing and player.volume_db>-40)
	if not audible and not muted and float(volume.Music)>0 and float(volume.Master)>0 and (active == null or not active.stream_paused):
		silent_seconds+=dt;silence_streak+=dt;max_silent_seconds=maxf(max_silent_seconds,silence_streak)
	else: silence_streak=0
	rotation_left-=dt
	if rotation_left<=0:
		rotation_left=90.0;start_playlist_asset(current_track,true)


func footsteps(dt: float, moving: bool, dashing: bool) -> void:
	step_timer -= dt
	if moving and not dashing and step_timer <= 0:
		step_timer = 0.32
		step_index = 1 - step_index
		play_sfx("step%d" % (step_index + 1), -15, 0.1)

func shutdown() -> void:
	initialized=false
	signal_guard.reset()
	transport_retry_asset = ""
	if fade:
		fade.kill()
		fade = null
	if pressure_layer:
		pressure_layer.stop()
		pressure_layer.stream=null
	for voice in voices:
		voice.stop()
		voice.stream = null
	for player in music:
		player.stop()
		player.stream = null
	sounds.clear()
	depth_sounds.clear()
	tracks.clear()
	current_track="";current_asset=""

func _exit_tree() -> void:
	shutdown()

func set_difficulty(difficulty: String) -> void:
	current_bank = difficulty if banks.has(difficulty) else "story"
	for voice in voices:
		voice.stop()
		voice.stream = null
	sounds.clear()
	last_played.clear()
	for key in banks[current_bank]: sounds[key] = load(banks[current_bank][key])

## 只恢复当前目标声道；不把音乐静音设置当故障，不每帧重新开曲。
func ensure_music() -> void:
	if not initialized or director.state=="Silent" or music.is_empty(): return
	if not _track_available(current_asset):
		current_asset = _fallback_asset()
		if not _track_available(current_asset): return
		if current_track=="": current_track=current_asset
	var active: AudioStreamPlayer = music[active_music]
	if active.stream == tracks[current_asset]:
		if active.stream_paused: return
		if active.playing:
			# 只修过期的内部淡出音量，不重播；用户音量由独立总线保留。
			if active.volume_db < -40.0 and (fade == null or not fade.is_running()):
				active.volume_db = -7.0
			# 只有观察到该曲实际推进，才把下次停止视作新的传输故障。
			if active.get_playback_position() > float(director.definition.watchdog_seconds):
				transport_retry_asset = ""
			return
	# 淡出声道仍播放不代表目标声道健康；当前流停了可重试一次，但解码器卡死不能循环重开。
	if transport_retry_asset == current_asset: return
	transport_retry_asset = current_asset
	if fade: fade.kill(); fade=null
	for player in music:
		if player != active: player.stop()
	active.stream=tracks[current_asset]
	active.volume_db=-7.0
	active.play()
	recovery_count += 1
