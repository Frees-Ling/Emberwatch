extends Button
const Backpack=preload("res://scripts/systems/backpack_system.gd")
signal transferred
var world: Node
var payload: Dictionary = {}
var target := "pack"
var slot := 0
var previous := "playing"
func _get_drag_data(_at: Vector2) -> Variant:
	if payload.is_empty() or payload.get("kind","") not in ["weapon","relic","active"] or not world.weapons.can_equip(previous): return null
	var preview := Label.new(); preview.text=Backpack.name_of(world,payload)
	set_drag_preview(preview)
	return payload.duplicate()
func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and Backpack.can_move(world,data,target,slot,previous)
func _drop_data(_at: Vector2, data: Variant) -> void:
	if data is Dictionary and Backpack.move(world,data,target,slot,previous): transferred.emit()
