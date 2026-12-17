extends RefCounted
const Backpack=preload("res://scripts/systems/backpack_system.gd")
const Keymap=preload("res://scripts/systems/keymap_text.gd")
## 本章并行目标与三种可取舍活动。不自行处理输入/节点/存档。
var escort_hp:=120.0
var escort_max_hp:=120.0
var escort_hit_cooldown:=0.0
var mode := ""
var progress := 0.0
var needed := 30.0
var center := Vector2(640,430)
var phase_clock := 0.0
var hazard_clock := 0.0
var warning: Array[Dictionary] = []
var events: Array[Dictionary] = []
var rescued := false
var contract := false
var event_index := 0
var clock := 0.0
var waiting: Dictionary = {}
var history: Array[String] = []

func reset_run() -> void:
	rescued=false; contract=false; history.clear(); setup(0)

const ACT_MODES := ["", "escort", "ritual", "shelter", "collapse", ""]
const FIELD_ORDERS := {
	"escort": "护送 · 靠近灯车才会前进；留一份回复药可以修车。",
	"ritual": "破印 · 站在祭印内积累进度；离开时进度会回退。",
	"shelter": "逐灯 · 跟随移动灯区，离开光圈会受伤。",
	"collapse": "撤离 · 避开落点，坚持到救援；坍塌期间常规敌群暂停。"
}

static func mode_for_act(act: int) -> String:
	return str(ACT_MODES[clampi(act, 0, ACT_MODES.size() - 1)])

static func scout_order(act: int) -> String:
	return str(FIELD_ORDERS.get(mode_for_act(act), ""))

func setup(act: int) -> void:
	mode = mode_for_act(act)
	escort_hp=escort_max_hp;escort_hit_cooldown=0
	progress=0; phase_clock=0; hazard_clock=3; clock=0; event_index=0
	needed=30 if mode!="ritual" else 18
	center=Vector2(640,430); warning.clear(); events.clear(); waiting.clear()

func blocks_spawn() -> bool: return mode=="collapse" and progress<needed
func complete() -> bool: return mode=="" or progress>=needed
func target_text() -> String:
	var names := {"escort":"护送弥的灯车","ritual":"站入祭印，打断仪式","shelter":"留在移动灯区","collapse":"躲开坍塌，等待救援"}
	return "%s %d/%d" % [names.get(mode,""),int(progress),int(needed)] if mode!="" and not complete() else ""

func tick(dt: float, world: Node) -> void:
	clock+=dt; phase_clock+=dt;escort_hit_cooldown=maxf(0,escort_hit_cooldown-dt)
	if mode=="escort" and not complete():
		for enemy in world.grid.query_circle(center,65):
			if not enemy.dead and enemy.position.distance_to(center)<enemy.radius+30: hurt_escort(world,enemy.contact_damage);break
		if world.player.position.distance_to(center)<130:
			progress+=dt; center.x=640+progress*8
	elif mode=="ritual" and not complete():
		if world.player.position.distance_to(center)<90:
			progress+=dt
		else: progress=maxf(0,progress-dt*.25)
	elif mode=="shelter" and not complete():
		center=Vector2(640+sin(phase_clock*.13)*260,430+cos(phase_clock*.11)*100)
		if world.player.position.distance_to(center)<140: progress+=dt
		elif int(phase_clock*2)!=int((phase_clock-dt)*2): world.combat.hurt_player(world,7)
	elif mode=="collapse" and not complete():
		progress+=dt; hazard_clock-=dt
		if hazard_clock<=0 and warning.size()<8:
			hazard_clock=float(world.campaign_world.rules_for(world.director.difficulty).get("collapse_interval",3))
			warning.append({"p":world.player.position,"left":3.5,"radius":90.0})
			world.audio.play_sfx("warning",-9,.2)
	for i in range(warning.size()-1,-1,-1):
		warning[i].left-=dt
		if warning[i].left<=0:
			var event: Dictionary=warning[i]; warning.remove_at(i)
			world.combat.explode(world,event.p,event.radius,30,false)
			if world.state!="playing": return
	# 活动分散在地图两侧，并且有时限；不会自动送出所有奖励。
	if event_index<3 and clock>=45+event_index*75:
		var kind: String=["rescue","rift","cache"][event_index]
		events.append({"id":kind,"p":Vector2(230 if event_index%2==0 else 1040,340+event_index*70),"left":65.0})
		event_index+=1
		world.ui.toast({"rescue":"弥的同伴被困在西侧。靠近按 J 决定救援。","rift":"东侧裂口涌出契约。靠近按 J 决定是否承担代价。","cache":"西侧发现物资。靠近按 J 选择奖励。"}[kind].replace("J",Keymap.label_for("interact")))
	for i in range(events.size()-1,-1,-1):
		events[i].left-=dt
		if events[i].left<=0: events.remove_at(i)

func interact(world: Node) -> bool:
	if world.state!="playing": return false
	if mode=="escort" and not complete() and world.player.position.distance_to(center)<70 and escort_hp<escort_max_hp:
		if world.inventory.supplies.heal<=0: world.ui.toast("修补灯车需要一份回复药。也可以先清理靠近灯车的敌人。");return true
		world.inventory.supplies.heal-=1;escort_hp=minf(escort_max_hp,escort_hp+45)
		world.audio.play_sfx("pickup",-8,.2);world.ui.toast("一份回复药修补45点灯车耐久。");return true
	for e in events:
		if e.p.distance_to(world.player.position)<90:
			waiting=e.duplicate(); events.erase(e)
			render_choice(world)
			return true
	return false

func render_choice(world: Node) -> void:
	if waiting.is_empty(): return
	world.state="expedition_choice"
	var id:=str(waiting.id)
	var titles := {"rescue":"这盏灯还能带谁回家？","rift":"黑潮愿意借你一口火","cache":"只带走你真正需要的"}
	world.ui.display(titles[id],"时间冻结。接受与放弃都会留下不同后果。")
	var blocked: bool=id=="rift" and world.weapons.relics.size()>=4 and Backpack.entries(world).size()>=8 and not world.weapons.has_relic("black_contract")
	if blocked: world.ui.label("四格遗物已满，无法带走契约；可以选择离开。")
	var accept_button=world.ui.button("接受："+{"rescue":"救援同伴，获得补给，首领召唤减弱","rift":"契约遗物（已持有则8灰币），首领在二阶段降下黑潮","cache":"随机行为遗物；满格则雨誓瓶，已拥有则8灰币"}[id],resolve.bind(world,true))
	accept_button.disabled=blocked
	world.ui.button("离开，留住这一口气",resolve.bind(world,false))

func resolve(world: Node, accept: bool) -> void:
	if world.state!="expedition_choice" or waiting.is_empty(): return
	var id:=str(waiting.id)
	if accept and id=="rift" and world.weapons.relics.size()>=4 and Backpack.entries(world).size()>=8 and not world.weapons.has_relic("black_contract"):
		world.ui.toast("遗物格已满；本次没有扣除资源或施加诅咒，请选择离开。")
		return
	waiting.clear()
	if history.size()<64: history.append(id+("：接受" if accept else "：放弃"))
	if accept:
		match id:
			"rescue":
				rescued=true
				if "弥的返城信" not in world.weapons.cargo: world.cargo.award(world,"弥的返城信")
				world.inventory.stock("heal",1)
			"rift":
				# 奖励先入库，再登记故事物；避免仅剩一格时收据占格吞掉遗物。
				if world.weapons.has_relic("black_contract"): world.inventory.gold+=8
				elif not world.weapons.acquire("black_contract",world):
					world.state="playing";world.ui.panel.hide();world.ui.toast("奖励无法入库，契约未生效。")
					return
				contract=true
				if "黑潮借据" not in world.weapons.cargo: world.cargo.award(world,"黑潮借据")
			"cache":
				world.cargo.unlock_cache(world)
				var candidates: Array=world.data.builds.relics.filter(func(e): return not world.weapons.has_relic(str(e.id)))
				if (world.weapons.relics.size()<4 or Backpack.entries(world).size()<8) and not candidates.is_empty(): world.weapons.acquire(str(candidates[world.rng.randi_range(0,candidates.size()-1)].id),world)
				elif Backpack.entries(world).size()>=8 or not world.items.grant("rain_vial"): world.inventory.gold+=8
	world.state="playing"; world.ui.panel.hide()
	world.ui.toast("弥：你伸出的手，会在以后的路上回来。" if accept else "弥：我记下了这次绕路。不是每一盏灯都能救。")

## 车体受击有独立0.8秒保护；炼狱提高损伤。不会占用玩家恢复预算。
func hurt_escort(world: Node,amount: float) -> bool:
	if mode!="escort" or complete() or escort_hit_cooldown>0 or amount<=0: return false
	escort_hit_cooldown=.8
	var multiplier:=float(world.campaign_world.rules_for(world.director.difficulty).get("escort_damage_multiplier",1))
	escort_hp=maxf(0,escort_hp-amount*multiplier)
	world.effects.text(center-Vector2(0,40),"灯车 -%d"%roundi(amount*multiplier),Color("ef657b"))
	world.audio.play_sfx("hurt",-8,.2)
	if escort_hp<=0: world.director.phase="failed";world.director.mission_failed.emit("灯车被摧毁；清理近身敌人，或靠近灯车用交互键消耗回复药修补。")
	return true
