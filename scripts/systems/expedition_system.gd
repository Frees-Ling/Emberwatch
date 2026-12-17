extends RefCounted
const CacheSupplyPlan = preload("res://scripts/systems/cache_supply_plan.gd")
const FirstWatch = preload("res://scripts/systems/first_watch.gd")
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

const ESCORT_RANGE := 130.0
const RITUAL_RANGE := 90.0
const SHELTER_RANGE := 140.0
const REPAIR_RANGE := 70.0
const EVENT_RANGE := 90.0
const EVENT_NAMES := {"rescue": "待救同伴", "rift": "黑潮契约", "cache": "遗落物资"}

static func event_title(id: String) -> String:
	return str(EVENT_NAMES.get(id, "野外活动"))

func _nearest_event(player_pos: Vector2) -> Dictionary:
	var closest: Dictionary = {}
	var best := INF
	for event in events:
		var distance := player_pos.distance_squared_to(event.p)
		if distance < best:
			best = distance
			closest = event
	return closest

func status_for(player_pos: Vector2, heal_count: int) -> Dictionary:
	var title := ""
	var detail := ""
	var ratio := -1.0
	var event_text := ""
	var distance := player_pos.distance_squared_to(center)
	var binding := Keymap.label_for("interact")
	if mode != "":
		ratio = clampf(progress / maxf(needed, 0.001), 0.0, 1.0)
		if not complete():
			title = target_text() + " 秒"
			match mode:
				"escort":
					detail = "灯车耐久 %d/%d · %s" % [ceili(escort_hp), ceili(escort_max_hp), "正在前进" if distance < ESCORT_RANGE * ESCORT_RANGE else "靠近灯车才会前进"]
					if escort_hp < escort_max_hp and distance < REPAIR_RANGE * REPAIR_RANGE:
						if heal_count <= 0: detail += " · 缺回复药"
						elif binding != "": detail += " · %s 修补（耗一份回复药）" % binding
				"ritual":
					detail = "正在破印" if distance < RITUAL_RANGE * RITUAL_RANGE else ("进圈开始破印" if progress <= 0.0 else "离开祭印，进度回退")
				"shelter":
					detail = "正在追随灯光" if distance < SHELTER_RANGE * SHELTER_RANGE else "灯区外有伤害，回到光圈"
				"collapse":
					detail = "留意下一次坍塌落点，常规敌群暂停"
		else:
			title = "本幕行动已完成"
			detail = "继续处理本幕目标" if warning.is_empty() else "注意尚未落下的坍塌"
	var event := _nearest_event(player_pos)
	if not event.is_empty():
		event_text = "%s · 剩 %d 秒" % [event_title(str(event.id)), ceili(event.left)]
		if player_pos.distance_squared_to(event.p) < EVENT_RANGE * EVENT_RANGE:
			var repair_first := mode == "escort" and not complete() and escort_hp < escort_max_hp and distance < REPAIR_RANGE * REPAIR_RANGE
			if repair_first:
				event_text += " · 离开灯车旁再互动"
			elif binding != "":
				event_text += " · %s 查看" % binding
	return {"title": title, "detail": detail, "progress": ratio, "event": event_text}

func tick(dt: float, world: Node) -> void:
	clock+=dt; phase_clock+=dt;escort_hit_cooldown=maxf(0,escort_hit_cooldown-dt)
	if mode=="escort" and not complete():
		for enemy in world.grid.query_circle(center,65):
			if not enemy.dead and enemy.position.distance_to(center)<enemy.radius+30: hurt_escort(world,enemy.contact_damage);break
		if world.player.position.distance_to(center) < ESCORT_RANGE:
			progress+=dt; center.x=640+progress*8
	elif mode=="ritual" and not complete():
		if world.player.position.distance_to(center) < RITUAL_RANGE:
			progress+=dt
		else: progress=maxf(0,progress-dt*.25)
	elif mode=="shelter" and not complete():
		center=Vector2(640+sin(phase_clock*.13)*260,430+cos(phase_clock*.11)*100)
		if world.player.position.distance_to(center) < SHELTER_RANGE: progress+=dt
		elif int(phase_clock*2)!=int((phase_clock-dt)*2): world.combat.hurt_player(world, 7, "灯区外灼伤")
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
			world.combat.explode(world, event.p, event.radius, 30, false, "坍塌冲击")
			if world.state!="playing": return
	# 活动有时限，不会自动送出奖励。精品首章只在明确选中的幕发一次。
	if world.first_watch_active():
		if event_index == 0:
			var optional := FirstWatch.optional_event(world.director.act_index)
			if not optional.is_empty() and clock >= float(optional.at):
				spawn_optional_event(world, str(optional.id), optional.position)
	elif event_index < 3 and clock >= 45 + event_index * 75:
		var kind: String = ["rescue", "rift", "cache"][event_index]
		var spawn_pos := Vector2(230 if event_index % 2 == 0 else 1040, 340 + event_index * 70)
		spawn_optional_event(world, kind, spawn_pos)
	for i in range(events.size()-1,-1,-1):
		events[i].left-=dt
		if events[i].left<=0: events.remove_at(i)

func spawn_optional_event(world: Node, kind: String, spawn_pos: Vector2) -> void:
	events.append({"id":kind, "p":spawn_pos, "left":65.0})
	event_index += 1
	# 既有边境通报广播大致方向；场景标记仍服从视野。
	var direction := "西侧" if spawn_pos.x < 640.0 else "东侧"
	var binding := Keymap.label_for("interact")
	var notice := "%s：%s。" % [direction, event_title(kind)]
	world.ui.toast(notice if binding.is_empty() else notice + "靠近后按 %s 查看。" % binding)

func interact(world: Node) -> bool:
	if world.state!="playing": return false
	if mode=="escort" and not complete() and world.player.position.distance_to(center) < REPAIR_RANGE and escort_hp<escort_max_hp:
		if world.inventory.supplies.heal<=0: world.ui.toast("修补灯车需要一份回复药。也可以先清理靠近灯车的敌人。");return true
		world.inventory.supplies.heal-=1;escort_hp=minf(escort_max_hp,escort_hp+45)
		world.audio.play_sfx("pickup",-8,.2);world.ui.toast("一份回复药修补45点灯车耐久。");return true
	var event := _nearest_event(world.player.position)
	if not event.is_empty() and world.player.position.distance_to(event.p) < EVENT_RANGE:
		waiting = event.duplicate()
		events.erase(event)
		render_choice(world)
		return true
	return false

func render_choice(world: Node) -> void:
	if waiting.is_empty(): return
	world.state="expedition_choice"
	var id:=str(waiting.id)
	var titles := {"rescue":"这盏灯还能带谁回家？","rift":"黑潮愿意借你一口火","cache":"只带走你真正需要的"}
	world.ui.display(titles[id], "时间冻结。这批物资只能处理一次：翻找、拆成补给，或不拿物资离开。" if id == "cache" else "时间冻结。接受与放弃都会留下不同后果。")
	var blocked: bool=id=="rift" and world.weapons.relics.size()>=4 and Backpack.entries(world).size()>=8 and not world.weapons.has_relic("black_contract")
	if blocked: world.ui.label("四格遗物已满，无法带走契约；可以选择离开。")
	if id == "cache":
		world.ui.label("只能选择一种：翻找遗物，或把物资拆成确定的补给。")
		world.ui.button("翻找遗物 · 优先取得一件尚未拥有的行为遗物\n持有灯库钥匙会用掉一把开启夹层；没有可入库的遗物时，改取雨誓瓶或灰币。", resolve_from_page.bind(world, waiting, true))
		world.ui.button("拆成补给 · 不消耗灯库钥匙\n" + CacheSupplyPlan.describe(world), resolve_from_page.bind(world, waiting, true, true))
	else:
		var accept_button = world.ui.button("接受：" + {"rescue":"救援同伴，获得补给，首领召唤减弱","rift":"契约遗物（已持有则8灰币），首领在二阶段降下黑潮"}[id], resolve_from_page.bind(world, waiting, true))
		accept_button.disabled = blocked
	world.ui.button("离开，留住这一口气", resolve_from_page.bind(world, waiting, false), true)

func resolve_from_page(world: Node, expected: Dictionary, accept: bool, cache_supply: bool = false) -> void:
	if not is_same(expected, waiting): return
	resolve(world, accept, cache_supply)

func resolve(world: Node, accept: bool, cache_supply: bool = false) -> void:
	if world.state != "expedition_choice" or waiting.is_empty(): return
	var id := str(waiting.id)
	if cache_supply and (not accept or id != "cache"): return
	if accept and id=="rift" and world.weapons.relics.size()>=4 and Backpack.entries(world).size()>=8 and not world.weapons.has_relic("black_contract"):
		world.ui.toast("遗物格已满；本次没有扣除资源或施加诅咒，请选择离开。")
		return
	waiting.clear()
	if history.size() < 64: history.append(id + ("：拆补给" if cache_supply else ("：接受" if accept else "：放弃")))
	var supply_result := ""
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
				if cache_supply:
					supply_result = CacheSupplyPlan.describe(world)
					world.inventory.stock("heal", 1)
					world.inventory.stock("barrier", 1)
				else:
					world.cargo.unlock_cache(world)
					var candidates: Array=world.data.builds.relics.filter(func(e): return not world.weapons.has_relic(str(e.id)))
					if (world.weapons.relics.size()<4 or Backpack.entries(world).size()<8) and not candidates.is_empty(): world.weapons.acquire(str(candidates[world.rng.randi_range(0,candidates.size()-1)].id),world)
					elif Backpack.entries(world).size()>=8 or not world.items.grant("rain_vial"): world.inventory.gold+=8
	world.state = "playing"
	world.ui.panel.hide()
	if cache_supply:
		world.ui.toast("物资已拆解：" + supply_result)
	elif id == "cache" and not accept:
		world.ui.toast("没有取走物资。")
	else:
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
