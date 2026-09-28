extends SceneTree
## 地面陈设的**语汇纪律**静态守卫（§1.6 / GAP-1 / VF-02）。
##
## 为什么需要它：`scripts/systems/arena_view.gd` 的环境陈设是**纯装饰层**，
## 但它的形状语汇和玩法预警共用同一块地面。一旦陈设画出「以某点为心的闭合圆」，
## 玩家就会把它读成危险圈；画出直线段，就会读成线状预警。
##
## 这不是假设，是**已经发生过的事**：C9 的第一版陈设里
##   · `lampbase` 画了 `draw_arc(..., TAU)` 闭合圆环
##   · `frozenember` 画了暖金实心圆点（奖励物语义）
##   · `crack` / `icesheen` / `duststreak` / `reed` 全是 `draw_line` 直线段
## 而 `warning_kind == "line"` 的预警**就是一条直线**。
##
## 同一个第一版还犯了第二个错：把 §1.6 读成「整体极低 alpha」，把 alpha 压到
## 0.03–0.10，于是实机截图里**什么都看不见**——地面照样没有身份。
## 禁止的是「会被误读的语义」，不是「可见度」。所以本套件同时守两条边界：
## **形状不得进入 Telegraph 语汇**，**亮度不得低于可辨阈值**。
##
## 与 sandbox_guard.gd 同一理由：本套件只做**纯断言**，不实例化主场景、
## 不启动模拟、不碰 user://。验证规范的测试，不能自己成为风险。

const VIEW_PATH := "res://scripts/systems/arena_view.gd"
## 亮度区间。下界来自 §2.2 的判读基线（缩到 640 宽仍要能识别），
## 上界来自 §1.6（不得与 Telegraph 抢读）。两端都由**实机截图**校准过。
const ALPHA_MIN := 0.06
const ALPHA_MAX := 0.32

var checks := 0
var failures := 0
var source := ""


func _initialize() -> void:
	var Isolate = preload("res://tests/isolate_guard.gd")
	if not Isolate.require_sandbox("art_ground"):
		return
	call_deferred("run")


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)


## 逐行剔除**整行注释**后再返回，供静态守卫扫描。
##
## 为什么必须剔：本文件与 arena_view.gd 的说明里**必须写出**被禁止的标识符名字，
## 才能让下一个人知道为什么不能用。若连注释一起扫，解释本身会被判成违规，
## 作者只能删掉解释——下一个人就更可能把那个形状加回来。
## 守卫管代码，不管文档。
func _code_only(text: String) -> String:
	var kept: Array[String] = []
	for line in text.split("\n"):
		if line.strip_edges().begins_with("#"):
			continue
		kept.append(line)
	return "\n".join(kept)


## 取某个函数的函数体：从 `func <name>(` 起到下一个行首 `func ` 为止。
func _func_body(text: String, name: String) -> String:
	var lines := text.split("\n")
	var start := -1
	var out: Array[String] = []
	for i in range(lines.size()):
		var line: String = lines[i]
		if start < 0:
			if line.begins_with("func " + name + "("):
				start = i
			continue
		if line.begins_with("func "):
			break
		out.append(line)
	return "\n".join(out)


## 出现次数（纯字符串计数，避免正则转义的坑）。
func _count(haystack: String, needle: String) -> int:
	var n := 0
	var from := 0
	while true:
		var at := haystack.find(needle, from)
		if at < 0:
			return n
		n += 1
		from = at + needle.length()
	return n


## 找出所有非 `rng.` 前缀的全局随机调用——它们会绕过固定种子，
## 使陈设逐次运行就变位置（违反约束 1：确定性）。
func _global_random_calls(code: String) -> Array[String]:
	var bad: Array[String] = []
	for fn in ["randf_range(", "randi_range(", "randf(", "randi("]:
		var from := 0
		while true:
			var at := code.find(fn, from)
			if at < 0:
				break
			from = at + fn.length()
			var prefix := code.substr(maxi(0, at - 4), mini(4, at))
			if prefix == "rng.":
				continue
			bad.append(fn)
	return bad


func run() -> void:
	source = FileAccess.get_file_as_string(VIEW_PATH)
	check(not source.is_empty(), "能读到战场绘制源码：" + VIEW_PATH)
	if source.is_empty():
		print("FAIL: 0 art-ground checks (源码不可读)")
		quit(1)
		return
	var code := _code_only(source)

	# ------------------------------------------------- 1. 陈设不得占用 Telegraph 语汇
	var dressing := _func_body(code, "draw_dressing")
	check(not dressing.strip_edges().is_empty(), "能取到 draw_dressing 函数体")
	check(_count(dressing, "draw_circle") == 0,
		"draw_dressing 不得画圆：闭合圆是危险圈语汇（§1.6）")
	check(_count(dressing, "draw_arc") == 0,
		"draw_dressing 不得画弧：draw_arc(..., TAU) 就是闭合圆环，即危险圈")
	check(_count(dressing, "draw_line") == 0,
		"draw_dressing 不得画直线段：warning_kind == \"line\" 的预警就是直线，静态陈设不得与它同形")

	# 正面要求：必须留下至少两种「非 Telegraph」的绘制手段，
	# 否则上面三条可以靠「什么都不画」通过。
	check(_count(dressing, "draw_polyline") > 0,
		"draw_dressing 应使用 draw_polyline 画折线（折线不与直线预警同形）")
	check(_count(dressing, "draw_colored_polygon") > 0,
		"draw_dressing 应使用 draw_colored_polygon 画不规则多边形")

	# ------------------------------------------------- 2. 亮度必须落在可辨区间
	var re := RegEx.new()
	re.compile('"a": rng\\.randf_range\\(([0-9.]+), ([0-9.]+)\\)')
	var specs := re.search_all(code)
	check(specs.size() >= 10, "应能解析到至少 10 条陈设 alpha 规格，实际 %d" % specs.size())
	for m in specs:
		var lo := float(m.get_string(1))
		var hi := float(m.get_string(2))
		check(lo <= hi, "alpha 区间上界不得小于下界：%f > %f" % [lo, hi])
		check(lo >= ALPHA_MIN,
			"alpha 下界 %f 低于可辨阈值 %f（§2.2：缩到 640 宽仍须可辨）" % [lo, ALPHA_MIN])
		check(hi <= ALPHA_MAX,
			"alpha 上界 %f 高于 %f，会与 Telegraph 抢读（§1.6）" % [hi, ALPHA_MAX])

	# ------------------------------------------------- 3. 确定性
	check(_count(code, "rng.seed = DRESSING_SEED") == 1,
		"陈设必须用固定种子 DRESSING_SEED 且只设一次")
	var bad := _global_random_calls(_func_body(code, "ensure_dressing")
		+ _func_body(code, "_dress_plain") + _func_body(code, "_dress_frost")
		+ _func_body(code, "_dress_mire") + _func_body(code, "_dress_wind"))
	check(bad.is_empty(),
		"陈设生成不得调用全局随机（会绕过固定种子）：" + ", ".join(bad))
	# 缓存：主题未变时不得重建。`_dressing_theme` 是所有重建路径的守卫。
	var ensure := _func_body(code, "ensure_dressing")
	check(ensure.contains("_dressing_theme") and ensure.contains("return"),
		"ensure_dressing 必须在主题未变时提前返回（缓存，不得每帧重建）")

	# ------------------------------------------------- 4. 数量上限
	for entry in [["_dress_plain", 3], ["_dress_frost", 3], ["_dress_mire", 2], ["_dress_wind", 2]]:
		var body := _func_body(code, str(entry[0]))
		check(not body.strip_edges().is_empty(), "能取到 %s 函数体" % entry[0])
		var counted := _count(body, "_scatter(rng,")
		check(counted == int(entry[1]),
			"%s 应有 %d 组散布，实际 %d" % [entry[0], entry[1], counted])
		var total := 0
		for m in RegEx.create_from_string('_scatter\\(rng, (\\d+),').search_all(body):
			total += int(m.get_string(1))
		check(total <= 64, "%s 散布总数 %d 超上限 64（DRESSING_MAX）" % [entry[0], total])

	# ------------------------------------------------- 5. 绘制顺序：不得遮挡
	## 陈设必须在机制预警与敌人**之前**画。顺序错了，装饰就会盖住玩法信息。
	var draw := _func_body(code, "_draw")
	var at_dressing := draw.find("draw_dressing()")
	var at_theme := draw.find("draw_map_theme()")
	check(at_dressing >= 0, "_draw 必须调用 draw_dressing()")
	check(at_theme >= 0, "_draw 必须调用 draw_map_theme()")
	check(at_dressing >= 0 and at_theme >= 0 and at_dressing < at_theme,
		"draw_dressing() 必须在 draw_map_theme() 之前调用（§1.6 Telegraph 层级更高）")

	print(("PASS" if failures == 0 else "FAIL") + ": %d art-ground checks" % checks)
	print("ART-GROUND-CLEAN: checks=%d failures=%d specs=%d" % [checks, failures, specs.size()])
	quit(0 if failures == 0 else 1)
