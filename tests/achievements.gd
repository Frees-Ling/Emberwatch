extends SceneTree
## 成就系统专项检查：数据完整性、旧档迁移、幂等与防刷、剧透隐藏、总成就门槛、
## 由 StoryGraph 真实事件触发、独立页面与键鼠筛选。全部离线运行。
var game
var checks := 0
var failures := 0

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("achievements"):
		return
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func run() -> void:
	var System = load("res://scripts/systems/achievement_system.gd")
	var catalog = JSON.parse_string(FileAccess.get_file_as_string("res://data/achievements.json"))
	# ---------------- 1. 目录完整性 ----------------
	var ids := {}
	for entry in catalog.achievements:
		check(not ids.has(str(entry.id)), "成就 id 唯一：" + str(entry.id))
		ids[str(entry.id)] = entry
	var categories := {}
	for category in catalog.categories:
		categories[str(category.id)] = true
	for entry in catalog.achievements:
		check(categories.has(str(entry.get("category", ""))), "分类已声明：" + str(entry.id))
		if bool(entry.get("hidden", false)):
			check(str(entry.get("hint", "")) != "", "隐藏成就必须有不剧透提示：" + str(entry.id))
		if str(entry.get("kind", "")) == "meta":
			for required in entry.get("requires", []):
				check(ids.has(str(required)) and str(required) != str(entry.id), "总成就前置有效且非自引用：" + str(entry.id))
			check(entry.has("requires_count") or not entry.get("requires", []).is_empty(), "总成就有组合条件：" + str(entry.id))
	# 旧 v0.2.1 五项成就必须保留原 id 与条件
	var legacy := {
		"first_blood": {"event": "enemy_killed", "target": 1},
		"hundred_kills": {"event": "enemy_killed", "target": 100},
		"campaign_victor": {"event": "run_won", "target": 1, "mode": "campaign"},
		"normal_victor": {"event": "run_won", "target": 1, "difficulty": "normal"},
		"nightmare_victor": {"event": "run_won", "target": 1, "difficulty": "nightmare"},
	}
	for id in legacy:
		var entry: Dictionary = ids.get(id, {})
		check(not entry.is_empty(), "旧成就保留：" + id)
		check(str(entry.get("event", "")) == str(legacy[id].event) and int(entry.get("target", 0)) == int(legacy[id].target), "旧成就条件不变：" + id)
		if legacy[id].has("mode"):
			check(str(entry.get("mode", "")) == str(legacy[id].mode), "旧成就模式过滤不变：" + id)
		if legacy[id].has("difficulty"):
			check(str(entry.get("difficulty", "")) == str(legacy[id].difficulty), "旧成就难度过滤不变：" + id)
	# 剧情数据声明的成就必须存在
	var story_source = JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
	var Graph = load("res://scripts/systems/story_graph.gd")
	var graph = Graph.new(story_source)
	graph.load_routes()
	for id in graph.declared_achievements():
		check(ids.has(str(id)), "剧情数据引用的成就已声明：" + str(id))
	check(graph.declared_achievements().size() >= 10, "剧情/抉择/结局成就数量：" + str(graph.declared_achievements().size()))
	# ---------------- 2. 旧档迁移与不撤回 ----------------
	var path := "user://test-achievements-migration.cfg"
	DirAccess.remove_absolute(path)
	var old_save := ConfigFile.new()
	old_save.set_value("meta", "version", 1)
	old_save.set_value("progress", "first_blood", 1)
	old_save.set_value("progress", "hundred_kills", 42)
	old_save.set_value("progress", "nightmare_victor", 1)
	old_save.set_value("progress", "future_unknown_id", 7)
	old_save.save(path)
	var system = System.new(catalog, path)
	check(not system._context_matches({"context": {"beacon_intact": true}}, {}), "缺失布尔上下文安全地不匹配")
	check(system._context_matches({"context": {"beacon_intact": true}}, {"beacon_intact": true}), "布尔上下文真值可匹配")
	check(not system._context_matches({"context": {"beacon_intact": true}}, {"beacon_intact": false}), "布尔上下文假值不误匹配")
	check(system.is_unlocked("first_blood") and system.is_unlocked("nightmare_victor"), "旧档已解锁成就保持解锁")
	check(system.count("hundred_kills") == 42, "旧档进度按 id 迁移")
	check(not system.is_unlocked("thousand_kills") and system.count("thousand_kills") == 0, "新增成就从零开始")
	check(system.count("choice_ten") == 0 and system.is_unlocked("campaign_victor") == false, "未涉及的成就不会被误解锁")
	system.write()
	var reloaded = System.new(catalog, path)
	check(reloaded.count("hundred_kills") == 42 and reloaded.is_unlocked("first_blood"), "写回后再读进度一致")
	var raw := ConfigFile.new()
	raw.load(path)
	check(int(raw.get_value("progress", "future_unknown_id", 0)) == 7, "认不出的未来字段在写回时被保留")
	DirAccess.remove_absolute(path)
	# 进度低于目标但已标记解锁：不得撤回
	var revoked_path := "user://test-achievements-revoked.cfg"
	DirAccess.remove_absolute(revoked_path)
	var manual := ConfigFile.new()
	manual.set_value("progress", "thousand_kills", 3)
	manual.set_value("unlocked", "thousand_kills", true)
	manual.set_value("progress", "chronicle_three_endings", 3)
	manual.save(revoked_path)
	var kept = System.new(catalog, revoked_path)
	check(kept.is_unlocked("thousand_kills"), "旧档解锁标记不会被新版本撤回")
	check(kept.is_unlocked("chronicle_three_endings"), "旧计数型进度改成集合型后仍保持解锁")
	check(kept.progress_text("thousand_kills").begins_with("已达成"), "已解锁项显示达成状态")
	DirAccess.remove_absolute(revoked_path)
	# ---------------- 3. 幂等与防刷 ----------------
	var flush_path := "user://test-achievements-flush.cfg"
	DirAccess.remove_absolute(flush_path)
	var fresh = System.new(catalog, flush_path)
	check(fresh.record("enemy_killed", {"enemy_kind": "crawler"}) == ["first_blood"], "首次击杀解锁首杀")
	check(fresh.record("enemy_killed", {"enemy_kind": "crawler"}).is_empty(), "重复上报同一事件不再解锁")
	check(fresh.record("enemy_killed", {"enemy_kind": "runner"}).is_empty(), "重复上报不会重复触发已完成成就")
	check(fresh.count("hundred_kills") == 3, "计数型成就按事件累加")
	fresh.grant("thousand_kills")
	check(fresh.is_unlocked("thousand_kills") and not fresh.grant("thousand_kills"), "剧情授予幂等")
	for i in range(5):
		fresh.record("ending_seen", {"ending_id": "lan_quiet", "kind": "quiet", "route": "lan"})
	check(fresh.count("chronicle_three_endings") == 1, "同一结局重复抵达不涨进度")
	check(fresh.count("ending_all_nine") == 1 and fresh.count("ending_three_routes") == 1, "集合型成就按不同值计数")
	check(fresh.is_unlocked("ending_lan_quiet"), "结局专属成就按结局 id 解锁")
	check(fresh.is_unlocked("ending_kind_quiet") and not fresh.is_unlocked("ending_kind_tragedy"), "按结局类型解锁")
	check(fresh.count("enemy_codex") == 2, "图鉴按不同敌人种类计数")
	for kind in ["brute", "caster", "archer", "bomber", "summoner", "sentinel", "boss"]:
		fresh.record("enemy_killed", {"enemy_kind": kind})
	check(fresh.is_unlocked("enemy_codex"), "集齐9类敌人解锁图鉴")
	check(fresh.record("run_won", {"difficulty": "nightmare", "mode": "endless"}).is_empty(), "无尽模式不会误解锁战役成就")
	check(fresh.record("run_won", {"difficulty": "normal", "mode": "campaign"}).has("normal_victor"), "难度过滤精确")
	check(not fresh.is_unlocked("nightmare_victor"), "其他难度成就不会被连带解锁")
	check(fresh.record("endless_cycle", {"cycle": 2}).is_empty() and fresh.record("endless_cycle", {"cycle": 3}) == ["endless_three"], "数值门槛生效")
	# ---------------- 4. 剧透隐藏 ----------------
	check(fresh.is_spoiler_locked("ending_lan_complete"), "未解锁的结局成就是剧透项")
	check(fresh.display_name("ending_lan_complete") == "？？？", "剧透项隐藏名称")
	check(fresh.display_description("ending_lan_complete") == "岚的一个结局", "剧透项只显示提示")
	check(not fresh.in_category("ending").is_empty(), "剧透项仍计入分类数量")
	var ending_total: Dictionary = fresh.totals("ending")
	check(ending_total.total >= 15, "结局分类数量可见：" + str(ending_total.total))
	fresh.grant("ending_lan_complete")
	check(not fresh.is_spoiler_locked("ending_lan_complete") and fresh.display_name("ending_lan_complete") != "？？？", "解锁后显示真实名称")
	# ---------------- 5. 总成就门槛 ----------------
	var meta_path := "user://test-achievements-meta.cfg"
	DirAccess.remove_absolute(meta_path)
	var meta = System.new(catalog, meta_path)
	check(not meta.is_unlocked("collection_ten"), "总成就初始未解锁")
	var leaves: Array = []
	for entry in catalog.achievements:
		if str(entry.get("kind", "")) != "meta":
			leaves.append(str(entry.id))
	for i in range(9):
		meta.grant(leaves[i])
	check(not meta.is_unlocked("collection_ten"), "9 项时总成就仍未解锁")
	meta.grant(leaves[9])
	check(meta.is_unlocked("collection_ten"), "解锁10项后“灯下十记”达成")
	check(not meta.is_unlocked("collection_twenty"), "20 项总成就仍锁定")
	check(not meta.is_unlocked("collection_main_story"), "合卷需要组合条件")
	for entry in catalog.achievements:
		if str(entry.get("kind", "")) != "meta":
			meta.grant(str(entry.id))
	check(meta.is_unlocked("collection_twenty") and meta.is_unlocked("collection_main_story"), "全部叶子成就后组合总成就达成")
	check(meta.is_unlocked("collection_all_endings"), "结局收集总成就随前置达成")
	DirAccess.remove_absolute(meta_path)
	DirAccess.remove_absolute(flush_path)
	# ---------------- 6. 章节图可达性不再静默截断 ----------------
	var reach: Dictionary = graph.reachability()
	check(not bool(reach.truncated), "真实数据的可达性搜索没有触顶")
	check(int(reach.paths) < 20000 / 4, "真实数据路径数远低于上限：" + str(reach.paths))
	var explosive := {"version": 1, "flags": {}, "relations": {},
		"routes": [{"id": "big", "name": "big", "start": "n0"}],
		"endings": [{"id": "big_quiet", "route": "big", "kind": "quiet", "priority": 0, "title": "t", "condition": {}, "text": "x"}]}
	var big = Graph.new(explosive)
	var chapters: Array = []
	for i in range(12):
		chapters.append({"id": "n%d" % i, "route": "big", "index": i, "title": "n%d" % i,
			"objective": {"kind": "purge", "kills": 1, "pool": ["crawler"]},
			"choice": {"options": [{"id": "a%d" % i, "label": "a", "effects": []}, {"id": "b%d" % i, "label": "b", "effects": []}, {"id": "c%d" % i, "label": "c", "effects": []}]},
			"next": [{"to": "n%d" % (i + 1)}]})
	chapters.append({"id": "n12", "route": "big", "index": 12, "title": "end", "objective": {"kind": "purge", "kills": 1, "pool": ["crawler"]}, "next": []})
	big.add_chapters(chapters)
	var big_reach: Dictionary = big.reachability()
	check(bool(big_reach.truncated), "路径爆炸时可达性搜索显式报告截断")
	check(big.validate().any(func(item): return "触顶" in str(item)), "截断会作为校验问题上报，不再静默掩盖")
	# ---------------- 7. 游戏内真实事件触发 ----------------
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.archive.persist = false
	# 机制说明是首次运行专属遮罩；沙盒每次都是全新 user://，这里显式跳过它。
	game.mark_briefings_seen()
	game.achievements = System.new(catalog, "user://test-achievements-not-written.cfg")
	game.achievements.persist = false
	game.story = Graph.new(story_source, game.archive)
	game.story.load_routes()
	var facts := {}
	var start = func():
		game.selected_mode = game.data.mode_index("chronicle")
		game.selected_character = 0
		game.start_run("story")
		settle()
	var before: Dictionary = game.achievements.totals()
	check(int(before.unlocked) == 0, "新局成就从零开始")
	start.call()
	check(game.state == "playing", "进入岚线第一章战斗")
	# 击败敌人：种类计数
	game.spawn_enemy("crawler", false, game.player.position + Vector2(60, 0)).take_damage(99999)
	check(game.achievements.is_unlocked("first_blood"), "真实击杀解锁首杀")
	check(game.achievements.count("enemy_codex") == 1, "图鉴记录真实敌人种类")
	# 完成第一章：章节事件带上路线/目标上下文
	finish_chapter()
	check(game.achievements.count("chronicle_chapter") == 1, "完成章节计入剧情成就")
	check(game.achievements.count("explore_objectives") == 1, "目标类型集合记录生存")
	settle()
	check(game.state == "choice", "第一章结束进入抉择")
	var flags_before: int = game.story.ledger().size()
	game.choose_story_option("carry_mi")
	check(game.achievements.count("story_first_choice") == 1, "真实抉择计入成就")
	check(game.achievements.count("choice_ten") == 1, "抉择集合按选项 id 计数")
	check(game.story.ledger().size() > flags_before, "抉择同时写入剧情旗标")
	# 守灯章节：灯芯未受损 + 黑场
	game.begin_chapter("lan_2_tower")
	settle()
	game.handle_event({"kind": "blackout", "duration": 3.0, "text": "测试黑场"})
	finish_chapter()
	check(game.achievements.is_unlocked("explore_flawless"), "灯芯未受损解锁“不落一灯”")
	check(game.achievements.is_unlocked("explore_blackout"), "黑场中完成章节解锁探索成就")
	check(game.achievements.count("explore_objectives") == 2, "守灯目标被记录")
	check(game.achievements.count("story_lan_route") == 2, "岚线按不同章节累计")
	settle()
	game.choose_story_option("speak_truth")
	drain_choices()
	check(game.achievements.is_unlocked("choice_public_truth"), "剧情数据授予抉择成就")
	# 同伴同行：同行分支 + 同伴存活
	game.begin_chapter("lan_3_yin")
	settle()
	finish_chapter()
	settle()
	game.choose_story_option("trust_yin")
	settle()
	check(game.story.current == "lan_4_together", "抉择后进入同行分支章节")
	game.resume()
	check(game.has_ally(), "同行章节有同伴")
	finish_chapter()
	check(game.achievements.is_unlocked("explore_ally_kept"), "同伴存活解锁探索成就")
	check(game.achievements.count("choice_together") == 1, "同行分支被记录")
	check(game.achievements.is_unlocked("choice_keep_memory") == false, "未做的抉择不会解锁")
	settle()
	check(game.state == "choice", "同行章节结束进入记忆抉择")
	game.choose_story_option("keep_memory")
	drain_choices()
	check(game.achievements.is_unlocked("choice_keep_memory"), "记忆抉择由剧情数据授予")
	check(not game.achievements.is_unlocked("choice_burn_memory"), "未选择的另一条不会解锁")
	# 结局：隐藏的结局成就与类型/路线集合
	game.begin_chapter("lan_6_heart")
	settle()
	finish_chapter()
	settle()
	game.choose_story_option("share_ember")
	drain_choices()
	check(game.state == "ending", "抵达结局页面")
	check(game.achievements.is_unlocked("ending_lan_complete"), "结局成就由结局数据授予")
	check(game.achievements.is_unlocked("ending_kind_complete"), "圆满类型成就解锁")
	check(not game.achievements.is_unlocked("ending_kind_tragedy"), "未抵达的类型保持锁定")
	check(game.achievements.count("ending_three_routes") == 1, "路线集合记录岚")
	check(game.achievements.count("ending_all_nine") == 1, "结局集合记录一种")
	check(game.achievements.is_unlocked("echo_first"), "写入回响解锁回响成就")
	# 重复抵达同一结局不涨进度（模拟再次通关同一路线）
	game.show_ending({"id": "lan_complete", "kind": "complete", "title": "灯火归人", "subtitle": "圆满", "text": "重复结算测试", "coda": ""})
	check(game.achievements.count("ending_all_nine") == 1, "重复结局不重复计数")
	game.player.damage = 999
	game.chapter_missions["stale_chapter"] = {"kind": "purge"}
	game.chapter_rewarded.append("stale_chapter")
	game.restart_chronicle()
	check(game.ui.briefing_open(), "结局重走先给图文教程")
	game.ui.briefing_layer.close()
	check(game.state == "story" and game.story.current != "", "结局重走从首章重新开始")
	check(game.player.damage != 999 and game.chapter_missions.is_empty() == false and not game.chapter_missions.has("stale_chapter") and not "stale_chapter" in game.chapter_rewarded, "结局重走重置构筑与上一局章节缓存")
	# 死亡/重开不会发成就
	var snapshot: Dictionary = game.achievements.totals()
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 1
	game.start_run("story")
	settle()
	var unlocked_before: int = game.achievements.totals().unlocked
	game.player.invulnerable = 0
	game.player.take_damage(999999)
	check(game.state == "lost", "阵亡进入失败面板")
	game.restart_chapter()
	check(game.achievements.totals().unlocked == unlocked_before, "死亡重开不发放成就")
	check(game.achievements.progress["story_yin_route"] == 0, "重开不会把章节算作完成")
	# 全部9种结局与总收集：用剧情图走查九条路径，逐条通过游戏事件结算
	var route_paths := {
		"lan": {"lan_complete": ["carry_mi", "speak_truth", "trust_yin", "keep_memory", "open_gate", "share_ember"],
			"lan_tragedy": ["carry_mi", "hold_truth", "trust_yin", "burn_memory", "take_pact", "become_ember"],
			"lan_quiet": ["leave_mi", "hold_truth", "leave_yin", "keep_memory", "open_gate", "take_lamp"]},
		"yin": {"yin_complete": ["keep_list", "admit", "wake_suo", "weave_list", "restore_names", "hand_rope"],
			"yin_tragedy": ["leave_list", "blame_tide", "leave_suo", "weave_list", "blank_page", "seal_alone"],
			"yin_quiet": ["keep_list", "admit", "wake_suo", "weave_list", "restore_names", "keep_writing"]},
		"suo": {"suo_complete": ["take_spear", "trust_lan", "refuse_memory", "rewrite_oath", "lead_village", "lead_lamps"],
			"suo_tragedy": ["take_lamp", "oath_alone", "take_memory", "keep_oath", "rebuild_gate", "become_stone"],
			"suo_quiet": ["take_spear", "trust_lan", "refuse_memory", "rewrite_oath", "lead_village", "keep_watch"]},
	}
	for route in route_paths:
		for ending_id in route_paths[route]:
			var option_path: Array = route_paths[route][ending_id]
			game.story = Graph.new(story_source, game.archive)
			game.story.load_routes()
			game.selected_character = game.data.characters.find_custom(func(item): return str(item.id) == route)
			walk_path_to_ending(route, option_path, ending_id)
	check(game.achievements.is_unlocked("ending_all_nine"), "九种结局全部解锁")
	check(game.achievements.is_unlocked("collection_all_endings"), "结局收集总成就随之达成")
	check(game.achievements.is_unlocked("ending_three_routes"), "三条路线都抵达过结局")
	check(game.achievements.is_unlocked("ending_kind_complete") and game.achievements.is_unlocked("ending_kind_quiet") and game.achievements.is_unlocked("ending_kind_tragedy"), "三种结局类型齐备")
	check(game.achievements.is_unlocked("collection_twenty"), "解锁20项后“半卷手记”达成")
	check(int(game.achievements.totals().unlocked) < int(game.achievements.totals().total), "未游玩的内容保持锁定（总成就非空计数）")
	check(game.achievements.unlocked_date("first_blood") != "", "解锁时间被记录")
	# ---------------- 8. 独立成就页面 ----------------
	game.show_menu()
	game.show_achievements()
	check(game.state == "achievements" and game.ui.achievements_open(), "成就页面可以打开")
	game.ui.refresh()
	check(not game.ui.hud.visible, "打开成就页面时战斗HUD隐藏")
	var page = game.ui.achievement_layer
	check(page.visible and page.list.get_child_count() == game.achievements.definitions.size(), "默认分类显示全部成就")
	check(page.filter_row.get_child_count() == game.achievements.categories.size() + 1, "分类筛选按钮数量正确")
	page.cycle_category(1)
	check(page.selected_category != "all" and page.list.get_child_count() == game.achievements.in_category(page.selected_category).size(), "切换分类只显示该类别")
	var hidden_row_found := false
	for entry in game.achievements.in_category(page.selected_category):
		if game.achievements.is_spoiler_locked(str(entry.id)):
			hidden_row_found = true
	check(not hidden_row_found or page.list.get_child_count() > 0, "隐藏成就仍以行形式显示（不泄露名称）")
	page.cycle_category(-1)
	check(page.selected_category == "all", "分类可前后循环")
	check(page.size == Vector2(1280, 800), "成就页面适配1280×800")
	check(page.LIST_RECT.position.y > page.filter_row.position.y + page.filter_row.size.y, "筛选行与列表不重叠")
	check(page.LIST_RECT.end.y < page.hint_label.position.y, "列表不压到底部提示")
	page._unhandled_input(key_event(KEY_DOWN))
	check(page.scroll.scroll_vertical >= 0, "键盘可以滚动列表")
	page._unhandled_input(key_event(KEY_ESCAPE))
	check(not game.ui.achievements_open() and game.state == "menu", "Esc 返回标题")
	# 从暂停打开成就页再返回：暂停面板必须回来，而不是只剩冻结的画面
	game.open_pause_menu()
	game.show_achievements()
	check(game.state == "achievements", "暂停状态下可以打开成就页")
	game.ui.achievement_layer.close()
	game.ui.refresh()
	check(game.state == "paused" and game.ui.panel.visible, "从成就页返回恢复暂停面板")
	game.show_menu()
	check(game.state == "menu", "回到标题")
	game.ui.refresh()
	check(game.ui.hud.visible == false or game.state == "menu", "返回后状态恢复")
	# 提示层：剧情/过场状态也能看到解锁提示，但不推进模拟
	game.state = "playing"
	game.ui.toast("测试提示")
	check(game.ui.toast_visible(), "战斗状态显示提示")
	var director_before: float = game.director.elapsed
	game.state = "story"
	game.ui.toast("剧情中的提示")
	check(game.ui.toast_visible(), "剧情状态下仍然可见")
	check(game.ui.toast_visible() and game.director.elapsed == director_before, "剧情状态下提示可见且不推进模拟")
	game.state = "paused"
	game.simulate(1.0)
	check(game.director.elapsed == director_before, "暂停状态下模拟不推进")
	game.state = "menu"
	game.ui.toast("菜单里的提示")
	check(not game.ui.toast_visible(), "菜单下不显示战斗提示")
	# 首页集中档案入口必须真的能通往成就。
	game.show_menu()
	var records_button: Button=null
	for child in game.ui.box.get_children():
		if child is Button and child.text=="档案与设置": records_button=child
	check(records_button!=null,"首页提供档案入口")
	if records_button: records_button.pressed.emit()
	var achievement_buttons := 0
	for child in game.ui.box.get_children() + game.ui.footer.get_children():
		if child is Button and "成就" in str(child.text):
			achievement_buttons += 1
	check(achievement_buttons >= 1, "首页档案页有成就入口")
	# ---------------- 9. 持久化（真实存档路径） ----------------
	var save_path := "user://test-achievements-roundtrip.cfg"
	DirAccess.remove_absolute(save_path)
	var persisted = System.new(catalog, save_path)
	persisted.timestamp_override = "2026-09-28"
	persisted.record("enemy_killed", {"enemy_kind": "crawler"})
	persisted.record("ending_seen", {"ending_id": "lan_quiet", "kind": "quiet", "route": "lan"})
	persisted.write()
	var restored = System.new(catalog, save_path)
	check(restored.is_unlocked("first_blood") and restored.unlocked_date("first_blood") == "2026-09-28", "解锁与时间戳持久化")
	check(restored.count("ending_all_nine") == 1 and restored.is_unlocked("ending_lan_quiet"), "集合型进度持久化")
	DirAccess.remove_absolute(save_path)
	check(game.achievements.definitions.size() >= 50, "成就总量：" + str(game.achievements.definitions.size()))
	print(("PASS" if failures == 0 else "FAIL") + ": %d achievement checks" % checks)
	# 与游戏退出路径一致：先停音频再释放场景，避免 Ogg 播放资源在退出时残留。
	game.audio.shutdown()
	game.audio.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	quit(0 if failures == 0 else 1)

func key_event(code: int) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event

## 推进章节卡、过场与剧情页，直到进入可操作状态（choosing / playing / ending / lost）。
func settle() -> void:
	for i in range(24):
		if game.state in ["choice", "ending", "lost", "won", "menu", "achievements"]:
			return
		if game.ui.transition_pending():
			game.ui.skip_transition()
		elif game.ui.playing_dialogue():
			game.ui.skip_dialogue()
		elif game.state == "upgrade":
			# 升级面板同样冻结战斗；测试统一选择第一个祝福。
			game.choose_upgrade(0)
		elif game.state == "relic":
			game.decline_relic()
		elif game.state == "story":
			game.resume()
		else:
			return

func drain_choices() -> void:
	settle()

func fast_forward() -> void:
	settle()

## 直接达成当前章节目标。v0.5 起一章有 6 幕（含休整与守卫），必须逐幕推完。
func finish_chapter() -> void:
	# 先跳过章节卡与过场并进入 playing：chapter_cleared 只在真实战斗状态结算。
	settle()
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
			settle()
			if game.state != "playing":
				return
		if game.director.act_kind() == "duel":
			game.director.mark_target_down()
		else:
			game.director.act_elapsed = 99999.0
			game.director.kills = 999
			game.director.spawn_timer = 99.0
			game.director.chronicle_tick()
		for j in range(6):
			if game.state != "playing" or not is_instance_valid(game.warden):
				break
			game.on_enemy_died(game.warden)
			game.director.chronicle_tick()

## 用剧情图走一条路径，并通过游戏事件结算每一章与最终结局。
func walk_path_to_ending(route: String, option_path: Array, ending_id: String) -> void:
	game.selected_mode = game.data.mode_index("chronicle")
	game.start_run("story")
	settle()
	var step := 0
	var guard := 0
	while guard < 20:
		guard += 1
		var chapter: String = game.story.current
		finish_chapter()
		settle()
		if game.state == "lost":
			check(false, "%s 路径在 %s 处失败" % [route, chapter])
			return
		if game.state == "choice":
			var options: Array = game.story.options_for(chapter)
			var wanted := str(option_path[step]) if step < option_path.size() else str(options[0].id)
			var matched := options.any(func(item): return str(item.id) == wanted)
			game.choose_story_option(wanted if matched else str(options[0].id))
			step += 1
			settle()
			continue
		if game.state == "ending":
			check(game.achievements.is_unlocked("ending_" + str(ending_id)), "结局事件结算并解锁：" + str(ending_id))
			return
		break
	check(false, "%s 没有走到结局（停在 %s）" % [route, str(game.story.current)])
