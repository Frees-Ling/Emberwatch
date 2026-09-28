extends Node2D
var world: Node
var font: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")

func sprite(key: String, p: Vector2, size: float, color: Color) -> void:
	if world.textures.has(key):
		draw_texture_rect(world.textures[key], Rect2(p - Vector2.ONE * size / 2, Vector2.ONE * size), false, color if key.begins_with("player") else Color.WHITE)
	else:
		draw_circle(p, size / 3, color)

func _draw() -> void:
	if not is_instance_valid(world): return
	draw_rect(Rect2(0, 0, 1280, 800), Color("0c141e"))
	if world.state in ["menu", "camp", "dialogue", "codex", "settings"]:
		draw_home()
		return
	var tint := Color(world.director.current().tint)
	if world.textures.has("floor"):
		# 原图保留不动；每块缩到 256x256，避免 1254px 纹理产生巨大石砖。
		var texture: Texture2D = world.textures.floor
		for x in range(48, 1232, 256):
			for y in range(126, 730, 256):
				var width := minf(256, 1232 - x)
				var height := minf(256, 730 - y)
				draw_texture_rect_region(texture, Rect2(x, y, width, height), Rect2(0, 0, texture.get_width() * width / 256, texture.get_height() * height / 256), tint * Color(0.7, 0.7, 0.7))
	else:
		draw_rect(world.ARENA, Color("17252b"))
	draw_rect(world.ARENA, Color("5b797c"), false, 2)
	for i in range(3):
		var p := Vector2(180 + i * 460, 145)
		draw_circle(p, 7, Color("ffcf86"))
		draw_arc(p, 20, 0, TAU, 24, Color(1, 0.7, 0.3, 0.3), 2)
	for enemy in world.enemies:
		if enemy.warning_line:
			draw_line(enemy.position, enemy.position + enemy.aim * enemy.warning_radius, Color(1, 0.3, 0.35, 0.45), 14, true)
			draw_line(enemy.position, enemy.position + enemy.aim * enemy.warning_radius, Color("ffc197"), 2, true)
			if enemy.kind == "archer":
				for angle in [-0.44, 0.44]:
					draw_line(enemy.position, enemy.position + enemy.aim.rotated(angle) * 300, Color("89cbed"), 2, true)
		elif enemy.warning_radius > 0:
			draw_circle(enemy.warning_position, enemy.warning_radius, Color(1, 0.2, 0.3, 0.13))
			draw_arc(enemy.warning_position, enemy.warning_radius, 0, TAU, 64, Color("f99388"), 3, true)
		if enemy.kind == "sentinel" and enemy.beam_flash > 0:
			draw_line(enemy.position, enemy.position + enemy.aim * 500, Color("fff3b8"), 18, true)
		if enemy.slow_time > 0:
			draw_arc(enemy.position, enemy.radius + 7, 0, TAU, 24, Color("89cbed"), 2)
	for hazard in world.encounters.hazards:
		draw_circle(hazard.p, hazard.radius, Color(0.8, 0.15, 0.3, 0.2))
		draw_arc(hazard.p, hazard.radius, 0, TAU, 40, Color("ff779d"), 3, true)
		draw_string(font, hazard.p - Vector2(24, 0), "落焰", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffbbc8"))
	for pickup in world.inventory.pickups:
		var p: Vector2 = pickup.p
		if pickup.kind == "chest" and world.textures.has("chest"):
			sprite("chest", p, 42, Color.WHITE)
		elif world.textures.has("item_" + str(pickup.kind)):
			sprite("item_" + str(pickup.kind), p, 28, Color.WHITE)
		elif pickup.kind == "chest":
			draw_rect(Rect2(p - Vector2(18, 13), Vector2(36, 26)), Color("987041"))
			draw_rect(Rect2(p - Vector2(18, 13), Vector2(36, 26)), Color("ffcf86"), false, 2)
			draw_line(p - Vector2(0, 13), p + Vector2(0, 13), Color("ffcf86"), 3)
		else:
			var color: Color = {"heal":Color("86dfcc"), "barrier":Color("89cbed"), "bomb":Color("ff885c")}[pickup.kind]
			draw_circle(p, 11, color)
			draw_string(font, p - Vector2(5, -5), {"heal":"Q", "barrier":"R", "bomb":"F"}[pickup.kind], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("10242a"))
	for p in world.inventory.orbital_positions(world.player):
		draw_circle(p, 10, Color("ffdf9f"))
		draw_arc(p, 15, 0, TAU, 16, Color(1, 0.8, 0.4, 0.3), 2)
	if world.player.shield_charges > 0:
		draw_arc(world.player.position, 28, 0, TAU, 32, Color("89cbed"), 3)
	for gem in world.gems:
		sprite("gem", gem.p, 16, Color("64dfce"))
	for bullet in world.combat.projectiles:
		if bullet.friendly:
			var color := Color("ffda72") if bullet.critical else (Color("ff9b73") if bullet.pattern == "split" else (Color("a9e9e4") if bullet.pattern == "wave" else (Color("c9a6f0") if bullet.pattern == "return" else Color("ffcf86"))))
			draw_line(bullet.p - bullet.v.normalized() * 20, bullet.p, Color(color.r, color.g, color.b, 0.4), 7 if bullet.critical else 5, true)
			draw_circle(bullet.p, 8 if bullet.critical else 6, Color(color.r, color.g, color.b, 0.18))
			draw_circle(bullet.p, 4, color)
			draw_circle(bullet.p, 1.5, Color.WHITE)
		else:
			draw_line(bullet.p - bullet.v.normalized() * 13, bullet.p, Color(0.95, 0.25, 0.45, 0.35), 4, true)
			draw_circle(bullet.p, bullet.radius + 3, Color(1, 0.3, 0.5, 0.2))
			draw_circle(bullet.p, bullet.radius, Color("e75d91"))
			draw_circle(bullet.p, 3, Color("ffe3ed"))
	if world.director.difficulty != "story":
		var cursor: Vector2 = world.aim_position()
		draw_arc(cursor, 12, 0, TAU, 24, Color("a7d6ec"), 1.5, true)
		draw_line(cursor - Vector2(18, 0), cursor + Vector2(18, 0), Color("a7d6ec"), 1, true)
		draw_line(cursor - Vector2(0, 18), cursor + Vector2(0, 18), Color("a7d6ec"), 1, true)
	if world.player.dash_time > 0:
		draw_line(world.player.position - world.player.facing * 60, world.player.position, Color(1, 0.8, 0.4, 0.4), 14, true)
	draw_string(font, Vector2(48, 770), "WASD/方向键 移动    空格 冲刺    E 技能    Q/R/F 补给    C 弹型    Tab 构筑    Esc 暂停", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("91acae"))

func draw_home() -> void:
	var art_key := "home" if world.state == "menu" else "camp"
	if world.textures.has(art_key):
		draw_texture_rect(world.textures[art_key], Rect2(0, 0, 1280, 800), false, Color(0.45, 0.5, 0.6))
	else:
		# 不依赖未生成的背景：代码绘制原创灯塔剪影与灯火。
		for i in range(20):
			draw_rect(Rect2(0, i * 40, 1280, 40), Color(0.035 + i * 0.002, 0.06 + i * 0.003, 0.10 + i * 0.004))
		for i in range(3):
			var x := 100.0 + i * 185
			var top := 250.0 + i * 48
			draw_rect(Rect2(x, top, 86, 520), Color("17252f"))
			draw_colored_polygon(PackedVector2Array([Vector2(x - 15, top), Vector2(x + 43, top - 65), Vector2(x + 100, top)]), Color("21343e"))
			draw_rect(Rect2(x + 32, top + 20, 22, 48), Color("ba8e50"))
			draw_circle(Vector2(x + 43, top + 40), 48, Color(1, 0.65, 0.25, 0.04))
	for i in range(30):
		var p := Vector2(fmod(i * 137.0 + 49, 1280), fmod(i * 83.0 + 70, 780))
		draw_circle(p, 1.5 + i % 3, Color(1, 0.72, 0.35, 0.2))
	if world.state == "menu":
		draw_string(font, Vector2(75, 150), "余烬守夜人", HORIZONTAL_ALIGNMENT_LEFT, -1, 58, Color("ffdf9f"))
		draw_string(font, Vector2(80, 194), "E M B E R W A T C H", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("a7bec8"))
		var profile: Dictionary = world.data.characters[world.selected_character]
		var key := "player_" + str(profile.id)
		sprite(key if world.textures.has(key) else "player", Vector2(350, 490), 230, Color(profile.color))
		draw_arc(Vector2(350, 530), 135, 0, TAU, 64, Color(1, 0.7, 0.3, 0.25), 2)
		draw_string(font, Vector2(80, 695), "最后的火种，等待一位归人。", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("a7bec8"))
	else:
		var profile: Dictionary = world.data.characters[world.selected_character]
		var key := "player_" + str(profile.id)
		sprite(key if world.textures.has(key) else "player", Vector2(170, 500), 170, Color(profile.color))
		draw_string(font, Vector2(50, 665), "灯火不熄 · 故事仍在继续", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("a7bec8"))
	draw_string(font, Vector2(48, 770), world.version, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("7896a5"))
