extends Button
const Backpack=preload("res://scripts/systems/backpack_system.gd")
const Tokens = preload("res://scripts/ui/ui_tokens.gd")
signal transferred
var world: Node
var payload: Dictionary = {}
var target := "pack"
var slot := 0
var previous := "playing"
## 旧面板重建时会先移除控件、再 queue_free；只接受当前可见行囊网格。
func _page_live() -> bool:
	if not is_inside_tree() or not is_visible_in_tree() or is_queued_for_deletion(): return false
	if not is_instance_valid(world) or world.state != "equipment" or world.equipment_return != previous: return false
	var layout := get_parent()
	return layout is GridContainer and layout.get_parent() == world.ui.box and world.weapons.can_equip(previous)

func _source_live() -> bool:
	if not _page_live(): return false
	var id := str(payload.get("id", ""))
	var kind := str(payload.get("kind", ""))
	if id.is_empty() or kind not in ["weapon", "relic", "active"]: return false
	match target:
		"pack":
			var entries := Backpack.entries(world)
			return slot >= 0 and slot < entries.size() and entries[slot] == payload
		"active":
			return kind == "active" and slot >= 0 and slot < world.items.slots.size() and world.items.slots[slot] == id and world.items.owns(id)
		"relic":
			return kind == "relic" and slot >= 0 and slot < world.weapons.relics.size() and world.weapons.relics[slot] == id
	return false

func _get_drag_data(_at: Vector2) -> Variant:
	if not _source_live(): return null
	var preview := Label.new()
	preview.text = Backpack.name_of(world, payload)
	set_drag_preview(preview)
	var data := payload.duplicate()
	data["_drag_source"] = weakref(self)
	return data

func _validated_payload(data: Variant) -> Dictionary:
	if not _page_live() or not data is Dictionary: return {}
	var reference: Variant = data.get("_drag_source")
	if not reference is WeakRef: return {}
	var source: Variant = reference.get_ref()
	if not is_instance_valid(source) or source == self or source.get_script() != get_script(): return {}
	if source.get_parent() != get_parent() or source.world != world or source.previous != previous or not source._source_live(): return {}
	var item: Dictionary = source.payload
	if data.get("kind") != item.get("kind") or data.get("id") != item.get("id"): return {}
	return item if Backpack.can_move(world, item, target, slot, previous) else {}

func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return not _validated_payload(data).is_empty()

func _drop_data(_at: Vector2, data: Variant) -> void:
	var item := _validated_payload(data)
	if not item.is_empty() and Backpack.move(world, item, target, slot, previous): transferred.emit()

func _ready() -> void:
	add_theme_stylebox_override("normal", Tokens.frame())
	add_theme_stylebox_override("hover", Tokens.frame(true))
	add_theme_stylebox_override("focus", Tokens.frame(true))
	add_theme_stylebox_override("pressed", Tokens.frame(true))
