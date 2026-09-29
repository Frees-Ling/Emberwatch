extends RefCounted
## 地面经验结晶的有界存放与拾取。战斗控制器只接收一次汇总反馈。
const MAX_GEMS := 180
const PICKUP_RADIUS_SQ := 20.0 * 20.0
const MAGNET_SPEED := 400.0

## 超过上限时并入最近结晶，避免所有溢出经验聚在地图一角。
static func deposit(gems: Array[Dictionary], position: Vector2, value: int) -> void:
	if value <= 0:
		return
	if gems.size() < MAX_GEMS:
		gems.append({"p": position, "value": value})
		return
	var nearest := 0
	var nearest_sq := INF
	for i in range(gems.size()):
		var distance_sq: float = (gems[i]["p"] as Vector2).distance_squared_to(position)
		if distance_sq < nearest_sq:
			nearest_sq = distance_sq
			nearest = i
	gems[nearest]["value"] = int(gems[nearest]["value"]) + value

## 倒序删除拾取结晶，返回总经验与颗数；每帧至多播放一次反馈。
static func collect(gems: Array[Dictionary], player_position: Vector2, magnet: float, dt: float) -> Dictionary:
	var gained := 0
	var count := 0
	var magnet_sq := magnet * magnet
	for i in range(gems.size() - 1, -1, -1):
		var gem: Dictionary = gems[i]
		var p: Vector2 = gem["p"]
		var distance_sq := p.distance_squared_to(player_position)
		if distance_sq < magnet_sq:
			p = p.move_toward(player_position, MAGNET_SPEED * dt)
			gem["p"] = p
			distance_sq = p.distance_squared_to(player_position)
		if distance_sq < PICKUP_RADIUS_SQ:
			gained += int(gem["value"])
			count += 1
			gems.remove_at(i)
	return {"xp": gained, "count": count}
