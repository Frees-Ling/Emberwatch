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
	draw_map_theme()
	draw_rect(world.ARENA, Color("5b797c"), false, 2)
	draw_ward_links()
	for i in range(3):
		var p := Vector2(180 + i * 460, 145)
		draw_circle(p, 7, Color("ffcf86"))
		draw_arc(p, 20, 0, TAU, 24, Color(1, 0.7, 0.3, 0.3), 2)
	for enemy in world.enemies:
		# 只画“生命周期内”的预警：残余的 warning_radius 不能再变成幽灵红圈。
		if enemy.has_line_warning():
			draw_line(enemy.position, enemy.position + enemy.aim * enemy.warning_radius, Color(1, 0.3, 0.35, 0.45), 14, true)
			draw_line(enemy.position, enemy.position + enemy.aim * enemy.warning_radius, Color("ffc197"), 2, true)
			if enemy.kind == "archer":
				for angle in [-0.44, 0.44]:
					draw_line(enemy.position, enemy.position + enemy.aim.rotated(angle) * 300, Color("89cbed"), 2, true)
		elif enemy.has_area_warning():
			# 真实落点：实心圆 + 描边，承诺"圆内会被结算"。
			draw_circle(enemy.warning_position, enemy.warning_radius, Color(1, 0.2, 0.3, 0.13))
			draw_arc(enemy.warning_position, enemy.warning_radius, 0, TAU, 64, Color("f99388"), 3, true)
		elif enemy.has_ring_warning():
			# 环射：从自身向四周发散。**不画实心圆**——那会承诺一个不存在的受击区；
			# 改用扩张环 + 放射刻度，表达"弹幕会朝各个方向出去"。
			draw_arc(enemy.position, enemy.warning_radius * 0.55, 0, TAU, 48, Color(1, 0.45, 0.45, 0.5), 2, true)
			draw_arc(enemy.position, enemy.warning_radius, 0, TAU, 48, Color(1, 0.3, 0.35, 0.3), 2, true)
			for i in range(12):
				var dir := Vector2.RIGHT.rotated(TAU * i / 12.0)
				draw_line(enemy.position + dir * enemy.warning_radius,
					enemy.position + dir * (enemy.warning_radius + 12), Color("ffc197"), 2, true)
		elif enemy.has_summon_warning():
			# 召唤：产物出现在别处，所以**不能画任何区域**。改为施法者自身的
			# 上升刻度，读作"它在施法"，而不是"这里会受伤"。
			for i in range(3):
				var t := 0.35 + 0.3 * i
				draw_arc(enemy.position, enemy.warning_radius * (1.0 - t * 0.5), 0, TAU, 24,
					Color(0.45, 0.83, 0.69, 0.55 - 0.13 * i), 2, true)
		if enemy.kind == "sentinel" and enemy.beam_flash > 0:
			draw_line(enemy.position, enemy.position + enemy.aim * 500, Color("fff3b8"), 18, true)
		if enemy.slow_time > 0:
			draw_arc(enemy.position, enemy.radius + 7, 0, TAU, 24, Color("89cbed"), 2)
	for hazard in world.encounters.hazards:
		draw_circle(hazard.p, hazard.radius, Color(0.8, 0.15, 0.3, 0.2))
		draw_arc(hazard.p, hazard.radius, 0, TAU, 40, Color("ff779d"), 3, true)
		draw_string(font, hazard.p - Vector2(24, 0), "落焰", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffbbc8"))
	for bomb in world.items.pending:
		var at: Vector2 = bomb.get("p", bomb.to)
		# 落点倒计时：实心圈随时间收紧 + 秒数，投掷物与爆炸范围都一眼可辨。
		var fuse_ratio: float = clampf(float(bomb.fuse) / maxf(0.05, float(bomb.get("fuse_total", 1.6))), 0.0, 1.0)
		draw_circle(bomb.to, 18 + 52 * (1.0 - fuse_ratio), Color(1.0, 0.6, 0.32, 0.10))
		draw_arc(bomb.to, float(bomb.radius), 0, TAU, 48, Color(1.0, 0.62, 0.35, 0.22), 2, true)
		draw_arc(bomb.to, 30 + 20 * fuse_ratio, -PI / 2, -PI / 2 + TAU * fuse_ratio, 32, Color("ff9b52"), 3, true)
		draw_string(font, bomb.to + Vector2(-14, -34), "%.1fs" % maxf(0.0, float(bomb.fuse)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffd6a8"))
		if world.textures.has("item_delayed_bomb"):
			sprite("item_delayed_bomb", at, 30, Color.WHITE)
		else:
			# 缺图回退：程序绘制的雷体与火星。
			draw_circle(at, 9, Color("3a3f46"))
			draw_circle(at, 5, Color("ff9b52"))
	for active in world.items.actives:
		if str(active.kind) == "spin":
			var progress: float = clampf(1.0 - float(active.left) / maxf(0.01, float(active.total)), 0.0, 1.0)
			draw_arc(active.p, float(active.radius), -PI / 2, -PI / 2 + TAU * progress, 64, Color(0.62, 0.9, 1.0, 0.85), 6, true)
			draw_circle(active.p, float(active.radius), Color(0.6, 0.9, 1.0, 0.10))
		elif str(active.kind) == "flare":
			draw_circle(active.p, float(active.radius), Color(1.0, 0.86, 0.55, 0.08))
			draw_arc(active.p, float(active.radius), 0, TAU, 48, Color(1.0, 0.84, 0.5, 0.4), 2, true)
			draw_circle(active.p, 8, Color("ffdf9f"))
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
		var remaining: float = clampf(float(bullet.get("life", 1.0)) / maxf(0.05, float(bullet.get("life_total", 1.0))), 0.0, 1.0)
		if bullet.friendly:
			var color := Color("ffda72") if bullet.critical else (Color("ff9b73") if bullet.pattern == "split" else (Color("a9e9e4") if bullet.pattern == "wave" else (Color("c9a6f0") if bullet.pattern == "return" else Color("ffcf86"))))
			# 剩余寿命越短越淡：让“弹丸会过期”这件事在画面上看得见。
			var fade: float = clampf(0.35 + 0.65 * remaining, 0.0, 1.0)
			draw_line(bullet.p - bullet.v.normalized() * 20, bullet.p, Color(color.r, color.g, color.b, 0.4 * fade), 7 if bullet.critical else 5, true)
			draw_circle(bullet.p, 8 if bullet.critical else 6, Color(color.r, color.g, color.b, 0.18 * fade))
			draw_circle(bullet.p, 4, Color(color.r, color.g, color.b, fade))
			draw_circle(bullet.p, 1.5, Color(1, 1, 1, fade))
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
	# 底部按键提示由战斗HUD统一绘制，避免与世界层文字重叠。

## 祭司护佑链：一条从祭司指向被护佑者的发光细线 + 被护佑者身上的护佑弧。
## 画在地面之上、敌人之下，避免盖住任何预警（预警永远是最上层的信息）。
## 减少粒子时只画线不画光点，保持"能看懂"但不闪。
func draw_ward_links() -> void:
	if not is_instance_valid(world.ward) or not world.ward.enabled():
		return
	for pair in world.ward.link_positions(world):
		var from: Vector2 = pair[0]
		var to: Vector2 = pair[1]
		draw_line(from, to, Color(0.45, 0.83, 0.69, 0.30), 5.0, true)
		draw_line(from, to, Color(0.45, 0.83, 0.69, 0.75), 1.5, true)
		if not world.effects.reduced_motion:
			# 链中点一个小光点：静止的细线在混战里很容易被忽略。
			draw_circle(from.lerp(to, 0.5), 3.0, Color(0.65, 0.95, 0.83, 0.85))
		draw_arc(to, 15.0, 0, TAU, 20, Color(0.45, 0.83, 0.69, 0.55), 2.0, true)

## 地图主题的地面与预警：冰面反光、灰潮圈（先预警后生效）、风道箭头。
func draw_map_theme() -> void:
	var theme = world.map_theme
	if not theme.active():
		return
	match theme.mechanic:
		"ice":
			for i in range(14):
				var y := 150.0 + i * 41.0
				draw_line(Vector2(60, y), Vector2(180 + (i % 5) * 190, y), Color(0.75, 0.9, 1.0, 0.07), 2, true)
			draw_rect(world.ARENA, Color(0.75, 0.9, 1.0, 0.05))
		"mire":
			for zone in theme.zones:
				var warning: bool = theme.phase == "warn"
				var color := Color(0.85, 0.8, 0.45, 0.16) if warning else Color(0.55, 0.6, 0.35, 0.22)
				draw_circle(zone.p, float(zone.radius), color)
				draw_arc(zone.p, float(zone.radius), 0, TAU, 48, Color(0.95, 0.9, 0.5, 0.5 if warning else 0.7), 3, true)
				if warning:
					draw_string(font, zone.p + Vector2(-52, 6), "灰潮将涨", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("f4e9a8"))
		"wind":
			if theme.phase == "warn" or theme.phase == "active":
				var dir: Vector2 = theme.wind_dir
				var strength := 1.0 if theme.phase == "active" else 0.5
				for i in range(5):
					var base := Vector2(200 + i * 220, 200 + (i % 3) * 160)
					var arrow := base + dir * 70 * strength
					draw_line(base, arrow, Color(0.72, 0.88, 1.0, 0.45), 3, true)
					var side: Vector2 = dir.orthogonal() * 10
					draw_colored_polygon(PackedVector2Array([arrow + dir * 12, arrow + side, arrow - side]), Color(0.72, 0.88, 1.0, 0.5))
				draw_string(font, Vector2(520, 170), "风道来袭：箭头方向即推力方向", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("cfe6ff"))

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
