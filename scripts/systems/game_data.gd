extends RefCounted
## 数据集中加载；导出时 data/*.json 必须包含在包内。
var characters: Array
var relics: Array
var modes: Array
var enemies: Dictionary
var stages: Array
var upgrades: Array
var achievements: Array
var release_notes: Dictionary
func _init() -> void:
	characters = read_json("res://data/characters.json")
	relics = read_json("res://data/relics.json")
	modes = read_json("res://data/modes.json")
	enemies = read_json("res://data/enemies.json")
	stages = read_json("res://data/stages.json")
	upgrades = read_json("res://data/upgrades.json")
	achievements = read_json("res://data/achievements.json")
	release_notes = read_json("res://data/release_notes.json")
func read_json(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	assert(file != null, "无法读取数据：" + path)
	var value = JSON.parse_string(file.get_as_text())
	assert(value != null, "JSON 格式错误：" + path)
	return value
