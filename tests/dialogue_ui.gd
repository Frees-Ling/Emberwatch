extends SceneTree
## 对话层专项检查（v0.5.0）：说话人信息层、旁白独立状态、控件不交叠、长文本可回看、缺图回退。
##
## 用户反馈的原问题是"立绘底部程序文字『旁白』与说话人/正文/其他 UI 重叠"。
## 这份脚本按"先能复现、再能回归"的顺序组织：
##   1 说话人信息层：谁在说话只出现一次，且来自数据；
##   2 旁白：不显示任何角色头像，也不重复写"旁白"；
##   3 有立绘的角色与缺图回退；
##   4 布局几何：任意文本长度、1280×800 与更窄的逻辑分辨率下控件两两不相交且不越界；
##   5 长文本：超出阅读区时必须可滚动，且滚动能把首行找回来；
##   6 数据侧：说话人已登记、行长在预算内、每章不是靠大段旁白推进。
##
## 只驱动公开接口，不改数据文件。
var game
var checks := 0
var failures := 0
var layer

const Isolate = preload("res://tests/isolate_guard.gd")
## 状态页的正文生成在 character_sheet.gd：'详细说明转移到已有界面' 的落点就是它，
## 断言时必须问同一个来源，不能自己在测试里另拼一份。
const Sheet = preload("res://scripts/ui/character_sheet.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("dialogue_ui"):
		return
	call_deferred("run")
	# 看门狗：脚本错误会中断 run()，没有它测试进程会挂住。
	var guard := create_timer(120.0)
	guard.timeout.connect(func():
		push_error("FAIL: dialogue_ui 测试超时")
		print("FAIL: dialogue_ui 测试超时（脚本错误中断了 run()）")
		quit(1))

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

## 控件在画布坐标系里的矩形：沿父链累加 position。
## 不用 get_global_rect()：容器在隐藏状态下不排序子节点，会返回未布局的最小尺寸，
## 那样"看起来没重叠"只是假象。
func canvas_rect(control: Control) -> Rect2:
	var origin := Vector2.ZERO
	var node: Node = control
	while node is Control:
		origin += (node as Control).position
		node = node.get_parent()
	return Rect2(origin, control.size)

## 播放一组对话并把打字机推到底——溢出与重叠都必须在这个最坏情况下测。
## to_last 为真时一路推进到最后一行；否则停在第一行。
## 不能无脑连按 advance：多按一次会翻到下一行、最后把整段结束掉。
func play(title: String, lines: Array, to_last: bool = false) -> void:
	game.state = "story"
	game.ui.panel.hide()
	layer.play(title, lines, func(): pass)
	var guard := 0
	while layer.playing and guard < 64:
		guard += 1
		if layer.shown < layer.full_text.length():
			layer.advance()
			continue
		if to_last and layer.index < layer.lines.size() - 1:
			layer.advance()
			continue
		break
	await create_timer(0.3).timeout
	# 打字机推到底之后排版还要两帧才稳定。
	await process_frame
	await process_frame

func set_canvas(width: int, height: int) -> void:
	root.content_scale_size = Vector2i(width, height)
	DisplayServer.window_set_size(Vector2i(width, height))
	await process_frame
	await process_frame
	await process_frame

## 统计对话层里可见 Label 上出现目标字符串的次数：用来证明"旁白"只写了一次。
func count_visible_text(needle: String) -> int:
	var total := 0
	var stack: Array = [layer]
	while not stack.is_empty():
		var node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
			if child is Label and (child as Label).is_visible_in_tree():
				total += (child as Label).text.count(needle)
	return total

## 对话层里可见控件的矩形，键名即控件角色，便于失败信息直接指出是谁。
func widget_rects() -> Dictionary:
	var result := {
		"portrait": canvas_rect(layer.portrait),
		"title": canvas_rect(layer.title_label),
		"speaker_name": canvas_rect(layer.speaker_label),
		"speaker_role": canvas_rect(layer.role_label),
		# 正文被 ScrollContainer 裁切：滚动后 Label 的矩形会伸到阅读区之外，
		# 玩家的可见区域是"Label 矩形 ∩ 滚动容器矩形"，重叠判定必须用后者。
		"body": canvas_rect(layer.scroll).intersection(canvas_rect(layer.body)),
		"progress": canvas_rect(layer.progress),
		"hint": canvas_rect(layer.hint),
		"skip": canvas_rect(layer.skip_button),
	}
	if not layer.portrait.visible:
		result.erase("portrait")
	return result

func check_layout(label: String) -> void:
	var canvas := Vector2(root.content_scale_size)
	var rects := widget_rects()
	var keys: Array = rects.keys()
	for i in range(keys.size()):
		for j in range(i + 1, keys.size()):
			var a: Rect2 = rects[keys[i]]
			var b: Rect2 = rects[keys[j]]
			var inter := a.intersection(b)
			check(inter.size.x <= 0.5 or inter.size.y <= 0.5,
				"%s：%s 与 %s 不重叠（交叠 %.1f×%.1f）" % [label, keys[i], keys[j], inter.size.x, inter.size.y])
	for key in keys:
		var r: Rect2 = rects[key]
		check(r.position.x >= -0.5 and r.end.x <= canvas.x + 0.5,
			"%s：%s 横向在画布内（%.1f..%.1f / %.0f）" % [label, key, r.position.x, r.end.x, canvas.x])
		check(r.position.y >= -0.5 and r.end.y <= canvas.y + 0.5,
			"%s：%s 纵向在画布内（%.1f..%.1f / %.0f）" % [label, key, r.position.y, r.end.y, canvas.y])
	check(rects["title"].end.y <= rects["speaker_name"].position.y + 0.5, label + "：标题条在说话人信息层之上")
	check(rects["speaker_role"].end.y <= rects["body"].position.y + 0.5, label + "：说话人信息层在正文之上")
	check(rects["body"].end.y <= rects["hint"].position.y + 0.5, label + "：正文在页脚之上")

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements.persist = false
	layer = game.ui.dialogue_layer
	await set_canvas(1280, 800)

	# ---------------------------------------------------------- 1. 说话人信息层与旁白
	print("[dialogue_ui] 1 说话人信息层与旁白状态")
	await play("第一章 · 断灯城门", [
		{"who": "", "text": "城门在夜里第二次熄灭。"},
		{"who": "弥", "text": "断链还在你手上？"},
		{"who": "砚", "text": "别动。你胸前那盏灯，是弥的织线。"},
		{"who": "城门守骸", "text": "……"},
	], true)
	check(layer.speaker_value() == "城门守骸", "推进到最后一行：" + layer.speaker_value())
	check(layer.speaker_label.text == "城门守骸", "姓名显示数据原文")
	check(layer.role_label.text.begins_with("身份未记录"), "未登记说话人给出中性身份：" + layer.role_label.text)
	check(layer.portrait.fallback_kind() == "fallback", "未登记说话人不借用任何角色立绘")
	check(not layer.portrait.has_portrait_texture(), "未登记说话人没有贴图")
	check(layer.speaker_label.get_theme_color("font_color") == Color("8fa9ad"), "未登记说话人使用中性色")
	check(layer.progress.text == "4 / 4", "进度显示最后一行：" + layer.progress.text)

	# 旁白：独立视觉状态
	await play("第一章 · 断灯城门", [{"who": "", "text": "城门在夜里第二次熄灭。"}])
	check(layer.speaker_value() == "", "旁白行的说话人为空串")
	check(layer.is_narration(), "旁白判定为 narration")
	check(layer.speaker_label.text == "旁白", "旁白在信息层里显示为『旁白』")
	check(layer.role_label.text.contains("没有人在说"), "旁白给出明确的状态说明：" + layer.role_label.text)
	check(layer.portrait.is_narration(), "旁白进入独立视觉状态")
	check(layer.portrait.fallback_kind() == "narration", "旁白的立绘状态是 narration")
	check(not layer.portrait.has_portrait_texture(), "旁白不显示任何角色头像")
	check(count_visible_text("旁白") == 1, "整个对话层里『旁白』只出现一次（实际 %d）" % count_visible_text("旁白"))
	check(not layer.speaker_label.text.contains("："), "姓名行不带冒号前缀")
	# 旧实现把说话人名画在立绘底部：现在立绘区域内不允许有任何文字控件。
	var portrait_rect: Rect2 = canvas_rect(layer.portrait)
	var text_in_portrait := 0
	var stack: Array = [layer]
	while not stack.is_empty():
		var node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
			if child is Label and (child as Label).is_visible_in_tree():
				var r: Rect2 = canvas_rect(child)
				if portrait_rect.intersects(r) and portrait_rect.intersection(r).get_area() > 0.0:
					text_in_portrait += 1
	check(text_in_portrait == 0, "立绘区域内没有任何文字控件（旧版把说话人名画在立绘底部）")

	# ---------------------------------------------------------- 2. 有立绘的角色与缺图回退
	print("[dialogue_ui] 2 立绘载入与缺图回退")
	check(game.textures.has("portrait_lan"), "主控制器已登记 portrait_lan")
	check(game.textures.has("portrait_yin"), "主控制器已登记 portrait_yin")
	check(game.textures.has("portrait_suo"), "主控制器已登记 portrait_suo")
	check(game.textures.has("portrait_mi"), "主控制器已登记 portrait_mi")
	var with_art := 0
	for entry in [["岚", "归城守夜人"], ["弥", "织灯人"], ["砚", "钟楼弩手"], ["朔", "炉心执灯者"]]:
		await play("说话人检查", [{"who": str(entry[0]), "text": "这一行用来检查说话人信息层。"}])
		check(layer.speaker_label.text == str(entry[0]), "姓名正确：" + str(entry[0]))
		check(layer.role_label.text.begins_with(str(entry[1])), "%s 的身份是 %s（实际 %s）" % [entry[0], entry[1], layer.role_label.text])
		check(layer.portrait.fallback_kind() == "image", "%s 使用立绘图" % entry[0])
		if layer.portrait.has_portrait_texture():
			with_art += 1
	check(with_art == 4, "四张立绘全部可用（实际 %d）" % with_art)
	# 关系值进入身份行：这是"信息层"，不是装饰。
	game.story.relations["mi"] = 2
	await play("说话人检查", [{"who": "弥", "text": "关系行检查。"}])
	check(layer.role_label.text.contains("关系 +2"), "身份行带出当前关系：" + layer.role_label.text)
	game.story.relations["mi"] = 0
	# 别名说话人（守夜人岚）与正名指向同一张立绘。
	await play("说话人检查", [{"who": "守夜人岚", "text": "别名检查。"}])
	check(layer.portrait.fallback_kind() == "image", "别名说话人也能拿到立绘")
	check(layer.speaker_label.text == "守夜人岚", "别名原样显示，不擅自替换")
	# 缺图回退：把贴图换成空值后仍要能跑，并退回程序剪影。
	var stash: Dictionary = {}
	for key in ["portrait_lan", "portrait_yin", "portrait_suo", "portrait_mi"]:
		stash[key] = game.textures.get(key)
		game.textures.erase(key)
	await play("说话人检查", [{"who": "岚", "text": "缺图时也必须能运行。"}])
	check(layer.portrait.fallback_kind() == "fallback", "缺图后回退到程序剪影")
	check(not layer.portrait.has_portrait_texture(), "缺图后没有贴图引用")
	check(layer.speaker_label.text == "岚", "缺图不影响说话人信息层")
	check_layout("缺图回退")
	for key in stash:
		if stash[key] != null:
			game.textures[key] = stash[key]
	await play("说话人检查", [{"who": "岚", "text": "贴图恢复后回到 image 状态。"}])
	check(layer.portrait.fallback_kind() == "image", "恢复贴图后回到 image 状态")

	# ---------------------------------------------------------- 3. 布局几何
	print("[dialogue_ui] 3 布局几何")
	await set_canvas(1280, 800)
	await play("短行", [{"who": "弥", "text": "短。"}])
	check_layout("短文本 1280×800")
	check(absf(canvas_rect(layer.panel).end.x - 1192.0) < 1.0, "1280 宽下用满设计面板宽度")
	await play("这是一条刻意写得非常长的章节标题用来验证单行省略不会挤掉右边的进度指示", [{"who": "砚", "text": "标题很长。"}])
	check_layout("长标题")
	check(layer.progress.text == "1 / 1", "长标题下进度仍完整显示：" + layer.progress.text)
	await play("多行混排", [
		{"who": "", "text": "远处传来钟楼的方向，一声、两声，然后什么都没有了。"},
		{"who": "朔", "text": "灯不熄，守卫不退。你们是来取灯的，还是来替我守的？"},
		{"who": "闸影", "text": "持索者。你手上的断链，是这扇门的第二把锁。"},
	], true)
	check_layout("多行混排（末行）")

	# ---------------------------------------------------------- 4. 长文本可回看
	print("[dialogue_ui] 4 长文本与滚动")
	# 样例必须**真的**超出阅读区：v0.5 把阅读区抬到 312 之后，9 段已经装得下，
	# 于是"溢出"这条前提先失败、后面整串滚动断言跟着塌。数据侧的预算只有 150 字
	# （story_graph.MAX_LINE_CHARS），这个样例刻意写到这里的三倍多，测的是异常数据的兜底。
	var long_text := ""
	for i in range(24):
		long_text += "灰潮退下去又涌上来，灯芯在风里明灭；岚把最后一枚火种按进灯座，指节被烫得发白。"
	await play("极端长文本", [{"who": "岚", "text": long_text}])
	check(layer.body_overflowing(), "超长正文被判定为溢出")
	check(layer.max_scroll() > 0, "溢出时确实有可滚动距离：%d" % layer.max_scroll())
	check(layer.hint.text.contains("回看"), "溢出时页脚给出回看提示：" + layer.hint.text)
	check(layer.scroll_body(-99999.0), "向上滚动被受理")
	check(layer.scroll.scroll_vertical == 0, "向上滚动到头时停在 0")
	check(not layer.has_hidden_above(), "回到顶部后不再提示上方还有内容")
	check(layer.scroll_body(99999.0), "向下滚动被受理")
	check(layer.scroll.scroll_vertical == layer.max_scroll(), "向下滚动到底时停在 max_scroll")
	check(layer.has_hidden_above(), "滚到底时提示上方还有内容")
	check(layer.at_scroll_bottom(), "at_scroll_bottom 在底部为真")
	check(layer.hint.text.contains("上方还有内容"), "页脚提示随滚动状态变化")
	check_layout("极端长文本")
	# 短文本不该出现滚动条与滚动提示：避免"没内容也提示回看"。
	await play("短文本", [{"who": "岚", "text": "短。"}])
	check(not layer.body_overflowing(), "短正文不判定溢出")
	check(layer.max_scroll() == 0, "短正文没有滚动距离")
	check(not layer.hint.text.contains("回看"), "短正文不给回看提示：" + layer.hint.text)
	check(not layer.scroll_body(64.0), "短正文时滚动是空操作")

	# ---------------------------------------------------------- 5. 更窄的逻辑分辨率
	print("[dialogue_ui] 5 窄画布")
	for size in [Vector2i(1152, 720), Vector2i(1024, 640), Vector2i(960, 600)]:
		await set_canvas(size.x, size.y)
		await play("窄画布", [{"who": "弥", "text": "断链还在你手上？岚，那不是锁链，是钟楼的紧急索。"}])
		check_layout("窄画布 %d×%d" % [size.x, size.y])
		var r := canvas_rect(layer.panel)
		check(r.position.x >= -0.5 and r.end.x <= float(size.x) + 0.5, "面板横向贴合 %d 宽画布（%.0f..%.0f）" % [size.x, r.position.x, r.end.x])
		check(r.end.y <= float(size.y) + 0.5, "面板纵向贴合 %d 高画布（..%.0f）" % [size.y, r.end.y])
	await set_canvas(1280, 800)
	await play("恢复", [{"who": "弥", "text": "回到标准画布。"}])
	check(absf(canvas_rect(layer.panel).end.x - 1192.0) < 1.0, "画布恢复后布局也恢复")

	# ---------------------------------------------------------- 5b. 战斗 HUD 底部行
	print("[dialogue_ui] 5b 战斗 HUD 底部行不互相覆盖")
	game.force_play_state()
	game.ui.refresh()
	game.ui.hud.refresh()
	await process_frame
	var hud: Control = game.ui.hud
	var rows: Array = [["mechanic", hud.mechanic_label], ["item", hud.item_label],
		["supply", hud.supply_label], ["hint", hud.hint_label]]
	var previous_end := 0.0
	for row in rows:
		var control := row[1] as Label
		if not control.visible:
			continue
		var rect := canvas_rect(control)
		check(rect.position.y >= previous_end - 0.5,
			"HUD 底部行 %s 不与上一行重叠（%.0f >= %.0f）" % [row[0], rect.position.y, previous_end])
		check(rect.end.y <= 800.0, "HUD 行 %s 在屏幕内（下沿 %.0f）" % [row[0], rect.end.y])
		check(rect.size.y <= 24.0, "HUD 行 %s 是单行高度（%.0f）" % [row[0], rect.size.y])
		previous_end = rect.end.y
	# v0.10将常驻文字改成图标卡；仍验证真实可见内容和几何，不要求旧长行复活。
	check(hud.icon_controls.size()==6, "底部六个资源与动作图标齐全")
	var icon_rects: Array[Rect2]=[]
	for id in hud.icon_controls:
		var entry: Dictionary=hud.icon_controls[id]
		check(entry.box.is_visible_in_tree() and entry.key_label.is_visible_in_tree(), "底部图标与动态键位可见："+id)
		var rect:=Rect2(entry.box.position-Vector2(3,3),Vector2(76 if id in ["dash","skill"] else 56,56))
		check(rect.end.x<=1280 and rect.end.y<=800, "图标卡不越界："+id)
		for previous in icon_rects: check(not rect.intersects(previous), "图标卡不重叠："+id)
		icon_rects.append(rect)
	game.state = "story"

	# ---------------------------------------------------------- 5c. 战斗 HUD 顶部行
	# v0.6.0 新增了涌潮 / 恢复预算 / 祭坛 / 护佑四类场地状态，第四行（场地行）一度被塞满，
	# 定宽居中的 Label 于是向两侧溢出、压到左边的生命栏和右边的经验栏上（实测截图抓到过）。
	# 这里把顶部四行也纳入几何断言，并且单独约束"场地行最多 3 段"。
	print("[dialogue_ui] 5c 战斗 HUD 顶部行不越界、场地行有上限")
	game.state = "playing"
	game.ui.hud.refresh()
	await process_frame
	var top_rows: Array = [["title", hud.title_label], ["objective", hud.objective_label],
		["changes", hud.changes_label], ["field", hud.field_label]]
	# Label 的 size.y 是"字体行高 + 内边距"，不等于字号；判"两行会不会压在一起"要用
	# 「上一行的文字底部」而不是「上一行控件的矩形底部」，否则会把正常的行距误判成重叠。
	var top_previous_text_bottom := 0.0
	for row in top_rows:
		var control := row[1] as Label
		var rect := canvas_rect(control)
		var font_size: float = float(control.get_theme_font_size("font_size"))
		check(rect.position.y >= top_previous_text_bottom - 0.5,
			"HUD 顶部行 %s 不与上一行文字重叠（%.0f >= %.0f）" % [row[0], rect.position.y, top_previous_text_bottom])
		check(rect.position.x >= 44.0, "HUD 顶部行 %s 不越过左边界（x %.0f）" % [row[0], rect.position.x])
		check(rect.end.x <= 1280.0 - 44.0, "HUD 顶部行 %s 不越过右边界（右沿 %.0f）" % [row[0], rect.end.x])
		check(rect.position.y + font_size <= 116.0,
			"HUD 顶部行 %s 留在顶部横幅内（文字底部 %.0f）" % [row[0], rect.position.y + font_size])
		check(rect.size.y <= font_size + 14.0,
			"HUD 顶部行 %s 是单行高度（%.0f，字号 %.0f）" % [row[0], rect.size.y, font_size])
		top_previous_text_bottom = rect.position.y + font_size + 2.0
	# 场地行有硬上限：机制再多也不能把一行塞满。
	check(game.field_status_parts().size() <= 3,
		"场地行最多 3 段（实际 %d）：%s" % [game.field_status_parts().size(), str(game.field_status_parts())])
	# 造一个"所有机制同时在场"的最坏情况，再确认上限仍然成立。
	game.begin_chapter("lan_2_tower")
	game.map_theme.setup({"id": "mire", "name": "灰潮浅沼", "mechanic": "mire", "params": {}})
	game.map_theme.zones.append({"p": Vector2(400, 300), "radius": 120.0})
	game.map_theme.phase = "warn"
	game.map_theme.warn_timer = 1.2
	game.director.surge = {"budget": 1.35, "spawn": 0.82, "phase": "warn", "warn_left": 1.2}
	game.recovery.spent = game.recovery.capacity
	game.field_status_parts()
	check(game.field_status_parts().size() <= 3, "最坏情况下场地行仍是 3 段")
	check(game.field_status_text().length() <= 60,
		"最坏情况下场地行不超过 60 字（实际 %d）：%s" % [game.field_status_text().length(), game.field_status_text()])
	# 字数预算不等于宽度预算：60 个汉字在字号 14 下约 840px，远超中栏的 520px。
	# 所以这里直接量宽度——场地行装的是"要玩家立刻反应"的信息（涌潮预警、祭坛充能），
	# 被省略号吃掉就等于没提示。
	var field_font: Font = load("res://assets/fonts/NotoSansSC-VF.ttf")
	var worst_field: String = game.field_status_text()
	var worst_field_w: float = field_font.get_string_size(worst_field, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	check(worst_field_w <= 520.0,
		"最坏情况下场地行装得进中栏 520px：%.1f —— %s" % [worst_field_w, worst_field])
	game.ui.hud.refresh()
	await process_frame
	check((hud.field_label as Label).text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS,
		"场地行配了省略号兜底，超长不会压到相邻栏")
	check((hud.changes_label as Label).text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS,
		"幕说明行配了省略号兜底")
	# 上面这条只证明"配了省略号"，**证明不了装得下**。两者的差别在实机截图上看得见：
	# 省略号会把装不下的部分变成静默截断，玩家读到的是一句被切掉半截的说明，
	# 而不是一个越界的框。用户 2026-09-29 的截图报的正是这件事。真正的口径是
	# 「实际要显示的文字装得进本栏的盒子」——见 5d。
	# 提示条（toast）不能压在顶部横幅的任何一行上：两段文字交织会变成看不懂的乱码。
	var toast_rect := canvas_rect(game.ui.toast_panel)
	for row in top_rows:
		var rect := canvas_rect(row[1] as Label)
		check(not toast_rect.intersects(rect),
			"提示条不与 HUD 顶部行 %s 重叠（提示 y %.0f..%.0f / 行 y %.0f..%.0f）" % [
				row[0], toast_rect.position.y, toast_rect.end.y, rect.position.y, rect.end.y])
	game.state = "story"

	# ---------------------------------------------------------- 5d. 零击杀目标与三栏长文本
	# 用户 2026-09-29 的实机截图（1280×800）报了两件事，这一节把它们钉成断言：
	#   中栏第二行「坚持 300 秒 · 击败 0 只 · 167/300 秒 · 185/0 只」——分母是 0；
	#   右栏资源行的说明文字越过右边界（那条属于旧构建：说明当时还拼在资源行里）。
	#
	# 关于零击杀：数据用 kills:0 表示「本幕没有击杀要求」。这个读法由 objective_met()
	# 自己印证——`kills >= 0` 恒真，所以 0 只能解读成"没有这条要求"，
	# 不可能解读成"要击败 0 只"。因此修法不是把这一段整个删掉（那会把"本幕要干什么"
	# 一起吞掉），而是换成不带分母的写法：目标行只说要活多久，进度行照报已击杀数。
	print("[dialogue_ui] 5d 零击杀目标与三栏长文本")
	game.state = "playing"
	game.begin_chapter("lan_1_gate")
	game.director._enter_act(2, true)
	game.director.act_elapsed = 167.0
	game.director.kills = 185
	check(int(game.director.act_value("kills", -1)) == 0,
		"前提：灯房废墟幕确实声明了零击杀目标（kills=0）")
	var zero_line: String = game.objective_line()
	check(not zero_line.contains("0 只"), "零击杀目标不出现『0 只』：" + zero_line)
	check(not game.director.progress_text().contains("/0"), "进度行不给零分母：" + game.director.progress_text())
	check(not zero_line.contains("击败 0"), "目标行不写『击败 0』：" + zero_line)
	# 关键：修法必须是"换表述"，不是"删目标"。
	check(zero_line.contains("300"), "关键目标（坚持 300 秒）仍在实时行里：" + zero_line)
	check(zero_line.contains("坚持"), "目标行仍说清楚要做什么：" + zero_line)
	check(zero_line.contains("185"), "已击杀数仍然报出，不被吞掉：" + zero_line)
	# 有击杀要求的幕不能被这次改动改坏：分母必须原样保留。
	game.director._enter_act(3, true)
	game.director.act_elapsed = 40.0
	game.director.kills = 12
	check(int(game.director.act_value("kills", 0)) > 0, "前提：城门内侧幕有击杀要求")
	check(game.director.progress_text().contains("/%d" % int(game.director.act_value("kills", 0))),
		"有击杀要求时进度行仍带分母：" + game.director.progress_text())
	check(game.objective_line().contains("击败"), "有击杀要求时目标行仍写『击败』：" + game.objective_line())

	# 三栏长文本：只断言"配了省略号"是防不住越界的。这里用真实字体量**实际要显示的
	# 文字**，并断言它装得进本栏的盒子。最坏情况从数据里扫全量，不是只测当前这一幕。
	var hud_font: Font = load("res://assets/fonts/NotoSansSC-VF.ttf")
	check(hud_font != null, "HUD 字体可加载，宽度断言才有意义")
	var center_box := 520.0
	var worst_center := 0.0
	var worst_center_text := ""
	var worst_acts := 0
	var zero_kill_acts := 0
	var kit_notes: Array = []
	var data_dir := DirAccess.open("res://data")
	for file in data_dir.get_files():
		if not file.begins_with("story") or not file.ends_with(".json"):
			continue
		var raw = JSON.parse_string(FileAccess.get_file_as_string("res://data/" + file))
		if not raw is Array:
			continue
		for chapter in raw:
			# 注意：这里不能用 `get(k, {}) or {}` 兜底——GDScript 的 `or` 返回 bool，
			# 赋值给 Dictionary 会直接 SCRIPT ERROR 并中断整个 run()。
			var objective = chapter.get("objective")
			if not objective is Dictionary:
				continue
			var acts = objective.get("acts")
			if not acts is Array:
				continue
			# 章级的 objective_note 会拼在每一幕的说明行后面，必须一起计入宽度。
			var chapter_note := str(objective.get("objective_note", ""))
			for i in range(acts.size()):
				var act: Dictionary = acts[i]
				worst_acts += 1
				var kind := str(act.get("kind", objective.get("kind", "")))
				var target := int(act.get("kills", objective.get("kills", 0)))
				if kind != "purge" and target <= 0:
					zero_kill_acts += 1
				var note := ""
				var kit = act.get("kit")
				if kit is Dictionary:
					note = str(kit.get("note", ""))
				if note != "" and not note in kit_notes:
					kit_notes.append(note)
				# 与 hud_layer.refresh() 的拼装方式保持一致：幕序 + 幕名 + 幕说明（+ 章级说明）。
				var line := "第 %d/%d 幕 · %s" % [i + 1, acts.size(), str(act.get("name", ""))]
				var brief := str(act.get("brief", ""))
				if brief != "":
					line += "　" + brief
				if chapter_note != "":
					line += "　·　" + chapter_note
				var w: float = hud_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
				if w > worst_center:
					worst_center = w
					worst_center_text = line
	check(worst_acts >= 20, "扫到了足够多的幕（%d），最坏宽度不是抽样" % worst_acts)
	check(zero_kill_acts > 0, "数据里确实存在零击杀目标的幕（%d 个），5d 没有测了个空" % zero_kill_acts)
	check(worst_center <= center_box,
		"最长的幕说明行装得进中栏 %.0f：%.1f —— %s" % [center_box, worst_center, worst_center_text])
	# 角色资源说明（余温上限提高…）属于"可查阅的详细说明"，已经挪到状态页；
	# 它必须仍然存在，而不是被这次改动删掉。状态页只反映**当前幕**，
	# 所以这里回到带说明的那一幕上问，而不是对所有章节的说明都断言。
	check(kit_notes.size() > 0, "数据里的角色资源说明条数：%d" % kit_notes.size())
	game.director._enter_act(2, true)
	var current_note: String = game.kit_act_note()
	check(current_note != "", "前提：灯房废墟幕带角色资源说明：" + current_note)
	var sheet_text: String = Sheet.sheet_text(game)
	check(sheet_text.contains(current_note), "状态页保留本幕资源说明，未被吞掉：" + current_note)

	# 最坏的那一幕真的渲染一遍：数据侧的最坏宽度与实机渲染必须同时成立。
	game.begin_chapter("lan_1_gate")
	game.director._enter_act(2, true)
	game.state = "playing"
	game.ui.hud.refresh()
	await process_frame
	await process_frame
	var rendered := canvas_rect(hud.changes_label)
	check(rendered.position.x >= 380.0 - 0.5 and rendered.end.x <= 900.0 + 0.5,
		"实机渲染下幕说明行留在中栏内（%.1f..%.1f）" % [rendered.position.x, rendered.end.x])
	var rendered_w: float = hud_font.get_string_size(hud.changes_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	check(rendered_w <= center_box + 0.5,
		"实机渲染的文字宽度装得进中栏：%.1f（%s）" % [rendered_w, hud.changes_label.text])
	check(not hud.changes_label.text.contains("余温上限提高"),
		"实时说明行不再背负角色资源说明（那是状态页的详细内容）：" + hud.changes_label.text)
	# 左栏与右栏同样不能越界：角色名/身份这一行此前没有定宽，实测能长到 424，
	# 压过中栏的 380 起点。定宽 + 省略号之后必须留在自己的栏里。
	for column in [["name", hud.name_label, 368.0], ["status", hud.status_label, 368.0],
			["kit", hud.kit_label, 1220.0], ["xp", hud.xp_label, 1220.0]]:
		var control := column[1] as Label
		var rect := canvas_rect(control)
		check(rect.end.x <= float(column[2]) + 0.5,
			"HUD %s 行不越过本栏右界 %.0f（右沿 %.1f）" % [column[0], float(column[2]), rect.end.x])
	game.state = "story"

	# 首页必须把战斗 HUD 收起来：v0.6.0 的截图里出现过 HUD 文字透过菜单面板的情形，
	# 所以这里把"哪些状态必须隐藏 HUD"补成断言。
	game.show_menu()
	game.ui.refresh()
	check(not (game.ui.hud as Control).visible, "进入首页后战斗 HUD 隐藏")
	# 首页必须是"干净"的一屏：不能有上一局的章节卡/对话/说明残留压在上面。
	check(not game.ui.transition_pending() and not game.ui.playing_dialogue() and not game.ui.briefing_open(),
		"进入首页会收掉章节卡、对话与说明层")
	check(game.ui.map_open() == false and game.ui.achievements_open() == false and game.ui.help_open() == false,
		"进入首页会收掉章节图、成就页与教程页")
	# 更狠的一条：刚开一局（章节卡正在播）就直接回标题，首页仍然必须是干净的。
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run("story")
	check(game.ui.transition_pending(), "开局时章节卡正在播")
	game.show_menu()
	game.ui.refresh()
	check(not game.ui.transition_pending(), "章节卡播放中回标题也会被收掉")
	check((game.ui.hud as Control).visible == false, "这种情况下首页同样不显示战斗 HUD")
	game.show_settings()
	game.ui.refresh()
	check(not (game.ui.hud as Control).visible, "设置页隐藏战斗 HUD")
	game.show_achievements()
	game.ui.refresh()
	check(not (game.ui.hud as Control).visible, "成就页隐藏战斗 HUD")
	game.ui.hide_achievements()
	game.state = "playing"
	game.ui.refresh()
	check((game.ui.hud as Control).visible, "回到战斗后 HUD 重新出现")
	game.state = "story"

	# ---------------------------------------------------------- 6. 数据侧
	print("[dialogue_ui] 6 对话数据校验")
	var source = JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
	var speakers: Dictionary = source.get("speakers", {})
	check(speakers.size() >= 12, "speakers 表已登记（%d 条）" % speakers.size())
	for wanted in ["lan", "yin", "suo", "mi"]:
		var found := false
		for name in speakers:
			if str(speakers[name].get("key", "")) == wanted:
				found = true
				break
		check(found, "speakers 表里有指向立绘 %s 的说话人" % wanted)
	var graph = load("res://scripts/systems/story_graph.gd").new(source, null)
	graph.load_routes()
	var issues: Array = graph.validate()
	check(issues.is_empty(), "章节图整体校验无问题：" + str(issues))
	check(graph.order.size() == 21, "三条路线共 21 个章节节点")
	var longest := 0
	var longest_at := ""
	var narration_only: Array = []
	for id in graph.order:
		var lines: Array = graph.chapter_lines(id)
		var spoken := 0
		for line in lines:
			if str(line.get("who", "")) != "":
				spoken += 1
			if str(line.get("text", "")).length() > longest:
				longest = str(line.text).length()
				longest_at = id
		if lines.size() > 0 and spoken < 2:
			narration_only.append(id)
	check(narration_only.is_empty(), "没有章节是纯旁白推进：" + str(narration_only))
	check(longest <= 150, "最长单行 %d 字在预算内（%s）" % [longest, longest_at])
	check(graph.declared_speakers().size() >= 8, "数据用到的说话人数量：%d" % graph.declared_speakers().size())
	var unknown: Dictionary = graph.speaker_info("没有这个人")
	check(not bool(unknown.get("known", true)), "未登记说话人 known=false")
	check(str(unknown.get("key", "x")) == "", "未登记说话人没有立绘 key")
	check(str(graph.speaker_info("弥").get("key", "")) == "mi", "已登记说话人带立绘 key")

	# ---------------------------------------------------------- 7. 旧三幕的台词拆分
	print("[dialogue_ui] 7 旧三幕台词拆分")
	var split: Array = game.speaker_lines("弥：你还在看那份名单？\n砚：折角的人名，都是我亲手送走的。\n今晚只能选一个：先救人。")
	check(split.size() == 3, "拆成三行（实际 %d）" % split.size())
	check(str(split[0].who) == "弥" and str(split[0].text).begins_with("你还在看"), "第一行识别出说话人弥")
	check(str(split[1].who) == "砚", "第二行识别出说话人砚")
	check(str(split[2].who) == "", "以冒号结尾的长句不会被误判成说话人")
	check(game.speaker_lines("").is_empty(), "空文本拆成空数组")

	if failures == 0:
		print("PASS: %d dialogue_ui checks" % checks)
	else:
		print("FAIL: %d checks, %d failures" % [checks, failures])
	print("DIALOGUE-UI-CLEAN: checks=%d failures=%d" % [checks, failures])
	# 收尾要等面板淡入的 Tween 走完再退出，否则 Godot 会在退出时报
	# "N resources still in use at exit"，被验收脚本当成 ERROR。
	game.ui.dialogue_layer.cancel()
	game.queue_free()
	await process_frame
	await create_timer(0.5).timeout
	quit(0 if failures == 0 else 1)
