extends RefCounted
## 所有默认玩家路径从这里取得。测试保持原user://接口，但其物理目录由隔离运行器独占。
## 正式包世代改变时只清理Godot分配给本游戏的user://，绝不触碰项目源码或其它应用。
const CONFIG := "res://data/version.json"
static func metadata() -> Dictionary:
	var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONFIG))
	return value if value is Dictionary else {}
static func domain() -> String:
	if OS.get_user_data_dir().rstrip("/\\").get_file().begins_with("EmberwatchSandbox-"): return "automated_test"
	return "debug" if OS.is_debug_build() else "release"
static func developer_enabled() -> bool:
	return domain() != "release" and bool(metadata().get("developer_tools_enabled", false))
static func path(name: String) -> String:
	if domain() == "automated_test": return "user://" + name
	var root := "user://domains/" + domain()
	DirAccess.make_dir_recursive_absolute(root)
	return root + "/" + name
## 可注入沙盒根目录进行破坏性重置验证；运行入口固定传user://。
static func prepare(root: String = "user://", selected_domain: String = "", generation: String = "") -> Error:
	var selected := domain() if selected_domain == "" else selected_domain
	if selected != "release": return OK
	var epoch := str(metadata().get("release_data_generation", "")) if generation == "" else generation
	if epoch == "": return ERR_INVALID_DATA
	var marker := root.path_join("release-generation.cfg")
	var state := ConfigFile.new()
	if state.load(marker) == OK and str(state.get_value("release", "generation", "")) == epoch: return OK
	var result := clear_directory(root)
	if result != OK: return result
	result = DirAccess.make_dir_recursive_absolute(root.path_join("domains/release"))
	if result != OK: return result
	state.clear()
	state.set_value("release", "generation", epoch)
	return state.save(marker)
static func clear_directory(root: String) -> Error:
	var directory := DirAccess.open(root)
	if directory == null: return DirAccess.get_open_error()
	for entry in directory.get_files():
		var error := DirAccess.remove_absolute(root.path_join(entry))
		if error != OK: return error
	for entry in directory.get_directories():
		var target := root.path_join(entry)
		# 符号链接只移除链接，绝不遍历指向的其它目录。
		if not directory.is_link(entry):
			var error := clear_directory(target)
			if error != OK: return error
		var removed := DirAccess.remove_absolute(target)
		if removed != OK: return removed
	return OK
