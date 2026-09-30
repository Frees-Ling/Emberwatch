extends RefCounted
const Backpack = preload("res://scripts/systems/backpack_system.gd")
const Slot = preload("res://scripts/ui/inventory_slot.gd")
const Keymap = preload("res://scripts/systems/keymap_text.gd")
## 页面只展示与发出装备请求；物品拥有权由 WeaponSystem / ItemSystem 管理。
static func open(world: Node, previous: String) -> void:
	world.equipment_return=previous
	world.state="equipment"
	world.ui.display("守夜行囊", "八格背包 · 双武器 · 四格遗物。战斗中只可切换已装备武器；完整换装要等安全点。")
	var text := "武器 A：%s  /  B：%s\n当前：%s；%s 即时切换。\n\n行囊 %d/8\n" % [world.weapons.catalog[world.weapons.slots[0]].name,world.weapons.catalog[world.weapons.slots[1]].name,world.weapons.current().name,Keymap.label_for("weapon_switch"),Backpack.entries(world).size()]
	for id in world.weapons.pack: text+="· "+str(world.weapons.catalog[id].name)+"："+str(world.weapons.catalog[id].description)+"\n"
	for id in world.weapons.cargo: text+="· 剧情/契约："+id+"\n"
	text+="\n遗物 %d/4\n" % world.weapons.relics.size()
	for id in world.weapons.relics: text+="· "+str(world.weapons.relic_catalog[id].name)+"："+str(world.weapons.relic_catalog[id].description)+"\n"
	text+="\n构筑：冰霜 %d/3 · 爆燃 %d/3 · 雷雨 %d/3\n" % [int(world.weapons.routes.get("ice",0)),int(world.weapons.routes.get("fire",0)),int(world.weapons.routes.get("storm",0))]
	text+=world.weapons.ledger(world)
	grid(world,previous)
	world.ui.document(text)
	if world.weapons.can_equip(previous):
		for id in world.weapons.pack.duplicate():
			for slot in range(2): world.ui.button("装备 %s → 槽 %s" % [world.weapons.catalog[id].name,"A" if slot==0 else "B"],equip.bind(world,id,slot))
		for entry in world.items.catalog:
			if world.items.owns(str(entry.id)):
				for slot in range(2): world.ui.button("%s → 主动槽 %d" % [entry.name,slot+1],equip_item.bind(world,str(entry.id),slot))
	world.ui.button("查看守夜档案",codex.bind(world))
	world.ui.button("返回",close.bind(world))

static func equip(world: Node,id: String,slot: int) -> void:
	if world.weapons.equip(id,slot,world.equipment_return): open(world,world.equipment_return)
static func equip_item(world: Node,id: String,slot: int) -> void:
	if not world.weapons.can_equip(world.equipment_return): return
	if not world.items.owns(id) or slot>=world.items.slots.size(): return
	var other:=1-slot
	if world.items.slots[other]==id: return
	world.items.slots[slot]=id
	open(world,world.equipment_return)
static func close(world: Node) -> void:
	var previous: String=world.equipment_return
	world.state=previous
	if previous=="playing": world.ui.panel.hide()
	elif previous=="rest": world.show_rest_panel(world.director.act_index,str(world.director.current_act().get("name","")))
	elif previous=="shop": world.show_shop()
	elif previous=="paused": world.open_pause_menu()
	elif previous=="build": world.show_build()
	else: world.show_menu()
static func codex(world: Node) -> void:
	world.ui.display("守夜档案", "遇见 → 首杀 → 五次击杀 → 剧情后果。知识解锁，没有永久伤害加成。")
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
	world.ui.button("返回行囊",open.bind(world,world.equipment_return))

## 分类网格与拖放；键盘/点击按钮保留，无法拖动时仍然可以完整操作。
static func craft(world: Node,previous: String) -> void:
	if world.cargo.craft(world,previous): open(world,previous)

static func grid(world: Node, previous: String) -> void:
	world.ui.label("安全点可拖动到装备槽；剧情物不可丢弃。战斗中行囊只读。")
	var layout := GridContainer.new(); layout.columns=4
	layout.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	world.ui.box.add_child(layout)
	for i in range(2):
		cell(world,layout,{"kind":"weapon","id":world.weapons.slots[i]},"weapon",i,previous,"武器 "+("A" if i==0 else "B"))
	for i in range(2):
		cell(world,layout,{"kind":"active","id":world.items.slots[i]},"active",i,previous,"主动 "+str(i+1))
	for i in range(4):
		var data := {"kind":"relic","id":world.weapons.relics[i]} if i<world.weapons.relics.size() else {}
		cell(world,layout,data,"relic",i,previous,"遗物 "+str(i+1))
	var entries := Backpack.entries(world)
	for i in range(8): cell(world,layout,entries[i] if i<entries.size() else {},"pack",i,previous,"行囊 "+str(i+1))
	world.ui.label("补给携行最多3份/类；营地储备：药%d / 符%d / 炸弹%d" % [world.inventory.reserve.heal,world.inventory.reserve.barrier,world.inventory.reserve.bomb])
	if world.weapons.can_equip(previous):
		world.ui.button("从储备补满携行",restock.bind(world,previous))
		world.ui.button("制作回复药＋护盾符（灰烬碎片3）",craft.bind(world,previous))
		for id in world.weapons.relics.duplicate(): world.ui.button("卸下 "+Backpack.name_of(world,{"kind":"relic","id":id}),move_relic.bind(world,id,"pack",0,previous))
		for id in world.weapons.relic_pack.duplicate():
			for i in range(4): world.ui.button("装备 "+Backpack.name_of(world,{"kind":"relic","id":id})+" → 遗物"+str(i+1),move_relic.bind(world,id,"relic",i,previous))
static func restock(world: Node,previous: String) -> void:
	world.inventory.restock();open(world,previous)
static func move_relic(world: Node,id: String,target: String,index: int,previous: String) -> void:
	if Backpack.move(world,{"kind":"relic","id":id},target,index,previous): open(world,previous)
static func cell(world: Node,parent: Control,data: Dictionary,target: String,index: int,previous: String,caption: String) -> void:
	var button := Slot.new();button.world=world;button.payload=data;button.target=target;button.slot=index;button.previous=previous
	button.text=caption+"\n"+Backpack.name_of(world,data);button.custom_minimum_size=Vector2(120,62)
	if world.depth_view.icons.has(str(data.get("id",""))): button.icon=world.depth_view.icons[str(data.id)];button.expand_icon=true
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button.transferred.connect(open.bind(world,previous))
	parent.add_child(button)
