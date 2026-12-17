extends RefCounted
## 运行时度量（RunMetrics，v0.6.0）：把「后期到底是谁在约束」变成可测的问题。
##
## 为什么需要它
## 出怪路径上有三个各自独立的闸门，此前**全部静默**：
##   · 软上限  main.gd 的 `enemies.size() < director.current().cap` —— 不成立就跳过，无记录
##   · 威胁预算 spawn_director.gd 的 `pool.filter(can_afford)` —— 买不起的种类被剔除，
##              池子空掉就 `return ""`，无记录
##   · 硬上限  spawn_enemy 的 `enemies.size() >= 64` —— 返回 null，无记录
## 于是「本次出怪被哪一步挡住」这个问题，代码答不出来。而 §17 要求
## 「所有重要参数修改必须有 Before/After/Evidence」——没有计数就只能盲调。
##
## 设计约束（有意为之）
##   1. **默认不落盘**。正常游玩只在内存里累加几十个整数；不写 user://、不上传。
##   2. `EMBERWATCH_METRICS=1` 只用来开启**高粒度时间序列采样**与导出；
##      基础计数始终存在（几个整数加法的开销可忽略）。
##   3. 无 UI 依赖、无存档依赖、可在固定种子下复现、可 snapshot。
##
## 口径（互斥，禁止一次尝试同时记两个失败原因）
##   一次出怪机会 → 恰好一条终止记录：
##     success / blocked_soft_cap / blocked_hard_cap / blocked_budget / blocked_quota / blocked_space / no_valid_kind
##   `enemy_count` 与 `threat_cost` 是**两个不同量纲**，不可互相比较：
##     enemy_count 单位 = 敌人实体数（受 cap 约束）
##     threat_cost 单位 = Σ COSTS（受 threat_budget 约束）
##
## 注意：**同时蓄力上限不是出怪约束**。它属于攻击调度（attack gate），
## 因此单独记在 attack_* 里，绝不出现在 spawn_blocked_* 中。

## 出怪终止原因（互斥）。
const SPAWN_SUCCESS := "success"
const SPAWN_BLOCKED_SOFT_CAP := "blocked_soft_cap"
const SPAWN_BLOCKED_HARD_CAP := "blocked_hard_cap"
const SPAWN_BLOCKED_BUDGET := "blocked_budget"
## 角色配额挡住（v0.6.0 分层）。与 budget 分开记，因为修法不同：
## 配额是"这一类同时最多几只"（改 data/spawns.json → roles.quotas），
## 预算是"这一帧还买不买得起"（改 data/difficulty.json）。混在一起就答不出该改哪个。
const SPAWN_BLOCKED_QUOTA := "blocked_quota"
const SPAWN_BLOCKED_SPACE := "blocked_space"
const SPAWN_NO_VALID_KIND := "no_valid_kind"

## 硬安全上限的**基数**。长夜纪事会在其上叠加 swarm 加成，
## 因此实际生效值以 `world.hard_enemy_cap()` 为准；这个常量是旧三幕/猎场的取值，
## 也是 `snapshot()` 在拿不到 world 时的回落值。
const HARD_CAP := 64
## 人口采样周期（秒）。固定值——不固定就没法比较两份报告。
const SAMPLE_PERIOD := 0.5
## 时间序列的环形缓冲上限（仅在 detailed 下累积）。有上限，不会无限增长。
const SAMPLE_CAP := 1024

var detailed := false

# ---- 分段身份 ----
var run_index := 0
var chapter_id := ""
var act_index := 0
var attempt_index := 1
var difficulty := "normal"
var character := ""
var seed_value := 0

# ---- 出怪 ----
var spawn_opportunities := 0
var spawn_attempts := 0
var spawn_success := 0
var spawn_blocked_soft_cap := 0
var spawn_blocked_hard_cap := 0
var spawn_blocked_budget := 0
var spawn_blocked_quota := 0
var spawn_blocked_space := 0
var spawn_no_valid_kind := 0
var spawn_by_kind: Dictionary = {}
var spawn_by_combo: Dictionary = {}
var spawn_by_source: Dictionary = {}

# ---- 人口（峰值始终记录；时间序列仅 detailed）----
var peak_enemy_count := 0
var peak_threat_cost := 0.0
var peak_projectiles := 0
var peak_windups := 0
var samples: Array = []
var _sample_timer := 0.0

# ---- 攻击调度（**不是**出怪约束）----
const ATTACK_STARTED := "started"
const ATTACK_BLOCKED_CONCURRENCY := "blocked_concurrency"
const ATTACK_BLOCKED_OTHER := "blocked_other"
var attack_started := 0
var attack_blocked_concurrency := 0
var attack_blocked_other := 0


func _init() -> void:
	detailed = OS.get_environment("EMBERWATCH_METRICS") == "1"


func reset() -> void:
	run_index += 1
	chapter_id = ""
	act_index = 0
	attempt_index = 1
	spawn_opportunities = 0
	spawn_attempts = 0
	spawn_success = 0
	spawn_blocked_soft_cap = 0
	spawn_blocked_hard_cap = 0
	spawn_blocked_budget = 0
	spawn_blocked_quota = 0
	spawn_blocked_space = 0
	spawn_no_valid_kind = 0
	spawn_by_kind.clear()
	spawn_by_combo.clear()
	spawn_by_source.clear()
	peak_enemy_count = 0
	peak_threat_cost = 0.0
	peak_projectiles = 0
	peak_windups = 0
	samples.clear()
	_sample_timer = 0.0
	attack_started = 0
	attack_blocked_concurrency = 0
	attack_blocked_other = 0


## 进入新的一章：换分段，并把尝试计数归 1。
func begin_chapter(id: String) -> void:
	chapter_id = id
	act_index = 0
	attempt_index = 1


## 同一章的重燃（死亡重开）：**不重置** run 级累计，只推进尝试序号，
## 否则「一次通过」与「重打三次」在报告里分不出来。
func begin_attempt() -> void:
	attempt_index += 1


func begin_act(index: int) -> void:
	act_index = index


## 一次出怪机会（spawn timer 到点）。机会数 ≠ 尝试数：软上限不足时
## 机会存在但没有进入决策流程。
func note_spawn_opportunity() -> void:
	spawn_opportunities += 1


## 记录一次出怪的**终止结果**。每次尝试只调用一次，保证口径互斥。
func note_spawn(source: String, outcome: String, kind: String = "", combo: String = "") -> void:
	spawn_attempts += 1
	spawn_by_source[source] = int(spawn_by_source.get(source, 0)) + 1
	match outcome:
		SPAWN_SUCCESS:
			spawn_success += 1
			if kind != "":
				spawn_by_kind[kind] = int(spawn_by_kind.get(kind, 0)) + 1
			if combo != "":
				spawn_by_combo[combo] = int(spawn_by_combo.get(combo, 0)) + 1
		SPAWN_BLOCKED_SOFT_CAP: spawn_blocked_soft_cap += 1
		SPAWN_BLOCKED_HARD_CAP: spawn_blocked_hard_cap += 1
		SPAWN_BLOCKED_BUDGET: spawn_blocked_budget += 1
		SPAWN_BLOCKED_QUOTA: spawn_blocked_quota += 1
		SPAWN_BLOCKED_SPACE: spawn_blocked_space += 1
		SPAWN_NO_VALID_KIND: spawn_no_valid_kind += 1


## 敌人希望发动特殊攻击时调用。
##
## **口径关键**：被挡住时不能每帧都记一次。敌人 `attack_timer <= 0` 却拿不到令牌时，
## 下一帧会再调一次，一直空转到成功——按调用次数统计会把「98% 被挡」这种数字
## 放大成假象（实测某格 12184 次调用 / 1200 帧 ≈ 10 次/帧，而全屏才 27 只敌人）。
## 因此由调用方用 `waited` 标志去重：**每个等待中的敌人只记一次**，
## 于是 `blocked_concurrency` 变成「当前有多少敌人在排队等令牌」的近似，而不是帧计数。
##
## outcome 必须区分「被并发上限挡住」与「其它原因（如誓言钟唱钟窗口）」——
## 只有前者才说明「攻击令牌已饱和」。
## 起手：**必须**在 begin_windup() 里调用。
##
## 为什么不计在 can_begin_attack()：那是「问许可」的地方，调用方语义并不一致——
## `bomber.gd:14` 在 110px 内**每帧**都问一次（没有 attack_timer 守卫），
## 于是「起手数」被放大到物理上不可能的值（实测某格 33.5 次/秒，而位置 1 的
## 并发上限只有 3、windup 时长 0.7~1.3 秒）。
## begin_windup() 是全部蓄力型攻击的唯一咽喉（bomber/boss/caster/archer/brute/
## charger/sentinel/summoner 都经过它），在那里计数与调用方无关。
func note_attack_started() -> void:
	attack_started += 1


## 被挡：在 can_begin_attack() 里调用，**每个等待中的敌人只记一次**
## （去重由调用方用 enemy.attack_gate_waited 保证）。
func note_attack_blocked(reason: String) -> void:
	if reason == ATTACK_BLOCKED_CONCURRENCY:
		attack_blocked_concurrency += 1
	else:
		attack_blocked_other += 1


## 尝试数由三部分**推导**，不单独累加——避免与起手/被挡的口径打架。
func attack_attempts_total() -> int:
	return attack_started + attack_blocked_concurrency + attack_blocked_other


## 真正能回答「攻击压力够不够」的指标：**实际起手的次数 / 秒**。
## attempts 会被空转放大，blocked 也同理；只有 started 是真实吞吐。
func attack_rate(seconds: float) -> float:
	return float(attack_started) / maxf(0.001, seconds)


## 人口采样。dt 由调用方给（不读时钟，便于固定种子复现）。
func sample(dt: float, world: Node) -> void:
	_sample_timer += dt
	if _sample_timer < SAMPLE_PERIOD:
		return
	_sample_timer = 0.0
	var count := 0
	var cost := 0.0
	var windups := 0
	for enemy in world.enemies:
		if enemy.dead:
			continue
		count += 1
		cost += float(world.spawner.COSTS.get(enemy.kind, 9.0)) * (1.5 if enemy.elite else 1.0)
		if enemy.phase in ["windup", "charge"]:
			windups += 1
	var projectiles: int = world.combat.projectiles.size()
	peak_enemy_count = maxi(peak_enemy_count, count)
	peak_threat_cost = maxf(peak_threat_cost, cost)
	peak_projectiles = maxi(peak_projectiles, projectiles)
	peak_windups = maxi(peak_windups, windups)
	if detailed and samples.size() < SAMPLE_CAP:
		# cap 与 budget **必须随样本一起记**：它们逐幕变化，事后无法还原。
		# 不记它们就只能拿最后一幕的 cap 去除整局平均，比例会失真。
		samples.append({
			"act": act_index, "n": count, "cost": cost,
			"proj": projectiles, "windup": windups,
			"cap": int(world.director.current().cap),
			"budget": world.spawner.threat_budget(world),
		})


## 当前这一刻的实际威胁成本与预算，供报告计算占用率。
func current_threat_cost(world: Node) -> float:
	var cost := 0.0
	for enemy in world.enemies:
		if not enemy.dead:
			cost += float(world.spawner.COSTS.get(enemy.kind, 9.0)) * (1.5 if enemy.elite else 1.0)
	return cost


## 结构化快照。报告工具读它，不读内部字段。
func snapshot(world: Node) -> Dictionary:
	var count := 0
	for enemy in world.enemies:
		if not enemy.dead:
			count += 1
	return {
		"segment": {
			"run": run_index, "chapter": chapter_id, "act": act_index,
			"attempt": attempt_index, "difficulty": difficulty,
			"character": character, "seed": seed_value,
		},
		"spawn": {
			"opportunities": spawn_opportunities,
			"attempts": spawn_attempts,
			"success": spawn_success,
			"blocked_soft_cap": spawn_blocked_soft_cap,
			"blocked_hard_cap": spawn_blocked_hard_cap,
			"blocked_budget": spawn_blocked_budget,
			"blocked_quota": spawn_blocked_quota,
			"blocked_space": spawn_blocked_space,
			"no_valid_kind": spawn_no_valid_kind,
			"by_kind": spawn_by_kind.duplicate(),
			"by_combo": spawn_by_combo.duplicate(),
			"by_source": spawn_by_source.duplicate(),
		},
		"population": {
			"enemy_count": count,
			"threat_cost": current_threat_cost(world),
			"threat_budget": world.spawner.threat_budget(world),
			"soft_cap": int(world.director.current().cap),
			"hard_cap": (world.hard_enemy_cap() if world != null and world.has_method("hard_enemy_cap") else HARD_CAP),
			"peak_enemy_count": peak_enemy_count,
			"peak_threat_cost": peak_threat_cost,
			"peak_projectiles": peak_projectiles,
			"peak_windups": peak_windups,
		},
		"attack": {
			"attempts": attack_attempts_total(),
			"started": attack_started,
			"blocked_concurrency": attack_blocked_concurrency,
			"blocked_other": attack_blocked_other,
		},
		"samples": samples.size(),
	}


## 报告用的一行摘要（只在 detailed 或显式调用时使用）。
func to_json(world: Node) -> String:
	return JSON.stringify(snapshot(world))
