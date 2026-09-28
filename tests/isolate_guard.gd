extends RefCounted
## 测试隔离护栏：自动化检查只允许在“沙盒 user://”里运行。
##
## 背景（真实事故）：两个工作树共用同一个 user:// 目录，测试脚本一旦写真实档案
## （achievements.cfg / story.cfg / debug-backup/），就会污染开发者的真实进度。
## 因此：只要 user:// 不是沙盒路径，测试立刻退出，不做任何事。
##
## 沙盒的建立方式见 tools/test_isolated.py（临时项目副本 + custom_user_dir_name）。

static func is_sandbox() -> bool:
	var marker := OS.get_environment("EMBERWATCH_TEST_SANDBOX")
	if marker != "" and marker != "0":
		return true
	var dir := OS.get_user_data_dir()
	return dir.find("Sandbox") >= 0 or dir.find("sandbox") >= 0

## 返回 true 表示可以继续；false 表示已请求退出（调用方必须直接 return）。
static func require_sandbox(suite: String) -> bool:
	if is_sandbox():
		print("[isolate] %s 运行在沙盒 user://：%s" % [suite, OS.get_user_data_dir()])
		return true
	push_error("FAIL: %s 未在隔离环境运行，已中止（user://=%s）" % [suite, OS.get_user_data_dir()])
	print("FAIL: %s 未在隔离环境运行。请使用 python3 tools/test_isolated.py 运行测试。" % suite)
	Engine.get_main_loop().quit(2)
	return false
