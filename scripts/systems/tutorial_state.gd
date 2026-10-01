extends RefCounted
const Storage = preload("res://scripts/systems/player_storage.gd")
## 新手说明的"看过就不再自动弹"状态。
##
## 单独写在 user://tutorial.cfg，与剧情档案（story.cfg）和成就（achievements.cfg）分开：
## 重置进度不会连带把"已经学会怎么守灯"这件事一起清掉；
## 测试里 persist=false 时完全不落盘（见 tests/tutorial.gd 与 tools/test_isolated.py）。
##
## 只记录"看过哪些说明/提示"，不记录任何战斗数值，也不参与成就判定。
var path := "user://tutorial.cfg"
var persist := true
var seen: Dictionary = {}

func _init(save_path: String = "") -> void:
	path = Storage.path("tutorial.cfg") if save_path == "" else save_path
	load_seen()

func load_seen() -> void:
	seen.clear()
	if not FileAccess.file_exists(path):
		return
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	# 首次运行时文件里还没有 "seen" 段：直接调用 get_section_keys() 会打引擎 ERROR，
	# 而"首次运行"正是最常见的情况。先问 has_section()。
	if not config.has_section("seen"):
		return
	for key in config.get_section_keys("seen"):
		seen[str(key)] = true

func has_seen(key: String) -> bool:
	return bool(seen.get(key, false))

## 首次看到时返回 true，调用方据此决定要不要弹说明；重复调用只会返回 false。
func mark_seen(key: String) -> bool:
	if has_seen(key):
		return false
	seen[key] = true
	write()
	return true

## 首次满足条件时返回 true（不写盘），用于战斗中的语境提示。
func first_time(key: String) -> bool:
	return mark_seen(key)

func forget_all() -> void:
	seen.clear()
	write()

func write() -> void:
	if not persist:
		return
	var config := ConfigFile.new()
	for key in seen:
		config.set_value("seen", key, true)
	config.save(path)
