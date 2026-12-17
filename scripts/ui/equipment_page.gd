extends RefCounted
const Backpack = preload("res://scripts/systems/backpack_system.gd")
const Slot = preload("res://scripts/ui/inventory_slot.gd")
const Keymap = preload("res://scripts/systems/keymap_text.gd")
const ORIGINS := ["playing", "rest", "shop", "paused", "build"]
## 页面只展示与发出装备请求；物品拥有权由 WeaponSystem / ItemSystem 管理。
static func open(world: Node, previous: String, craft_message: String = "") -> void:
	if previous not in ORIGINS:
		return
	# 主控制器也会从章节图/成就层恢复原行囊；这些入口不能改写已有回程。
	if world.state != previous and (world.state not in ["equipment", "map", "achievements"] or world.equipment_return != previous):
		return
	world.equipment_return=previous
	world.state="equipment"
	world.ui.display("守夜行囊", "八格背包 · 双武器 · 四格遗物。战斗中只可切换已装备武器；完整换装要等安全点。")
	if not craft_message.is_empty():
		world.ui.label(craft_message)
	world.ui.label("当前武器：%s · %s切换\n构筑：冰霜%d/3 · 爆燃%d/3 · 雷雨%d/3" % [world.weapons.current().name,Keymap.label_for("weapon_switch"),int(world.weapons.routes.get("ice",0)),int(world.weapons.routes.get("fire",0)),int(world.weapons.routes.get("storm",0))])
	var page: WeakRef = weakref(grid(world, previous))
	world.ui.action_row([
		{"label":"查看守夜档案","callback":codex.bind(world, previous, page)},
		{"label":"返回","callback":close_page.bind(world, previous, page)},
	],2)

## 同一个 state 与 origin 可连续出现。只允许当前仍挂在正文且可见的页面发出操作。
static func current_page(world: Node, previous: String, page: WeakRef) -> bool:
	if world.state != "equipment" or world.equipment_return != previous or previous not in ORIGINS:
		return false
	var anchor := page.get_ref() as Control
	return is_instance_valid(anchor) and anchor.is_visible_in_tree() and anchor.get_parent() == world.ui.box

static func close_page(world: Node, previous: String, page: WeakRef) -> void:
	if current_page(world, previous, page):
		close(world)

static func close(world: Node) -> void:
	if world.state != "equipment":
		return
	var previous: String=world.equipment_return
	if previous not in ORIGINS:
		if is_instance_valid(world.player) and not world.player.dead:
			world.open_pause_menu()
		return
	world.state=previous
	if previous=="playing": world.ui.panel.hide()
	elif previous=="rest": world.show_rest_panel(world.director.act_index,str(world.director.current_act().get("name","")))
	elif previous=="shop": world.render_shop()
	elif previous=="paused": world.open_pause_menu()
	elif previous=="build": world.render_build()

static func codex(world: Node, previous: String, page: WeakRef) -> void:
	if not current_page(world, previous, page):
		return
	world.ui.display("守夜档案", "遇见 → 首杀 → 五次击杀 → 剧情后果。知识解锁，没有永久伤害加成。")
	var codex_page: WeakRef = weakref(world.ui.box.get_child(0))
	var text:=""
	for id in world.data.enemies:
		var count:=int(world.discovery.kills.get(id,0))
		var entry: Dictionary=world.data.enemies[id]
		text+="\n"+str(entry.get("name",id))+" · "+("未知剪影" if not world.discovery.encounters.has(id) else ("已遇见" if count==0 else "击败 %d 次"%count))
		if count>0: text+="\n生命基线 %d；攻击基线 %d（实局受曲线修正）。"%[entry.hp,entry.damage]
		if count>=5:
			var knowledge: Dictionary=world.data.read_json("res://data/enemy_knowledge.json").get(id,{})
			text+="\n职责："+str(knowledge.get("role",""))+"\n反制："+str(knowledge.get("counter",""))+"\n组合："+str(knowledge.get("combo",""))
			if count>=15: text+="\n旧事："+str(knowledge.get("lore",""))
	text+="\n\n人物与世界：\n"+world.weapons.ledger(world)
	world.ui.document(text)
	world.ui.button("返回行囊", redraw.bind(world, previous, codex_page))

static func redraw(world: Node, previous: String, page: WeakRef) -> void:
	if current_page(world, previous, page):
		open(world, previous)

static func craft(world: Node, previous: String, page: WeakRef) -> void:
	if not current_page(world, previous, page): return
	var plan: Dictionary = world.cargo.craft_plan(world, previous)
	if not bool(plan.get("ok", false)):
		open(world, previous, str(plan.get("reason", "本次未制作。")))
		return
	if world.cargo.craft(world, previous):
		# 制作与重新绘制之间没有等待：结果先放在新面板顶部，而非仅靠短暂浮条。
		open(world, previous, "制作完成（消耗灰烬碎片 %d）\n%s" % [int(plan.get("cost", 0)), craft_outputs(plan)])
	else:
		open(world, previous, "本次未制作，请重新查看材料与储备。")

static func craft_outputs(plan: Dictionary) -> String:
	var heal: Vector3i = plan.get("heal", Vector3i.ZERO)
	var barrier: Vector3i = plan.get("barrier", Vector3i.ZERO)
	var lines := PackedStringArray()
	if heal != Vector3i.ZERO:
		lines.append("回复药：" + supply_destinations(heal))
	if barrier != Vector3i.ZERO:
		lines.append("护盾符：" + supply_destinations(barrier))
	var gold := int(plan.get("gold", 0))
	if gold > 0:
		lines.append("溢出合计折为 %d 灰币。" % gold)
	return "\n".join(lines)

static func supply_destinations(split: Vector3i) -> String:
	var parts := PackedStringArray()
	if split.x > 0: parts.append("携行 +%d" % split.x)
	if split.y > 0: parts.append("储备 +%d" % split.y)
	if split.z > 0: parts.append("%d 份折为灰币" % split.z)
	return "、".join(parts)

static func craft_controls(world: Node, previous: String, page: WeakRef) -> void:
	var plan: Dictionary = world.cargo.craft_plan(world, previous)
	var ready := bool(plan.get("ok", false))
	var hint := craft_outputs(plan) if ready else str(plan.get("reason", "当前不能制作。"))
	if not hint.is_empty():
		world.ui.label(("本次制作预览\n" if ready else "") + hint)
	var button: Button = world.ui.button("制作回复药＋护盾符（灰烬碎片 %d）" % int(plan.get("cost", 0)), craft.bind(world, previous, page))
	button.disabled = not ready
	button.tooltip_text = hint

## 物品格与装备槽直接拖放，取消重复的逐物品装备按钮。
static func grid(world: Node, previous: String) -> GridContainer:
	world.ui.label("拖动物品到对应装备槽；拖回行囊可卸下。悬停查看说明。" if world.weapons.can_equip(previous) else "战斗中行囊只读，休整或商店可拖拽换装。")
	var layout := GridContainer.new(); layout.columns=4
	layout.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	world.ui.box.add_child(layout)
	var page: WeakRef = weakref(layout)
	for i in range(2):
		cell(world,layout,{"kind":"weapon","id":world.weapons.slots[i]},"weapon",i,previous,"武器 "+("A" if i==0 else "B"))
	for i in range(2):
		cell(world,layout,{"kind":"active","id":world.items.slots[i]},"active",i,previous,"主动 "+str(i+1))
	for i in range(4):
		var data := {"kind":"relic","id":world.weapons.relics[i]} if i<world.weapons.relics.size() else {}
		cell(world,layout,data,"relic",i,previous,"遗物 "+str(i+1))
	var entries := Backpack.entries(world)
	for i in range(8): cell(world,layout,entries[i] if i<entries.size() else {},"pack",i,previous,"行囊 "+str(i+1))
	world.ui.label("补给携行最多 %d 份/类；营地储备：药 %d / 符 %d / 炸弹 %d" % [world.inventory.carry_cap, world.inventory.reserve.heal, world.inventory.reserve.barrier, world.inventory.reserve.bomb])
	if world.weapons.can_equip(previous):
		world.ui.button("从储备补满携行",restock.bind(world,previous,page))
		craft_controls(world, previous, page)
	return layout
static func restock(world: Node,previous: String,page: WeakRef) -> void:
	if not current_page(world, previous, page) or not world.weapons.can_equip(previous): return
	world.inventory.restock();open(world,previous)
static func cell(world: Node,parent: Control,data: Dictionary,target: String,index: int,previous: String,caption: String) -> void:
	var button := Slot.new();button.world=world;button.payload=data;button.target=target;button.slot=index;button.previous=previous
	button.text=caption+"\n"+Backpack.name_of(world,data);button.custom_minimum_size=Vector2(120,62)
	if world.depth_view.icons.has(str(data.get("id",""))): button.icon=world.depth_view.icons[str(data.id)];button.expand_icon=true
	button.tooltip_text=Backpack.name_of(world,data)
	var kind:=str(data.get("kind","")); var id:=str(data.get("id",""))
	if kind=="weapon" and world.weapons.catalog.has(id): button.tooltip_text+="\n"+str(world.weapons.catalog[id].description)
	elif kind=="relic" and world.weapons.relic_catalog.has(id): button.tooltip_text+="\n"+str(world.weapons.relic_catalog[id].description)
	if kind=="active": button.tooltip_text+="\n"+str(world.items.definition(id).get("description",""))
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button.transferred.connect(redraw.bind(world,previous,weakref(parent)))
	parent.add_child(button)
