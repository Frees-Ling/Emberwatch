extends RefCounted
## 难度曲线（v0.6.0）：把「随章节依次增长」做成可复算、可测试、可调数据的纯函数。
##
## 为什么需要它（v0.5.0 的查因，证据见 docs/design/难度曲线.md）：
##   1 敌人的伤害倍率在整个路线里是常数（damage_scale 只读 MODES，cycle 恒为 0）；
##   2 出怪间隔在 21 章里逐章复制的同一序列，章与章之间完全一样；
##   3 同时蓄力上限写死 2（炼狱 3），因为长夜纪事的 director.index 恒为 0；
##   4 所有恢复源之间没有共享预算，等于每次换幕白送满血。
## 这里只做「基线之上乘多少」，基线本身仍由 StageDirector.MODES 决定，
## 因此旧三幕 / 猎场 / 无尽的既有手感不会被改动。
##
## 纯函数，无副作用，不持有场景引用 —— tests/difficulty.gd 可以直接对着它断言，
## 不需要跑一场真实战斗。

const DEFAULT_PATH := "res://data/difficulty.json"

## 数据缺字段时的缺省值：全部为 1.0，也就是"什么都不改"，保证缺数据也能跑。
const FALLBACK := {
	"hp": 1.0, "damage": 1.0, "budget": 1.0, "spawn": 1.0, "elite": 0, "swarm": 1.0,
	"warning": 1.0, "recovery": 1.0, "windup_cap": 2, "surge": 1.0
}

var data: Dictionary = {}
var loaded := false

func setup(source: Dictionary) -> void:
	data = source if source is Dictionary else {}
	loaded = not data.is_empty()

## 从磁盘读；测试与主控制器共用这一条路径，避免两处各写一份解析。
func load_from(path: String = DEFAULT_PATH) -> bool:
	if not FileAccess.file_exists(path):
		push_warning("难度曲线数据缺失：%s（全部回落到 1.0，不改变现有行为）" % path)
		setup({})
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_warning("难度曲线数据格式错误：%s" % path)
		setup({})
		return false
	setup(parsed)
	return true

# ---------------------------------------------------------------- 取值

func positions() -> int:
	return maxi(1, int((data.get("chapter_curve", {}) as Dictionary).get("positions", 7)))

## 章节在路线中的位置（1 起）→ 曲线数组下标（0 起）。
## 位置超出 7 时**不回落**，而是取最后一个值：无尽模式跑到第 9 轮时压力只会停在终章水平，
## 不会因为数组越界静默变回第一章难度（那正是 v0.5.0 那类"后期变简单"的成因）。
func curve_at(key: String, position: int) -> float:
	var table: Dictionary = data.get("chapter_curve", {})
	var list = table.get(key, null)
	if not list is Array or list.is_empty():
		return float(FALLBACK.get(key, 1.0))
	var index := clampi(position - 1, 0, list.size() - 1)
	return float(list[index])

func act_profile(act_index: int) -> float:
	var shape = (data.get("act_profile", {}) as Dictionary).get("shape", [])
	if not shape is Array or shape.is_empty():
		return 1.0
	return float(shape[clampi(act_index, 0, shape.size() - 1)])

func mode_value(difficulty: String, key: String) -> float:
	var modes: Dictionary = data.get("modes", {})
	var entry = modes.get(difficulty, {})
	if entry is Dictionary and entry.has(key):
		return float(entry[key])
	return float(FALLBACK.get(key, 1.0))

# ---------------------------------------------------------------- 三层相乘

## 敌人生命 / 伤害 / 威胁预算 / 出怪间隔 的四条曲线。
##
## profile 与 surge 是"形状层"，只改这一帧的压力，不改玩家对"这一章有多难"的认知；
## chapter 是"成长层"，它才是玩家感受到的"越走越深"。
func enemy_hp_multiplier(position: int, act_index: int, difficulty: String) -> float:
	return curve_at("hp", position) * act_profile(act_index)

func enemy_damage_multiplier(position: int, act_index: int, difficulty: String) -> float:
	return curve_at("damage", position) * act_profile(act_index)

func budget_multiplier(position: int, act_index: int, difficulty: String) -> float:
	return curve_at("budget", position) * act_profile(act_index)

## 出怪间隔：压力 ∝ 1/间隔，所以 profile 与涌潮越大，间隔越小。
## 廉价小怪的**独立预算**（v0.6.0）。
##
## 与 threat budget 分开的理由是一次实测结论，不是口味：C7/C8 两轮实测显示
## 后期「加敌人无效」——威胁预算在末幕已饱和（late/nightmare 幕 6 有 101/104 次机会被挡）。
## 一个池子里昂贵单位会把廉价单位一起挤出去，于是屏幕上既没有清场规模，
## 也没有可读的压力分层。分开之后两条通道各自可调、互不挤占。
##
## 它走**自己的**章节曲线 `chapter_curve.swarm`（0.2→1.6），再乘 act_profile 与 surge。
## 不复用 budget（1.0→1.4）：那条管的是"威胁单位能花多少"，只涨 40%，
## 拿它当小怪曲线会让首章就堆满而终章只多四成——与需求方向相反（实测过一次）。
func swarm_budget_base() -> float:
	var cfg: Dictionary = data.get("swarm", {})
	return maxf(0.0, float(cfg.get("base", 9.0)))

## swarm 角色名单。取不到数据时回落到最廉价的两个种类（缺数据也能跑）。
func swarm_kinds() -> Array:
	var cfg: Dictionary = data.get("swarm", {})
	var list = cfg.get("kinds", ["crawler", "runner"])
	return list if list is Array else ["crawler", "runner"]

func swarm_hard_cap_bonus() -> int:
	var cfg: Dictionary = data.get("swarm", {})
	return mini(preload("res://scripts/systems/runtime_budget.gd").value("enemies_chronicle_bonus_max",32),maxi(0, int(cfg.get("hard_cap_bonus", 0))))

func spawn_multiplier(position: int, act_index: int, difficulty: String) -> float:
	var profile := maxf(0.2, act_profile(act_index))
	return curve_at("spawn", position) / profile

func extra_elites(position: int, act_index: int) -> int:
	return clampi(int(round(curve_at("elite", position))), 0, 4)

# ---------------------------------------------------------------- 幕内涌潮

## 幕内短周期波动。返回 {budget, spawn, phase, warn_left}。
##
##   phase: calm / warn / surge / lull
##   warn 段是"下一拍要加压"的预告，HUD 与音效据此提示；没有预告就不许加压。
func surge_state(act_elapsed: float, difficulty: String) -> Dictionary:
	var cfg: Dictionary = data.get("surge", {})
	if cfg.is_empty():
		return {"budget": 1.0, "spawn": 1.0, "phase": "calm", "warn_left": 0.0}
	var period := maxf(6.0, float(cfg.get("period", 26.0)))
	var length := clampf(float(cfg.get("length", 7.0)), 1.0, period * 0.6)
	var lull := clampf(float(cfg.get("lull", 6.0)), 0.0, period * 0.4)
	var warn := clampf(float(cfg.get("warn", 1.5)), 0.0, length)
	var scale := mode_value(difficulty, "surge")
	# 涌潮段起点：period 的整数倍处；前面 length + warn 秒属于预警。
	var t: float = maxf(0.0, act_elapsed)
	var cycle_pos: float = fmod(t, period)
	var surge_start := period - length
	if cycle_pos >= surge_start:
		return {
			"budget": 1.0 + (float(cfg.get("budget", 1.35)) - 1.0) * scale,
			"spawn": 1.0 - (1.0 - float(cfg.get("spawn", 0.82))) * scale,
			"phase": "surge", "warn_left": 0.0
		}
	if warn > 0.0 and cycle_pos >= surge_start - warn:
		return {"budget": 1.0, "spawn": 1.0, "phase": "warn", "warn_left": surge_start - cycle_pos}
	if lull > 0.0 and cycle_pos < lull:
		return {"budget": float(cfg.get("lull_budget", 0.8)), "spawn": float(cfg.get("lull_spawn", 1.15)), "phase": "lull", "warn_left": 0.0}
	return {"budget": 1.0, "spawn": 1.0, "phase": "calm", "warn_left": 0.0}

# ---------------------------------------------------------------- 公平护栏

## 预警时长：按难度缩放，然后**夹到公平线下限之上**。
## 反过来的方向（把预警压到 0.62 秒以下）在数据里也做不到，
## 因此"后期更难"永远不能通过"看不清预警"来实现。
func windup_seconds(base: float, difficulty: String) -> float:
	var floor_seconds := float((data.get("fairness", {}) as Dictionary).get("reaction_floor", 0.62))
	var scaled: float = base * mode_value(difficulty, "warning")
	return maxf(floor_seconds, scaled)

## 同时蓄力上限（长夜纪事）：难度基数 + 每 3 章 +1，硬顶 4。
func windup_cap(position: int, difficulty: String) -> int:
	var fairness: Dictionary = data.get("fairness", {})
	var hard := int(fairness.get("windup_cap_hard", 4))
	var per := maxi(1, int(fairness.get("windup_bonus_per_positions", 3)))
	var base := int(mode_value(difficulty, "windup_cap"))
	return clampi(base + int((maxi(1, position) - 1) / per), 1, hard)

## 同时蓄力上限（旧三幕 / 猎场 / 无尽）：`2 + 幕序号`，硬顶沿用同一条公平红线。
##
## **为什么不能套用 windup_cap()**：两者的"进度"口径不同。
## 旧模式没有章节曲线，`route_position()` 对它们恒返回 1（避免与 `stage.scale`
## 阶梯重复计账）——那个理由对 hp/damage/budget/spawn 都成立，
## 但**对并发上限不成立**：它跟 `stage.scale` 没有关系，是纯粹的公平护栏。
##
## 事故（BAL-013）：v0.5.0 的写法是 `2 + director.index`，三幕正好 3 幕
## （index 0/1/2），于是上限随幕从 **2 涨到 3、4**；C5 把它换成曲线时，
## 这个阶梯被 `route_position() == 1` 一起抹平成了恒定值，模式内失去了加压。
## 而 `route_position()` 的注释明写"不改既有手感"——即原意正是**保留**它。
##
## 基数是字面量 2 而不是按难度取值：旧模式的上限在 v0.5.0 本来就不随难度变，
## 恢复原样是修回归，不是调难度。炼狱是否该再加 1 是另一个问题，
## 那需要真人试玩判断，不在这里顺手改掉。
func legacy_windup_cap(stage_index: int) -> int:
	var fairness: Dictionary = data.get("fairness", {})
	var hard := int(fairness.get("windup_cap_hard", 4))
	return clampi(2 + maxi(0, stage_index), 1, hard)

# ---------------------------------------------------------------- 恢复预算

## 每幕允许的恢复总量（按最大生命的比例）。
func recovery_fraction(difficulty: String) -> float:
	var table: Dictionary = (data.get("recovery", {}) as Dictionary).get("per_act_fraction", {})
	if table.has(difficulty):
		return maxf(0.0, float(table[difficulty]))
	return float(FALLBACK.get("recovery", 1.0))

func recovery_sources() -> Array:
	return ((data.get("recovery", {}) as Dictionary).get("sources", []) as Array).duplicate()

# ---------------------------------------------------------------- 校验与报告

## 曲线自身的健康检查，供 tests/difficulty.gd 与 tools/difficulty_report.py 共用。
## 返回问题列表（空 = 通过）。这样"曲线被调平/调反"会在自检里直接报出来。
func validate() -> Array[String]:
	var issues: Array[String] = []
	if data.is_empty():
		return issues
	var table: Dictionary = data.get("chapter_curve", {})
	var n := positions()
	for key in ["hp", "damage", "budget", "spawn", "elite", "swarm"]:
		var list = table.get(key, null)
		if not list is Array:
			issues.append("chapter_curve.%s 缺失或不是数组" % key)
			continue
		if list.size() != n:
			issues.append("chapter_curve.%s 长度 %d 与 positions %d 不符" % [key, list.size(), n])
		for i in range(1, list.size()):
			var previous := float(list[i - 1])
			var current := float(list[i])
			if key == "spawn":
				if current > previous + 0.0001:
					issues.append("chapter_curve.spawn 在第 %d 位反弹（%.3f → %.3f）：出怪间隔必须单调不增" % [i + 1, previous, current])
			elif current < previous - 0.0001:
				issues.append("chapter_curve.%s 在第 %d 位回落（%.3f → %.3f）：必须单调不减" % [key, i + 1, previous, current])
	# 小怪曲线必须比 budget 陡得多，否则"后期大幅增加刷怪"会变成"开局就堆满"。
	# 实测过一次：用 budget 当小怪曲线时首章第 1 幕同屏从 6.3 翻到 12.6，终章只多 40%。
	var swarm_ratio := float(curve_at("swarm", n)) / maxf(0.0001, float(curve_at("swarm", 1)))
	var budget_ratio := float(curve_at("budget", n)) / maxf(0.0001, float(curve_at("budget", 1)))
	if swarm_ratio < budget_ratio * 2.0:
		issues.append("chapter_curve.swarm 的终章/首章比（%.2f）不足 budget 比（%.2f）的 2 倍：小怪增长不够陡，后期怪潮会退化成开局就满" % [swarm_ratio, budget_ratio])
	# 终章必须显著高于第一章，否则"依次增长"只是名义上的。
	if float(curve_at("damage", n)) < float(curve_at("damage", 1)) * 1.5:
		issues.append("chapter_curve.damage 终章/首章 不足 1.5 倍：后期压力没有真正拉开")
	# 峰谷：必须存在至少一个"比前一幕低"的谷，且峰值在收尾幕。
	var shape = (data.get("act_profile", {}) as Dictionary).get("shape", [])
	if shape is Array and shape.size() >= 3:
		var valley := false
		for i in range(1, shape.size()):
			if float(shape[i]) < float(shape[i - 1]) - 0.0001:
				valley = true
		if not valley:
			issues.append("act_profile 没有谷：一条只涨不落的曲线不构成峰谷")
		var peak_index := 0
		for i in range(1, shape.size()):
			if float(shape[i]) > float(shape[peak_index]):
				peak_index = i
		if peak_index != shape.size() - 1:
			issues.append("act_profile 的峰值不在收尾幕（在第 %d 幕）" % (peak_index + 1))
	var floor_seconds := float((data.get("fairness", {}) as Dictionary).get("reaction_floor", 0.62))
	if floor_seconds < 0.5:
		issues.append("fairness.reaction_floor %.2f 低于 0.5 秒：不公平" % floor_seconds)
	return issues
