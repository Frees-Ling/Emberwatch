extends RefCounted
const Storage = preload("res://scripts/systems/player_storage.gd")
## 故事记录独立于局内构筑：章节记忆、结局、跨线回响都写在本机，不保存半局，也不提供永久数值强化。
## 所有容器都有上限，回响只保存剧情数据里声明 persist 的旗标。
const MAX_MEMORIES := 96
const MAX_ENDINGS := 24
const MAX_ECHOES := 24
var memories: Array[String] = []
var endings: Array[String] = []
var echoes: Dictionary = {}
var victories := 0
var best_cycle := 0
var save_path := "user://story.cfg"
var persist := true

func _init(path: String = "") -> void:
	save_path = Storage.path("story.cfg") if path == "" else path
	var config := ConfigFile.new()
	if config.load(save_path) != OK: return
	for id in config.get_value("story", "memories", []):
		if id is String and not id in memories and memories.size() < MAX_MEMORIES:
			memories.append(id)
	for id in config.get_value("story", "endings", []):
		if id is String and not id in endings and endings.size() < MAX_ENDINGS:
			endings.append(id)
	var stored = config.get_value("story", "echoes", {})
	if stored is Dictionary:
		for key in stored:
			if echoes.size() >= MAX_ECHOES: break
			if bool(stored[key]): echoes[str(key)] = true
	victories = maxi(0, int(config.get_value("story", "victories", 0)))
	best_cycle = maxi(0, int(config.get_value("story", "best_cycle", 0)))

func remember(id: String) -> void:
	if id in memories or memories.size() >= MAX_MEMORIES:
		return
	memories.append(id)
	write()

## 结局只记录一次；重复抵达同一结局不会让记录无限增长。
func record_ending(id: String, labels: Array = []) -> bool:
	var fresh := not id in endings
	if fresh and endings.size() < MAX_ENDINGS:
		endings.append(id)
	for label in labels:
		if echoes.size() >= MAX_ECHOES:
			break
		echoes[str(label)] = true
	write()
	return fresh

## 跨线回响：只保存剧情数据声明 persist 的旗标 key；返回本次新增的键（成就事件用）。
func record_echoes(keys: Array) -> Array[String]:
	var fresh: Array[String] = []
	var changed := false
	for key in keys:
		if echoes.size() >= MAX_ECHOES and not echoes.has(str(key)):
			break
		if not bool(echoes.get(str(key), false)):
			echoes[str(key)] = true
			fresh.append(str(key))
			changed = true
	if changed:
		write()
	return fresh

func echo_count() -> int:
	var total := 0
	for key in echoes:
		if bool(echoes[key]):
			total += 1
	return total

func record(won: bool, cycle: int) -> void:
	if won: victories += 1
	best_cycle = maxi(best_cycle, cycle)
	write()

func write() -> void:
	if not persist: return
	var config := ConfigFile.new()
	config.set_value("story", "memories", memories)
	config.set_value("story", "endings", endings)
	config.set_value("story", "echoes", echoes)
	config.set_value("story", "victories", victories)
	config.set_value("story", "best_cycle", best_cycle)
	var error := config.save(save_path)
	if error != OK: push_warning("故事记录保存失败：%s" % error)
