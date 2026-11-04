extends SceneTree
## 状态词表守卫（BAL-017）。**纯静态**：不实例化主场景、不跑模拟、不碰 user://。
##
## 为什么需要它：C19 我先写了个词法检查（`state = "字面量"` 对比 `state == "字面量"`），
## 报出 6 个「从未被赋值」的状态——**那个结果是错的**。原因是当时的检查
## 忽略了两种写法：三目 `state = "won" if ... else "lost"`，以及间接赋值
## `state = target`。后者让「任何字面量都可能被赋进去」，于是词法分析**答不了**这个问题。
##
## 这一版换了做法，并把「答不了」变成一条**断言**：
##   · 先枚举**全部写入点**：字面量赋值直接收下；
##   · 遇到间接赋值（`state = <标识符>`），去找同文件里的 `match <标识符>:`
##     并把它的 arm 字面量当作该赋值可能写入的值；
##   · **解析不了就 FAIL**——"答不了"必须是显式结果，不能静默当成"没问题"。
##     （这一条是本守卫存在的核心理由；否则它和 C19 那个错的检查没有区别。）
##
## 它守的性质是：**任何被读取的状态值，都必须先被写过。**
## 违反即「幽灵状态值」——`if state in ["lost", "ghost"]` 里的 `ghost` 永远为假，
## 读代码的人却会以为那条分支活着。
const TARGET := "res://scripts/main.gd"

var checks := 0
var failures := 0


func _initialize() -> void:
	var Isolate = preload("res://tests/isolate_guard.gd")
	if not Isolate.require_sandbox("state_vocab"):
		return
	call_deferred("run")


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)


func _re(pattern: String) -> RegEx:
	var r := RegEx.new()
	r.compile(pattern)
	return r


## 逐行剔除整行注释：`## ` 开头的说明里必然会写到状态名（否则说不清为什么禁），
## 扫进去会把解释本身判成违规。守卫管代码，不管文档（同 sandbox_guard 的做法）。
func _code_only(text: String) -> String:
	var kept: Array[String] = []
	for line in text.split("\n"):
		var stripped := line.strip_edges()
		if stripped.begins_with("#"):
			continue
		kept.append(line)
	return "\n".join(kept)


func run() -> void:
	var source := FileAccess.get_file_as_string(TARGET)
	check(not source.is_empty(), "能读到：" + TARGET)
	if source.is_empty():
		print("FAIL: 0 state-vocab checks (源码不可读)")
		quit(1)
		return
	var code := _code_only(source)

	# ---------------------------------------------------------- 1 枚举写入点
	## 逐**行**收：一行里的 `state =` 可能带多个字面量——
	## 三目 `state = "won" if ... else "lost"` 只取第一个就会漏掉 `lost`
	## （第一版就是这么漏的，于是把明明写过的 `lost`/`credits` 报成幽灵）。
	var written := {}
	var literal_on_line := _re('"([a-z_]+)"')
	for line in code.split("\n"):
		var has_assign := _re('\\bstate\\s*=(?!=)').search(line) != null
		if not has_assign:
			continue
		for m in literal_on_line.search_all(line):
			written[m.get_string(1)] = true

	# 间接赋值：state = <标识符>（不是字面量、不是调用）。
	## `(?m)` 不能省：Godot 的 RegEx 默认**不是多行模式**，
	## 不加的话 `\s*$` 只在**整个文件**结尾匹配，于是这个正则一条都匹配不到，
	## 下面的 match-arm 解析整段被跳过——`credits` 便会假报成幽灵（第一版就是这样）。
	# Godot属性setter赋值写底层值。仅忽略这个声明块中的原样参数转发；
	# 块外即便也叫value，仍需追溯来源，不能把同名变量全局放行。
	var setter := _re('(?m)^var state[^\\n]*:\\n\\tset\\(value\\):\\n((?:\\t\\t[^\\n]*\\n)+)').search(code)
	var indirect_names := {}
	for m in _re('(?m)\\bstate\\s*=\\s*([A-Za-z_][A-Za-z0-9_]*)\\s*$').search_all(code):
		if setter != null and m.get_string(1)=="value" and m.get_start()>=setter.get_start() and m.get_end()<=setter.get_end(): continue
		indirect_names[m.get_string(1)] = true
	var unresolvable: Array[String] = []
	for name in indirect_names:
		var arm := _re('match\\s+' + name + '\\s*:')
		var hit := arm.search(code)
		if hit == null:
			unresolvable.append(name)
			continue
		## arm 形如 `"a", "b", "c":  <body>`：取冒号**之前**的全部字面量。
		## 只取第一个会漏掉同一 arm 里的其它值（第一版就是这么漏掉 credits 的）。
		var tail := code.substr(hit.get_end())
		var index := 0
		for line in tail.split("\n"):
			index += 1
			if index > 400:
				break
			var stripped := line.strip_edges()
			if stripped == "":
				continue
			if stripped.begins_with("_:"):
				break
			var colon := stripped.find(":")
			if colon < 0:
				continue
			for m2 in literal_on_line.search_all(stripped.substr(0, colon)):
				written[m2.get_string(1)] = true

	# ---------------------------------------------------------- 2 枚举读取点
	var read := {}
	for m in _re('\\bstate\\s*==\\s*"([a-z_]+)"').search_all(code):
		read[m.get_string(1)] = true
	for m in _re('\\bstate\\s*!=\\s*"([a-z_]+)"').search_all(code):
		read[m.get_string(1)] = true
	for m in _re('\\bstate\\s+in\\s*\\[([^\\]]*)\\]').search_all(code):
		for v in _re('"([a-z_]+)"').search_all(m.get_string(1)):
			read[v.get_string(1)] = true

	# ---------------------------------------------------------- 3 断言
	check(written.size() >= 8, "枚举到足够多的写入值（实际 %d）" % written.size())
	check(read.size() >= 8, "枚举到足够多的读取值（实际 %d）" % read.size())
	# 「答不了」必须是显式失败：出现无法解析的间接赋值时，本守卫的结果不可信。
	check(unresolvable.is_empty(),
		"所有间接赋值都能解析（找不到 match 的：%s）——解析不了时本守卫答不了这个问题"
		% str(unresolvable))

	var ghosts: Array[String] = []
	for value in read:
		if not written.has(value):
			ghosts.append(value)
	ghosts.sort()
	check(ghosts.is_empty(),
		"没有幽灵状态值：被读取的每个状态都必须先被写过。幽灵值：%s" % str(ghosts))
	if not ghosts.is_empty():
		for g in ghosts:
			print("STATE-GHOST: " + g)

	print("[state_vocab] 写入 %d 种 / 读取 %d 种 / 幽灵 %d 种"
		% [written.size(), read.size(), ghosts.size()])
	print(("PASS" if failures == 0 else "FAIL") + ": %d state-vocab checks" % checks)
	print("STATE-VOCAB-CLEAN: checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
