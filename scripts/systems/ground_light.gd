extends Node2D
## 动态受光层（VF-01）。
##
## **§1.5 的归属**：Floor 只负责 *Material Identity*；动态受光由
## VFX / Shader / Overlay / Decal 承担，**不得烘焙进固定 floor**。
## 这一层就是那个 Decal：画在场地（含陈设与地标）之上、角色之下——
## 光是**躺在地上**的，角色站在光里，而不是光盖在角色身上。
##
## **为什么需要它**：在此之前，玩家的提灯、爆炸与技能**都不在地面留痕**。
## 地面是一张恒定贴图，与"守夜人提着一盏灯"这件事毫无关系。
##
## **§1.6 的陷阱**：地面不得包含会被误读为「危险圈」的亮形状。
## 所以这里**不画圆、不画弧、不画任何有边缘的形状**——光池是一张
## **径向渐变贴图**，亮度到边缘渐隐为 0。危险圈的判别特征是**清晰的边缘**；
## 光池没有边缘。这条不靠作者自觉：`tests/art_ground.gd` 会断言本文件的
## `_draw` 里不出现 `draw_circle` / `draw_arc` / `draw_line`，且渐变必须是径向。
##
## **半径与 `VisionSystem` 同源**：炼狱的暗幕（`limited_vision.gdshader` 用
## `smoothstep(0.7R, R, dist)` 画出的也是一团**无边缘**的径向亮区）与这团暖光
## 是同一盏灯的两面，不该各自为政。取同一个 `effective_radius()` 之后，
## 「灰雾收紧」缩的不只是视野，那盏灯自然也跟着小——这正是它该有的样子。
##
## 位置全部读实时状态，不缓存、不逐帧分配（`_draw` 里零 new）。
const Lamp = preload("res://scripts/systems/lamp.gd")

## 提灯暖光的强度。刻意压低：它要**染**地面，不是**盖**地面——
## 一旦压过场地预警的对比度，就会把玩法信息读没（ART_BACKLOG §1.8 的判据）。
const PLAYER_ALPHA := 0.22
const LAMP_ALPHA := 0.20
const FLASH_ALPHA := 0.30
const POOL_TEX := 128

var world: Node
var _pool: GradientTexture2D


func _ready() -> void:
	_pool = make_pool()


## 重绘**自持**，不挂在主控制器的 `_physics_process` 上。
##
## 第一版把 `ground_light.queue_redraw()` 写在主控制器的物理帧里——游戏里能画，
## 但**截图里永远不出现**：`capture.gd` 与 `theme_shots.gd` 都会调用
## `game.set_physics_process(false)` 冻结场景，那一行于是从不执行。
## 而截图正是这一层唯一的验收物（ART_BACKLOG §1.8：环境层改完必须看图），
## 所以"在游戏里能跑"不够——**它必须在被冻结的场景里也画得出来**。
func _process(_dt: float) -> void:
	queue_redraw()


## 径向渐变：中心亮，到边缘渐隐为 **0**。
## 最后一段一定要落到 0——若在边缘留一个非零值，就会切出一条清晰的圆边，
## 那正是危险圈的语汇，也正是这一层最容易犯的错。
static func make_pool() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 0.72, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.62),
		Color(1, 1, 1, 0.20), Color(1, 1, 1, 0.0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = POOL_TEX
	t.height = POOL_TEX
	return t


## 在 p 处铺一团半径 radius 的光。tint 只取色相，强度由 strength 决定。
func pool(p: Vector2, radius: float, tint: Color, strength: float) -> void:
	if strength <= 0.002 or radius <= 1.0:
		return
	var c := Color(tint.r, tint.g, tint.b, clampf(strength, 0.0, 1.0))
	draw_texture_rect(_pool, Rect2(p - Vector2.ONE * radius, Vector2.ONE * radius * 2.0), false, c)


func _draw() -> void:
	if not is_instance_valid(world): return
	# 只在战场可见的状态下画；菜单/章节卡/对话层下地面根本不在画面里。
	if not (world.state in ["playing", "paused", "upgrade", "relic", "build"]): return
	if not is_instance_valid(world.player): return

	# ① 玩家提灯：始终存在的那团暖光。半径跟视野同源（见文件头）。
	var r := 240.0
	if is_instance_valid(world.vision):
		r = world.vision.effective_radius(world)
	pool(world.player.position, r * 0.80, Color(1.0, 0.84, 0.55), PLAYER_ALPHA)

	# ② 亮着的次灯：地面上留下一圈灯下暖光，与"灯下迟缓灰潮"的机制范围呼应。
	for child in world.actors.get_children():
		if child is Lamp and child.is_lit():
			pool(child.position, float(child.halo) * 0.85, Color(1.0, 0.88, 0.62), LAMP_ALPHA)

	# ③ 灯芯：守灯章节里的主灯。
	if is_instance_valid(world.beacon):
		pool(world.beacon.position, 150.0, Color(1.0, 0.86, 0.58), LAMP_ALPHA)

	# ④ 爆炸与技能的余晖。取自 `effects.rings`——那些扩张弧线是**纯表现**，
	# 不是机制预警（机制预警由场地层与敌人自己画），所以可以安全地当光源。
	# 平方衰减：一闪即收，读起来是"炸了一下"，不是"地上多了个圈"。
	if not world.effects.reduced_motion:
		for effect in world.effects.rings:
			var k: float = clampf(float(effect.life) / 0.45, 0.0, 1.0)
			pool(effect.p, maxf(40.0, float(effect.r) * 1.5), effect.color, FLASH_ALPHA * k * k)
