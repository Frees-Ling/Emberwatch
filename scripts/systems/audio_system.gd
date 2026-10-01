extends Node
## 有限音效池、重复限流、独立总线、双轨淡入淡出与本地设置。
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
var fade: Tween
var last_played: Dictionary = {}
var played_events: Dictionary = {}
var volume := {"Master":0.75, "Music":0.45, "SFX":0.7}
var muted := false
var step_timer := 0.0
var step_index := 0

func setup() -> void:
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
		var stream: AudioStream = load(config.music[key])
		if stream is AudioStreamOggVorbis: stream.loop = true
		elif stream is AudioStreamWAV:
			stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
			stream.loop_end=stream.data.size()/2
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
	var settings := ConfigFile.new()
	if settings.load("user://audio.cfg") == OK:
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
	settings.save("user://audio.cfg")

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
func play_music(key: String) -> void:
	if key==current_track: return
	if not tracks.has(key): return
	current_track=key;rotation_left=90.0
	start_playlist_asset(key,true)
func start_playlist_asset(key: String, advance: bool) -> void:
	var candidates: Array=playlists.get(key,[key])
	if candidates.is_empty(): candidates=[key]
	var cursor:=int(playlist_cursor.get(key,0))
	var asset:=str(candidates[cursor%candidates.size()])
	if advance: playlist_cursor[key]=cursor+1
	if asset==current_asset or not tracks.has(asset): return
	current_asset=asset
	if fade: fade.kill()
	var previous:=music[active_music]
	active_music=1-active_music
	var next:=music[active_music]
	next.stop();next.stream=tracks[asset];next.volume_db=-48;next.play()
	fade=create_tween().set_parallel(true)
	fade.tween_property(next,"volume_db",-7.0,1.5)
	fade.tween_property(previous,"volume_db",-48.0,1.5)
	fade.chain().tween_callback(previous.stop)
func _process(dt: float) -> void:
	if current_track=="" or tracks.is_empty(): return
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
	if fade:
		fade.kill()
		fade = null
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
