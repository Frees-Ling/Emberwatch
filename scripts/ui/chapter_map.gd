extends Control
## 章节图：用章节数据自带的 map 坐标画节点与连线，右侧是因果账本（旗标/关系/结局）。
## 全部程序绘制，缺图可运行；节点状态来自本局进度与本机档案。键鼠都能操作。
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const GRAPH_RECT := Rect2(70, 188, 720, 470)
const LEDGER_RECT := Rect2(830, 150, 400, 560)
var world: Node
var graph: RefCounted
var archive: RefCounted
var on_close := Callable()
var route_ids: Array = []
var selected := 0
var tabs: HBoxContainer
var close_button: Button

## 右栏排版常量。抽成常量 + 纯函数（right_column）不只是为了好看：
## 真实截图抓到过"……共 N 条"那一行画完没有推进 y，下面「人物关系」的标题
## 直接压在这一行的下半截上。位置能算出来，就能被断言，见 tests/overlay.gd。
const LEDGER_TOP := 60.0
const LEDGER_LINE_H := 22.0
const LEDGER_CAPTION_H := 20.0
## 账本最多画到这里：再往下就只画一行"……共 N 条"。留出的高度由右栏尾部反推，
## 不是拍脑袋——尾部的三段（关系标题/关系行/结局）是固定高度的。
const LEDGER_FADE_GAP := 290.0
## 账本最后一行与「人物关系」标题之间的最小间距（省略号那行也算一行）。
const LEDGER_SECTION_GAP := 34.0
const LEDGER_BOTTOM_PAD := 16.0
const RELATION_HEAD_H := 26.0
const RELATION_LINE_H := 24.0
const ENDING_HEAD_GAP := 10.0
const ENDING_HEAD_H := 24.0

## 右栏各段的基线（相对 LEDGER_RECT 顶边）。
## truncated 为真表示账本放不下，最后画的是"……共 N 条"那一行——它也要占一行的高度，
## 这正是上一版出重叠的地方。
static func right_column(ledger_lines: int, relation_rows: int = 0, ending_rows: int = 0) -> Dictionary:
	var tail := RELATION_HEAD_H + RELATION_LINE_H * float(relation_rows) + ENDING_HEAD_GAP \
		+ ENDING_HEAD_H + LEDGER_LINE_H * float(ending_rows)
	var y := LEDGER_TOP
	var shown := 0
	var truncated := false
	for i in range(ledger_lines):
		if y > LEDGER_RECT.size.y - LEDGER_FADE_GAP:
			truncated = true
			y += LEDGER_CAPTION_H
			break
		shown += 1
		y += LEDGER_LINE_H
	var relations := maxf(y + LEDGER_SECTION_GAP, LEDGER_RECT.size.y - LEDGER_BOTTOM_PAD - tail)
	return {
		"shown": shown,
		"truncated": truncated,
		"ledger_bottom": y,
		"relations": relations,
		"endings": relations + RELATION_HEAD_H + RELATION_LINE_H * float(relation_rows) + ENDING_HEAD_GAP,
		"bottom": relations + tail,
	}

func setup(controller: Node) -> void:
	world = controller
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = Vector2(1280, 800)
	hide()
	tabs = HBoxContainer.new()
	tabs.position = Vector2(70, 120)
	tabs.add_theme_constant_override("separation", 12)
	add_child(tabs)
	close_button = Button.new()
	close_button.text = "返回（Esc）"
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.position = Vector2(1090, 108)
	close_button.custom_minimum_size = Vector2(120, 40)
	close_button.pressed.connect(func(): close())
	add_child(close_button)

func open(graph_ref: RefCounted, archive_ref: RefCounted, route_id: String, close_cb: Callable) -> void:
	graph = graph_ref
	archive = archive_ref
	on_close = close_cb
	route_ids = graph.route_ids()
	selected = maxi(0, route_ids.find(route_id))
	rebuild_tabs()
	show()
	queue_redraw()
	if close_button: close_button.grab_focus()

func close() -> void:
	hide()
	if on_close.is_valid():
		on_close.call()

func rebuild_tabs() -> void:
	for child in tabs.get_children():
		child.queue_free()
	for i in range(route_ids.size()):
		var button := Button.new()
		var entry: Dictionary = graph.route_meta(str(route_ids[i]))
		button.text = "%s · %s" % [str(entry.get("name", "")), str(entry.get("theme", ""))]
		button.focus_mode = Control.FOCUS_ALL
		button.add_theme_font_size_override("font_size", 16)
		button.disabled = i == selected
		button.pressed.connect(func():
			selected = i
			rebuild_tabs()
			queue_redraw())
		tabs.add_child(button)

func chapters_of(route_id: String) -> Array:
	var result: Array = []
	for id in graph.order:
		if graph.route_of(id) == route_id:
			result.append(id)
	return result

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_TAB]:
			close()
			get_viewport().set_input_as_handled()
		elif event.keycode in [KEY_LEFT, KEY_A]:
			selected = (selected - 1 + route_ids.size()) % route_ids.size()
			rebuild_tabs()
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif event.keycode in [KEY_RIGHT, KEY_D]:
			selected = (selected + 1) % route_ids.size()
			rebuild_tabs()
			queue_redraw()
			get_viewport().set_input_as_handled()

func node_color(state: String) -> Color:
	match state:
		"current": return Color("ffcf86")
		"visited": return Color("79c9a5")
		"open": return Color("45666c")
		_: return Color("26343d")

func _draw() -> void:
	if not is_instance_valid(graph) or route_ids.is_empty():
		return
	draw_rect(Rect2(0, 0, 1280, 800), Color(0.02, 0.04, 0.06, 0.94))
	draw_string(FONT, Vector2(70, 78), "章节图 · 因果账本", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color("ffcf86"))
	var entry: Dictionary = graph.route_meta(str(route_ids[selected]))
	draw_string(FONT, Vector2(70, 108), "%s · %s · %s" % [str(entry.get("name", "")), str(entry.get("subtitle", "")), str(entry.get("theme", ""))], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("a7bec8"))
	draw_rect(GRAPH_RECT, Color(0.04, 0.07, 0.10, 0.7))
	draw_rect(GRAPH_RECT, Color("2c4149"), false, 1)
	var ids := chapters_of(str(route_ids[selected]))
	var positions := {}
	for i in range(ids.size()):
		var id := str(ids[i])
		var chapter: Dictionary = graph.chapter(id)
		var point := Vector2(GRAPH_RECT.position.x + 70 + (GRAPH_RECT.size.x - 140) * float(i) / maxf(1.0, float(ids.size() - 1)), GRAPH_RECT.position.y + 250)
		var spot: Array = chapter.get("map", [])
		if spot.size() == 2:
			point = Vector2(GRAPH_RECT.position.x + 60 + GRAPH_RECT.size.x * (1.0 - float(spot[0])) * 0.92, GRAPH_RECT.position.y + 50 + GRAPH_RECT.size.y * float(spot[1]) * 0.82)
		point.y = clampf(point.y, GRAPH_RECT.position.y + 60, GRAPH_RECT.end.y - 90)
		positions[id] = point
	# 先画连线，避免盖住节点
	for i in range(ids.size()):
		var id := str(ids[i])
		for rule in graph.chapter(id).get("next", []):
			var target := str(rule.get("to", ""))
			if positions.has(target):
				var blocked: Dictionary = rule.get("if", {})
				var line_color := Color("7d97a0") if blocked.is_empty() else Color("daaa61")
				draw_line(positions[id], positions[target], Color(line_color.r, line_color.g, line_color.b, 0.6), 3 if blocked.is_empty() else 2, true)
				if not blocked.is_empty():
					draw_string(FONT, (positions[id] + positions[target]) * 0.5, "条件", HORIZONTAL_ALIGNMENT_CENTER, -1, 12, Color("daaa61"))
	for i in range(ids.size()):
		var id := str(ids[i])
		var point: Vector2 = positions[id]
		var state := "locked"
		if id in graph.visited:
			state = "current" if id == graph.current else "visited"
		elif id in archive.memories:
			state = "visited"
		elif i == 0 or str(ids[i - 1]) in graph.visited:
			state = "open"
		var color := node_color(state)
		draw_circle(point, 26, Color(0.02, 0.04, 0.06, 1.0))
		if state=="current": draw_arc(point,29,-PI*.8,PI*.8,32,Color("ffcf86"),2,true)
		if state=="visited":
			draw_polyline(PackedVector2Array([point+Vector2(13,-20),point+Vector2(18,-15),point+Vector2(27,-27)]),Color("79c9a5"),3,true)
		if state=="locked":
			draw_rect(Rect2(point+Vector2(-6,-32),Vector2(12,8)),Color("7a8c95"),false,1)
			draw_arc(point+Vector2(0,-32),4,PI,TAU,10,Color("7a8c95"),1,true)
		draw_circle(point, 20, Color(color.r, color.g, color.b, 0.28))
		draw_arc(point, 22, 0, TAU, 36, color, 3 if state != "locked" else 1, true)
		var chapter: Dictionary = graph.chapter(id)
		draw_string(FONT, point + Vector2(-20, 6), str(int(chapter.get("index", i + 1))), HORIZONTAL_ALIGNMENT_CENTER, 40, 18, color)
		draw_string(FONT, point + Vector2(-70, 52), str(chapter.get("title", "")), HORIZONTAL_ALIGNMENT_CENTER, 140, 15, Color("dfeaf0"))
		draw_string(FONT, point + Vector2(-70, 70), str(chapter.get("chapter_label", "")), HORIZONTAL_ALIGNMENT_CENTER, 140, 12, Color("8fa9ad"))
		if graph.has_choice(id):
			draw_string(FONT, point + Vector2(-70, -32), "◆ 抉择", HORIZONTAL_ALIGNMENT_CENTER, 140, 13, Color("ffdf9f"))
	draw_string(FONT,Vector2(88,GRAPH_RECT.end.y-12),"金色双环：当前 · 勾号：已走过 · 锁：未解锁 · 菱形：剧情抉择",HORIZONTAL_ALIGNMENT_LEFT,690,14,Color("a7bec8"))
	# 右侧账本
	draw_rect(LEDGER_RECT, Color(0.04, 0.07, 0.10, 0.85))
	draw_rect(LEDGER_RECT, Color("2c4149"), false, 1)
	draw_string(FONT, LEDGER_RECT.position + Vector2(18, 32), "因果账本 · 已点亮的旗标", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffcf86"))
	var ledger: Array = graph.ledger()
	var relations: Array = graph.relation_snapshot()
	var endings: Array = []
	for ending in graph.meta.get("endings", []):
		if str(ending.get("route", "")) == str(route_ids[selected]):
			endings.append(ending)
	# 位置全部来自 right_column()：纯函数算一遍，画的时候直接用，测试也量同一份结果。
	var plan := right_column(ledger.size(), relations.size(), endings.size())
	if ledger.is_empty():
		draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, LEDGER_RECT.position.y + LEDGER_TOP), "还没有做出任何决定。", HORIZONTAL_ALIGNMENT_LEFT, LEDGER_RECT.size.x - 36, 15, Color("8fa9ad"))
	for i in range(int(plan.shown)):
		var item: Dictionary = ledger[i]
		var ly: float = LEDGER_RECT.position.y + LEDGER_TOP + LEDGER_LINE_H * float(i)
		draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, ly), ("★ " if item.persist else "· ") + str(item.label), HORIZONTAL_ALIGNMENT_LEFT, LEDGER_RECT.size.x - 36, 15, Color("ffdf9f") if item.persist else Color("dfeaf0"))
	if plan.truncated:
		draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, LEDGER_RECT.position.y + float(plan.ledger_bottom) - 8.0), "……共 %d 条" % ledger.size(), HORIZONTAL_ALIGNMENT_LEFT, LEDGER_RECT.size.x - 36, 14, Color("8fa9ad"))
	var y: float = LEDGER_RECT.position.y + float(plan.relations)
	draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "人物关系", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffcf86"))
	y += RELATION_HEAD_H
	for relation in relations:
		var value := int(relation.value)
		draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "%s  %+d" % [str(relation.name), value], HORIZONTAL_ALIGNMENT_LEFT, 150, 15, Color("dfeaf0"))
		var bar := Rect2(LEDGER_RECT.position.x + 170, y - 12, 180, 10)
		draw_rect(bar, Color("1b2a30"))
		var ratio := clampf(float(value + 5) / 10.0, 0.0, 1.0)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), Color("79c9a5") if value >= 0 else Color("d96a72"))
		y += RELATION_LINE_H
	y = LEDGER_RECT.position.y + float(plan.endings)
	draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "已见结局", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffcf86"))
	y += ENDING_HEAD_H
	for ending in endings:
		var seen: bool = str(ending.get("id", "")) in archive.endings
		draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "%s %s（%s）" % ["◆" if seen else "◇", str(ending.get("title", "")), str(ending.get("subtitle", ""))], HORIZONTAL_ALIGNMENT_LEFT, LEDGER_RECT.size.x - 36, 15, Color("ffdf9f") if seen else Color("8fa9ad"))
		y += LEDGER_LINE_H
	draw_string(FONT, Vector2(70, 760), "← → 切换路线    Tab/Esc/回车 返回    节点颜色：金色=当前章节，绿色=已走过，灰=未解锁", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("8fa9ad"))
