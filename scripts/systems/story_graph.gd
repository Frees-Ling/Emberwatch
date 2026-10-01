extends RefCounted
## 数据驱动的章节图：旗标、关系、选项后效、战场修正与结局判定。
##
## 状态边界（防止无限增长）：
## - flags 只接受 story.json 声明过的 id，未声明的写入被拒绝并记录问题；
## - choices / visited / log_lines 都有硬上限，超出时丢弃最旧记录；
## - pending_battle 只保存“下一个章节”的战场修正，章节开始时被消费，不会累积。
## 跨局痕迹只有声明 persist 的回响旗标会写进 story_archive，其它状态随本局结束丢弃。

signal changed
const MAX_LOG := 60
const MAX_CHOICES := 40
const MAX_VISITED := 32
const MAX_PATHS := 20000
const MAX_DEPTH := 24
const MAX_ISSUES := 64
const MAX_PENDING_ACHIEVEMENTS := 32
const KINDS := ["survive", "purge", "defend", "duel"]
## 台词预算（v0.4.1）：一行太长会让打字机变成等待，太短则撑着过场却推不动剧情。
## 46 字/秒的速度下，150 字≈3.3 秒、40 字≈0.9 秒，都在可读区间内。
const MAX_LINE_CHARS := 150
## 每个章节至少要有这么多行、其中至少这么多行是"有人在说"，避免整章只靠大段旁白推进。
const MIN_LINES := 3
const MIN_SPOKEN_LINES := 2
## 与 main.gd 的竞技场常量保持一致（只用于数据校验；tests/field.gd 会断言两处相等）。
const ARENA := Rect2(48, 126, 1184, 604)
const MAX_LAMPS := 4
const ALLY_IDS := ["mi", "lan", "yin", "suo"]
const BATTLE_KEYS := ["pool_add", "pool_remove", "enemy_hp", "enemy_damage", "extra_elite",
	"ally", "hazard", "kills_delta", "duration_delta", "beacon_hp_delta", "warden", "note",
	"lamp_charge", "lamp_add", "snuff_time", "bell_interval", "bell_break", "oath_add"]
const REWARD_KEYS := ["hp", "max_hp", "damage", "gold", "speed", "armor"]

var meta: Dictionary = {}
var chapters: Dictionary = {}
var order: Array[String] = []
## 章节 → 路线内位置（1 起）的缓存，见 position_of()。
var position_cache: Dictionary = {}
var enemy_names: Dictionary = {}
var flags: Dictionary = {}
var relations: Dictionary = {}
var choices: Array[String] = []
var visited: Array[String] = []
var log_lines: Array[Dictionary] = []
var pending_battle: Dictionary = {}
var pending_achievements: Array[String] = []
var facts: Dictionary = {"ally_alive": true}
var route := ""
var current := ""
var ending_resolved := false
var data_issues: Array[String] = []

## 关卡个性（v0.6.0，data/levels.json）：逐幕地图主题、逐幕落焰、可选祭坛。
## 单独一份数据而不是写进章节 JSON，是为了让关卡改动可以独立评审与回退（见 tools/apply_v06_levels.py）。
var levels: Dictionary = {}

func setup_levels(source: Dictionary) -> void:
	levels = (source.get("levels", {}) if source is Dictionary else {}) as Dictionary

func _init(source: Dictionary = {}, archive: RefCounted = null) -> void:
	meta = source
	for id in meta.get("flags", {}):
		flags[id] = false
	_load_enemy_names()
	# 没有传 levels 时按缺省路径自行加载：旧调用点（测试、调试台）不必逐个改。
	if FileAccess.file_exists("res://data/levels.json"):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
		if parsed is Dictionary:
			setup_levels(parsed)
	if archive and "echoes" in archive:
		for id in flags:
			if flag_persists(id) and bool(archive.echoes.get(id, false)):
				flags[id] = true

func _load_enemy_names() -> void:
	if not FileAccess.file_exists("res://data/enemies.json"):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
	if parsed is Dictionary:
		for kind in parsed:
			enemy_names[kind] = str(parsed[kind].get("name", kind))

## 路线文件在运行时读取（导出时 data/*.json 已在包内）。测试可以先加载再手工 add_chapters。
func load_routes() -> void:
	for entry in meta.get("routes", []):
		var path := str(entry.get("file", ""))
		if path == "":
			continue
		if not FileAccess.file_exists(path):
			data_issues.append("路线文件缺失：" + path)
			continue
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Array:
			add_chapters(parsed)
		else:
			data_issues.append("路线文件格式错误：" + path)

func add_chapters(source: Array) -> void:
	for chapter in source:
		if not chapter is Dictionary or not chapter.has("id"):
			data_issues.append("章节缺少 id")
			continue
		if chapters.has(chapter.id):
			data_issues.append("章节 id 重复：" + str(chapter.id))
			continue
		chapters[chapter.id] = chapter
		order.append(str(chapter.id))


## 旗标/关系写入允许字符串或数组两种写法，避免数据作者漏写方括号。
static func as_list(value: Variant) -> Array:
	if value == null:
		return []
	if value is Array:
		return value
	return [value]

# ---------------------------------------------------------------- 本局状态

func start_route(route_id: String, archive: RefCounted = null) -> String:
	route = route_id
	current = ""
	ending_resolved = false
	flags.clear()
	for id in meta.get("flags", {}):
		flags[id] = false
	relations.clear()
	for id in meta.get("relations", {}):
		relations[id] = 0
	choices.clear()
	visited.clear()
	log_lines.clear()
	pending_battle.clear()
	pending_achievements.clear()
	facts = {"ally_alive": true}
	if archive and "echoes" in archive:
		# 只还原声明为 persist 的回响；其它局内旗标不会跨局继承。
		for id in flags:
			if flag_persists(id) and bool(archive.echoes.get(id, false)):
				flags[id] = true
	begin(current_of_route(route_id))
	return current

func current_of_route(route_id: String) -> String:
	for entry in meta.get("routes", []):
		if str(entry.id) == route_id:
			return str(entry.start)
	return ""

func chapter(id: String) -> Dictionary:
	return chapters.get(id, {})

func flag_label(id: String) -> String:
	return str(meta.get("flags", {}).get(id, {}).get("label", id))

func flag_desc(id: String) -> String:
	return str(meta.get("flags", {}).get(id, {}).get("desc", ""))

func flag_persists(id: String) -> bool:
	return bool(meta.get("flags", {}).get(id, {}).get("persist", false))

## 说话人信息层的数据来源：story.json 的 speakers 表 + 本局关系值。
## 界面层（dialogue_layer / dialogue_portrait）只读这里，缺字段时用中性缺省，
## 因此"没登记过的说话人"不会借用某个已知角色的颜色或立绘。
func speaker_info(name: String) -> Dictionary:
	var entry: Dictionary = meta.get("speakers", {}).get(name, {})
	var result := {
		"key": str(entry.get("key", "")),
		"color": str(entry.get("color", "8fa9ad")),
		"role": str(entry.get("role", "身份未记录（数据里没有登记这个说话人）")),
		"known": not entry.is_empty()
	}
	var relation := str(entry.get("relation", ""))
	if relation != "" and relations.has(relation):
		var value := int(relations[relation])
		if value != 0:
			result["role"] = "%s · 关系 %+d" % [result.role, value]
	return result

## 数据里出现过的全部说话人（启动时与 speakers 表交叉校验）。
func declared_speakers() -> Array[String]:
	var result: Array[String] = []
	for id in order:
		for line in _all_lines(chapters[id]):
			var who := str(line.get("who", ""))
			if who != "" and not who in result:
				result.append(who)
	return result

## 章节里会出现给玩家看的全部台词行（开场 / 结算 / 条件变体），供校验与测试读取。
func chapter_lines(id: String) -> Array:
	return _all_lines(chapters.get(id, {}))

## 注意：不要写 `value or []`——GDScript 的 or 返回 bool（不是 Python 那样返回操作数），
## `for line in value or []` 会变成遍历 true 并抛 "Unable to iterate on object of type 'bool'"。
## 所有取值都必须显式做类型判断。
func _all_lines(entry: Dictionary) -> Array:
	var result: Array = []
	for key in ["lines", "outcome_lines"]:
		_collect_lines(entry.get(key, []), result)
	for variant in entry.get("variants", []):
		if variant is Dictionary:
			_collect_lines(variant.get("lines_add", []), result)
	# 幕间节拍也算"给玩家看的台词"：说话人登记、行长预算与阅读时长都要覆盖它们。
	for act in (entry.get("objective", {}) as Dictionary).get("acts", []):
		if not act is Dictionary:
			continue
		_collect_lines(act.get("after", []), result)
		for variant in act.get("after_if", []):
			if variant is Dictionary:
				_collect_lines(variant.get("lines_add", []), result)
	return result

func _collect_lines(source: Variant, into: Array) -> void:
	if not source is Array:
		return
	for line in source:
		if line is Dictionary:
			into.append(line)

func begin(id: String) -> void:
	current = id
	if not id in visited and visited.size() < MAX_VISITED:
		visited.append(id)
	changed.emit()

func title_of(id: String) -> String:
	var entry: Dictionary = chapter(id)
	return str(entry.get("chapter_label", "")) + " · " + str(entry.get("title", ""))

func route_meta(route_id: String = "") -> Dictionary:
	var wanted := route_id if route_id != "" else route
	for entry in meta.get("routes", []):
		if str(entry.id) == wanted:
			return entry
	return {}

func route_ids() -> Array[String]:
	var result: Array[String] = []
	for entry in meta.get("routes", []):
		result.append(str(entry.id))
	return result

func route_of(id: String) -> String:
	return str(chapters.get(id, {}).get("route", ""))

## 章节在它自己路线里的位置（1 起）。难度曲线唯一认可的"进度"口径。
##
## 为什么不用 story.order 的下标：order 是把三条路线的文件内容按顺序拼起来的，
## `find(id) % 7` 只在"每条路线恰好 7 章且连续存放"时成立；任何一条路线加到第 8 章，
## 后面两条路线的位置会整体错位成 0 起——也就是**后期被当成前期**，
## 而症状是"难度没涨"这种几乎不可能反查到索引上的表现。
##
## 这里的做法是从该路线的 start 出发，沿 next 规则（忽略条件，取所有可能分支）
## 做一次 BFS，第一次到达的距离就是位置。两条分支共享同一个位置，
## 因此"走哪条分支"不会改变难度，只有"走到第几章"会。
func position_of(id: String) -> int:
	var route_id := route_of(id)
	if route_id == "":
		return 1
	# 缓存按路线存：章节图是静态数据，第二次就直接命中，不必重走 BFS。
	if not position_cache.has(route_id):
		position_cache[route_id] = _positions_for(route_id)
	return int((position_cache[route_id] as Dictionary).get(id, 1))

## 从路线起点沿 next 规则（忽略条件，取所有可能分支）BFS 出每个章节的深度 + 1。
func _positions_for(route_id: String) -> Dictionary:
	var start := str(route_meta(route_id).get("start", ""))
	var result := {}
	if start == "" or not chapters.has(start):
		return result
	var distance := {start: 0}
	var queue: Array[String] = [start]
	var head := 0
	# 上限用 MAX_VISITED：章节图本身有环检测（validate 的 _acyclic），
	# 但这里仍然要防数据损坏导致的无限扩展。
	while head < queue.size() and distance.size() <= MAX_VISITED:
		var at: String = queue[head]
		head += 1
		for rule in chapters.get(at, {}).get("next", []):
			if not rule is Dictionary:
				continue
			var to := str(rule.get("to", ""))
			if to == "" or not chapters.has(to) or distance.has(to):
				continue
			distance[to] = int(distance[at]) + 1
			queue.append(to)
	for key in distance:
		result[key] = int(distance[key]) + 1
	return result

# ---------------------------------------------------------------- 条件与效果

func test(condition: Dictionary) -> bool:
	return matches(condition, flags, relations, choices, facts)

## 条件求值：flags / flags_any / not_flags / relations(最小值) / options / facts(相等)。
## 空条件恒为真，所以“平淡”结局不需要额外规则就能兜底。
static func matches(condition: Dictionary, state_flags: Dictionary, state_relations: Dictionary, state_options: Array, state_facts: Dictionary = {}) -> bool:
	for id in condition.get("flags", []):
		if not bool(state_flags.get(id, false)):
			return false
	for id in condition.get("not_flags", []):
		if bool(state_flags.get(id, false)):
			return false
	var any: Array = condition.get("flags_any", [])
	if not any.is_empty():
		var found := false
		for id in any:
			if bool(state_flags.get(id, false)):
				found = true
				break
		if not found:
			return false
	for id in condition.get("relations", {}):
		if int(state_relations.get(id, 0)) < int(condition.relations[id]):
			return false
	for id in condition.get("options", []):
		if not id in state_options:
			return false
	for key in condition.get("facts", {}):
		if bool(state_facts.get(key, false)) != bool(condition.facts[key]):
			return false
	return true

## 应用效果数组，返回 {rewards, battle, messages, applied}。未声明的旗标只记录不写入。
func apply(effects: Array, context: Dictionary = {}) -> Dictionary:
	var result := {"rewards": {}, "battle": {}, "messages": [], "applied": []}
	var evaluation := facts.duplicate()
	for key in context:
		evaluation[key] = context[key]
	for entry in effects:
		if not entry is Dictionary:
			continue
		if entry.has("if") and not matches(entry.if, flags, relations, choices, evaluation):
			continue
		apply_one(entry, result)
	return result

## 数据问题只保留有限条数：异常数据在反复重试时也不会让容器无限增长。
func note_issue(message: String) -> void:
	if data_issues.size() < MAX_ISSUES and not message in data_issues:
		data_issues.append(message)

func apply_one(entry: Dictionary, result: Dictionary) -> void:
	for id in as_list(entry.get("flag", [])):
		if not flags.has(id):
			note_issue("未声明的旗标：" + str(id))
			continue
		flags[id] = true
		result.applied.append(id)
		result.messages.append(flag_label(id))
	if entry.has("clear_flag"):
		for id in as_list(entry.clear_flag):
			if flags.has(id):
				flags[id] = false
	if entry.has("relation"):
		for id in entry.relation:
			if not relations.has(id):
				note_issue("未声明的关系：" + str(id))
				continue
			relations[id] = clampi(int(relations[id]) + int(entry.relation[id]), -5, 5)
	if entry.has("reward"):
		for key in entry.reward:
			if not key in REWARD_KEYS:
				note_issue("未知奖励：" + str(key))
				continue
			result.rewards[key] = float(result.rewards.get(key, 0.0)) + float(entry.reward[key])
	if entry.has("achievement"):
		# 剧情成就由数据声明，只在效果真正应用时进入待授予队列（真实事件，不看界面文案）。
		for id in as_list(entry.achievement):
			var key := str(id)
			if key != "" and not key in pending_achievements and pending_achievements.size() < MAX_PENDING_ACHIEVEMENTS:
				pending_achievements.append(key)
				result.messages.append("成就线索")
	if entry.has("battle"):
		merge_battle(result.battle, entry.battle)

func merge_battle(target: Dictionary, source: Dictionary) -> void:
	for key in source:
		if not key in BATTLE_KEYS:
			note_issue("未知战场修正：" + str(key))
			continue
		if key == "pool_add" or key == "pool_remove":
			var merged: Array = target.get(key, [])
			for value in source[key]:
				if not str(value) in merged:
					merged.append(str(value))
			target[key] = merged
		elif key == "note":
			var notes: Array = target.get("note", [])
			if not str(source.note) in notes:
				notes.append(str(source.note))
			target["note"] = notes
		else:
			target[key] = source[key]

# ---------------------------------------------------------------- 章节流程

func intro_lines(id: String) -> Array:
	var result: Array = []
	result.append_array(chapter(id).get("lines", []))
	for variant in chapter(id).get("variants", []):
		if test(variant.get("if", {})):
			result.append_array(variant.get("lines_add", []))
	return result

func variant_rewards(id: String) -> Dictionary:
	var result := {"rewards": {}, "battle": {}, "messages": [], "applied": []}
	for variant in chapter(id).get("variants", []):
		if not test(variant.get("if", {})):
			continue
		if variant.has("reward"):
			apply_one({"reward": variant.reward}, result)
		if variant.has("battle"):
			apply_one({"battle": variant.battle}, result)
	return result

## 由条件过滤后的选项：不满足前置的选项不会出现，避免“假选项”。
func options_for(id: String) -> Array:
	var result: Array = []
	for option in chapter(id).get("choice", {}).get("options", []):
		if test(option.get("if", {})):
			result.append(option)
	return result

func has_choice(id: String) -> bool:
	return not options_for(id).is_empty()

func choose(id: String, option_id: String, context: Dictionary = {}) -> Dictionary:
	var chosen: Dictionary = {}
	for option in options_for(id):
		if str(option.id) == option_id:
			chosen = option
			break
	if chosen.is_empty():
		return {}
	var outcome := apply(chosen.get("effects", []), context)
	if choices.size() < MAX_CHOICES:
		choices.append(str(chosen.id))
	if outcome.battle.size() > 0:
		merge_battle(pending_battle, outcome.battle)
	if not outcome.messages.is_empty():
		push_log("抉择：" + str(chosen.get("label", "")), outcome.messages, "choice")
	changed.emit()
	return outcome

func push_log(title: String, messages: Array, kind: String) -> void:
	log_lines.append({"kind": kind, "title": title, "items": messages.duplicate()})
	while log_lines.size() > MAX_LOG:
		log_lines.remove_at(0)

## 章节结算第一步：应用 on_clear、记录事实，返回本奖励与提示。
## 与 advance() 分开是必需的：章节末尾的抉择会改变跳转目标，先应用选项再解析下一章。
func finish_chapter(id: String, context: Dictionary = {}) -> Dictionary:
	for key in context:
		facts[key] = context[key]
	var outcome := apply(chapter(id).get("on_clear", []), context)
	if not outcome.messages.is_empty():
		push_log("章节完成：" + title_of(id), outcome.messages, "chapter")
	changed.emit()
	return outcome

## 章节结算第二步：按当前旗标解析下一章；没有下一章时结算结局。
func advance(id: String) -> Dictionary:
	var next_id := resolve_next(id)
	var result := {"next": next_id, "ending": {}}
	if next_id == "":
		result.ending = resolve_ending()
	return result

## 便捷组合（测试与文档使用）：结算 + 前进。
func complete(id: String, context: Dictionary = {}) -> Dictionary:
	var outcome := finish_chapter(id, context)
	var moved := advance(id)
	var result := {"next": moved.next, "ending": moved.ending, "rewards": outcome.rewards, "messages": outcome.messages}
	changed.emit()
	return result

func resolve_next(id: String) -> String:
	for rule in chapter(id).get("next", []):
		if test(rule.get("if", {})):
			var target := str(rule.get("to", ""))
			return target if chapters.has(target) else ""
	return ""

func resolve_ending() -> Dictionary:
	if ending_resolved:
		return {}
	var candidates: Array = []
	for ending in meta.get("endings", []):
		if str(ending.get("route", "")) != route:
			continue
		if test(ending.get("condition", {})):
			candidates.append(ending)
	if candidates.is_empty():
		for ending in meta.get("endings", []):
			if str(ending.get("route", "")) == route and str(ending.get("kind", "")) == "quiet":
				candidates.append(ending)
	if candidates.is_empty():
		for ending in meta.get("endings", []):
			if str(ending.get("route", "")) == route:
				candidates.append(ending)
				break
	if candidates.is_empty():
		return {}
	candidates.sort_custom(func(a, b): return int(a.get("priority", 0)) > int(b.get("priority", 0)))
	ending_resolved = true
	var resolved: Dictionary = candidates[0]
	if resolved.has("achievement"):
		for id in as_list(resolved.achievement):
			if not str(id) in pending_achievements and pending_achievements.size() < MAX_PENDING_ACHIEVEMENTS:
				pending_achievements.append(str(id))
	push_log("结局：" + str(resolved.get("title", "")), ledger(true), "ending")
	changed.emit()
	return resolved

## 因果线索：本局已点亮的旗标（结局页、章节图与暂停面板共用）。
func ledger(only_persist: bool = false) -> Array:
	var result: Array = []
	for id in meta.get("flags", {}):
		if not bool(flags.get(id, false)):
			continue
		if only_persist and not flag_persists(id):
			continue
		result.append({"id": id, "label": flag_label(id), "desc": flag_desc(id), "persist": flag_persists(id)})
	return result

func relation_snapshot() -> Array:
	var result: Array = []
	for id in meta.get("relations", {}):
		result.append({"id": id, "name": str(meta.relations[id].get("name", id)), "value": int(relations.get(id, 0)), "desc": str(meta.relations[id].get("desc", ""))})
	return result

## 主脚本在每次剧情状态变化后取走待授予的成就 id。
func take_achievements() -> Array[String]:
	var result := pending_achievements.duplicate()
	pending_achievements.clear()
	return result

## 数据里出现的全部成就 id（启动时与成就表交叉校验，防止写错 id 静默失效）。
func declared_achievements() -> Array[String]:
	var result: Array[String] = []
	for ending in meta.get("endings", []):
		for id in as_list(ending.get("achievement", [])):
			if not str(id) in result:
				result.append(str(id))
	for id in order:
		for effect in _all_effects(chapters[id]):
			for key in as_list(effect.get("achievement", [])):
				if not str(key) in result:
					result.append(str(key))
	return result

func _all_effects(entry: Dictionary) -> Array:
	var result: Array = []
	result.append_array(entry.get("on_clear", []))
	for variant in entry.get("variants", []):
		result.append(variant)
	for option in entry.get("choice", {}).get("options", []):
		result.append_array(option.get("effects", []))
	return result

## 待应用的战场修正，章节开始时被主脚本消费一次。
func consume_pending() -> Dictionary:
	var battle := pending_battle.duplicate(true)
	pending_battle.clear()
	return battle

# ---------------------------------------------------------------- 战场任务

## 把章节数据、条件变体与待应用修正合成一个可直接交给 StageDirector 的任务字典。
func mission_for(id: String) -> Dictionary:
	var entry: Dictionary = chapter(id)
	var objective: Dictionary = (entry.get("objective", {}) as Dictionary).duplicate(true)
	# 固定编译基线先装配，之后再叠加关卡个性和玩家抉择，避免覆盖因果奖励。
	var baselines: Dictionary=preload("res://scripts/systems/campaign_balance.gd").compiled_baselines()
	var act_rows: Array=objective.get("acts",[])
	for index in range(act_rows.size()):
		var row: Dictionary=baselines.get("acts",{}).get(id+":"+str(index),{})
		for key in ["pool","spawn_interval","scale","elite_at","enemy_hp","enemy_damage"]:
			if row.has(key): act_rows[index][key]=row[key].duplicate(true) if row[key] is Array else row[key]
		if row.has("count"): act_rows[index]["cap"]=row.count
	# 关卡个性先合并：抉择/变体的战场修正随后覆盖它（玩家选择优先于章节预设）。
	_merge_level(id, objective)
	var changes: Array = []
	var variant_data := variant_rewards(id)
	if not variant_data.battle.is_empty():
		_merge_objective(objective, variant_data.battle, changes)
	var pending := consume_pending()
	if not pending.is_empty():
		_merge_objective(objective, pending, changes)
	var kind := str(objective.get("kind", "survive"))
	var warden: Dictionary = objective.get("warden", {})
	var beacon: Dictionary = objective.get("beacon", {})
	var position: Array = beacon.get("position", [640, 430])
	var mission := {
		"chapter_id": id,
		"kind": kind,
		"title": title_of(id),
		"duration": float(objective.get("duration", 0.0)),
		"kills": int(objective.get("kills", 0)),
		"cap": int(objective.get("cap", 32)),
		"spawn_interval": float(objective.get("spawn_interval", 1.0)),
		"scale": float(objective.get("scale", 1.0)),
		"elite_at": float(objective.get("elite_at", 999)),
		"tint": str(objective.get("tint", "ffffff")),
		"pool": (objective.get("pool", ["crawler"]) as Array).duplicate(),
		"warden_kind": str(warden.get("kind", "none")),
		"warden_name": str(warden.get("name", "守卫")),
		"warden_hp": float(warden.get("hp_scale", 1.0)),
		"beacon_name": str(beacon.get("name", "灯芯")),
		"beacon_hp": float(beacon.get("hp", 120.0)),
		"beacon_position": Vector2(float(position[0]), float(position[1])),
		"target": objective.get("target", {}),
		"lamps": _parse_lamps(objective),
		"lamp_charge": float(objective.get("lamp_charge", 1.0)),
		"snuff_time": float(objective.get("snuff_time", 1.0)),
		"bell": _parse_bell(objective),
		# 余烬祭坛（v0.6.0）：风险换收益的场地抉择。不在数据里声明就不生成。
		"altar": _parse_altar(objective),
		"ally": str(objective.get("ally", "")),
		"hazard": str(objective.get("hazard", entry.get("hazard", "none"))),
		# 地图主题：来自 objective.map 或幕自己的 map。**不能**回落到 entry["map"] ——
		# 那是章节图上的节点坐标数组 [x, y]，不是主题 id（回落会把 "[0.08, 0.86]" 当成主题名）。
		"map": str(objective.get("map", "")),
		# 幕（v0.4.1）：一章由若干幕组成，每幕一个独立目标段，幕间插入休整。
		# 没有声明 acts 的章节会在 StageDirector 里退化成"整章一幕"。
		"acts": (objective.get("acts", entry.get("acts", [])) as Array).duplicate(true),
		"events": (entry.get("events", []) as Array).duplicate(true),
		"enemy_hp": float(objective.get("enemy_hp", 1.0)),
		"enemy_damage": float(objective.get("enemy_damage", 1.0)),
		"extra_elite": int(objective.get("extra_elite", 0)),
		"changes": changes,
		"variant_rewards": variant_data.rewards,
		"objective_note": "｜".join(changes)
	}
	if kind == "defend" and mission.beacon_hp <= 0:
		mission.beacon_hp = 120.0
	return mission

## 合并 data/levels.json 的关卡个性：逐幕地图主题、逐幕落焰、可选祭坛。
##
## 为什么在 mission_for 里合并而不是改章节 JSON：见 tools/apply_v06_levels.py 的文件头。
## 这里只覆盖**幕级**的 map/hazard（章级 map 是章节图坐标，绝不能动），
## 并保留章节里已经显式声明的祭坛（数据作者写的那一份优先）。
func _merge_level(id: String, objective: Dictionary) -> void:
	var level: Dictionary = levels.get(id, {})
	if level.is_empty():
		return
	var acts: Array = objective.get("acts", [])
	var maps: Array = level.get("maps", [])
	var hazards: Array = level.get("hazards", [])
	for i in range(acts.size()):
		if not acts[i] is Dictionary:
			continue
		if i < maps.size() and str(maps[i]) != "":
			acts[i]["map"] = str(maps[i])
		if i < hazards.size() and str(hazards[i]) != "":
			acts[i]["hazard"] = str(hazards[i])
	objective["acts"] = acts
	if not objective.has("altar") and level.has("altar"):
		objective["altar"] = (level["altar"] as Dictionary).duplicate(true)

## 次灯数据：位置、半径、点灯时间与灯区半径都来自章节数据；缺省值只用于容错。
func _parse_lamps(objective: Dictionary) -> Array:
	var result: Array = []
	for entry in objective.get("lamps", []):
		if not entry is Dictionary:
			continue
		var position: Array = entry.get("position", [640, 430])
		result.append({
			"name": str(entry.get("name", "次灯")),
			"position": Vector2(float(position[0]), float(position[1])),
			"radius": float(entry.get("radius", 96.0)),
			"halo": float(entry.get("halo", 0.0)),
			"charge": float(entry.get("charge", 2.4))
		})
	return result

## 誓言钟数据：只识别声明过的字段，未知字段忽略（由 validate 报出）。
func _parse_bell(objective: Dictionary) -> Dictionary:
	var entry: Dictionary = objective.get("bell", {})
	if entry.is_empty():
		return {}
	var position: Array = entry.get("position", [640, 330])
	return {
		"name": str(entry.get("name", "誓言钟")),
		"position": Vector2(float(position[0]), float(position[1])),
		"interval": float(entry.get("interval", 9.5)),
		"first": float(entry.get("first", 4.0)),
		"windup": float(entry.get("windup", 2.4)),
		"break_fraction": float(entry.get("break_fraction", 0.12)),
		"oaths": int(entry.get("oaths", 3)),
		"adds": (entry.get("adds", ["crawler", "crawler"]) as Array).duplicate()
	}

## 余烬祭坛（v0.6.0）。位置缺省时留空，由主控制器按主灯/场地中心推一个不压目标的位置。
func _parse_altar(objective: Dictionary) -> Dictionary:
	var entry: Dictionary = objective.get("altar", {})
	if entry.is_empty() or not entry is Dictionary:
		return {}
	var result: Dictionary = entry.duplicate(true)
	if entry.has("position"):
		var position: Array = entry.position
		result["position"] = Vector2(float(position[0]), float(position[1]))
	else:
		result.erase("position")
	return result

func _merge_objective(objective: Dictionary, patch: Dictionary, changes: Array) -> void:
	# 章级因果也作用于已编译的逐幕基线，不让act显式字段遮掉选择代价。
	for act in objective.get("acts",[]):
		for key in ["enemy_hp","enemy_damage","spawn_interval"]:
			if patch.has(key) and act.has(key): act[key]=maxf(.2 if key=="spawn_interval" else .01,float(act[key])*float(patch[key]))
		if act.has("pool"):
			for kind in patch.get("pool_add",[]):
				if kind not in act.pool: act.pool.append(kind)
			for kind in patch.get("pool_remove",[]):act.pool.erase(kind)
	if patch.has("pool_add"):
		for kind in patch.pool_add:
			if not str(kind) in objective.get("pool", []):
				objective["pool"] = (objective.get("pool", []) as Array) + [str(kind)]
				changes.append("敌群加入" + enemy_label(str(kind)))
	if patch.has("pool_remove"):
		var pool: Array = objective.get("pool", [])
		for kind in patch.pool_remove:
			pool.erase(str(kind))
		objective["pool"] = pool
	if patch.has("enemy_hp") and not is_equal_approx(float(patch.enemy_hp), 1.0):
		objective["enemy_hp"] = float(objective.get("enemy_hp", 1.0)) * float(patch.enemy_hp)
		changes.append("敌人生命 %+d%%" % roundi((float(patch.enemy_hp) - 1.0) * 100))
	if patch.has("enemy_damage") and not is_equal_approx(float(patch.enemy_damage), 1.0):
		objective["enemy_damage"] = float(objective.get("enemy_damage", 1.0)) * float(patch.enemy_damage)
		changes.append("敌人伤害 %+d%%" % roundi((float(patch.enemy_damage) - 1.0) * 100))
	if patch.has("extra_elite") and int(patch.extra_elite) != 0:
		objective["extra_elite"] = int(objective.get("extra_elite", 0)) + int(patch.extra_elite)
		changes.append("额外精英 +%d" % int(patch.extra_elite))
	if patch.has("ally") and str(patch.ally) != "":
		if str(patch.ally) == "none":
			objective["ally"] = ""
		else:
			objective["ally"] = str(patch.ally)
			changes.append(ally_label(str(patch.ally)) + "随行")
	if patch.has("hazard"):
		objective["hazard"] = str(patch.hazard)
		if str(patch.hazard) != "none":
			changes.append("场地落焰")
	if patch.has("kills_delta") and int(patch.kills_delta) != 0:
		objective["kills"] = maxi(1, int(objective.get("kills", 0)) + int(patch.kills_delta))
		changes.append("击杀目标 %+d" % int(patch.kills_delta))
	if patch.has("duration_delta") and int(patch.duration_delta) != 0:
		objective["duration"] = maxf(10.0, float(objective.get("duration", 40.0)) + float(patch.duration_delta))
		changes.append("生存目标 %+d 秒" % int(patch.duration_delta))
	if patch.has("beacon_hp_delta"):
		var beacon: Dictionary = objective.get("beacon", {})
		beacon["hp"] = maxf(30.0, float(beacon.get("hp", 120.0)) + float(patch.beacon_hp_delta))
		objective["beacon"] = beacon
		changes.append("%s生命 %+d" % [str(beacon.get("name", "灯芯")), int(patch.beacon_hp_delta)])
	if patch.has("spawn_interval"):
		objective["spawn_interval"] = maxf(0.2, float(objective.get("spawn_interval", 1.0)) * float(patch.spawn_interval))
	if patch.has("warden"):
		var warden: Dictionary = objective.get("warden", {})
		warden["kind"] = str(patch.warden)
		objective["warden"] = warden
		changes.append("守卫：" + enemy_label(str(patch.warden)))
	if patch.has("lamp_charge") and not is_equal_approx(float(patch.lamp_charge), 1.0):
		objective["lamp_charge"] = float(objective.get("lamp_charge", 1.0)) * float(patch.lamp_charge)
		changes.append("点灯速度 %+d%%" % roundi((float(patch.lamp_charge) - 1.0) * 100))
	if patch.has("snuff_time") and not is_equal_approx(float(patch.snuff_time), 1.0):
		objective["snuff_time"] = float(objective.get("snuff_time", 1.0)) * float(patch.snuff_time)
		changes.append("次灯被吹熄速度 %+d%%" % roundi((float(patch.snuff_time) - 1.0) * 100))
	if patch.has("lamp_add") and int(patch.lamp_add) != 0:
		var lamps: Array = objective.get("lamps", [])
		for i in range(maxi(0, int(patch.lamp_add))):
			var extra: Dictionary = objective.get("lamp_extra", {})
			var spot: Array = extra.get("position", [])
			if spot.size() < 2:
				# 没有声明备用位置时，把第一盏灯按主灯镜像，保证灯仍落在战场上。
				var beacon_pos: Array = (objective.get("beacon", {}) as Dictionary).get("position", [640, 430])
				var base: Array = (lamps[0] as Dictionary).get("position", [640, 520]) if not lamps.is_empty() else [640, 520]
				spot = [float(beacon_pos[0]) * 2.0 - float(base[0]), float(beacon_pos[1]) * 2.0 - float(base[1])]
			lamps.append({"name": str(extra.get("name", "备用次灯")), "position": spot, "radius": float(extra.get("radius", 96.0)), "charge": float(extra.get("charge", 2.4))})
			changes.append("增加一盏次灯")
		objective["lamps"] = lamps
	if patch.has("bell_interval") and not is_equal_approx(float(patch.bell_interval), 1.0):
		var bell: Dictionary = objective.get("bell", {})
		bell["interval"] = maxf(3.0, float(bell.get("interval", 9.5)) * float(patch.bell_interval))
		objective["bell"] = bell
		changes.append("钟声间隔 %+d%%" % roundi((float(patch.bell_interval) - 1.0) * 100))
	if patch.has("bell_break") and not is_equal_approx(float(patch.bell_break), 1.0):
		var bell2: Dictionary = objective.get("bell", {})
		bell2["break_fraction"] = clampf(float(bell2.get("break_fraction", 0.12)) * float(patch.bell_break), 0.02, 0.6)
		objective["bell"] = bell2
		changes.append("打断钟声所需伤害 %+d%%" % roundi((float(patch.bell_break) - 1.0) * 100))
	if patch.has("oath_add") and int(patch.oath_add) != 0:
		var bell3: Dictionary = objective.get("bell", {})
		bell3["oaths"] = clampi(int(bell3.get("oaths", 3)) + int(patch.oath_add), 1, 6)
		objective["bell"] = bell3
		changes.append("誓言 +%d" % int(patch.oath_add))
	if patch.has("note"):
		for note in patch.note:
			if not str(note) in changes:
				changes.append(str(note))

func enemy_label(kind: String) -> String:
	return str(enemy_names.get(kind, kind))

func ally_label(id: String) -> String:
	var profiles := {"mi": "织灯人弥", "lan": "守夜人岚", "yin": "弩手砚", "suo": "执灯者朔"}
	return str(profiles.get(id, id))

# ---------------------------------------------------------------- 校验与可达性

## 结构检查 + 穷举可达性：每个章节都必须可达，每条路线三种结局都能走到。
func validate() -> Array[String]:
	var issues: Array[String] = []
	for problem in data_issues:
		if not problem in issues:
			issues.append(problem)
	var route_ids: Array[String] = []
	for entry in meta.get("routes", []):
		route_ids.append(str(entry.get("id", "")))
		var start := str(entry.get("start", ""))
		if not chapters.has(start):
			issues.append("路线 %s 的起始章节不存在：%s" % [entry.get("id", "?"), start])
	for id in order:
		var entry: Dictionary = chapters[id]
		var chapter_route := str(entry.get("route", ""))
		if not chapter_route in route_ids:
			issues.append("章节 %s 的路线未声明：%s" % [id, chapter_route])
		var objective: Dictionary = entry.get("objective", {})
		var kind := str(objective.get("kind", ""))
		if not kind in KINDS:
			issues.append("章节 %s 的目标类型未知：%s" % [id, kind])
		for enemy_kind in objective.get("pool", []):
			if not _enemy_known(str(enemy_kind)):
				issues.append("章节 %s 的敌人池含未知种类：%s" % [id, enemy_kind])
		var warden: Dictionary = objective.get("warden", {})
		if warden.has("kind") and str(warden.kind) != "none" and not _enemy_known(str(warden.kind)):
			issues.append("章节 %s 的守卫种类未知：%s" % [id, warden.kind])
		var target: Dictionary = objective.get("target", {})
		if kind == "duel" and (target.is_empty() or not _enemy_known(str(target.get("kind", "")))):
			issues.append("章节 %s 的决斗目标缺失或未知" % id)
		if str(objective.get("ally", "")) != "" and not str(objective.ally) in ALLY_IDS:
			issues.append("章节 %s 的同行者未知：%s" % [id, objective.ally])
		if (objective.get("lamps", []) as Array).size() > MAX_LAMPS:
			issues.append("章节 %s 的次灯数量超过上限 %d" % [id, MAX_LAMPS])
		for lamp in objective.get("lamps", []):
			_validate_lamp(lamp, id, issues)
		if objective.has("bell"):
			_validate_bell(objective.bell, id, issues, _enemy_known)
		if objective.has("altar"):
			_validate_altar(objective.altar, id, issues, _enemy_known)
		if not str(entry.get("hazard", "none")) in ["none", "ashfall"]:
			issues.append("章节 %s 的场地事件未知：%s" % [id, entry.hazard])
		_validate_effects(entry.get("on_clear", []), "章节 %s 的 on_clear" % id, issues)
		_validate_lines(entry, id, issues)
		_validate_acts(objective.get("acts", entry.get("acts", [])), id, issues)
		_validate_map(objective.get("map", entry.get("map", "")), id, issues)
		if entry.has("branch") and not str(entry.branch) in ["alone", "together"]:
			issues.append("章节 %s 的分支类型未知：%s" % [id, entry.branch])
		_validate_effects(entry.get("variants", []), "章节 %s 的变体" % id, issues, true)
		var option_ids: Array[String] = []
		for option in entry.get("choice", {}).get("options", []):
			if str(option.id) in option_ids:
				issues.append("章节 %s 的选项 id 重复：%s" % [id, option.id])
			option_ids.append(str(option.id))
			_validate_condition(option.get("if", {}), "章节 %s 的选项 %s" % [id, option.id], issues)
			_validate_effects(option.get("effects", []), "章节 %s 的选项 %s" % [id, option.id], issues)
		for rule in entry.get("next", []):
			var target_id := str(rule.get("to", ""))
			if not chapters.has(target_id):
				issues.append("章节 %s 指向不存在的章节：%s" % [id, target_id])
			elif str(chapters[target_id].get("route", "")) != chapter_route:
				issues.append("章节 %s 跨路线跳转到 %s" % [id, target_id])
			_validate_condition(rule.get("if", {}), "章节 %s 的跳转" % id, issues)
	if not _acyclic():
		issues.append("章节图存在环，路线可能永远走不到结局")
	var reachable := reachability()
	if bool(reachable.get("truncated", false)):
		issues.append("可达性搜索在 %d 条路径处触顶（truncated），可能有结局未被验证" % MAX_PATHS)
	if bool(reachable.get("depth_limited", false)):
		issues.append("可达性搜索超过深度上限 %d，结果不完整" % MAX_DEPTH)
	for id in order:
		if not id in reachable.chapters:
			issues.append("章节不可达：" + id)
	for entry in meta.get("routes", []):
		var route_id := str(entry.get("id", ""))
		for ending in meta.get("endings", []):
			if str(ending.get("route", "")) != route_id:
				continue
			if not str(ending.get("id", "")) in reachable.endings:
				issues.append("路线 %s 的结局不可达：%s" % [route_id, ending.id])
		for kind in ["complete", "quiet", "tragedy"]:
			var found := false
			for ending in meta.get("endings", []):
				if str(ending.get("route", "")) == route_id and str(ending.get("kind", "")) == kind and str(ending.id) in reachable.endings:
					found = true
			if not found:
				issues.append("路线 %s 缺少可达的 %s 结局" % [route_id, kind])
	data_issues = issues
	return issues

## 穷举所有选项组合后的可达章节与可达结局；规模由 MAX_PATHS / MAX_DEPTH 限制。
## 顺序很重要：先应用选项效果，再解析下一章，否则“选项决定分支”的章节会被判成不可达。
func reachability() -> Dictionary:
	var result := {"chapters": {}, "endings": {}, "paths": 0, "truncated": false, "depth_limited": false}
	for entry in meta.get("routes", []):
		var start := str(entry.get("start", ""))
		if not chapters.has(start):
			continue
		var stack: Array = [_symbolic_state(start, {}, {}, [])]
		while not stack.is_empty():
			if result.paths >= MAX_PATHS or stack.size() > MAX_PATHS:
				# 触顶必须显式报告：否则内容增长后可能悄悄漏掉不可达的结局。
				result.truncated = true
				return result
			var state: Dictionary = stack.pop_back()
			if int(state.depth) > MAX_DEPTH:
				# 章节链比分析器允许的深度更长：结果不完整，必须上报而不是静默跳过。
				result.depth_limited = true
				continue
			result.paths += 1
			var id := str(state.id)
			result.chapters[id] = true
			# on_clear 里带 facts 条件的分支两种结果都要探索（同伴存活/阵亡）。
			for branch in _clear_branches(id, state):
				branch.id = id
				var options: Array = []
				for option in chapters[id].get("choice", {}).get("options", []):
					if _symbolic_test(option.get("if", {}), branch):
						options.append(option)
				if options.is_empty():
					_advance(branch, result, stack)
					continue
				for option in options:
					var applied := _symbolic_state(id, branch.flags, branch.relations, branch.options, option)
					applied.depth = int(branch.depth) + 1
					_advance(applied, result, stack)
	return result

## 从当前状态走到下一章；没有下一章时结算结局。
func _advance(state: Dictionary, result: Dictionary, stack: Array) -> void:
	var id := str(state.id)
	var next_id := ""
	for rule in chapters[id].get("next", []):
		if _symbolic_test(rule.get("if", {}), state):
			next_id = str(rule.get("to", ""))
			break
	if next_id == "" or not chapters.has(next_id):
		var ending := _symbolic_ending(state)
		if ending != "":
			result.endings[ending] = true
		return
	var next_state := _symbolic_state(next_id, state.flags, state.relations, state.options)
	next_state.depth = int(state.depth) + 1
	stack.append(next_state)

func _symbolic_state(id: String, state_flags: Dictionary, state_relations: Dictionary, state_options: Array, option: Variant = null) -> Dictionary:
	var state := {"id": id, "flags": state_flags.duplicate(), "relations": state_relations.duplicate(), "options": state_options.duplicate(), "depth": 0}
	if option is Dictionary:
		for effect in option.get("effects", []):
			if not effect is Dictionary:
				continue
			if effect.has("if") and not _symbolic_test(effect.if, state):
				continue
			_apply_symbolic(effect, state)
		state.options.append(str(option.get("id", "")))
	return state

func _apply_symbolic(effect: Dictionary, state: Dictionary) -> void:
	for id in as_list(effect.get("flag", [])):
		state.flags[id] = true
	if effect.has("relation"):
		for id in effect.relation:
			state.relations[id] = int(state.relations.get(id, 0)) + int(effect.relation[id])

func _clear_branches(id: String, state: Dictionary) -> Array:
	var branches: Array = [state]
	for effect in chapters[id].get("on_clear", []):
		if not effect is Dictionary:
			continue
		if effect.has("if") and (effect.if as Dictionary).has("facts"):
			var expanded: Array = []
			for branch in branches:
				var applied: Dictionary = branch.duplicate(true)
				_apply_symbolic(effect, applied)
				expanded.append(applied)
				if expanded.size() < 8:
					expanded.append(branch.duplicate(true))
			branches = expanded
		else:
			for branch in branches:
				if _symbolic_test(effect.get("if", {}), branch):
					_apply_symbolic(effect, branch)
	return branches

func _symbolic_test(condition: Dictionary, state: Dictionary) -> bool:
	if condition.is_empty():
		return true
	# facts 在静态可达性里无法判定：保守地按“可能成立”处理，宁可多探索也不漏结局。
	var unknown_facts := condition.has("facts")
	var local: Dictionary = condition.duplicate(true)
	local.erase("facts")
	if not matches(local, state.flags, state.relations, state.options, {}):
		return false
	return unknown_facts or true

func _symbolic_ending(state: Dictionary) -> String:
	var chapter_route := route_of(str(state.id))
	var candidates: Array = []
	for ending in meta.get("endings", []):
		if str(ending.get("route", "")) != chapter_route:
			continue
		if _symbolic_test(ending.get("condition", {}), state):
			candidates.append(ending)
	if candidates.is_empty():
		for ending in meta.get("endings", []):
			if str(ending.get("route", "")) == chapter_route and str(ending.get("kind", "")) == "quiet":
				candidates.append(ending)
	if candidates.is_empty():
		return ""
	candidates.sort_custom(func(a, b): return int(a.get("priority", 0)) > int(b.get("priority", 0)))
	return str(candidates[0].get("id", ""))

func _acyclic() -> bool:
	var colors := {}
	for id in order:
		if _has_cycle(id, colors):
			return false
	return true

func _has_cycle(id: String, colors: Dictionary) -> bool:
	if int(colors.get(id, 0)) == 1:
		return true
	if int(colors.get(id, 0)) == 2:
		return false
	colors[id] = 1
	for rule in chapters[id].get("next", []):
		var target := str(rule.get("to", ""))
		if chapters.has(target) and _has_cycle(target, colors):
			return true
	colors[id] = 2
	return false

func _enemy_known(kind: String) -> bool:
	if kind == "":
		return false
	if enemy_names.is_empty():
		return true
	return enemy_names.has(kind)

## 次灯与誓言钟的数值边界：位置必须在竞技场内，参数要在可玩范围内。
func _validate_lamp(lamp: Variant, chapter_id: String, issues: Array[String]) -> void:
	if not lamp is Dictionary:
		issues.append("章节 %s 的次灯数据不是字典" % chapter_id)
		return
	var spot: Array = lamp.get("position", [])
	if spot.size() < 2 or not ARENA.has_point(Vector2(float(spot[0]), float(spot[1]))):
		issues.append("章节 %s 的次灯位置不在竞技场内：%s" % [chapter_id, str(spot)])
	var radius := float(lamp.get("radius", 96.0))
	if radius < 30.0 or radius > 220.0:
		issues.append("章节 %s 的次灯半径越界：%s" % [chapter_id, str(radius)])
	var charge := float(lamp.get("charge", 2.4))
	if charge < 0.5 or charge > 10.0:
		issues.append("章节 %s 的点灯时间越界：%s" % [chapter_id, str(charge)])
## 余烬祭坛校验（v0.6.0）。规则：位置必须在竞技场内、半径/时长/风险倍率都在安全区间，
## 且**必须**声明至少一项奖励——一个不给东西的祭坛只会让玩家白挨一轮打。
func _validate_altar(altar: Variant, chapter_id: String, issues: Array[String], known: Callable) -> void:
	if not altar is Dictionary:
		issues.append("章节 %s 的祭坛数据不是字典" % chapter_id)
		return
	if altar.has("position"):
		var spot: Array = altar.position
		if spot.size() < 2 or not ARENA.has_point(Vector2(float(spot[0]), float(spot[1]))):
			issues.append("章节 %s 的祭坛位置不在竞技场内：%s" % [chapter_id, str(spot)])
	var radius := float(altar.get("radius", 86.0))
	if radius < 40.0 or radius > 200.0:
		issues.append("章节 %s 的祭坛半径越界：%s" % [chapter_id, str(radius)])
	var charge := float(altar.get("charge", 5.0))
	if charge < 2.0 or charge > 20.0:
		issues.append("章节 %s 的祭坛充能时长越界：%s" % [chapter_id, str(charge)])
	var risk := float(altar.get("risk_damage", 1.5))
	if risk < 1.0 or risk > 3.0:
		issues.append("章节 %s 的祭坛风险倍率越界（必须在 1.0~3.0）：%s" % [chapter_id, str(risk)])
	var boon: Dictionary = altar.get("boon", {})
	if boon.is_empty():
		issues.append("章节 %s 的祭坛没有任何奖励：白挨一轮打不算抉择" % chapter_id)
	for kind in altar.get("pool", []):
		if not known.call(str(kind)):
			issues.append("章节 %s 的祭坛波次含未知敌人：%s" % [chapter_id, kind])

func _validate_bell(bell: Variant, chapter_id: String, issues: Array[String], known: Callable) -> void:
	if not bell is Dictionary:
		issues.append("章节 %s 的誓言钟数据不是字典" % chapter_id)
		return
	var spot: Array = bell.get("position", [640, 330])
	if spot.size() < 2 or not ARENA.has_point(Vector2(float(spot[0]), float(spot[1]))):
		issues.append("章节 %s 的钟位置不在竞技场内：%s" % [chapter_id, str(spot)])
	var interval := float(bell.get("interval", 9.5))
	if interval < 3.0 or interval > 30.0:
		issues.append("章节 %s 的钟声间隔越界：%s" % [chapter_id, str(interval)])
	var windup := float(bell.get("windup", 2.4))
	if windup < 0.8 or windup > 6.0:
		issues.append("章节 %s 的钟声窗口越界：%s" % [chapter_id, str(windup)])
	var fraction := float(bell.get("break_fraction", 0.12))
	if fraction < 0.02 or fraction > 0.6:
		issues.append("章节 %s 的打断比例越界：%s" % [chapter_id, str(fraction)])
	var oaths := int(bell.get("oaths", 3))
	if oaths < 1 or oaths > 6:
		issues.append("章节 %s 的誓言数越界：%s" % [chapter_id, str(oaths)])
	for kind in bell.get("adds", []):
		if not known.call(str(kind)):
			issues.append("章节 %s 的回声含未知敌人：%s" % [chapter_id, kind])

## 幕数据校验（v0.4.1）：一章由若干幕组成，每幕要有名字、说明、合法目标类型与合理数值。
## 目标时长的"是否够长"由 tests/pacing.gd 用可复算模型判定，这里只管结构与合法性。
const MIN_ACTS := 1

func _validate_acts(source: Variant, chapter_id: String, issues: Array[String]) -> void:
	if not source is Array or (source as Array).is_empty():
		issues.append("章节 %s 没有幕数据（至少需要 %d 幕）" % [chapter_id, MIN_ACTS])
		return
	var acts: Array = source
	if acts.size() < MIN_ACTS:
		issues.append("章节 %s 只有 %d 幕（至少 %d 幕）" % [chapter_id, acts.size(), MIN_ACTS])
	for i in range(acts.size()):
		var act = acts[i]
		if not act is Dictionary:
			issues.append("章节 %s 的第 %d 幕不是字典" % [chapter_id, i + 1])
			continue
		if str(act.get("name", "")) == "":
			issues.append("章节 %s 的第 %d 幕没有名字" % [chapter_id, i + 1])
		if str(act.get("brief", "")) == "":
			issues.append("章节 %s 的第 %d 幕没有说明" % [chapter_id, i + 1])
		var kind := str(act.get("kind", ""))
		if not kind in KINDS:
			issues.append("章节 %s 第 %d 幕的目标类型未知：%s" % [chapter_id, i + 1, kind])
		var duration := float(act.get("duration", 0.0))
		if duration < 0.0 or duration > 1800.0:
			issues.append("章节 %s 第 %d 幕的时长越界：%s" % [chapter_id, i + 1, str(duration)])
		var kills := int(act.get("kills", 0))
		if kills < 0 or kills > 400:
			issues.append("章节 %s 第 %d 幕的击杀目标越界：%d" % [chapter_id, i + 1, kills])
		if kind != "duel" and duration <= 0.0 and kills <= 0:
			issues.append("章节 %s 第 %d 幕既没有时长也没有击杀目标，会立刻满足" % [chapter_id, i + 1])
		var interval := float(act.get("spawn_interval", 0.0))
		if interval <= 0.0 or interval > 4.0:
			issues.append("章节 %s 第 %d 幕的出怪间隔越界：%s" % [chapter_id, i + 1, str(interval)])
		var elite := int(act.get("elite", 0))
		if elite < 0 or elite > 4:
			issues.append("章节 %s 第 %d 幕的额外精英越界：%d" % [chapter_id, i + 1, elite])
		for key in ["pool_add", "pool_remove"]:
			for kind_name in as_list(act.get(key, [])):
				if not _enemy_known(str(kind_name)):
					issues.append("章节 %s 第 %d 幕的 %s 含未知敌人：%s" % [chapter_id, i + 1, key, kind_name])
		if act.has("map") and str(act.map) != "":
			_validate_map(act.map, "%s 第 %d 幕" % [chapter_id, i + 1], issues)
		if act.has("hazard") and not str(act.hazard) in ["none", "ashfall"]:
			issues.append("章节 %s 第 %d 幕的场地事件未知：%s" % [chapter_id, i + 1, act.hazard])
		for event in as_list(act.get("events", [])):
			if not event is Dictionary:
				issues.append("章节 %s 第 %d 幕的事件不是字典" % [chapter_id, i + 1])
				continue
			if float(event.get("at", -1.0)) < 0.0:
				issues.append("章节 %s 第 %d 幕的事件缺少 at" % [chapter_id, i + 1])
			if str(event.get("kind", "")) == "":
				issues.append("章节 %s 第 %d 幕的事件缺少 kind" % [chapter_id, i + 1])
		_validate_effects(as_list(act.get("effects", [])), "章节 %s 第 %d 幕" % [chapter_id, i + 1], issues, true)
		# 幕间节拍（after / after_if）：只说给玩家听，不写任何状态。
		var where := "章节 %s 第 %d 幕的幕间节拍" % [chapter_id, i + 1]
		_validate_after(as_list(act.get("after", [])), where, issues)
		for variant in as_list(act.get("after_if", [])):
			if not variant is Dictionary:
				issues.append(where + " 的条件变体不是字典")
				continue
			_validate_condition(variant.get("if", {}), where, issues)
			_validate_after(as_list(variant.get("lines_add", [])), where, issues)
		# 幕间节拍只读：出现任何写状态的键都说明作者写错了地方。
		for key in ["flag", "clear_flag", "relation", "reward", "battle", "achievement"]:
			if act.has(key) and key != "elite":
				issues.append("%s 含状态写入键 %s：幕间节拍只能读，不能写" % [where, key])
	# 最后一幕必须是守卫幕（章节的收尾战）。
	var last: Dictionary = acts[acts.size() - 1]
	if str(last.get("kind", "")) != "duel" and str(last.get("warden_kind", "")) in ["", "none"]:
		issues.append("章节 %s 的最后一幕没有守卫：收尾战会退化成普通清场" % chapter_id)

## 幕间节拍：说话人必须登记、正文非空且不超预算。与章节台词同一套标准。
func _validate_after(lines: Array, where: String, issues: Array[String]) -> void:
	for line in lines:
		if not line is Dictionary:
			issues.append(where + " 的行不是字典")
			continue
		var who := str(line.get("who", ""))
		if who != "" and not meta.get("speakers", {}).has(who):
			issues.append("%s 的说话人未在 speakers 表登记：%s" % [where, who])
		var text := str(line.get("text", ""))
		if text == "":
			issues.append(where + " 有一行是空的")
		if text.length() > MAX_LINE_CHARS:
			issues.append("%s 有一行 %d 字，超过单行预算 %d" % [where, text.length(), MAX_LINE_CHARS])

## 地图主题必须能在 data/maps.json 里找到；空串表示默认广场。
func _validate_map(wanted: Variant, chapter_id: String, issues: Array[String]) -> void:
	var id := str(wanted)
	if id == "":
		return
	var known: Array = []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/maps.json"))
	if parsed is Dictionary:
		for entry in parsed.get("maps", []):
			known.append(str(entry.get("id", "")))
	if known.is_empty():
		return
	if not id in known:
		issues.append("章节 %s 的地图主题未知：%s" % [chapter_id, id])

## 对话数据校验（v0.4.1）：说话人必须在 speakers 表里登记、单行不超过预算、
## 每章至少有 MIN_SPOKEN_LINES 行是"有人在说"。这三条共同保证
## "说话人信息层不会拿到未登记的名字"与"章节不是靠大段旁白推进"。
func _validate_lines(entry: Dictionary, chapter_id: String, issues: Array[String]) -> void:
	var lines := _all_lines(entry)
	if lines.size() < MIN_LINES:
		issues.append("章节 %s 的台词只有 %d 行（至少 %d 行）" % [chapter_id, lines.size(), MIN_LINES])
	var spoken := 0
	for line in lines:
		var who := str(line.get("who", ""))
		var text := str(line.get("text", ""))
		if who != "":
			spoken += 1
			if not meta.get("speakers", {}).has(who):
				issues.append("章节 %s 的说话人未在 speakers 表登记：%s" % [chapter_id, who])
		if text.length() > MAX_LINE_CHARS:
			issues.append("章节 %s 有一行 %d 字，超过单行预算 %d" % [chapter_id, text.length(), MAX_LINE_CHARS])
	if spoken < MIN_SPOKEN_LINES:
		issues.append("章节 %s 只有 %d 行由角色说出（至少 %d 行），其余都是旁白" % [chapter_id, spoken, MIN_SPOKEN_LINES])

func _validate_effects(effects: Array, where: String, issues: Array[String], variants: bool = false) -> void:
	for entry in effects:
		if not entry is Dictionary:
			issues.append(where + " 的效果不是字典")
			continue
		if entry.has("if"):
			_validate_condition(entry.if, where, issues)
		if variants:
			if entry.has("battle"):
				_validate_battle(entry.battle, where, issues)
			if entry.has("reward"):
				_validate_reward(entry.reward, where, issues)
			continue
		for id in as_list(entry.get("flag", [])):
			if not meta.get("flags", {}).has(id):
				issues.append("%s 使用了未声明的旗标：%s" % [where, id])
		if entry.has("relation"):
			for id in entry.relation:
				if not meta.get("relations", {}).has(id):
					issues.append("%s 使用了未声明的关系：%s" % [where, id])
		if entry.has("battle"):
			_validate_battle(entry.battle, where, issues)
		if entry.has("reward"):
			_validate_reward(entry.reward, where, issues)

func _validate_battle(battle: Dictionary, where: String, issues: Array[String]) -> void:
	for key in battle:
		if not key in BATTLE_KEYS:
			issues.append("%s 含未知战场修正：%s" % [where, key])
	for kind in battle.get("pool_add", []):
		if not _enemy_known(str(kind)):
			issues.append("%s 的敌群修正含未知敌人：%s" % [where, kind])
	if battle.has("ally") and str(battle.ally) != "none" and not str(battle.ally) in ALLY_IDS:
		issues.append("%s 的同行者未知：%s" % [where, battle.ally])
	if battle.has("hazard") and not str(battle.hazard) in ["none", "ashfall"]:
		issues.append("%s 的场地事件未知：%s" % [where, battle.hazard])

func _validate_reward(reward: Dictionary, where: String, issues: Array[String]) -> void:
	for key in reward:
		if not key in REWARD_KEYS:
			issues.append("%s 含未知奖励：%s" % [where, key])

func _validate_condition(condition: Dictionary, where: String, issues: Array[String]) -> void:
	for key in ["flags", "flags_any", "not_flags"]:
		for id in condition.get(key, []):
			if not meta.get("flags", {}).has(id):
				issues.append("%s 的条件引用了未声明的旗标：%s" % [where, id])
	for id in condition.get("relations", {}):
		if not meta.get("relations", {}).has(id):
			issues.append("%s 的条件引用了未声明的关系：%s" % [where, id])
