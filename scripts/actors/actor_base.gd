extends Node2D
## 公共实体：生命、死亡信号、碰撞半径与静态图动作表现。
signal died(actor: Node2D)
var hp := 100.0
var max_hp := 100.0
var radius := 16.0
var dead := false
var speed := 60.0
var velocity := Vector2.ZERO
var hit_flash := 0.0
var anim_time := 0.0
var attack_pose := 0.0
var sprite: Sprite2D
var visual: Node2D
var fallback_color := Color("efcf92")
var kind := "actor"
const AnimationAtlas=preload("res://scripts/systems/animation_atlas.gd")
var pose_clock := 0.0
var last_pose := ""
var cast_pose := 0.0
var interact_pose := 0.0
var animation: AnimatedSprite2D
var hit_material: ShaderMaterial

func configure(stats: Dictionary, texture: Texture2D, color: Color) -> void:
	max_hp = float(stats.get("hp", 100))
	hp = max_hp
	radius = float(stats.get("radius", 16))
	speed = float(stats.get("speed", 60))
	fallback_color = color
	visual = Node2D.new()
	add_child(visual)
	sprite = Sprite2D.new()
	sprite.texture = texture
	if texture:
		sprite.scale = Vector2.ONE * radius * 3.4 / maxf(texture.get_width(), texture.get_height())
	hit_material = ShaderMaterial.new()
	hit_material.shader = preload("res://shaders/hit_flash.gdshader")
	sprite.material = hit_material
	visual.add_child(sprite)
	# 可选 SpriteFrames 资源：idle/walk/attack/hurt 四个动画，缺失时使用程序动画。
	var path := "res://assets/animations/%s.tres" % kind
	var atlas_frames: SpriteFrames=AnimationAtlas.frames(kind)
	if atlas_frames!=null or ResourceLoader.exists(path):
		animation = AnimatedSprite2D.new()
		animation.sprite_frames = atlas_frames if atlas_frames!=null else load(path)
		animation.material = hit_material
		animation.speed_scale = 0
		visual.add_child(animation)
		sprite.hide()
		if animation.sprite_frames.has_animation("idle"):
			animation.play("idle")
		var frames := animation.sprite_frames
		if frames.has_animation("idle") and frames.get_frame_count("idle") > 0:
			var first := frames.get_frame_texture("idle", 0)
			animation.scale = Vector2.ONE * radius * 3.4 / maxf(first.get_width(), first.get_height())
	queue_redraw()

## 试点皮肤基线只存在于视觉节点，不进入续局快照。
func use_pilot_skin(texture: Texture2D) -> void:
	if not is_instance_valid(sprite):
		return
	const BASELINE := &"pilot_skin_baseline"
	if texture == null:
		if not sprite.has_meta(BASELINE):
			return
		var previous: Dictionary = sprite.get_meta(BASELINE)
		sprite.texture = previous.texture
		sprite.scale = previous.scale
		sprite.modulate = previous.modulate
		sprite.visible = previous.visible
		if is_instance_valid(animation):
			animation.visible = previous.animation_visible
		sprite.remove_meta(BASELINE)
		return
	var size := maxf(texture.get_width(), texture.get_height())
	if size <= 0.0:
		return
	if not sprite.has_meta(BASELINE):
		sprite.set_meta(BASELINE, {"texture": sprite.texture, "scale": sprite.scale,
			"modulate": sprite.modulate, "visible": sprite.visible,
			"animation_visible": is_instance_valid(animation) and animation.visible})
	sprite.texture = texture
	sprite.scale = Vector2.ONE * radius * 3.4 / size
	sprite.modulate = Color.WHITE
	sprite.show()
	if is_instance_valid(animation):
		animation.hide()
	queue_redraw()

func take_damage(amount: float) -> bool:
	return _apply_damage(amount)

func _apply_damage(amount: float, receipt: Callable = Callable()) -> bool:
	if dead or amount <= 0:
		return false
	var before := hp
	hp = maxf(0, hp - amount)
	hit_flash = 0.15
	# 死亡信号同步读取本次战报；先报告实际扣血，再发信号。
	if hp < before and receipt.is_valid():
		receipt.call(before - hp)
	if hp <= 0:
		dead = true
		died.emit(self)
	return true

## 统一冻结/还原静态图动画：主控制器在章节卡、剧情、暂停、升级与结算帧统一调用，
## 恢复模拟时还原播放速度；缺动画资源（animation 为空）时安全跳过。
## 存在的理由（v0.3.0 缺陷）：主控制器此前直接读 `actor.animation` 来做冻结，
## 而守灯灯芯等场地对象是普通 Node2D、没有该属性，暂停/剧情时每帧抛 SCRIPT ERROR。
## 因此冻结必须走这个显式接口，任何非 ActorBase 的 actors 子节点都不会被误访问。
func set_animation_frozen(frozen: bool) -> void:
	if animation == null:
		return
	animation.speed_scale = 0.0 # 帧由主循环推进，暂停时不会由节点自行播放。

func animate_tick(dt: float) -> void:
	anim_time += dt
	cast_pose=maxf(0,cast_pose-dt);interact_pose=maxf(0,interact_pose-dt)
	hit_flash = maxf(0, hit_flash - dt)
	attack_pose = maxf(0, attack_pose - dt)
	var moving := velocity.length() > 5
	visual.position.y = sin(anim_time * (12 if moving else 3)) * (2.2 if moving else 0.8)
	visual.rotation = sin(anim_time * 12) * 0.045 if moving else 0.0
	visual.scale = Vector2(1.0 + sin(anim_time * 3) * 0.025, 1.0 - sin(anim_time * 3) * 0.025)
	if attack_pose > 0:
		visual.scale = Vector2(1.12, 0.88)
	hit_material.set_shader_parameter("flash", hit_flash / 0.15)
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0
	if is_instance_valid(animation) and animation.visible:
		visual.position=Vector2.ZERO;visual.rotation=0;visual.scale=Vector2.ONE
		animation.speed_scale = 0
		animation.flip_h = sprite.flip_h
		var name := animation_name(moving)
		if animation.sprite_frames.has_animation(name) and animation.animation != name:
			animation.play(name)
			pose_clock=0;last_pose=name
		pose_clock+=dt
		var clip:=animation.animation;var count:=animation.sprite_frames.get_frame_count(clip)
		if count>0:
			var frame:=int(pose_clock*animation.sprite_frames.get_animation_speed(clip))
			animation.set_frame_and_progress(frame%count if animation.sprite_frames.get_animation_loop(clip) else mini(frame,count-1),0)
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(0, 7), 0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, radius * 0.85, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)
	if sprite and not sprite.texture and not animation:
		draw_circle(Vector2.ZERO, radius, fallback_color)
		draw_circle(Vector2(-4, -3), 2, Color("ffe9b6"))
		draw_circle(Vector2(4, -3), 2, Color("ffe9b6"))
	if hp < max_hp and not dead:
		draw_rect(Rect2(-radius, -radius - 14, radius * 2, 4), Color("412c39"))
		draw_rect(Rect2(-radius, -radius - 14, radius * 2 * hp / max_hp, 4), fallback_color)

## 子类覆写专属动作，不通过属性探测猜实体类型。
func animation_name(moving: bool) -> String:
	if dead: return "death"
	if hit_flash>0: return "hurt"
	if cast_pose>0: return "cast"
	if interact_pose>0: return "interact"
	if attack_pose>0: return "attack"
	return "walk" if moving else "idle"
