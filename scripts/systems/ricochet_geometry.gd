extends RefCounted
## 保留过界修正；恰好贴边时，仅本步确实向外推进才判为撞击。
## 以实际位移判定，涵盖波形弹的侧移；角落可同时命中两轴。
static func hit_axes(previous: Vector2, target: Vector2, bounds: Rect2) -> Vector2i:
	var low := bounds.position
	var high := bounds.end
	return Vector2i(
		int(_hit_axis(previous.x, target.x, low.x, high.x)),
		int(_hit_axis(previous.y, target.y, low.y, high.y))
	)

static func _hit_axis(previous: float, target: float, low: float, high: float) -> bool:
	return target < low or target > high or (target == low and target < previous) or (target == high and target > previous)
