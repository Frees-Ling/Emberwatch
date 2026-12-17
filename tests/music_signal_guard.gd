extends SceneTree
## Future isolated fixture: signal samples only, never opens music or the game.
const MusicSignalGuard = preload("res://scripts/systems/music_signal_guard.gd")

func _initialize() -> void:
	var policy := MusicSignalGuard.new()
	var retries := 0
	for i in range(200):
		if policy.sample(0.1, true, -80.0, "boss:boss_track"): retries += 1
	assert(retries == 1 and policy.gap > 10.0)
	assert(not policy.sample(0.1, false, -80.0, "boss:boss_track"))
	for i in range(20):
		assert(not policy.sample(0.1, true, -80.0, "boss:boss_track"))
	assert(not policy.sample(0.1, true, -40.0, "boss:boss_track"))
	assert(policy.sample(1.5, true, -80.0, "boss:boss_track"))
	assert(policy.sample(1.5, true, -80.0, "shop:shop_track"))
	quit()
