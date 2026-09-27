extends SceneTree
## 四张水平帧图生成 SpriteFrames；先在 Godot 中导入 PNG。
func _initialize() -> void:
	for kind in ["player", "crawler", "runner", "brute", "caster", "boss", "player_yin", "player_suo", "archer", "bomber", "summoner", "sentinel"]:
		var frames := SpriteFrames.new()
		frames.remove_animation("default")
		for animation in {"idle":4, "walk":6, "attack":4, "hurt":2}:
			var path := "res://assets/generated/animations/%s/%s.png" % [kind, animation]
			if not ResourceLoader.exists(path): continue
			var texture: Texture2D = load(path)
			var count: int = {"idle":4, "walk":6, "attack":4, "hurt":2}[animation]
			if texture.get_width() % count != 0:
				push_warning("帧图宽度不能均分：" + path)
				continue
			frames.add_animation(animation)
			frames.set_animation_speed(animation, 8 if animation == "idle" else 12)
			frames.set_animation_loop(animation, animation in ["idle", "walk"])
			for i in range(count):
				var atlas := AtlasTexture.new()
				atlas.atlas = texture
				atlas.region = Rect2(i * texture.get_width() / count, 0, texture.get_width() / count, texture.get_height())
				frames.add_frame(animation, atlas)
		if frames.has_animation("idle"):
			DirAccess.make_dir_recursive_absolute("res://assets/animations")
			var output := "res://assets/animations/%s.tres" % kind
			if ResourceSaver.save(frames, output) != OK:
				push_error("保存失败：" + output)
				quit(1)
				return
			print("Created " + output)
	quit()
