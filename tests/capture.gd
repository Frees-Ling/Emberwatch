extends SceneTree
## v0.3 界面截图：真实渲染后保存到 docs/，用于人工查看视觉层次与中文可读性。
## 只驱动公开接口，不修改数据；固定构图，不作为随机试玩证据。
var game

func _initialize() -> void:
	call_deferred("run")

func snapshot(path: String) -> void:
	game.ui.refresh()
	game.vision.refresh(game)
	game.view.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.archive.persist = false
	game.achievements.persist = false
	# 1. 标题页：卡片式角色/玩法/难度
	game.show_menu()
	await snapshot("res://docs/home-v0.3.png")
	# 2. 章节卡与对话层
	game.selected_mode = game.data.mode_index("chronicle")
	game.selected_character = 0
	game.start_run("story")
	await snapshot("res://docs/chapter-card-v0.3.png")
	game.ui.skip_transition()
	game.ui.dialogue_layer.advance()
	# 等待面板淡入完成后再采集；截图应反映玩家可阅读的稳定画面。
	await create_timer(0.35).timeout
	await snapshot("res://docs/dialogue-v0.3.png")
	# 3. 战斗HUD：目标、变化说明与补给信息
	game.ui.skip_dialogue()
	game.resume()
	game.player.invulnerable = 100
	game.spawn_enemy("crawler", false, Vector2(360, 320))
	game.spawn_enemy("runner", false, Vector2(900, 560))
	var archer = game.spawn_enemy("archer", false, Vector2(1010, 300))
	archer.attack_timer = 0
	archer.tick(0.01, game)
	game.effects.burst(Vector2(640, 420), Color("ffcf86"), 18)
	game.effects.ring(Vector2(640, 420), 120, Color("ffcf86"))
	game.effects.tick(0.05)
	game.ui.toast("章节事件：灰潮从城门缝里挤进来")
	await snapshot("res://docs/battle-hud-v0.3.png")
	# 4. 守灯任务：灯芯、同行者与扑向灯芯的敌群
	game.begin_chapter("lan_2_tower")
	game.ui.skip_transition()
	game.ui.skip_dialogue()
	game.resume()
	game.player.invulnerable = 100
	game.player.position = Vector2(640, 560)
	for i in range(4):
		game.spawn_enemy("crawler", false, game.beacon.position + Vector2(-70 + i * 46, 40))
	game.spawn_enemy("brute", false, game.beacon.position + Vector2(0, 120))
	var scout = game.spawn_enemy("archer", false, Vector2(1000, 620))
	scout.attack_timer = 0
	scout.tick(0.01, game)
	game.beacon.take_damage(38)
	game.beacon.tick(0.4)
	game.effects.ring(game.beacon.position, 90, Color("f99388"))
	await snapshot("res://docs/defend-v0.3.png")
	# 5. 抉择页：选项与后果
	game.director.elapsed = 999
	game.director.kills = 999
	game.director.tick(0.01)
	game.ui.skip_transition()
	game.ui.skip_dialogue()
	game.ui.skip_transition()
	game.ui.skip_dialogue()
	await snapshot("res://docs/choice-v0.3.png")
	# 5b. 成就页面：解锁一批条目后截取列表与分类筛选
	game.achievements.timestamp_override = "2026-09-28"
	for record in [{"event": "enemy_killed", "context": {"enemy_kind": "crawler"}},
			{"event": "enemy_killed", "context": {"enemy_kind": "runner"}},
			{"event": "enemy_killed", "context": {"enemy_kind": "brute"}},
			{"event": "chapter_cleared", "context": {"chapter_id": "lan_1_gate", "route": "lan", "objective": "survive", "branch": ""}},
			{"event": "chapter_cleared", "context": {"chapter_id": "lan_2_tower", "route": "lan", "objective": "defend", "branch": "", "beacon_intact": true}},
			{"event": "choice_made", "context": {"choice_id": "carry_mi", "route": "lan"}},
			{"event": "choice_made", "context": {"choice_id": "speak_truth", "route": "lan"}},
			{"event": "run_won", "context": {"difficulty": "normal", "mode": "campaign"}},
			{"event": "ending_seen", "context": {"ending_id": "lan_complete", "kind": "complete", "route": "lan"}}]:
		game.achievements.record(str(record.event), record.context)
	game.achievements.grant("choice_keep_memory")
	game.achievements.grant("echo_first")
	game.show_achievements()
	await snapshot("res://docs/achievements-v0.3.png")
	game.ui.achievement_layer.cycle_category(6)
	await snapshot("res://docs/achievements-ending-v0.3.png")
	game.ui.achievement_layer.scroll.scroll_vertical = 100000
	await snapshot("res://docs/achievements-spoiler-v0.3.png")
	game.close_achievements()
	game.ui.hide_achievements()
	game.state = "playing"
	# 6. 章节图与因果账本
	game.show_map()
	await snapshot("res://docs/chapter-map-v0.3.png")
	game.close_map()
	# 7. 结局页：抵达一次圆满结局（固定抉择路径）
	var Graph = load("res://scripts/systems/story_graph.gd")
	game.story = Graph.new(game.data.story, game.archive)
	game.story.load_routes()
	var chapter: String = game.story.start_route("lan")
	var final_ending: Dictionary = {}
	for option in ["carry_mi", "speak_truth", "trust_yin", "keep_memory", "open_gate", "share_ember"]:
		game.story.begin(chapter)
		game.story.finish_chapter(chapter, {"ally_alive": true})
		if game.story.has_choice(chapter):
			game.story.choose(chapter, option, {"ally_alive": true})
		var moved: Dictionary = game.story.advance(chapter)
		chapter = str(moved.next)
		if not moved.ending.is_empty():
			final_ending = moved.ending
		if chapter == "":
			break
	game.show_ending(final_ending)
	await snapshot("res://docs/ending-v0.3.png")
	print("PASS: captured v0.3 interface screenshots")
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
