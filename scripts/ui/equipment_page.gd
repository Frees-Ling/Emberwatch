extends RefCounted
const Keymap = preload("res://scripts/systems/keymap_text.gd")
## 页面只展示与发出装备请求；物品拥有权由 WeaponSystem / ItemSystem 管理。
static func open(world: Node, previous: String) -> void:
	world.equipment_return=previous
	world.state="equipment"
	world.ui.display("守夜行囊", "八格背包 · 双武器 · 四格遗物。战斗中只可切换已装备武器；完整换装要等安全点。")
	var text := "武器 A：%s  /  B：%s\n当前：%s；%s 即时切换。\n\n行囊 %d/8\n" % [world.weapons.catalog[world.weapons.slots[0]].name,world.weapons.catalog[world.weapons.slots[1]].name,world.weapons.current().name,Keymap.label_for("weapon_switch"),world.weapons.pack.size()+world.weapons.cargo.size()+maxi(0,world.items.owned.size()-2)]
	for id in world.weapons.pack: text+="· "+str(world.weapons.catalog[id].name)+"："+str(world.weapons.catalog[id].description)+"\n"
	for id in world.weapons.cargo: text+="· 剧情/契约："+id+"\n"
	text+="\n遗物 %d/4\n" % world.weapons.relics.size()
	for id in world.weapons.relics: text+="· "+str(world.weapons.relic_catalog[id].name)+"："+str(world.weapons.relic_catalog[id].description)+"\n"
	text+="\n构筑：冰霜 %d/3 · 爆燃 %d/3 · 雷雨 %d/3\n" % [int(world.weapons.routes.get("ice",0)),int(world.weapons.routes.get("fire",0)),int(world.weapons.routes.get("storm",0))]
	text+=world.weapons.ledger(world)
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
		if count>=5: text+="\n观察：预警后攻击；先处理支援，再处理压位者。"
	text+="\n\n人物与世界：\n"+world.weapons.ledger(world)
	world.ui.document(text)
	world.ui.button("返回行囊",open.bind(world,world.equipment_return))
