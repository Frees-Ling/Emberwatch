extends RefCounted
## 边沿触发而非每帧播放：状态从无→有时提示一次，音效池仍负责限流。
var last: Dictionary={}
func reset() -> void: last.clear()
func tick(world: Node) -> void:
	var current:={"slow":world.player.slow_time>0,"skill_ready":world.player.skill_cd<=0,"resource_full":world.kit.value>=world.kit.resource_max}
	for key in current:
		if current[key] and last.has(key) and not last[key]: world.audio.play_sfx(key,-9,.6)
	last=current
