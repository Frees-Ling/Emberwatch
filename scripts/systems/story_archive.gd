extends RefCounted
## 故事记录独立于局内构筑；不保存半局，不提供永久数值强化。
var memories: Array[String] = []
var victories := 0
var best_cycle := 0
var save_path := "user://story.cfg"
var persist := true

func _init(path: String = "user://story.cfg") -> void:
	save_path = path
	var config := ConfigFile.new()
	if config.load(save_path) != OK: return
	for id in config.get_value("story", "memories", []):
		if id is String and not id in memories: memories.append(id)
	victories = maxi(0, int(config.get_value("story", "victories", 0)))
	best_cycle = maxi(0, int(config.get_value("story", "best_cycle", 0)))

func remember(id: String) -> void:
	if not id in memories:
		memories.append(id)
		write()

func record(won: bool, cycle: int) -> void:
	if won: victories += 1
	best_cycle = maxi(best_cycle, cycle)
	write()

func write() -> void:
	if not persist: return
	var config := ConfigFile.new()
	config.set_value("story", "memories", memories)
	config.set_value("story", "victories", victories)
	config.set_value("story", "best_cycle", best_cycle)
	var error := config.save(save_path)
	if error != OK: push_warning("故事记录保存失败：%s" % error)
