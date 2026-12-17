extends RefCounted
## 均匀空间哈希：查询局部碰撞/分离邻居，避免逐弹丸扫描整个敌群。
## 每格只收录中心；查询扩张应包含目标最大碰撞半径。
var cell_size := float(preload("res://scripts/systems/runtime_budget.gd").value("spatial_cell_size",96))
const EMPTY_BUCKET: Array = []
var cells: Dictionary = {}
func cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / cell_size), floori(p.y / cell_size))
func rebuild(actors: Array) -> void:
	cells.clear()
	for actor in actors:
		if not is_instance_valid(actor) or actor.dead: continue
		var key := cell(actor.position)
		if not cells.has(key): cells[key] = []
		cells[key].append(actor)
func query_rect(bounds: Rect2) -> Array:
	var result: Array = []
	var minimum := cell(bounds.position)
	var maximum := cell(bounds.end)
	for x in range(minimum.x, maximum.x + 1):
		for y in range(minimum.y, maximum.y + 1):
			for actor in cells.get(Vector2i(x, y), EMPTY_BUCKET):
				if is_instance_valid(actor) and not actor.dead:
					result.append(actor)
	return result
func query_circle(p: Vector2, radius: float) -> Array:
	var result: Array = []
	var bounds := Rect2(p - Vector2.ONE * radius, Vector2.ONE * radius * 2)
	var minimum := cell(bounds.position)
	var maximum := cell(bounds.end)
	var radius_squared := radius * radius
	for x in range(minimum.x, maximum.x + 1):
		for y in range(minimum.y, maximum.y + 1):
			for candidate in cells.get(Vector2i(x, y), EMPTY_BUCKET):
				if is_instance_valid(candidate) and not candidate.dead and p.distance_squared_to(candidate.position) <= radius_squared:
					result.append(candidate)
	return result

func separation(actor: Node2D) -> Vector2:
	# 分离每个敌人每步调用；直接在原格序累加，不为矩形候选和圆形候选各建一个数组。
	var origin := actor.position
	var radius: float = actor.radius + 72.0
	var radius_squared := radius * radius
	var bounds := Rect2(origin - Vector2.ONE * radius, Vector2.ONE * radius * 2)
	var minimum := cell(bounds.position)
	var maximum := cell(bounds.end)
	var force := Vector2.ZERO
	for x in range(minimum.x, maximum.x + 1):
		for y in range(minimum.y, maximum.y + 1):
			for other in cells.get(Vector2i(x, y), EMPTY_BUCKET):
				if not is_instance_valid(other) or other == actor or other.dead: continue
				var offset: Vector2 = origin - other.position
				var squared := offset.length_squared()
				if squared > radius_squared: continue
				var desired: float = actor.radius + other.radius + 8.0
				if desired <= 0.0 or squared >= desired * desired: continue
				var distance := sqrt(squared)
				# 重合时按实例 ID 固定对称方向，避免随机抖动。
				var direction := offset / distance if distance > 0.01 else Vector2.RIGHT * (1 if actor.get_instance_id() > other.get_instance_id() else -1)
				force += direction * (1.0 - distance / desired)
	return force.limit_length(1.5)
