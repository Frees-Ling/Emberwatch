extends RefCounted
## 数据集中加载；导出时 data/*.json 必须包含在包内。
var characters: Array
var relics: Array
var modes: Array
var enemies: Dictionary
var stages: Array
var upgrades: Array
var achievements: Variant
var release_notes: Dictionary
var story: Dictionary
var items: Dictionary
var maps: Dictionary
var spawns: Dictionary
var briefings: Dictionary
var rests: Dictionary
## v0.6.0：关卡个性（逐幕地图主题 / 落焰 / 祭坛）与教程文本。
var levels: Dictionary
var tutorial: Dictionary
var builds: Dictionary
var progression: Dictionary
func _init() -> void:
	characters = read_json("res://data/characters.json")
	relics = read_json("res://data/relics.json")
	modes = read_json("res://data/modes.json")
	enemies = read_json("res://data/enemies.json")
	stages = read_json("res://data/stages.json")
	upgrades = read_json("res://data/upgrades.json")
	achievements = read_json("res://data/achievements.json")
	release_notes = read_json("res://data/release_notes.json")
	var version_config: Dictionary = read_json("res://data/version.json")
	release_notes["version"] = version_config.version
	release_notes["title"] = version_config.title
	story = read_json("res://data/story.json")
	items = read_json("res://data/items.json")
	maps = read_json("res://data/maps.json")
	spawns = read_json("res://data/spawns.json")
	briefings = read_json("res://data/briefings.json")
	rests = read_json("res://data/rests.json")
	levels = read_json("res://data/levels.json")
	tutorial = read_json("res://data/tutorial.json")
	builds = read_json("res://data/builds.json")
	progression = read_json("res://data/progression.json")
func read_json(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	assert(file != null, "无法读取数据：" + path)
	var value = JSON.parse_string(file.get_as_text())
	assert(value != null, "JSON 格式错误：" + path)
	return value
func mode_index(id: String) -> int:
	for i in range(modes.size()):
		if str(modes[i].id) == id:
			return i
	return 0
