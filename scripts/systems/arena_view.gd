extends Node2D
var world: Node
var font: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const SceneArt = preload("res://scripts/systems/scene_art.gd")
const EncounterSystem = preload("res://scripts/systems/encounter_system.gd")
const ItemSystem = preload("res://scripts/systems/item_system.gd")
const BOSS_WARNING_EDGE := Color("ffd1be")
const BOSS_WARNING_SHADE := Color(0.12, 0.03, 0.11, 0.78)
const BOSS_SUMMON_EDGE := Color("98e1cc")
const GUARD_FRAME_HALF := 31.0
const GUARD_FOG_MARGIN := 48.0
const GUARD_CORNER_SIGNS := [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]
const GUARD_FRAME_EDGE := Color("a2e9e0")
const GUARD_FRAME_SHADOW := Color("102627")

## 归一化石面坐标留在真实圆形占地内；缺图时复用，不逐帧创建顶点表。
const ROCK_FACE := [
	Vector2(-0.73, 0.12), Vector2(-0.45, -0.56), Vector2(0.12, -0.68),
	Vector2(0.62, -0.34), Vector2(0.73, 0.18), Vector2(0.34, 0.54), Vector2(-0.33, 0.60),
]
const ROCK_TOP := [Vector2(-0.45, -0.56), Vector2(0.12, -0.68), Vector2(0.62, -0.34), Vector2(0.11, -0.10), Vector2(-0.28, -0.07)]
var rock_face := PackedVector2Array(ROCK_FACE)
var rock_top := PackedVector2Array(ROCK_TOP)

func sprite(key: String, p: Vector2, size: float, color: Color) -> void:
	if world.textures.has(key):
		draw_texture_rect(world.textures[key], Rect2(p - Vector2.ONE * size / 2, Vector2.ONE * size), false, color if key.begins_with("player") else Color.WHITE)
	else:
		draw_circle(p, size / 3, color)

## ---------------------------------------------------------------- 环境陈设
##
## 为什么需要它：draw_map_theme() 只画**机制预警**（冰面线 / 浅沼圈 / 风箭头），
## 而那些全是 warn/active 态的 telegraph。主题在 idle 时——也就是大部分时间——
## 场地只剩一张共用 floor × tint，**空间身份为零**：四个主题看起来是同一个房间。
##
## 三条硬约束（都不是风格偏好，是正确性）：
##   1 **确定性**：位置由固定种子一次算出并缓存，绝不逐帧或逐次重算。
##      逐帧随机会闪烁，比没有陈设更糟。
##   2 **不得占用 Telegraph 语汇**：§1.6 禁止地面出现**容易被误读为**危险圈 /
##      目标标记 / 箭头 / 敌方弹丸 / 可交互辉光的高对比形状。
##      **口径**：禁止的是「语义」，不是「可见度」。C9 之前这里把 §1.6 读成了
##      「整体极低 alpha」，结果实机截图里**什么都看不见**——地面依旧没有身份，
##      规范也没被满足。正确做法是**保持可见，但只用非 Telegraph 的形状**：
##        · 不画闭合圆 / 闭合环（危险圈语汇：`draw_circle`、`draw_arc(..., TAU)`）
##        · 不画直线段（线状预警语汇：`warning_kind == "line"` 就是一条直线）
##        · 不用暖金实心块（奖励物 / 友方核心金语汇，§1.3）
##      改用**折线、角形、不规则多边形**，亮度落在「看得见但不喊叫」的区间。
##      该区间由 `tests/art_ground.gd` 静态守卫强制，不靠作者自觉。
##   3 **不遮挡**：在敌人与预警**之前**绘制，永远不盖住玩法信息。
##
## 数量有上限、无逐帧分配：只在主题切换时重建一次。
const DRESSING_SEED := 20261006
const DRESSING_MAX := 64
var _dressing_theme := "@none"
var _dressing: Array = []


func _scatter(rng: RandomNumberGenerator, count: int, margin: float) -> Array:
	var out: Array = []
	var a: Rect2 = world.ARENA.grow(-margin)
	for i in range(count):
		out.append(Vector2(rng.randf_range(a.position.x, a.end.x), rng.randf_range(a.position.y, a.end.y)))
	return out


func ensure_dressing() -> void:
	var theme_id: String = str(world.map_theme.id)
	if theme_id == _dressing_theme:
		return
	_dressing_theme = theme_id
	_dressing.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = DRESSING_SEED
	match theme_id:
		"frostfield": _dress_frost(rng)
		"mire": _dress_mire(rng)
		"wind": _dress_wind(rng)
		_: _dress_plain(rng)


## alpha 取值区间：**由 tests/art_ground.gd 强制**为 [0.06, 0.32]。
## 下界来自实机：C9 之前用 0.03–0.10，截图里完全看不见（§2.2 的判读基线是
## 「缩到 640 宽仍能识别」，缩一半后 2px 折线只剩 1px，对比度再折半）。
## 上界来自 §1.6：地面不得与 Telegraph 抢读，再高就开始「喊叫」。
func _dress_plain(rng: RandomNumberGenerator) -> void:
	# 灰石广场是视觉基准：旧城的碎石板（折线裂缝）、**熄灭的灯座**、**余烬积灰**。
	# 后两者是 Emberwatch 自己的名词——身份来自「这里死过灯」，不是来自花纹。
	for p in _scatter(rng, 26, 40.0):
		_dressing.append({"kind": "crack", "p": p, "r": rng.randf_range(18, 46), "rot": rng.randf_range(0, TAU), "a": rng.randf_range(0.16, 0.26)})
	for p in _scatter(rng, 8, 90.0):
		_dressing.append({"kind": "lampbase", "p": p, "r": rng.randf_range(9, 13), "rot": rng.randf_range(0, TAU), "a": rng.randf_range(0.22, 0.30)})
	for p in _scatter(rng, 14, 60.0):
		_dressing.append({"kind": "ashdrift", "p": p, "r": rng.randf_range(26, 62), "rot": rng.randf_range(0, TAU), "a": rng.randf_range(0.11, 0.18)})


func _dress_frost(rng: RandomNumberGenerator) -> void:
	# 霜原：冻裂、**被封住的余烬**、薄冰反光。淡蓝白。
	for p in _scatter(rng, 22, 40.0):
		_dressing.append({"kind": "frostcrack", "p": p, "r": rng.randf_range(24, 58), "rot": rng.randf_range(0, TAU), "a": rng.randf_range(0.18, 0.28)})
	for p in _scatter(rng, 10, 60.0):
		_dressing.append({"kind": "frozenember", "p": p, "r": rng.randf_range(5, 9), "rot": rng.randf_range(0, TAU), "a": rng.randf_range(0.24, 0.32)})
	for p in _scatter(rng, 12, 50.0):
		_dressing.append({"kind": "icesheen", "p": p, "r": rng.randf_range(40, 90), "rot": rng.randf_range(0, TAU), "a": rng.randf_range(0.09, 0.15)})


func _dress_mire(rng: RandomNumberGenerator) -> void:
	# 浅沼：湿痕、灰烬芦苇、退潮后的滞水。**刻意不画圆、不画弧**——
	# 那是机制圈（warn/active）的语汇，静态陈设用了会让玩家分不清哪个才要躲。
	for p in _scatter(rng, 18, 40.0):
		_dressing.append({"kind": "dampspot", "p": p, "r": rng.randf_range(30, 74), "rot": rng.randf_range(0, TAU), "a": rng.randf_range(0.12, 0.20)})
	for p in _scatter(rng, 20, 40.0):
		_dressing.append({"kind": "reed", "p": p, "r": rng.randf_range(10, 20), "rot": rng.randf_range(-0.5, 0.5), "a": rng.randf_range(0.22, 0.30)})


func _dress_wind(rng: RandomNumberGenerator) -> void:
	# 风道：积灰被吹出的长痕、挂布残片。长痕沿**固定**主风向（不是运行时的
	# wind_dir）——静态陈设若跟着机制转向，就会和预警箭头抢读。
	for p in _scatter(rng, 24, 40.0):
		_dressing.append({"kind": "duststreak", "p": p, "r": rng.randf_range(40, 110), "rot": 0.0, "a": rng.randf_range(0.10, 0.16)})
	for p in _scatter(rng, 8, 90.0):
		_dressing.append({"kind": "cloth", "p": p, "r": rng.randf_range(14, 24), "rot": rng.randf_range(-0.3, 0.3), "a": rng.randf_range(0.18, 0.26)})


func draw_dressing() -> void:
	for item in _dressing:
		var p: Vector2 = item["p"]
		var r: float = item["r"]
		var a: float = item["a"]
		# 语汇纪律（由 tests/art_ground.gd 静态守卫强制）：
		#   本函数内**不得出现** draw_circle / draw_arc / draw_line。
		#   前两者是「以某点为心的闭合形状」= 危险圈语汇；
		#   draw_line 是直线段 = 线状预警（warning_kind == "line"）语汇。
		#   需要「一条线」时，画**折线**或**两端收窄的多边形**。
		match str(item["kind"]):
			"crack":
				# 碎石板裂缝：折线，带两处横向偏移，因此不与直线预警同形。
				var dc := Vector2.RIGHT.rotated(float(item["rot"]))
				var nc := dc.orthogonal()
				draw_polyline(PackedVector2Array([
					p - dc * r * 0.5, p - nc * r * 0.15, p + nc * r * 0.12, p + dc * r * 0.5]),
					Color(0.46, 0.51, 0.54, a), 2, true)
			"lampbase":
				# 熄灭的灯座。**缺口角环，不是闭合圆**：6 点跨 257°，留约 100° 缺口。
				# 缺口是功能性的——闭合圆环正是 §1.6 点名禁止的危险圈。
				var lb: Array[Vector2] = []
				for k in range(6):
					lb.append(p + Vector2.RIGHT.rotated(TAU * float(k) / 7.0 + 0.4) * r)
				draw_polyline(PackedVector2Array(lb), Color(0.58, 0.49, 0.34, a), 2, true)
				# 灯座内的凹槽：四边形，不是实心圆点。
				draw_colored_polygon(PackedVector2Array([
					p + Vector2(-r * 0.30, -r * 0.12), p + Vector2(r * 0.30, -r * 0.12),
					p + Vector2(r * 0.20, r * 0.44), p + Vector2(-r * 0.20, r * 0.44)]),
					Color(0.24, 0.22, 0.19, minf(a * 1.2, 0.32)))
			"ashdrift":
				draw_colored_polygon(PackedVector2Array([
					p + Vector2(-r, 0), p + Vector2(-r * 0.3, -r * 0.34),
					p + Vector2(r * 0.5, -r * 0.22), p + Vector2(r, 0),
					p + Vector2(r * 0.4, r * 0.30), p + Vector2(-r * 0.5, r * 0.24)]),
					Color(0.40, 0.40, 0.42, a))
			"frostcrack":
				var df := Vector2.RIGHT.rotated(float(item["rot"]))
				var nf := df.orthogonal()
				draw_polyline(PackedVector2Array([p - df * r * 0.5, p - nf * r * 0.12, p + nf * r * 0.10, p + df * r * 0.5]),
					Color(0.80, 0.90, 1.0, a), 2, true)
			"frozenember":
				# 被封在冰里的余烬。**冷色棱片，不是暖金圆点**——暖金实心圆属于
				# 奖励物 / 友方核心金的语义层（§1.3），静态地面用它会让人以为可拾取。
				var se := Vector2.RIGHT.rotated(float(item["rot"]))
				var sne := se.orthogonal()
				draw_colored_polygon(PackedVector2Array([
					p + se * r, p + sne * r * 0.45, p - se * r * 0.8, p - sne * r * 0.40]),
					Color(0.60, 0.71, 0.86, a))
			"icesheen":
				# 薄冰反光：不规则四边形面片。**不用宽直线**——宽直线仍与线状预警同形。
				var d2 := Vector2.RIGHT.rotated(float(item["rot"]))
				var n2 := d2.orthogonal()
				var w2 := r * 0.40
				draw_colored_polygon(PackedVector2Array([
					p - d2 * r * 0.5 + n2 * w2 * 0.35, p + d2 * r * 0.5 + n2 * w2,
					p + d2 * r * 0.5 - n2 * w2 * 0.30, p - d2 * r * 0.5 - n2 * w2 * 0.75]),
					Color(0.78, 0.90, 1.0, a))
			"dampspot":
				var d3 := Vector2.RIGHT.rotated(float(item["rot"]))
				draw_colored_polygon(PackedVector2Array([
					p - d3 * r * 0.5, p + d3.orthogonal() * r * 0.30,
					p + d3 * r * 0.5, p - d3.orthogonal() * r * 0.30]),
					Color(0.32, 0.34, 0.28, a))
			"reed":
				# 芦苇：折断的秆，两段折线，不是一根直线。
				var rd := Vector2(float(item["rot"]) * 6.0, -r)
				draw_polyline(PackedVector2Array([p, p + rd * 0.55 + Vector2(2.0, 0), p + rd]),
					Color(0.50, 0.48, 0.35, a), 2, true)
			"duststreak":
				# 积灰被吹出的长痕：两端收窄的长条多边形，不用 draw_line。
				var hd := Vector2(r * 0.5, 0)
				var hw := Vector2(0, r * 0.09)
				draw_colored_polygon(PackedVector2Array([
					p - hd, p - hd * 0.2 + hw, p + hd * 0.6 + hw * 0.7,
					p + hd, p + hd * 0.6 - hw * 0.7, p - hd * 0.2 - hw]),
					Color(0.72, 0.78, 0.84, a))
			"cloth":
				var w := r * 0.6
				draw_colored_polygon(PackedVector2Array([
					p + Vector2(-w, -r), p + Vector2(w, -r * 0.8),
					p + Vector2(w * 0.5, r), p + Vector2(-w * 0.7, r * 0.9)]),
					Color(0.52, 0.48, 0.42, a))

## ---------------------------------------------------------------- 大型地标
##
## 为什么碎屑不够：C9 实测，20px 级碎屑在 §2.2 的判读基线（缩到 640 宽仍能识别）
## 下会降级成「地面有磨损质感」，指不出 Emberwatch 专属元素。
## 原因是**尺寸不是亮度**——再加 alpha 也撑不住 50% 缩放，还会撞 §1.6 上界。
##
## 所以这一层画的是**建筑剪影**，150–400px 级：
##   plain 断灯的钟楼基座（八角基座 + 断口 + 垂下的残索）
##   frostfield 冰封灯柱   mire 半沉栈桥   wind 倒下的风旗桅杆
##
## **两调式，不是一块黑。** 第一版把地标画成整块近黑（`171c22`，alpha 0.55），
## 由 `theme_shots` 的固定构图抓到问题：出生点旁那只 `archer` 是**全 roster
## 亮度最低**的敌人（GAP-13），站在地标上时**几乎读不出来**——
## 地标把敌人吞掉了，这比没有地标更糟。
##
## 修法是回到本项目既有的渲染语言（§1.2：硬边赛璐璐 + 有限色阶 + 左上暖金主光），
## 而不是继续在"暗到什么程度"上试：
##   · **主体**：低饱和中间调，**比地板略亮**。暗色敌人压在它上面时有对比。
##   · **接地阴影**：小块近黑，只负责"落地"，不承担体量。
##   · **受光边**：左上主光勾出轮廓，地标在 640 宽判读下靠它站住。
##
## 明度方向与碎屑一致（都比地板亮），因为 §1.6 禁的是会被误读为危险圈 /
## 目标标记 / 箭头 / 弹丸 / 可交互辉光的形状——那些全是**高饱和、发光**的；
## 低饱和的中间调建筑不属于其中任何一类。不靠色相区分，靠饱和度和形状区分。
##
## 语汇纪律与碎屑相同，且由 `tests/art_ground.gd` 一起强制：
## 只用多边形与折线，**不画闭合圆、不画直线段**——
## `draw_map_theme` 的 wind 分支画的正是「直线 + 箭镞」，
## 所以桅杆刻意做成**两端都不收尖**、断口用错落的残片而不是箭头。
##
## 位置全部**硬编码**（不用随机数）：地标是构图，构图必须可复核。
var _landmark_theme := "@none"
var _landmarks: Array = []


func _pts(raw: Array, o: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for v in raw:
		out.append(o + v)
	return out


## 所有多边形必须**凸**：`draw_colored_polygon` 按扇形三角化，凹多边形会画错。
## 因此断口、旗面这一类形状都拆成若干凸块，而不是画一个凹的整体。
func _poly(raw: Array, o: Vector2, c: String, a: float) -> void:
	_landmarks.append({"kind": "poly", "pts": _pts(raw, o), "c": c, "a": a})


func _path(raw: Array, o: Vector2, c: String, a: float, w: float) -> void:
	_landmarks.append({"kind": "path", "pts": _pts(raw, o), "c": c, "a": a, "w": w})


func ensure_landmarks() -> void:
	var theme_id: String = str(world.map_theme.id)
	if theme_id == _landmark_theme:
		return
	_landmark_theme = theme_id
	_landmarks.clear()
	match theme_id:
		"frostfield": _landmark_ice_pillar()
		"mire": _landmark_pier()
		"wind": _landmark_mast()
		_: _landmark_bell_footing()


func _contact_shadow(b: Vector2, half: float) -> void:
	# 接地阴影：小块，只负责"落地"。它的作用是让建筑**站在**地上，
	# 而不是**漂**在地上——但面积刻意压小，不承担体量。
	_poly([Vector2(-half, 4), Vector2(-half * 0.65, -8), Vector2(half * 0.65, -8), Vector2(half, 4),
		Vector2(half * 0.6, 14), Vector2(-half * 0.6, 14)], b, "0d1116", 0.34)


func _landmark_bell_footing() -> void:
	# 钟楼是断链与紧急索的来处（"十二年前剪断它的人，得自己去把它接回去"），
	# 所以广场上给它留一块看得见的遗迹。
	var b := Vector2(206, 706)
	_contact_shadow(b, 92.0)
	_poly([Vector2(-86, 0), Vector2(-70, -26), Vector2(70, -26), Vector2(86, 0)],
		b, "4b5866", 0.46)
	_poly([Vector2(-44, -26), Vector2(-34, -168), Vector2(-6, -196), Vector2(30, -184), Vector2(40, -26)],
		b, "525f6d", 0.46)
	# 受光边：只描左上亮侧，不画闭合轮廓（闭合轮廓会读成"圈"）。
	_path([Vector2(-44, -26), Vector2(-34, -168), Vector2(-6, -196)], b, "8b99a6", 0.55, 3.0)
	# 断口：两块翘起错落的残石。
	_poly([Vector2(-30, -196), Vector2(-8, -218), Vector2(6, -206), Vector2(-16, -190)], b, "454f5b", 0.46)
	_poly([Vector2(16, -186), Vector2(38, -206), Vector2(46, -190), Vector2(26, -174)], b, "454f5b", 0.46)
	# 残索：折线。直线段属于 line Telegraph 语汇。
	_path([Vector2(-2, -198), Vector2(22, -170), Vector2(8, -142), Vector2(36, -114), Vector2(24, -86)],
		b, "6a5a3c", 0.52, 3.0)
	# 上半场的塔基面：说明"这里曾经立着什么"，让上半场也有锚点。
	_poly([Vector2(-104, 0), Vector2(-72, -30), Vector2(58, -38), Vector2(104, -6),
		Vector2(76, 26), Vector2(-42, 32)], Vector2(432, 262), "3f4a56", 0.38)
	_path([Vector2(-104, 0), Vector2(-72, -30), Vector2(58, -38)], Vector2(432, 262), "79868f", 0.45, 3.0)


func _landmark_ice_pillar() -> void:
	# 一盏没有被点亮的灯，整体被冰包住并且已经倾倒。
	var b := Vector2(214, 706)
	_contact_shadow(b, 92.0)
	_poly([Vector2(-34, 0), Vector2(-24, -188), Vector2(28, -170), Vector2(22, 0)], b, "4e5d6d", 0.46)
	# 受光边带一处极小的偏折：**2 点的折线就是直线段**，而直线段属于
	# line Telegraph 语汇。折线必须真的折——这条由 art_ground 守卫量。
	_path([Vector2(-34, 0), Vector2(-29.5, -96), Vector2(-24, -188)], b, "93a4b3", 0.55, 3.0)
	_poly([Vector2(-26, -190), Vector2(-6, -214), Vector2(10, -196)], b, "46525f", 0.46)
	# 冰壳：盖住下半截。
	_poly([Vector2(-40, 0), Vector2(-31, -86), Vector2(27, -76), Vector2(36, 0)], b, "9fc4e6", 0.34)
	_path([Vector2(-40, 0), Vector2(-35.5, -44), Vector2(-31, -86)], b, "cfe4f5", 0.46, 3.0)
	# 脚下冻结的溢出。
	_poly([Vector2(-92, 0), Vector2(-58, -20), Vector2(64, -16), Vector2(96, 2),
		Vector2(40, 16), Vector2(-46, 14)], b, "8fb4d6", 0.30)
	_poly([Vector2(-96, 0), Vector2(-64, -28), Vector2(52, -34), Vector2(98, -4),
		Vector2(70, 24), Vector2(-38, 30)], Vector2(452, 258), "3d4a58", 0.38)


## 栈桥五段由近及远的 alpha。写成字面量数组，让 `tests/art_ground.gd`
## 能逐项校验它们都在 [LANDMARK_ALPHA_MIN, LANDMARK_ALPHA_MAX] 内。
const PIER_FADE := [0.46, 0.41, 0.36, 0.31, 0.26]


func _landmark_pier() -> void:
	# 灰潮退去后露出的一段栈桥：越远（越靠上）越沉进水里，因此越淡。
	var b := Vector2(206, 704)
	# 先落地，再铺板：栈桥整体压在自己的影子上。
	_poly([Vector2(-104, 6), Vector2(-88, -128), Vector2(88, -128), Vector2(104, 6)],
		b, "0d1116", 0.34)
	for i in range(5):
		var y0 := -float(i) * 30.0
		var hw := 96.0 - float(i) * 9.0
		# 逐段变淡的**字面量**，不用算式：字面量能被静态守卫逐项校验，
		# 算式（0.46 - i*0.05）不能——守卫看不见它的取值范围。
		_poly([Vector2(-hw, y0), Vector2(hw, y0),
			Vector2(hw - 8.0, y0 - 20.0), Vector2(-hw + 8.0, y0 - 20.0)], b, "48524a", PIER_FADE[i])
	# 两根断桩。
	_poly([Vector2(-124, 6), Vector2(-108, -44), Vector2(-88, -38), Vector2(-96, 8)], b, "414a43", 0.46)
	_poly([Vector2(104, 2), Vector2(120, -52), Vector2(140, -46), Vector2(130, 4)], b, "414a43", 0.46)
	# 两桩之间垂着的一段旧索：折线且带垂度，不是直线段。
	_path([Vector2(-96, -38), Vector2(-30, -18), Vector2(30, -22), Vector2(110, -44)],
		b, "6a5a3c", 0.50, 3.0)
	_poly([Vector2(-108, 0), Vector2(-70, -32), Vector2(62, -30), Vector2(108, -2),
		Vector2(66, 28), Vector2(-52, 30)], Vector2(444, 256), "363f38", 0.38)


func _landmark_mast() -> void:
	# 钟楼风道的来处：倒下的风旗桅杆。
	# **不做收尖、不做箭镞**——`draw_map_theme` 的 wind 分支画的正是"直线 + 箭镞"，
	# 地标一旦也收尖，就会和机制预警同形。断口用错落的残片代替。
	var b := Vector2(1046, 656)
	# 桅杆是躺着的，因此它的影子也沿杆身铺开，而不是缩在脚下。
	_poly([Vector2(-170, 24), Vector2(130, -50), Vector2(142, -44), Vector2(-158, 30)],
		b, "0d1116", 0.34)
	_poly([Vector2(-168, 22), Vector2(-168, -2), Vector2(128, -74), Vector2(138, -52)],
		b, "4b5866", 0.46)
	_path([Vector2(-168, -2), Vector2(-20, -33), Vector2(128, -74)], b, "8b99a6", 0.52, 3.0)
	_poly([Vector2(128, -74), Vector2(166, -84), Vector2(158, -62)], b, "414b57", 0.46)
	_poly([Vector2(120, -50), Vector2(150, -40), Vector2(134, -28)], b, "414b57", 0.46)
	# 撕开的旗面：主幅 + 两条飘裂，三块都是凸的。
	_poly([Vector2(-6, -40), Vector2(64, -76), Vector2(94, -42), Vector2(12, -12)], b, "586574", 0.46)
	_poly([Vector2(94, -42), Vector2(126, -32), Vector2(88, -26)], b, "586574", 0.46)
	_poly([Vector2(-6, -40), Vector2(10, -12), Vector2(-32, -18)], b, "586574", 0.46)
	_poly([Vector2(-100, 0), Vector2(-62, -30), Vector2(58, -34), Vector2(102, -4),
		Vector2(62, 28), Vector2(-46, 30)], Vector2(420, 254), "3a4550", 0.38)


## 地标 alpha 区间：[0.24, 0.62]。上界不是"再亮就抢读"——
## 地标全是低饱和中间调，亮一点也不会像高饱和 Telegraph 那样跳出来；
## 上界拦的是**接地阴影**：它一旦画重，就会变成"洞"，
## 把站在上面的敌人读没（这正是第一版 0.55 近黑主体犯的错）。
const LANDMARK_ALPHA_MIN := 0.24
const LANDMARK_ALPHA_MAX := 0.62

func draw_landmarks() -> void:
	for item in _landmarks:
		var pts: PackedVector2Array = item["pts"]
		var col: Color = Color(str(item["c"]))
		col.a = float(item["a"])
		if str(item["kind"]) == "poly":
			draw_colored_polygon(pts, col)
		else:
			draw_polyline(pts, col, float(item["w"]), true)


func _draw() -> void:
	if not is_instance_valid(world): return
	draw_rect(Rect2(0, 0, 1280, 800), Color("0c141e"))
	if world.state in ["menu", "camp", "dialogue", "codex", "settings"]:
		draw_home()
		return
	var tint := Color(world.director.current().tint)
	var region_art: Texture2D=preload("res://scripts/systems/scene_art.gd").region(str(world.campaign_world.entry.get("region","gate"))) if world.depth_enabled else null
	var pilot_floor: Texture2D = world.textures.get("first_watch_floor") if world.first_watch_active() else null
	if pilot_floor != null:
		for x in range(48, 1232, 256):
			for y in range(126, 730, 256):
				var size := Vector2(mini(256, 1232 - x), mini(256, 730 - y))
				var crop := Rect2(Vector2.ZERO, Vector2(pilot_floor.get_size()) * size / 256.0)
				draw_texture_rect_region(pilot_floor, Rect2(Vector2(x, y), size), crop, Color(0.75, 0.75, 0.80))
	elif region_art!=null:
		for x in range(48,1232,320):
			for y in range(126,730,320):
				var size:=Vector2(mini(320,1232-x),mini(320,730-y))
				draw_texture_rect_region(region_art,Rect2(Vector2(x,y),size),Rect2(Vector2.ZERO,Vector2(region_art.get_size())*size/320.0),Color(.58,.58,.58))
	elif world.depth_enabled and world.textures.has("depth_floor"):
		draw_texture_rect(world.textures.depth_floor,world.ARENA,false)
	elif world.textures.has("floor"):
		# 原图保留不动；每块缩到 256x256，避免 1254px 纹理产生巨大石砖。
		var texture: Texture2D = world.textures.floor
		for x in range(48, 1232, 256):
			for y in range(126, 730, 256):
				var width := minf(256, 1232 - x)
				var height := minf(256, 730 - y)
				draw_texture_rect_region(texture, Rect2(x, y, width, height), Rect2(0, 0, texture.get_width() * width / 256, texture.get_height() * height / 256), tint * Color(0.7, 0.7, 0.7))
	else:
		draw_rect(world.ARENA, Color("17252b"))
	# 环境陈设：地面之上、机制预警与敌人之下。它只提供「这是哪个地方」，
	# 不承担任何玩法信息——§36 要求 Telegraph 永远拥有更高层级。
	ensure_dressing()
	draw_dressing()
	# 地标压在碎屑之上（建筑是不透明的），但仍在地机制预警与敌人之下。
	if not world.depth_enabled or region_art==null:
		ensure_landmarks()
		draw_landmarks()
	draw_map_theme()
	# 场地实体（障碍物 / 踩踏地块 / 风险收益点）：与机制预警同一层。
	# 它们**是**玩法信息（要绕、要躲、要冒险去拿），因此必须画在陈设之上；
	# 同时压在敌人之下——§1.6：Telegraph 层级高于环境，但不得遮住实体本身。
	draw_terrain()
	draw_rect(world.ARENA, Color("5b797c"), false, 2)
	draw_ally_guard_point()
	draw_ward_links()
	for i in range(3):
		var p := Vector2(180 + i * 460, 145)
		draw_circle(p, 7, Color("ffcf86"))
		draw_arc(p, 20, 0, TAU, 24, Color(1, 0.7, 0.3, 0.3), 2)
	for enemy in world.enemies:
		# 只画“生命周期内”的预警：残余的 warning_radius 不能再变成幽灵红圈。
		# 有可用的首领计划时，只画结算所用的预警。保持在场地层，不绕开黑暗遮罩。
		if enemy.has_method("telegraph_geometry") and draw_boss_telegraph(enemy.telegraph_geometry(world)):
			pass
		elif enemy.has_line_warning():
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
		var point: Vector2 = hazard.p
		var radius := float(hazard.radius)
		draw_circle(point, radius, Color(0.8, 0.15, 0.3, 0.2))
		draw_arc(point, radius, 0.0, TAU, 40, Color("ff779d"), 3.0, true)
		preload("res://scripts/ui/icon_vocabulary.gd").paint(self, "ashfall", point, 28, Color("ff779d"))
		draw_hazard_clock(point, radius, float(hazard.delay), EncounterSystem.warning_ratio(hazard), point + Vector2(0.0, 28.0), Color("ffbbc8"))
	for bomb in world.items.pending:
		var at := ItemSystem.bomb_position(bomb)
		# 落点倒计时：实心圈随时间收紧 + 秒数，投掷物与爆炸范围都一眼可辨。
		var fuse_ratio: float = clampf(float(bomb.fuse) / maxf(0.05, float(bomb.get("fuse_total", 1.6))), 0.0, 1.0)
		draw_circle(bomb.to, 18 + 52 * (1.0 - fuse_ratio), Color(1.0, 0.6, 0.32, 0.10))
		draw_arc(bomb.to, float(bomb.radius), 0, TAU, 48, Color(1.0, 0.62, 0.35, 0.22), 2, true)
		draw_arc(bomb.to, 30 + 20 * fuse_ratio, -PI / 2, -PI / 2 + TAU * fuse_ratio, 32, Color("ff9b52"), 3, true)
		var fuse_text := ("落点 %.1fs" if float(bomb.flight) > 0.0 else "%.1fs") % maxf(0.0, float(bomb.fuse))
		draw_string(font, bomb.to + Vector2(-14, -34), fuse_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffd6a8"))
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
			if world.depth_enabled and not bullet.critical:
				color=world.weapons.react.COLORS.get(bullet.element,color)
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

## 只读共享的结算几何；不用动画脉冲，减少动态与默认设置使用同一形状。
## 区分已知撞击区（闭合实边）、弹道方向（短虚划）、延迟落点（空心虚环）和施法者（浮标）。
func draw_boss_telegraph(plan: Dictionary) -> bool:
	if plan.is_empty():
		return false
	match plan.kind:
		"charge":
			draw_charge_footprint(plan.from, plan.to, float(plan.radius))
		"fan":
			var origin: Vector2 = plan.from
			for direction: Vector2 in plan.directions:
				# 只提示发射方向，不把整条射线画成一次性受击区或承诺飞行距离。
				draw_line(origin + direction * 34.0, origin + direction * 54.0, BOSS_WARNING_EDGE, 2.5, true)
				draw_line(origin + direction * 61.0, origin + direction * 72.0, BOSS_WARNING_EDGE, 2.0, true)
		"tide":
			for zone: Dictionary in plan.zones:
				var center: Vector2 = zone.p
				var radius := float(zone.radius)
				# 此阶段尚未生成危险区：不用实填或完整圆，避免误读成已经在结算。
				for i in range(8):
					var a := TAU * float(i) / 8.0
					draw_arc(center, radius, a, a + TAU * 0.078, 6, BOSS_WARNING_EDGE, 2.5, true)
		"echo":
			# 直到施法结束才锁落点。此处只在来源头顶画双回声，不猜玩家未来站位。
			var mark: Vector2 = plan.from + Vector2(0.0, -70.0)
			for i in range(2):
				var p := mark - Vector2(0.0, float(i) * 10.0)
				draw_arc(p, 12.0, PI * 1.12, PI * 1.88, 10, BOSS_WARNING_EDGE, 2.5, true)
		"summon":
			# 召唤点不由预警承诺，施法标记也不表示伤害范围。
			var mark: Vector2 = plan.from + Vector2(0.0, -70.0)
			for i in range(3):
				var p := mark - Vector2(0.0, float(i) * 8.0)
				var half_width := 12.0 - 2.0 * i
				draw_line(p + Vector2(-half_width, 3.0), p + Vector2(0.0, -3.0), BOSS_SUMMON_EDGE, 2.5, true)
				draw_line(p + Vector2(0.0, -3.0), p + Vector2(half_width, 3.0), BOSS_SUMMON_EDGE, 2.5, true)
		_:
			return false
	return true

func draw_charge_footprint(start: Vector2, finish: Vector2, radius: float) -> void:
	var segment := finish - start
	if segment.length_squared() <= 0.0001:
		draw_arc(start, radius, 0.0, TAU, 32, BOSS_WARNING_SHADE, 6.0, true)
		draw_arc(start, radius, 0.0, TAU, 32, BOSS_WARNING_EDGE, 3.0, true)
		return
	var angle := segment.angle()
	var side := segment.normalized().orthogonal() * radius
	# 两条切线与端帽构成真实胶囊边界；留空可看见下方地物与并发预警。
	draw_charge_border(start, finish, side, radius, angle, BOSS_WARNING_SHADE, 6.0)
	draw_charge_border(start, finish, side, radius, angle, BOSS_WARNING_EDGE, 2.5)

func draw_charge_border(start: Vector2, finish: Vector2, side: Vector2, radius: float, angle: float, color: Color, width: float) -> void:
	draw_line(start + side, finish + side, color, width, true)
	draw_line(start - side, finish - side, color, width, true)
	draw_arc(start, radius, angle + PI * 0.5, angle + PI * 1.5, 24, color, width, true)
	draw_arc(finish, radius, angle - PI * 0.5, angle + PI * 0.5, 24, color, width, true)

## 指向同伴实际使用的目标点；不重算导航、不插手移动、不改变视野层。
func draw_ally_guard_point() -> void:
	if world.state != "playing" or not world.has_ally():
		return
	var guard: Dictionary = world.ally.guard_status(world)
	if guard.is_empty():
		return
	var point: Vector2 = guard.point
	if not guard_point_visible(point):
		return
	var arrived: bool = guard.arrived
	# 两种状态轮廓不同，不依赖颜色、闪烁、文字或敌人预警使用的闭合圆。
	# 去程画两处短角；抵达后四角加长，伸到同伴贴图外侧。
	var length := 13.0 if arrived else 9.0
	for sign_of_corner: Vector2 in GUARD_CORNER_SIGNS:
		if not arrived and sign_of_corner.x != sign_of_corner.y:
			continue
		var corner := point + sign_of_corner * GUARD_FRAME_HALF
		var inward_x := corner - Vector2(sign_of_corner.x * length, 0.0)
		var inward_y := corner - Vector2(0.0, sign_of_corner.y * length)
		draw_line(corner, inward_x, GUARD_FRAME_SHADOW, 5.0, true)
		draw_line(corner, inward_y, GUARD_FRAME_SHADOW, 5.0, true)
		draw_line(corner, inward_x, GUARD_FRAME_EDGE, 2.5, true)
		draw_line(corner, inward_y, GUARD_FRAME_EDGE, 2.5, true)

func guard_point_visible(point: Vector2) -> bool:
	if world.director.difficulty != "nightmare":
		return true
	if not is_instance_valid(world.vision):
		return false
	# 留出整个方角的半对角线。遮罩仍正常绘制；这里进一步禁止在未揭示位置画亮标。
	var outer_radius: float = world.vision.effective_radius(world)
	var inner_radius := outer_radius - GUARD_FOG_MARGIN
	if inner_radius > 0.0 and world.player.position.distance_squared_to(point) < inner_radius * inner_radius:
		return true
	# 只取视野系统已经传给遮罩的实效灯标（固定上限），不把装饰发光视作照明。
	for flare: Vector3 in world.vision.flare_lights:
		var lit_radius := flare.z - GUARD_FOG_MARGIN
		if lit_radius > 0.0 and point.distance_squared_to(Vector2(flare.x, flare.y)) < lit_radius * lit_radius:
			return true
	return false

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
## 场地实体（v0.6.0）：障碍物、踩踏地块、风险收益点。
##
## 语汇纪律（§1.6，与 draw_dressing 同一条，但结论相反）：
## 陈设**不得**用危险圈语汇，因为它是静态装饰；场地实体**必须**用可读的预警语汇，
## 因为它是玩法信息。所以这里刻意分两套画法：
##   · 障碍物 → **不规则石面**（碎石堆 / 冰柱 / 栈桥桩）。深度地图缺图时，
##     石面下的暗灰接地面对应实体半径，不画危险预警使用的亮色闭合圈。
##   · 踩踏地块 → warn 用**固定范围闭合环 + 内侧倒计时**（轮廓不暗示伤害范围发生变化），
##     active 用半透明填充圆，cooldown 完全不画。
##   · 风险收益点 → **菱形**（旋转 45° 的方块）+ 呼吸，与圆形的危险语汇区分开。
func draw_terrain() -> void:
	var terrain = world.map_theme.terrain
	if terrain == null or not terrain.enabled:
		return
	if world.depth_enabled and not terrain.obstacles.is_empty():
		var rubble: Texture2D = SceneArt.prop(1)
		for obstacle: Dictionary in terrain.obstacles:
			draw_depth_rock(obstacle, rubble)
	elif not world.depth_enabled:
		for item in terrain.obstacles: _draw_rubble(item.p, float(item.radius))
	for zone in terrain.hazards:
		var phase := str(zone.phase)
		if phase == "idle" or phase == "cooldown":
			continue
		var p: Vector2 = zone.p
		var r: float = float(zone.radius)
		if phase == "warn":
			var remaining := float(zone.timer)
			var total: float = terrain.hazard_warning_seconds()
			var ratio := clampf(remaining / total, 0.0, 1.0) if is_finite(total) and total > 0.0 else -1.0
			draw_circle(p, r, Color(0.85, 0.45, 0.35, 0.14))
			draw_arc(p, r, 0.0, TAU, 40, Color(0.95, 0.55, 0.4, 0.75), 3.0, true)
			draw_hazard_clock(p, r, remaining, ratio, p + Vector2(0.0, 6.0), Color("ffc9a8"))
		else:
			draw_circle(p, r, Color(0.7, 0.32, 0.3, 0.28))
			draw_arc(p, r, 0, TAU, 40, Color(0.95, 0.5, 0.4, 0.85), 3, true)
	for item in terrain.rewards:
		if bool(item.taken):
			continue
		# 菱形 + 呼吸：不画圆。圆形在本项目里已经是"危险/落点"的语汇。
		var breathe: float = 1.0 + sin(float(item.timer) * 3.4) * 0.12
		var s: float = 11.0 * breathe
		var p2: Vector2 = item.p
		draw_colored_polygon(PackedVector2Array([
			p2 + Vector2(0, -s), p2 + Vector2(s, 0), p2 + Vector2(0, s), p2 + Vector2(-s, 0)]),
			Color(0.62, 0.9, 0.8, 0.9))
		draw_polyline(PackedVector2Array([
			p2 + Vector2(0, -s), p2 + Vector2(s, 0), p2 + Vector2(0, s), p2 + Vector2(-s, 0),
			p2 + Vector2(0, -s)]), Color(0.85, 1.0, 0.95, 0.8), 1.5)
		if not world.map_theme.rewards_open():
			# 灰潮退潮时结晶沉回水里：**看得见但拿不到**，
			# 这正是"窗口"这条机制可读的关键——玩家要能预期它什么时候回来。
			draw_string(font, p2 + Vector2(-40, -18), "退潮沉底", HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
				Color(0.7, 0.85, 0.85, 0.7))

## 固定外框负责解释实际落点；内侧细弧只编码时间，两者不混用。
## 缺少总时长的旧续局仅画剩余秒数，完整功能信息不会随低动态设置消失。
func draw_hazard_clock(center: Vector2, radius: float, remaining: float, ratio: float, label_center: Vector2, color: Color) -> void:
	if not is_finite(remaining) or remaining <= 0.0:
		return
	if is_finite(ratio) and ratio > 0.0 and radius > 10.0:
		draw_arc(center, radius - 7.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(ratio, 0.0, 1.0), 32, color, 2.0, true)
	# 仅限制文字，固定外圈继续走原地面/迷雾层。
	if not guard_point_visible(label_center): return
	var text := "%.1f秒" % (ceilf(remaining * 10.0) * 0.1)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var at := label_center - Vector2(width * 0.5, 0.0)
	draw_rect(Rect2(at - Vector2(4.0, 13.0), Vector2(width + 8.0, 18.0)), Color(0.13, 0.06, 0.08, 0.8))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, color)

## 深度模式的导航直接使用同一批 p/radius；有效图集原样显示，缺图才绘制真实接地面。
func draw_depth_rock(obstacle: Dictionary, rubble: Texture2D) -> void:
	var point: Vector2 = obstacle.p
	var radius := float(obstacle.radius)
	if not point.is_finite() or not is_finite(radius) or radius <= 0.0:
		return
	if rubble != null:
		var size := radius * 2.0
		draw_texture_rect(rubble, Rect2(point - Vector2(size * 0.5, size * 0.65), Vector2(size, size * 1.1)), false)
		return
	draw_rock_fallback(point, radius)

func draw_rock_fallback(point: Vector2, radius: float) -> void:
	draw_circle(point, radius, Color(0.18, 0.20, 0.23, 0.68))
	draw_set_transform(point, 0.0, Vector2.ONE * radius)
	draw_colored_polygon(rock_face, Color("42454b"))
	draw_colored_polygon(rock_top, Color("62646a"))
	draw_line(Vector2(0.57, -0.08), Vector2(0.35, 0.08), Color("858587"), 0.035, true)
	draw_line(Vector2(0.29, 0.12), Vector2(0.10, 0.26), Color("858587"), 0.035, true)
	draw_set_transform(Vector2.ZERO)

## 障碍物的画法：不规则多边形（碎石 / 冰棱 / 桥桩的共用形状语言）。
## 用**确定性**的顶点偏移（由位置派生），因此每帧一致、不会闪烁。
func _draw_rubble(p: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	var segments := 7
	for i in range(segments):
		var angle: float = TAU * float(i) / float(segments)
		# 顶点半径由角度的确定性函数给出（不用 rng）：同一个障碍物每帧必须同形。
		var wobble: float = 0.78 + 0.22 * sin(angle * 3.0 + p.x * 0.017 + p.y * 0.011)
		points.append(p + Vector2.RIGHT.rotated(angle) * radius * wobble)
	draw_colored_polygon(points, Color(0.36, 0.38, 0.43, 0.92))
	# 左上暖金主光（§1.2）：受光边让障碍物在 640 宽判读下也站得住（§1.8）。
	var lit := PackedVector2Array()
	for i in range(points.size()):
		lit.append(points[i])
	lit.append(points[0])
	draw_polyline(lit, Color(0.78, 0.66, 0.46, 0.75), 2.0)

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
	var pilot_cover: Texture2D = world.textures.get("first_watch_cover")
	var cover: Texture2D = pilot_cover if pilot_cover != null else world.textures.get("watchfolio")
	var folio: bool = world.state == "menu" and cover != null
	if folio:
		draw_texture_rect(cover, Rect2(0, 0, 1280, 800), false)
	elif world.textures.has(art_key):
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
	if not folio:
		for i in range(30):
			var p := Vector2(fmod(i * 137.0 + 49, 1280), fmod(i * 83.0 + 70, 780))
			draw_circle(p, 1.5 + i % 3, Color(1, 0.72, 0.35, 0.2))
	if world.state == "menu":
		if pilot_cover != null:
			draw_string(font, Vector2(77, 152), "余烬守夜人", HORIZONTAL_ALIGNMENT_LEFT, -1, 58, Color(0.04, 0.06, 0.08, 0.92))
			draw_string(font, Vector2(81, 196), "E M B E R W A T C H", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color(0.04, 0.06, 0.08, 0.92))
		draw_string(font, Vector2(75, 150), "余烬守夜人", HORIZONTAL_ALIGNMENT_LEFT, -1, 58, Color("ffdf9f"))
		draw_string(font, Vector2(80, 194), "E M B E R W A T C H", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("a7bec8"))
		var profile: Dictionary = world.data.characters[world.selected_character]
		var key := "player_" + str(profile.id)
		if folio:
			# 人物落在前景水岸；给灯塔、月轮与远岸留下完整轮廓。
			if pilot_cover == null:
				sprite(key if world.textures.has(key) else "player", Vector2(195, 585), 104, Color.WHITE)
			draw_string(font, Vector2(80, 695), "最后的火种，等待一位归人。", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("dde1ce"))
		else:
			sprite(key if world.textures.has(key) else "player", Vector2(350, 490), 230, Color(profile.color))
			draw_arc(Vector2(350, 530), 135, 0, TAU, 64, Color(1, 0.7, 0.3, 0.25), 2)
			draw_string(font, Vector2(80, 695), "最后的火种，等待一位归人。", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("a7bec8"))
	else:
		var profile: Dictionary = world.data.characters[world.selected_character]
		var key := "player_" + str(profile.id)
		sprite(key if world.textures.has(key) else "player", Vector2(170, 500), 170, Color(profile.color))
		draw_string(font, Vector2(50, 665), "灯火不熄 · 故事仍在继续", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("a7bec8"))
	draw_string(font, Vector2(48, 770), world.version, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("7896a5"))
