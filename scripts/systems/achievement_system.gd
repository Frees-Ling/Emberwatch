extends RefCounted
## 事件驱动的本地成就；永久进度不改变局内数值。
signal unlocked(definition: Dictionary)
const SAVE_VERSION := 1
var definitions: Array = []
var progress: Dictionary = {}
var save_path := "user://achievements.cfg"
var persist := true

func _init(source: Array = [], path: String = "user://achievements.cfg") -> void:
	definitions = source
	save_path = path
	var config := ConfigFile.new()
	if config.load(save_path) != OK: return
	# 未知旧字段保留在配置文件中；当前只读已知ID，避免重命名时错解锁。
	for definition in definitions:
		var id: String = definition.id
		progress[id] = clampi(int(config.get_value("progress", id, 0)), 0, int(definition.target))

func record(event: String, context: Dictionary = {}) -> Array[String]:
	var gained: Array[String] = []
	var changed := false
	for definition in definitions:
		if definition.event != event: continue
		if definition.difficulty != "any" and definition.difficulty != context.get("difficulty", ""): continue
		if definition.mode != "any" and definition.mode != context.get("mode", ""): continue
		var id: String = definition.id
		var before: int = int(progress.get(id, 0))
		var target: int = int(definition.target)
		if before >= target: continue
		progress[id] = mini(target, before + 1)
		changed = true
		if progress[id] == target:
			gained.append(id)
			unlocked.emit(definition)
	if changed: write()
	return gained

func count(id: String) -> int:
	return int(progress.get(id, 0))

func write() -> void:
	if not persist: return
	var config := ConfigFile.new()
	config.set_value("meta", "version", SAVE_VERSION)
	for definition in definitions:
		config.set_value("progress", definition.id, count(definition.id))
	var error := config.save(save_path)
	if error != OK: push_warning("成就保存失败：%s" % error)
