extends SceneTree
## 沙盒判定规则自检（Test Safety / 隔离红线）。
##
## 事故：tests/isolate_guard.gd 曾有一条纯环境变量自证分支，`EMBERWATCH_TEST_SANDBOX`
## 非空即判定为沙盒。于是
##
##     EMBERWATCH_TEST_SANDBOX=1 godot --path <真实仓库> --script tests/smoke.gd
##
## 可以同时穿透本护栏与 .claude/hooks/guard-isolation.py 两道防线，把测试写进
## 开发者真实 user://（AGENTS.md 红线，已真实发生过一次）。
##
## 本套件只做**纯断言**：不实例化主场景、不启动模拟、不碰任何 user:// 路径。
## 因此即使判定逻辑将来再次写错，跑这个套件本身也不会污染真实存档——这一点是
## 有意的：验证安全机制的测试，不能自己成为风险。
##
## 它同时含一条**静态守卫**：直接扫描 isolate_guard.gd 的源码，确认那条环境变量
## 口子没有被重新加回来。
const Isolate = preload("res://tests/isolate_guard.gd")
const GUARD_PATH := "res://tests/isolate_guard.gd"
## 与 tools/test_isolated.py 的 build_sandbox() 生成的形态一致：
##   sandbox_name = f"EmberwatchSandbox-{stamp}-{os.getpid()}"
const SAMPLE_SANDBOX := "/Users/dev/Library/Application Support/EmberwatchSandbox-20260929-013519-39796"
const REAL_USER_DIR := "/Users/dev/Library/Application Support/Godot/app_userdata/余烬守夜人 · Emberwatch"

var checks := 0
var failures := 0


func _initialize() -> void:
	if not Isolate.require_sandbox("sandbox_guard"):
		return
	call_deferred("run")


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)


## 逐行剔除**整行注释**后再返回，供静态守卫扫描。
##
## 为什么需要它：isolate_guard.gd 的文档注释里必须写出那个被删除的标识符，
## 才能说清「为什么删掉它」。若把注释一并扫描，说明本身会被判成违规——
## 于是作者只能删掉解释，反而让下一个人不知道那条口子为什么不能加回来。
## 守卫要管的是代码，不是文档。
func _code_only(source: String) -> String:
	var kept: Array[String] = []
	for line in source.split("\n"):
		if line.strip_edges().begins_with("#"):
			continue
		kept.append(line)
	return "\n".join(kept)


func run() -> void:
	# ---------------------------------------------------------- 1. 必须拒绝
	check(not Isolate._is_sandbox_path(REAL_USER_DIR),
		"真实存档路径不得判为沙盒：" + REAL_USER_DIR)

	## 路径里出现 Sandbox 不等于沙盒——旧实现用整条路径的子串匹配，
	## 只要用户名或上层目录含 Sandbox 就会误判为隔离环境。
	check(not Isolate._is_sandbox_path("/Users/SandboxUser/Library/Application Support/Godot/app_userdata/Emberwatch"),
		"用户名含 Sandbox 不得误判为沙盒")
	check(not Isolate._is_sandbox_path("/Users/dev/Library/Application Support/Sandbox"),
		"目录名恰好是 Sandbox 但无前缀，不得判为沙盒")
	check(not Isolate._is_sandbox_path("/Users/dev/Library/Application Support/EmberwatchSandboxX-1-2"),
		"前缀相似但不是 EmberwatchSandbox- ，不得判为沙盒")
	check(not Isolate._is_sandbox_path("/Users/dev/Library/Application Support/EmberwatchSandbox"),
		"只有前缀没有后续段，不得判为沙盒")
	check(not Isolate._is_sandbox_path(""),
		"空路径不得判为沙盒")
	check(not Isolate._is_sandbox_path("////"),
		"只有分隔符的路径不得判为沙盒")

	# ---------------------------------------------------------- 2. 必须放行
	check(Isolate._is_sandbox_path(SAMPLE_SANDBOX),
		"合法沙盒必须放行：" + SAMPLE_SANDBOX)
	check(Isolate._is_sandbox_path(SAMPLE_SANDBOX + "/"),
		"带尾斜杠的合法沙盒必须放行")

	# ---------------------------------------------------------- 3. 本次运行本身
	## 关键性质：判定只能依赖 user:// 路径，不能依赖任何环境变量。
	## 本套件正跑在 tools/test_isolated.py 建立的沙盒里，因此仅凭路径就必须通过。
	## 删掉环境变量分支之后这条断言仍然成立，正是它把口子钉死。
	check(Isolate._is_sandbox_path(OS.get_user_data_dir()),
		"仅凭 user:// 路径即可判定为沙盒：" + OS.get_user_data_dir())
	check(Isolate.is_sandbox(),
		"is_sandbox() 在沙盒内必须为真")

	# ---------------------------------------------------------- 4. 静态守卫
	## 防止那条环境变量自证分支被重新加回来。这是本套件存在的首要理由：
	## 运行时断言无法覆盖「有人写了一个只看环境变量的分支」这种情况。
	var source := FileAccess.get_file_as_string(GUARD_PATH)
	check(not source.is_empty(), "能读到隔离护栏源码：" + GUARD_PATH)
	var code := _code_only(source)
	check(not code.contains("EMBERWATCH_TEST_SANDBOX"),
		"isolate_guard.gd 的代码不得再引用 EMBERWATCH_TEST_SANDBOX（可被伪造的自证口子）")
	check(not code.contains("OS.get_environment"),
		"isolate_guard.gd 的沙盒判定不得读取任何环境变量")
	check(source.contains("SANDBOX_PREFIX"),
		"isolate_guard.gd 应保留显式的沙盒前缀常量")

	print(("PASS" if failures == 0 else "FAIL") + ": %d sandbox-guard checks" % checks)
	print("SANDBOX-GUARD-CLEAN: checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
