extends SceneTree
## Future pure fixture. It does not load the game scene or open any real player data.
const Aid = preload("res://scripts/systems/ally_aid.gd")
const Inventory = preload("res://scripts/systems/run_inventory.gd")

class CampWorld extends Node:
	var depth_enabled := true
	var state := "rest"
	var director := {"phase": "act_clear"}
	var ally := {"hp": 95.0, "max_hp": 100.0, "dead": false}
	var inventory := Inventory.new()
	func has_ally() -> bool:
		return not ally.dead

func _initialize() -> void:
	var world := CampWorld.new()
	world.inventory.supplies.heal = 2
	world.inventory.reserve.heal = 4
	var plan := Aid.quote(world)
	assert(plan.amount == 5.0 and world.ally.hp == 95.0 and world.inventory.supplies.heal == 2)
	assert(Aid.apply(world) == 5.0 and world.ally.hp == 100.0 and world.inventory.supplies.heal == 1)
	assert(Aid.apply(world) == 0.0 and world.inventory.supplies.heal == 1)
	world.ally.hp = 20.0
	world.state = "playing"
	assert(Aid.apply(world) == 0.0 and world.inventory.supplies.heal == 1)
	world.state = "rest"
	world.ally.dead = true
	assert(Aid.apply(world) == 0.0)
	world.ally.dead = false
	assert(Aid.apply(world) == 45.0 and world.ally.hp == 65.0)
	assert(Aid.apply(world) == 0.0 and world.inventory.reserve.heal == 4)
	world.free()
	quit()
