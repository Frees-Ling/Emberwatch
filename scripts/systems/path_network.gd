extends RefCounted
## 小型A*网格 + 单帧预算 + 路径缓存。正常直线无遮挡时不寻路；有障碍才重算。
## 对角线不能穿角；缓存最多120实体，目标移动一格或地图版本变化才失效。
const CELL := 48.0
var LIMIT := preload("res://scripts/systems/runtime_budget.gd").value("path_requests_per_frame",6)
var astar := AStarGrid2D.new()
var arena := Rect2(48,126,1184,604)
var walls: Array[Rect2] = []
var circles: Array[Dictionary] = []
var cache: Dictionary = {}
var cache_cap:=preload("res://scripts/systems/runtime_budget.gd").value("path_cache",120)
var frame_budget := LIMIT
var generation := 0
var searches := 0
var initialized := false
func setup(bounds: Rect2, obstacles: Array, rectangles: Array = []) -> void:
	arena=bounds;circles.assign(obstacles);walls.assign(rectangles);cache.clear();generation+=1
	astar.region=Rect2i(0,0,int(ceil(bounds.size.x/CELL)),int(ceil(bounds.size.y/CELL)))
	astar.cell_size=Vector2.ONE*CELL;astar.offset=bounds.position+Vector2.ONE*CELL*.5
	astar.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE;astar.update()
	for x in range(astar.region.size.x):
		for y in range(astar.region.size.y):
			var id:=Vector2i(x,y);var p:=astar.get_point_position(id)
			astar.set_point_solid(id,not walkable(p,26))
	initialized=true;frame_budget=LIMIT
func walkable(p: Vector2,radius: float) -> bool:
	if not arena.grow(-radius).has_point(p): return false
	for wall in walls:
		if wall.grow(radius).has_point(p): return false
	for obstacle in circles:
		if p.distance_to(obstacle.p)<float(obstacle.radius)+radius: return false
	return true
func visible(a: Vector2,b: Vector2,radius: float=26) -> bool:
	# 精确线段/膨胀矩形和圆检测，代替每24像素反复扫描所有障碍；不缓存可能过期的碰撞结果。
	if not a.is_finite() or not b.is_finite(): return false
	if not arena.grow(-radius).has_point(a) or not arena.grow(-radius).has_point(b): return false
	for wall in walls:
		if intersects_rect(a,b,wall.grow(radius)): return false
	for obstacle in circles:
		var nearest:=Geometry2D.get_closest_point_to_segment(obstacle.p,a,b)
		if nearest.distance_squared_to(obstacle.p)<pow(float(obstacle.radius)+radius,2): return false
	return true
static func intersects_rect(a: Vector2,b: Vector2,rect: Rect2) -> bool:
	var delta:=b-a;var low:=0.0;var high:=1.0
	for axis in range(2):
		if absf(delta[axis])<.00001:
			if a[axis]<rect.position[axis] or a[axis]>rect.end[axis]: return false
		else:
			var entry: float=(rect.position[axis]-a[axis])/delta[axis]
			var exit: float=(rect.end[axis]-a[axis])/delta[axis]
			low=maxf(low,minf(entry,exit));high=minf(high,maxf(entry,exit))
			if low>high: return false
	return true
func cell(p: Vector2) -> Vector2i:
	var v:=Vector2i(floor((p.x-arena.position.x)/CELL),floor((p.y-arena.position.y)/CELL))
	return v.clamp(Vector2i.ZERO,astar.region.end-Vector2i.ONE)
func closest_open(id: Vector2i) -> Vector2i:
	if not astar.is_point_solid(id): return id
	for distance in range(1,5):
		for x in range(-distance,distance+1):
			for y in range(-distance,distance+1):
				var candidate:=id+Vector2i(x,y)
				if astar.is_in_boundsv(candidate) and not astar.is_point_solid(candidate): return candidate
	return id
func begin_frame(enemies: Array) -> void:
	frame_budget=LIMIT
	var live:={}
	for enemy in enemies: live[enemy.get_instance_id()]=true
	for id in cache.keys():
		if not live.has(id): cache.erase(id)
func waypoint(id: int,start: Vector2,target: Vector2) -> Vector2:
	if not initialized or visible(start,target): return target
	var destination:=closest_open(cell(target));var origin:=closest_open(cell(start))
	if astar.is_point_solid(origin) or astar.is_point_solid(destination): return target
	var entry: Dictionary=cache.get(id,{})
	if entry.is_empty() or entry.goal!=destination:
		if frame_budget<=0: return start
		frame_budget-=1;searches+=1
		entry={"goal":destination,"points":astar.get_point_path(origin,destination,true)}
		if cache.size()<cache_cap or cache.has(id): cache[id]=entry
	var points: PackedVector2Array=entry.points
	while points.size()>1 and start.distance_to(points[0])<CELL*.7: points.remove_at(0)
	entry.points=points
	return points[0] if points.size()>0 else target
func resolve(from: Vector2,to: Vector2,radius: float) -> Vector2:
	# 分段扫掠避免冲刺穿过薄墙；分别试横/纵滑行，不传送到另一侧。
	if not from.is_finite() or not to.is_finite(): return from if from.is_finite() else arena.get_center()
	var result:=from
	var limit: int=preload("res://scripts/systems/runtime_budget.gd").value("sweep_steps",128)
	to=from+(to-from).limit_length(limit*maxf(6,radius*.5))
	var steps:=mini(limit,maxi(1,int(ceil(from.distance_to(to)/maxf(6,radius*.5)))))
	var step:=(to-from)/steps
	for i in range(steps):
		var candidate:=result+step
		if walkable(candidate,radius): result=candidate
		else:
			if walkable(result+Vector2(step.x,0),radius): result.x+=step.x
			if walkable(result+Vector2(0,step.y),radius): result.y+=step.y
	return result
