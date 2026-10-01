extends Control
## 战斗HUD：分区显示生命、目标、成长、补给与冷却。全部用 Control + 文本绘制，
## 不把中文烘焙进图片；缺任何美术资源都能显示。减少粒子时不闪烁。
const FONT: Font = preload("res://assets/fonts/NotoSansSC-VF.ttf")
const Keymap = preload("res://scripts/systems/keymap_text.gd")
## 底部速查行的动作清单。键位文本运行时从 InputMap 取，不写死字面量（见 keymap_text.gd）。
const HINT_ACTIONS := [
	{"action": "move_left", "label": "移动"},
	{"action": "dash", "label": "冲刺"},
	{"action": "skill", "label": "技能"},
	{"action": "item_1", "label": "道具"},
	{"action": "item_2", "label": "道具"},
	{"action": "heal", "label": "回复药"},
	{"action": "barrier", "label": "护盾符"},
	{"action": "bomb", "label": "爆燃瓶"},
	{"action": "pattern", "label": "弹型"},
	{"action": "ally_order", "label": "同伴"},
	{"action": "briefing", "label": "本章说明"},
	{"action": "help", "label": "教程"},
	{"action": "build", "label": "状态"},
	{"action": "chapter_map", "label": "章节图"},
	{"action": "pause", "label": "暂停"},
]
const TOP_HEIGHT := 116.0
## 顶部横幅的三栏几何：左栏 48..368，中栏 380..900，右栏 912..1232。
## 写成常量而不是散在各处，是因为 tests/dialogue_ui.gd 要断言"任意两栏不相交"。
const LEFT_COLUMN_W := 300.0
const CENTER_X := 380.0
const CENTER_W := 520.0
const RIGHT_COLUMN_W := 320.0
const Icon=preload("res://scripts/ui/icon_vocabulary.gd")
var icon_controls: Dictionary={}
var rule_controls: Array[TextureRect]=[]
var world: Node
var top_bar: ColorRect
var name_label: Label
var hp_label: Label
var hp_track: ColorRect
var hp_fill: ColorRect
var status_label: Label
var title_label: Label
var objective_label: Label
var changes_label: Label
var xp_label: Label
var xp_track: ColorRect
var xp_fill: ColorRect
var supply_label: Label
var cooldown_label: Label
var hint_label: Label
var field_label: Label
var kit_label: Label
var item_label: Label
var mechanic_label: Label
var visible_chapter := ""

func setup(controller: Node) -> void:
	world = controller
	setup_icon_bar()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar = ColorRect.new()
	top_bar.color = Color(0.03, 0.06, 0.09, 0.78)
	top_bar.position = Vector2(0, 0)
	top_bar.size = Vector2(1280, TOP_HEIGHT)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_bar)
	# 角色行同样定宽：此前它没有宽度上限，"岚 · 归城守夜人 · 机动 / 冲刺火环" 实测 376px，
	# 右沿到 424，已经压过中栏的 380 起点。左栏是 48..368，超出的部分用省略号收掉。
	name_label = make_label(Vector2(48, 14), 24, Color("ffdf9f"), HORIZONTAL_ALIGNMENT_LEFT, LEFT_COLUMN_W + 20.0)
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hp_label = make_label(Vector2(48, 46), 17, Color("f2e7d6"))
	hp_track = make_rect(Vector2(48, 72), Vector2(320, 16), Color("241a20", 0.9))
	hp_fill = make_rect(Vector2(50, 74), Vector2(316, 12), Color("d96a72"))
	status_label = make_label(Vector2(48, 92), 14, Color("9ab4b8"), HORIZONTAL_ALIGNMENT_LEFT, LEFT_COLUMN_W)
	status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	# 顶部横幅分三栏：左（角色/生命/难度）、中（章节·幕·目标·场地）、右（经验/资源）。
	# 每一栏都给死宽度并配省略号：**定宽居中的 Label 在文本超长时是两侧同时溢出**，
	# 会直接压到相邻栏上（v0.6.0 加了涌潮/恢复/祭坛/护佑四类场地状态之后实测截图抓到过）。
	# 宁可少显示几个字，也不能让两栏文字叠在一起。
	title_label = make_label(Vector2(CENTER_X, 10), 22, Color("ffcf86"), HORIZONTAL_ALIGNMENT_CENTER, CENTER_W)
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	objective_label = make_label(Vector2(CENTER_X, 40), 16, Color("dfeaf0"), HORIZONTAL_ALIGNMENT_CENTER, CENTER_W)
	objective_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	changes_label = make_label(Vector2(CENTER_X, 64), 14, Color("b7d8c6"), HORIZONTAL_ALIGNMENT_CENTER, CENTER_W)
	changes_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	xp_label = make_label(Vector2(900, 14), 17, Color("cfe8e2"), HORIZONTAL_ALIGNMENT_LEFT, RIGHT_COLUMN_W)
	xp_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	xp_track = make_rect(Vector2(900, 40), Vector2(332, 16), Color("12262c", 0.9))
	xp_fill = make_rect(Vector2(902, 42), Vector2(328, 12), Color("69d6c5"))
	supply_label = make_label(Vector2(48, 742), 16, Color("cfe0d6"))
	cooldown_label = make_label(Vector2(760, 742), 16, Color("ffd79a"), HORIZONTAL_ALIGNMENT_RIGHT, 472)
	field_label = make_label(Vector2(CENTER_X, 88), 14, Color("ffdf9f"), HORIZONTAL_ALIGNMENT_CENTER, CENTER_W)
	field_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	kit_label = make_label(Vector2(900, 64), 15, Color("ffd79a"), HORIZONTAL_ALIGNMENT_LEFT, RIGHT_COLUMN_W)
	kit_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	item_label = make_label(Vector2(48, 712), 15, Color("cfe6ff"))
	# 本章机制摘要：常驻一行，放在道具行（718）之上，不遮挡任何既有信息。
	# 底部四行（机制 / 道具 / 补给 / 按键提示）之间的间距必须大于字号本身，
	# 否则 1280×800 下会挤成一片。tests/dialogue_ui.gd 有相邻行的几何断言。
	mechanic_label = make_label(Vector2(48, 686), 15, Color("ffcf96"))
	mechanic_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	mechanic_label.size.x = 1184
	hint_label = make_label(Vector2(48, 772), 15, Color("8fa9ad"))

func make_label(at: Vector2, size: int, color: Color, align: int = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> Label:
	var control := Label.new()
	control.position = at
	control.add_theme_font_size_override("font_size", size)
	control.add_theme_color_override("font_color", color)
	control.horizontal_alignment = align
	if width > 0:
		control.size.x = width
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	control.add_theme_constant_override("shadow_offset_x", 1)
	control.add_theme_constant_override("shadow_offset_y", 1)
	add_child(control)
	return control

func make_rect(at: Vector2, box_size: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.position = at
	rect.size = box_size
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	return rect

## 提示改由 GameUI 的独立提示层绘制，HUD 隐藏时也要能看见。
func tick(_dt: float) -> void:
	pass

func refresh() -> void:
	if not is_instance_valid(world) or not is_instance_valid(world.player):
		return
	var player = world.player
	var profile: Dictionary = world.data.characters[world.selected_character]
	name_label.text = "%s · %s" % [profile.name, str(profile.role)]
	var ratio: float = clampf(player.hp / maxf(1.0, player.max_hp), 0.0, 1.0)
	hp_label.text = "生命 %d / %d" % [ceili(player.hp), roundi(player.max_hp)]
	hp_fill.size.x = 316.0 * ratio
	hp_fill.color = Color("d96a72") if ratio > 0.35 else Color("ff8b6f")
	status_label.text = "%s · %s · %s" % [world.director.MODES[world.director.difficulty].name, world.mode_name(), world.version]
	if is_instance_valid(world.debug) and world.debug.session_active:
		# 调试会话必须在画面上随时可见：这是沙盒进度，不会被当成真实进度。
		status_label.text += " · 调试会话（沙盒）"
	var stage: Dictionary = world.director.current()
	title_label.text = str(stage.get("name", ""))
	if visible_chapter != title_label.text:
		visible_chapter = title_label.text
		title_label.modulate = Color(1, 1, 1, 0)
		var tween := create_tween()
		tween.tween_property(title_label, "modulate", Color.WHITE, 0.35 if not world.effects.reduced_motion else 0.01)
	objective_label.text = world.objective_line()
	# 第三行：当前幕（一章内的第几段）+ 本幕说明 + 本章因抉择产生的变化。
	var act_line: String = world.director.act_text()
	var brief: String = world.director.act_brief_text()
	if brief != "":
		act_line = (act_line + "　" if act_line != "" else "") + brief
	var note: String = world.objective_note()
	var combined := act_line
	if note != "":
		combined = (combined + "　·　" if combined != "" else "") + note
	# 本幕的角色资源说明（"余温上限提高：火环能覆盖更大的缺口"）**不进这一行**。
	# 实机截图（2026-09-29）量到：幕序 + 幕名 + 幕说明 + 资源说明拼起来 621px，
	# 而中栏只有 520px——多出来的 101px 会被省略号静默切掉，玩家读到半句说明书。
	# 实时状态行只留"现在要做什么"（幕序 + 幕名 + 幕说明），
	# 可查阅的规则细节挪到状态页（C 键）的「场地与章节」里，见 character_sheet.gd。
	changes_label.text = combined
	changes_label.visible = combined != ""
	# 场地机制与同伴指令：main 侧已经按紧急程度排好序并截断到 3 段。
	var field: String = world.field_status_text()
	field_label.text = field
	field_label.visible = field != ""
	xp_label.text = "Lv.%d · 经验 %d/%d · 击败 %d" % [player.level, player.xp, player.xp_needed(), world.kills]
	xp_fill.size.x = 328.0 * clampf(float(player.xp) / maxf(1.0, float(player.xp_needed())), 0.0, 1.0)
	# 角色资源（余温/弩势/灯愿）单独一行，方便一眼看到积攒进度。
	# 这一行**只放数值**。历史上它曾经把本幕资源增益说明一起拼进来，
	# 结果整行被撑出屏幕右边界（2026-09-29 实机截图：金色文字越过右栏）。
	# 说明先被挪到第三行，仍然塞不下（621px / 520px），最终落点是状态页，见上。
	kit_label.text = world.kit_resource_text()
	# 道具行：名称 + 冷却/引信；没有道具时隐藏，避免占位。
	var item_text: String = world.items.status_text()
	item_label.text = item_text
	item_label.visible = item_text != ""
	# 补给行里的键位同样来自 InputMap：这一行是最显眼的一处，写死最容易和实际不符。
	supply_label.text = "%s 回复药 ×%d   %s 护盾符 ×%d   %s 爆燃瓶 ×%d   ·   灰币 %d   遗物 %d/6" % [
		Keymap.label_for("heal"), world.inventory.supplies.heal,
		Keymap.label_for("barrier"), world.inventory.supplies.barrier,
		Keymap.label_for("bomb"), world.inventory.supplies.bomb,
		world.inventory.gold, world.inventory.relics.size()]
	var skill_name: String = {"lan": "焚潮", "yin": "流星弩雨", "suo": "守誓震波"}.get(player.character_id, "技能")
	var pattern: String = {"straight": "直线", "wave": "波形", "return": "回旋", "split": "裂变"}.get(player.shot_pattern, player.shot_pattern)
	cooldown_label.text = "冲刺 %s   ·   E %s %s   ·   C %s" % ["就绪" if player.dash_cd <= 0 else "%.1fs" % player.dash_cd, skill_name, "就绪" if player.skill_cd <= 0 else "%.1fs" % player.skill_cd, pattern]
	var mechanic: String = world.mechanic_line()
	mechanic_label.text = mechanic
	mechanic_label.visible = mechanic != ""
	# 速查行由 InputMap 生成：改键后 HUD 会跟着变，不可能出现"提示说按 E、实际要按别的"。
	hint_label.text = Keymap.hint_line(HINT_ACTIONS)
	if world.depth_enabled: refresh_depth()
	else:
		for label in [name_label,status_label,hint_label]: label.visible=true
		supply_label.position=Vector2(48,742)
		cooldown_label.position=Vector2(760,742)
		cooldown_label.size.x=472
	refresh_icons()

func refresh_depth() -> void:
	for label in [name_label,status_label,changes_label,field_label,hint_label,item_label,mechanic_label]: label.visible=false
	title_label.text=str(world.director.current_act().get("name",""))
	var objective: String=world.expedition.target_text()
	objective_label.text=objective if objective!="" else world.director.progress_text()
	xp_label.text="Lv.%d · %d/%d"%[world.player.level,world.player.xp,world.player.xp_needed()]
	supply_label.position=Vector2(475,750)
	supply_label.size.x=360
	supply_label.text="%s 药%d  %s 盾%d  %s 炸%d · %s 行囊"%[Keymap.label_for("heal"),world.inventory.supplies.heal,Keymap.label_for("barrier"),world.inventory.supplies.barrier,Keymap.label_for("bomb"),world.inventory.supplies.bomb,Keymap.label_for("backpack")]
	cooldown_label.position=Vector2(850,710)
	cooldown_label.size.x=375
	cooldown_label.text="%s 冲刺%s · %s 技能%s · %s 切换 · %s 交互"%[Keymap.label_for("dash"),"%.1f"%world.player.dash_cd if world.player.dash_cd>0 else "",Keymap.label_for("skill"),"%.1f"%world.player.skill_cd if world.player.skill_cd>0 else "",Keymap.label_for("weapon_switch"),Keymap.label_for("interact")]
	cooldown_label.add_theme_font_size_override("font_size",14)

func setup_icon_bar() -> void:
	var actions:={"heal":"heal","barrier":"barrier","bomb":"bomb","backpack":"backpack","dash":"dash","skill":"skill"}
	var index:=0
	for id in actions:
		var box:=TextureRect.new();box.position=Vector2(470+index*56,745);box.size=Vector2(32,32)
		if id in ["dash","skill"]: box.position=Vector2(700 if id=="dash" else 778,743)
		box.texture=Icon.texture(id);box.mouse_filter=Control.MOUSE_FILTER_STOP;box.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		add_child(box)
		var label:=make_label(box.position+Vector2(28,18),17,Color("ffdf9f"),HORIZONTAL_ALIGNMENT_LEFT,38)
		label.position.x=box.position.x+35
		label.size.x=20
		var key_label:=make_label(box.position+Vector2(0,33),11,Color("8fa8b2"),HORIZONTAL_ALIGNMENT_LEFT,55)
		if id in ["dash","skill"]:
			label.position=box.position+Vector2(31,0)
			label.size.x=46
			label.add_theme_font_size_override("font_size",22)
			key_label.add_theme_font_size_override("font_size",12)
		icon_controls[id]={"box":box,"label":label,"key_label":key_label,"action":actions[id]}
		index+=1
	for i in range(5):
		var box:=TextureRect.new();box.position=Vector2(420+i*34,85);box.size=Vector2(24,24)
		box.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;box.mouse_filter=Control.MOUSE_FILTER_STOP
		add_child(box);rule_controls.append(box)
func refresh_icons() -> void:
	# 常驻长说明消失；详情仍通过Tab、暂停和F1取得，原字段保留供旧接口访问。
	for label in [hint_label,mechanic_label,changes_label,field_label,supply_label,cooldown_label,item_label]: label.visible=false
	for id in icon_controls:
		var entry: Dictionary=icon_controls[id]
		var count: String=""
		if world.inventory.supplies.has(id): count=str(world.inventory.supplies[id])
		elif id=="dash": count="%.1f"%world.player.dash_cd if world.player.dash_cd>0 else "就绪"
		elif id=="skill": count="%.1f"%world.player.skill_cd if world.player.skill_cd>0 else "就绪"
		entry.label.text=count
		if id in ["dash","skill"]:
			entry.label.add_theme_color_override("font_color",Color("7fffe1") if count=="就绪" else Color("ffd274"))
		entry.key_label.text=Keymap.label_for(entry.action)
		entry.box.tooltip_text=Icon.LABELS[id]+" · "+Keymap.label_for(entry.action)
		entry.box.modulate=Color("97d8e7") if count!="0" else Color("6b7683")
	for i in range(rule_controls.size()):
		var box: TextureRect=rule_controls[i];box.visible=i<world.campaign_world.current_rules.size()
		if box.visible:
			var id: String=world.campaign_world.current_rules[i];box.texture=Icon.texture(id)
			box.tooltip_text=Icon.description(id)
	queue_redraw()
func _draw() -> void:
	if not is_instance_valid(world) or not is_instance_valid(world.player): return
	for id in ["dash","skill"]:
		if not icon_controls.has(id): continue
		var left: float=world.player.dash_cd if id=="dash" else world.player.skill_cd
		var duration: float=world.player.dash_interval if id=="dash" else world.player.skill_interval
		var at: Vector2=icon_controls[id].box.position
		var fraction: float=clampf(left/maxf(.1,duration),0,1)
		draw_rect(Rect2(at-Vector2(3,3),Vector2(76,56)),Color("14262f"))
		draw_rect(Rect2(at+Vector2(0,49),Vector2(70,5)),Color("40545f"))
		draw_rect(Rect2(at+Vector2(0,49),Vector2(70*(1-fraction),5)),Color("ffd274") if left>0 else Color("7fffe1"))
		if left>0: draw_arc(at+Vector2(16,16),20,-PI/2,-PI/2+TAU*fraction,28,Color("ffd274"),4,true)
	draw_item_cooldowns()



## 道具冷却属于公共HUD：旧模式也显示，不依赖完整篇章绘制层。
func draw_item_cooldowns() -> void:
	for i in range(world.items.slots.size()):
		var id: String=world.items.slots[i]
		var at:=Vector2(860+i*178,746)
		if id=="":
			draw_string(FONT,at+Vector2(0,22),"主动槽空缺",HORIZONTAL_ALIGNMENT_LEFT,130,14,Color("c2dedf"));continue
		if world.depth_view.icons.has(id): draw_texture_rect(world.depth_view.icons[id],Rect2(at,Vector2(38,38)),false)
		draw_string(FONT,at+Vector2(42,12),world.items.key_label_for(id)+" "+str(world.items.definition(id).name),HORIZONTAL_ALIGNMENT_LEFT,130,12,Color("c2dedf"))
		var left: float=world.items.cooldown_left(id)
		var fraction: float=clampf(left/maxf(.1,float(world.items.definition(id).cooldown)),0,1)
		draw_string(FONT,at+Vector2(42,38),"%.1f秒"%left if left>0 else "就绪",HORIZONTAL_ALIGNMENT_LEFT,130,22,Color("ffd274") if left>0 else Color("7fffe1"))
		draw_rect(Rect2(at+Vector2(42,42),Vector2(126,5)),Color("40545f"))
		draw_rect(Rect2(at+Vector2(42,42),Vector2(126*(1-fraction),5)),Color("ffd274") if left>0 else Color("7fffe1"))
		if left>0: draw_arc(at+Vector2(19,19),20,-PI/2,TAU*fraction-PI/2,24,Color("ffd274"),4)
