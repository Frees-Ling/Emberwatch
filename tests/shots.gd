extends SceneTree
## 截图检查（自动部分）：加载 tests/capture.gd 产出的 v0.3.1 画面，检查尺寸、非空白、
## 关键颜色是否出现在正确位置（灯火的琥珀色、誓钟的青色、调试面板的红色边框），
## 并验证调试侧边栏没有盖住顶部 HUD 与底部按键提示。
## 说明：这是像素级自动检查，**不能替代人眼审阅**；本机没有视觉判断能力，
## 排版与中文可读性仍需人工逐张查看（见 docs/qa/测试与试玩.md）。
var checks := 0
var failures := 0

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("shots"):
		return
	call_deferred("run")
	# 看门狗：脚本错误会中断 run()，没有它测试进程会挂住。
	var guard := create_timer(90.0)
	guard.timeout.connect(func():
		push_error("FAIL: shots 测试超时")
		print("FAIL: shots 测试超时（脚本错误中断了 run()）")
		quit(1))

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func run() -> void:
	var shots := {
		"lamp": "res://docs/lamp-chain-v0.3.1.png",
		"bell": "res://docs/oath-bell-v0.3.1.png",
		"ally": "res://docs/ally-guard-v0.3.1.png",
		"debug": "res://docs/debug-sidebar-v0.3.1.png",
		"warnings": "res://docs/warning-lifecycle-v0.3.1.png",
		"debug_reset": "res://docs/debug-reset-v0.3.1.png"
	}
	var images := {}
	for key in shots:
		var path: String = shots[key]
		check(FileAccess.file_exists(path), "截图存在：" + path)
		if not FileAccess.file_exists(path):
			continue
		var bytes := FileAccess.get_file_as_bytes(path)
		var image := Image.new()
		var error: int = image.load_png_from_buffer(bytes) if bytes.size() > 0 else FAILED
		check(error == OK, "截图可解码：" + path)
		check(image.get_width() == 1280 and image.get_height() == 800, "截图分辨率 1280x800：" + path)
		images[key] = image
	check(not images.is_empty(), "至少解码到一张截图")
	if images.is_empty():
		finish()
		return
	for key in images:
		check(not_nonblank(images[key]), "画面不是空白（%s）" % key)
	# 灯链：点亮的那盏灯在 (455,430) 附近是琥珀色；充能中的一盏不应出现满亮核心色
	var lamp_image: Image = images["lamp"]
	check(count_color(lamp_image, Rect2(420, 400, 70, 60), Color("ffcf86"), 0.18) > 8, "点亮的次灯在画面里是琥珀色")
	check(count_color(lamp_image, Rect2(790, 400, 70, 60), Color("fff4d0"), 0.10) < 12, "充能中的次灯没有满亮核心")
	# 截图明确是tolling：源码此时画琥珀色而非待机青色。检查钟体和真实进度环。
	var bell_image: Image = images["bell"]
	check(count_color(bell_image, Rect2(620, 300, 40, 30), Color("42586b"), 0.08) > 20, "誓言钟窗口中钟体可见（含受光层）")
	check(count_color(bell_image, Rect2(560, 250, 160, 160), Color("ffcf86"), 0.22) > 3, "誓言钟窗口有琥珀色进度环")
	# 同伴：守护状态与 HUD 文案行（y≈86 是新增的场地/指令状态行）
	var ally_image: Image = images["ally"]
	check(count_bright(ally_image, Rect2(360, 78, 560, 22)) > 40, "HUD 场地/指令状态行有文字内容")
	# 调试侧边栏：面板红色边框存在，且顶部 HUD 区与底部提示区没有被面板覆盖
	var debug_image: Image = images["debug"]
	check(count_color(debug_image, Rect2(48, 126, 1184, 598), Color("b3323f"), 0.20) > 200, "调试面板的警示边框可见")
	check(count_color(debug_image, Rect2(0, 0, 1280, 116), Color("b3323f"), 0.20) == 0, "调试面板没有盖住顶部 HUD 条")
	check(count_color(debug_image, Rect2(0, 730, 1280, 70), Color("b3323f"), 0.20) == 0, "调试面板没有盖住底部按键提示")
	check(debug_image.get_pixel(60, 140) != debug_image.get_pixel(60, 800 - 1), "调试面板内部与底部背景可区分")
	# 预警生命周期：解析后不能有幽灵红圈。左上角（含竞技场左上边界）不允许出现预警环颜色；
	# 同时画面里必须真的有一个正在蓄力的重卫（否则这个场景没有证明力）。
	var warn_image: Image = images["warnings"]
	check(count_color(warn_image, Rect2(48, 126, 200, 130), Color("f99388"), 0.06) == 0, "左上角没有残留的幽灵预警圆环")
	check(count_color(warn_image, Rect2(470, 240, 200, 140), Color("f99388"), 0.06) > 4, "画面里确实画着一个正在预警的重卫（对照）")
	finish()

func finish() -> void:
	print(("PASS" if failures == 0 else "FAIL") + ": %d screenshot checks" % checks)
	print("SHOTS-CLEAN: checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)

## 画面不是纯色（抽样 12x8 网格，判断存在亮度差异）。
func not_nonblank(image: Image) -> bool:
	var first := image.get_pixel(8, 8)
	for x in range(0, 1280, 106):
		for y in range(0, 800, 100):
			if image.get_pixel(x, y) != first:
				return true
	return false

## 统计矩形内与目标颜色接近的像素数量（tolerance 为每通道容差）。
func count_color(image: Image, rect: Rect2, target: Color, tolerance: float) -> int:
	var total := 0
	for x in range(int(rect.position.x), int(rect.end.x), 2):
		for y in range(int(rect.position.y), int(rect.end.y), 2):
			var pixel := image.get_pixel(x, y)
			if absf(pixel.r - target.r) < tolerance and absf(pixel.g - target.g) < tolerance and absf(pixel.b - target.b) < tolerance:
				total += 1
	return total

## 统计矩形内“比背景亮”的像素（用于确认状态行确实画了字）。
func count_bright(image: Image, rect: Rect2) -> int:
	var total := 0
	for x in range(int(rect.position.x), int(rect.end.x), 2):
		for y in range(int(rect.position.y), int(rect.end.y)):
			var pixel := image.get_pixel(x, y)
			if pixel.r + pixel.g + pixel.b > 1.35:
				total += 1
	return total
