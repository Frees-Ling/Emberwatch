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
		draw_circle(point, 24, Color(0.05, 0.08, 0.11, 1.0))
		draw_circle(point, 20, Color(color.r, color.g, color.b, 0.28))
		draw_arc(point, 22, 0, TAU, 36, color, 3 if state != "locked" else 1, true)
		var chapter: Dictionary = graph.chapter(id)
		draw_string(FONT, point + Vector2(-20, 6), str(chapter.get("index", i + 1)), HORIZONTAL_ALIGNMENT_CENTER, 40, 18, color)
		draw_string(FONT, point + Vector2(-70, 52), str(chapter.get("title", "")), HORIZONTAL_ALIGNMENT_CENTER, 140, 15, Color("dfeaf0"))
		draw_string(FONT, point + Vector2(-70, 70), str(chapter.get("chapter_label", "")), HORIZONTAL_ALIGNMENT_CENTER, 140, 12, Color("8fa9ad"))
		if graph.has_choice(id):
			draw_string(FONT, point + Vector2(-70, -32), "◆ 抉择", HORIZONTAL_ALIGNMENT_CENTER, 140, 13, Color("ffdf9f"))
	# 右侧账本
	draw_rect(LEDGER_RECT, Color(0.04, 0.07, 0.10, 0.85))
	draw_rect(LEDGER_RECT, Color("2c4149"), false, 1)
	draw_string(FONT, LEDGER_RECT.position + Vector2(18, 32), "因果账本 · 已点亮的旗标", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffcf86"))
	var y := LEDGER_RECT.position.y + 60
	var ledger: Array = graph.ledger()
	if ledger.is_empty():
		draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "还没有做出任何决定。", HORIZONTAL_ALIGNMENT_LEFT, LEDGER_RECT.size.x - 36, 15, Color("8fa9ad"))
	for item in ledger:
		if y > LEDGER_RECT.end.y - 250:
			draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "……共 %d 条" % ledger.size(), HORIZONTAL_ALIGNMENT_LEFT, LEDGER_RECT.size.x - 36, 14, Color("8fa9ad"))
			break
		draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), ("★ " if item.persist else "· ") + str(item.label), HORIZONTAL_ALIGNMENT_LEFT, LEDGER_RECT.size.x - 36, 15, Color("ffdf9f") if item.persist else Color("dfeaf0"))
		y += 22
	y = maxf(y + 12, LEDGER_RECT.end.y - 232)
	draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "人物关系", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffcf86"))
	y += 26
	for relation in graph.relation_snapshot():
		var value := int(relation.value)
		draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "%s  %+d" % [str(relation.name), value], HORIZONTAL_ALIGNMENT_LEFT, 150, 15, Color("dfeaf0"))
		var bar := Rect2(LEDGER_RECT.position.x + 170, y - 12, 180, 10)
		draw_rect(bar, Color("1b2a30"))
		var ratio := clampf(float(value + 5) / 10.0, 0.0, 1.0)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), Color("79c9a5") if value >= 0 else Color("d96a72"))
		y += 24
	y += 10
	draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "已见结局", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffcf86"))
	y += 24
	for ending in graph.meta.get("endings", []):
		if str(ending.get("route", "")) != str(route_ids[selected]):
			continue
		var seen: bool = str(ending.get("id", "")) in archive.endings
		draw_string(FONT, Vector2(LEDGER_RECT.position.x + 18, y), "%s %s（%s）" % ["◆" if seen else "◇", str(ending.get("title", "")), str(ending.get("subtitle", ""))], HORIZONTAL_ALIGNMENT_LEFT, LEDGER_RECT.size.x - 36, 15, Color("ffdf9f") if seen else Color("8fa9ad"))
		y += 22
	draw_string(FONT, Vector2(70, 760), "← → 切换路线    Tab/Esc/回车 返回    节点颜色：金色=当前章节，绿色=已走过，灰=未解锁", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("8fa9ad"))
