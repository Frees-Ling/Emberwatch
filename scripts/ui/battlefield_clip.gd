extends Control
## 只裁剪战场绘制，不改变玩法坐标和碰撞；首页背景仍可全屏显示。
var world: Node
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(_dt: float) -> void:
	if not is_instance_valid(world): return
	clip_contents=world.state in ["playing","paused","upgrade","relic","build","equipment","rest","shop","story","briefing","choice","expedition_choice"]
