extends Node2D
var world: Node
var font: Font = ThemeDB.fallback_font

func sprite(key: String, p: Vector2, size: float, color: Color) -> void:
	if world.textures.has(key):
		draw_texture_rect(world.textures[key], Rect2(p - Vector2.ONE * size / 2, Vector2.ONE * size), false)
	else:
		draw_circle(p, size / 3, color)

func _draw() -> void:
	if not is_instance_valid(world): return
	draw_rect(Rect2(0, 0, 1280, 800), Color("0c141e"))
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
		elif enemy.warning_radius > 0:
			draw_circle(enemy.warning_position, enemy.warning_radius, Color(1, 0.2, 0.3, 0.13))
			draw_arc(enemy.warning_position, enemy.warning_radius, 0, TAU, 64, Color("f99388"), 3, true)
	for gem in world.gems:
		sprite("gem", gem.p, 16, Color("64dfce"))
	for bullet in world.combat.projectiles:
		if bullet.friendly:
			sprite("bullet", bullet.p, 15, Color("ffcf86"))
		else:
			draw_circle(bullet.p, bullet.radius + 3, Color(1, 0.3, 0.5, 0.2))
			draw_circle(bullet.p, bullet.radius, Color("e75d91"))
			draw_circle(bullet.p, 3, Color("ffe3ed"))
	if world.player.dash_time > 0:
		draw_line(world.player.position - world.player.facing * 60, world.player.position, Color(1, 0.8, 0.4, 0.4), 14, true)
	draw_string(font, Vector2(48, 770), "WASD / ARROWS  MOVE     SPACE  DASH     E  EMBER NOVA     ESC  PAUSE", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("91acae"))
