extends SceneTree
const BombItems = preload("res://scripts/systems/item_system.gd")
## v0.4.0 机制专项：角色资源循环、主动道具、地图主题、出怪组合与压力、
## Boss 阶段、弹丸寿命、受伤减速与“无预警即死”防线、Tab 数值增量。
const Isolate = preload("res://tests/isolate_guard.gd")
const Sheet = preload("res://scripts/ui/character_sheet.gd")
var game
var checks := 0
var failures := 0

func _initialize() -> void:
	if not Isolate.require_sandbox("v040"):
		return
	call_deferred("run")
	var guard := create_timer(240.0)
	guard.timeout.connect(func():
		push_error("FAIL: v040 测试超时")
		print("FAIL: v040 测试超时（脚本错误可能中断了 run()）")
		quit(1))

## 按 30Hz 推进真实模拟，同时自动处理升级/遗物面板；返回是否一直在 playing。
func advance(seconds: float) -> void:
	for i in range(int(seconds * 30.0)):
		if game.state == "upgrade":
			game.choose_upgrade(0)
		if game.state == "relic":
			game.decline_relic()
		if game.state != "playing":
			return
		game.simulate(1.0 / 30.0)

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements.persist = false

	# ---------------- 1. 数据完整性 ----------------
	check(game.data.items.get("items", []).size() >= 4, "道具池至少 4 件（含两件新道具）")
	check(game.data.maps.get("maps", []).size() >= 4, "地图主题至少 4 个（含默认战场）")
	check(game.data.spawns.get("combos", []).size() >= 5, "出怪组合至少 5 套")
	for character in game.data.characters:
		check(str(character.get("kit", "")) in ["heat", "mark", "vow"], "角色 %s 有独立资源循环" % str(character.id))
		check(str(character.get("resource_name", "")) != "", "角色 %s 的资源有中文名" % str(character.id))
	for upgrade in game.data.upgrades:
		if str(upgrade.get("for", "")) != "":
			check(str(upgrade.get("effects", {})) != "{}", "角色专属升级 %s 声明了结构化效果" % str(upgrade.id))

	# ---------------- 2. 三位主角的资源循环：积攒 → 消耗 → 归零 ----------------
	for index in range(game.data.characters.size()):
		game.selected_mode = game.data.mode_index("campaign")
		game.selected_character = index
		game.start_run("story")
		game.resume()
		var character_id: String = str(game.data.characters[index].id)
		check(game.kit.kit == game.data.characters[index].kit, "开局装配 %s 的资源循环" % character_id)
		check(game.kit.value == 0.0 and game.kit_text() != "", "%s 开局资源为 0 且 HUD 有资源行" % character_id)
		game.player.invulnerable = 100
		match game.kit.kit:
			"heat":
				game.combat.hurt_enemy(game, game.spawn_enemy("crawler", false, game.player.position + Vector2(120, 0)), 1.0)
				check(game.kit.value > 0.0, "岚：造成伤害积攒余温")
				var before: float = game.kit.value
				game.kit.tick(9.0, game)
				check(game.kit.value < before, "岚：脱战后余温衰减")
				# 爆炸会立刻通过命中回补资源（设计如此），所以清场后再验证“消耗归零”。
				game.enemies.clear()
				game.kit.value = game.kit.resource_max
				game.player.skill_cd = 0.0
				game.player.dead = false
				game.state = "playing"
				check(game.use_skill(), "岚：技能可以释放")
				check(game.kit.value == 0.0, "岚：技能消耗全部余温")
			"mark":
				var far = game.spawn_enemy("crawler", false, game.player.position + Vector2(400, 0))
				game.combat.hurt_enemy(game, far, 1.0)
				check(game.kit.value > 0.0, "砚：远距命中积攒弩势")
				for i in range(4):
					game.combat.hurt_enemy(game, game.spawn_enemy("crawler", false, game.player.position + Vector2(360, 0)), 1.0)
				check(game.kit.mark_count() >= 1, "砚：每 5 次命中给出标印")
				game.enemies.clear()
				game.kit.value = game.kit.resource_max
				game.player.skill_cd = 0.0
				game.state = "playing"
				check(game.use_skill(), "砚：技能可以释放")
				check(game.kit.value == 0.0, "砚：技能消耗全部弩势")
			"vow":
				game.player.velocity = Vector2.ZERO
				game.kit.tick(float(game.kit.params.get("gain_interval", 2.5)) + 0.1, game)
				check(game.kit.value > 0.0, "朔：原地站稳积攒灯愿")
				game.enemies.clear()
				game.kit.value = game.kit.resource_max
				game.player.skill_cd = 0.0
				game.state = "playing"
				check(game.use_skill(), "朔：技能可以释放")
				check(game.kit.value == 0.0, "朔：技能消耗全部灯愿")
				check(game.player.shield_charges >= 1, "朔：技能至少给一层护盾")
		game.enemies.clear()
		game.quit_flow()

	# ---------------- 3. 主动道具：寒冰剑清弹与冰缓 ----------------
	game.selected_character = 0
	game.start_run("story")
	game.resume()
	game.clear_combat()
	check(game.items.owns("ice_sword") and game.items.ready("ice_sword"), "开局拥有寒冰剑且可用")
	check(game.items.slots.size() == 2, "两个道具槽位")
	for i in range(6):
		game.combat.add_projectile(game.player.position + Vector2(40 + i * 6, 0), Vector2(120, 0), 5.0, false)
	var enemy = game.spawn_enemy("crawler", false, game.player.position + Vector2(70, 0))
	var hp_before: float = enemy.hp
	check(game.items.use_slot(game, 0), "按 Z 使用寒冰剑")
	game.simulate(0.05)
	check(game.combat.projectiles.filter(func(b): return not b.friendly).size() < 6, "旋转斩清除敌方弹丸")
	check(enemy.hp < hp_before, "旋转斩对范围内敌人造成伤害")
	check(enemy.slow_time > 0.0, "旋转斩附加冰缓")
	game.simulate(0.7)
	check(game.combat.projectiles.filter(func(b): return not b.friendly).is_empty(), "旋转期间继续清弹")
	check(not game.items.ready("ice_sword"), "使用后进入冷却")

	# ---------------- 4. 主动道具：延时炸弹的投掷 / 倒计时 / 提前引爆 / 清理 ----------------
	check(game.items.owns("delayed_bomb"), "开局拥有延时炸弹")
	game.spawn_enemy("crawler", false, Vector2(400, 300))
	game.aim_override = Vector2(400, 300)
	check(game.items.use_slot(game, 1), "按 X 投掷延时炸弹")
	check(game.items.pending.size() == 1, "场上出现一枚待爆炸弹")
	var fuse_before: float = float(game.items.pending[0].fuse)
	var initial_bomb: Dictionary = game.items.pending[0]
	check(BombItems.bomb_position(initial_bomb) == initial_bomb.from, "投出首帧的实际爆心是起点")
	game.simulate(0.2)
	check(BombItems.bomb_position(initial_bomb) == initial_bomb.p, "在飞行中的实际爆心与炸弹当前位置相同")
	check(float(game.items.pending[0].fuse) < fuse_before, "引信倒计时在推进")
	check(game.items.status_text().contains("引信"), "HUD 显示引信剩余时间")
	var enemies_before: int = game.enemies.size()
	check(not game.items.ready("delayed_bomb"), "引爆不等于新投放已冷却完毕")
	var toss_cooldown: float = game.items.cooldown_left("delayed_bomb")
	check(game.items.use_slot(game, 1), "冷却中再次按同槽可引爆")
	check(game.items.cooldown_left("delayed_bomb") == toss_cooldown, "手动引爆不更改投掷剩余冷却")
	check(game.items.pending.is_empty(), "提前引爆后场上不再有炸弹")
	check(not game.items.use_slot(game, 1) and game.items.pending.is_empty(), "第三次按键不会重复投放")
	game.simulate(0.05)
	check(game.enemies.size() <= enemies_before, "爆炸结算正常（敌人受到伤害或被清掉）")
	# 自然到时路径 + 换幕清理
	game.items.cooldowns["delayed_bomb"] = 0.0
	game.items.use_slot(game, 1)
	game.simulate(3.0)
	check(game.items.pending.is_empty(), "引信走完后炸弹自然爆炸并回收")
	game.items.cooldowns["delayed_bomb"] = 0.0
	game.items.use_slot(game, 1)
	game.clear_combat()
	check(game.items.pending.is_empty() and game.items.actives.is_empty(), "换幕清理投掷物与持续效果")
	check(game.items.count_owned() >= 2, "已拥有道具在清理后保留")

	# ---------------- 4b. 场上道具上限（BAL-015：常量声明了却零引用） ----------------
	# 事故：`MAX_PENDING := 8` 写在 item_system.gd 里但**从未被引用**，
	# 于是 pending/actives 事实上无上限。声明了却没生效的护栏，
	# 和没有护栏一样——但它会让人以为已经有护栏。
	game.clear_combat()
	game.items.clear()
	var cap: int = game.items.MAX_ACTIVE_ITEMS
	var blocked_before: int = game.items.cap_blocked
	# 用持续效果（寒冰剑）堆：它不走"同键提前引爆"那条分支，能稳定累积。
	var reached := 0
	for i in range(cap + 3):
		game.items.cooldowns["ice_sword"] = 0.0
		if game.items.use(game, "ice_sword"):
			reached += 1
	check(reached == cap, "连续使用只成功 %d 次（上限 %d）" % [reached, cap])
	check(game.items.pending_count() == cap,
		"场上道具数停在上限（实际 %d / 上限 %d）" % [game.items.pending_count(), cap])
	check(game.items.cap_blocked - blocked_before == 3,
		"超出上限的 3 次都被记下来，不是静默丢弃（实际记 %d 次）"
		% (game.items.cap_blocked - blocked_before))
	# 被拒的那次**不能扣冷却**，否则玩家为一次没有发生的效果付出代价。
	game.items.cooldowns["ice_sword"] = 0.0
	game.items.use(game, "ice_sword")
	check(game.items.cooldown_left("ice_sword") <= 0.0,
		"被上限拒绝时不写冷却（实际 %.1f 秒）" % game.items.cooldown_left("ice_sword"))

	# 满员时"提前引爆"仍须允许：它是**减少**占用，不是增加——
	# 护栏放在引爆分支**之后**就是为了这个。
	game.items.clear()
	game.items.cooldowns["delayed_bomb"] = 0.0
	game.items.use(game, "delayed_bomb")
	check(game.items.pending.size() == 1, "先投一枚炸弹（实际 %d）" % game.items.pending.size())
	for i in range(cap - 1):
		game.items.cooldowns["ice_sword"] = 0.0
		game.items.use(game, "ice_sword")
	check(game.items.pending_count() == cap, "刚好占满（实际 %d）" % game.items.pending_count())
	check(not game.items.ready("delayed_bomb") and game.items.use(game, "delayed_bomb"), "满员且冷却中仍能提前引爆")
	check(game.items.pending.is_empty(), "引爆确实生效")
	game.items.clear()
	check(game.items.pending_count() == 0, "清理后腾空")

	# ---------------- 4c. 键位文本不写死（BAL-018 的 slot_keys） ----------------
	# 事故：`data/items.json` 声明了 `slot_keys: ["item_1","item_2"]`，
	# 但这个字段**从未被读取**，而三处（item_system.status_text、character_sheet、
	# 拾取提示）各自把 "Z"/"X" 写死。玩家一旦改键，三处同时说谎。
	# 项目自己早立了规则：键位文本只能运行时从 InputMap 读（见 keymap_text.gd）。
	check(game.items.slot_actions == ["item_1", "item_2"],
		"槽位动作名来自数据（实际 %s）" % str(game.items.slot_actions))
	var keymap := load("res://scripts/systems/keymap_text.gd")
	var label_z: String = keymap.label_for("item_1")
	check(label_z != "", "item_1 在 InputMap 里有绑键（实际 '%s'）" % label_z)
	check(game.items.status_text().contains(label_z),
		"HUD 里的槽位键位文本来自 InputMap（期望含 '%s'，实际 '%s'）"
		% [label_z, game.items.status_text()])
	# **决定性的一条**：改键，看文本跟不跟。
	# 上面那条断言在"硬编码的值恰好等于真实键名"时**会假过**——
	# 只有真的改一次键，才能把"读 InputMap"和"写死"区分开。
	var saved: Array = InputMap.action_get_events("item_1")
	InputMap.action_erase_events("item_1")
	var rebound := InputEventKey.new()
	rebound.physical_keycode = KEY_K
	InputMap.action_add_event("item_1", rebound)
	var label_k: String = keymap.label_for("item_1")
	check(label_k != label_z, "改键后 Keymap 给出不同的文本（'%s' → '%s'）" % [label_z, label_k])
	check(game.items.status_text().contains(label_k),
		"改键后 HUD 跟着变（期望含 '%s'，实际 '%s'）" % [label_k, game.items.status_text()])
	check(not game.items.status_text().contains(label_z),
		"改键后 HUD 不再显示旧键（旧 '%s' 仍出现说明是写死的）" % label_z)
	# 还原 InputMap，免得影响后面的用例。
	InputMap.action_erase_events("item_1")
	for event in saved:
		InputMap.action_add_event("item_1", event)
	check(keymap.label_for("item_1") == label_z, "InputMap 已还原")

	# ---------------- 5. 弹丸寿命：到期消失，不靠飞出屏幕 ----------------
	game.combat.projectiles.clear()
	game.combat.add_projectile(Vector2(640, 400), Vector2.ZERO, 1.0, true)
	var life: float = float(game.combat.projectiles[0].life)
	check(life > 0.0 and life <= 4.0, "弹丸带有明确的有限寿命：" + str(life))
	game.combat.tick(life + 0.1, game)
	check(game.combat.projectiles.is_empty(), "寿命到期后弹丸被回收")
	game.combat.add_projectile(Vector2(640, 400), Vector2.ZERO, 1.0, false, 0, false, {"life": 0.5})
	game.combat.tick(0.6, game)
	check(game.combat.projectiles.is_empty(), "样式可以覆盖寿命（道具/弹型各自决定）")

	# ---------------- 6. 地图主题：三种机制各自可读、可躲、可恢复 ----------------
	game.selected_mode = game.data.mode_index("campaign")
	game.start_run("normal")
	game.resume()
	game.setup_map_theme({"map": "frostfield"})
	check(game.map_theme.mechanic == "ice" and game.map_theme.uses_inertia(), "霜原：玩家移动改为惯性")
	game.player.position = Vector2(640, 400)
	for i in range(30):
		game.apply_map_to_player()
		game.player.tick(1.0 / 30.0, game.ARENA, Vector2.RIGHT)
	var gliding: Vector2 = game.player.position
	for i in range(30):
		game.apply_map_to_player()
		game.player.tick(1.0 / 30.0, game.ARENA, Vector2.ZERO)
	check(game.player.position.x > gliding.x + 5.0, "霜原：松手后仍会滑行一段")
	check(game.map_theme.status_text().contains("霜原"), "霜原有中文状态行")
	game.setup_map_theme({"map": "mire"})
	check(game.map_theme.mechanic == "mire", "切到灰潮浅沼")
	game.player.invulnerable = 100
	for i in range(20):
		advance(0.5)
		if game.map_theme.phase == "warn" and not game.map_theme.zones.is_empty():
			break
	check(game.map_theme.phase in ["warn", "active"] and not game.map_theme.zones.is_empty(), "灰潮会先给预警圈再涨潮")
	var zone: Dictionary = game.map_theme.zones[0]
	check(game.map_theme.speed_multiplier(zone.p) < 1.0, "灰潮圈内玩家移动被减速")
	check(game.map_theme.speed_multiplier(Vector2(90, 160)) == 1.0, "圈外速度不受影响")
	game.setup_map_theme({"map": "wind"})
	check(game.map_theme.mechanic == "wind", "切到钟楼风道")
	for i in range(30):
		advance(0.5)
		if game.map_theme.push_vector() != Vector2.ZERO:
			break
	check(game.map_theme.push_vector() != Vector2.ZERO, "风道在预警之后开始推人")
	game.setup_map_theme({})
	check(not game.map_theme.active(), "换幕恢复默认战场手感")
	game.player.inertia = false
	game.map_theme.clear()

	# ---------------- 7. 出怪组合与压力：组合生效、上限不变、精英协同 ----------------
	game.rng.seed = 4242
	game.director.run_mode = "campaign"
	game.director.index = 6
	var kinds: Dictionary = {}
	for i in range(60):
		var kind: String = game.spawner.choose_kind(game)
		if kind != "":
			kinds[kind] = true
	check(kinds.size() >= 2, "后期抽到多种敌人（组合池生效）")
	check(game.spawner.combos_available(game).size() >= 4, "后期解锁多套组合：" + str(game.spawner.combos_available(game).size()))
	check(game.pressure_index() >= 3, "后期压力指数随幕数上升：" + str(game.pressure_index()))
	game.clear_combat()
	var elite = game.spawn_enemy("runner", true, Vector2(400, 400))
	var follower = game.spawn_enemy("crawler", false, Vector2(450, 400))
	game.spawner.apply_elite_aura(game)
	check(follower.aura_speed > 1.0 and is_equal_approx(elite.aura_speed, 1.0), "精英给附近敌人协同增益，自己不加成")
	var far_enemy = game.spawn_enemy("crawler", false, Vector2(1100, 650))
	game.spawner.apply_elite_aura(game)
	check(is_equal_approx(far_enemy.aura_speed, 1.0), "协同增益有明确半径")
	# 容器上限与安全出生
	game.clear_combat()
	game.rng.seed = 77
	for i in range(80):
		game.spawn_enemy("crawler", false)
	check(game.enemies.size() <= 64, "敌人容器上限保持 64")
	for i in range(20):
		check(game.spawner.position_for(game, 16).distance_to(game.player.position) >= 230, "安全出生距离保持")

	# ---------------- 8. Boss 阶段：两段以上、有停顿、无即时伤害 ----------------
	game.clear_combat()
	var boss = game.spawn_enemy("boss", false, Vector2(900, 500))
	boss.attack_timer = 0
	boss.tick(0.01, game)
	check(boss.stage == 1, "满血守卫从第一阶段开始")
	boss.tick(0.6, game)
	check(game.combat.projectiles.is_empty(), "第一阶段起手先预警，不即时结算")
	boss.hp = boss.max_hp * 0.6
	boss.tick(0.01, game)
	check(boss.stage == 2, "血量阈值切换到第二阶段")
	check(boss.phase == "approach" and game.combat.projectiles.is_empty(), "阶段切换给停顿且不造成伤害")
	boss.hp = boss.max_hp * 0.3
	boss.tick(0.01, game)
	check(boss.stage == 3, "低血量进入第三阶段")
	check(boss.windup > 0.0 or boss.phase == "approach", "第三阶段仍然先预警后出手")
	# 计时：预计击杀时长（TTK）用可测的算法算，而不是感觉
	var dps: float = game.player.damage * game.player.shots / game.player.interval
	var ttk: float = boss.max_hp / maxf(1.0, dps)
	check(ttk >= 6.0, "以开局 DPS 计算 Boss 预计击杀时长 ≥ 6 秒（当前 %.1f 秒）" % ttk)
	check(boss.max_hp >= 240.0, "守卫基础耐久足够（当前 %.0f）" % boss.max_hp)

	# ---------------- 9. 受伤减速与逃生窗口 ----------------
	game.clear_combat()
	game.player.hp = game.player.max_hp
	game.player.invulnerable = 0.0
	game.player.slow_time = 0.0
	game.combat.hurt_player(game, 5.0)
	check(game.player.slow_time > 0.0, "受伤后进入短时减速")
	check(game.player.invulnerable >= 0.8, "无敌帧至少 0.8 秒")
	# 逃生窗口：减速状态下的移动距离必须大于最大预警半径（否则就是无预警即死）
	var slowed_speed: float = game.player.speed * game.player.slow_factor
	var slow_window: float = game.player.slow_duration
	var escape_distance: float = slowed_speed * slow_window
	check(escape_distance > 130.0, "减速期间的位移足以走出最大预警圈：" + str(roundi(escape_distance)))
	game.player.invulnerable = 0.0
	game.player.slow_time = 0.0
	var hp_before2: float = game.player.hp
	game.combat.hurt_player(game, 5.0)
	game.player.invulnerable = 0.0
	game.combat.hurt_player(game, 5.0)
	check(game.player.hp < hp_before2, "连续受伤会被正常结算（减速不吞伤害）")

	# ---------------- 10. Tab 数值与升级增量 ----------------
	var sheet: String = Sheet.sheet_text(game)
	check(sheet.contains("余温") or sheet.contains("弩势") or sheet.contains("灯愿"), "Tab 面板包含角色资源")
	check(sheet.contains("道具") and sheet.contains("遗物") and sheet.contains("地图") and sheet.contains("本局统计"), "Tab 面板覆盖道具/遗物/地图/统计")
	check(sheet.contains("每秒理论伤害"), "Tab 面板给出可计算的 DPS 假设")
	var offers: Array = game.upgrades.roll(game.data.upgrades, game.player, game.rng, "lan")
	check(offers.size() > 0, "升级候选非空")
	var preview: String = Sheet.upgrade_preview(game, offers[0])
	for offer in game.data.upgrades:
		check(Sheet.upgrade_preview(game,offer).contains("→"),"每类升级都有当前/之后："+str(offer.id))
	check(preview.contains("→"), "升级候选显示“当前 → 之后”的增量：" + preview.substr(0, 40))
	var damage_before: float = game.player.damage
	var damage_upgrade := {"id": "damage", "effects": {"damage": 6}}
	check(Sheet.upgrade_preview(game, damage_upgrade).contains(str(roundi(damage_before + 6.0))), "增量数值与实际一致")
	# 角色专属升级只对对应角色出现
	var lan_offers: Array = game.upgrades.roll(game.data.upgrades, game.player, game.rng, "lan")
	var yin_offers: Array = game.upgrades.roll(game.data.upgrades, game.player, game.rng, "yin")
	check(lan_offers.all(func(item): return str(item.get("for", "")) in ["", "lan"]), "岚的候选里没有别的角色的专属升级")
	check(yin_offers.all(func(item): return str(item.get("for", "")) in ["", "yin"]), "砚的候选同理")

	# ---------------- 11. 成就：新事件真实触发 ----------------
	var AchievementsScript = load("res://scripts/systems/achievement_system.gd")
	var local = AchievementsScript.new(game.data.achievements, "user://test-v040-achievements.cfg")
	local.persist = false
	local.record("item_used", {"item_id": "ice_sword", "cleared": 6})
	check(local.is_unlocked("item_ice_sweep"), "寒冰剑清弹成就由真实事件解锁")
	local.record("item_used", {"item_id": "delayed_bomb", "early": true})
	check(local.is_unlocked("item_bomb_early"), "提前引爆成就由真实事件解锁")
	local.record("boss_stage", {"stage": 3})
	check(local.is_unlocked("boss_third_stage"), "第三阶段成就由真实事件解锁")
	local.record("kit_spent", {"kit": "heat", "spent": 100})
	check(local.is_unlocked("kit_heat_spent"), "余温烧尽成就由真实事件解锁")
	for map_id in ["frostfield", "mire", "wind"]:
		local.record("chapter_cleared", {"map_id": map_id})
	check(local.is_unlocked("map_three_themes"), "三地守夜成就按不同地图计数")
	local.record("item_used", {"item_id": "ice_sword", "cleared": 1})
	check(local.count("item_ice_sweep") == 1, "未达阈值不会误解锁（重复上报也不涨）")

	# ---------------- 12. 暂停 / 剧情冻结与清理 ----------------
	game.clear_combat()
	game.player.invulnerable = 100
	game.items.cooldowns["delayed_bomb"] = 0.0
	game.items.use_slot(game, 1)
	game.open_pause_menu()
	var pending_before: int = game.items.pending.size()
	var kit_before: float = game.kit.value
	game.simulate(2.0)
	game._physics_process(1.0 / 60.0)
	check(game.items.pending.size() == pending_before and game.kit.value == kit_before, "暂停时道具与资源都不推进")
	game.resume()
	check(game.get_tree().paused == false, "调试/暂停没有把整棵树留在暂停状态")

	print(("PASS" if failures == 0 else "FAIL") + ": %d v040 checks" % checks)
	print("V040-CLEAN: checks=%d failures=%d" % [checks, failures])
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)
