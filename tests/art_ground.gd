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

## 地标（VF-05）的亮度区间。上界 0.62 拦的不是"太亮"——
## 地标全是低饱和中间调，亮一点也不像高饱和 Telegraph 那样跳出来；
## 拦的是**接地阴影**：画重了就成"洞"，会把站在上面的敌人读没
## （第一版用 0.55 近黑主体，正是这样把 GAP-13 的近黑 `archer` 吞掉的）。
##
## **本套件是这对值的权威**：`arena_view.gd` 的同名常量若与之不符，
## 地标字面量就会落在本区间之外而被判 FAIL。
const LANDMARK_ALPHA_MIN := 0.24
const LANDMARK_ALPHA_MAX := 0.62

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


## 凸性判定：相邻边叉积必须同号（允许共线的零）。
## 凹多边形在 `draw_colored_polygon` 的扇形三角化下会画出错误的填充——
## 而代码读起来毫无异常，只有实机才看得出来。这正是它值得被自动化的理由。
func _is_convex(pts: PackedVector2Array) -> bool:
	var s := 0.0
	var n := pts.size()
	for i in range(n):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		var c: Vector2 = pts[(i + 2) % n]
		var cr := (b - a).cross(c - b)
		if absf(cr) < 0.0001:
			continue
		if s == 0.0:
			s = signf(cr)
		elif signf(cr) != s:
			return false
	return true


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

	# ------------------------------------------------- 6. 大型地标（VF-05）
	## 地标与碎屑共用同一套语汇纪律，因此同一组禁令必须一起管到。
	## 另外两条是地标特有的、静态扫描管不到的东西，改为**真的把它们造出来再量**：
	##   · 凸性——`draw_colored_polygon` 按扇形三角化，凹多边形会画出错误的填充，
	##     而代码读起来毫无异常，只有实机才看得出来
	##   · 越界——地标是硬编码构图，改了 ARENA 就可能画到框外
	var dl := _func_body(code, "draw_landmarks")
	check(not dl.strip_edges().is_empty(), "能取到 draw_landmarks 函数体")
	check(_count(dl, "draw_circle") == 0, "draw_landmarks 不得画圆（危险圈语汇）")
	check(_count(dl, "draw_arc") == 0, "draw_landmarks 不得画弧（闭合圆环＝危险圈）")
	check(_count(dl, "draw_line") == 0, "draw_landmarks 不得画直线段（line Telegraph 语汇）")

	## 地标 alpha 一律写成字面量，才能被逐项校验。
	var re_poly := RegEx.new()
	re_poly.compile('"([0-9a-f]{6})", ([0-9.]+)\\)')
	var re_path := RegEx.new()
	re_path.compile('"([0-9a-f]{6})", ([0-9.]+), ([0-9.]+)\\)')
	var lm_specs := 0
	for fn in ["_contact_shadow", "_landmark_bell_footing", "_landmark_ice_pillar",
			"_landmark_pier", "_landmark_mast"]:
		var body := _func_body(code, fn)
		check(not body.strip_edges().is_empty(), "能取到 %s 函数体" % fn)
		check(_count(body, "draw_circle") == 0 and _count(body, "draw_arc") == 0
			and _count(body, "draw_line") == 0,
			"%s 不得画圆 / 弧 / 直线段（与 draw_dressing 同一套语汇纪律）" % fn)
		for m in re_poly.search_all(body):
			lm_specs += 1
			var a := float(m.get_string(2))
			check(a >= LANDMARK_ALPHA_MIN and a <= LANDMARK_ALPHA_MAX,
				"%s 的地标 alpha %f 超出 [%f, %f]" % [fn, a, LANDMARK_ALPHA_MIN, LANDMARK_ALPHA_MAX])
		for m in re_path.search_all(body):
			lm_specs += 1
			var a2 := float(m.get_string(2))
			check(a2 >= LANDMARK_ALPHA_MIN and a2 <= LANDMARK_ALPHA_MAX,
				"%s 的地标描边 alpha %f 超出 [%f, %f]" % [fn, a2, LANDMARK_ALPHA_MIN, LANDMARK_ALPHA_MAX])
	check(lm_specs >= 20, "应解析到至少 20 条地标绘制规格，实际 %d" % lm_specs)

	## 逐段变淡的栈桥：值必须是字面量数组，算式守卫看不见。
	var m_fade := RegEx.new()
	m_fade.compile('const PIER_FADE := \\[([0-9., ]+)\\]')
	var hit := m_fade.search(code)
	check(hit != null, "PIER_FADE 必须是字面量数组（算式无法被静态校验）")
	if hit != null:
		for part in hit.get_string(1).split(","):
			var v := float(part.strip_edges())
			check(v >= LANDMARK_ALPHA_MIN and v <= LANDMARK_ALPHA_MAX,
				"PIER_FADE 含越界值 %f" % v)
	check(code.contains("const LANDMARK_ALPHA_MIN") and code.contains("const LANDMARK_ALPHA_MAX"),
		"地标 alpha 区间必须声明为具名常量")

	## 顺序：地标在陈设之上、机制预警之下。
	var at_lm := draw.find("draw_landmarks()")
	check(at_lm >= 0, "_draw 必须调用 draw_landmarks()")
	check(at_lm >= 0 and at_dressing >= 0 and at_dressing < at_lm,
		"draw_landmarks() 必须在 draw_dressing() 之后（建筑压在碎屑之上）")
	check(at_lm >= 0 and at_theme >= 0 and at_lm < at_theme,
		"draw_landmarks() 必须在 draw_map_theme() 之前（§1.6 Telegraph 层级更高）")

	# ------------------------------------------- 7. 真的造出来再量：凸性与越界
	## 这一节不扫描源码，而是实例化 arena_view 并调用四个地标构造器。
	## 它们只碰 Vector2 / 成员数组，不碰 world，因此不需要场景即可运行。
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var m_arena := RegEx.new()
	m_arena.compile("const ARENA := Rect2\\(([-0-9.]+), ([-0-9.]+), ([-0-9.]+), ([-0-9.]+)\\)")
	var ma := m_arena.search(_code_only(main_src))
	check(ma != null, "能从 main.gd 解析出 ARENA（避免测试里的矩形与实现漂移）")
	var arena := Rect2()
	if ma != null:
		arena = Rect2(float(ma.get_string(1)), float(ma.get_string(2)),
			float(ma.get_string(3)), float(ma.get_string(4)))

	var view = load(VIEW_PATH).new()
	var builders := ["_landmark_bell_footing", "_landmark_ice_pillar",
		"_landmark_pier", "_landmark_mast"]
	for fn in builders:
		view._landmarks.clear()
		view.call(fn)
		var poly_count := 0
		var path_count := 0
		for item in view._landmarks:
			var pts: PackedVector2Array = item["pts"]
			if str(item["kind"]) == "poly":
				poly_count += 1
				check(pts.size() >= 3, "%s 的多边形至少要有 3 个点" % fn)
				check(_is_convex(pts),
					"%s 有凹多边形：draw_colored_polygon 按扇形三角化，凹形会画错（点集 %s）"
					% [fn, str(pts)])
			else:
				path_count += 1
				## **这条是 draw_line 禁令的真正落实处。**
				## 2 个点的 `draw_polyline` 画出来的就是一条直线段——
				## 只禁 draw_line 而放过它，等于给直线留了一个后门。
				## 折线必须真的折。
				check(pts.size() >= 3,
					"%s 有 2 点折线：那就是直线段，draw_polyline 不能成为 draw_line 的后门" % fn)
		check(poly_count > 0 and path_count > 0,
			"%s 应同时含填充多边形与折线，实际 poly=%d path=%d" % [fn, poly_count, path_count])
		if ma != null:
			for item in view._landmarks:
				var pts2: PackedVector2Array = item["pts"]
				for v in pts2:
					check(arena.has_point(v),
						"%s 有顶点越出 ARENA：%s 不在 %s 内" % [fn, str(v), str(arena)])
	view.free()

	# ------------------------------------------------- 8. 动态受光层（VF-01）
	## 受光层是**唯一**允许在地面上画大面积亮色的东西，因此它离 §1.6 最近。
	## 危险圈的判别特征是**清晰的边缘**——所以这一层必须只用无边缘的径向渐变。
	var GL_PATH := "res://scripts/systems/ground_light.gd"
	var gl_src := FileAccess.get_file_as_string(GL_PATH)
	check(not gl_src.is_empty(), "能读到受光层源码：" + GL_PATH)
	var gl_code := _code_only(gl_src)
	var gl_draw := _func_body(gl_code, "_draw")
	check(not gl_draw.strip_edges().is_empty(), "能取到受光层的 _draw 函数体")
	## 扫描范围是 `_draw` 与 `pool()` 的**并集**：禁令针对的是"这个图层会不会
	## 在地面上留下有边缘的亮形状"，而把 draw_circle 放进辅助函数里
	## 和放进 _draw 里一样糟——只扫 _draw 会漏掉它（这一版差点就这么漏了）。
	var gl_pool := _func_body(gl_code, "pool")
	check(not gl_pool.strip_edges().is_empty(), "能取到受光层的 pool 函数体")
	var gl_surface := gl_draw + "\n" + gl_pool
	check(_count(gl_surface, "draw_circle") == 0,
		"受光层不得画圆：地面上的实心亮圆就是危险圈语汇（§1.6）")
	check(_count(gl_surface, "draw_arc") == 0,
		"受光层不得画弧：亮环是最容易被误读成危险圈的形状")
	check(_count(gl_surface, "draw_line") == 0,
		"受光层不得画直线段（line Telegraph 语汇）")
	check(_count(gl_surface, "draw_texture_rect") > 0,
		"受光层应通过径向渐变贴图铺光，而不是画几何形状")
	# 半径与视野同源：炼狱的暗幕与这团暖光是同一盏灯的两面。
	check(gl_draw.contains("effective_radius"),
		"受光半径应取自 VisionSystem.effective_radius()，与暗幕同源（灰雾收紧时灯也该小）")

	## 渐变本身要**真的量**，不能扫描源码了事：这三条是"无边缘"的全部内容，
	## 而其中一条（alpha 单调不增）是**直觉很容易搞反**的地方——
	## 若渐变往外反而更亮，画出来就是一圈**亮环**，正是 §1.6 点名的危险圈。
	var gl_script = load(GL_PATH)
	var tex: GradientTexture2D = gl_script.make_pool()
	check(tex != null, "make_pool() 能产出径向渐变贴图")
	if tex != null:
		check(tex.fill == GradientTexture2D.FILL_RADIAL,
			"光池必须是径向渐变：线性/方形填充会留下清晰的直边")
		var g: Gradient = tex.gradient
		var offsets: PackedFloat32Array = g.offsets
		var colors: PackedColorArray = g.colors
		check(offsets.size() == colors.size() and offsets.size() >= 2,
			"渐变的 offset 与 color 数量一致且至少两段")
		check(is_equal_approx(offsets[0], 0.0) and is_equal_approx(offsets[offsets.size() - 1], 1.0),
			"渐变必须覆盖 0..1，否则边缘会被截断成硬边")
		check(is_zero_approx(colors[colors.size() - 1].a),
			"渐变最外圈 alpha 必须为 0（实际 %.3f）——留一个非零值就会切出一条清晰的圆边"
			% colors[colors.size() - 1].a)
		var monotone := true
		for i in range(1, colors.size()):
			if colors[i].a > colors[i - 1].a + 0.0001:
				monotone = false
		check(monotone,
			"渐变 alpha 必须**单调不增**：往外更亮就会画出一圈亮环，即危险圈（§1.6）")

	print(("PASS" if failures == 0 else "FAIL") + ": %d art-ground checks" % checks)
	print("ART-GROUND-CLEAN: checks=%d failures=%d specs=%d" % [checks, failures, specs.size()])
	quit(0 if failures == 0 else 1)
