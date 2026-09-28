extends Control
## 过场转场：淡入淡出的黑幕与章节标题卡。减少动态时直接用最短过渡（0.01 秒）。
var world: Node
var fade: ColorRect
var card: Label
var subtitle: Label
var bar_top: ColorRect
var bar_bottom: ColorRect
var pending := Callable()
var tween: Tween
var dim: ColorRect

func setup(controller: Node) -> void:
	world = controller
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade = ColorRect.new()
	fade.color = Color(0.01, 0.02, 0.03, 1.0)
	fade.size = Vector2(1280, 800)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.modulate = Color(1, 1, 1, 0)
	add_child(fade)
	dim = ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.62)
	dim.size = Vector2(1280, 800)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	bar_top = ColorRect.new()
	bar_top.color = Color(0.01, 0.02, 0.03, 0.85)
	bar_top.size = Vector2(1280, 64)
	bar_bottom = ColorRect.new()
	bar_bottom.color = bar_top.color
	bar_bottom.size = Vector2(1280, 64)
	bar_bottom.position = Vector2(0, 736)
	card = Label.new()
	card.add_theme_font_size_override("font_size", 34)
	card.add_theme_color_override("font_color", Color("ffcf86"))
	card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.size = Vector2(1280, 50)
	card.position = Vector2(0, 340)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	subtitle = Label.new()
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("a7bec8"))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.size = Vector2(1280, 30)
	subtitle.position = Vector2(0, 384)
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for node in [bar_top, bar_bottom, card, subtitle]:
		add_child(node)
	hide_all()

func hide_all() -> void:
	fade.modulate.a = 0.0
	for node in [dim, bar_top, bar_bottom, card, subtitle]:
		node.visible = false

func duration(base: float) -> float:
	return 0.01 if (is_instance_valid(world) and world.effects.reduced_motion) else base

## 章节标题卡：淡入→停留→淡出，然后回调。
func play_card(title: String, detail: String, on_done: Callable) -> void:
	pending = on_done
	card.text = title
	subtitle.text = detail
	for node in [dim, bar_top, bar_bottom, card, subtitle]:
		node.visible = true
		node.modulate.a = 0.0
	tween = create_tween()
	tween.tween_property(dim, "modulate:a", 1.0, duration(0.2))
	tween.parallel().tween_property(bar_top, "modulate:a", 1.0, duration(0.2))
	tween.parallel().tween_property(bar_bottom, "modulate:a", 1.0, duration(0.2))
	tween.parallel().tween_property(card, "modulate:a", 1.0, duration(0.3))
	tween.parallel().tween_property(subtitle, "modulate:a", 1.0, duration(0.3))
	tween.tween_interval(duration(1.1))
	tween.tween_property(card, "modulate:a", 0.0, duration(0.3))
	tween.parallel().tween_property(subtitle, "modulate:a", 0.0, duration(0.3))
	tween.parallel().tween_property(bar_top, "modulate:a", 0.0, duration(0.3))
	tween.parallel().tween_property(bar_bottom, "modulate:a", 0.0, duration(0.3))
	tween.parallel().tween_property(dim, "modulate:a", 0.0, duration(0.3))
	tween.tween_callback(func():
		hide_all()
		_fire())

## 调试跳转前的“硬取消”：不触发回调，只把转场收干净。
## 与 finish_now() 的区别是绝不能调用 pending 回调，否则会继续跑到旧的章节流程里。
func cancel() -> void:
	if tween and tween.is_valid():
		tween.kill()
	pending = Callable()
	hide_all()

## 短暂黑幕，用于切章与死亡重开。
## 玩家按键/点击即可跳过章节卡；测试与“跳过剧情”走同一条路径。
func finish_now() -> void:
	if not pending.is_valid():
		return
	if tween and tween.is_valid():
		tween.kill()
	hide_all()
	_fire()

func _fire() -> void:
	var callback := pending
	pending = Callable()
	if callback.is_valid():
		callback.call()

func _unhandled_input(event: InputEvent) -> void:
	if not pending.is_valid():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		finish_now()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		finish_now()
		get_viewport().set_input_as_handled()

func flash(on_mid: Callable) -> void:
	fade.modulate.a = 0.0
	tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, duration(0.22))
	tween.tween_callback(func():
		if on_mid.is_valid(): on_mid.call())
	tween.tween_property(fade, "modulate:a", 0.0, duration(0.3))
