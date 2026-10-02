extends SceneTree
const Guard = preload("res://tests/isolate_guard.gd")
const Tokens = preload("res://scripts/ui/ui_tokens.gd")
const Icon = preload("res://scripts/ui/icon_vocabulary.gd")
var game
var checks := 0
var failures := 0
func _initialize() -> void:
	if not Guard.require_sandbox("hud_v011"): return
	call_deferred("run")
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.mark_briefings_seen()
	for mode in ["interwoven", "chronicle", "campaign", "hunt", "endless"]:
		var index: int = game.data.mode_index(mode)
		if index < 0: continue
		game.selected_mode = index
		game.start_run("nightmare", 110101)
		game.force_play_state()
		var hud: Control = game.ui.hud
		game.player.skill_cd = 4.2
		game.player.slow_time = .9
		game.player.shield_charges = 3
		game.player.invulnerable = .5
		game.player.hp = game.player.max_hp * .2
		game.inventory.gold = 123
		game.cargo.counts["灰烬碎片"] = 17
		hud.refresh()
		check(hud.hotbar.size() == 10, "one shared ten-slot hotbar: " + mode)
		var rects: Array[Rect2] = []
		for id in hud.hotbar:
			var slot: Control = hud.hotbar[id]
			var rect := Rect2(slot.position, slot.size)
			check(slot.size == Vector2.ONE*Tokens.SLOT, "same slot dimensions " + id)
			check(Rect2(0,0,1280,800).encloses(rect), "slot inside screen " + id)
			check(slot.icon.texture != null, "texture or fallback " + id)
			check(not slot.label.text.contains("就绪"), "no redundant ready label " + id)
			check(slot.key_label.get_theme_font_size("font_size") < slot.label.get_theme_font_size("font_size"), "key corner subordinate " + id)
			for old in rects: check(not rect.intersects(old), "slots do not overlap " + id)
			rects.append(rect)
		check(hud.hotbar.skill.label.text == "4.2", "actual remaining time")
		check(hud.status_slots.all(func(slot): return slot.visible), "all active statuses visible")
		check(hud.resource_controls.gold.label.text == "123" and hud.resource_controls.material.label.text == "17", "currency/material use actual inventories")
		game.player.skill_cd = 0
		game.player.invulnerable = 0
		game.player.slow_time = 0
		game.player.shield_charges = 0
		game.player.hp = game.player.max_hp
		hud.refresh()
		check(hud.hotbar.skill.label.text == "" and hud.hotbar.skill.available, "ready icon without word")
		check(hud.status_slots.all(func(slot): return not slot.visible), "expired status disappears")
		for field in [hud.hint_label,hud.field_label,hud.mechanic_label,hud.item_label,hud.supply_label,hud.cooldown_label,hud.changes_label]:
			check(not field.visible, "legacy prose hidden")
		game.state = "paused"; game.ui.refresh()
		game.force_play_state(); game.ui.refresh()
		check(game.state == "playing" and hud.visible, "pause resumes hud")
	var original: Array[InputEvent] = InputMap.action_get_events("skill")
	InputMap.action_erase_events("skill")
	var key := InputEventKey.new();key.physical_keycode = KEY_K
	InputMap.action_add_event("skill", key)
	game.ui.hud.refresh()
	check(game.ui.hud.hotbar.skill.key_label.text == "K", "rebound key reflects in slot")
	InputMap.action_erase_events("skill")
	for event in original: InputMap.action_add_event("skill", event)
	check(Icon.texture("gold") != null and Icon.texture("material") != null, "both generated resources load")
	game.audio.shutdown()
	await create_timer(1).timeout
	game.quit_flow();game.queue_free();await process_frame
	print("PASS: hud_v011 %d checks, failures %d" % [checks,failures])
	quit(0 if failures == 0 else 1)
