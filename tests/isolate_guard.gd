extends RefCounted
## 测试隔离护栏：自动化检查只允许在“沙盒 user://”里运行。
##
## 背景（真实事故）：多个工作树共用同一个 user:// 目录，测试脚本一旦写真实档案
## （achievements.cfg / story.cfg / debug-backup/），就会污染开发者的真实进度。
## 因此：只要 user:// 不是沙盒路径，测试立刻退出，不做任何事。
##
## 沙盒的建立方式见 tools/test_isolated.py（临时项目副本 + custom_user_dir_name）。
##
## ────────────────────────────────────────────────────────────────────────
## 为什么判定只看路径，不看环境变量
##
## 本文件此前有一条**纯环境变量自证**分支：
##
##     var marker := OS.get_environment("EMBERWATCH_TEST_SANDBOX")
##     if marker != "" and marker != "0":
##         return true          # ← 已删除
##
## 它可被任意伪造：
##
##     EMBERWATCH_TEST_SANDBOX=1 godot --path <真实仓库> --script tests/smoke.gd
##
## 该命令会让 is_sandbox() 直接返回 true，而真实仓库的 project.godot 没有
## use_custom_user_dir，于是 OS.get_user_data_dir() 就是开发者真实存档目录
## （~/Library/Application Support/Godot/app_userdata/余烬守夜人 · Emberwatch），
## 测试照常写入 —— 两道防线（本护栏 + .claude/hooks/guard-isolation.py）同时穿透。
## 该环境变量在全仓库只有那一处引用，tools/test_isolated.py 根本不设置它
## （它走 build_sandbox() 改 custom_user_dir_name），属纯冗余分支，删除不影响合法路径。
##
## 收紧后真正要回答的问题只有一个：**user:// 是不是沙盒**。这是语义上恰好正确的
## 口径——只要能伪造出「user:// 指向沙盒目录」，威胁就已经解除（写的是沙盒而非真实存档）。
## 因此不引入 nonce/令牌一类认证机制，那属于过度设计。
##
## 前缀必须与 tools/test_isolated.py 的 sandbox_name 一致；两者若漂移，
## 所有套件都会在 require_sandbox 处立刻失败（响亮的失败，不是静默放行）。
const SANDBOX_PREFIX := "EmberwatchSandbox-"


## user:// 是否指向沙盒。**纯函数**：不读环境、不碰文件系统，因此可以被
## tests/sandbox_guard.gd 零副作用地断言——即使判定逻辑写错，测试也不会污染真实存档。
static func _is_sandbox_path(user_dir: String) -> bool:
	## 去掉结尾分隔符：带尾斜杠时 get_file() 会返回空串。
	var trimmed := user_dir.rstrip("/\\")
	if trimmed == "":
		return false
	return trimmed.get_file().begins_with(SANDBOX_PREFIX)


static func is_sandbox() -> bool:
	return _is_sandbox_path(OS.get_user_data_dir())


## 返回 true 表示可以继续；false 表示已请求退出（调用方必须直接 return）。
static func require_sandbox(suite: String) -> bool:
	if is_sandbox():
		print("[isolate] %s 运行在沙盒 user://：%s" % [suite, OS.get_user_data_dir()])
		return true
	push_error("FAIL: %s 未在隔离环境运行，已中止（user://=%s）" % [suite, OS.get_user_data_dir()])
	print("FAIL: %s 未在隔离环境运行。请使用 python3 tools/test_isolated.py 运行测试。" % suite)
	Engine.get_main_loop().quit(2)
	return false
