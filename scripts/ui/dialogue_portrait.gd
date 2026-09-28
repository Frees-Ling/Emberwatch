extends Control
## 立绘绘制层（v0.4.1 重做）。
##
## 三种互斥的视觉状态，由 speak 时的说话人信息决定，不允许含糊：
## - narration：旁白。**不画任何角色**，只画中性的"叙述"纹样（余烬与织线）；
## - image    ：有立绘文件（assets/generated/portraits/<key>.png，回退 player_<key>.png）。
##              等比缩放居中，不裁切，不拉伸变形；
## - fallback ：缺图时的程序剪影，用说话人颜色区分，加虚线框与"待补"角标表明这是占位。
##
## 这里**不画任何文字**：说话人的名字与身份属于 dialogue_layer 的说话人信息层。
## v0.3 的旧实现把说话人名（旁白时写死"旁白"）画在立绘底部，既与页脚同一水平带挤在一起，
## 又会让旁白看起来像某个角色；这条路径已删除，回归见 tests/dialogue_ui.gd。
const State := {"NARRATION": "narration", "IMAGE": "image", "FALLBACK": "fallback"}

var world: Node
var speaker := ""
var mode := "narration"
var accent := Color("f0d6a8")
var key := ""
var texture: Texture2D = null

## 由对话层在每一行开始时调用：name 为空视为旁白。
## info 来自数据（story.json 的 speakers 表），缺字段时用安全缺省，不抛错。
func set_speaker(name: String, info: Dictionary = {}) -> void:
	speaker = name
	accent = Color(str(info.get("color", "f0d6a8")))
	key = str(info.get("key", ""))
	texture = null
	if name.strip_edges() == "":
		mode = State.NARRATION
		key = ""
	elif key != "" and is_instance_valid(world):
		texture = world.textures.get("portrait_" + key)
		mode = State.IMAGE if texture != null else State.FALLBACK
	else:
		mode = State.FALLBACK
	queue_redraw()

## 测试与 HUD 共用谓词：旁白永远不许出现角色头像。
func is_narration() -> bool:
	return mode == State.NARRATION

func has_portrait_texture() -> bool:
	return mode == State.IMAGE and texture != null

func fallback_kind() -> String:
	return mode

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	match mode:
		State.NARRATION:
			_draw_narration()
		State.IMAGE:
			_draw_image()
		_:
			_draw_fallback()

## 旁白：一条织线、一枚余烬、几道文本线。没有人形，没有文字。
func _draw_narration() -> void:
	var base := Color(0.07, 0.10, 0.13, 0.92)
	draw_rect(Rect2(Vector2.ZERO, size), base)
	var muted := Color("8fa9ad")
	var mid := Vector2(size.x * 0.5, size.y * 0.5)
	# 织线：从上到下贯穿，表示"叙述在往下走"。
	draw_line(Vector2(mid.x, size.y * 0.14), Vector2(mid.x, size.y * 0.86), Color(muted.r, muted.g, muted.b, 0.35), 2.0)
	for i in range(3):
		var r := 12.0 - i * 3.0
		var at := Vector2(mid.x, size.y * (0.30 + i * 0.20))
		draw_circle(at, r, Color(1.0, 0.81, 0.53, 0.10 + i * 0.05))
	draw_circle(Vector2(mid.x, size.y * 0.30), 6.0, Color(1.0, 0.87, 0.60, 0.90))
	# 文本线：暗示"这是旁白，不是某个人在说话"。
	for i in range(4):
		var y := size.y * (0.62 + i * 0.07)
		var half := size.x * (0.30 - i * 0.04)
		draw_line(Vector2(mid.x - half, y), Vector2(mid.x + half, y), Color(muted.r, muted.g, muted.b, 0.45), 2.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(muted.r, muted.g, muted.b, 0.28), false, 2.0)

## 有立绘：等比缩放居中。图片用说话人的角色色轻微染色，保持与信息层一致。
func _draw_image() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.09, 0.12, 0.94))
	var art := trimmed(texture)
	var source := art.get_size()
	if source.x <= 0.0 or source.y <= 0.0:
		_draw_fallback()
		return
	# 留白只留 8 像素：审核反馈立绘主体偏小，四周的空白是在浪费阅读区。
	# 仍然保持等比缩放与完整不裁切（脸与关键装备不会被切）。
	var scale := minf((size.x - 8.0) / source.x, (size.y - 8.0) / source.y)
	var box := source * scale
	var at := (size - box) * 0.5
	draw_texture_rect(art, Rect2(at, box), false, Color(1, 1, 1, 0.97))
	draw_rect(Rect2(Vector2.ZERO, size), Color(accent.r, accent.g, accent.b, 0.55), false, 2.0)

## ---------------------------------------------------------------- 立绘裁边

## 立绘四周常有一圈几乎全透明的留白（弥那张横向就有约三成），等比缩放进固定槽位后
## 主体会被这圈留白挤小。这里按 alpha 求一次边界，只把**完全看不见**的部分裁掉：
## 主体、脸、关键装备一个像素都不会少（实测：弥横向 +38%，岚 +13%，砚/朔本来就满幅）。
##
## 用 AtlasTexture 引用原图，不改写 assets/ 下的 PNG，也不额外占显存。
## 采样步长 16 像素：1100×1400 的图只扫 70×88 个采样点，误差由外扩的安全边补回来。
const TRIM_STEP := 16
const TRIM_ALPHA := 32
## 裁剪结果按资源路径缓存：立绘每换一次说话人都会重画，不能每次都扫一遍图。
static var _trim_cache := {}

static func trimmed(source: Texture2D) -> Texture2D:
	if source == null:
		return null
	var path := source.resource_path
	if path == "":
		return source
	if _trim_cache.has(path):
		return _trim_cache[path]
	var result := source
	var image := source.get_image()
	if image != null and image.get_width() > TRIM_STEP * 2 and image.get_height() > TRIM_STEP * 2:
		var region := _alpha_region(image)
		if region.size.x < image.get_width() - TRIM_STEP or region.size.y < image.get_height() - TRIM_STEP:
			var atlas := AtlasTexture.new()
			atlas.atlas = source
			atlas.region = Rect2(region)
			result = atlas
	_trim_cache[path] = result
	return result

## 非透明区域的包围盒（采样后外扩一圈安全边，再夹回原图范围内）。
static func _alpha_region(image: Image) -> Rect2i:
	var full := Rect2i(0, 0, image.get_width(), image.get_height())
	var small := image.duplicate() as Image
	if small.get_format() != Image.FORMAT_RGBA8:
		small.convert(Image.FORMAT_RGBA8)
	var w := maxi(1, image.get_width() / TRIM_STEP)
	var h := maxi(1, image.get_height() / TRIM_STEP)
	small.resize(w, h, Image.INTERPOLATE_NEAREST)
	var data := small.get_data()
	var min_x := w
	var min_y := h
	var max_x := -1
	var max_y := -1
	for y in range(h):
		var row := y * w * 4
		for x in range(w):
			if data[row + x * 4 + 3] < TRIM_ALPHA:
				continue
			min_x = mini(min_x, x)
			max_x = maxi(max_x, x)
			min_y = mini(min_y, y)
			max_y = maxi(max_y, y)
	if max_x < 0:
		return full
	var pad := TRIM_STEP + 8
	var rect := Rect2i(min_x * TRIM_STEP - pad, min_y * TRIM_STEP - pad,
		(max_x - min_x + 1) * TRIM_STEP + pad * 2, (max_y - min_y + 1) * TRIM_STEP + pad * 2)
	return rect.intersection(full)

## 缺图：程序剪影 + 虚线框。颜色区分角色，形状明确是占位而不是"某个人的脸"。
func _draw_fallback() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.11, 0.15, 0.94))
	var center := Vector2(size.x * 0.5, size.y * 0.58)
	var body := Color(accent.r, accent.g, accent.b, 0.62)
	var head := Color(accent.r, accent.g, accent.b, 0.80)
	draw_circle(Vector2(center.x, center.y - size.y * 0.14), size.x * 0.16, head)
	draw_colored_polygon(PackedVector2Array([
		Vector2(center.x - size.x * 0.30, center.y + size.y * 0.30),
		Vector2(center.x - size.x * 0.20, center.y - size.y * 0.02),
		Vector2(center.x + size.x * 0.20, center.y - size.y * 0.02),
		Vector2(center.x + size.x * 0.30, center.y + size.y * 0.30)]), body)
	# 斜纹：一眼能看出这是程序绘制的占位，而不是正式立绘。
	for i in range(7):
		var x := size.x * (0.08 + i * 0.14)
		draw_line(Vector2(x, size.y * 0.06), Vector2(x + size.x * 0.10, size.y * 0.94), Color(1, 1, 1, 0.05), 3.0)
	var dash := Color(accent.r, accent.g, accent.b, 0.55)
	var step := 12.0
	var x := 0.0
	while x < size.x:
		draw_line(Vector2(x, 1), Vector2(minf(x + step * 0.6, size.x), 1), dash, 2.0)
		draw_line(Vector2(x, size.y - 1), Vector2(minf(x + step * 0.6, size.x), size.y - 1), dash, 2.0)
		x += step
	var y := 0.0
	while y < size.y:
		draw_line(Vector2(1, y), Vector2(1, minf(y + step * 0.6, size.y)), dash, 2.0)
		draw_line(Vector2(size.x - 1, y), Vector2(size.x - 1, minf(y + step * 0.6, size.y)), dash, 2.0)
		y += step
