extends "res://scripts/actors/enemies/enemy_base.gd"
func tick(dt: float, world: Node) -> void:
	super.tick(dt, world)
	contact(world)
