extends Control
## HUD只读世界状态；三栏摘要、统一Hotbar、状态/规则图标，不承担战斗和输入。
const Tokens = preload("res://scripts/ui/ui_tokens.gd")
const Slot = preload("res://scripts/ui/hotbar_slot.gd")
const Icon = preload("res://scripts/ui/icon_vocabulary.gd")
const Keymap = preload("res://scripts/systems/keymap_text.gd")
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
const TOP_HEIGHT := 96.0
const FIELD_HEIGHT := 118.0
const OBJECTIVE_SAMPLE_SECONDS := 0.1
const LEFT_COLUMN_W := 320.0
const CENTER_X := 380.0
const CENTER_W := 504.0
const RIGHT_COLUMN_W := 320.0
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
var icon_controls: Dictionary = {}
var hotbar: Dictionary = {}
var bomb_fuse_badges: Array[ColorRect] = []
var bomb_fuse_labels: Array[Label] = []
var rule_controls: Array[TextureRect] = []
var status_slots: Array[Control] = []
var resource_controls: Dictionary = {}
var objective_icon: TextureRect
var objective_track: ColorRect
var objective_fill: ColorRect
var objective_sample_left := 0.0
var ally_sample_left := 0.0
var objective_sample_phase: Array = []
var last_objective_view: Array = []
var resource_track: ColorRect
var resource_fill: ColorRect
var seen_rules: Dictionary = {}
var previous_chapter := ""
var last_first_watch := false
signal model_changed
var last_model: Array=[]
var invalidated:=true
var refresh_count:=0
var key_refresh_left:=0.0
var key_labels: Dictionary={}
func invalidate() -> void: invalidated=true
func model_key() -> Array:
	var p=world.player
	# 向上量化：正数最后0.1秒与归零必须是不同模型，避免冷却/状态图标滞留。
	return [ceili(p.hp),roundi(p.max_hp),p.shield_charges,p.level,p.xp,world.inventory.gold,int(world.cargo.counts.get("灰烬碎片",0)),ceili(p.dash_cd*10),ceili(p.skill_cd*10),ceili(p.invulnerable*10),ceili(p.slow_time*10),int(world.kit.value),world.state,world.story.current,world.director.act_index,int(world.director.act_elapsed),world.expedition.mode,int(world.expedition.progress),world.weapons.active,world.weapons.slots.hash(),world.inventory.supplies.hash(),world.items.slots.hash(),cooldown_signature(),world.campaign_world.current_rules.hash(),world.debug.session_active,p.character_id,p.dash_interval,p.skill_interval,p.max_hp,world.kills,world.depth_enabled]


func setup(controller: Node) -> void:
	world = controller
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar = make_rect(Vector2.ZERO, Vector2(1280, TOP_HEIGHT), Color(0.02, .04, .06, .36))
	name_label = make_label(Vector2(48, 8), 14, Tokens.NEUTRAL, HORIZONTAL_ALIGNMENT_LEFT, LEFT_COLUMN_W)
	hp_label = make_label(Vector2(48, 28), 18, Color("f2e7d6"), HORIZONTAL_ALIGNMENT_LEFT, LEFT_COLUMN_W)
	hp_track = make_rect(Vector2(48, 56), Vector2(320, 8), Color("241a20"))
	hp_fill = make_rect(Vector2(48, 56), Vector2(320, 8), Tokens.DANGER)
	status_label = make_label(Vector2(48, 72), 12, Tokens.DANGER, HORIZONTAL_ALIGNMENT_LEFT, LEFT_COLUMN_W)
	title_label = make_label(Vector2(CENTER_X, 8), 20, Tokens.REWARD, HORIZONTAL_ALIGNMENT_CENTER, CENTER_W)
	objective_label = make_label(Vector2(420, 40), 16, Color("dfeaf0"), HORIZONTAL_ALIGNMENT_CENTER, 424)
	objective_icon = make_icon(Vector2(388, 40), Vector2(24, 24))
	# 显示已有的悬停说明，但不以 STOP 吞掉操作输入。
	for control: Control in [hp_label, title_label, objective_label, objective_icon, status_label]:
		control.mouse_filter = Control.MOUSE_FILTER_PASS
	xp_label = make_label(Vector2(912, 8), 16, Tokens.NEUTRAL, HORIZONTAL_ALIGNMENT_LEFT, 308)
	xp_track = make_rect(Vector2(912, 36), Vector2(308, 6), Color("12262c"))
	xp_fill = make_rect(Vector2(912, 36), Vector2(308, 6), Tokens.FRIENDLY)
	kit_label = make_label(Vector2(940, 48), 14, Tokens.EMBER, HORIZONTAL_ALIGNMENT_LEFT, 280)
	var ember_icon := make_icon(Vector2(912, 48), Vector2(24, 24))
	ember_icon.texture = Icon.texture("ember")
	resource_track = make_rect(Vector2(912, 76), Vector2(308, 4), Color("36261e"))
	resource_fill = make_rect(Vector2(912, 76), Vector2(308, 4), Tokens.EMBER)
	changes_label = make_label(Vector2(CENTER_X + 12, 58), 14, Color("dfeaf0"), HORIZONTAL_ALIGNMENT_CENTER, CENTER_W - 24)
	field_label = make_label(Vector2(CENTER_X + 12, 91), 15, Tokens.REWARD, HORIZONTAL_ALIGNMENT_CENTER, CENTER_W - 24)
	for row: Label in [changes_label, field_label]:
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		row.hide()
	objective_track = make_rect(Vector2(CENTER_X + 52, 84), Vector2(CENTER_W - 104, 4), Color("35303a"))
	objective_fill = make_rect(objective_track.position, objective_track.size, Tokens.REWARD)
	objective_track.hide()
	objective_fill.hide()
	mechanic_label = hidden_label(Vector2(48, 686), 1184)
	item_label = hidden_label(Vector2(48, 712), 1184)
	supply_label = hidden_label(Vector2(48, 742), 1184)
	cooldown_label = hidden_label(Vector2(760, 742), 472)
	hint_label = hidden_label(Vector2(48, 772), 1184)
	setup_icon_bar()

func make_label(at: Vector2, font_size: int, color: Color, align: int = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> Label:
	var label := Label.new()
	label.position = at
	label.add_theme_font_override("font", Tokens.FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = align
	label.size = Vector2(maxf(1, width), 24)
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label
func hidden_label(at: Vector2, width: float) -> Label:
	var label := make_label(at, 14, Tokens.NEUTRAL, HORIZONTAL_ALIGNMENT_LEFT, width)
	label.hide()
	return label
func make_rect(at: Vector2, box_size: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.position = at
	rect.size = box_size
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	return rect
func make_icon(at: Vector2, box_size: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.position = at
	icon.size = box_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(icon)
	return icon
func setup_icon_bar() -> void:
	var ids := ["weapon_a", "weapon_b", "dash", "skill", "item_1", "item_2", "heal", "barrier", "bomb", "backpack"]
	for i in range(ids.size()):
		var id: String = ids[i]
		var slot := Slot.new()
		slot.position = Vector2(244 + i * (Tokens.SLOT + Tokens.SPACE), 720)
		add_child(slot)
		hotbar[id] = slot
		if id in ["heal", "barrier", "bomb", "backpack", "dash", "skill"]:
			icon_controls[id] = {"box":slot, "label":slot.label, "key_label":slot.key_label, "action":id}
		if id.begins_with("item_"):
			# 独立提示放在槽上方；槽内的冷却数字和明暗仍表示下一次投掷。
			var badge := make_rect(slot.position - Vector2(0, 23), Vector2(Tokens.SLOT, 21), Color("13282d"))
			badge.mouse_filter = Control.MOUSE_FILTER_PASS
			var caption := make_label(Vector2(0, -2), 12, Tokens.FRIENDLY, HORIZONTAL_ALIGNMENT_CENTER, Tokens.SLOT)
			caption.reparent(badge, false)
			badge.hide()
			bomb_fuse_badges.append(badge)
			bomb_fuse_labels.append(caption)
	for i in range(5):
		var icon := make_icon(Vector2(548 + i * 32, 72), Vector2(24, 24))
		rule_controls.append(icon)
	for i in range(4):
		var slot := Slot.new()
		slot.size = Vector2(40, 40)
		slot.position = Vector2(208 + i * 40, 8)
		slot.hide()
		add_child(slot)
		status_slots.append(slot)
	for i in range(2):
		var id: String = ["gold", "material"][i]
		var icon := make_icon(Vector2(48, 726 + i * 32), Vector2(24, 24))
		icon.texture = Icon.texture(id)
		var caption := make_label(Vector2(80, 726 + i * 32), 14, Tokens.REWARD, HORIZONTAL_ALIGNMENT_LEFT, 148)
		resource_controls[id] = {"icon":icon, "label":caption}
func tick(dt: float) -> void:
	if not is_instance_valid(world.player): return
	key_refresh_left-=dt
	if key_refresh_left<=0:
		key_refresh_left=.5
		for id in hotbar:
			var action := hotbar_action(id)
			var value:=Keymap.label_for(action)
			if key_labels.get(action,"")!=value: key_labels[action]=value;invalidated=true
	var key:=model_key()
	if invalidated or key!=last_model:
		last_model=key;invalidated=false;model_changed.emit();refresh(true)
	# 范围进入/离开不一定改变战斗模型；单独更新目标行，不因此重绘整个热键栏。
	objective_sample_left -= dt
	refresh_objective()
	ally_sample_left -= dt
	refresh_ally_status()
	refresh_bomb_fuses()

func refresh(from_model: bool=false) -> void:
	if not from_model: key_labels.clear()
	if not is_instance_valid(world) or not is_instance_valid(world.player): return
	refresh_count+=1
	var p = world.player
	var pilot: bool = world.first_watch_active()
	var stage: Dictionary = world.director.current()
	name_label.text = str(world.data.characters[world.selected_character].name)
	hp_label.text = "%d / %d" % [ceili(p.hp), roundi(p.max_hp)]
	hp_label.tooltip_text = "生命；护盾层数见相邻护盾图标"
	hp_fill.size.x = 320 * clampf(p.hp / maxf(1, p.max_hp), 0, 1)
	hp_fill.color = Tokens.DANGER if p.hp / maxf(1, p.max_hp) < .35 else Color("d96a72")
	if not from_model: refresh_ally_status(true)
	var act: Dictionary = world.director.current_act()
	if not pilot:
		title_label.text = str(act.get("name", stage.get("name", "")))
		title_label.tooltip_text = str(stage.get("name", ""))
	refresh_objective(true, not from_model)
	xp_label.text = "等级 %d  ·  %d / %d" % [p.level, p.xp, p.xp_needed()]
	xp_fill.size.x = 308 * clampf(float(p.xp) / maxf(1, p.xp_needed()), 0, 1)
	kit_label.text = world.kit_resource_text()
	resource_fill.size.x = 308 * world.kit.ratio()
	resource_controls.gold.label.text = str(world.inventory.gold)
	resource_controls.material.label.text = str(world.cargo.counts.get("灰烬碎片", 0))
	resource_controls.gold.icon.tooltip_text = "灰币：休整时购买补给与装备"
	resource_controls.material.icon.tooltip_text = "灰烬碎片：休整时三片制作回复药与护盾符"
	for id in resource_controls:
		resource_controls[id].icon.visible = not pilot
		resource_controls[id].label.visible = not pilot
	refresh_icons()
	if not from_model:
		refresh_bomb_fuses()

func hotbar_action(id: String) -> String:
	if id.begins_with("weapon_"):
		return "weapon_switch"
	if id.begins_with("item_"):
		return world.items.action_for_slot(0 if id == "item_1" else 1)
	return id

## 自动引信与手动引爆独立于投掷冷却；只查看当前主动槽对应的最早一枚。
func refresh_bomb_fuses() -> void:
	var show_active: bool = world.state == "playing" and not world.player.dead and is_visible_in_tree()
	for i in range(bomb_fuse_badges.size()):
		var badge := bomb_fuse_badges[i]
		if not show_active or i >= world.items.slots.size():
			badge.hide()
			continue
		var id: String = world.items.slots[i]
		var pending: Dictionary = world.items.pending_bomb_for(id) if not id.is_empty() and world.items.owns(id) else {}
		if pending.is_empty() or str(world.items.definition(id).get("kind", "")) != "bomb":
			badge.hide()
			continue
		var fuse := float(pending.get("fuse", 0.0))
		if not is_finite(fuse) or fuse <= 0.0:
			badge.hide()
			continue
		var action: String = world.items.action_for_slot(i)
		var key: String = key_labels[action] if key_labels.has(action) else Keymap.label_for(action)
		var status := "引信" if key.is_empty() else "可引爆"
		var fuse_text := "%s %.1f秒" % [status, ceilf(fuse * 10.0) * 0.1]
		var caption := bomb_fuse_labels[i]
		if caption.text != fuse_text:
			caption.text = fuse_text
		var binding_note := "主动槽未绑定按键，只会在引信结束时引爆。" if key.is_empty() else "按 %s 提前引爆；投掷冷却不变。" % key
		var tooltip := "%s\n%s" % [fuse_text, binding_note]
		if badge.tooltip_text != tooltip:
			badge.tooltip_text = tooltip
		badge.show()

## 距离阈值改变不依赖其余 HUD 模型；低频采样保持同伴状态可读。
func refresh_ally_status(force: bool = false) -> void:
	if not force and ally_sample_left > 0.0: return
	ally_sample_left = OBJECTIVE_SAMPLE_SECONDS
	var order_text: String = world.ally_order_text() if world.state == "playing" else ""
	var debug_on: bool = is_instance_valid(world.debug) and world.debug.session_active
	var text := order_text
	if debug_on:
		text = "调试会话 · 沙盒" if order_text.is_empty() else "沙盒 · " + order_text
	if text == status_label.text and status_label.visible == not text.is_empty(): return
	status_label.text = text
	status_label.tooltip_text = text
	status_label.visible = not text.is_empty()
	status_label.add_theme_color_override("font_color", Tokens.DANGER if debug_on else Tokens.FRIENDLY)

func refresh_objective(full_refresh: bool = false, force: bool = false) -> void:
	var playing_depth: bool = world.depth_enabled and world.state == "playing" and is_visible_in_tree()
	var pilot: bool = world.first_watch_active()
	if not playing_depth and not full_refresh:
		return
	var heal_count := int(world.inventory.supplies.get("heal", 0))
	var phase: Array = [playing_depth, world.state, world.story.current, world.director.act_index, world.expedition.mode, heal_count, pilot, world.director.boss_active]
	if playing_depth and not force and objective_sample_left > 0.0 and phase == objective_sample_phase:
		return
	objective_sample_phase = phase
	objective_sample_left = OBJECTIVE_SAMPLE_SECONDS
	var status: Dictionary = {}
	if playing_depth:
		status = world.expedition.status_for(world.player.position, heal_count)
	var title := str(status.get("title", ""))
	var detail := str(status.get("detail", ""))
	var event := str(status.get("event", ""))
	var ratio := float(status.get("progress", -1.0))
	if ratio >= 1.0 and not title.is_empty():
		# 野外行动达成不是章节过关；顶行交还给关卡目标，仍可阅读完成/落点提示。
		detail = title if detail.is_empty() else "%s · %s" % [title, detail]
		title = ""
		ratio = -1.0
	if title.is_empty():
		title = world.director.progress_text()
	# 只量化绘制宽度；任务计数及可互动文案是实际状态，不依赖颜色。
	var progress_percent := roundi(clampf(ratio, 0.0, 1.0) * 100.0) if ratio >= 0.0 else -1
	var mode: String = world.expedition.mode if playing_depth else "story"
	var objective_tooltip: String = world.objective_line()
	var mechanic_tooltip: String = world.mechanic_line()
	var rules_signature: int = world.campaign_world.current_rules.hash() if pilot else 0
	var next_view: Array = [title, detail, event, progress_percent, mode, objective_tooltip, mechanic_tooltip, pilot, world.director.boss_active, rules_signature]
	if pilot:
		if next_view == last_objective_view:
			return
		show_first_watch_objective(title, detail, event, progress_percent, objective_tooltip)
		last_first_watch = true
		last_objective_view = next_view
		return
	if last_first_watch:
		last_first_watch = false
		title_label.position.y = 8.0
		objective_track.position.y = 84.0
		objective_fill.position.y = 84.0
		objective_icon.show()
		field_label.position = Vector2(CENTER_X + 12, 91)
		field_label.size.x = CENTER_W - 24
		field_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		field_label.add_theme_font_size_override("font_size", 15)
	if next_view == last_objective_view:
		return
	last_objective_view = next_view
	var expanded := not detail.is_empty() or not event.is_empty() or progress_percent >= 0
	top_bar.size.y = FIELD_HEIGHT if expanded else TOP_HEIGHT
	var target_width := minf(424, Tokens.FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 4)
	objective_icon.position = Vector2(CENTER_X + (CENTER_W - target_width - 32) * 0.5, 33 if expanded else 40)
	objective_label.position = objective_icon.position + Vector2(32, 0)
	objective_label.size.x = target_width
	objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	objective_label.text = title
	objective_label.tooltip_text = objective_tooltip
	objective_icon.texture = Icon.texture(mode if mode != "" else "story")
	objective_icon.tooltip_text = mechanic_tooltip
	update_objective_row(changes_label, detail)
	update_objective_row(field_label, event)
	objective_track.visible = progress_percent >= 0
	objective_fill.visible = progress_percent > 0
	objective_fill.size.x = objective_track.size.x * maxf(0, progress_percent) / 100.0
	for i in range(rule_controls.size()):
		# 扩展时移到右栏资源条下方，与中栏事件及 y=120 的提示横幅错开。
		rule_controls[i].position = Vector2(912 + i * 32, 92) if expanded else Vector2(548 + i * 32, 72)

func show_first_watch_objective(title: String, detail: String, event: String, progress: int, objective_tooltip: String) -> void:
	var headline := title
	if world.director.boss_active:
		var boss_entry: Dictionary = world.campaign_world.boss_entry()
		var target_name := str(boss_entry.get("name", "本幕守卫"))
		if is_instance_valid(world.warden) and not world.warden.dead:
			target_name = str(world.warden.title)
		headline = "击败 " + target_name
	elif progress < 0 and world.director.act_kind() == "purge" and world.director.kill_target() > 0 and float(world.director.act_value("duration", 0.0)) <= 0.0:
		var target: int = world.director.kill_target()
		headline = "清除散兵 · %d/%d" % [mini(world.director.kills, target), target]
	elif progress < 0:
		headline = "%s · %s" % [world.director.objective_text(), title]

	# 正中央只保留当前目标和眼下可用的一条提示；同时发生的事件移到右栏而不删文案。
	title_label.position.y = 12.0
	title_label.text = headline
	title_label.tooltip_text = objective_tooltip
	objective_icon.hide()
	objective_label.position = Vector2(CENTER_X, 43)
	objective_label.size.x = CENTER_W
	objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var guidance := event if detail.is_empty() else detail
	objective_label.text = guidance
	objective_label.tooltip_text = guidance
	changes_label.hide()
	field_label.position = Vector2(904, 89)
	field_label.size.x = 328
	field_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	field_label.add_theme_font_size_override("font_size", 14)
	update_objective_row(field_label, event if not detail.is_empty() else "")
	objective_track.position.y = 75.0
	objective_fill.position.y = 75.0
	objective_track.visible = progress >= 0
	objective_fill.visible = progress > 0
	objective_fill.size.x = objective_track.size.x * maxf(0, progress) / 100.0
	var has_rules: bool = not world.campaign_world.current_rules.is_empty()
	top_bar.size.y = FIELD_HEIGHT if has_rules or field_label.visible else TOP_HEIGHT
	for i in range(rule_controls.size()):
		rule_controls[i].position = Vector2(548 + i * 32, 92)

func update_objective_row(label: Label, text: String) -> void:
	label.text = text
	label.tooltip_text = text
	label.visible = not text.is_empty()

func refresh_depth() -> void:
	refresh()
func refresh_icons() -> void:
	var p = world.player
	for id in hotbar:
		var slot: Control = hotbar[id]
		var texture: Texture2D = Icon.texture(id)
		var action := hotbar_action(id)
		var count := ""
		var left := 0.0
		var total := 1.0
		var selected := false
		var enabled := true
		var description: String = Icon.LABELS.get(id, "")
		if id.begins_with("weapon_"):
			var index := 0 if id == "weapon_a" else 1
			enabled = world.depth_enabled
			var weapon_id: String = world.weapons.slots[index] if enabled else ""
			texture = world.depth_view.icons.get(weapon_id, null)
			selected = index == world.weapons.active and enabled
			description = str(world.weapons.catalog.get(weapon_id, {}).get("name", "当前模式无双武器"))
			count = "A" if index == 0 else "B"
		elif id.begins_with("item_"):
			var index := 0 if id == "item_1" else 1
			var item_id: String = world.items.slots[index] if index < world.items.slots.size() else ""
			enabled = item_id != ""
			texture = world.textures.get("item_" + item_id, world.depth_view.icons.get(item_id, null))
			if enabled:
				left = world.items.cooldown_left(item_id)
				var definition: Dictionary = world.items.definition(item_id)
				total = float(definition.cooldown)
				description = str(definition.name) + "：" + str(definition.get("description", ""))
				if str(definition.get("kind", "")) == "bomb":
					description += "\n槽内冷却是下一次投掷；上方提示是已投出炸弹的引信。"
			else: description = "主动槽空缺：在安全点打开行囊拖入道具"
		elif id == "dash":
			left = p.dash_cd
			total = p.dash_interval
		elif id == "skill":
			left = p.skill_cd
			total = p.skill_interval
			description = {"lan":"焚潮", "yin":"流星弩雨", "suo":"守誓震波"}.get(p.character_id, "角色技能")
		elif world.inventory.supplies.has(id):
			count = str(world.inventory.supplies[id])
			enabled = int(world.inventory.supplies[id]) > 0
		elif id == "backpack": enabled = world.depth_enabled
		if texture == null: texture = Icon.texture("backpack")
		var key_text: String=key_labels[action] if key_labels.has(action) else Keymap.label_for(action)
		slot.set_state(texture, key_text, count, left, total, selected, enabled, description + " · " + key_text)
	refresh_statuses()
	for i in range(rule_controls.size()):
		var icon: TextureRect = rule_controls[i]
		icon.visible = i < world.campaign_world.current_rules.size()
		if icon.visible:
			var id: String = world.campaign_world.current_rules[i]
			icon.texture = Icon.texture(id)
			icon.tooltip_text = Icon.description(id)
			if not seen_rules.has(id):
				seen_rules[id] = true
				world.tutorial_hint("hud_rule_" + id, Icon.description(id))
func refresh_statuses() -> void:
	var p = world.player
	var statuses: Array[Dictionary] = []
	if p.shield_charges > 0: statuses.append({"id":"barrier", "count":str(p.shield_charges), "left":0.0})
	if p.invulnerable > 0: statuses.append({"id":"invulnerable", "count":"", "left":p.invulnerable})
	if p.slow_time > 0: statuses.append({"id":"slow", "count":"", "left":p.slow_time})
	if p.hp < p.max_hp * .35: statuses.append({"id":"danger", "count":"!", "left":0.0})
	for i in range(status_slots.size()):
		var slot: Control = status_slots[i]
		slot.visible = i < statuses.size()
		if slot.visible:
			var status: Dictionary = statuses[i]
			slot.set_state(Icon.texture(status.id), "", status.count, float(status.left), maxf(1, float(status.left)), false, true, Icon.description(status.id))
			slot.label.add_theme_font_size_override("font_size", 12)
func draw_item_cooldowns() -> void:
	# 绘制已归统一槽组件；保留入口兼容旧调用，不再重复绘制。
	pass

func cooldown_signature() -> int:
	var value:=0
	for id in world.items.cooldowns: value=value*31+ceili(float(world.items.cooldowns[id])*10)
	return value
