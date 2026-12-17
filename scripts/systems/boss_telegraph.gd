extends RefCounted
## Shared with attack execution. These helpers do not read scenery, write state or roll RNG.
const FAN_STEP := 0.18
const TIDE_RADIUS := 80.0

static func fan_directions(direction: Vector2, base_count: int, stage: int) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var count := base_count + 2 * (stage - 1)
	for i in range(count):
		result.append(direction.rotated((i - (count - 1) * 0.5) * FAN_STEP))
	return result

static func tide_zones(origin: Vector2, stage: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i in range(mini(3, stage)):
		result.append({"p": origin + Vector2(i * 90 - 90, 0), "radius": TIDE_RADIUS})
	return result
