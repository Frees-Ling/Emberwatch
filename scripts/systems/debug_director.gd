extends RefCounted
## 调试导演：F12 调试侧边栏背后的逻辑（仅测试用途，不参与正常玩法）。
##
## 硬约束（写在这里避免以后被绕过）：
## - 任何跳转都进入“调试会话”，使用独立的沙盒存档与沙盒成就（user://debug-sandbox-*.cfg），
##   真实档案（story.cfg / achievements.cfg）在会话期间不被写入；会话结束时换回真实系统。
## - 跳转前统一清理战斗、转场、对话与面板，再按正常流程重建；
## - 条件章节与结局优先“按路径回放”（在章节图上做符号搜索得到真实可达路径），
##   回放后仍缺前置时才注入旗标，并把注入内容显式写进会话记录与界面标记。
## - 重置真实进度必须显式二次确认，并先把现有档案复制到 user://debug-backup/。
const Storage=preload("res://scripts/systems/player_storage.gd")
const Story = preload("res://scripts/systems/story_graph.gd")
const Archive = preload("res://scripts/systems/story_archive.gd")
const Achievements = preload("res://scripts/systems/achievement_system.gd")
var SANDBOX_ARCHIVE := Storage.path("debug-sandbox-story.cfg")
var SANDBOX_ACHIEVEMENTS := Storage.path("debug-sandbox-achievements.cfg")
var BACKUP_DIR := Storage.path("debug-backup")
const MAX_STATES := 4000
const MAX_LOG := 40

var world: Node
var session_active := false
var sandbox_archive
var sandbox_achievements
var real_archive
var real_achievements
var real_discovery
var real_story
var session_log: Array[String] = []
var injected_flags: Array[String] = []
var last_result := ""

func _init(controller: Node) -> void:
	world = controller
	real_archive = controller.archive
	real_achievements = controller.achievements
	real_story = controller.story

func note(text: String) -> void:
	if text == "":
		return
	session_log.append(text)
	while session_log.size() > MAX_LOG:
		session_log.remove_at(0)
	last_result = text

# ---------------------------------------------------------------- 会话与沙盒

## 进入调试会话：换成沙盒存档/成就，并清空上一场战斗。重复调用是幂等的。
func enter_session() -> void:
	if not Storage.developer_enabled(): return
	if session_active:
		return
	real_archive = world.archive
	real_achievements = world.achievements
	real_story = world.story
	real_discovery = world.discovery
	world.discovery=preload("res://scripts/systems/discovery_archive.gd").new(Storage.path("debug-sandbox-discovery.cfg"))
	sandbox_archive = Archive.new(Storage.path("debug-sandbox-story.cfg"))
	sandbox_achievements = Achievements.new(world.data.achievements, Storage.path("debug-sandbox-achievements.cfg"))
	if not sandbox_achievements.unlocked.is_connected(world.on_achievement_unlocked):
		sandbox_achievements.unlocked.connect(world.on_achievement_unlocked)
	world.archive = sandbox_archive
	world.achievements = sandbox_achievements
	world.story = Story.new(world.data.story, sandbox_archive)
	world.story.load_routes()
	session_active = true
	injected_flags.clear()
	note("进入调试会话：使用沙盒存档，真实档案与成就不受影响")

## 退出调试会话：换回真实系统（真实系统的内存状态从未被改动过）。
func exit_session() -> void:
	if not session_active:
		return
	world.developer_tools.reset()
	world.archive = real_archive
	world.achievements = real_achievements
	world.story = real_story
	world.discovery = real_discovery
	session_active = false
	note("结束调试会话：已换回真实档案与成就")

func sandbox_paths() -> Array[String]:
	return [SANDBOX_ARCHIVE, SANDBOX_ACHIEVEMENTS]

# ---------------------------------------------------------------- 跳转

## 跳到某个章节：先按路径回放得到合法状态，再走正常章节流程。
func jump_chapter(chapter_id: String) -> String:
	var graph: Story = _graph()
	if not graph.chapters.has(chapter_id):
		note("跳转失败：没有章节 " + chapter_id)
		return last_result
	var route := graph.route_of(chapter_id)
	enter_session()
	_prepare_jump()
	var found := find_path(chapter_id)
	var payload := ""
	if bool(found.get("found", false)):
		world.story = _replay(graph, route, found.path)
		payload = "路径回放（%d 步）" % found.path.size()
	else:
		world.story = _fresh_route(graph, route)
		payload = "注入前置（未找到路径）"
	world.story.begin(chapter_id)
	_inject_missing_prerequisites(chapter_id)
	world.selected_character = _character_index(route)
	world.chapter_missions.clear()
	world.chapter_rewarded.clear()
	world.begin_chapter(chapter_id)
	note("跳转章节：%s · %s%s" % [world.story.title_of(chapter_id), payload, _injected_suffix()])
	return last_result

## 跳到某个结局：回放到该结局的真实条件后走正常结局页。
func jump_ending(ending_id: String) -> String:
	var graph: Story = _graph()
	var route := ""
	for ending in world.data.story.get("endings", []):
		if str(ending.get("id", "")) == ending_id:
			route = str(ending.get("route", ""))
	if route == "":
		note("跳转失败：没有结局 " + ending_id)
		return last_result
	enter_session()
	_prepare_jump()
	var found := find_ending_path(route, ending_id)
	if not bool(found.get("found", false)):
		note("跳转失败：结局 %s 没有找到可达路径（数据校验应已阻止这种情况）" % ending_id)
		return last_result
	world.story = _replay(graph, route, found.path)
	world.selected_character = _character_index(route)
	var resolved: Dictionary = world.story.resolve_ending()
	if resolved.is_empty() or str(resolved.get("id", "")) != ending_id:
		# 回放路径没收敛到目标结局：显式标注为“注入结局”，不假装是回放。
		for flag_id in _ending_flags(ending_id):
			world.story.apply([{"flag": flag_id}])
			injected_flags.append(flag_id)
		resolved = world.story.resolve_ending()
	var kind := "路径回放（%d 步）" % found.path.size()
	if not injected_flags.is_empty():
		kind = "注入结局条件"
	note("跳转结局：%s · %s%s" % [str(resolved.get("title", ending_id)), kind, _injected_suffix()])
	world.show_ending(resolved)
	return last_result

## 跳到旧模式/无尽：清理后直接换模式重建。
func jump_legacy(mode_id: String, difficulty: String, stage_index: int, cycle: int = 0) -> String:
	enter_session()
	_prepare_jump()
	world.selected_mode = world.data.mode_index(mode_id)
	world.selected_difficulty = difficulty if difficulty in ["story", "normal", "nightmare"] else "normal"
	world.start_run(world.selected_difficulty)
	world.director.cycle = maxi(0, cycle)
	world.begin_stage(clampi(stage_index, 0, world.data.stages.size() - 1))
	note("跳转旧模式：%s · %s · 第%d幕%s" % [world.mode_name(), world.director.MODES[world.director.difficulty].name, stage_index + 1, (" · 第%d轮" % (cycle + 1)) if cycle > 0 else ""])
	return last_result

## 跳到某个关键战斗状态的查看/演练（不改模式，只改场面）。
func run_combat_action(action_id: String) -> String:
	var label := combat_action_label(action_id)
	enter_session()
	# 战斗类动作需要“正在进行的战斗”：标题页先起一局，其它任何面板/剧情状态统一归位到 playing。
	if world.state == "menu":
		world.selected_mode = world.data.mode_index("chronicle")
		world.selected_character = 0
		world.start_run("story")
	world.force_play_state()
	if action_id in ["clear_chapter", "fail_chapter"] and world.director.phase != "active":
		# 上一次结算/失败已经把任务标记为 done/failed：重新装载同一任务，保证调试动作可重复。
		world.director.set_mission(world.chapter_mission)
	match action_id:
		"heal_full": world.player.hp = world.player.max_hp
		"low_health": world.player.hp = maxf(1.0, world.player.max_hp * 0.18)
		"level5":
			world.player.level = maxi(world.player.level, 5)
			world.player.damage += 12
			world.player.max_hp += 40
			world.player.hp = world.player.max_hp
		"level_up_panel": world.level_up()
		"relic_offer": world.show_relics()
		"shop":
			world.inventory.gold = maxi(world.inventory.gold, 50)
			world.show_shop()
		"elite": world.spawn_elite()
		"boss":
			# 章节没有声明守卫时，直接放一只通用 Boss 供查看（不接管章节结算）。
			if world.director.is_chronicle() and str(world.chapter_mission.get("warden_kind", "none")) == "none":
				world.spawn_enemy("boss", false, Vector2.INF, 1.0, "debug")
			else:
				world.spawn_boss()
		"wave":
			for i in range(6):
				world.spawn_enemy("crawler" if i % 3 != 2 else "runner", false, Vector2.INF, 1.0, "debug")
		"hazard": world.handle_event({"kind": "hazard", "count": 3, "text": "调试落焰"})
		"blackout": world.handle_event({"kind": "blackout", "duration": 6.0, "text": "调试黑场"})
		"supplies":
			for id in ["heal", "barrier", "bomb"]:
				world.inventory.supplies[id] = 3
		"ally_down":
			if world.has_ally(): world.ally.take_damage(999999.0)
		"kill_all": world.clear_combat_enemies()
		"clear_chapter": _force_clear_chapter()
		"fail_chapter": _force_fail_chapter()
		"time_skip": world.director.elapsed += 20.0
		"cooldowns": world.player.dash_cd = 0.0; world.player.skill_cd = 0.0
		_: note("未知调试动作：" + action_id); return last_result
	note("调试动作：%s" % label)
	return last_result

func set_difficulty(difficulty: String) -> String:
	if difficulty in ["story", "normal", "nightmare"]:
		world.selected_difficulty = difficulty
		world.director.difficulty = difficulty
		world.audio.set_difficulty(difficulty)
		note("切换难度：%s（局内即时生效，用于查看预警与视野差异）" % world.director.MODES[difficulty].name)
	return last_result

## 章节图上做符号搜索；返回 {found, path:[{chapter, option}], flags, explored}。
func find_path(target: String) -> Dictionary:
	var graph: Story = _graph()
	var route := graph.route_of(target)
	if route == "":
		return {"found": false, "path": [], "explored": 0}
	return _search(graph, route, target, "")

## 结局路径：搜索到“结算出该结局”的终止状态。
func find_ending_path(route: String, ending_id: String) -> Dictionary:
	var graph: Story = _graph()
	return _search(graph, route, "", ending_id)

func _search(graph: Story, route: String, target_chapter: String, target_ending: String) -> Dictionary:
	var start: String = graph.current_of_route(route)
	if start == "":
		return {"found": false, "path": [], "explored": 0}
	var queue: Array = [{"chapter": start, "flags": {}, "relations": {}, "options": [], "path": []}]
	var seen := {}
	var explored := 0
	while not queue.is_empty() and explored < MAX_STATES:
		var state: Dictionary = queue.pop_front()
		explored += 1
		var id := str(state.chapter)
		var entry: Dictionary = graph.chapters.get(id, {})
		_open_chapter(entry, state)
		if id == target_chapter:
			return {"found": true, "path": state.path, "explored": explored, "flags": _active_flags(state.flags)}
		var options := _available_options(entry, state)
		if options.is_empty():
			var next_id := _resolve_next(entry, state)
			if next_id == "":
				if target_ending != "" and _symbolic_ending(route, state) == target_ending:
					return {"found": true, "path": state.path, "explored": explored, "flags": _active_flags(state.flags)}
				continue
			_push_state(queue, seen, next_id, state, state.path)
			continue
		for option in options:
			var path: Array = state.path.duplicate()
			path.append({"chapter": id, "option": str(option.id)})
			var applied := _apply_option(state, option)
			var next_id := _resolve_next(entry, applied)
			if next_id == "":
				if target_ending != "" and _symbolic_ending(route, applied) == target_ending:
					return {"found": true, "path": path, "explored": explored, "flags": _active_flags(applied.flags)}
				continue
			_push_state(queue, seen, next_id, applied, path)
	return {"found": false, "path": [], "explored": explored}

func _push_state(queue: Array, seen: Dictionary, chapter_id: String, state: Dictionary, path: Array) -> void:
	var key := _state_key(chapter_id, state.flags, state.options)
	if seen.has(key):
		return
	seen[key] = true
	queue.append({"chapter": chapter_id, "flags": state.flags.duplicate(), "relations": state.relations.duplicate(), "options": state.options.duplicate(), "path": path.duplicate(true)})

func _state_key(chapter_id: String, flags: Dictionary, options: Array) -> String:
	var active := _active_flags(flags)
	active.sort()
	var picked: Array[String] = []
	for item in options:
		picked.append(str(item))
	return "%s|%s|%s" % [chapter_id, ",".join(active), ",".join(picked)]

func _active_flags(flags: Dictionary) -> Array:
	var result: Array = []
	for key in flags:
		if bool(flags[key]):
			result.append(str(key))
	return result

## 进入章节时的静态效果：on_clear 中不依赖 facts 的旗标与关系（与可达性分析同口径）。
func _open_chapter(entry: Dictionary, state: Dictionary) -> void:
	for effect in entry.get("on_clear", []):
		if not effect is Dictionary:
			continue
		if effect.has("if") and not _condition_ok(effect.if, state):
			continue
		if (effect.get("if", {}) as Dictionary).has("facts"):
			continue
		_apply_symbolic(effect, state)

func _available_options(entry: Dictionary, state: Dictionary) -> Array:
	var result: Array = []
	for option in entry.get("choice", {}).get("options", []):
		if _condition_ok(option.get("if", {}), state):
			result.append(option)
	return result

func _apply_option(state: Dictionary, option: Dictionary) -> Dictionary:
	var result := {"flags": state.flags.duplicate(), "relations": state.relations.duplicate(), "options": state.options.duplicate()}
	for effect in option.get("effects", []):
		if not effect is Dictionary:
			continue
		if effect.has("if") and not _condition_ok(effect.if, result):
			continue
		_apply_symbolic(effect, result)
	result.options.append(str(option.get("id", "")))
	return result

func _apply_symbolic(effect: Dictionary, state: Dictionary) -> void:
	for id in Story.as_list(effect.get("flag", [])):
		state.flags[str(id)] = true
	if effect.has("clear_flag"):
		for id in Story.as_list(effect.get("clear_flag", [])):
			state.flags[str(id)] = false
	if effect.has("relation"):
		for id in effect.relation:
			state.relations[str(id)] = int(state.relations.get(str(id), 0)) + int(effect.relation[id])

## facts 条件在静态搜索里按“可能成立”处理，与 StoryGraph.validate() 的口径一致。
func _condition_ok(condition: Dictionary, state: Dictionary) -> bool:
	if condition.is_empty():
		return true
	var local: Dictionary = condition.duplicate(true)
	local.erase("facts")
	return Story.matches(local, state.flags, state.relations, state.options, {})

func _resolve_next(entry: Dictionary, state: Dictionary) -> String:
	for rule in entry.get("next", []):
		if _condition_ok(rule.get("if", {}), state):
			return str(rule.get("to", ""))
	return ""

func _symbolic_ending(route: String, state: Dictionary) -> String:
	var candidates: Array = []
	for ending in world.data.story.get("endings", []):
		if str(ending.get("route", "")) != route:
			continue
		if _condition_ok(ending.get("condition", {}), state):
			candidates.append(ending)
	if candidates.is_empty():
		for ending in world.data.story.get("endings", []):
			if str(ending.get("route", "")) == route and str(ending.get("kind", "")) == "quiet":
				candidates.append(ending)
	if candidates.is_empty():
		return ""
	candidates.sort_custom(func(a, b): return int(a.get("priority", 0)) > int(b.get("priority", 0)))
	return str(candidates[0].get("id", ""))

func _replay(graph: Story, route: String, path: Array) -> Story:
	var replayed: Story = Story.new(world.data.story, world.archive)
	replayed.load_routes()
	replayed.start_route(route, world.archive)
	for step in path:
		var chapter_id := str(step.get("chapter", ""))
		replayed.begin(chapter_id)
		replayed.finish_chapter(chapter_id, {"ally_alive": true})
		replayed.choose(chapter_id, str(step.get("option", "")), {"ally_alive": true})
	return replayed

func _fresh_route(graph: Story, route: String) -> Story:
	var fresh: Story = Story.new(world.data.story, world.archive)
	fresh.load_routes()
	fresh.start_route(route, world.archive)
	return fresh

## 回放后仍不满足的章节条件选项：注入前置旗标并登记，避免“跳到了却看不到分支”。
func _inject_missing_prerequisites(chapter_id: String) -> void:
	var graph: Story = world.story
	var entry: Dictionary = graph.chapter(chapter_id)
	var missing: Array[String] = []
	for option in entry.get("choice", {}).get("options", []):
		if graph.test(option.get("if", {})):
			continue
		for id in Story.as_list((option.get("if", {}) as Dictionary).get("flags", [])):
			if not graph.flags.get(str(id), false):
				missing.append(str(id))
		for id in Story.as_list((option.get("if", {}) as Dictionary).get("flags_any", [])):
			missing.append(str(id))
	_probe_echo_variants(entry, missing)
	for id in missing:
		if graph.flags.has(id):
			graph.apply([{"flag": id}])
			if not id in injected_flags:
				injected_flags.append(id)

## 变体里引用到的回响旗标也一并提示（不默认注入，除非确实缺条件）。
func _probe_echo_variants(entry: Dictionary, missing: Array[String]) -> void:
	for variant in entry.get("variants", []):
		for id in Story.as_list((variant.get("if", {}) as Dictionary).get("flags", [])):
			if str(id).begins_with("echo_") and not world.story.flags.get(str(id), false):
				missing.append(str(id))

func _injected_suffix() -> String:
	if injected_flags.is_empty():
		return ""
	return " · 注入前置：" + "、".join(injected_flags)

func _ending_flags(ending_id: String) -> Array[String]:
	var result: Array[String] = []
	for ending in world.data.story.get("endings", []):
		if str(ending.get("id", "")) != ending_id:
			continue
		for id in Story.as_list((ending.get("condition", {}) as Dictionary).get("flags", [])):
			result.append(str(id))
		for id in Story.as_list((ending.get("condition", {}) as Dictionary).get("flags_any", [])):
			result.append(str(id))
			break
	return result

func _character_index(route: String) -> int:
	for i in range(world.data.characters.size()):
		if str(world.data.characters[i].id) == route:
			return i
	return 0

func _graph() -> Story:
	var graph: Story = Story.new(world.data.story, null)
	graph.load_routes()
	return graph

## 跳转前的统一清理：退出调试遮罩、终止转场/对话/面板、清空战斗与音频转场。
func _prepare_jump() -> void:
	world.leave_debug_overlay()
	world.ui.cancel_transient()
	world.clear_combat()
	world.audio.play_music("ambient")

func _release_transient() -> void:
	world.ui.cancel_transient()

func _force_clear_chapter() -> void:
	var mission: Dictionary = world.chapter_mission
	match str(mission.get("kind", "")):
		"purge":
			world.director.kills = int(mission.get("kills", 0))
		"duel":
			world.director.mark_target_down()
		_:
			world.director.elapsed = float(mission.get("duration", 0.0))
			world.director.kills = int(mission.get("kills", 0))
	world.director.tick(0.01)
	# v0.5 起一章有 6 幕：只看当前幕推一次会停在第一幕。
	# 调试动作的目的是"一键看到结算"，所以这里逐幕推完（含休整、升级与守卫）。
	for i in range(32):
		if world.state in ["intermission", "lost", "won", "ending", "menu"]:
			return
		if world.state == "rest":
			world.choose_rest(-1)
			continue
		if world.state == "upgrade":
			world.choose_upgrade(0)
			continue
		if world.state != "playing":
			return
		if world.director.act_kind() == "duel":
			world.director.mark_target_down()
		else:
			world.director.act_elapsed = 99999.0
			world.director.kills = 999
			world.director.spawn_timer = 99.0
			world.director.chronicle_tick()
		for j in range(6):
			if world.state != "playing" or not is_instance_valid(world.warden):
				break
			world.on_enemy_died(world.warden)
			world.director.chronicle_tick()

func _force_fail_chapter() -> void:
	if is_instance_valid(world.beacon) and world.beacon.hp > 0.0:
		world.beacon.take_damage(999999.0)
		return
	if world.director.is_chronicle():
		world.on_mission_failed("调试：强制判定本章失败")
	else:
		world.player.take_damage(999999.0)

# ---------------------------------------------------------------- 重置

func reset_run() -> String:
	world.leave_debug_overlay()
	world.ui.cancel_transient()
	var mode: String = str(world.director.difficulty)
	world.selected_difficulty = mode
	world.start_run(mode)
	note("重置本局状态：重新开始当前模式（沙盒内）")
	return last_result

func reset_sandbox() -> String:
	var removed := 0
	for path in sandbox_paths():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			removed += 1
	sandbox_archive = Archive.new(Storage.path("debug-sandbox-story.cfg"))
	sandbox_achievements = Achievements.new(world.data.achievements, Storage.path("debug-sandbox-achievements.cfg"))
	if session_active:
		world.archive = sandbox_archive
		world.achievements = sandbox_achievements
	note("重置调试沙盒：删除 %d 个沙盒文件，真实进度不受影响" % removed)
	return last_result

## 真实进度清空前的可恢复备份；返回备份信息（路径 + 时间戳）。
func backup_real_progress() -> Dictionary:
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace(" ", "_")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BACKUP_DIR))
	var saved: Array[String] = []
	for pair in [["story", str(real_archive.save_path)], ["achievements", str(real_achievements.save_path)]]:
		if not FileAccess.file_exists(pair[1]):
			continue
		var target := "%s/%s-%s.cfg" % [BACKUP_DIR, stamp, pair[0]]
		var error := DirAccess.copy_absolute(ProjectSettings.globalize_path(pair[1]), ProjectSettings.globalize_path(target))
		if error == OK:
			saved.append(target)
	return {"stamp": stamp, "files": saved}

func list_backups() -> Array[String]:
	var result: Array[String] = []
	var dir := DirAccess.open(BACKUP_DIR)
	if dir == null:
		return result
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir() and name.ends_with(".cfg"):
			result.append(BACKUP_DIR + "/" + name)
		name = dir.get_next()
	dir.list_dir_end()
	result.sort()
	return result

## 测试进程的额外保护：用 `--script` 跑自动化时，禁止重置默认真实路径。
## 存在的理由：调试测试如果忘了把真实系统指向临时文件，就会清掉开发者的真实进度；
## 真实玩家直接运行游戏时不会带 --script，因此这条保护不会影响正常功能。
func _test_guard(path: String) -> bool:
	var under_script := false
	for arg in OS.get_cmdline_args():
		if str(arg).begins_with("--script"):
			under_script = true
			break
	if not under_script:
		return true
	if path in ["user://story.cfg", "user://achievements.cfg", Storage.path("story.cfg"), Storage.path("achievements.cfg")]:
		note("已阻止：自动化测试不允许重置默认真实存档路径（" + path + "），请改用临时路径")
		return false
	return true

## 危险操作：备份后清空真实进度；只能由界面在二次确认后调用。
func clear_real_progress() -> String:
	for pair in [real_archive.save_path, real_achievements.save_path]:
		if not _test_guard(str(pair)):
			return last_result
	var backup := backup_real_progress()
	var cleared := 0
	for pair in [["story", str(real_archive.save_path)], ["achievements", str(real_achievements.save_path)]]:
		if FileAccess.file_exists(pair[1]):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(pair[1]))
			cleared += 1
	real_archive = Archive.new(str(real_archive.save_path))
	real_achievements = Achievements.new(world.data.achievements, str(real_achievements.save_path))
	if not session_active:
		world.archive = real_archive
		world.achievements = real_achievements
		world.story = Story.new(world.data.story, real_archive)
		world.story.load_routes()
	note("已重置真实进度：清空 %d 个档案；备份 %d 份 → %s" % [cleared, backup.files.size(), ", ".join(backup.files) if not backup.files.is_empty() else "（没有可备份的文件）"])
	return last_result

## 从最近一次备份恢复真实进度。
func restore_latest_backup() -> String:
	var backups := list_backups()
	if backups.is_empty():
		note("没有可恢复的备份")
		return last_result
	var restored: Array[String] = []
	for path in backups:
		var base := path.get_file()
		var target := ""
		if "story" in base:
			target = str(real_archive.save_path)
		elif "achievements" in base:
			target = str(real_achievements.save_path)
		if target == "":
			continue
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(target)) == OK:
			restored.append(base)
	real_archive = Archive.new(str(real_archive.save_path))
	real_achievements = Achievements.new(world.data.achievements, str(real_achievements.save_path))
	if not session_active:
		world.archive = real_archive
		world.achievements = real_achievements
	note("从备份恢复真实进度：%s" % (", ".join(restored) if not restored.is_empty() else "没有匹配的备份"))
	return last_result

# ---------------------------------------------------------------- 查看

func real_progress_summary() -> Dictionary:
	return {
		"memories": real_archive.memories.size(),
		"endings": real_archive.endings.size(),
		"echoes": real_archive.echo_count(),
		"victories": real_archive.victories,
		"best_cycle": real_archive.best_cycle,
		"achievements": "%d/%d" % [real_achievements.totals().unlocked, real_achievements.totals().total],
		"story_path": str(real_archive.save_path),
		"achievements_path": str(real_achievements.save_path),
		"backups": list_backups().size()
	}

func sandbox_progress_summary() -> Dictionary:
	if sandbox_archive == null:
		return {"memories": 0, "endings": 0, "echoes": 0, "victories": 0, "best_cycle": 0, "achievements": "0/%d" % world.data.achievements.achievements.size(), "story_path": SANDBOX_ARCHIVE, "achievements_path": SANDBOX_ACHIEVEMENTS, "backups": 0}
	return {
		"memories": sandbox_archive.memories.size(),
		"endings": sandbox_archive.endings.size(),
		"echoes": sandbox_archive.echo_count(),
		"victories": sandbox_archive.victories,
		"best_cycle": sandbox_archive.best_cycle,
		"achievements": "%d/%d" % [sandbox_achievements.totals().unlocked, sandbox_achievements.totals().total],
		"story_path": SANDBOX_ARCHIVE,
		"achievements_path": SANDBOX_ACHIEVEMENTS,
		"backups": 0
	}

## 调试动作清单：界面按这个数据生成按钮，新增动作只需要改这里。
static func combat_actions() -> Array:
	return [
		{"id": "heal_full", "name": "满生命", "detail": "生命回满，用于对比低生命反馈"},
		{"id": "low_health", "name": "低生命 18%", "detail": "触发低生命边缘微光"},
		{"id": "level5", "name": "等级与面板提升", "detail": "等级 5、伤害与生命提升"},
		{"id": "level_up_panel", "name": "打开升级三选一", "detail": "检查升级面板与冻结"},
		{"id": "relic_offer", "name": "打开遗物三选一", "detail": "检查遗物面板"},
		{"id": "shop", "name": "行商（+50 灰币）", "detail": "检查补给购买"},
		{"id": "elite", "name": "生成一名精英", "detail": "检查精英演出"},
		{"id": "boss", "name": "召唤守卫 / Boss", "detail": "当前章节或本幕的守卫"},
		{"id": "wave", "name": "一波 6 只敌人", "detail": "检查波次与容器上限"},
		{"id": "hazard", "name": "投放 3 处落焰", "detail": "检查落焰预警与结算"},
		{"id": "blackout", "name": "黑场 6 秒", "detail": "炼狱视野收紧的调试入口"},
		{"id": "supplies", "name": "补给各 +3", "detail": "回复药/护盾符/爆燃瓶"},
		{"id": "ally_down", "name": "同伴倒下", "detail": "检查同行者阵亡与旗标"},
		{"id": "kill_all", "name": "清空场上敌人", "detail": "只清敌人，保留场地对象"},
		{"id": "clear_chapter", "name": "立即完成本章", "detail": "按目标类型结算（肃清/守灯/决斗/生存）"},
		{"id": "fail_chapter", "name": "强制本章失败", "detail": "检查失败面板与重燃本章"},
		{"id": "time_skip", "name": "章节计时 +20 秒", "detail": "推进节奏"},
		{"id": "cooldowns", "name": "冲刺与技能就绪", "detail": "清空冷却"}
	]

static func combat_action_label(action_id: String) -> String:
	for entry in combat_actions():
		if str(entry.id) == action_id:
			return str(entry.name)
	return action_id
