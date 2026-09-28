extends SceneTree
## v0.4.1 复现脚本：把"对话层旁白/说话人与正文、进度、跳过控件重叠"这一用户反馈
## 在真实 SceneTree + 真实渲染里跑出来，并输出每个控件的全局矩形，供人工与自动断言对照。
##
## 用法（必须隔离）：
##   python3 tools/test_isolated.py --suites repro --keep
## 截图写到沙盒的 res://docs/repro-*.png；几何数据打到 stdout。
##
## 这个脚本只做"观察与记录"，不做修复断言：它先证明问题存在，修复后再用 tests/dialogue_ui.gd 断言。
var game
var out_dir := "res://docs/"

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("repro"):
		return
	call_deferred("run")

func snapshot(name: String) -> void:
	game.ui.refresh()
	game.view.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path := out_dir + name
	root.get_texture().get_image().save_png(path)
	print("[repro] 截图 %s" % path)

## 控件在画布坐标系里的矩形：沿父链累加 position。
## 不用 get_global_rect()：容器在隐藏状态下不排序子节点，返回的是未布局的最小尺寸，
## 会让"看起来没重叠"变成假结论。
func canvas_rect(control: Control) -> Rect2:
	var origin := Vector2.ZERO
	var node: Node = control
	while node is Control:
		origin += (node as Control).position
		node = node.get_parent()
	return Rect2(origin, control.size)

## 打印对话层关键控件的矩形；重叠判定用面积交集，避免"看着像"。
func dump(label: String) -> void:
	var layer = game.ui.dialogue_layer
	var rects := {
		"panel": canvas_rect(layer.panel),
		"portrait": canvas_rect(layer.portrait),
		"title": canvas_rect(layer.title_label),
		"speaker": canvas_rect(layer.speaker_label),
		"body": canvas_rect(layer.body),
		"progress": canvas_rect(layer.progress),
		"hint": canvas_rect(layer.hint),
	}
	if is_instance_valid(layer.skip_button):
		rects["skip"] = canvas_rect(layer.skip_button)
	print("[repro] === %s === 说话人=%s 旁白=%s 立绘=%s 正文=%d字 溢出=%s 逻辑分辨率=%s" % [label, layer.speaker_value(), str(layer.portrait.is_narration()), layer.portrait.fallback_kind(), layer.full_text.length(), str(layer.body_overflowing()), str(root.content_scale_size)])
	for key in rects:
		var r: Rect2 = rects[key]
		print("[repro]   %-9s pos=(%6.1f,%6.1f) size=(%6.1f,%6.1f) end=(%6.1f,%6.1f)" % [key, r.position.x, r.position.y, r.size.x, r.size.y, r.end.x, r.end.y])
	# panel 是容器，必然"包含"所有子控件，不属于重叠缺陷，比较时排除。
	var keys: Array = rects.keys()
	keys.erase("panel")
	for i in range(keys.size()):
		for j in range(i + 1, keys.size()):
			var a: Rect2 = rects[keys[i]]
			var b: Rect2 = rects[keys[j]]
			var inter := a.intersection(b)
			if inter.size.x > 0.5 and inter.size.y > 0.5:
				print("[repro]   !! 重叠 %s × %s = %.1f×%.1f @ (%.1f,%.1f)" % [keys[i], keys[j], inter.size.x, inter.size.y, inter.position.x, inter.position.y])
	# 超出屏幕的部分：逻辑尺寸之外的内容玩家看不到。
	var canvas := Vector2(root.content_scale_size) if root.content_scale_size.x > 0 else Vector2(root.get_visible_rect().size)
	for key in rects:
		var r: Rect2 = rects[key]
		if r.end.y > canvas.y + 0.5 or r.position.y < -0.5:
			print("[repro]   !! %s 纵向越界：%.1f..%.1f（画布高 %.0f）" % [key, r.position.y, r.end.y, canvas.y])
		if r.end.x > canvas.x + 0.5:
			print("[repro]   !! %s 横向越界：%.1f..%.1f（画布宽 %.0f）" % [key, r.position.x, r.end.x, canvas.x])

func set_canvas(width: int, height: int) -> void:
	root.content_scale_size = Vector2i(width, height)
	DisplayServer.window_set_size(Vector2i(width, height))
	await process_frame
	await process_frame

## 播放一组对话并**把打字机推到底**：测量必须在"整段文字都已显示"这个最坏情况下做，
## 否则短帧里的空白会被误判成"没有溢出"。state 保持 story，_physics_process 不会跑 simulate。
## 注意：不能无脑连按 advance——多按一次就会翻到下一行、最后直接把整段结束掉。
func play_lines(title: String, lines: Array) -> void:
	game.state = "story"
	game.ui.panel.hide()
	var layer = game.ui.dialogue_layer
	layer.play(title, lines, func(): pass)
	for i in range(4):
		if not layer.playing or layer.shown >= layer.full_text.length():
			break
		layer.advance()
	await create_timer(0.35).timeout

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements.persist = false
	await set_canvas(1280, 800)

	# --- 1. 旧三幕的开场：三行全部是旁白（who 为空），也就是玩家最常看到的形态 ---
	game.selected_mode = game.data.mode_index("campaign")
	game.selected_character = 0
	game.start_run("story")
	game.ui.skip_transition()
	var layer = game.ui.dialogue_layer
	for i in range(4):
		if not layer.playing or layer.shown >= layer.full_text.length():
			break
		layer.advance()
	await create_timer(0.4).timeout
	dump("旧三幕开场（旁白+角色混排）")
	await snapshot("repro-narration-campaign.png")

	# --- 2. 旁白与角色说话混排（长文本） ---
	await play_lines("第一章 · 断灯城门", [
		{"who": "", "text": "城门在夜里第二次熄灭。岚把断链绕在手腕上，链节硌着旧伤；她数着呼吸，等灰影先动。"},
		{"who": "弥", "text": "断链还在你手上？岚，那不是锁链，是钟楼的紧急索。十二年前剪断它的人，得自己去把它接回去。"},
		{"who": "", "text": "远处传来钟楼的方向，一声、两声，然后什么都没有了。"},
	])
	dump("旁白+角色混排")
	await snapshot("repro-mixed-long.png")

	# --- 3. 全部说话人：有立绘的、有别名映射的、没有映射的、空名字 ---
	var speakers: Array = ["岚", "守夜人岚", "砚", "朔", "弥", "织灯人弥", "城门守骸", ""]
	for who in speakers:
		await play_lines("说话人检查", [{"who": who, "text": "这一行用来检查说话人信息层：%s。" % (who if who != "" else "（旁白）")}])
		dump("说话人=" + (who if who != "" else "<空>"))
	await snapshot("repro-speaker-unknown.png")

	# --- 4. 极端长文本：一次性塞满，看文本区是否溢出面板 ---
	var long_text := ""
	for i in range(9):
		long_text += "灰潮退下去又涌上来，灯芯在风里明灭；岚把最后一枚火种按进灯座，指节被烫得发白。"
	await play_lines("极端长文本", [{"who": "岚", "text": long_text}])
	dump("极端长文本")
	await snapshot("repro-long-text.png")

	# --- 5. 较窄的逻辑分辨率：canvas_items 拉伸下会不会重排、会不会越界 ---
	for size in [Vector2i(1152, 720), Vector2i(1024, 640)]:
		await set_canvas(size.x, size.y)
		await play_lines("窄画布", [{"who": "", "text": "城门在夜里第二次熄灭。岚把断链绕在手腕上。"}])
		dump("窄画布 %dx%d" % [size.x, size.y])
		await snapshot("repro-narrow-%dx%d.png" % [size.x, size.y])
	await set_canvas(1280, 800)

	print("[repro] 完成：以上为复现记录，不代表修复结论")
	game.queue_free()
	await process_frame
	quit(0)
