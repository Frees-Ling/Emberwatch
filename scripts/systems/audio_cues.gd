extends RefCounted
## 边沿触发而非每帧播放：状态从无→有时提示一次，音效池仍负责限流。
var last: Dictionary={}
func reset() -> void: last.clear()
func tick(world: Node) -> void:
	var current:={"slow":world.player.slow_time>0,"skill_ready":world.player.skill_cd<=0,"resource_full":world.kit.value>=world.kit.resource_max}
	for key in current:
		if current[key] and last.has(key) and not last[key]:
			var text: String={"slow":"减速：人物上方蜗行图标表示受伤减速；冲刺可以帮助离开危险区。","skill_ready":"技能图标变青色：冷却结束，按技能键释放。","resource_full":"角色资源已满：查看大号技能图标，寻找安全输出窗口。"}.get(key,"")
			if text!="":world.tutorial_hint("status_"+key,text)
		if current[key] and last.has(key) and not last[key]: world.audio.play_sfx(key,-9,.6)
	last=current
