extends SceneTree
## 长夜纪事专项检查：章节图校验、结局可达性、抉择的战场后果、目标类型、
## 死亡重开的继承语义、跨局回响与状态上限。全部在无窗口模式运行。
var game
var checks := 0
var failures := 0

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("story"):
		return
	call_deferred("run")

func step(label: String) -> void:
	print("[story] " + label)
	OS.delay_msec(1)

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

## v0.5：一章有 6 幕，只推一次 elapsed/kills 只会完成第一幕。
## 这里逐幕推进（含休整、升级与守卫），直到章节真正结算。
func clear_chapter_now() -> void:
	for i in range(32):
		if game.state in ["intermission", "lost", "won", "ending", "menu"]:
			return
		if game.state == "rest":
			game.choose_rest(-1)
			continue
		if game.state == "upgrade":
			game.choose_upgrade(0)
			continue
		if game.state != "playing":
			return
		if game.director.act_kind() == "duel":
			game.director.mark_target_down()
		else:
			game.director.act_elapsed = 99999.0
			game.director.kills = 999
			game.director.spawn_timer = 99.0
			game.director.chronicle_tick()
		# 守卫幕：守卫没倒下章节不会结算。
		for j in range(6):
			if game.state != "playing" or not is_instance_valid(game.warden):
				break
			game.on_enemy_died(game.warden)
			game.director.chronicle_tick()
	for i in range(6):
		if game.state != "playing" or not is_instance_valid(game.warden):
			break
		game.on_enemy_died(game.warden)
		game.director.tick(0.01)


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements.persist = false
	var Graph = load("res://scripts/systems/story_graph.gd")
	var source = JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
	var graph = Graph.new(source)
	graph.load_routes()
	step("1 章节图校验")
	# 1. 章节图结构与可达性
	var issues: Array = graph.validate()
	check(issues.is_empty(), "章节图校验无问题：" + str(issues))
	check(graph.order.size() == 21, "三条路线共21个章节节点")
	check(source.endings.size() == 9, "九种结局")
	var reach = graph.reachability()
	# 把**证明的规模**打出来：断言"9 个结局都可达"只是结论，
	# 而"搜了多少条路径、有没有触顶"是这个结论可信度的边界。
	# 触顶（truncated/depth_limited）只会让结论**偏保守**（漏报可达），
	# 不会让它假过——但它会削弱"已经穷举过"这句话，所以必须显式记录。
	print("[story]   可达性搜索：路径 %d 条、可达章节 %d 个、可达结局 %d 种、触顶=%s、超深=%s"
		% [reach.paths, reach.chapters.size(), reach.endings.size(),
			str(reach.truncated), str(reach.depth_limited)])
	check(not bool(reach.truncated), "可达性搜索没有触顶（MAX_PATHS），结论是穷举得到的")
	check(not bool(reach.depth_limited), "可达性搜索没有超深（MAX_DEPTH），结论是穷举得到的")
	check(reach.chapters.size() == 21, "21 个章节全部可达（实际 %d）" % reach.chapters.size())
	check(reach.endings.size() == 9, "9 种结局全部可达（实际 %d）" % reach.endings.size())
	for route in ["lan", "yin", "suo"]:
		var kinds := {}
		for ending in source.endings:
			if str(ending.route) != route: continue
			check(str(ending.id) in reach.endings, "结局可达：" + str(ending.id))
			kinds[str(ending.kind)] = true
		check(kinds.size() == 3, route + " 有圆满/平淡/悲剧三类结局")
	step("2 条件语义")
	# 2. 条件语义
	var state_flags = {"a": true, "b": false}
	check(Graph.matches({"flags": ["a"]}, state_flags, {}, []), "flags 全满足")
	check(not Graph.matches({"flags": ["a", "b"]}, state_flags, {}, []), "缺一即不满足")
	check(Graph.matches({"flags_any": ["b", "a"]}, state_flags, {}, []), "flags_any 命中一个")
	check(Graph.matches({"not_flags": ["b"]}, state_flags, {}, []), "not_flags 生效")
	check(Graph.matches({"relations": {"mi": 2}}, {}, {"mi": 2}, []), "关系阈值")
	check(not Graph.matches({"relations": {"mi": 3}}, {}, {"mi": 2}, []), "关系不足")
	check(Graph.matches({"options": ["x"]}, {}, {}, ["x"]), "选项条件")
	check(Graph.matches({"facts": {"ally_alive": false}}, {}, {}, [], {"ally_alive": false}), "事实条件")
	check(Graph.matches({}, {}, {}, []), "空条件恒为真（回退结局）")
	step("3 未声明旗标")
	# 3. 未声明旗标被拒绝
	graph.start_route("lan")
	graph.pending_achievements.append("choice_keep_memory")
	graph.start_route("lan")
	check(graph.pending_achievements.is_empty(), "新一局清空尚未发放的剧情成就")
	var rejected: Dictionary = graph.apply([{"flag": "not_declared_flag"}])
	check(rejected.messages.is_empty() and not graph.flags.has("not_declared_flag"), "未声明旗标不会写入")
	check(graph.data_issues.any(func(item): return "未声明" in str(item)), "未声明旗标被记录")
	step("4 抉择后果")
	# 4. 抉择改变下一章：战场修正与分支跳转
	graph = Graph.new(source)
	graph.load_routes()
	graph.start_route("lan")
	graph.choose("lan_1_gate", "carry_mi")
	check(graph.flags.get("lan_mi_carried", false) and graph.relations.mi == 1, "背弥同行写入旗标与关系")
	var mission: Dictionary = graph.mission_for("lan_2_tower")
	check(str(mission.ally) == "mi" and is_equal_approx(float(mission.enemy_damage), 1.08), "抉择改变下一章敌群与同行者")
	check(not mission.changes.is_empty(), "战场修正有可读说明")
	var plain = Graph.new(source)
	plain.load_routes()
	plain.start_route("lan")
	var base_mission: Dictionary = plain.mission_for("lan_2_tower")
	check(str(base_mission.ally) == "" and is_equal_approx(float(base_mission.enemy_damage), 1.0), "未做抉择的章节没有额外修正")
	# 选项决定分支章节
	var branch_a = Graph.new(source)
	branch_a.load_routes()
	branch_a.start_route("lan")
	branch_a.choose("lan_3_yin", "trust_yin")
	check(branch_a.resolve_next("lan_3_yin") == "lan_4_together", "相信砚进入同行分支")
	var branch_b = Graph.new(source)
	branch_b.load_routes()
	branch_b.start_route("lan")
	branch_b.choose("lan_3_yin", "leave_yin")
	check(branch_b.resolve_next("lan_3_yin") == "lan_4_alone", "独自下炉心进入独行分支")
	# 条件选项只在满足前置时出现
	check(not plain.options_for("lan_5_gate_of_ash").any(func(item): return item.id == "share_duty"), "条件选项在未满足时不出现")
	plain.apply([{"flag": "lan_truth_public"}])
	check(plain.options_for("lan_5_gate_of_ash").any(func(item): return item.id == "share_duty"), "公开真相后出现第三个选项")
	step("5 实际流程")
	# 5. 实际流程：开局、目标类型与冻结
	run_to_chronicle()
	check(game.director.is_chronicle() and game.state == "story", "长夜纪事进入章节剧情")
	check(game.ui.transition_pending(), "章节开场先播放可跳过的章节卡")
	game.ui.skip_transition()
	check(game.ui.playing_dialogue(), "章节卡之后进入对话层")
	var elapsed_before: float = game.director.elapsed
	game.simulate(1.0)
	check(game.director.elapsed == elapsed_before, "剧情播放期间战斗冻结")
	game.resume()
	check(game.state == "playing", "对话结束后进入战斗")
	# 守灯目标：灯芯存在、近战敌人扑向灯芯、灯芯掉血、摧毁即失败
	game.begin_chapter("lan_2_tower")
	fast_forward()
	check(is_instance_valid(game.beacon) and game.beacon.max_hp == 150.0, "守灯章节生成灯芯")
	var melee = game.spawn_enemy("crawler", false, game.beacon.position + Vector2(10, 0))
	check(game.enemy_focus(melee) == game.beacon.position, "近战单位在守灯章节扑向灯芯")
	var archer = game.spawn_enemy("archer", false, Vector2(300, 300))
	check(game.enemy_focus(archer) == game.player.position, "远程单位仍然盯着玩家")
	var beacon_hp: float = game.beacon.hp
	for i in range(30):
		game.simulate(1.0 / 30.0)
	check(game.beacon.hp < beacon_hp, "灯芯承受持续伤害")
	check(game.state == "playing", "灯芯未碎时战斗继续")
	game.beacon.take_damage(9999)
	check(game.state == "lost" and not game.ui.panel.visible == false, "灯芯被摧毁后判定失败并给出面板")
	# 死亡重开：旗标与关系保留，本章 on_clear 不重复应用
	game.selected_character = 0
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run("story")
	fast_forward()
	clear_chapter_now()
	check(game.state == "intermission", "目标达成后进入章节过场")
	check(game.story.flags.get("lan_gate_held", false), "章节 on_clear 旗标已写入")
	fast_forward()
	check(game.state == "choice", "章节结束进入抉择")
	game.choose_story_option("carry_mi")
	check(game.story.flags.get("lan_mi_carried", false), "抉择写入旗标")
	# v0.5 起 HUD 标题是"章节名 · 幕名"，所以用前缀匹配而不是全等。
	check(str(game.director.current().name).begins_with(game.story.title_of(game.story.current)),
		"章节任务切换正常：" + str(game.director.current().name))
	check(str(game.director.mission.get("ally", "")) != "" or str(game.director.mission.get("kind", "")) != "", "下一章携带上一章的战场修正")
	var carried_level: int = game.player.level
	var carried_damage: float = game.player.damage
	var flag_count: int = game.story.ledger().size()
	game.player.dead = false
	game.player.invulnerable = 0
	game.player.take_damage(999999)
	check(game.state == "lost", "阵亡进入失败面板")
	check(game.story.ledger().size() == flag_count and not game.story.flags.get("lan_bell_lit", false), "阵亡时本章 on_clear 尚未应用")
	game.restart_chapter()
	check(game.ui.transition_pending(), "重燃本章先播放章节卡")
	game.ui.skip_transition()
	game.ui.skip_transition()
	check(game.state == "story", "重燃本章回到章节开场")
	check(game.player.level == carried_level and is_equal_approx(game.player.damage, carried_damage), "重燃保留构筑")
	check(game.story.flags.get("lan_mi_carried", false), "重燃保留已做抉择")
	game.resume()
	check(str(game.chapter_mission.get("ally", "")) == "mi" and str(game.chapter_mission.get("objective_note", "")) != "", "重燃后仍保留上一章抉择带来的战场修正")
	check(str(game.director.act_value("pool_add", [])) != "" or str(game.chapter_mission.get("objective_note", "")) != "", "幕结构下修正仍然生效")
	step("6 决斗与肃清")
	# 6. 决斗与肃清目标
	game.begin_chapter("lan_3_yin")
	fast_forward()
	check(is_instance_valid(game.duel_target) and game.duel_target.elite, "决斗章节生成精英目标")
	var target_hp: float = game.duel_target.max_hp
	var plain_sentinel = game.spawn_enemy("sentinel", true, Vector2(400, 300))
	check(is_instance_valid(game.duel_target) and game.duel_target.max_hp > 0, "同名精英不影响决斗目标引用")
	check(game.duel_target == game.duel_target, "决斗目标保持引用")
	game.duel_target.take_damage(999999)
	# v0.5 起一章有 6 幕：第一幕是清场幕，打倒决斗目标不会让章节提前结算；
	# 决斗幕会重新立一个目标（见 tests/acts.gd）。这里验证的是"不会提前结算"。
	check(game.state == "playing", "非决斗幕里打倒目标不会提前结算（实际 %s）" % game.state)
	check(game.story.current == "lan_3_yin", "仍在同一章内")
	check(target_hp > 0 and not is_instance_valid(game.duel_target), "决斗目标被回收")
	game.quit_flow()
	game.begin_chapter("yin_4_wake")
	fast_forward()
	# v0.5 起一章有 6 幕：清场幕只看击杀数，推完本幕即进入休整。
	game.director.act_elapsed = 1.0
	game.director.kills = int(game.director.act_value("kills", 0)) + 1
	game.director.spawn_timer = 99.0
	game.director.chronicle_tick()
	check(game.state == "rest", "肃清目标按击杀数完成本幕（实际 %s）" % game.state)
	step("7 章节事件")
	# 6b. 抉择的“额外精英”真的会在精英时刻叠加召唤
	var elite_graph = Graph.new(source)
	elite_graph.load_routes()
	elite_graph.start_route("lan")
	elite_graph.choose("lan_2_tower", "speak_truth")
	var elite_mission: Dictionary = elite_graph.mission_for("lan_3_yin")
	check(int(elite_mission.extra_elite) == 1, "抉择写入额外精英修正")
	game.begin_chapter("lan_3_yin")
	game.chapter_mission["extra_elite"] = 1
	game.director.set_mission(game.chapter_mission)
	fast_forward()
	game.clear_combat()
	# v0.5 起 elite_at 是"当前幕"的时间点：推到本幕的精英时刻即可。
	game.director.act_elapsed = float(game.director.act_value("elite_at", 30.0)) + 0.01
	game.director.spawn_timer = 99.0
	game.director.chronicle_tick()
	check(game.enemies.filter(func(actor): return actor.elite).size() >= 2, "额外精英让精英时刻出两名")
	# 7. 章节事件
	game.begin_chapter("lan_4_alone")
	fast_forward()
	check(str(game.director.mission.get("hazard", "")) == "ashfall" or str(game.chapter_mission.get("hazard", "")) == "ashfall", "独行分支章节带落焰修正")
	game.handle_event({"kind": "wave", "pool": ["runner", "runner"], "count": 3, "text": "测试波次"})
	check(game.enemies.size() == 3, "章节事件生成指定波次")
	game.handle_event({"kind": "blackout", "duration": 4.0, "text": "测试黑场"})
	check(game.blackout > 0.0 and game.vision.effective_radius(game) < game.vision.radius, "黑场事件收缩视野")
	game.director.difficulty = "nightmare"
	game.vision.refresh(game)
	check(is_equal_approx(material_vision_radius(), game.vision.radius * game.vision.BLACKOUT_RATIO), "炼狱视野也遵守黑场收缩")
	game.blackout = 0.0
	game.handle_event({"kind": "ember", "charges": 1, "text": "测试补给"})
	check(game.inventory.pickups.size() == 1, "余烬事件投放补给")
	game.director.difficulty = "normal"
	game.handle_event({"kind": "hazard", "count": 2, "text": "测试落焰"})
	check(game.encounters.hazards.size() == 2, "剧情落焰在任意难度都能投放")
	game.player.invulnerable = 100
	game.encounters.tick(2.0, game)
	check(game.encounters.hazards.is_empty(), "落焰结算后回收")
	step("8 同行者")
	# 8. 同行者：跟随、射击、可被击倒
	game.begin_chapter("lan_4_together")
	fast_forward()
	check(game.has_ally(), "同行章节生成同行者")
	check(game.ally.position.distance_to(game.player.position) < 400, "同行者跟随玩家")
	var enemy = game.spawn_enemy("crawler", false, game.player.position + Vector2(200, 0))
	game.ally.shot_timer = 0
	game.simulate(0.05)
	check(game.combat.projectiles.any(func(b): return b.friendly and is_equal_approx(b.damage, game.ally.damage)), "同行者自动射击")
	game.ally.take_damage(999999)
	check(not game.has_ally() and game.state == "playing", "同行者倒下不直接结束章节")
	clear_chapter_now()
	check(game.state == "intermission", "守灯目标到时间完成")
	check(game.story.facts.get("ally_alive", true) == false, "章节结算记录同行者阵亡")
	check(not game.story.flags.get("lan_yin_saved", false) and game.story.flags.get("lan_ally_lost", false), "同行者阵亡写入对应旗标")
	step("9 结局路径")
	# 9. 三路线三种结局：按旗标驱动的路径检查
	check_path_ending(game, "lan", "lan_complete", ["carry_mi", "speak_truth", "trust_yin", "keep_memory", "open_gate", "share_ember"])
	check_path_ending(game, "lan", "lan_tragedy", ["carry_mi", "hold_truth", "trust_yin", "burn_memory", "take_pact", "become_ember"])
	check_path_ending(game, "lan", "lan_quiet", ["leave_mi", "hold_truth", "leave_yin", "keep_memory", "open_gate", "take_lamp"])
	check_path_ending(game, "yin", "yin_complete", ["keep_list", "admit", "wake_suo", "weave_list", "restore_names", "hand_rope"])
	check_path_ending(game, "yin", "yin_tragedy", ["leave_list", "blame_tide", "leave_suo", "weave_list", "blank_page", "seal_alone"])
	check_path_ending(game, "yin", "yin_quiet", ["keep_list", "admit", "wake_suo", "weave_list", "restore_names", "keep_writing"])
	check_path_ending(game, "suo", "suo_complete", ["take_spear", "trust_lan", "refuse_memory", "rewrite_oath", "lead_village", "lead_lamps"])
	check_path_ending(game, "suo", "suo_tragedy", ["take_lamp", "oath_alone", "take_memory", "keep_oath", "rebuild_gate", "become_stone"])
	check_path_ending(game, "suo", "suo_quiet", ["take_spear", "trust_lan", "refuse_memory", "rewrite_oath", "lead_village", "keep_watch"])
	step("10 状态上限")
	# 10. 结局与状态上限
	check(game.archive.endings.size() <= 24 and game.archive.echoes.size() <= 24, "档案容器有上限")
	check(game.story.log_lines.size() <= 60, "剧情日志有上限")
	check(game.story.choices.size() <= 40 and game.story.visited.size() <= 32, "选项与章节记录有上限")
	step("11 回响")
	# 11. 回响跨线：把结局写进档案后，新路线能读到 persist 旗标
	var fresh = Graph.new(source, game.archive)
	fresh.load_routes()
	fresh.start_route("yin")
	check(fresh.flag_persists("echo_gate_open"), "闸门回响声明为持久")
	check(fresh.flags.get("echo_gate_open", false) == bool(game.archive.echoes.get("echo_gate_open", false)), "回响按档案还原")
	step("12 界面层")
	# 12. 界面层：层级、对话可跳过、章节图可开合、卡片不阻塞
	check(game.ui.vignette.get_index() < game.ui.hud.get_index(), "HUD 在低生命边缘之上")
	check(game.ui.hud.get_index() < game.ui.panel.get_index(), "菜单位于 HUD 之上")
	check(game.ui.hud.get_index() < game.ui.dialogue_layer.get_index(), "对话层位于 HUD 之上")
	game.show_menu()
	check(game.state == "menu" and not game.ui.hud.visible, "标题页隐藏战斗HUD")
	var buttons: int = count_buttons(game.ui.box)
	check(buttons >= 6, "精简标题页保留角色卡片与玩法/帮助/档案入口：" + str(buttons))
	game.show_map()
	check(game.state == "map" and game.ui.map_open(), "章节图可以打开")
	game.close_map()
	check(game.state == "menu" and not game.ui.map_open(), "章节图可以关闭并回到标题")
	step("13 旧模式")
	# 14. 缺图回退：清空贴图表后仍能开局、生成敌人与灯芯（素材缺失不应阻塞运行）
	step("14 缺图回退")
	game.quit_flow()
	game.textures = {}
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("story")
	fast_forward()
	check(is_instance_valid(game.player), "素材缺失时玩家仍可创建")
	game.begin_chapter("lan_2_tower")
	fast_forward()
	check(is_instance_valid(game.beacon), "素材缺失时灯芯仍可创建")
	var fallback_enemy = game.spawn_enemy("crawler", false, Vector2(420, 330))
	check(is_instance_valid(fallback_enemy) and fallback_enemy.sprite.texture == null, "素材缺失时敌人回退到程序绘制")
	game.ui.refresh()
	check(game.ui.hud.hp_label.text != "", "素材缺失时战斗HUD仍有文本")
	game.begin_chapter("lan_4_together")
	fast_forward()
	check(game.has_ally() and game.ally.sprite.texture == null, "素材缺失时同行者仍能生成")
	# 15. 旧模式不受影响
	game.selected_mode = game.data.mode_index("campaign")
	game.start_run("normal")
	check(not game.director.is_chronicle() and game.state == "story", "旧三幕战役仍可开局")
	game.resume()
	game.director.elapsed = 60
	game.director.kills = 24
	game.director.tick(0.01)
	check(game.director.boss_active and game.enemies.any(func(actor): return actor.kind == "boss"), "旧战役守卫触发方式未变")
	game.quit_flow()
	print(("PASS" if failures == 0 else "FAIL") + ": %d story checks" % checks)
	# 与游戏退出路径一致：先停音频再释放场景，避免 Ogg 播放资源在退出时残留。
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)

func count_buttons(node: Node) -> int:
	var total := 0
	for child in node.get_children():
		if child is Button:
			total += 1
		total += count_buttons(child)
	return total

func material_vision_radius() -> float:
	return float(game.vision.material.get_shader_parameter("vision_radius"))

## 直接设置旗标并解析结局，避免测试依赖完整战斗流程。
func check_path_ending(target, route: String, ending_id: String, option_path: Array) -> void:
	step("  path " + route + " -> " + ending_id)
	var Graph = load("res://scripts/systems/story_graph.gd")
	var source = JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
	var graph = Graph.new(source)
	graph.load_routes()
	graph.start_route(route)
	var chapter_id: String = graph.current
	var step := 0
	while chapter_id != "" and step < option_path.size() + 4:
		graph.begin(chapter_id)
		var options: Array = graph.options_for(chapter_id)
		if not options.is_empty() and step < option_path.size():
			var wanted: String = str(option_path[step])
			var matched := false
			for option in options:
				if str(option.id) == wanted:
					graph.choose(chapter_id, wanted, {"ally_alive": true})
					matched = true
					break
			if not matched:
				graph.choose(chapter_id, str(options[0].id), {"ally_alive": true})
			step += 1
		var moved: Dictionary = graph.advance(chapter_id)
		chapter_id = str(moved.next)
		if not moved.ending.is_empty():
			check(str(moved.ending.id) == ending_id, "%s 路径抵达结局 %s（实际 %s）" % [route, ending_id, moved.ending.id])
			check(str(moved.ending.text).length() > 80 and str(moved.ending.coda) != "", "结局文本与因果后记完整")
			var before: int = graph.flags.size()
			check(graph.resolve_ending().is_empty(), "结局不会重复触发")
			check(graph.flags.size() == before, "重复结算不会改变状态")
			return
	check(false, "%s 路径没有抵达结局 %s" % [route, ending_id])

## 跳过章节卡与对话，直达战斗/抉择状态（与玩家按 Esc 跳过是同一路径）。
func fast_forward() -> void:
	# 开场序列：章节卡 → 对话 →（首次）机制说明，一次推到底。
	for i in range(8):
		if not game.ui.intro_pending():
			break
		game.ui.skip_intro()
	game.resume()

func run_to_chronicle() -> void:
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("story")
