# 代码手册 · 卷 1：主控制器 main.gd

> **自动生成，请勿手改。** 由 `python3 -m tools.docsite.codemanual` 从当前源码提取。
> 生成时间：2026-10-03T01:05:40+08:00 ｜ 基线提交：`07796db`（**有未提交改动**，本手册反映的是工作树内容。）
>
> 重新生成：`python3 tools/serve_docs.py --build`

`scripts/main.gd` 是**主协调器**，不是游戏逻辑本身。文件头注释写明它的边界：

> 主协调器：生命周期、状态流转、系统连接。不实现具体敌人攻击或绘图。

因此这一卷里绝大多数函数是**编排类**函数：读别的系统的状态、按顺序调用它们、或把状态翻译成界面。真正的算法在 `scripts/systems/` 与 `scripts/actors/` 里。

`_ready()`按固定顺序装配全部系统，`simulate(dt)`是唯一的玩法推进点；两者是本文件最需要先读的入口；精确行号见本页生成索引。

## 怎么读这一卷

每个函数固定给出十项：位置、用途、参数、返回值、调用时机、静态调用方、
关键算法与控制流、状态变化、边界条件、相关测试。其中：

- **用途**取自源码中紧邻函数定义的注释块。**源码没写注释的，这里如实写"源码未写注释"**，
  不代为编造。
- **静态调用方**来自全仓库文本匹配，**无法区分同名不同接收者的函数**。
  这是已知的度量缺陷（项目自己的 D-18 记录过同类错误），因此调用关系**必须点进源码确认**。
- **状态变化**只列出"写入了哪些本文件成员变量"，不声称写入了什么值。

---

本卷覆盖 **1** 个文件、**166** 个函数。

---

## `scripts/main.gd`

**系统归属**：主控制器 ｜ **行数**：2720 ｜ **函数**：166

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/difficulty.json`、`data/items.json`、`data/run_quickstart.json`、`data/spawns.json`、`data/stages.json`

**依赖的脚本**：`scripts/actors/actor_base.gd`、`scripts/actors/ally.gd`、`scripts/actors/enemies/archer.gd`、`scripts/actors/enemies/bomber.gd`、`scripts/actors/enemies/boss.gd`、`scripts/actors/enemies/brute.gd`、`scripts/actors/enemies/caster.gd`、`scripts/actors/enemies/chapter_boss.gd`、`scripts/actors/enemies/charger.gd`、`scripts/actors/enemies/chaser.gd`、`scripts/actors/enemies/sentinel.gd`、`scripts/actors/enemies/summoner.gd`、`scripts/actors/player.gd`、`scripts/systems/achievement_system.gd`、`scripts/systems/altar.gd`、`scripts/systems/arena_view.gd`、`scripts/systems/audio_cues.gd`、`scripts/systems/audio_system.gd`、`scripts/systems/backpack_system.gd`、`scripts/systems/beacon.gd`、`scripts/systems/campaign_balance.gd`、`scripts/systems/campaign_world.gd`、`scripts/systems/cargo_system.gd`、`scripts/systems/character_kit.gd`、`scripts/systems/charged_attack.gd`、`scripts/systems/combat_system.gd`、`scripts/systems/debug_director.gd`、`scripts/systems/depth_view.gd`、`scripts/systems/developer_tools.gd`、`scripts/systems/difficulty_curve.gd`、`scripts/systems/discovery_archive.gd`、`scripts/systems/effects_system.gd`、`scripts/systems/encounter_system.gd`、`scripts/systems/expedition_system.gd`、`scripts/systems/experience_gems.gd`、`scripts/systems/game_data.gd`、`scripts/systems/ground_light.gd`、`scripts/systems/item_system.gd`、`scripts/systems/keymap_text.gd`、`scripts/systems/lamp_chain.gd`、`scripts/systems/map_theme.gd`、`scripts/systems/oath_bell.gd`、`scripts/systems/player_storage.gd`、`scripts/systems/recovery_budget.gd`、`scripts/systems/rest_system.gd`、`scripts/systems/run_inventory.gd`、`scripts/systems/run_metrics.gd`、`scripts/systems/run_save.gd`、`scripts/systems/runtime_budget.gd`、`scripts/systems/runtime_diagnostics.gd`、`scripts/systems/spatial_grid.gd`、`scripts/systems/spawn_director.gd`、`scripts/systems/stage_director.gd`、`scripts/systems/story_archive.gd`、`scripts/systems/story_graph.gd`、`scripts/systems/tutorial_state.gd`、`scripts/systems/upgrade_system.gd`、`scripts/systems/vision_system.gd`、`scripts/systems/ward_link.gd`、`scripts/systems/weapon_system.gd`、`scripts/ui/battlefield_clip.gd`、`scripts/ui/character_sheet.gd`、`scripts/ui/equipment_page.gd`、`scripts/ui/game_ui.gd`、`scripts/ui/hud_layer.gd`


### 函数清单

#### `hard_enemy_cap`

- **位置**：`scripts/main.gd:71`（成员函数，函数体 3 行）
- **用途**：本局的硬上限。敌人数量是性能护栏，不是难度旋钮——这个函数只让**长夜纪事** 拿到 swarm 加成，其它模式仍严格等于 HARD_ENEMY_CAP。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 73 行 `return HARD_ENEMY_CAP`；第 74 行 `return HARD_ENEMY_CAP + curve.swarm_hard_cap_bonus()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`spawn_wave`（scripts/main.gd:2050）、`snapshot`（scripts/systems/run_metrics.gd:246）、`run`（tests/hotpath_profile_v012.gd:7）、`run`（tests/markers_v012.gd:14） 等 9 处
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`swarm_hard_cap_bonus`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/hotpath_profile_v012.gd`、`tests/markers_v012.gd`、`tests/metrics.gd`、`tests/readability_perf_v010.gd`

#### `threat_count`

- **位置**：`scripts/main.gd:82`（成员函数，函数体 6 行）
- **用途**：软上限闸门（v0.6.0 分层）：`act.cap` 从此只约束**威胁单位**。  为什么改口径：一个总上限下，廉价小怪与远程/爆燃会互相挤占—— 要么小怪把预警单位挤掉（屏幕变糊），要么小怪自己进不来（"后期加不了怪"）。 拆开之后小怪由 swarm 预算单独供，`act.cap` 的语义变窄也更可解释： 「同一时刻最多有几种需要你读预警的敌人」。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 88 行 `return total`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）
- **关键算法/控制流**：2 个分支判断；调用 `role_counts`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_ready`

- **位置**：`scripts/main.gd:222`（成员函数，函数体 132 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 225 行 `return`；第 231 行 `return`
- **调用时机**：节点进入场景树后由引擎调用一次
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：16 个分支判断；调用 `is_editor_hint`、`queue_redraw`、`get_tree`、`prepare`、`push_error`、`quit`、`metadata`、`get`、`domain`、`developer_enabled` 等 50 个
- **状态变化**：`version`、`developer_tools`、`discovery`、`data`、`selected_mode`、`inventory`、`archive`、`achievements`、`tutorial`、`rests`、`encounters`、`combat`、`curve`、`recovery`、`metrics`、`director`、`upgrades`、`grid`、`spawner`、`kit`、`items`、`ward`、`map_theme`、`story`、`view`、`depth_ground`、`depth_view`、`ground_light`、`actors`、`effects`、`battlefield_clip`、`audio`、`vision`、`ui`、`debug`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `load_portraits`

- **位置**：`scripts/main.gd:361`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：4 个分支判断；调用 `exists`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `speaker_info`

- **位置**：`scripts/main.gd:376`（成员函数，函数体 3 行）
- **用途**：说话人信息层的查询入口：数据在 story.json 的 speakers 表里，界面层不写死角色表。
- **参数**：`name`：String
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 378 行 `return story.speaker_info(name)`；第 379 行 `return {}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_apply_speaker`（scripts/ui/dialogue_layer.gd:291）、`speaker_line`（scripts/ui/game_ui.gd:501）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `setup_inputs`

- **位置**：`scripts/main.gd:381`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：6 个分支判断；调用 `has_action`、`add_action`、`new`、`action_has_event`、`action_add_event`、`action_get_events`、`is_empty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `create_player`

- **位置**：`scripts/main.gd:397`（成员函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`start_run`（scripts/main.gd:774）
- **关键算法/控制流**：2 个分支判断；调用 `is_instance_valid`、`remove_child`、`queue_free`、`new`、`setup`、`get`、`apply_character`、`mode_id`、`duplicate`、`get_center` 等 12 个
- **状态变化**：`player`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `heal_gate`

- **位置**：`scripts/main.gd:420`（成员函数，函数体 3 行）
- **用途**：恢复预算的入口。  只在长夜纪事生效：旧三幕 / 猎场 / 无尽保持 v0.5.0 的恢复手感不变 （与"曲线只服务长夜纪事"是同一条取舍，避免新增规则改掉已验证的旧模式）。 预算未装配或本章没有幕（退化成一幕）时也直接放行。
- **参数**：`amount`：float
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 422 行 `return amount`；第 423 行 `return recovery.request(amount * (.75 if depth_enabled and weapons.owns("cold_blood") else 1.0))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `health_gate_active`、`request`、`owns`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `health_gate_active`

- **位置**：`scripts/main.gd:426`（成员函数，函数体 1 行）
- **用途**：恢复预算此刻是否生效。守卫条件集中在这里，避免"界面按 A 判断、结算按 B 判断"。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 427 行 `return recovery != null and recovery.enabled and director.is_chronicle()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`heal_gate`（scripts/main.gd:420）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 `is_chronicle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `clear_combat`

- **位置**：`scripts/main.gd:430`（成员函数，函数体 42 行）
- **用途**：清理战斗对象：敌人、弹丸、场地、同行者、灯芯与守卫引用一起回收，避免跨章残留。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`start_run`（scripts/main.gd:774）、`begin_chapter`（scripts/main.gd:835）、`begin_stage`（scripts/main.gd:1545）、`_prepare_jump`（scripts/systems/debug_director.gd:431） 等 14 处
- **关键算法/控制流**：10 个分支判断；调用 `clear_field`、`remove_child`、`queue_free`、`clear`、`is_instance_valid`、`append_array`、`nodes`、`append`、`get_parent`、`clear_marks` 等 13 个
- **状态变化**：`ally`、`beacon`、`warden`、`duel_target`、`lamp_chain`、`oath_bell`、`altar`、`resonance_active`、`ally_order`、`ally_guard_kind`、`ally_guard_used`、`blackout`、`blackout_used`、`beacon_damaged`、`hazard_timer`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/capture.gd`、`tests/difficulty.gd`、`tests/expansion.gd`、`tests/smoke.gd`

#### `mode_id`

- **位置**：`scripts/main.gd:476`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 477 行 `return str(data.modes[clampi(selected_mode, 0, data.modes.size() - 1)].id)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`achieve`（scripts/main.gd:1517）、`run`（tests/player_feedback.gd:19）
- **关键算法/控制流**：0 个分支判断；调用 `clampi`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/player_feedback.gd`

#### `mode_name`

- **位置**：`scripts/main.gd:479`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 480 行 `return str(data.modes[clampi(selected_mode, 0, data.modes.size() - 1)].name)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`jump_legacy`（scripts/systems/debug_director.gd:147）、`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：0 个分支判断；调用 `clampi`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `character_id`

- **位置**：`scripts/main.gd:482`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 483 行 `return str(data.characters[clampi(selected_character, 0, data.characters.size() - 1)].id)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`show_map`（scripts/main.gd:594）、`start_run`（scripts/main.gd:774）、`start_chronicle`（scripts/main.gd:819）、`begin_chapter`（scripts/main.gd:835） 等 11 处
- **关键算法/控制流**：0 个分支判断；调用 `clampi`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `show_menu`

- **位置**：`scripts/main.gd:485`（成员函数，函数体 37 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`acknowledge_update`（scripts/main.gd:569）、`select_character`（scripts/main.gd:576）、`select_mode`（scripts/main.gd:580）、`select_difficulty`（scripts/main.gd:584） 等 23 处
- **关键算法/控制流**：4 个分支判断；调用 `save`、`set_difficulty`、`play_music`、`clear_combat`、`hide`、`cancel_transient`、`hide_map`、`display`、`hero_layout`、`exists` 等 21 个
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/debug.gd`

#### `show_mode_guide`

- **位置**：`scripts/main.gd:524`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/player_feedback.gd:19）
- **关键算法/控制流**：1 个分支判断；调用 `display`、`mode_index`、`section`、`label`、`button`、`bind`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/player_feedback.gd`

#### `show_menu_records`

- **位置**：`scripts/main.gd:535`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `display`、`totals`、`button`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `route_progress_text`

- **位置**：`scripts/main.gd:545`（成员函数，函数体 13 行）
- **用途**：首页摘要：本机档案里的路线进度、结局与回响，不用打开二级菜单。
- **参数**：`route_id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 558 行 `return "长夜纪事 %d/%d 章 · 已见结局 %d/%d" % [seen, total, ending_seen, ending_total]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`show_codex`（scripts/main.gd:657）、`build_route_rows`（scripts/ui/debug_sidebar.gd:268）
- **关键算法/控制流**：6 个分支判断；调用 `route_of`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `show_update_notice`

- **位置**：`scripts/main.gd:560`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：2 个分支判断；调用 `new`、`path`、`get_value`、`display`、`label`、`button`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `acknowledge_update`

- **位置**：`scripts/main.gd:569`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `new`、`set_value`、`save`、`path`、`push_warning`、`show_menu`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `select_character`

- **位置**：`scripts/main.gd:576`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`index`：int
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/expansion.gd:15）
- **关键算法/控制流**：0 个分支判断；调用 `clampi`、`size`、`show_menu`
- **状态变化**：`selected_character`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/expansion.gd`

#### `select_mode`

- **位置**：`scripts/main.gd:580`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`index`：int
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/player_feedback.gd:19）
- **关键算法/控制流**：0 个分支判断；调用 `clampi`、`size`、`show_menu`
- **状态变化**：`selected_mode`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/player_feedback.gd`

#### `select_difficulty`

- **位置**：`scripts/main.gd:584`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`index`：int
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `clampi`、`show_menu`
- **状态变化**：`selected_difficulty`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `remember_overlay`

- **位置**：`scripts/main.gd:589`（成员函数，函数体 2 行）
- **用途**：打开遮罩前记下"回来时要重建哪个界面"。遮罩自身互相跳转时不覆盖恢复点。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_map`（scripts/main.gd:594）、`show_achievements`（scripts/main.gd:646）、`show_chapter_briefing`（scripts/main.gd:964）、`show_help`（scripts/main.gd:987）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`overlay_return`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `show_map`

- **位置**：`scripts/main.gd:594`（成员函数，函数体 5 行）
- **用途**：章节图需要本局状态；从菜单打开时先建立一张只读的临时图，不改变本局进度。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/campaign_flow_v08.gd:12）、`run`（tests/capture.gd:21）、`run`（tests/features_v010_shots.gd:14）、`run`（tests/features_v09_shots.gd:12） 等 8 处
- **关键算法/控制流**：1 个分支判断；调用 `remember_overlay`、`character_id`、`hide`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/features_v010_shots.gd`、`tests/features_v09_shots.gd`

#### `close_map`

- **位置**：`scripts/main.gd:601`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/capture.gd:21）、`open_and_close_map`（tests/overlay.gd:124）、`run`（tests/overlay.gd:137）、`run`（tests/story.gd:58）、`run`（tests/v041_shots.gd:30）
- **关键算法/控制流**：0 个分支判断；调用 `hide_map`、`restore_overlay`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/capture.gd`、`tests/overlay.gd`、`tests/story.gd`、`tests/v041_shots.gd`

#### `restore_overlay`

- **位置**：`scripts/main.gd:607`（成员函数，函数体 19 行）
- **用途**：遮罩关闭后的统一恢复：每个 state 都必须有明确的重建路径， 不允许出现"章节图关了、原界面也没回来"的空白页（用户报告的卡死）。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`close_map`（scripts/main.gd:601）、`show_achievements`（scripts/main.gd:646）、`show_chapter_briefing`（scripts/main.gd:964）、`show_help`（scripts/main.gd:987）、`run`（tests/campaign_flow_v08.gd:12） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `open`、`render_choice`、`open_pause_menu`、`show_build`、`show_shop`、`reopen_relic`、`reopen_upgrade`、`reopen_choice`、`render_result`、`render_ending` 等 13 个
- **状态变化**：`overlay_return`、`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/interwoven.gd`

#### `open_pause_menu`

- **位置**：`scripts/main.gd:630`（成员函数，函数体 14 行）
- **用途**：独立成就页面：分类筛选、滚动、键鼠操作、返回；打开期间战斗冻结（simulate 只在 playing 执行）。 暂停菜单：战斗冻结（simulate 只在 playing 执行），面板由这里统一构建。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`handle_action_input`（scripts/main.gd:1638）、`restore_impl`（scripts/systems/run_save.gd:138）、`close`（scripts/ui/equipment_page.gd:17）、`run`（tests/achievements.gd:20） 等 14 处
- **关键算法/控制流**：2 个分支判断；调用 `display`、`button`、`bind`、`briefing_texts`、`is_empty`、`show_chapter_briefing`、`show_help`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/debug.gd`、`tests/difficulty.gd`、`tests/field.gd`

#### `show_achievements`

- **位置**：`scripts/main.gd:646`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open_achievements`（scripts/ui/debug_sidebar.gd:380）、`run`（tests/achievements.gd:20）、`run`（tests/capture.gd:21）、`run`（tests/dialogue_ui.gd:131）、`run`（tests/overlay.gd:137）
- **关键算法/控制流**：1 个分支判断；调用 `remember_overlay`、`hide_achievements`、`restore_overlay`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/capture.gd`、`tests/dialogue_ui.gd`、`tests/overlay.gd`

#### `close_achievements`

- **位置**：`scripts/main.gd:654`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/capture.gd:21）
- **关键算法/控制流**：0 个分支判断；调用 `hide_achievements`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/capture.gd`

#### `show_codex`

- **位置**：`scripts/main.gd:657`（成员函数，函数体 52 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：14 个分支判断；调用 `route_progress_text`、`route_of`、`title_of`、`get`、`flag_persists`、`bool`、`flag_label`、`flag_desc`、`briefing_texts`、`is_empty` 等 18 个
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/tutorial.gd`

#### `show_settings`

- **位置**：`scripts/main.gd:711`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`toggle_mute`（scripts/main.gd:738）、`toggle_effects`（scripts/main.gd:742）、`run`（tests/dialogue_ui.gd:131）、`capture`（tests/smoke.gd:209） 等 6 处
- **关键算法/控制流**：2 个分支判断；调用 `display`、`slider`、`bind`、`button`、`show_help`、`developer_enabled`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/dialogue_ui.gd`、`tests/smoke.gd`、`tests/tutorial.gd`

#### `show_credits`

- **位置**：`scripts/main.gd:727`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `display`、`get_file_as_string`、`get_license_text`、`stringify`、`get_copyright_info`、`get_license_info`、`document`、`button`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `toggle_mute`

- **位置**：`scripts/main.gd:738`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `set_muted`、`show_settings`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `toggle_effects`

- **位置**：`scripts/main.gd:742`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `show_settings`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `launch_run`

- **位置**：`scripts/main.gd:748`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restart_run`（scripts/main.gd:830）、`run`（tests/expansion.gd:15）、`capture`（tests/expansion.gd:415）、`run`（tests/features_v010.gd:13）、`run`（tests/features_v010_shots.gd:14）
- **关键算法/控制流**：3 个分支判断；调用 `briefing_open`、`get`、`parse_string`、`get_file_as_string`、`duplicate`、`replace`、`label_for`、`hide`、`open`、`start_run`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/expansion.gd`、`tests/features_v010.gd`、`tests/features_v010_shots.gd`

#### `start_run`

- **位置**：`scripts/main.gd:774`（成员函数，函数体 41 行）
- **用途**：`seed_override` 非 0 时用它固定本局的随机源。  **为什么种子要做成参数，而不是让调用方在 `start_run()` 之后自己设**： `rng.randomize()` 在本函数**内部**，而且紧接着下一段就执行 `metrics.seed_value = int(rng.seed)`——从外面设，只会覆盖它之后的部分， 让"记录下来的种子"和"这一局真正用的种子"对不上，复盘时照着 seed_value 重跑也复现不了。  事故 **BAL-016**：三个套件把 `game.rng.seed = X` 写在 `start_run()` **之前**， 被这里的 `randomize()` 冲掉——固定种子成了空操作，而且**看不出来**： 套件照样通过，只是不再可复现。`tests/difficulty.gd` 的确定性小节是它的回归。
- **参数**：`mode`：String（默认 `"story"`）、`seed_override`：int（默认 `0`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`launch_run`（scripts/main.gd:748）、`jump_legacy`（scripts/systems/debug_director.gd:147）、`run_combat_action`（scripts/systems/debug_director.gd:159）、`reset_run`（scripts/systems/debug_director.gd:488）、`execute`（scripts/systems/developer_tools.gd:24） 等 60 处
- **关键算法/控制流**：3 个分支判断；调用 `retire`、`clear_combat`、`create_player`、`new`、`clear`、`setup`、`randomize`、`mode_id`、`character_id`、`duplicate` 等 17 个
- **状态变化**：`inventory`、`shop_return_state`、`depth_enabled`、`kills`、`elapsed`、`gem_timer`、`next_stage`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/campaign_perf_v08.gd`

#### `start_chronicle`

- **位置**：`scripts/main.gd:819`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_run`（scripts/main.gd:774）
- **关键算法/控制流**：0 个分支判断；调用 `character_id`、`start_route`、`achieve`、`begin_chapter`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `restart_chronicle`

- **位置**：`scripts/main.gd:826`（成员函数，函数体 1 行）
- **用途**：结局页重新走一局时，连同构筑、章节任务缓存与局内统计一起重置。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/achievements.gd:20）
- **关键算法/控制流**：0 个分支判断；调用 `restart_run`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/achievements.gd`

#### `restart_run`

- **位置**：`scripts/main.gd:830`（成员函数，函数体 2 行）
- **用途**：面向玩家的新局入口：重开也先显示图文，start_run只负责实际创建本局。
- **参数**：`difficulty`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restart_chronicle`（scripts/main.gd:826）、`restart_chapter`（scripts/main.gd:1224）
- **关键算法/控制流**：0 个分支判断；调用 `launch_run`
- **状态变化**：`selected_difficulty`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `begin_chapter`

- **位置**：`scripts/main.gd:835`（成员函数，函数体 47 行）
- **用途**：章节开始：解析任务（含条件变体与上一章抉择的战场修正）、布置场上对象、播放章节卡与对话。
- **参数**：`chapter_id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_chronicle`（scripts/main.gd:819）、`restart_chapter`（scripts/main.gd:1224）、`advance_story`（scripts/main.gd:1297）、`jump_chapter`（scripts/systems/debug_director.gd:89）、`restore_impl`（scripts/systems/run_save.gd:138） 等 36 处
- **关键算法/控制流**：8 个分支判断；调用 `clear_combat`、`show`、`begin`、`has`、`duplicate`、`mission_for`、`position_of`、`get`、`set_mission`、`get_center` 等 26 个
- **状态变化**：`chapter_mission`、`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/campaign_ttk_v08.gd`

#### `briefing_data`

- **位置**：`scripts/main.gd:888`（成员函数，函数体 5 行）
- **用途**：机制说明按"目标类型"取：守灯 / 决斗 / 推进 / 肃清各一份， 每章的具体数值（灯芯生命、时长、目标名）在运行时替换进去。
- **参数**：`source`：Dictionary（默认 `{}`）
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 892 行 `return {}`；第 893 行 `return (data.briefings.get("briefings", {}) as Dictionary).get(kind, {})`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`briefing_texts`（scripts/main.gd:903）、`briefing_card_hint`（scripts/main.gd:936）、`tutorial_hint`（scripts/main.gd:1011）
- **关键算法/控制流**：1 个分支判断；调用 `is_empty`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `briefing_key`

- **位置**：`scripts/main.gd:895`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Dictionary（默认 `{}`）
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 897 行 `return "briefing:" + str(mission.get("kind", ""))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open_chapter_briefing`（scripts/main.gd:940）、`show_chapter_briefing`（scripts/main.gd:964）
- **关键算法/控制流**：0 个分支判断；调用 `is_empty`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `briefing_texts`

- **位置**：`scripts/main.gd:903`（成员函数，函数体 30 行）
- **用途**：把 {beacon_name} / {beacon_hp} / {duration} / {target} 换成该章节的真实数值。 说明里的规则必须与代码一致，所以数值不能写死在文案里。 kind_override：人物手记之类的"没有当前章节"的场景用它指定要展示哪一类说明， 数值走缺省（灯链参数仍取自代码常量与 data 缺省值，不会印出占位符）。
- **参数**：`source`：Dictionary（默认 `{}`）、`kind_override`：String（默认 `""`）
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 909 行 `return {}`；第 933 行 `return {"title": str(entry.get("title", "")), "subtitle": str(entry.get("subtitle", "")), "sections": sections}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open_pause_menu`（scripts/main.gd:630）、`show_codex`（scripts/main.gd:657）、`open_chapter_briefing`（scripts/main.gd:940）、`show_chapter_briefing`（scripts/main.gd:964）、`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：5 个分支判断；调用 `is_empty`、`briefing_data`、`get`、`roundi`、`replace`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/tutorial.gd`

#### `briefing_card_hint`

- **位置**：`scripts/main.gd:936`（成员函数，函数体 1 行）
- **用途**：章节卡上的一行机制摘要：每一章进场前都能看到，不依赖"第一次自動弹过"。
- **参数**：`source`：Dictionary（默认 `{}`）
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 937 行 `return str(briefing_data(source).get("card_hint", ""))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`mechanic_line`（scripts/main.gd:1458）、`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：0 个分支判断；调用 `briefing_data`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/tutorial.gd`

#### `open_chapter_briefing`

- **位置**：`scripts/main.gd:940`（成员函数，函数体 11 行）
- **用途**：进场前的图文说明：只在第一次遇到该类章节时自动弹出，之后用 H 键或暂停菜单重看。
- **参数**：`then`：Callable
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 945 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）
- **关键算法/控制流**：2 个分支判断；调用 `briefing_key`、`briefing_texts`、`is_empty`、`has_seen`、`call`、`briefing`、`get`、`mark_seen`
- **状态变化**：`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `mark_briefings_seen`

- **位置**：`scripts/main.gd:959`（成员函数，函数体 2 行）
- **用途**：测试与调试用：把机制说明标记为"已看过"，让开场序列回到"章节卡 → 对话 → 战斗"。  正式流程里只有玩家在说明页点掉"以后不再自动显示"才会写这些键；这里不是给玩家的开关。 存在的理由：说明是**首次运行专属**的遮罩，而每个隔离测试沙盒的 user:// 都是全新的， 于是所有测试都会被当成首次运行。不针对新手教程的测试用这个方法跳过它， 新手说明自身的行为由 tests/tutorial.gd 覆盖（它不调用这个方法）。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/achievements.gd:20）、`run`（tests/acts.gd:123）、`run`（tests/campaign_flow_v08.gd:12）、`run`（tests/campaign_perf_v08.gd:8）、`run`（tests/campaign_ttk_v08.gd:12） 等 48 处
- **关键算法/控制流**：1 个分支判断；调用 `get`、`mark_seen`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/campaign_perf_v08.gd`

#### `show_chapter_briefing`

- **位置**：`scripts/main.gd:964`（成员函数，函数体 16 行）
- **用途**：H 键 / 暂停菜单：随时重看本章说明。没有说明数据的章节是空操作。
- **参数**：`forced`：bool（默认 `true`）
- **返回值**：声明为 `bool`；函数体有 4 处 `return`：第 966 行 `return false`；第 970 行 `return false`；第 973 行 `return false`；第 980 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open_pause_menu`（scripts/main.gd:630）、`handle_action_input`（scripts/main.gd:1638）、`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：4 个分支判断；调用 `briefing_open`、`briefing_texts`、`is_empty`、`toast`、`briefing_key`、`has_seen`、`remember_overlay`、`briefing`、`get`、`mark_seen` 等 11 个
- **状态变化**：`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/tutorial.gd`

#### `show_help`

- **位置**：`scripts/main.gd:987`（成员函数，函数体 7 行）
- **用途**：教程 · 按键与机制速查（v0.6.0）：首页 / 设置 / 暂停 / 战斗中共用同一个入口。  打开期间 state 被切成 "help"，而 simulate() 只在 "playing" 下执行， 因此战斗、预警、冷却、场地全部停住（tests/tutorial.gd 用真实帧断言这一点）。 键位文本一律由 KeymapText 在运行时读 InputMap 生成，页面上不存在写死的键名。
- **参数**：`section_id`：String（默认 `""`）
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 989 行 `return false`；第 994 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`open_pause_menu`（scripts/main.gd:630）、`show_settings`（scripts/main.gd:711）、`handle_action_input`（scripts/main.gd:1638）、`run`（tests/tutorial.gd:124） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `help_open`、`remember_overlay`、`help`、`restore_overlay`
- **状态变化**：`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/tutorial.gd`、`tests/v060_shots.gd`

#### `close_help`

- **位置**：`scripts/main.gd:996`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`push_intro`（tests/tutorial.gd:37）、`run`（tests/tutorial.gd:124）、`run`（tests/v060_shots.gd:42）
- **关键算法/控制流**：1 个分支判断；调用 `help_open`、`skip_help`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/tutorial.gd`、`tests/v060_shots.gd`

#### `validate_tutorial_keys`

- **位置**：`scripts/main.gd:1002`（成员函数，函数体 5 行）
- **用途**：启动自检：教程里声明的每个 action 必须真的存在于 InputMap 且真的绑了键。 这条检查的意义是"说明书不可能和输入配置不一致"——写错 action 会在控制台直接报出来。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 1007 行 `return issues`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：0 个分支判断；调用 `append_array`、`validate`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/tutorial.gd`

#### `tutorial_hint`

- **位置**：`scripts/main.gd:1011`（成员函数，函数体 6 行）
- **用途**：战斗中的语境提示：同一句只提示一次，避免反复刷屏。
- **参数**：`key`：String、`text`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1015 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`damage_beacon`（scripts/main.gd:1903）、`tick`（scripts/systems/audio_cues.gd:5）、`_charge_lamp`（scripts/systems/lamp_chain.gd:84）、`_snuff_lamp`（scripts/systems/lamp_chain.gd:97）、`swap`（scripts/systems/weapon_system.gd:58） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `briefing_data`、`get`、`first_time`、`toast`、`text`、`Vector2`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `setup_mission_actors`

- **位置**：`scripts/main.gd:1020`（成员函数，函数体 28 行）
- **用途**：布置灯芯、同行者与决斗目标；这些对象只在战斗允许时 tick。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`run`（tests/field.gd:99）
- **关键算法/控制流**：8 个分支判断；调用 `is_empty`、`get`、`new`、`setup`、`Vector2`、`on_beacon_destroyed`、`add_child`、`nodes`、`text`、`Color` 等 13 个
- **状态变化**：`beacon`、`lamp_chain`、`oath_bell`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/field.gd`、`tests/metrics_probe.gd`

#### `spawn_altar`

- **位置**：`scripts/main.gd:1052`（成员函数，函数体 11 行）
- **用途**：生成余烬祭坛。位置可以写在数据里，缺省放在主灯（或场地中心）的对角线上， 保证它既不压住任务目标，也不在玩家出生点正下方。
- **参数**：`data`：Dictionary
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1054 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup_mission_actors`（scripts/main.gd:1020）
- **关键算法/控制流**：2 个分支判断；调用 `is_instance_valid`、`new`、`duplicate`、`has`、`get_center`、`Vector2`、`clamp`、`setup`、`add_child`、`toast`
- **状态变化**：`altar`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `apply_boon`

- **位置**：`scripts/main.gd:1067`（成员函数，函数体 41 行）
- **用途**：祭坛奖励的统一入口。数据里声明的键与 rest/upgrade 的效果键同名， 因此"祭坛给什么"不需要新语法，也不需要新界面。
- **参数**：`boon`：Dictionary、`source_name`：String
- **返回值**：声明为 `String`；函数体有 3 处 `return`：第 1069 行 `return ""`；第 1106 行 `return ""`；第 1108 行 `return "%s 回应：%s" % [source_name, "、".join(notes)]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_complete`（scripts/systems/altar.gd:137）
- **关键算法/控制流**：5 个分支判断；调用 `is_empty`、`append`、`roundi`、`heal`、`minf`、`maxf`、`stock`、`achieve`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_update_resonance`

- **位置**：`scripts/main.gd:1113`（成员函数，函数体 13 行）
- **用途**：灯链共鸣（场地互动）：所有次灯同时亮着时，灯区内的玩家获得一次场内增益。 只要有一盏被吹熄就立刻失效——这就是守灯章节"把灯都守住"的即时回报， 不再只是章节结算时的一次性奖励。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1116 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`run`（tests/difficulty.gd:52）、`run`（tests/v060_shots.gd:42）
- **关键算法/控制流**：4 个分支判断；调用 `is_instance_valid`、`count`、`all_lit`、`resonance_halo_multiplier`、`toast`、`ring`、`Color`、`play_sfx`
- **状态变化**：`resonance_active`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v060_shots.gd`

#### `resonance_damage_multiplier`

- **位置**：`scripts/main.gd:1129`（成员函数，函数体 3 行）
- **用途**：共鸣的伤害加成（1.02 是在残灯数 0~1 时的平滑过渡，避免"多一盏灯就跳一大截"）。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 1131 行 `return 1.0`；第 1132 行 `return 1.0 + 0.04 * float(lamp_chain.lit_count())`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hurt_enemy`（scripts/systems/combat_system.gd:39）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`、`lit_count`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `resonance_halo_multiplier`

- **位置**：`scripts/main.gd:1135`（成员函数，函数体 1 行）
- **用途**：共鸣时灯区扩大：让"守住全部次灯"直接改变走位空间。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 1136 行 `return 1.18 if resonance_active else 1.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_update_resonance`（scripts/main.gd:1113）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `setup_map_theme`

- **位置**：`scripts/main.gd:1139`（成员函数，函数体 13 行）
- **用途**：地图主题：章节/幕数据里写 `map`（id），这里只做查表与装配，机制在 MapTheme 里。
- **参数**：`source`：Dictionary
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 1143 行 `return`；第 1151 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_stage`（scripts/main.gd:1545）、`apply_act_environment`（scripts/main.gd:2074）、`run`（tests/theme_shots.gd:38）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`setup`、`active`、`toast`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/theme_shots.gd`、`tests/v040.gd`

#### `apply_map_to_player`

- **位置**：`scripts/main.gd:1155`（成员函数，函数体 7 行）
- **用途**：把地图主题的效果装配到玩家身上（速度倍率/外力/惯性）；主循环与测试共用同一条路径。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 `speed_multiplier`、`push_vector`、`wind_shield_at`、`uses_inertia`、`accel`、`friction`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/v040.gd`

#### `pressure_index`

- **位置**：`scripts/main.gd:1174`（成员函数，函数体 5 行）
- **用途**：后期压力指数（C37/C39）：章节序号（长夜纪事用章节在路线里的位置）与无尽轮次共同推进。 v0.6.0：长夜纪事的"位置"改由剧情图自己解析（`story.position_of`）， 不再用 `story.order.find(id) % 7`——后者依赖"每条路线恰好 7 章且连续存放"， 任何一条路线加到第 8 章就会静默错位，而且是**往低报**（后期被当成前期）。 同时它把同一章的两个分支算成不同位置（lan_4_together=3、lan_4_alone=4）， 现在两条分支共享同一个位置，难度只由剧情进度决定，不由走哪条分支决定。 返回值同时被 data/spawns.json 的 combos[].from_index 使用（解锁出怪组合）， 所以它必须覆盖到 6 —— 否则终章会**少解锁一组组合**（曲线一共只有 6 个位置，直接用 route_position()-1 只能到 5）。这里把 6 个位置线性铺到 0..6： 位置 1→0、2→1、3→2、4→4、5→5、6→6（只有 3 被跳过，代价是一组组合晚一章出现）。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 1178 行 `return clampi(scaled, 0, 9)`；第 1179 行 `return clampi(director.index + mini(director.cycle, 3), 0, 9)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`combos_available`（scripts/systems/spawn_director.gd:9）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`maxi`、`positions`、`roundi`、`route_position`、`clampi`、`mini`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `enemy_speed_multiplier`

- **位置**：`scripts/main.gd:1182`（成员函数，函数体 3 行）
- **用途**：敌人移动倍率：霜原让敌人也打滑（只改速度系数，不改它们的决策）。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 1184 行 `return 0.9`；第 1185 行 `return 1.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `spawn_ally`

- **位置**：`scripts/main.gd:1187`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`ally_id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup_mission_actors`（scripts/main.gd:1020）、`chapter`（scripts/systems/campaign_world.gd:23）、`execute`（scripts/systems/developer_tools.gd:24）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`setup`、`ally_label`、`get`、`Vector2`、`on_ally_downed`、`add_child`、`text`、`Color`
- **状态变化**：`ally`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `on_ally_downed`

- **位置**：`scripts/main.gd:1195`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_node`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_ally`（scripts/main.gd:1187）
- **关键算法/控制流**：0 个分支判断；调用 `text`、`Color`、`play_sfx`、`toast`
- **状态变化**：`ally_order`、`ally_guard_kind`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `on_beacon_destroyed`

- **位置**：`scripts/main.gd:1202`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_node`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup_mission_actors`（scripts/main.gd:1020）
- **关键算法/控制流**：1 个分支判断；调用 `chronicle_failed`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `on_mission_failed`

- **位置**：`scripts/main.gd:1206`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`reason`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`_force_fail_chapter`（scripts/systems/debug_director.gd:477）
- **关键算法/控制流**：1 个分支判断；调用 `chronicle_failed`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `chronicle_failed`

- **位置**：`scripts/main.gd:1211`（成员函数，函数体 11 行）
- **用途**：剧情战斗失败：保留旗标与构筑，可以只重燃本章。
- **参数**：`title`：String、`detail`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_beacon_destroyed`（scripts/main.gd:1202）、`on_mission_failed`（scripts/main.gd:1206）、`choose_rest`（scripts/main.gd:2229）、`on_player_died`（scripts/main.gd:2389）、`run`（tests/overlay.gd:137）
- **关键算法/控制流**：1 个分支判断；调用 `record`、`play_music`、`play_sfx`、`render_result`
- **状态变化**：`last_result`、`last_result_title`、`last_result_text`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/overlay.gd`

#### `restart_chapter`

- **位置**：`scripts/main.gd:1224`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1228 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/achievements.gd:20）、`run`（tests/field.gd:99）、`run`（tests/runtime.gd:85）、`run`（tests/runtime_freeze.gd:63）、`run`（tests/stability_v012.gd:30） 等 6 处
- **关键算法/控制流**：2 个分支判断；调用 `is_chronicle`、`restart_run`、`begin_attempt`、`begin_chapter`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/field.gd`、`tests/runtime.gd`、`tests/runtime_freeze.gd`

#### `chapter_cleared`

- **位置**：`scripts/main.gd:1235`（成员函数，函数体 36 行）
- **用途**：章节战斗目标达成：先收经验、结算 on_clear，再播过场；抉择在过场之后。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：6 个分支判断；调用 `achieve`、`chapter_facts`、`drain_story_achievements`、`remember`、`character_id`、`clear`、`play_music`、`play_sfx`、`is_instance_valid`、`count` 等 28 个
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `after_chapter_outcome`

- **位置**：`scripts/main.gd:1273`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1277 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：2 个分支判断；调用 `has_choice`、`reopen_choice`、`advance_story`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `reopen_choice`

- **位置**：`scripts/main.gd:1281`（成员函数，函数体 3 行）
- **用途**：抉择面板重画：选项由旗标条件实时过滤，重画不会重复应用效果。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`after_chapter_outcome`（scripts/main.gd:1273）
- **关键算法/控制流**：0 个分支判断；调用 `chapter`、`get`、`choice`、`options_for`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `choose_story_option`

- **位置**：`scripts/main.gd:1286`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`option_id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/achievements.gd:20）、`walk_path_to_ending`（tests/achievements.gd:457）、`run`（tests/expansion.gd:15）、`run`（tests/field.gd:99） 等 7 处
- **关键算法/控制流**：3 个分支判断；调用 `choose`、`has_ally`、`is_empty`、`achieve`、`route_of`、`drain_story_achievements`、`apply_rewards`、`toast`、`join`、`advance_story`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/expansion.gd`、`tests/field.gd`、`tests/runtime_freeze.gd`

#### `advance_story`

- **位置**：`scripts/main.gd:1297`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 1301 行 `return`；第 1304 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`after_chapter_outcome`（scripts/main.gd:1273）、`choose_story_option`（scripts/main.gd:1286）
- **关键算法/控制流**：2 个分支判断；调用 `advance`、`is_empty`、`show_ending`、`begin_chapter`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `show_ending`

- **位置**：`scripts/main.gd:1307`（成员函数，函数体 18 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`ending_data`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`advance_story`（scripts/main.gd:1297）、`jump_ending`（scripts/systems/debug_director.gd:115）、`run`（tests/achievements.gd:20）、`run`（tests/campaign_flow_v08.gd:12）、`run`（tests/capture.gd:21） 等 7 处
- **关键算法/控制流**：3 个分支判断；调用 `retire`、`ledger`、`append`、`record_echoes`、`achieve`、`is_empty`、`record_ending`、`get`、`record`、`drain_story_achievements` 等 13 个
- **状态变化**：`state`、`last_ending`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/overlay.gd`

#### `render_ending`

- **位置**：`scripts/main.gd:1329`（成员函数，函数体 10 行）
- **用途**：结局页重画：只画界面，不做任何结算。 从结局页开章节图再返回时走这里，因此不会重复写结局、回响或成就。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`show_ending`（scripts/main.gd:1307）
- **关键算法/控制流**：1 个分支判断；调用 `is_empty`、`ending`、`ledger`、`relation_snapshot`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `quit_flow`

- **位置**：`scripts/main.gd:1342`（成员函数，函数体 2 行）
- **用途**：测试与调试用：把当前章节流程干净结束（不写旗标），回到可继续的状态。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/campaign_v08_shots.gd:14）、`run`（tests/completion_v010.gd:14）、`run`（tests/features_v010.gd:13）、`run`（tests/features_v010_shots.gd:14）、`run`（tests/features_v09.gd:18） 等 18 处
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/features_v010.gd`、`tests/features_v010_shots.gd`

#### `has_ally`

- **位置**：`scripts/main.gd:1346`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 1347 行 `return is_instance_valid(ally) and not ally.dead`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_story_option`（scripts/main.gd:1286）、`toggle_ally_order`（scripts/main.gd:1351）、`ally_order_text`（scripts/main.gd:1387）、`chapter_facts`（scripts/main.gd:1464）、`_simulate`（scripts/main.gd:1746） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 `is_instance_valid`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/field.gd`、`tests/runtime.gd`、`tests/story.gd`

#### `toggle_ally_order`

- **位置**：`scripts/main.gd:1351`（成员函数，函数体 26 行）
- **用途**：同伴指令：跟随 ⇄ 守护。守护目标解析顺序：主灯（灯芯）→ 最近的次灯 → 玩家按下指令时所在的位置。 没有同伴时这是完全的空操作：不改状态、不弹提示、不消耗任何东西。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 1353 行 `return false`；第 1377 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`capture_v031`（tests/capture.gd:138）、`run`（tests/field.gd:99）
- **关键算法/控制流**：6 个分支判断；调用 `has_ally`、`is_instance_valid`、`Vector2`、`count`、`nearest_lamp`、`set_order`、`toast`、`guard_label`、`label_for`、`ring` 等 13 个
- **状态变化**：`ally_order`、`ally_guard_used`、`ally_guard_kind`、`ally_guard_point`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/field.gd`

#### `guard_label`

- **位置**：`scripts/main.gd:1379`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 1384 行 `return "当前位置"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`toggle_ally_order`（scripts/main.gd:1351）、`ally_order_text`（scripts/main.gd:1387）、`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/tutorial.gd`

#### `ally_order_text`

- **位置**：`scripts/main.gd:1387`（成员函数，函数体 3 行）
- **用途**：HUD 用：同伴指令状态（没有同伴时返回空串，HUD 不显示这一行）。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 1389 行 `return ""`；第 1390 行 `return "%s：%s（G 切换指令）" % [ally.title, "跟随" if ally_order == "follow" else "守护 " + guard_label()]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）、`run`（tests/field.gd:99）
- **关键算法/控制流**：1 个分支判断；调用 `has_ally`、`guard_label`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`

#### `field_status_text`

- **位置**：`scripts/main.gd:1393`（成员函数，函数体 1 行）
- **用途**：HUD 用：场地机制状态（灯链 / 誓言钟），没有场地机制时为空串。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 1394 行 `return "　·　".join(field_status_parts())`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/dialogue_ui.gd:131）、`run`（tests/field.gd:99）
- **关键算法/控制流**：0 个分支判断；调用 `join`、`field_status_parts`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/field.gd`

#### `field_status_parts`

- **位置**：`scripts/main.gd:1401`（成员函数，函数体 30 行）
- **用途**：HUD 场地行：机制一多就塞不下了（v0.6.0 一次加了祭坛、护佑、共鸣、涌潮、恢复预算五项）， 所以这里按**紧急程度**排序后只取前 3 段，而不是把所有状态拼成一行。 排序口径：需要玩家立刻反应的在最前（涌潮预警、祭坛充能），其次是玩家自己设的（同伴指令）， 然后是"正在吃紧"的资源提示，最后才是持续状态的场地机制。 tests/dialogue_ui.gd 断言这一行不超过 3 段且单行高度。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 2 处 `return`：第 1429 行 `return result`；第 1431 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_text`（scripts/main.gd:1393）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：12 个分支判断；调用 `surge_status_text`、`append`、`is_instance_valid`、`status_text`、`ally_order_text`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `surge_status_text`

- **位置**：`scripts/main.gd:1438`（成员函数，函数体 5 行）
- **用途**：HUD 用：本帧的涌潮阶段。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 1443 行 `return ""`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）
- **关键算法/控制流**：1 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `kit_text`

- **位置**：`scripts/main.gd:1446`（成员函数，函数体 1 行）
- **用途**：HUD 用：角色资源（余温/弩势/灯愿）。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 1447 行 `return kit.text()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 `text`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `kit_act_note`

- **位置**：`scripts/main.gd:1450`（成员函数，函数体 1 行）
- **用途**：HUD 用：本幕的角色资源增益说明（挂在"这一幕改了什么"那一行）。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 1451 行 `return kit.act_note_text()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/acts.gd:123）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：0 个分支判断；调用 `act_note_text`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/dialogue_ui.gd`

#### `kit_resource_text`

- **位置**：`scripts/main.gd:1454`（成员函数，函数体 1 行）
- **用途**：HUD 用：资源行的别名（界面层按语义取名，避免两处叫法不同）。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 1455 行 `return kit.text()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh`（scripts/ui/hud_layer.gd:175）
- **关键算法/控制流**：0 个分支判断；调用 `text`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `mechanic_line`

- **位置**：`scripts/main.gd:1458`（成员函数，函数体 3 行）
- **用途**：HUD 用：本章机制摘要（常驻一行，不依赖"第一次自動弹过"）。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 1460 行 `return ""`；第 1461 行 `return briefing_card_hint()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh`（scripts/ui/hud_layer.gd:175）
- **关键算法/控制流**：1 个分支判断；调用 `briefing_card_hint`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `chapter_facts`

- **位置**：`scripts/main.gd:1464`（成员函数，函数体 35 行）
- **用途**：章节结束时的事实快照，供成就条件判定（同一局内不重复结算）。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 1499 行 `return facts`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_cleared`（scripts/main.gd:1235）、`run`（tests/difficulty.gd:52）、`run`（tests/field.gd:99）
- **关键算法/控制流**：9 个分支判断；调用 `route_of`、`get`、`chapter`、`has_ally`、`is_instance_valid`、`facts`、`character_id`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/field.gd`

#### `apply_rewards`

- **位置**：`scripts/main.gd:1501`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`rewards`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`chapter_cleared`（scripts/main.gd:1235）、`choose_story_option`（scripts/main.gd:1286）
- **关键算法/控制流**：3 个分支判断；调用 `is_empty`、`heal`、`minf`、`text`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `achieve`

- **位置**：`scripts/main.gd:1517`（成员函数，函数体 6 行）
- **用途**：统一事件上报：难度/模式自动带上，其余上下文由调用点补充。
- **参数**：`event`：String、`extra`：Dictionary（默认 `{}`）
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 1523 行 `return gained`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enter_stage`（scripts/actors/enemies/boss.gd:39）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`start_chronicle`（scripts/main.gd:819）、`apply_boon`（scripts/main.gd:1067） 等 16 处
- **关键算法/控制流**：1 个分支判断；调用 `mode_id`、`record`、`report_unlocks`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `drain_story_achievements`

- **位置**：`scripts/main.gd:1526`（成员函数，函数体 6 行）
- **用途**：领取剧情数据声明的成就（StoryGraph 只在效果真正应用时才会把它放进队列）。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_cleared`（scripts/main.gd:1235）、`choose_story_option`（scripts/main.gd:1286）、`show_ending`（scripts/main.gd:1307）
- **关键算法/控制流**：2 个分支判断；调用 `take_achievements`、`grant`、`append`、`report_unlocks`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `report_unlocks`

- **位置**：`scripts/main.gd:1535`（成员函数，函数体 6 行）
- **用途**：解锁反馈保持克制：战斗与章节过场里只给一行HUD提示，不做特效爆发、不推进模拟。
- **参数**：`gained`：Array
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`achieve`（scripts/main.gd:1517）、`drain_story_achievements`（scripts/main.gd:1526）
- **关键算法/控制流**：3 个分支判断；调用 `definition`、`is_instance_valid`、`toast`、`get`、`text`、`Vector2`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `begin_stage`

- **位置**：`scripts/main.gd:1545`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`index`：int
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_run`（scripts/main.gd:774）、`stage_cleared`（scripts/main.gd:2396）、`choose_story`（scripts/main.gd:2425）、`jump_legacy`（scripts/systems/debug_director.gd:147）、`run`（tests/difficulty.gd:52） 等 8 处
- **关键算法/控制流**：0 个分支判断；调用 `clear_combat`、`show`、`reset_stage`、`setup_map_theme`、`current`、`get_center`、`play_music`、`remember`、`else`、`speaker_lines` 等 14 个
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/difficulty.gd`、`tests/expansion.gd`、`tests/smoke.gd`

#### `speaker_lines`

- **位置**：`scripts/main.gd:1568`（成员函数，函数体 12 行）
- **用途**：把"谁：台词"格式的多行文本拆成 {who, text}；拆不出来的整行按旁白处理。 只识别行首 1~6 个字且不含中文标点的前缀，避免把"今晚只能选一个："这类句子误判成说话人。
- **参数**：`block`：String
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 1580 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_stage`（scripts/main.gd:1545）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：4 个分支判断；调用 `split`、`strip_edges`、`find`、`substr`、`contains`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `resume`

- **位置**：`scripts/main.gd:1582`（成员函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 1588 行 `return`；第 1593 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`choose_upgrade`（scripts/main.gd:2453）、`choose_relic`（scripts/main.gd:2528）、`decline_relic`（scripts/main.gd:2534）、`choose_depth_relic`（scripts/main.gd:2681） 等 50 处
- **关键算法/控制流**：6 个分支判断；调用 `map_open`、`playing_dialogue`、`skip_dialogue`、`briefing_open`、`skip_briefing`、`play_music`、`hide`、`checkpoint`、`xp_needed`、`level_up`
- **状态变化**：`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/capture.gd`、`tests/debug.gd`

#### `open_debug_overlay`

- **位置**：`scripts/main.gd:1604`（成员函数，函数体 4 行）
- **用途**：打开调试侧边栏：暂停整棵场景树（Tween/动画/模拟一起停），这样剧情卡与战斗都不会在调试期间继续。 关闭由侧边栏自己做（它是 PROCESS_MODE_ALWAYS，暂停时仍能接收 F12/Esc）。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`capture_v031`（tests/capture.gd:138）、`run`（tests/completion_v010.gd:14）、`run`（tests/debug.gd:29）、`run`（tests/difficulty.gd:52） 等 7 处
- **关键算法/控制流**：1 个分支判断；调用 `developer_enabled`、`show_debug`、`get_tree`
- **状态变化**：`debug_overlay`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/capture.gd`、`tests/completion_v010.gd`、`tests/debug.gd`、`tests/difficulty.gd`

#### `leave_debug_overlay`

- **位置**：`scripts/main.gd:1611`（成员函数，函数体 4 行）
- **用途**：关闭遮罩并恢复运行；state 从未被改动，因此关闭后回到打开前的状态。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_prepare_jump`（scripts/systems/debug_director.gd:431）、`reset_run`（scripts/systems/debug_director.gd:488）、`close_sidebar`（scripts/ui/debug_sidebar.gd:176）、`invoke`（scripts/ui/debug_sidebar.gd:405）、`run`（tests/difficulty.gd:52） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `hide_debug`、`get_tree`
- **状态变化**：`debug_overlay`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/difficulty.gd`、`tests/markers_v012.gd`

#### `force_play_state`

- **位置**：`scripts/main.gd:1619`（成员函数，函数体 5 行）
- **用途**：调试用：把游戏强制归位到可战斗状态（清理面板/转场/对话后直接进入 playing）。 正常流程不会调用它，避免绕过剧情与结算的状态机。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run_combat_action`（scripts/systems/debug_director.gd:159）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/campaign_flow_v08.gd:12）、`run`（tests/campaign_perf_v08.gd:8）、`run`（tests/campaign_ttk_v08.gd:12） 等 22 处
- **关键算法/控制流**：2 个分支判断；调用 `cancel_transient`、`play_music`、`xp_needed`、`level_up`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/campaign_perf_v08.gd`、`tests/campaign_ttk_v08.gd`、`tests/campaign_v08.gd`

#### `clear_combat_enemies`

- **位置**：`scripts/main.gd:1627`（成员函数，函数体 6 行）
- **用途**：调试用：只清空敌人与弹丸，保留灯芯/次灯/同伴等场地对象。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_act_environment`（scripts/main.gd:2074）、`run_combat_action`（scripts/systems/debug_director.gd:159）、`execute`（scripts/systems/developer_tools.gd:24）、`restore_impl`（scripts/systems/run_save.gd:138）、`run`（tests/campaign_ttk_v08.gd:12） 等 24 处
- **关键算法/控制流**：1 个分支判断；调用 `duplicate`、`remove_child`、`queue_free`、`clear`、`rebuild`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_ttk_v08.gd`、`tests/campaign_v08.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `_unhandled_key_input`

- **位置**：`scripts/main.gd:1635`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：按键事件未被消费时由引擎调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `handle_action_input`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/acts.gd`

#### `handle_action_input`

- **位置**：`scripts/main.gd:1638`（成员函数，函数体 64 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体有 4 处 `return`：第 1644 行 `return`；第 1650 行 `return`；第 1654 行 `return`；第 1660 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_unhandled_key_input`（scripts/main.gd:1635）、`_unhandled_input`（scripts/main.gd:2718）
- **关键算法/控制流**：42 个分支判断；调用 `is_editor_hint`、`is_echo`、`handle_charge_input`、`is_pressed`、`is_action_pressed`、`open_debug_overlay`、`help_open`、`close_help`、`show_help`、`close` 等 40 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `use_skill`

- **位置**：`scripts/main.gd:1704`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 1715 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/expansion.gd:15）、`run`（tests/smoke.gd:15）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：2 个分支判断；调用 `play_sfx`、`spend_all`、`cast_skill`、`achieve`、`character_id`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/expansion.gd`、`tests/smoke.gd`、`tests/v040.gd`

#### `_physics_process`

- **位置**：`scripts/main.gd:1717`（成员函数，函数体 22 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：每个物理帧由引擎调用（固定步长，delta 为秒）
- **静态调用方**：`run`（tests/field.gd:99）、`probe`（tests/runtime.gd:73）、`run`（tests/runtime.gd:85）、`run`（tests/tutorial.gd:124）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：6 个分支判断；调用 `is_editor_hint`、`simulate`、`cancel`、`enabled`、`get_children`、`set_animation_frozen`、`get_ticks_usec`、`refresh`、`mark`、`update_context` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/field.gd`、`tests/runtime.gd`、`tests/runtime_freeze.gd`、`tests/tutorial.gd`

#### `simulate`

- **位置**：`scripts/main.gd:1741`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`run`（tests/achievements.gd:20）、`run`（tests/campaign_perf_v08.gd:8）、`run`（tests/campaign_ttk_v08.gd:12）、`capture_v031`（tests/capture.gd:138） 等 35 处
- **关键算法/控制流**：0 个分支判断；调用 `get_ticks_usec`、`_simulate`、`finish`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/achievements.gd`、`tests/campaign_perf_v08.gd`、`tests/campaign_ttk_v08.gd`、`tests/capture.gd`

#### `_simulate`

- **位置**：`scripts/main.gd:1746`（成员函数，函数体 132 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`simulate`（scripts/main.gd:1741）
- **关键算法/控制流**：39 个分支判断；调用 `tick`、`enabled`、`maxf`、`get_frames_per_second`、`value`、`clampf`、`size`、`current`、`update_context`、`get_ticks_usec` 等 50 个
- **状态变化**：`music_context_left`、`elapsed`、`blackout`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `kit_near_controlled`

- **位置**：`scripts/main.gd:1887`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 3 处 `return`：第 1889 行 `return`；第 1892 行 `return`；第 1900 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）
- **关键算法/控制流**：5 个分支判断；调用 `is_instance_valid`、`get_physics_process_delta_time`、`distance_to`、`near_controlled`、`ring`、`Color`
- **状态变化**：`near_controlled_timer`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `damage_beacon`

- **位置**：`scripts/main.gd:1903`（成员函数，函数体 9 行）
- **用途**：守灯任务里，近战单位贴着灯芯持续造成伤害；远程与支援单位仍然盯着玩家。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：6 个分支判断；调用 `is_instance_valid`、`distance_to`、`take_damage`、`tutorial_hint`
- **状态变化**：`beacon_damaged`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/tutorial.gd`

#### `enemy_focus`

- **位置**：`scripts/main.gd:1915`（成员函数，函数体 4 行）
- **用途**：敌人在守灯任务里的移动焦点。
- **参数**：`enemy`：Node2D
- **返回值**：声明为 `Vector2`；函数体有 2 处 `return`：第 1918 行 `return beacon.position`；第 1919 行 `return player.position`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/enemy_base.gd:93）、`draw_debug_geometry`（scripts/systems/depth_view.gd:136）、`run`（tests/story.gd:58）
- **关键算法/控制流**：2 个分支判断；调用 `is_chronicle`、`get`、`is_instance_valid`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/story.gd`

#### `can_begin_attack`

- **位置**：`scripts/main.gd:1921`（成员函数，函数体 31 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`actor`：Node2D
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 1927 行 `return false`；第 1952 行 `return admitted`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/brute.gd:2）、`tick`（scripts/actors/enemies/caster.gd:2）、`tick`（scripts/actors/enemies/chapter_boss.gd:95） 等 10 处
- **关键算法/控制流**：7 个分支判断；调用 `note_attack_blocked`、`windup_cap`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`、`tests/metrics.gd`

#### `windup_seconds`

- **位置**：`scripts/main.gd:1955`（成员函数，函数体 1 行）
- **用途**：预警时长：按难度缩放并夹到公平线下限之上（见 difficulty_curve.windup_seconds）。
- **参数**：`base`：float
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 1956 行 `return curve.windup_seconds(base, director.difficulty)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_windup`（scripts/actors/enemies/enemy_base.gd:123）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `on_surge_warning`

- **位置**：`scripts/main.gd:1959`（成员函数，函数体 4 行）
- **用途**：涌潮预警：加压前给一次可读的预告（HUD 一行 + 音效），不做无声加压。
- **参数**：`warn_left`：float
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1961 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：1 个分支判断；调用 `toast`、`maxf`、`play_sfx`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `spawn_enemy`

- **位置**：`scripts/main.gd:1967`（成员函数，函数体 37 行）
- **用途**：source 区分出怪来源：director / summoner / boss / altar / bell / story / debug。 **debug 来源不计入平衡统计**——否则固定种子报告会被调试工具污染。
- **参数**：`kind`：String、`elite`：bool（默认 `false`）、`forced_position`：Vector2（默认 `Vector2.INF`）、`hp_scale`：float（默认 `1.0`）、`source`：String（默认 `"director"`）
- **返回值**：声明为 `Node2D`；函数体有 2 处 `return`：第 1973 行 `return null`；第 2004 行 `return enemy`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`tick`（scripts/actors/enemies/summoner.gd:4）、`spawn_director_batch`（scripts/main.gd:2012）、`spawn_elite`（scripts/main.gd:2043） 等 54 处
- **关键算法/控制流**：12 个分支判断；调用 `blocks_spawn`、`size`、`hard_enemy_cap`、`note_spawn`、`has`、`act_baseline`、`randf`、`get`、`new`、`boss_entry` 等 35 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_perf_v08.gd`、`tests/campaign_ttk_v08.gd`、`tests/campaign_v08.gd`

#### `spawn_director_batch`

- **位置**：`scripts/main.gd:2012`（成员函数，函数体 11 行）
- **用途**：一次出怪机会实际放出几只。返回成功数（0 = 一只都没放下，例如撞到硬上限）。  成群入场（v0.6.0）：后期的一次机会不再只放一只，而是从**同一条边**放一小队。 为什么不是"多抽几次 choose_kind"：那样每只都会重新挑边、重新挑种类， 读起来是"同时刷了几只"而不是"一队压上来"——队形协同与压迫站位就没了。 这里统一决定边与种类，成员只沿该边做**固定间距**偏移。
- **参数**：`kind`：String
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 2015 行 `return 1 if spawn_enemy(kind, false, Vector2.INF, 1.0, "director") != null else 0`；第 2023 行 `return spawned`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）
- **关键算法/控制流**：3 个分支判断；调用 `batch_size`、`spawn_enemy`、`position_for`、`squad_offsets`、`squad_spread`、`_edge_offset`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_edge_offset`

- **位置**：`scripts/main.gd:2030`（成员函数，函数体 11 行）
- **用途**：把小队锚点沿**它所在的那条边**平移 offset 像素。  用"离哪条边最近"判定方向，而不是给 `position_for` 的四种构造再加一个返回值： 后者要在两处各维护一套边编号，迟早漂移。这里只依赖一个事实—— 锚点一定贴着某一条边（`position_for` 就是这么构造的）。
- **参数**：`anchor`：Vector2、`offset`：float
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 2041 行 `return point.clamp(ARENA.position + Vector2.ONE * 24, ARENA.end - Vector2.ONE * 24)`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`spawn_director_batch`（scripts/main.gd:2012）
- **关键算法/控制流**：2 个分支判断；调用 `absf`、`minf`、`is_equal_approx`、`clamp`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `spawn_elite`

- **位置**：`scripts/main.gd:2043`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`run_combat_action`（scripts/systems/debug_director.gd:159）
- **关键算法/控制流**：0 个分支判断；调用 `randi_range`、`size`、`is_chronicle`、`else`、`spawn_enemy`、`text`、`Vector2`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `spawn_wave`

- **位置**：`scripts/main.gd:2050`（成员函数，函数体 7 行）
- **用途**：章节事件：一波指定敌群。
- **参数**：`pool`：Array、`count`：int、`text`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`handle_event`（scripts/main.gd:2272）
- **关键算法/控制流**：3 个分支判断；调用 `size`、`hard_enemy_cap`、`randi_range`、`maxi`、`is_empty`、`spawn_enemy`、`toast`、`text`、`Vector2`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `on_act_started`

- **位置**：`scripts/main.gd:2060`（成员函数，函数体 9 行）
- **用途**：幕开始：换场地机关、更新提示。第一幕由章节卡与机制说明交代，不再叠提示。
- **参数**：`index`：int、`name`：String、`brief`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2063 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：2 个分支判断；调用 `apply_act_environment`、`toast`、`text`、`Vector2`、`Color`、`play_sfx`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `apply_act_environment`

- **位置**：`scripts/main.gd:2074`（成员函数，函数体 24 行）
- **用途**：幕的场地机关切换：地图主题、周期落焰、角色资源增益每幕都可以不同。 灯芯与次灯是章节级的场上对象，不在幕间重建 —— 中途换对象正是 AGENTS.md 里 反复出问题的那类清理路径，收益也小于风险。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_act_started`（scripts/main.gd:2060）
- **关键算法/控制流**：5 个分支判断；调用 `setup`、`clear_field`、`blocks_spawn`、`clear_combat_enemies`、`current_act`、`setup_map_theme`、`get`、`set_act_modifier`、`begin_act`、`reset_act_field` 等 18 个
- **状态变化**：`hazard_timer`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `reset_act_field`

- **位置**：`scripts/main.gd:2105`（成员函数，函数体 5 行）
- **用途**：幕切换时的现场复位。三件事必须做，否则后面几幕会卡住或变成"已经赢过一遍"： 1 守卫：上一幕的守卫引用要清空，避免被当成"本幕守卫已经倒下"； 2 决斗目标：目标可能在前面几幕就被打死了，决斗幕必须重新立一个， 否则 objective_met() 永远等不到 target_down，章节会卡在 act_clear 之前的死状态； 3 灯芯：幕间是休整时间，灯芯修回满血——否则六幕下来它必碎，守灯幕变成必败。
- **参数**：`act`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_act_environment`（scripts/main.gd:2074）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`is_instance_valid`、`spawn_duel_target`
- **状态变化**：`warden`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `spawn_duel_target`

- **位置**：`scripts/main.gd:2113`（成员函数，函数体 10 行）
- **用途**：重新立一个决斗目标（章节里声明了 target 才有意义）。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 2116 行 `return`；第 2119 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup_mission_actors`（scripts/main.gd:1020）、`reset_act_field`（scripts/main.gd:2105）、`run`（tests/field.gd:99）
- **关键算法/控制流**：3 个分支判断；调用 `get`、`is_empty`、`spawn_enemy`、`is_instance_valid`、`bind_target`、`text`、`Vector2`、`Color`
- **状态变化**：`duel_target`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`

#### `on_act_finished`

- **位置**：`scripts/main.gd:2126`（成员函数，函数体 10 行）
- **用途**：一幕达成：插入休整三选一，玩家选完再进下一幕。
- **参数**：`index`：int、`name`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2128 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`run`（tests/features_v010_shots.gd:14）、`run`（tests/features_v09_shots.gd:12）
- **关键算法/控制流**：3 个分支判断；调用 `play_music`、`play_sfx`、`roll`、`get`、`risk_offer`、`is_empty`、`append`、`show_rest_panel`
- **状态变化**：`state`、`rest_offers`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010_shots.gd`、`tests/features_v09_shots.gd`

#### `show_rest_panel`

- **位置**：`scripts/main.gd:2139`（成员函数，函数体 22 行）
- **用途**：从行商返回时重画同一组候选，避免重复抽奖和重复推进幕。
- **参数**：`index`：int、`name`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_act_finished`（scripts/main.gd:2126）、`return_from_shop`（scripts/main.gd:2592）、`restore_impl`（scripts/systems/run_save.gd:138）、`close`（scripts/ui/equipment_page.gd:17）、`run`（tests/stability_v012.gd:30）
- **关键算法/控制流**：7 个分支判断；调用 `play_music`、`display`、`act_count`、`selected_rest_lines`、`is_empty`、`section`、`speaker_line`、`get`、`size`、`rest_preview` 等 15 个
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/stability_v012.gd`

#### `selected_rest_lines`

- **位置**：`scripts/main.gd:2164`（成员函数，函数体 4 行）
- **用途**：休整展示只保留所选主角；剧情原始数据与旗标不变。
- **参数**：`index`：int
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 2168 行 `return all_lines.filter(func(line): return str(line.get("who",""))==name)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_rest_panel`（scripts/main.gd:2139）、`run`（tests/acts.gd:123）、`run`（tests/features_v09.gd:18）
- **关键算法/控制流**：0 个分支判断；调用 `split`、`act_after_lines`、`append_array`、`act_after_variants`、`filter`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/features_v09.gd`

#### `act_after_lines`

- **位置**：`scripts/main.gd:2172`（成员函数，函数体 8 行）
- **用途**：取某一幕"打完之后"的剧情节拍。只读数据，不写旗标、不改关系， 因此不可能影响九种结局的可达性（tests/acts.gd 会断言这一点）。
- **参数**：`index`：int
- **返回值**：声明为 `Array`；函数体有 2 处 `return`：第 2175 行 `return []`；第 2180 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_cleared`（scripts/main.gd:1235）、`selected_rest_lines`（scripts/main.gd:2164）、`run`（tests/acts.gd:123）
- **关键算法/控制流**：3 个分支判断；调用 `acts`、`size`、`get`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`

#### `act_after_variants`

- **位置**：`scripts/main.gd:2183`（成员函数，函数体 10 行）
- **用途**：条件变体：只有做过对应抉择的玩家才会读到（条件语法与章节图一致）。
- **参数**：`index`：int
- **返回值**：声明为 `Array`；函数体有 2 处 `return`：第 2186 行 `return []`；第 2193 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_cleared`（scripts/main.gd:1235）、`selected_rest_lines`（scripts/main.gd:2164）、`run`（tests/acts.gd:123）
- **关键算法/控制流**：5 个分支判断；调用 `acts`、`size`、`get`、`test`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`

#### `rest_preview`

- **位置**：`scripts/main.gd:2196`（成员函数，函数体 30 行）
- **用途**：休整选项的"当前 → 之后"预览：与升级面板一样，选择前先看到数值变化。
- **参数**：`offer`：Dictionary
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 2226 行 `return "　".join(parts)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_rest_panel`（scripts/main.gd:2139）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`append`、`ceili`、`minf`、`remaining`、`maxf`、`roundi`、`has_ally`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `choose_rest`

- **位置**：`scripts/main.gd:2229`（成员函数，函数体 24 行）
- **用途**：选择休整（index < 0 表示放弃），然后进入下一幕或结算本章。
- **参数**：`index`：int
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 2231 行 `return`；第 2252 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`finish_chapter`（tests/achievements.gd:427）、`advance_act`（tests/acts.gd:116）、`run`（tests/acts.gd:123） 等 22 处
- **关键算法/控制流**：5 个分支判断；调用 `size`、`can_afford`、`apply`、`clear`、`play_sfx`、`toast`、`hide`、`next_act`、`chronicle_failed`
- **状态变化**：`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/difficulty.gd`

#### `tick_mission_hazard`

- **位置**：`scripts/main.gd:2257`（成员函数，函数体 12 行）
- **用途**：章节场地事件（hazard=ashfall）：周期性落焰，先预警后结算。 这是 v0.4.0 就写进章节数据、但一直没有任何系统读取的字段；v0.4.1 才真正接上。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 2259 行 `return`；第 2262 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`size`、`append`、`Vector2`、`randf_range`、`play_sfx`
- **状态变化**：`hazard_timer`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `handle_event`

- **位置**：`scripts/main.gd:2272`（成员函数，函数体 23 行）
- **用途**：章节事件总入口：wave / blackout / hazard / ember / shout。
- **参数**：`event`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`run_combat_action`（scripts/systems/debug_director.gd:159）、`run`（tests/achievements.gd:20）、`run`（tests/story.gd:58）
- **关键算法/控制流**：6 个分支判断；调用 `get`、`spawn_wave`、`maxf`、`toast`、`play_sfx`、`size`、`append`、`Vector2`、`randf_range`
- **状态变化**：`blackout`、`blackout_used`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/story.gd`

#### `spawn_boss`

- **位置**：`scripts/main.gd:2297`（成员函数，函数体 23 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`run_combat_action`（scripts/systems/debug_director.gd:159）、`run`（tests/campaign_v08.gd:16）、`run`（tests/campaign_v08_shots.gd:14）、`run`（tests/features_v010_shots.gd:14） 等 8 处
- **关键算法/控制流**：5 个分支判断；调用 `else`、`is_chronicle`、`current_act`、`get`、`act_value`、`boss_entry`、`is_empty`、`spawn_enemy`、`play_music`、`play_sfx` 等 15 个
- **状态变化**：`warden`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/features_v010_shots.gd`、`tests/features_v09_shots.gd`

#### `apply_character_upgrade`

- **位置**：`scripts/main.gd:2323`（成员函数，函数体 19 行）
- **用途**：升级项里带有角色专属效果时，写回角色循环的参数（数据驱动，不写死具体升级 id）。
- **参数**：`effects`：Dictionary
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2325 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_upgrade`（scripts/main.gd:2453）、`screenshot_build`（tests/ttk.gd:128）
- **关键算法/控制流**：3 个分支判断；调用 `is_empty`、`maxf`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/ttk.gd`

#### `on_enemy_died`

- **位置**：`scripts/main.gd:2344`（成员函数，函数体 43 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`enemy`：Node2D
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 2382 行 `return`；第 2385 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`finish_chapter`（tests/achievements.gd:427）、`run`（tests/acts.gd:123）、`clear_chapter_now`（tests/field.gd:67） 等 9 处
- **关键算法/控制流**：13 个分支判断；调用 `award`、`size`、`append`、`toast`、`observe`、`duplicate`、`on_kill`、`achieve`、`play_sfx`、`death_echo` 等 22 个
- **状态变化**：`kills`、`duel_target`、`warden`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/field.gd`、`tests/metrics_probe.gd`

#### `on_player_died`

- **位置**：`scripts/main.gd:2389`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_actor`：Node2D
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2393 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`create_player`（scripts/main.gd:397）、`run`（tests/stability_v012.gd:30）
- **关键算法/控制流**：1 个分支判断；调用 `retire`、`is_chronicle`、`chronicle_failed`、`finish`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/stability_v012.gd`

#### `stage_cleared`

- **位置**：`scripts/main.gd:2396`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 2405 行 `return`；第 2408 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_enemy_died`（scripts/main.gd:2344）、`run`（tests/expansion.gd:15）
- **关键算法/控制流**：3 个分支判断；调用 `achieve`、`remember`、`character_id`、`current`、`size`、`record`、`heal`、`begin_stage`、`finish`、`play_music` 等 13 个
- **状态变化**：`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/expansion.gd`

#### `show_stage_intermission`

- **位置**：`scripts/main.gd:2418`（成员函数，函数体 5 行）
- **用途**：从行商返回只重画选择，不重复结算经验、成就或胜利音效。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`stage_cleared`（scripts/main.gd:2396）、`return_from_shop`（scripts/main.gd:2592）
- **关键算法/控制流**：0 个分支判断；调用 `display`、`current`、`replace`、`split`、`button`、`bind`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `choose_story`

- **位置**：`scripts/main.gd:2425`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`choice`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/expansion.gd:15）、`run`（tests/smoke.gd:15）
- **关键算法/控制流**：3 个分支判断；调用 `append`、`heal`、`begin_stage`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/expansion.gd`、`tests/smoke.gd`

#### `level_up`

- **位置**：`scripts/main.gd:2432`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2439 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`resume`（scripts/main.gd:1582）、`force_play_state`（scripts/main.gd:1619）、`_simulate`（scripts/main.gd:1746）、`run_combat_action`（scripts/systems/debug_director.gd:159）、`run`（tests/interwoven.gd:22） 等 8 处
- **关键算法/控制流**：1 个分支判断；调用 `xp_needed`、`play_sfx`、`text`、`Color`、`roll`、`character_id`、`reopen_upgrade`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/interwoven.gd`、`tests/runtime.gd`、`tests/runtime_freeze.gd`、`tests/smoke.gd`

#### `reopen_upgrade`

- **位置**：`scripts/main.gd:2445`（成员函数，函数体 6 行）
- **用途**：升级面板重画：候选已经由 upgrades.roll 抽好并存在 upgrades.offers 里， 重画不会重新抽卡，也不会改变玩家看到的三选一。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`level_up`（scripts/main.gd:2432）
- **关键算法/控制流**：1 个分支判断；调用 `display`、`size`、`upgrade_preview`、`button`、`bind`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `choose_upgrade`

- **位置**：`scripts/main.gd:2453`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`index`：int
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`settle`（tests/achievements.gd:402）、`finish_chapter`（tests/achievements.gd:427）、`run`（tests/campaign_flow_v08.gd:12） 等 29 处
- **关键算法/控制流**：1 个分支判断；调用 `size`、`apply_upgrade`、`apply_character_upgrade`、`get`、`resume`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/campaign_flow_v08.gd`、`tests/campaign_ttk_v08.gd`、`tests/difficulty.gd`

#### `finish`

- **位置**：`scripts/main.gd:2461`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`won`：bool
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`simulate`（scripts/main.gd:1741）、`on_player_died`（scripts/main.gd:2389）、`stage_cleared`（scripts/main.gd:2396）、`digest`（scripts/systems/run_save.gd:215）、`advance`（scripts/ui/dialogue_layer.gd:267） 等 7 处
- **关键算法/控制流**：3 个分支判断；调用 `achieve`、`record`、`play_music`、`play_sfx`、`current`、`replace`、`split`、`render_result`
- **状态变化**：`last_result`、`last_result_title`、`last_result_text`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/shots.gd`

#### `render_result`

- **位置**：`scripts/main.gd:2476`（成员函数，函数体 17 行）
- **用途**：结算/失败页重画：只画界面，不再结算（不重复写档案、不重复发成就）。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`chronicle_failed`（scripts/main.gd:1211）、`finish`（scripts/main.gd:2461）
- **关键算法/控制流**：2 个分支判断；调用 `display`、`label`、`bind`、`action_row`、`size`
- **状态变化**：`state`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `request_quit`

- **位置**：`scripts/main.gd:2495`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`_notification`（scripts/main.gd:2509）、`run`（tests/quit_smoke.gd:9）、`run`（tests/runtime_freeze.gd:63）
- **关键算法/控制流**：3 个分支判断；调用 `save`、`flush`、`hide`、`is_instance_valid`、`shutdown`、`queue_free`、`get_tree`、`create_timer`、`quit`
- **状态变化**：`state`、`audio`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/quit_smoke.gd`、`tests/runtime_freeze.gd`

#### `_notification`

- **位置**：`scripts/main.gd:2509`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`what`：int
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：收到引擎通知时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `is_editor_hint`、`request_quit`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `on_achievement_unlocked`

- **位置**：`scripts/main.gd:2513`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_definition`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `show_relics`

- **位置**：`scripts/main.gd:2517`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2521 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run_combat_action`（scripts/systems/debug_director.gd:159）、`tick`（scripts/systems/run_inventory.gd:75）、`run`（tests/expansion.gd:15）、`capture`（tests/expansion.gd:415）
- **关键算法/控制流**：2 个分支判断；调用 `show_depth_relics`、`roll`、`display`、`button`、`bind`
- **状态变化**：`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/expansion.gd`

#### `choose_relic`

- **位置**：`scripts/main.gd:2528`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/expansion.gd:15）
- **关键算法/控制流**：1 个分支判断；调用 `any`、`acquire`、`play_sfx`、`resume`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/expansion.gd`

#### `decline_relic`

- **位置**：`scripts/main.gd:2534`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`settle`（tests/achievements.gd:402）、`seed_signature`（tests/difficulty.gd:806）、`run`（tests/expansion.gd:15）、`advance`（tests/field.gd:28）、`stand_on_lamp`（tests/field.gd:39） 等 12 处
- **关键算法/控制流**：1 个分支判断；调用 `heal`、`resume`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/difficulty.gd`、`tests/expansion.gd`、`tests/field.gd`

#### `show_build`

- **位置**：`scripts/main.gd:2539`（成员函数，函数体 25 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2549 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`handle_action_input`（scripts/main.gd:1638）、`close`（scripts/ui/equipment_page.gd:17）
- **关键算法/控制流**：4 个分支判断；调用 `sheet_text`、`ledger`、`display`、`label_for`、`document`、`button`、`is_chronicle`、`objective_text`、`get`、`size` 等 11 个
- **状态变化**：`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `shop_stock_key`

- **位置**：`scripts/main.gd:2566`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 2568 行 `return "chronicle:%s:%d:%s" % [story.current, director.act_index, id]`；第 2569 行 `return "%d:%d:%s" % [director.cycle, director.index, id]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_shop`（scripts/main.gd:2571）、`buy_supply`（scripts/main.gd:2617）、`run`（tests/acts.gd:123）
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`

#### `show_shop`

- **位置**：`scripts/main.gd:2571`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2580 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`buy_item`（scripts/main.gd:2600）、`buy_supply`（scripts/main.gd:2617）、`run_combat_action`（scripts/systems/debug_director.gd:159）、`execute`（scripts/systems/developer_tools.gd:24） 等 10 处
- **关键算法/控制流**：7 个分支判断；调用 `play_music`、`shop_available`、`display`、`button`、`bind`、`label`、`shop_stock_key`、`has`、`label_for`、`supply_price` 等 11 个
- **状态变化**：`shop_return_state`、`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/expansion.gd`、`tests/stability_v012.gd`

#### `return_from_shop`

- **位置**：`scripts/main.gd:2592`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/acts.gd:123）、`run`（tests/campaign_flow_v08.gd:12）
- **关键算法/控制流**：3 个分支判断；调用 `show_rest_panel`、`show_stage_intermission`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/acts.gd`、`tests/campaign_flow_v08.gd`

#### `buy_item`

- **位置**：`scripts/main.gd:2600`（成员函数，函数体 11 行）
- **用途**：行商购买主动道具：买下后占用第二个槽位（保留第一个槽的直觉），本局有效。
- **参数**：`id`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2606 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：4 个分支判断；调用 `definition`、`is_empty`、`owns`、`entries`、`size`、`toast`、`grant`、`purchase`、`key_label_for`、`show_shop`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `supply_price`

- **位置**：`scripts/main.gd:2613`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 2615 行 `return maxi(1,roundi(price*campaign_world.price_multiplier())) if depth_enabled else price`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_shop`（scripts/main.gd:2571）、`buy_supply`（scripts/main.gd:2617）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：0 个分支判断；调用 `maxi`、`roundi`、`price_multiplier`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/interwoven.gd`

#### `buy_supply`

- **位置**：`scripts/main.gd:2617`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/acts.gd:123）、`run`（tests/expansion.gd:15）
- **关键算法/控制流**：3 个分支判断；调用 `supply_price`、`shop_stock_key`、`has`、`purchase`、`show_shop`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/acts.gd`、`tests/expansion.gd`

#### `aim_position`

- **位置**：`scripts/main.gd:2627`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 2629 行 `return get_global_mouse_position().clamp(ARENA.position, ARENA.end) if aim_override == Vector2.INF else aim_override`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`release`（scripts/systems/charged_attack.gd:21）、`fire`（scripts/systems/combat_system.gd:7）、`guide`（scripts/systems/combat_system.gd:233）、`use`（scripts/systems/item_system.gd:109） 等 7 处
- **关键算法/控制流**：0 个分支判断；调用 `get_global_mouse_position`、`clamp`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`

#### `objective_line`

- **位置**：`scripts/main.gd:2632`（成员函数，函数体 6 行）
- **用途**：HUD 用的一行目标描述：章节任务与旧三幕共用。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 3 处 `return`：第 2634 行 `return "%s · %s" % [director.objective_text(), director.progress_text()]`；第 2637 行 `return "击败本幕守卫"`；第 2638 行 `return "时间 %d/%d 秒 · 击败 %d/%d" % [director.elapsed, stage.duration, director.kills, stage.kills]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh`（scripts/ui/hud_layer.gd:175）、`run`（tests/dialogue_ui.gd:131）、`run`（tests/smoke.gd:15）
- **关键算法/控制流**：2 个分支判断；调用 `is_chronicle`、`objective_text`、`progress_text`、`current`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/smoke.gd`

#### `objective_note`

- **位置**：`scripts/main.gd:2640`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 2642 行 `return str(chapter_mission.get("objective_note", ""))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw`

- **位置**：`scripts/main.gd:2644`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：5 个分支判断；调用 `is_editor_hint`、`draw_rect`、`Rect2`、`Color`、`exists`、`draw_texture_rect`、`Vector3`、`draw_string`、`Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `show_depth_relics`

- **位置**：`scripts/main.gd:2661`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_relics`（scripts/main.gd:2517）
- **关键算法/控制流**：1 个分支判断；调用 `clear`、`filter`、`has_relic`、`is_empty`、`size`、`append`、`pop_at`、`randi_range`、`reopen_relic`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `reopen_relic`

- **位置**：`scripts/main.gd:2668`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 2674 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`show_depth_relics`（scripts/main.gd:2661）
- **关键算法/控制流**：4 个分支判断；调用 `display`、`button`、`bind`、`size`、`entries`
- **状态变化**：`state`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `choose_depth_relic`

- **位置**：`scripts/main.gd:2681`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `acquire`、`clear`、`ring`、`Color`、`play_sfx`、`values`、`has`、`resume`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `setup_depth_assets`

- **位置**：`scripts/main.gd:2688`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：4 个分支判断；调用 `map`、`exists`、`Vector2`、`get_width`、`get_height`、`size`、`new`、`Rect2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_exit_tree`

- **位置**：`scripts/main.gd:2703`（成员函数，函数体 1 行）
- **用途**：场景被编辑器或流程直接移除时，同样停止音频，避免混音线程持有旧资源。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点离开场景树时由引擎调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`、`shutdown`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `save_run`

- **位置**：`scripts/main.gd:2706`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `save`、`toast`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `restore_run`

- **位置**：`scripts/main.gd:2709`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `restore`、`toast`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `handle_charge_input`

- **位置**：`scripts/main.gd:2712`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 2717 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）
- **关键算法/控制流**：3 个分支判断；调用 `is_action`、`is_action_pressed`、`begin`、`is_action_released`、`release`、`get_viewport`、`set_input_as_handled`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_unhandled_input`

- **位置**：`scripts/main.gd:2718`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：输入事件未被界面消费时由引擎调用
- **静态调用方**：`run`（tests/achievements.gd:20）
- **关键算法/控制流**：1 个分支判断；调用 `is_editor_hint`、`handle_action_input`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`

---

