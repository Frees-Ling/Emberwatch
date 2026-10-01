extends RefCounted
const Storage = preload("res://scripts/systems/player_storage.gd")
## 事件驱动的本地成就系统（v2）。
##
## 设计约束：
## - 数据驱动：分类与成就全部来自 data/achievements.json，代码不认识任何具体 id；
## - 解锁只增不减：已解锁的成就永远保持解锁，新版本追加成就不会撤回旧解锁；
## - 幂等：同一事件重复上报不会重复计数，集合类用“不同值”计数（重复同一个结局不涨进度）；
## - 剧透保护：hidden 且未解锁时，界面只显示提示语与分类，不显示名称与说明；
## - 兼容 v1 存档（v0.2.1 只有 progress 段）：旧进度按 id 原样读入，认不出的键在写回时保留。
signal unlocked(definition: Dictionary)
const SAVE_VERSION := 2
const MAX_SET_VALUES := 64
const MAX_META_PASSES := 4
var definitions: Array = []
var definition_by_id: Dictionary = {}
var categories: Array = []
var progress: Dictionary = {}
var sets: Dictionary = {}
var unlocked_ids: Dictionary = {}
var unlocked_at: Dictionary = {}
var legacy: Dictionary = {}
var save_path := "user://achievements.cfg"
var persist := true
## 测试可以注入固定日期，保证时间戳可重复。
var timestamp_override := ""

func _init(source: Variant = [], path: String = "") -> void:
	save_path = Storage.path("achievements.cfg") if path == "" else path
	_load_definitions(source)
	_load_save()
	evaluate_meta()

func _load_definitions(source: Variant) -> void:
	var list: Array = []
	if source is Dictionary:
		categories = source.get("categories", [])
		list = source.get("achievements", [])
	elif source is Array:
		# v1 数据（纯数组）也能工作：没有分类时归入“通用”。
		list = source
		categories = [{"id": "general", "name": "通用", "desc": "早期版本留下的成就。"}]
	for entry in list:
		if not entry is Dictionary or not entry.has("id"):
			continue
		var id := str(entry.id)
		if definition_by_id.has(id):
			push_warning("成就 id 重复，已忽略：" + id)
			continue
		var definition: Dictionary = entry.duplicate(true)
		if not definition.has("category"):
			definition["category"] = "general"
		if not definition.has("kind"):
			definition["kind"] = "counter" if definition.has("event") else "meta"
		definition["target"] = maxi(1, int(definition.get("target", 1)))
		definition_by_id[id] = definition
		definitions.append(definition)

func _load_save() -> void:
	for definition in definitions:
		var id := str(definition.id)
		progress[id] = 0
		sets[id] = {}
		unlocked_ids[id] = false
		unlocked_at[id] = ""
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	for definition in definitions:
		var id := str(definition.id)
		var saved_progress := int(config.get_value("progress", id, 0))
		progress[id] = clampi(saved_progress, 0, target_of(definition))
		var saved_set = config.get_value("distinct", id, [])
		if saved_set is Array:
			for value in saved_set:
				if sets[id].size() >= MAX_SET_VALUES:
					break
				if str(value) != "":
					sets[id][str(value)] = true
		if str(definition.get("kind", "")) == "set":
			# 集合类以集合大小为准，且只增不减。
			progress[id] = maxi(int(progress[id]), sets[id].size())
		unlocked_ids[id] = bool(config.get_value("unlocked", id, false)) or int(progress[id]) >= target_of(definition)
		unlocked_at[id] = str(config.get_value("unlocked_at", id, ""))
	# 保留认不出的旧键，写回时不丢数据。
	for section in ["progress", "distinct", "unlocked", "unlocked_at"]:
		if not config.has_section(section):
			continue
		for key in config.get_section_keys(section):
			if definition_by_id.has(str(key)):
				continue
			legacy["%s/%s" % [section, key]] = config.get_value(section, key)

# ---------------------------------------------------------------- 查询

func target_of(definition: Dictionary) -> int:
	return maxi(1, int(definition.get("target", 1)))

func count(id: String) -> int:
	return int(progress.get(id, 0))

func is_unlocked(id: String) -> bool:
	return bool(unlocked_ids.get(id, false))

func distinct_values(id: String) -> int:
	return sets.get(id, {}).size()

func unlocked_date(id: String) -> String:
	return str(unlocked_at.get(id, ""))

func definition(id: String) -> Dictionary:
	return definition_by_id.get(id, {})

## 隐藏且未解锁：界面只能显示提示语，不能显示名称与说明。
func is_spoiler_locked(id: String) -> bool:
	var entry := definition(id)
	return bool(entry.get("hidden", false)) and not is_unlocked(id)

func display_name(id: String) -> String:
	if is_spoiler_locked(id):
		return "？？？"
	return str(definition(id).get("name", id))

func display_description(id: String) -> String:
	var entry := definition(id)
	if is_spoiler_locked(id):
		return str(entry.get("hint", "尚未解锁的剧透成就。"))
	return str(entry.get("description", ""))

func progress_text(id: String) -> String:
	if is_unlocked(id):
		var when := unlocked_date(id)
		return "已达成" + (" · " + when if when != "" else "")
	var entry := definition(id)
	var kind := str(entry.get("kind", "counter"))
	if kind == "meta":
		return "总目标 · 未达成"
	if target_of(entry) <= 1:
		return "未达成"
	return "%d / %d" % [count(id), target_of(entry)]

func progress_ratio(id: String) -> float:
	if is_unlocked(id):
		return 1.0
	return clampf(float(count(id)) / float(target_of(definition(id))), 0.0, 1.0)

func category_name(category_id: String) -> String:
	for entry in categories:
		if str(entry.get("id", "")) == category_id:
			return str(entry.get("name", category_id))
	return category_id

func in_category(category_id: String) -> Array:
	if category_id == "" or category_id == "all":
		return definitions.duplicate()
	var result: Array = []
	for entry in definitions:
		if str(entry.get("category", "")) == category_id:
			result.append(entry)
	return result

func totals(category_id: String = "") -> Dictionary:
	var pool := in_category(category_id)
	var done := 0
	for entry in pool:
		if is_unlocked(str(entry.id)):
			done += 1
	return {"unlocked": done, "total": pool.size(), "ratio": float(done) / maxf(1.0, float(pool.size()))}

# ---------------------------------------------------------------- 记录事件

## 上报一个游戏事件；返回本次新解锁的成就 id 列表（幂等，重复上报返回空）。
func record(event: String, context: Dictionary = {}) -> Array[String]:
	var gained: Array[String] = []
	var changed := false
	for definition in definitions:
		var kind := str(definition.get("kind", "counter"))
		if kind == "meta" or kind == "plot":
			continue
		if str(definition.get("event", "")) != event:
			continue
		var id := str(definition.id)
		if is_unlocked(id):
			continue
		if not _context_matches(definition, context):
			continue
		var before := count(id)
		if kind == "set":
			var field := str(definition.get("distinct_field", ""))
			var value := str(context.get(field, ""))
			if value == "":
				continue
			if sets[id].has(value):
				continue
			if sets[id].size() >= MAX_SET_VALUES:
				continue
			sets[id][value] = true
			progress[id] = sets[id].size()
		else:
			progress[id] = mini(target_of(definition), before + 1)
		changed = true
		if count(id) >= target_of(definition):
			_mark_unlocked(id)
			gained.append(id)
	if changed:
		gained.append_array(evaluate_meta())
		if not gained.is_empty() or changed:
			write()
	for id in gained:
		unlocked.emit(definition(id))
	return gained

## 由剧情数据直接授予（StoryGraph 的 achievement 效果）。返回是否新解锁。
func grant(id: String) -> bool:
	if not definition_by_id.has(id):
		push_warning("未声明的成就：" + id)
		return false
	if is_unlocked(id):
		return false
	var entry := definition(id)
	if int(progress.get(id, 0)) < target_of(entry):
		progress[id] = target_of(entry)
	var fresh := _mark_unlocked(id)
	var metas := evaluate_meta()
	if fresh or not metas.is_empty():
		write()
	unlocked.emit(entry)
	return fresh

## 标记解锁：只增不减，已解锁的成就不会被后面的版本或存档覆盖回未解锁。
func _mark_unlocked(id: String) -> bool:
	var was := is_unlocked(id)
	unlocked_ids[id] = true
	if str(unlocked_at.get(id, "")) == "":
		unlocked_at[id] = timestamp_override if timestamp_override != "" else Time.get_date_string_from_system()
	progress[id] = maxi(count(id), target_of(definition(id)))
	return not was

## 总成就：需要列出的前置成就全部解锁，并且（可选）解锁数量达到门槛。
## 计数只统计非 meta 成就，避免“总成就算总成就”的循环定义。
func evaluate_meta() -> Array[String]:
	var gained: Array[String] = []
	for pass_index in range(MAX_META_PASSES):
		var changed := false
		for definition in definitions:
			if str(definition.get("kind", "")) != "meta":
				continue
			var id := str(definition.id)
			if is_unlocked(id):
				continue
			if not _meta_ready(definition):
				continue
			_mark_unlocked(id)
			gained.append(id)
			changed = true
		if not changed:
			break
	return gained

func _meta_ready(definition: Dictionary) -> bool:
	for required in definition.get("requires", []):
		if not is_unlocked(str(required)):
			return false
	var counted := 0
	for entry in definitions:
		if str(entry.get("kind", "")) == "meta":
			continue
		if is_unlocked(str(entry.id)):
			counted += 1
	if definition.has("requires_count"):
		var needed := int(definition.requires_count.get("count", 1))
		if counted < needed:
			return false
	return true

func _context_matches(definition: Dictionary, context: Dictionary) -> bool:
	if str(definition.get("difficulty", "any")) != "any" and str(definition.get("difficulty", "any")) != str(context.get("difficulty", "")):
		return false
	if str(definition.get("mode", "any")) != "any" and str(definition.get("mode", "any")) != str(context.get("mode", "")):
		return false
	for key in definition.get("context", {}):
		var expected = definition.context[key]
		var actual = context.get(key, null)
		if expected is String and expected == "any":
			# “any”表示只要求该字段有意义（例如 branch 必须存在），不比较具体值。
			if actual == null:
				return false
			if actual is bool and not actual:
				return false
			if not actual is bool and str(actual) == "":
				return false
			continue
		if actual is bool or expected is bool:
			# 缺失字段为 null；Godot 不允许把 null 直接传给 bool()。
			if not actual is bool or not expected is bool or actual != expected:
				return false
			continue
		# JSON 里的数字一律是 float，而事件上下文可能是 int：必须按数值比较。
		if (actual is int or actual is float) and (expected is int or expected is float):
			if not is_equal_approx(float(actual), float(expected)):
				return false
			continue
		if str(actual) != str(expected):
			return false
	for key in definition.get("min_context", {}):
		if float(context.get(key, 0)) < float(definition.min_context[key]):
			return false
	return true

# ---------------------------------------------------------------- 存档

func write() -> void:
	if not persist:
		return
	var config := ConfigFile.new()
	config.set_value("meta", "version", SAVE_VERSION)
	for definition in definitions:
		var id := str(definition.id)
		config.set_value("progress", id, count(id))
		if str(definition.get("kind", "")) == "set":
			config.set_value("distinct", id, sets.get(id, {}).keys())
		config.set_value("unlocked", id, is_unlocked(id))
		if unlocked_date(id) != "":
			config.set_value("unlocked_at", id, unlocked_date(id))
	for key in legacy:
		var parts := str(key).split("/", true, 1)
		if parts.size() == 2:
			config.set_value(parts[0], parts[1], legacy[key])
	var error := config.save(save_path)
	if error != OK:
		push_warning("成就保存失败：%s" % error)
