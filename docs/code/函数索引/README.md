# 函数索引（从当前源码生成）

> **自动生成，请勿手改。** 生成时间：2026-10-01T08:44:57+08:00 ｜ 基线提交：`e116938`。
> 共 **129** 个文件、**1323** 个函数。
>
> 这是**行号级**索引；带完整说明的版本见同目录其余各卷。
> 网页端可在「函数索引」页按名称搜索：`python3 tools/serve_docs.py` 后打开 `/funcindex`。


## scripts/ — 1 个文件、161 个函数

### `scripts/main.gd`（2622 行，161 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `hard_enemy_cap` | 70 | `—` | `int` | 1 |
| `threat_count` | 81 | `—` | `int` | 2 |
| `_ready` | 208 | `—` | `void` | 13 |
| `load_portraits` | 330 | `—` | `void` | 4 |
| `speaker_info` | 345 | `name: String` | `Dictionary` | 1 |
| `setup_inputs` | 350 | `—` | `void` | 4 |
| `create_player` | 360 | `—` | `void` | 2 |
| `heal_gate` | 383 | `amount: float` | `float` | 1 |
| `health_gate_active` | 389 | `—` | `bool` | 0 |
| `clear_combat` | 393 | `—` | `void` | 10 |
| `mode_id` | 439 | `—` | `String` | 0 |
| `mode_name` | 442 | `—` | `String` | 0 |
| `character_id` | 445 | `—` | `String` | 0 |
| `show_menu` | 448 | `—` | `void` | 4 |
| `show_mode_guide` | 487 | `—` | `void` | 1 |
| `show_menu_records` | 498 | `—` | `void` | 0 |
| `route_progress_text` | 508 | `route_id: String` | `String` | 6 |
| `show_update_notice` | 523 | `—` | `void` | 2 |
| `acknowledge_update` | 532 | `—` | `void` | 1 |
| `select_character` | 539 | `index: int` | `void` | 0 |
| `select_mode` | 543 | `index: int` | `void` | 0 |
| `select_difficulty` | 547 | `index: int` | `void` | 0 |
| `remember_overlay` | 552 | `—` | `void` | 1 |
| `show_map` | 557 | `—` | `void` | 1 |
| `close_map` | 564 | `—` | `void` | 0 |
| `restore_overlay` | 570 | `—` | `void` | 1 |
| `open_pause_menu` | 593 | `—` | `void` | 2 |
| `show_achievements` | 609 | `—` | `void` | 1 |
| `close_achievements` | 617 | `—` | `void` | 0 |
| `show_codex` | 620 | `—` | `void` | 14 |
| `show_settings` | 674 | `—` | `void` | 1 |
| `show_credits` | 690 | `—` | `void` | 0 |
| `toggle_mute` | 701 | `—` | `void` | 0 |
| `toggle_effects` | 705 | `—` | `void` | 0 |
| `launch_run` | 711 | `—` | `void` | 0 |
| `start_run` | 725 | `mode: String, seed_override: int` | `void` | 3 |
| `start_chronicle` | 770 | `—` | `void` | 0 |
| `restart_chronicle` | 777 | `—` | `void` | 0 |
| `begin_chapter` | 781 | `chapter_id: String` | `void` | 8 |
| `briefing_data` | 834 | `source: Dictionary` | `Dictionary` | 1 |
| `briefing_key` | 841 | `source: Dictionary` | `String` | 0 |
| `briefing_texts` | 849 | `source: Dictionary, kind_override: String` | `Dictionary` | 5 |
| `briefing_card_hint` | 882 | `source: Dictionary` | `String` | 0 |
| `open_chapter_briefing` | 886 | `then: Callable` | `void` | 2 |
| `mark_briefings_seen` | 905 | `—` | `void` | 1 |
| `show_chapter_briefing` | 910 | `forced: bool` | `bool` | 4 |
| `show_help` | 933 | `section_id: String` | `bool` | 1 |
| `close_help` | 942 | `—` | `void` | 1 |
| `validate_tutorial_keys` | 948 | `—` | `Array[String]` | 0 |
| `tutorial_hint` | 957 | `key: String, text: String` | `void` | 1 |
| `setup_mission_actors` | 966 | `—` | `void` | 8 |
| `spawn_altar` | 998 | `data: Dictionary` | `void` | 2 |
| `apply_boon` | 1013 | `boon: Dictionary, source_name: String` | `String` | 5 |
| `_update_resonance` | 1059 | `—` | `void` | 4 |
| `resonance_damage_multiplier` | 1075 | `—` | `float` | 1 |
| `resonance_halo_multiplier` | 1081 | `—` | `float` | 0 |
| `setup_map_theme` | 1085 | `source: Dictionary` | `void` | 4 |
| `apply_map_to_player` | 1101 | `—` | `void` | 0 |
| `pressure_index` | 1120 | `—` | `int` | 1 |
| `enemy_speed_multiplier` | 1128 | `—` | `float` | 1 |
| `spawn_ally` | 1133 | `ally_id: String` | `void` | 0 |
| `on_ally_downed` | 1141 | `_node: Node2D` | `void` | 0 |
| `on_beacon_destroyed` | 1148 | `_node: Node2D` | `void` | 1 |
| `on_mission_failed` | 1152 | `reason: String` | `void` | 1 |
| `chronicle_failed` | 1157 | `title: String, detail: String` | `void` | 1 |
| `restart_chapter` | 1170 | `—` | `void` | 2 |
| `chapter_cleared` | 1181 | `—` | `void` | 6 |
| `after_chapter_outcome` | 1219 | `—` | `void` | 2 |
| `reopen_choice` | 1227 | `—` | `void` | 0 |
| `choose_story_option` | 1232 | `option_id: String` | `void` | 3 |
| `advance_story` | 1243 | `—` | `void` | 2 |
| `show_ending` | 1253 | `ending_data: Dictionary` | `void` | 3 |
| `render_ending` | 1275 | `—` | `void` | 1 |
| `quit_flow` | 1288 | `—` | `void` | 1 |
| `has_ally` | 1292 | `—` | `bool` | 0 |
| `toggle_ally_order` | 1297 | `—` | `bool` | 6 |
| `guard_label` | 1325 | `—` | `String` | 1 |
| `ally_order_text` | 1333 | `—` | `String` | 1 |
| `field_status_text` | 1339 | `—` | `String` | 0 |
| `field_status_parts` | 1347 | `—` | `Array[String]` | 12 |
| `surge_status_text` | 1384 | `—` | `String` | 1 |
| `kit_text` | 1392 | `—` | `String` | 0 |
| `kit_act_note` | 1396 | `—` | `String` | 0 |
| `kit_resource_text` | 1400 | `—` | `String` | 0 |
| `mechanic_line` | 1404 | `—` | `String` | 1 |
| `chapter_facts` | 1410 | `—` | `Dictionary` | 9 |
| `apply_rewards` | 1447 | `rewards: Dictionary` | `void` | 3 |
| `achieve` | 1463 | `event: String, extra: Dictionary` | `Array[String]` | 1 |
| `drain_story_achievements` | 1472 | `—` | `void` | 2 |
| `report_unlocks` | 1481 | `gained: Array` | `void` | 3 |
| `begin_stage` | 1491 | `index: int` | `void` | 0 |
| `speaker_lines` | 1514 | `block: String` | `Array` | 4 |
| `resume` | 1528 | `—` | `void` | 6 |
| `open_debug_overlay` | 1550 | `—` | `void` | 1 |
| `leave_debug_overlay` | 1557 | `—` | `void` | 1 |
| `force_play_state` | 1565 | `—` | `void` | 2 |
| `clear_combat_enemies` | 1573 | `—` | `void` | 1 |
| `_unhandled_key_input` | 1581 | `event: InputEvent` | `void` | 41 |
| `use_skill` | 1646 | `—` | `bool` | 2 |
| `_physics_process` | 1659 | `dt: float` | `void` | 4 |
| `simulate` | 1679 | `dt: float` | `void` | 41 |
| `kit_near_controlled` | 1806 | `—` | `void` | 5 |
| `damage_beacon` | 1822 | `dt: float` | `void` | 6 |
| `enemy_focus` | 1834 | `enemy: Node2D` | `Vector2` | 2 |
| `can_begin_attack` | 1840 | `actor: Node2D` | `bool` | 7 |
| `windup_seconds` | 1874 | `base: float` | `float` | 0 |
| `on_surge_warning` | 1878 | `warn_left: float` | `void` | 1 |
| `spawn_enemy` | 1886 | `kind: String, elite: bool, forced_position: Vector2, hp_scale: float, source: String` | `Node2D` | 12 |
| `spawn_director_batch` | 1930 | `kind: String` | `int` | 3 |
| `_edge_offset` | 1948 | `anchor: Vector2, offset: float` | `Vector2` | 2 |
| `spawn_elite` | 1961 | `—` | `void` | 0 |
| `spawn_wave` | 1968 | `pool: Array, count: int, text: String` | `void` | 3 |
| `on_act_started` | 1978 | `index: int, name: String, brief: String` | `void` | 2 |
| `apply_act_environment` | 1992 | `—` | `void` | 5 |
| `reset_act_field` | 2017 | `act: Dictionary` | `void` | 2 |
| `spawn_duel_target` | 2025 | `—` | `void` | 3 |
| `on_act_finished` | 2038 | `index: int, name: String` | `void` | 3 |
| `show_rest_panel` | 2051 | `index: int, name: String` | `void` | 7 |
| `selected_rest_lines` | 2076 | `index: int` | `Array` | 0 |
| `act_after_lines` | 2084 | `index: int` | `Array` | 3 |
| `act_after_variants` | 2095 | `index: int` | `Array` | 5 |
| `rest_preview` | 2108 | `offer: Dictionary` | `String` | 2 |
| `choose_rest` | 2141 | `index: int` | `void` | 5 |
| `tick_mission_hazard` | 2169 | `dt: float` | `void` | 2 |
| `handle_event` | 2184 | `event: Dictionary` | `void` | 6 |
| `spawn_boss` | 2209 | `—` | `void` | 5 |
| `apply_character_upgrade` | 2235 | `effects: Dictionary` | `void` | 3 |
| `on_enemy_died` | 2256 | `enemy: Node2D` | `void` | 13 |
| `on_player_died` | 2301 | `_actor: Node2D` | `void` | 1 |
| `stage_cleared` | 2308 | `—` | `void` | 3 |
| `show_stage_intermission` | 2330 | `—` | `void` | 0 |
| `choose_story` | 2337 | `choice: String` | `void` | 3 |
| `level_up` | 2344 | `—` | `void` | 1 |
| `reopen_upgrade` | 2357 | `—` | `void` | 1 |
| `choose_upgrade` | 2365 | `index: int` | `void` | 1 |
| `finish` | 2373 | `won: bool` | `void` | 3 |
| `render_result` | 2388 | `—` | `void` | 2 |
| `request_quit` | 2407 | `—` | `void` | 3 |
| `_notification` | 2421 | `what: int` | `void` | 1 |
| `on_achievement_unlocked` | 2425 | `_definition: Dictionary` | `void` | 0 |
| `show_relics` | 2429 | `—` | `void` | 2 |
| `choose_relic` | 2440 | `id: String` | `void` | 1 |
| `decline_relic` | 2446 | `—` | `void` | 1 |
| `show_build` | 2451 | `—` | `void` | 4 |
| `shop_stock_key` | 2478 | `id: String` | `String` | 1 |
| `show_shop` | 2483 | `—` | `void` | 7 |
| `return_from_shop` | 2504 | `—` | `void` | 3 |
| `buy_item` | 2512 | `id: String` | `void` | 4 |
| `supply_price` | 2525 | `—` | `int` | 0 |
| `buy_supply` | 2529 | `id: String` | `void` | 3 |
| `aim_position` | 2539 | `—` | `Vector2` | 0 |
| `objective_line` | 2544 | `—` | `String` | 2 |
| `objective_note` | 2552 | `—` | `String` | 1 |
| `_draw` | 2556 | `—` | `void` | 5 |
| `show_depth_relics` | 2573 | `—` | `void` | 1 |
| `reopen_relic` | 2580 | `—` | `void` | 4 |
| `choose_depth_relic` | 2593 | `id: String` | `void` | 1 |
| `setup_depth_assets` | 2600 | `—` | `void` | 4 |
| `_exit_tree` | 2615 | `—` | `void` | 1 |
| `save_run` | 2618 | `—` | `void` | 0 |
| `restore_run` | 2621 | `—` | `void` | 1 |

## scripts/actors/ — 14 个文件、63 个函数

### `scripts/actors/actor_base.gd`（127 行，6 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `configure` | 25 | `stats: Dictionary, texture: Texture2D, color: Color` | `void` | 4 |
| `take_damage` | 59 | `amount: float` | `bool` | 2 |
| `set_animation_frozen` | 74 | `frozen: bool` | `void` | 1 |
| `animate_tick` | 79 | `dt: float` | `void` | 5 |
| `_draw` | 108 | `—` | `void` | 2 |
| `animation_name` | 121 | `moving: bool` | `String` | 5 |

### `scripts/actors/ally.gd`（92 行，8 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 19 | `id: String, display_name: String, texture: Texture2D, hp_value: float, shot_damage: float` | `void` | 1 |
| `fallback_tint` | 28 | `id: String` | `Color` | 0 |
| `set_order` | 32 | `new_order: String, point: Vector2` | `void` | 0 |
| `goal_point` | 37 | `world: Node` | `Vector2` | 0 |
| `tick` | 42 | `dt: float, world: Node` | `void` | 5 |
| `fire` | 62 | `world: Node` | `void` | 5 |
| `take_damage` | 79 | `amount: float` | `bool` | 1 |
| `_draw` | 85 | `—` | `void` | 1 |

### `scripts/actors/enemies/archer.gd`（5 行，1 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `fire_volley` | 3 | `world: Node` | `void` | 1 |

### `scripts/actors/enemies/bomber.gd`（20 行，1 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `tick` | 3 | `dt: float, world: Node` | `void` | 4 |

### `scripts/actors/enemies/boss.gd`（145 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `stage_for_ratio` | 14 | `ratio: float` | `int` | 0 |
| `next_attack_kind` | 25 | `—` | `String` | 2 |
| `enter_stage` | 39 | `world: Node, next_stage: int` | `void` | 1 |
| `tick` | 57 | `dt: float, world: Node` | `void` | 25 |

### `scripts/actors/enemies/brute.gd`（22 行，1 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `tick` | 2 | `dt: float, world: Node` | `void` | 4 |

### `scripts/actors/enemies/caster.gd`（32 行，2 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `tick` | 2 | `dt: float, world: Node` | `void` | 6 |
| `fire_volley` | 31 | `world: Node` | `void` | 0 |

### `scripts/actors/enemies/chapter_boss.gd`（200 行，14 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `configure_identity` | 18 | `id: String, profile: Dictionary, world: Node` | `void` | 2 |
| `configure_finale` | 41 | `world: Node` | `void` | 2 |
| `remaining_after_stage` | 50 | `—` | `float` | 1 |
| `phase_ratio` | 54 | `—` | `float` | 0 |
| `take_damage` | 56 | `amount: float` | `bool` | 4 |
| `available_moves` | 64 | `—` | `Array` | 4 |
| `stage_for_ratio` | 72 | `ratio: float` | `int` | 0 |
| `enter_stage` | 73 | `world: Node, next_stage: int` | `void` | 0 |
| `next_attack_kind` | 82 | `—` | `String` | 0 |
| `tick` | 84 | `dt: float, world: Node` | `void` | 16 |
| `execute` | 130 | `world: Node` | `void` | 13 |
| `incoming_multiplier` | 168 | `world: Node` | `float` | 2 |
| `apply_form` | 175 | `—` | `void` | 7 |
| `_draw` | 190 | `—` | `void` | 4 |

### `scripts/actors/enemies/charger.gd`（33 行，1 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `tick` | 3 | `dt: float, world: Node` | `void` | 4 |

### `scripts/actors/enemies/chaser.gd`（4 行，1 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `tick` | 2 | `dt: float, world: Node` | `void` | 0 |

### `scripts/actors/enemies/enemy_base.gd`（156 行，13 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `clear_warning` | 56 | `—` | `void` | 0 |
| `has_line_warning` | 63 | `—` | `bool` | 0 |
| `has_area_warning` | 68 | `—` | `bool` | 0 |
| `has_ring_warning` | 73 | `—` | `bool` | 0 |
| `has_summon_warning` | 77 | `—` | `bool` | 0 |
| `setup` | 80 | `enemy_kind: String, stats: Dictionary, texture: Texture2D, scale_factor: float, is_elite: bool` | `void` | 1 |
| `tick` | 92 | `dt: float, world: Node` | `void` | 0 |
| `move_to` | 98 | `target: Vector2, move_speed: float, dt: float` | `void` | 1 |
| `hit_damage` | 110 | `—` | `float` | 0 |
| `contact` | 113 | `world: Node` | `void` | 1 |
| `begin_windup` | 122 | `world: Node, seconds: float` | `float` | 2 |
| `_draw` | 133 | `—` | `void` | 3 |
| `animation_name` | 154 | `moving: bool` | `String` | 1 |

### `scripts/actors/enemies/sentinel.gd`（27 行，1 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `tick` | 4 | `dt: float, world: Node` | `void` | 4 |

### `scripts/actors/enemies/summoner.gd`（44 行，1 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `tick` | 4 | `dt: float, world: Node` | `void` | 11 |

### `scripts/actors/player.gd`（179 行，9 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 49 | `texture: Texture2D, profile: Dictionary` | `void` | 0 |
| `tick` | 53 | `dt: float, arena: Rect2, direction: Vector2` | `void` | 6 |
| `dash` | 82 | `—` | `bool` | 1 |
| `heal` | 98 | `amount: float` | `float` | 4 |
| `take_damage` | 113 | `amount: float` | `bool` | 3 |
| `xp_needed` | 127 | `—` | `int` | 1 |
| `apply_upgrade` | 137 | `id: String` | `void` | 2 |
| `apply_character` | 159 | `profile: Dictionary, texture: Texture2D` | `void` | 2 |
| `animation_name` | 177 | `moving: bool` | `String` | 1 |

## scripts/systems/ — 51 个文件、608 个函数

### `scripts/systems/achievement_system.gd`（330 行，24 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_init` | 27 | `source: Variant, path: String` | `void` | 0 |
| `_load_definitions` | 33 | `source: Variant` | `void` | 7 |
| `_load_save` | 58 | `—` | `void` | 12 |
| `target_of` | 95 | `definition: Dictionary` | `int` | 0 |
| `count` | 98 | `id: String` | `int` | 0 |
| `is_unlocked` | 101 | `id: String` | `bool` | 0 |
| `distinct_values` | 104 | `id: String` | `int` | 0 |
| `unlocked_date` | 107 | `id: String` | `String` | 0 |
| `definition` | 110 | `id: String` | `Dictionary` | 0 |
| `is_spoiler_locked` | 114 | `id: String` | `bool` | 0 |
| `display_name` | 118 | `id: String` | `String` | 1 |
| `display_description` | 123 | `id: String` | `String` | 1 |
| `progress_text` | 129 | `id: String` | `String` | 3 |
| `progress_ratio` | 141 | `id: String` | `float` | 1 |
| `category_name` | 146 | `category_id: String` | `String` | 2 |
| `in_category` | 152 | `category_id: String` | `Array` | 3 |
| `totals` | 161 | `category_id: String` | `Dictionary` | 2 |
| `record` | 172 | `event: String, context: Dictionary` | `Array[String]` | 14 |
| `grant` | 213 | `id: String` | `bool` | 4 |
| `_mark_unlocked` | 230 | `id: String` | `bool` | 1 |
| `evaluate_meta` | 240 | `—` | `Array[String]` | 6 |
| `_meta_ready` | 259 | `definition: Dictionary` | `bool` | 7 |
| `_context_matches` | 275 | `definition: Dictionary, context: Dictionary` | `bool` | 14 |
| `write` | 311 | `—` | `void` | 7 |

### `scripts/systems/altar.gd`（170 行，10 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 45 | `data: Dictionary, controller: Node` | `void` | 0 |
| `active` | 61 | `—` | `bool` | 0 |
| `player_inside` | 65 | `—` | `bool` | 1 |
| `damage_taken_multiplier` | 71 | `—` | `float` | 0 |
| `status_text` | 75 | `—` | `String` | 3 |
| `facts` | 84 | `—` | `Dictionary` | 0 |
| `tick` | 87 | `dt: float, world_ref: Node` | `void` | 8 |
| `_emit` | 113 | `world_ref: Node` | `void` | 6 |
| `_complete` | 137 | `world_ref: Node` | `void` | 0 |
| `_draw` | 149 | `—` | `void` | 4 |

### `scripts/systems/animation_atlas.gd`（57 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `frames` | 4 | `kind: String` | `SpriteFrames` | 5 |
| `boss_frames` | 26 | `id: String` | `SpriteFrames` | 5 |
| `boss_form` | 48 | `id: String, stage: int` | `Texture2D` | 2 |

### `scripts/systems/arena_view.gd`（668 行，24 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `sprite` | 5 | `key: String, p: Vector2, size: float, color: Color` | `void` | 2 |
| `_scatter` | 39 | `rng: RandomNumberGenerator, count: int, margin: float` | `Array` | 1 |
| `ensure_dressing` | 47 | `—` | `void` | 2 |
| `_dress_plain` | 66 | `rng: RandomNumberGenerator` | `void` | 3 |
| `_dress_frost` | 77 | `rng: RandomNumberGenerator` | `void` | 3 |
| `_dress_mire` | 87 | `rng: RandomNumberGenerator` | `void` | 2 |
| `_dress_wind` | 96 | `rng: RandomNumberGenerator` | `void` | 2 |
| `draw_dressing` | 105 | `—` | `void` | 3 |
| `_pts` | 224 | `raw: Array, o: Vector2` | `PackedVector2Array` | 1 |
| `_poly` | 233 | `raw: Array, o: Vector2, c: String, a: float` | `void` | 0 |
| `_path` | 237 | `raw: Array, o: Vector2, c: String, a: float, w: float` | `void` | 0 |
| `ensure_landmarks` | 241 | `—` | `void` | 2 |
| `_contact_shadow` | 254 | `b: Vector2, half: float` | `void` | 0 |
| `_landmark_bell_footing` | 261 | `—` | `void` | 0 |
| `_landmark_ice_pillar` | 284 | `—` | `void` | 0 |
| `_landmark_pier` | 308 | `—` | `void` | 1 |
| `_landmark_mast` | 331 | `—` | `void` | 0 |
| `draw_landmarks` | 359 | `—` | `void` | 3 |
| `_draw` | 370 | `—` | `void` | 44 |
| `draw_ward_links` | 523 | `—` | `void` | 3 |
| `draw_terrain` | 547 | `—` | `void` | 10 |
| `_draw_rubble` | 591 | `p: Vector2, radius: float` | `void` | 2 |
| `draw_map_theme` | 607 | `—` | `void` | 7 |
| `draw_home` | 637 | `—` | `void` | 7 |

### `scripts/systems/audio_cues.gd`（9 行，2 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `reset` | 4 | `—` | `void` | 0 |
| `tick` | 5 | `world: Node` | `void` | 2 |

### `scripts/systems/audio_system.gd`（158 行，13 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 24 | `—` | `void` | 11 |
| `apply_bus` | 58 | `bus: String` | `void` | 0 |
| `set_volume` | 63 | `value: float, bus: String, save: bool` | `void` | 1 |
| `set_muted` | 68 | `value: bool` | `void` | 0 |
| `save_settings` | 73 | `—` | `void` | 1 |
| `play_sfx` | 79 | `key: String, gain_db: float, cooldown: float, pitch: float` | `void` | 5 |
| `play_music` | 97 | `key: String` | `void` | 2 |
| `start_playlist_asset` | 102 | `key: String, advance: bool` | `void` | 4 |
| `_process` | 119 | `dt: float` | `void` | 2 |
| `footsteps` | 126 | `dt: float, moving: bool, dashing: bool` | `void` | 1 |
| `shutdown` | 133 | `—` | `void` | 3 |
| `_exit_tree` | 148 | `—` | `void` | 0 |
| `set_difficulty` | 151 | `difficulty: String` | `void` | 2 |

### `scripts/systems/backpack_system.gd`（49 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `entries` | 4 | `world: Node` | `Array[Dictionary]` | 5 |
| `can_move` | 12 | `world: Node, payload: Dictionary, target: String, slot: int, previous: String` | `bool` | 6 |
| `move` | 22 | `world: Node, payload: Dictionary, target: String, slot: int, previous: String` | `bool` | 6 |
| `name_of` | 40 | `world: Node, payload: Dictionary` | `String` | 4 |

### `scripts/systems/beacon.gd`（47 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 13 | `beacon_name: String, beacon_hp: float` | `void` | 0 |
| `take_damage` | 19 | `amount: float` | `bool` | 2 |
| `tick` | 30 | `dt: float` | `void` | 0 |
| `ratio` | 35 | `—` | `float` | 0 |
| `_draw` | 38 | `—` | `void` | 0 |

### `scripts/systems/boss_phase.gd`（4 行，1 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `for_ratio` | 3 | `ratio: float` | `int` | 0 |

### `scripts/systems/campaign_balance.gd`（15 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 5 | `source: Dictionary` | `void` | 0 |
| `power_at` | 6 | `position: int` | `float` | 1 |
| `hp_floor` | 11 | `kind: String, position: int, act_index: int, mode_hp: float, elite: bool` | `float` | 1 |

### `scripts/systems/campaign_world.gd`（101 行，13 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup_data` | 18 | `source: Dictionary` | `void` | 0 |
| `chapter` | 20 | `world: Node` | `void` | 6 |
| `setup_act` | 30 | `world: Node` | `void` | 8 |
| `validate_targets` | 49 | `world: Node` | `void` | 6 |
| `tick` | 61 | `dt: float, world: Node` | `void` | 8 |
| `switch_allowed` | 81 | `—` | `bool` | 0 |
| `boss_id` | 84 | `—` | `String` | 1 |
| `boss_entry` | 90 | `—` | `Dictionary` | 0 |
| `shop_available` | 91 | `world: Node` | `bool` | 0 |
| `price_multiplier` | 93 | `—` | `float` | 0 |
| `purchase` | 94 | `world: Node` | `void` | 1 |
| `enemy_modifier` | 97 | `enemy: Node2D, world: Node` | `void` | 2 |
| `region_color` | 101 | `—` | `Color` | 0 |

### `scripts/systems/cargo_system.gd`（34 行，6 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `reset` | 6 | `—` | `void` | 0 |
| `kind_of` | 7 | `id: String` | `String` | 0 |
| `award` | 9 | `world: Node, id: String, amount: int` | `bool` | 4 |
| `consume` | 19 | `world: Node, id: String, amount: int` | `bool` | 2 |
| `craft` | 24 | `world: Node, previous: String` | `bool` | 1 |
| `unlock_cache` | 30 | `world: Node` | `bool` | 1 |

### `scripts/systems/character_kit.gd`（132 行，14 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 24 | `profile: Dictionary` | `void` | 0 |
| `reset` | 35 | `—` | `void` | 0 |
| `ratio` | 42 | `—` | `float` | 0 |
| `text` | 49 | `—` | `String` | 1 |
| `act_note_text` | 55 | `—` | `String` | 0 |
| `on_hit` | 59 | `world: Node, enemy: Node2D, distance: float` | `void` | 4 |
| `on_kill` | 72 | `world: Node` | `void` | 2 |
| `set_act_modifier` | 80 | `modifier: Dictionary` | `void` | 0 |
| `_gain` | 84 | `amount: float` | `void` | 0 |
| `tick` | 88 | `dt: float, world: Node` | `void` | 8 |
| `damage_multiplier` | 113 | `enemy: Node2D` | `float` | 2 |
| `spend_all` | 121 | `—` | `float` | 0 |
| `mark_count` | 126 | `—` | `int` | 0 |
| `near_controlled` | 130 | `—` | `void` | 1 |

### `scripts/systems/combat_system.gd`（251 行，13 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `fire` | 7 | `world: Node` | `void` | 7 |
| `add_projectile` | 28 | `p: Vector2, v: Vector2, damage: float, friendly: bool, pierce: int, frost: bool, style: Dictionary` | `void` | 1 |
| `enemy_shot` | 35 | `_world: Node, p: Vector2, direction: Vector2, speed: float, damage: float` | `void` | 0 |
| `hurt_enemy` | 39 | `world: Node, enemy: Node2D, amount: float, critical: bool, element: String` | `void` | 11 |
| `hurt_player` | 76 | `world: Node, amount: float` | `void` | 3 |
| `hurt_ally` | 91 | `world: Node, amount: float` | `void` | 2 |
| `explode` | 97 | `world: Node, p: Vector2, radius: float, amount: float, friendly: bool` | `void` | 9 |
| `tick` | 115 | `dt: float, world: Node` | `void` | 22 |
| `swept_circle_time` | 168 | `start: Vector2, end: Vector2, center: Vector2, radius: float` | `float` | 3 |
| `enemy_beam` | 182 | `world: Node, start: Vector2, end: Vector2, radius: float, damage: float` | `void` | 3 |
| `cast_skill` | 193 | `world: Node, spent: float` | `void` | 8 |
| `shot_style` | 227 | `world: Node, target: Node2D` | `Dictionary` | 0 |
| `guide` | 230 | `bullet: Dictionary, dt: float, world: Node` | `void` | 10 |

### `scripts/systems/debug_director.gd`（653 行，46 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_init` | 31 | `controller: Node` | `void` | 0 |
| `note` | 37 | `text: String` | `void` | 2 |
| `enter_session` | 48 | `—` | `void` | 2 |
| `exit_session` | 67 | `—` | `void` | 1 |
| `sandbox_paths` | 76 | `—` | `Array[String]` | 0 |
| `jump_chapter` | 82 | `chapter_id: String` | `String` | 3 |
| `jump_ending` | 108 | `ending_id: String` | `String` | 7 |
| `jump_legacy` | 140 | `mode_id: String, difficulty: String, stage_index: int, cycle: int` | `String` | 0 |
| `run_combat_action` | 152 | `action_id: String` | `String` | 8 |
| `set_difficulty` | 203 | `difficulty: String` | `String` | 1 |
| `find_path` | 212 | `target: String` | `Dictionary` | 1 |
| `find_ending_path` | 220 | `route: String, ending_id: String` | `Dictionary` | 0 |
| `_search` | 224 | `graph: Story, route: String, target_chapter: String, target_ending: String` | `Dictionary` | 9 |
| `_push_state` | 260 | `queue: Array, seen: Dictionary, chapter_id: String, state: Dictionary, path: Array` | `void` | 1 |
| `_state_key` | 267 | `chapter_id: String, flags: Dictionary, options: Array` | `String` | 1 |
| `_active_flags` | 275 | `flags: Dictionary` | `Array` | 2 |
| `_open_chapter` | 283 | `entry: Dictionary, state: Dictionary` | `void` | 4 |
| `_available_options` | 293 | `entry: Dictionary, state: Dictionary` | `Array` | 2 |
| `_apply_option` | 300 | `state: Dictionary, option: Dictionary` | `Dictionary` | 3 |
| `_apply_symbolic` | 311 | `effect: Dictionary, state: Dictionary` | `void` | 5 |
| `_condition_ok` | 322 | `condition: Dictionary, state: Dictionary` | `bool` | 1 |
| `_resolve_next` | 329 | `entry: Dictionary, state: Dictionary` | `String` | 2 |
| `_symbolic_ending` | 335 | `route: String, state: Dictionary` | `String` | 7 |
| `_replay` | 351 | `graph: Story, route: String, path: Array` | `Story` | 1 |
| `_fresh_route` | 362 | `graph: Story, route: String` | `Story` | 0 |
| `_inject_missing_prerequisites` | 369 | `chapter_id: String` | `void` | 8 |
| `_probe_echo_variants` | 389 | `entry: Dictionary, missing: Array[String]` | `void` | 3 |
| `_injected_suffix` | 395 | `—` | `String` | 1 |
| `_ending_flags` | 400 | `ending_id: String` | `Array[String]` | 4 |
| `_character_index` | 412 | `route: String` | `int` | 2 |
| `_graph` | 418 | `—` | `Story` | 0 |
| `_prepare_jump` | 424 | `—` | `void` | 0 |
| `_release_transient` | 430 | `—` | `void` | 0 |
| `_force_clear_chapter` | 433 | `—` | `void` | 10 |
| `_force_fail_chapter` | 470 | `—` | `void` | 3 |
| `reset_run` | 481 | `—` | `String` | 0 |
| `reset_sandbox` | 490 | `—` | `String` | 3 |
| `backup_real_progress` | 505 | `—` | `Dictionary` | 3 |
| `list_backups` | 518 | `—` | `Array[String]` | 3 |
| `_test_guard` | 536 | `path: String` | `bool` | 4 |
| `clear_real_progress` | 550 | `—` | `String` | 5 |
| `restore_latest_backup` | 571 | `—` | `String` | 7 |
| `real_progress_summary` | 598 | `—` | `Dictionary` | 0 |
| `sandbox_progress_summary` | 611 | `—` | `Dictionary` | 1 |
| `combat_actions` | 627 | `—` | `Array` | 0 |
| `combat_action_label` | 649 | `action_id: String` | `String` | 2 |

### `scripts/systems/depth_view.gd`（151 行，6 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_draw` | 9 | `—` | `void` | 3 |
| `draw_ground` | 14 | `—` | `void` | 22 |
| `draw_overlay` | 65 | `—` | `void` | 27 |
| `field` | 122 | `row: int, state: int, point: Vector2, size: float` | `void` | 1 |
| `draw_marker` | 127 | `point: Vector2, id: String, color: Color` | `void` | 1 |
| `draw_boss_bars` | 140 | `boss: Node` | `void` | 2 |

### `scripts/systems/difficulty_curve.gd`（253 行，21 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 26 | `source: Dictionary` | `void` | 0 |
| `load_from` | 31 | `path: String` | `bool` | 2 |
| `positions` | 46 | `—` | `int` | 0 |
| `curve_at` | 52 | `key: String, position: int` | `float` | 1 |
| `act_profile` | 60 | `act_index: int` | `float` | 1 |
| `mode_value` | 66 | `difficulty: String, key: String` | `float` | 1 |
| `enemy_hp_multiplier` | 79 | `position: int, act_index: int, difficulty: String` | `float` | 0 |
| `enemy_damage_multiplier` | 82 | `position: int, act_index: int, difficulty: String` | `float` | 0 |
| `budget_multiplier` | 85 | `position: int, act_index: int, difficulty: String` | `float` | 0 |
| `swarm_budget_base` | 99 | `—` | `float` | 0 |
| `swarm_kinds` | 104 | `—` | `Array` | 0 |
| `swarm_hard_cap_bonus` | 109 | `—` | `int` | 0 |
| `spawn_multiplier` | 113 | `position: int, act_index: int, difficulty: String` | `float` | 0 |
| `extra_elites` | 117 | `position: int, act_index: int` | `int` | 0 |
| `surge_state` | 126 | `act_elapsed: float, difficulty: String` | `Dictionary` | 4 |
| `windup_seconds` | 156 | `base: float, difficulty: String` | `float` | 0 |
| `windup_cap` | 162 | `position: int, difficulty: String` | `int` | 0 |
| `legacy_windup_cap` | 184 | `stage_index: int` | `int` | 0 |
| `recovery_fraction` | 192 | `difficulty: String` | `float` | 1 |
| `recovery_sources` | 198 | `—` | `Array` | 0 |
| `validate` | 205 | `—` | `Array[String]` | 18 |

### `scripts/systems/discovery_archive.gd`（27 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_init` | 7 | `—` | `void` | 5 |
| `observe` | 14 | `id: String, defeated: bool` | `void` | 2 |
| `flush` | 19 | `allowed: bool` | `void` | 4 |
| `tick` | 25 | `dt: float, allowed: bool` | `void` | 1 |

### `scripts/systems/effects_system.gd`（187 行，12 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `burst` | 10 | `p: Vector2, color: Color, count: int` | `void` | 1 |
| `ring` | 14 | `p: Vector2, radius: float, color: Color` | `void` | 1 |
| `text` | 18 | `p: Vector2, value: String, color: Color, size: int` | `void` | 1 |
| `damage_number` | 50 | `p: Vector2, amount: float, critical: bool` | `void` | 6 |
| `_damage_text` | 76 | `item: Dictionary` | `String` | 0 |
| `note_kill` | 87 | `p: Vector2, critical: bool` | `void` | 2 |
| `flush_combo` | 99 | `sfx: Callable` | `int` | 2 |
| `combo_pending` | 115 | `—` | `int` | 0 |
| `death_echo` | 118 | `actor: Node2D` | `void` | 2 |
| `tick` | 123 | `dt: float` | `void` | 10 |
| `clear` | 155 | `—` | `void` | 0 |
| `_draw` | 165 | `—` | `void` | 6 |

### `scripts/systems/encounter_system.gd`（21 行，2 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `reset` | 5 | `—` | `void` | 0 |
| `tick` | 8 | `dt: float, world: Node` | `void` | 5 |

### `scripts/systems/expedition_system.gd`（119 行，9 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `reset_run` | 20 | `—` | `void` | 0 |
| `setup` | 23 | `act: int` | `void` | 0 |
| `blocks_spawn` | 29 | `—` | `bool` | 0 |
| `complete` | 30 | `—` | `bool` | 0 |
| `target_text` | 31 | `—` | `String` | 0 |
| `tick` | 35 | `dt: float, world: Node` | `void` | 16 |
| `interact` | 70 | `world: Node` | `bool` | 3 |
| `render_choice` | 79 | `world: Node` | `void` | 2 |
| `resolve` | 91 | `world: Node, accept: bool` | `void` | 11 |

### `scripts/systems/experience_gems.gd`（40 行，2 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `deposit` | 8 | `gems: Array[Dictionary], position: Vector2, value: int` | `void` | 4 |
| `collect` | 24 | `gems: Array[Dictionary], player_position: Vector2, magnet: float, dt: float` | `Dictionary` | 3 |

### `scripts/systems/game_data.gd`（51 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_init` | 22 | `—` | `void` | 0 |
| `read_json` | 41 | `path: String` | `Variant` | 0 |
| `mode_index` | 47 | `id: String` | `int` | 2 |

### `scripts/systems/ground_light.gd`（106 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_ready` | 37 | `—` | `void` | 0 |
| `_process` | 48 | `_dt: float` | `void` | 0 |
| `make_pool` | 55 | `—` | `GradientTexture2D` | 0 |
| `pool` | 72 | `p: Vector2, radius: float, tint: Color, strength: float` | `void` | 1 |
| `_draw` | 79 | `—` | `void` | 9 |

### `scripts/systems/item_system.gd`（285 行，21 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 40 | `items_data: Variant, slot_count: int` | `void` | 10 |
| `definition` | 71 | `id: String` | `Dictionary` | 2 |
| `count_owned` | 77 | `—` | `int` | 0 |
| `owns` | 80 | `id: String` | `bool` | 0 |
| `grant` | 84 | `id: String` | `bool` | 4 |
| `cooldown_left` | 96 | `id: String` | `float` | 0 |
| `ready` | 99 | `id: String` | `bool` | 0 |
| `use_slot` | 103 | `world: Node, index: int` | `bool` | 1 |
| `use` | 109 | `world: Node, id: String` | `bool` | 14 |
| `_use_spin` | 162 | `world: Node, id: String, entry: Dictionary` | `void` | 0 |
| `_use_shock` | 167 | `world: Node, id: String, entry: Dictionary` | `void` | 2 |
| `detonate` | 176 | `world: Node, bomb: Dictionary` | `void` | 0 |
| `tick` | 184 | `dt: float, world: Node` | `void` | 10 |
| `_apply_spin` | 217 | `world: Node, active: Dictionary` | `void` | 8 |
| `clear` | 239 | `—` | `void` | 0 |
| `action_for_slot` | 246 | `index: int` | `String` | 1 |
| `key_label_for` | 253 | `id: String` | `String` | 0 |
| `pending_count` | 257 | `—` | `int` | 0 |
| `status_text` | 261 | `—` | `String` | 3 |
| `purchasable` | 277 | `—` | `Array` | 2 |
| `clear_enemy_bullets` | 284 | `world: Node, at: Vector2, radius: float` | `void` | 0 |

### `scripts/systems/keymap_text.gd`（101 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `label_for` | 28 | `action: String, separator: String` | `String` | 3 |
| `event_text` | 38 | `event: InputEvent` | `String` | 5 |
| `entries` | 57 | `rows: Array` | `Array` | 2 |
| `hint_line` | 72 | `rows: Array` | `String` | 3 |
| `validate` | 85 | `rows: Array, where: String` | `Array[String]` | 5 |

### `scripts/systems/lamp.gd`（110 行，8 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 20 | `data: Dictionary` | `void` | 0 |
| `is_lit` | 28 | `—` | `bool` | 0 |
| `ratio` | 31 | `—` | `float` | 0 |
| `charge_tick` | 35 | `dt: float, in_range: bool` | `bool` | 5 |
| `snuff_tick` | 56 | `dt: float, pressure: float` | `bool` | 4 |
| `extinguish` | 71 | `—` | `void` | 1 |
| `tick` | 81 | `dt: float` | `void` | 0 |
| `_draw` | 86 | `—` | `void` | 6 |

### `scripts/systems/lamp_chain.gd`（188 行，17 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 31 | `mission: Dictionary` | `void` | 2 |
| `nodes` | 47 | `—` | `Array` | 0 |
| `count` | 50 | `—` | `int` | 0 |
| `lit_count` | 53 | `—` | `int` | 2 |
| `all_lit` | 60 | `—` | `bool` | 0 |
| `any_lit` | 63 | `—` | `bool` | 0 |
| `nearest_lamp` | 66 | `from: Vector2` | `Node2D` | 2 |
| `tick` | 73 | `dt: float, world: Node` | `void` | 2 |
| `_charge_lamp` | 84 | `lamp: Node2D, dt: float, world: Node` | `void` | 2 |
| `_snuff_lamp` | 97 | `lamp: Node2D, dt: float, world: Node` | `void` | 7 |
| `_apply_halo` | 122 | `lamp: Node2D, world: Node` | `void` | 4 |
| `_repair_beacon` | 133 | `dt: float, world: Node` | `void` | 2 |
| `extinguish_in` | 142 | `p: Vector2, radius: float` | `int` | 3 |
| `extinguish_on_beam` | 154 | `start: Vector2, end: Vector2, radius: float` | `int` | 3 |
| `_point_segment_distance` | 166 | `p: Vector2, a: Vector2, b: Vector2` | `float` | 1 |
| `status_text` | 175 | `—` | `String` | 3 |
| `facts` | 187 | `—` | `Dictionary` | 0 |

### `scripts/systems/map_theme.gd`（215 行，18 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 28 | `entry: Dictionary, world: Node` | `void` | 2 |
| `tint` | 53 | `—` | `String` | 0 |
| `active` | 56 | `—` | `bool` | 0 |
| `uses_inertia` | 60 | `—` | `bool` | 0 |
| `friction` | 63 | `—` | `float` | 0 |
| `accel` | 66 | `—` | `float` | 0 |
| `enemy_friction` | 69 | `—` | `float` | 0 |
| `speed_multiplier` | 73 | `p: Vector2` | `float` | 3 |
| `push_vector` | 82 | `—` | `Vector2` | 0 |
| `tick` | 85 | `dt: float, world: Node` | `void` | 2 |
| `_tick_mire` | 97 | `dt: float, world: Node` | `void` | 9 |
| `_tick_wind` | 142 | `dt: float, world: Node` | `void` | 5 |
| `rewards_open` | 169 | `—` | `bool` | 1 |
| `wind_shield_at` | 175 | `p: Vector2, wind_dir: Vector2` | `float` | 0 |
| `resolve` | 179 | `p: Vector2, radius: float` | `Vector2` | 0 |
| `clear` | 182 | `—` | `void` | 0 |
| `status_text` | 190 | `—` | `String` | 7 |
| `facts` | 214 | `—` | `Dictionary` | 0 |

### `scripts/systems/oath_bell.gd`（193 行，14 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 38 | `data: Dictionary` | `void` | 0 |
| `sync_hp` | 52 | `—` | `void` | 1 |
| `bind_target` | 61 | `target: Node2D` | `void` | 0 |
| `active_oaths` | 66 | `—` | `int` | 0 |
| `tolling` | 69 | `—` | `bool` | 0 |
| `status_text` | 73 | `—` | `String` | 2 |
| `facts` | 80 | `—` | `Dictionary` | 0 |
| `tick` | 83 | `dt: float, world: Node` | `void` | 8 |
| `_begin_toll` | 114 | `world: Node, target: Node2D` | `void` | 0 |
| `_account_damage` | 127 | `target: Node2D` | `void` | 1 |
| `_break_oath` | 133 | `world: Node, target: Node2D` | `void` | 2 |
| `_fail_toll` | 152 | `world: Node, target: Node2D` | `void` | 2 |
| `_apply_oath_regen` | 172 | `dt: float, target: Node2D` | `void` | 2 |
| `_draw` | 179 | `—` | `void` | 2 |

### `scripts/systems/path_network.gd`（81 行，8 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 15 | `bounds: Rect2, obstacles: Array, rectangles: Array` | `void` | 2 |
| `walkable` | 27 | `p: Vector2, radius: float` | `bool` | 5 |
| `visible` | 34 | `a: Vector2, b: Vector2, radius: float` | `bool` | 2 |
| `cell` | 39 | `p: Vector2` | `Vector2i` | 0 |
| `closest_open` | 42 | `id: Vector2i` | `Vector2i` | 5 |
| `begin_frame` | 50 | `enemies: Array` | `void` | 3 |
| `waypoint` | 56 | `id: int, start: Vector2, target: Vector2` | `Vector2` | 6 |
| `resolve` | 70 | `from: Vector2, to: Vector2, radius: float` | `Vector2` | 5 |

### `scripts/systems/reaction_system.gd`（86 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `clear` | 10 | `—` | `void` | 0 |
| `has` | 15 | `enemy: Node2D, tag: String` | `bool` | 0 |
| `apply` | 18 | `enemy: Node2D, tag: String, duration: float` | `void` | 3 |
| `hit` | 26 | `world: Node, enemy: Node2D, tag: String, damage: float` | `void` | 10 |
| `tick` | 56 | `dt: float, world: Node` | `void` | 18 |

### `scripts/systems/recovery_budget.gd`（101 行，8 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 35 | `curve, mode: String` | `void` | 0 |
| `begin_act` | 47 | `ratio_in: float, max_hp: float, index: int` | `void` | 0 |
| `remaining` | 54 | `—` | `float` | 0 |
| `exhausted` | 57 | `—` | `bool` | 1 |
| `ratio` | 62 | `—` | `float` | 1 |
| `request` | 69 | `amount: float` | `float` | 2 |
| `status_text` | 81 | `—` | `String` | 3 |
| `validate_table` | 93 | `table: Dictionary` | `Array[String]` | 2 |

### `scripts/systems/rest_system.gd`（83 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `roll` | 12 | `source: Dictionary, rng: RandomNumberGenerator, count: int` | `Array` | 3 |
| `risk_offer` | 27 | `source: Dictionary, rng: RandomNumberGenerator` | `Dictionary` | 0 |
| `can_afford` | 30 | `world: Node, entry: Dictionary` | `bool` | 0 |
| `apply` | 36 | `world: Node, entry: Dictionary, source: Dictionary` | `String` | 5 |

### `scripts/systems/run_inventory.gd`（123 行，9 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `reset_stage` | 13 | `—` | `void` | 0 |
| `roll` | 17 | `pool: Array, rng: RandomNumberGenerator, player: Node2D` | `Array` | 2 |
| `acquire` | 28 | `id: String, player: Node2D` | `bool` | 2 |
| `use_supply` | 47 | `id: String, world: Node` | `bool` | 4 |
| `orbital_positions` | 68 | `player: Node2D` | `Array[Vector2]` | 1 |
| `tick` | 74 | `dt: float, world: Node` | `void` | 10 |
| `on_kill` | 103 | `world: Node, enemy: Node2D` | `void` | 2 |
| `stock` | 111 | `id: String, amount: int` | `int` | 1 |
| `restock` | 120 | `—` | `void` | 1 |

### `scripts/systems/run_metrics.gd`（293 行，15 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_init` | 90 | `—` | `void` | 0 |
| `reset` | 94 | `—` | `void` | 0 |
| `begin_chapter` | 122 | `id: String` | `void` | 0 |
| `begin_attempt` | 130 | `—` | `void` | 0 |
| `begin_act` | 134 | `index: int` | `void` | 0 |
| `note_spawn_opportunity` | 140 | `—` | `void` | 0 |
| `note_spawn` | 145 | `source: String, outcome: String, kind: String, combo: String` | `void` | 3 |
| `note_attack_started` | 180 | `—` | `void` | 0 |
| `note_attack_blocked` | 186 | `reason: String` | `void` | 2 |
| `attack_attempts_total` | 194 | `—` | `int` | 0 |
| `attack_rate` | 200 | `seconds: float` | `float` | 0 |
| `sample` | 205 | `dt: float, world: Node` | `void` | 5 |
| `current_threat_cost` | 237 | `world: Node` | `float` | 2 |
| `snapshot` | 246 | `world: Node` | `Dictionary` | 2 |
| `to_json` | 292 | `world: Node` | `String` | 0 |

### `scripts/systems/run_save.gd`（203 行，14 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_init` | 13 | `target: String` | `void` | 0 |
| `script_names` | 14 | `object: Object` | `Array[String]` | 3 |
| `capture` | 23 | `object: Object, omit: Array` | `Dictionary` | 6 |
| `apply` | 33 | `object: Object, values: Dictionary` | `void` | 3 |
| `resume_state` | 39 | `world: Node` | `String` | 2 |
| `snapshot` | 45 | `world: Node` | `Dictionary` | 8 |
| `save` | 62 | `world: Node, isolated_test: bool` | `bool` | 10 |
| `_read` | 82 | `target: String, world: Node` | `Dictionary` | 33 |
| `exists` | 122 | `world: Node` | `bool` | 0 |
| `restore` | 123 | `world: Node` | `bool` | 31 |
| `_remap` | 183 | `values: Dictionary, ids: Dictionary` | `Dictionary` | 2 |
| `checkpoint` | 188 | `world: Node, rest: bool` | `void` | 3 |
| `retire` | 194 | `world: Node` | `void` | 3 |
| `digest` | 200 | `bytes: PackedByteArray` | `String` | 0 |

### `scripts/systems/scene_art.gd`（26 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `region` | 4 | `id: String` | `Texture2D` | 1 |
| `object` | 8 | `row: int, state: int` | `Texture2D` | 0 |
| `piece` | 10 | `name: String, at: Vector2i, layout: Vector2i` | `Texture2D` | 2 |
| `prop` | 20 | `id: int` | `Texture2D` | 0 |
| `status` | 23 | `id: String` | `Texture2D` | 1 |

### `scripts/systems/scene_script.gd`（19 行，2 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `normalize` | 3 | `lines: Array` | `Array` | 3 |
| `joined` | 12 | `lines: Array` | `String` | 3 |

### `scripts/systems/spatial_grid.gd`（39 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `cell` | 6 | `p: Vector2` | `Vector2i` | 0 |
| `rebuild` | 8 | `actors: Array` | `void` | 3 |
| `query_rect` | 15 | `bounds: Rect2` | `Array` | 4 |
| `query_circle` | 25 | `p: Vector2, radius: float` | `Array` | 0 |
| `separation` | 28 | `actor: Node2D` | `Vector2` | 3 |

### `scripts/systems/spawn_director.gd`（253 行，18 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `combos_available` | 9 | `world: Node` | `Array` | 2 |
| `pick_combo` | 17 | `world: Node` | `Dictionary` | 4 |
| `apply_elite_aura` | 36 | `world: Node` | `void` | 7 |
| `choose_kind` | 56 | `world: Node` | `String` | 4 |
| `position_for` | 97 | `world: Node, radius: float` | `Vector2` | 4 |
| `warmup_seconds` | 115 | `world: Node` | `float` | 0 |
| `threat_budget` | 127 | `world: Node` | `float` | 1 |
| `can_afford` | 138 | `world: Node, kind: String` | `bool` | 3 |
| `cost_of` | 151 | `kind: String` | `float` | 0 |
| `role_of` | 156 | `world: Node, kind: String` | `String` | 2 |
| `role_quota` | 166 | `world: Node, role: String` | `int` | 1 |
| `role_counts` | 175 | `world: Node` | `Dictionary` | 2 |
| `quota_allows` | 189 | `world: Node, kind: String` | `bool` | 1 |
| `swarm_budget` | 197 | `world: Node` | `float` | 1 |
| `swarm_spent` | 210 | `world: Node` | `float` | 3 |
| `batch_size` | 221 | `world: Node, kind: String` | `int` | 4 |
| `squad_spread` | 235 | `world: Node` | `float` | 0 |
| `squad_offsets` | 242 | `count: int, spread: float` | `Array` | 2 |

### `scripts/systems/stage_director.gd`（487 行，41 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 72 | `stage_data: Array` | `void` | 0 |
| `is_chronicle` | 75 | `—` | `bool` | 0 |
| `set_mission` | 79 | `source: Dictionary` | `void` | 0 |
| `acts` | 86 | `—` | `Array` | 1 |
| `act_count` | 92 | `—` | `int` | 0 |
| `is_final_act` | 95 | `—` | `bool` | 0 |
| `current_act` | 98 | `—` | `Dictionary` | 0 |
| `act_value` | 103 | `key: String, fallback: Variant` | `Variant` | 1 |
| `current_events` | 109 | `—` | `Array` | 0 |
| `act_kind` | 114 | `—` | `String` | 0 |
| `_enter_act` | 122 | `next_index: int, _silent: bool` | `void` | 5 |
| `next_act` | 152 | `—` | `bool` | 2 |
| `finish_act` | 163 | `—` | `void` | 2 |
| `act_text` | 173 | `—` | `String` | 1 |
| `act_brief_text` | 178 | `—` | `String` | 0 |
| `current` | 183 | `—` | `Dictionary` | 6 |
| `legacy_stage` | 213 | `—` | `Dictionary` | 3 |
| `reset_stage` | 225 | `next_index: int` | `void` | 1 |
| `tick` | 251 | `dt: float` | `bool` | 5 |
| `chronicle_tick` | 271 | `—` | `bool` | 10 |
| `has_warden` | 313 | `—` | `bool` | 1 |
| `objective_met` | 322 | `—` | `bool` | 3 |
| `mark_target_down` | 337 | `—` | `void` | 3 |
| `mark_warden_down` | 348 | `—` | `void` | 1 |
| `finish_mission` | 353 | `—` | `void` | 1 |
| `fail_mission` | 359 | `reason: String` | `void` | 1 |
| `kill_target` | 373 | `—` | `int` | 0 |
| `needs_kills` | 377 | `—` | `bool` | 0 |
| `objective_text` | 380 | `—` | `String` | 4 |
| `progress_text` | 401 | `—` | `String` | 5 |
| `warden_requested` | 426 | `—` | `bool` | 0 |
| `windup_cap` | 438 | `—` | `int` | 1 |
| `route_position` | 444 | `—` | `int` | 1 |
| `hp_scale` | 456 | `—` | `float` | 0 |
| `damage_scale` | 460 | `—` | `float` | 0 |
| `curve_active` | 465 | `—` | `bool` | 0 |
| `curve_hp` | 468 | `—` | `float` | 1 |
| `curve_damage` | 473 | `—` | `float` | 1 |
| `mission_hp_scale` | 479 | `—` | `float` | 0 |
| `mission_damage_scale` | 482 | `—` | `float` | 0 |
| `pressure_value` | 486 | `—` | `float` | 0 |

### `scripts/systems/story_archive.gd`（87 行，7 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_init` | 15 | `path: String` | `void` | 9 |
| `remember` | 33 | `id: String` | `void` | 1 |
| `record_ending` | 40 | `id: String, labels: Array` | `bool` | 3 |
| `record_echoes` | 52 | `keys: Array` | `Array[String]` | 4 |
| `echo_count` | 66 | `—` | `int` | 2 |
| `record` | 73 | `won: bool, cycle: int` | `void` | 1 |
| `write` | 78 | `—` | `void` | 2 |

### `scripts/systems/story_graph.gd`（1272 行，77 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup_levels` | 57 | `source: Dictionary` | `void` | 0 |
| `_init` | 60 | `source: Dictionary, archive: RefCounted` | `void` | 6 |
| `_load_enemy_names` | 75 | `—` | `void` | 3 |
| `load_routes` | 84 | `—` | `void` | 5 |
| `add_chapters` | 98 | `source: Array` | `void` | 3 |
| `as_list` | 111 | `value: Variant` | `Array` | 2 |
| `start_route` | 120 | `route_id: String, archive: RefCounted` | `String` | 5 |
| `current_of_route` | 144 | `route_id: String` | `String` | 2 |
| `chapter` | 150 | `id: String` | `Dictionary` | 0 |
| `flag_label` | 153 | `id: String` | `String` | 0 |
| `flag_desc` | 156 | `id: String` | `String` | 0 |
| `flag_persists` | 159 | `id: String` | `bool` | 0 |
| `speaker_info` | 165 | `name: String` | `Dictionary` | 2 |
| `declared_speakers` | 181 | `—` | `Array[String]` | 3 |
| `chapter_lines` | 191 | `id: String` | `Array` | 0 |
| `_all_lines` | 197 | `entry: Dictionary` | `Array` | 7 |
| `_collect_lines` | 214 | `source: Variant, into: Array` | `void` | 3 |
| `begin` | 221 | `id: String` | `void` | 1 |
| `title_of` | 227 | `id: String` | `String` | 0 |
| `route_meta` | 231 | `route_id: String` | `Dictionary` | 2 |
| `route_ids` | 238 | `—` | `Array[String]` | 1 |
| `route_of` | 244 | `id: String` | `String` | 0 |
| `position_of` | 257 | `id: String` | `int` | 2 |
| `_positions_for` | 267 | `route_id: String` | `Dictionary` | 6 |
| `test` | 294 | `condition: Dictionary` | `bool` | 0 |
| `matches` | 299 | `condition: Dictionary, state_flags: Dictionary, state_relations: Dictionary, state_options: Array, state_facts: Dictionary` | `bool` | 14 |
| `apply` | 327 | `effects: Array, context: Dictionary` | `Dictionary` | 4 |
| `note_issue` | 341 | `message: String` | `void` | 1 |
| `apply_one` | 345 | `entry: Dictionary, result: Dictionary` | `void` | 15 |
| `merge_battle` | 379 | `target: Dictionary, source: Dictionary` | `void` | 8 |
| `intro_lines` | 400 | `id: String` | `Array` | 2 |
| `variant_rewards` | 408 | `id: String` | `Dictionary` | 4 |
| `options_for` | 420 | `id: String` | `Array` | 2 |
| `has_choice` | 427 | `id: String` | `bool` | 0 |
| `choose` | 430 | `id: String, option_id: String, context: Dictionary` | `Dictionary` | 6 |
| `push_log` | 448 | `title: String, messages: Array, kind: String` | `void` | 1 |
| `finish_chapter` | 455 | `id: String, context: Dictionary` | `Dictionary` | 2 |
| `advance` | 465 | `id: String` | `Dictionary` | 1 |
| `complete` | 473 | `id: String, context: Dictionary` | `Dictionary` | 0 |
| `resolve_next` | 480 | `id: String` | `String` | 2 |
| `resolve_ending` | 487 | `—` | `Dictionary` | 14 |
| `ledger` | 519 | `only_persist: bool` | `Array` | 3 |
| `relation_snapshot` | 529 | `—` | `Array` | 1 |
| `take_achievements` | 536 | `—` | `Array[String]` | 0 |
| `declared_achievements` | 542 | `—` | `Array[String]` | 7 |
| `_all_effects` | 555 | `entry: Dictionary` | `Array` | 2 |
| `consume_pending` | 565 | `—` | `Dictionary` | 0 |
| `mission_for` | 573 | `id: String` | `Dictionary` | 3 |
| `_merge_level` | 639 | `id: String, objective: Dictionary` | `void` | 6 |
| `_parse_lamps` | 658 | `objective: Dictionary` | `Array` | 2 |
| `_parse_bell` | 674 | `objective: Dictionary` | `Dictionary` | 1 |
| `_parse_altar` | 691 | `objective: Dictionary` | `Dictionary` | 3 |
| `_merge_objective` | 703 | `objective: Dictionary, patch: Dictionary, changes: Array` | `void` | 29 |
| `enemy_label` | 790 | `kind: String` | `String` | 0 |
| `ally_label` | 793 | `id: String` | `String` | 0 |
| `validate` | 800 | `—` | `Array[String]` | 36 |
| `reachability` | 891 | `—` | `Dictionary` | 10 |
| `_advance` | 928 | `state: Dictionary, result: Dictionary, stack: Array` | `void` | 4 |
| `_symbolic_state` | 944 | `id: String, state_flags: Dictionary, state_relations: Dictionary, state_options: Array, option: Variant` | `Dictionary` | 4 |
| `_apply_symbolic` | 956 | `effect: Dictionary, state: Dictionary` | `void` | 3 |
| `_clear_branches` | 963 | `id: String, state: Dictionary` | `Array` | 8 |
| `_symbolic_test` | 983 | `condition: Dictionary, state: Dictionary` | `bool` | 2 |
| `_symbolic_ending` | 994 | `state: Dictionary` | `String` | 7 |
| `_acyclic` | 1011 | `—` | `bool` | 2 |
| `_has_cycle` | 1018 | `id: String, colors: Dictionary` | `bool` | 4 |
| `_enemy_known` | 1031 | `kind: String` | `bool` | 2 |
| `_validate_lamp` | 1039 | `lamp: Variant, chapter_id: String, issues: Array[String]` | `void` | 4 |
| `_validate_altar` | 1054 | `altar: Variant, chapter_id: String, issues: Array[String], known: Callable` | `void` | 9 |
| `_validate_bell` | 1078 | `bell: Variant, chapter_id: String, issues: Array[String], known: Callable` | `void` | 8 |
| `_validate_acts` | 1105 | `source: Variant, chapter_id: String, issues: Array[String]` | `void` | 26 |
| `_validate_after` | 1174 | `lines: Array, where: String, issues: Array[String]` | `void` | 5 |
| `_validate_map` | 1189 | `wanted: Variant, chapter_id: String, issues: Array[String]` | `void` | 5 |
| `_validate_lines` | 1206 | `entry: Dictionary, chapter_id: String, issues: Array[String]` | `void` | 6 |
| `_validate_effects` | 1223 | `effects: Array, where: String, issues: Array[String], variants: bool` | `void` | 13 |
| `_validate_battle` | 1248 | `battle: Dictionary, where: String, issues: Array[String]` | `void` | 6 |
| `_validate_reward` | 1260 | `reward: Dictionary, where: String, issues: Array[String]` | `void` | 2 |
| `_validate_condition` | 1265 | `condition: Dictionary, where: String, issues: Array[String]` | `void` | 5 |

### `scripts/systems/terrain.gd`（374 行，19 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 45 | `entry: Dictionary, source_rng: RandomNumberGenerator, world: Node` | `void` | 1 |
| `clear` | 56 | `—` | `void` | 0 |
| `placement_failures` | 69 | `—` | `Array[String]` | 0 |
| `_valid_spot` | 75 | `p: Vector2, radius: float, world: Node, spacing: float` | `bool` | 13 |
| `_declared_targets` | 116 | `world: Node` | `Array[Vector2]` | 10 |
| `_as_point` | 143 | `value: Variant` | `Variant` | 2 |
| `_pick` | 151 | `world: Node, radius: float, spacing: float, label: String` | `Variant` | 2 |
| `_place_obstacles` | 161 | `world: Node` | `void` | 3 |
| `_place_hazards` | 177 | `world: Node` | `void` | 3 |
| `_place_rewards` | 196 | `world: Node` | `void` | 3 |
| `tick` | 216 | `dt: float, world: Node, rewards_open: bool` | `void` | 2 |
| `_tick_hazards` | 223 | `dt: float, world: Node` | `void` | 10 |
| `_player_inside` | 267 | `world: Node, zone: Dictionary` | `bool` | 1 |
| `_tick_rewards` | 272 | `dt: float, world: Node` | `void` | 4 |
| `_grant` | 286 | `world: Node, item: Dictionary` | `void` | 1 |
| `wind_shield_at` | 307 | `p: Vector2, wind_dir: Vector2` | `float` | 4 |
| `resolve` | 329 | `p: Vector2, radius: float` | `Vector2` | 3 |
| `status_text` | 346 | `—` | `String` | 7 |
| `facts` | 365 | `—` | `Dictionary` | 2 |

### `scripts/systems/threat_hint.gd`（136 行，7 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 19 | `vision_radius: float` | `void` | 0 |
| `refresh` | 27 | `world: Node, radius_override: float` | `void` | 2 |
| `collect` | 44 | `origin: Vector2, enemies: Array, visible_radius: float, arena: Rect2, ring_radius: float, limit: int` | `Array[Dictionary]` | 8 |
| `collect_field` | 74 | `world: Node, visible_radius: float, ring_radius: float, arena: Rect2` | `Array[Dictionary]` | 9 |
| `urgency_for` | 101 | `enemy: Node2D` | `float` | 1 |
| `pulse_scale` | 107 | `time: float, reduced_motion: bool` | `float` | 0 |
| `_draw` | 111 | `—` | `void` | 4 |

### `scripts/systems/tutorial_state.gd`（56 行，7 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_init` | 13 | `save_path: String` | `void` | 0 |
| `load_seen` | 17 | `—` | `void` | 4 |
| `has_seen` | 31 | `key: String` | `bool` | 0 |
| `mark_seen` | 35 | `key: String` | `bool` | 1 |
| `first_time` | 43 | `key: String` | `bool` | 0 |
| `forget_all` | 46 | `—` | `void` | 0 |
| `write` | 50 | `—` | `void` | 2 |

### `scripts/systems/upgrade_system.gd`（51 行，2 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `roll` | 7 | `pool: Array, player: Node2D, rng: RandomNumberGenerator, character_id: String` | `Array` | 4 |
| `eligible` | 25 | `item: Dictionary, player: Node2D` | `bool` | 1 |

### `scripts/systems/vision_system.gd`（31 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_ready` | 10 | `—` | `void` | 0 |
| `effective_radius` | 23 | `world: Node` | `float` | 0 |
| `refresh` | 27 | `world: Node` | `void` | 0 |

### `scripts/systems/ward_link.gd`（128 行，7 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 33 | `config: Dictionary` | `void` | 1 |
| `enabled` | 43 | `—` | `bool` | 0 |
| `rebuild` | 47 | `world: Node` | `void` | 14 |
| `clear_marks` | 93 | `world: Node` | `void` | 1 |
| `split` | 101 | `world: Node, enemy: Node2D, amount: float` | `Dictionary` | 2 |
| `status_text` | 112 | `—` | `String` | 1 |
| `link_positions` | 118 | `world: Node` | `Array` | 4 |

### `scripts/systems/weapon_system.gd`（156 行，17 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 21 | `source: Dictionary, character: String` | `void` | 4 |
| `clear_field` | 32 | `—` | `void` | 0 |
| `owns` | 35 | `id: String` | `bool` | 0 |
| `current` | 36 | `—` | `Dictionary` | 0 |
| `can_equip` | 37 | `state: String` | `bool` | 0 |
| `equip` | 39 | `id: String, slot: int, state: String` | `bool` | 1 |
| `has_relic` | 45 | `id: String` | `bool` | 0 |
| `acquire` | 47 | `id: String, world: Node` | `bool` | 3 |
| `swap` | 58 | `world: Node` | `bool` | 4 |
| `direction` | 70 | `world: Node` | `Vector2` | 3 |
| `fire` | 77 | `world: Node` | `void` | 14 |
| `interval` | 111 | `world: Node` | `float` | 0 |
| `hit` | 113 | `world: Node, enemy: Node2D, tag: String, amount: float` | `void` | 6 |
| `on_dash` | 122 | `world: Node` | `void` | 6 |
| `tick` | 132 | `dt: float, world: Node` | `void` | 6 |
| `ledger` | 145 | `world: Node` | `String` | 3 |
| `rebuild_routes` | 152 | `—` | `void` | 1 |

## scripts/ui/ — 14 个文件、210 个函数

### `scripts/ui/achievement_page.gd`（255 行，10 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 24 | `controller: Node` | `void` | 0 |
| `make_label` | 73 | `at: Vector2, size: int, color: Color` | `Label` | 0 |
| `open` | 82 | `system_ref: RefCounted, close_cb: Callable` | `void` | 0 |
| `close` | 91 | `—` | `void` | 2 |
| `rebuild_filters` | 98 | `—` | `void` | 3 |
| `rebuild_list` | 132 | `—` | `void` | 3 |
| `refresh_header` | 147 | `—` | `void` | 0 |
| `build_row` | 156 | `definition: Dictionary` | `Control` | 2 |
| `_unhandled_input` | 226 | `event: InputEvent` | `void` | 3 |
| `cycle_category` | 245 | `step: int` | `void` | 2 |

### `scripts/ui/briefing_layer.gd`（234 行，8 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 28 | `_controller: Node` | `void` | 0 |
| `make_label` | 86 | `size: int, color: Color` | `Label` | 0 |
| `open` | 94 | `texts: Dictionary, keys: Array, on_close: Callable, show_checkbox: bool` | `void` | 3 |
| `close` | 112 | `—` | `void` | 2 |
| `build_section` | 125 | `section: Dictionary` | `Control` | 0 |
| `build_keys` | 151 | `keys: Array` | `Control` | 1 |
| `_unhandled_input` | 168 | `event: InputEvent` | `void` | 2 |
| `_draw` | 182 | `—` | `void` | 0 |

### `scripts/ui/chapter_map.gd`（236 行，9 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `right_column` | 36 | `ledger_lines: int, relation_rows: int, ending_rows: int` | `Dictionary` | 2 |
| `setup` | 59 | `controller: Node` | `void` | 0 |
| `open` | 76 | `graph_ref: RefCounted, archive_ref: RefCounted, route_id: String, close_cb: Callable` | `void` | 1 |
| `close` | 87 | `—` | `void` | 1 |
| `rebuild_tabs` | 92 | `—` | `void` | 2 |
| `chapters_of` | 108 | `route_id: String` | `Array` | 2 |
| `_unhandled_input` | 115 | `event: InputEvent` | `void` | 5 |
| `node_color` | 133 | `state: String` | `Color` | 1 |
| `_draw` | 140 | `—` | `void` | 22 |

### `scripts/ui/character_sheet.gd`（181 行，8 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `field_value` | 18 | `world: Node, key: String` | `float` | 1 |
| `format_value` | 24 | `key: String, value: float` | `String` | 1 |
| `upgrade_preview` | 33 | `world: Node, offer: Dictionary` | `String` | 4 |
| `sheet_text` | 100 | `world: Node` | `String` | 16 |
| `_dps` | 167 | `world: Node` | `float` | 1 |
| `_num` | 174 | `value: float` | `String` | 0 |
| `_sec` | 177 | `value: float` | `String` | 0 |
| `_pct` | 180 | `value: float` | `String` | 0 |

### `scripts/ui/debug_sidebar.gd`（429 行，39 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 40 | `controller: Node` | `void` | 0 |
| `build_header` | 81 | `—` | `HBoxContainer` | 0 |
| `build_toolbar` | 104 | `—` | `HBoxContainer` | 1 |
| `build_footer` | 124 | `—` | `VBoxContainer` | 0 |
| `make_button` | 151 | `text: String, callback: Callable` | `Button` | 1 |
| `open` | 164 | `—` | `void` | 0 |
| `close_sidebar` | 175 | `—` | `void` | 1 |
| `_unhandled_key_input` | 181 | `event: InputEvent` | `void` | 2 |
| `select_category` | 190 | `id: String` | `void` | 0 |
| `apply_filter` | 194 | `—` | `void` | 1 |
| `visible_rows` | 204 | `—` | `Array[Dictionary]` | 2 |
| `add_row` | 211 | `category: String, title: String, subtitle: String, tags: String, actions: Array` | `void` | 2 |
| `rebuild` | 251 | `—` | `void` | 1 |
| `build_route_rows` | 266 | `—` | `void` | 1 |
| `build_chapter_rows` | 274 | `—` | `void` | 3 |
| `build_ending_rows` | 288 | `—` | `void` | 1 |
| `build_legacy_rows` | 295 | `—` | `void` | 3 |
| `build_difficulty_rows` | 307 | `—` | `void` | 1 |
| `build_combat_rows` | 318 | `—` | `void` | 1 |
| `build_achievement_rows` | 325 | `—` | `void` | 0 |
| `build_save_rows` | 335 | `—` | `void` | 0 |
| `jump_chapter` | 349 | `chapter_id: String` | `void` | 0 |
| `jump_ending` | 352 | `ending_id: String` | `void` | 0 |
| `jump_legacy` | 355 | `mode_id: String, difficulty: String, stage_index: int, cycle: int` | `void` | 0 |
| `set_difficulty` | 358 | `difficulty: String` | `void` | 0 |
| `run_action` | 361 | `action_id: String` | `void` | 0 |
| `reset_run` | 364 | `—` | `void` | 0 |
| `reset_sandbox` | 367 | `—` | `void` | 0 |
| `restore_backup` | 370 | `—` | `void` | 0 |
| `list_backups` | 373 | `—` | `void` | 0 |
| `open_achievements` | 378 | `—` | `void` | 0 |
| `end_session` | 383 | `—` | `void` | 0 |
| `arm_danger` | 390 | `—` | `void` | 0 |
| `confirm_danger` | 396 | `—` | `void` | 1 |
| `invoke` | 403 | `action: Callable` | `void` | 1 |
| `refresh_all` | 412 | `—` | `void` | 1 |
| `refresh_status` | 416 | `—` | `void` | 1 |
| `state_label` | 425 | `state: String` | `String` | 0 |
| `kind_label` | 428 | `kind: String` | `String` | 0 |

### `scripts/ui/dialogue_layer.gd`（426 行，26 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 65 | `controller: Node` | `void` | 0 |
| `fit_to_canvas` | 101 | `—` | `void` | 2 |
| `_build_title_row` | 131 | `—` | `Control` | 0 |
| `_build_speaker_layer` | 145 | `—` | `Control` | 0 |
| `_build_reading_area` | 169 | `—` | `Control` | 0 |
| `_build_footer` | 194 | `—` | `Control` | 1 |
| `speaker_value` | 217 | `—` | `String` | 0 |
| `is_narration` | 220 | `—` | `bool` | 0 |
| `make_label` | 223 | `size: int, color: Color, align: int` | `Label` | 0 |
| `play` | 234 | `title: String, line_data: Array, on_finish: Callable` | `void` | 5 |
| `_apply_motion` | 255 | `—` | `void` | 1 |
| `advance` | 267 | `—` | `void` | 3 |
| `_apply_speaker` | 291 | `name: String` | `void` | 0 |
| `speaker_info` | 302 | `name: String` | `Dictionary` | 2 |
| `skip_all` | 309 | `—` | `void` | 1 |
| `cancel` | 316 | `—` | `void` | 0 |
| `finish` | 326 | `—` | `void` | 1 |
| `body_content_height` | 341 | `—` | `float` | 0 |
| `body_overflowing` | 344 | `—` | `bool` | 0 |
| `max_scroll` | 347 | `—` | `int` | 1 |
| `scroll_body` | 352 | `step: float` | `bool` | 1 |
| `has_hidden_above` | 361 | `—` | `bool` | 0 |
| `at_scroll_bottom` | 364 | `—` | `bool` | 1 |
| `_refresh_hint` | 369 | `—` | `void` | 3 |
| `tick` | 380 | `dt: float` | `void` | 6 |
| `_unhandled_input` | 400 | `event: InputEvent` | `void` | 12 |

### `scripts/ui/dialogue_portrait.gd`（186 行，10 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `set_speaker` | 24 | `name: String, info: Dictionary` | `void` | 3 |
| `is_narration` | 40 | `—` | `bool` | 0 |
| `has_portrait_texture` | 43 | `—` | `bool` | 0 |
| `fallback_kind` | 46 | `—` | `String` | 0 |
| `_draw` | 49 | `—` | `void` | 2 |
| `_draw_narration` | 61 | `—` | `void` | 2 |
| `_draw_image` | 81 | `—` | `void` | 1 |
| `trimmed` | 109 | `source: Texture2D` | `Texture2D` | 5 |
| `_alpha_region` | 130 | `image: Image` | `Rect2i` | 5 |
| `_draw_fallback` | 160 | `—` | `void` | 3 |

### `scripts/ui/equipment_page.gd`（77 行，7 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `open` | 6 | `world: Node, previous: String` | `void` | 0 |
| `close` | 17 | `world: Node` | `void` | 6 |
| `codex` | 26 | `world: Node` | `void` | 4 |
| `craft` | 43 | `world: Node, previous: String` | `void` | 1 |
| `grid` | 46 | `world: Node, previous: String` | `void` | 5 |
| `restock` | 64 | `world: Node, previous: String` | `void` | 0 |
| `cell` | 66 | `world: Node, parent: Control, data: Dictionary, target: String, index: int, previous: String, caption: String` | `void` | 4 |

### `scripts/ui/game_ui.gd`（655 行，53 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 39 | `controller: Node` | `void` | 0 |
| `clear_box` | 142 | `—` | `void` | 2 |
| `display` | 148 | `title: String, detail: String` | `void` | 1 |
| `heading` | 161 | `value: String` | `void` | 0 |
| `subtitle` | 178 | `value: String` | `void` | 0 |
| `section` | 187 | `value: String` | `void` | 0 |
| `label` | 195 | `value: String` | `void` | 0 |
| `button` | 203 | `value: String, callback: Callable, fixed: bool` | `Button` | 3 |
| `style_button` | 222 | `control: Button, base: Color` | `void` | 0 |
| `cards` | 250 | `items: Array, selected: int, callback: Callable, per_row: int, fixed: bool` | `void` | 7 |
| `selector` | 284 | `title: String, options: Array, selected: int, callback: Callable` | `void` | 1 |
| `slider` | 300 | `title: String, value: float, callback: Callable` | `void` | 0 |
| `document` | 316 | `value: String` | `void` | 0 |
| `hero_layout` | 326 | `—` | `void` | 0 |
| `dialogue` | 333 | `title: String, lines: Array, on_done: Callable` | `void` | 0 |
| `playing_dialogue` | 337 | `—` | `bool` | 0 |
| `advance_dialogue` | 340 | `—` | `void` | 0 |
| `skip_dialogue` | 343 | `—` | `void` | 0 |
| `choice` | 347 | `prompt: String, options: Array, callback: Callable` | `void` | 4 |
| `ending` | 361 | `ending_data: Dictionary, ledger: Array, relations: Array, buttons: Array` | `void` | 2 |
| `action_row` | 380 | `entries: Array, per_row: int` | `void` | 5 |
| `fit_panel` | 419 | `footer_rows: int` | `void` | 4 |
| `settle_panel` | 452 | `—` | `void` | 3 |
| `layout_action_rows` | 476 | `width: float` | `void` | 5 |
| `speaker_line` | 501 | `who: String, text: String` | `Control` | 1 |
| `card` | 523 | `title: String, detail: String, on_done: Callable` | `void` | 0 |
| `briefing` | 528 | `texts: Dictionary, keys: Array, on_done: Callable` | `void` | 0 |
| `briefing_open` | 532 | `—` | `bool` | 0 |
| `help` | 536 | `data: Dictionary, on_done: Callable, section_id: String` | `void` | 0 |
| `hide_help` | 540 | `—` | `void` | 0 |
| `help_open` | 543 | `—` | `bool` | 0 |
| `skip_help` | 546 | `—` | `void` | 0 |
| `skip_briefing` | 549 | `—` | `void` | 0 |
| `intro_pending` | 554 | `—` | `bool` | 0 |
| `skip_intro` | 557 | `—` | `void` | 3 |
| `skip_transition` | 565 | `—` | `void` | 0 |
| `transition_pending` | 568 | `—` | `bool` | 0 |
| `flash` | 571 | `on_mid: Callable` | `void` | 0 |
| `show_map` | 574 | `graph: RefCounted, archive: RefCounted, route: String, on_close: Callable` | `void` | 0 |
| `hide_map` | 578 | `—` | `void` | 0 |
| `show_achievements` | 581 | `system: RefCounted, on_close: Callable` | `void` | 0 |
| `hide_achievements` | 585 | `—` | `void` | 0 |
| `achievements_open` | 588 | `—` | `bool` | 0 |
| `show_debug` | 593 | `—` | `void` | 0 |
| `hide_debug` | 596 | `—` | `void` | 0 |
| `debug_open` | 599 | `—` | `bool` | 0 |
| `cancel_transient` | 603 | `—` | `void` | 5 |
| `refresh_debug_banner` | 616 | `—` | `void` | 1 |
| `map_open` | 621 | `—` | `bool` | 0 |
| `toast` | 625 | `text: String` | `void` | 1 |
| `toast_visible` | 632 | `—` | `bool` | 0 |
| `toast_tick` | 635 | `dt: float` | `void` | 2 |
| `refresh` | 644 | `—` | `void` | 3 |

### `scripts/ui/help_layer.gd`（341 行，18 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 37 | `_controller: Node` | `void` | 0 |
| `make_label` | 89 | `size: int, color: Color` | `Label` | 0 |
| `layout` | 107 | `—` | `void` | 2 |
| `open` | 135 | `data: Dictionary, on_close: Callable, section_id: String` | `void` | 3 |
| `close` | 154 | `—` | `void` | 2 |
| `build_nav` | 163 | `—` | `void` | 3 |
| `select_section` | 192 | `index: int` | `void` | 0 |
| `rebuild` | 198 | `—` | `void` | 3 |
| `_emit_section` | 209 | `section: Dictionary` | `void` | 5 |
| `add_heading` | 233 | `title: String, intro: String` | `void` | 2 |
| `add_text` | 241 | `text: String` | `void` | 1 |
| `add_note` | 250 | `text: String, color_name: String` | `void` | 0 |
| `add_key_table` | 258 | `—` | `void` | 2 |
| `add_entry_card` | 285 | `title: String, rule: Array, example: String` | `void` | 2 |
| `add_character` | 318 | `id: String, data: Dictionary` | `void` | 0 |
| `add_difficulty` | 324 | `id: String, data: Dictionary` | `void` | 0 |
| `add_field` | 330 | `id: String, data: Dictionary` | `void` | 0 |
| `_unhandled_input` | 336 | `event: InputEvent` | `void` | 2 |

### `scripts/ui/hud_layer.gd`（214 行，6 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 53 | `controller: Node` | `void` | 0 |
| `make_label` | 100 | `at: Vector2, size: int, color: Color, align: int, width: float` | `Label` | 1 |
| `make_rect` | 115 | `at: Vector2, box_size: Vector2, color: Color` | `ColorRect` | 0 |
| `tick` | 125 | `_dt: float` | `void` | 0 |
| `refresh` | 128 | `—` | `void` | 8 |
| `refresh_depth` | 202 | `—` | `void` | 1 |

### `scripts/ui/inventory_slot.gd`（17 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_get_drag_data` | 9 | `_at: Vector2` | `Variant` | 1 |
| `_can_drop_data` | 14 | `_at: Vector2, data: Variant` | `bool` | 0 |
| `_drop_data` | 16 | `_at: Vector2, data: Variant` | `void` | 1 |

### `scripts/ui/low_health_vignette.gd`（39 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_ready` | 11 | `—` | `void` | 0 |
| `refresh` | 21 | `world: Node` | `void` | 1 |
| `level_for` | 31 | `hp: float, max_hp: float, low: float, floor_ratio: float` | `float` | 2 |
| `pulse_for` | 38 | `time: float, reduced_motion: bool` | `float` | 0 |

### `scripts/ui/transition_layer.gd`（124 行，9 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `setup` | 13 | `controller: Node` | `void` | 1 |
| `hide_all` | 52 | `—` | `void` | 1 |
| `duration` | 57 | `base: float` | `float` | 0 |
| `play_card` | 61 | `title: String, detail: String, on_done: Callable` | `void` | 1 |
| `cancel` | 86 | `—` | `void` | 1 |
| `finish_now` | 94 | `—` | `void` | 2 |
| `_fire` | 102 | `—` | `void` | 1 |
| `_unhandled_input` | 108 | `event: InputEvent` | `void` | 3 |
| `flash` | 118 | `on_mid: Callable` | `void` | 1 |

## tests/ — 48 个文件、280 个函数

### `tests/achievements.gd`（481 行，9 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 9 | `—` | `void` | 1 |
| `check` | 14 | `condition: bool, message: String` | `void` | 1 |
| `run` | 20 | `—` | `void` | 27 |
| `key_event` | 393 | `code: int` | `InputEventKey` | 0 |
| `settle` | 400 | `—` | `void` | 8 |
| `drain_choices` | 418 | `—` | `void` | 0 |
| `fast_forward` | 421 | `—` | `void` | 0 |
| `finish_chapter` | 425 | `—` | `void` | 10 |
| `walk_path_to_ending` | 455 | `route: String, option_path: Array, ending_id: String` | `void` | 4 |

### `tests/acts.gd`（467 行，11 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 19 | `—` | `void` | 1 |
| `check` | 29 | `condition: bool, message: String` | `void` | 1 |
| `fast_forward` | 35 | `—` | `void` | 2 |
| `rest_buttons` | 43 | `—` | `Array[Button]` | 2 |
| `click` | 55 | `control: Control` | `void` | 1 |
| `press_key` | 68 | `code: int` | `void` | 0 |
| `rest_panel_showing` | 79 | `—` | `bool` | 0 |
| `advance_act_by_input` | 85 | `how: String` | `void` | 1 |
| `force_meet_act` | 109 | `—` | `void` | 0 |
| `advance_act` | 116 | `choice: int` | `bool` | 1 |
| `run` | 123 | `—` | `void` | 51 |

### `tests/art_ground.gd`（375 行，8 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 43 | `—` | `void` | 1 |
| `check` | 50 | `condition: bool, message: String` | `void` | 1 |
| `_code_only` | 63 | `text: String` | `String` | 2 |
| `_func_body` | 73 | `text: String, name: String` | `String` | 4 |
| `_is_convex` | 92 | `pts: PackedVector2Array` | `bool` | 4 |
| `_count` | 110 | `haystack: String, needle: String` | `int` | 2 |
| `_global_random_calls` | 124 | `code: String` | `Array[String]` | 4 |
| `run` | 140 | `—` | `void` | 20 |

### `tests/campaign_flow_v08.gd`（50 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 6 | `—` | `void` | 1 |
| `check` | 9 | `ok: bool, label: String` | `void` | 1 |
| `run` | 12 | `—` | `void` | 13 |

### `tests/campaign_perf_v08.gd`（33 行，2 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 5 | `—` | `void` | 1 |
| `run` | 8 | `—` | `void` | 8 |

### `tests/campaign_ttk_v08.gd`（43 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 6 | `—` | `void` | 1 |
| `check` | 9 | `ok: bool, label: String` | `void` | 1 |
| `run` | 12 | `—` | `void` | 7 |

### `tests/campaign_v08.gd`（109 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 10 | `—` | `void` | 1 |
| `check` | 13 | `ok: bool, label: String` | `void` | 1 |
| `run` | 16 | `—` | `void` | 5 |
| `complete` | 107 | `code: int` | `void` | 0 |

### `tests/campaign_v08_shots.gd`（35 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 4 | `—` | `void` | 1 |
| `shot` | 8 | `name: String` | `void` | 0 |
| `run` | 14 | `—` | `void` | 1 |

### `tests/capture.gd`（219 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 7 | `—` | `void` | 1 |
| `snapshot` | 12 | `path: String` | `void` | 0 |
| `run` | 21 | `—` | `void` | 6 |
| `capture_v031` | 138 | `—` | `void` | 2 |
| `return_to_chronicle` | 209 | `chapter_id: String` | `void` | 0 |

### `tests/debug.gd`（328 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 13 | `—` | `void` | 1 |
| `check` | 23 | `condition: bool, message: String` | `void` | 1 |
| `run` | 29 | `—` | `void` | 16 |
| `snapshot_real` | 310 | `—` | `Dictionary` | 0 |
| `fast_forward` | 322 | `—` | `void` | 2 |

### `tests/dialogue_ui.gd`（584 行，9 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 23 | `—` | `void` | 1 |
| `check` | 34 | `condition: bool, message: String` | `void` | 1 |
| `canvas_rect` | 43 | `control: Control` | `Rect2` | 1 |
| `play` | 54 | `title: String, lines: Array, to_last: bool` | `void` | 3 |
| `set_canvas` | 73 | `width: int, height: int` | `void` | 0 |
| `count_visible_text` | 81 | `needle: String` | `int` | 3 |
| `widget_rects` | 93 | `—` | `Dictionary` | 1 |
| `check_layout` | 110 | `label: String` | `void` | 3 |
| `run` | 131 | `—` | `void` | 39 |

### `tests/difficulty.gd`（833 行，12 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 33 | `—` | `void` | 1 |
| `check` | 43 | `condition: bool, message: String` | `void` | 1 |
| `load_json` | 49 | `path: String` | `Variant` | 0 |
| `run` | 52 | `—` | `void` | 45 |
| `reset_bot_build` | 622 | `—` | `void` | 0 |
| `settle_transient` | 643 | `—` | `String` | 1 |
| `measure_window` | 667 | `seconds: float` | `Dictionary` | 11 |
| `measure_chapter` | 742 | `chapter_id: String` | `Dictionary` | 0 |
| `measure_acts` | 754 | `chapter_id: String` | `Array` | 4 |
| `bot_target` | 781 | `—` | `—` | 3 |
| `fast_forward` | 793 | `—` | `void` | 2 |
| `seed_signature` | 806 | `seed_value: int` | `String` | 7 |

### `tests/drop_perf.gd`（84 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 8 | `—` | `void` | 1 |
| `measure` | 13 | `label: String` | `Dictionary` | 3 |
| `run` | 38 | `—` | `void` | 8 |

### `tests/expansion.gd`（468 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 6 | `—` | `void` | 1 |
| `check` | 10 | `condition: bool, message: String` | `void` | 1 |
| `run` | 15 | `—` | `void` | 15 |
| `snapshot` | 404 | `path: String` | `void` | 0 |
| `capture` | 413 | `—` | `void` | 0 |

### `tests/features_v09.gd`（88 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 6 | `—` | `—` | 1 |
| `check` | 9 | `ok: bool, label: String` | `—` | 1 |
| `buttons` | 12 | `n: Node` | `Array` | 2 |
| `run` | 18 | `—` | `—` | 7 |

### `tests/features_v09_shots.gd`（25 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 4 | `—` | `—` | 1 |
| `shot` | 8 | `name: String` | `—` | 0 |
| `run` | 12 | `—` | `—` | 1 |

### `tests/field.gd`（576 行，9 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 17 | `—` | `void` | 1 |
| `advance` | 28 | `seconds: float` | `void` | 4 |
| `stand_on_lamp` | 39 | `lamp: Node2D, seconds: float` | `void` | 4 |
| `ensure_playing` | 48 | `—` | `void` | 4 |
| `check` | 59 | `condition: bool, message: String` | `void` | 1 |
| `clear_chapter_now` | 67 | `—` | `void` | 11 |
| `run` | 99 | `—` | `void` | 25 |
| `pressure_run` | 545 | `seed_value: int` | `Dictionary` | 3 |
| `fast_forward` | 570 | `—` | `void` | 2 |

### `tests/gems.gd`（39 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 7 | `—` | `void` | 1 |
| `check` | 12 | `ok: bool, detail: String` | `void` | 1 |
| `run` | 18 | `—` | `void` | 3 |

### `tests/hud_regression.gd`（71 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 9 | `—` | `void` | 1 |
| `check` | 17 | `ok: bool, message: String` | `void` | 1 |
| `fast_forward` | 23 | `—` | `void` | 2 |
| `run` | 30 | `—` | `void` | 3 |

### `tests/interwoven.gd`（160 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 8 | `—` | `void` | 1 |
| `check` | 12 | `value: bool, label: String` | `void` | 1 |
| `ready_game` | 15 | `—` | `void` | 0 |
| `target` | 17 | `—` | `Node2D` | 0 |
| `run` | 22 | `—` | `void` | 13 |

### `tests/interwoven_shots.gd`（30 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 4 | `—` | `void` | 1 |
| `shot` | 8 | `name: String` | `void` | 0 |
| `run` | 14 | `—` | `void` | 1 |

### `tests/interwoven_soak.gd`（47 行，2 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 6 | `—` | `void` | 1 |
| `run` | 10 | `—` | `void` | 13 |

### `tests/isolate_guard.gd`（61 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_is_sandbox_path` | 41 | `user_dir: String` | `bool` | 1 |
| `is_sandbox` | 49 | `—` | `bool` | 0 |
| `require_sandbox` | 54 | `suite: String` | `bool` | 1 |

### `tests/metrics.gd`（212 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 24 | `—` | `void` | 1 |
| `check` | 35 | `condition: bool, message: String` | `void` | 1 |
| `fast_forward` | 44 | `—` | `void` | 2 |
| `terminal_sum` | 53 | `m` | `int` | 0 |
| `run` | 58 | `—` | `void` | 7 |

### `tests/metrics_probe.gd`（279 行，9 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 49 | `—` | `void` | 1 |
| `check` | 60 | `condition: bool, message: String` | `void` | 1 |
| `fast_forward` | 67 | `—` | `void` | 2 |
| `pin_beacon` | 86 | `—` | `void` | 1 |
| `drive` | 97 | `steps: int` | `void` | 6 |
| `drive_act` | 122 | `cap: int` | `int` | 9 |
| `complete_act` | 149 | `—` | `void` | 10 |
| `spawn_delta` | 181 | `before: Dictionary, after: Dictionary` | `Dictionary` | 2 |
| `run` | 190 | `—` | `void` | 9 |

### `tests/overlay.gd`（304 行，12 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 16 | `—` | `void` | 1 |
| `check` | 26 | `condition: bool, message: String` | `void` | 1 |
| `all_buttons` | 33 | `—` | `Array` | 6 |
| `button_texts` | 46 | `—` | `Array[String]` | 2 |
| `press_button` | 54 | `fragment: String` | `bool` | 2 |
| `has_button` | 62 | `fragment: String` | `bool` | 2 |
| `panel_visible` | 68 | `—` | `bool` | 0 |
| `save_snapshot` | 72 | `—` | `Dictionary` | 0 |
| `canvas_rect` | 84 | `control: Control` | `Rect2` | 1 |
| `check_actions_visible` | 99 | `label: String` | `void` | 4 |
| `open_and_close_map` | 124 | `label: String, expect_state: String` | `void` | 0 |
| `run` | 137 | `—` | `void` | 12 |

### `tests/pacing.gd`（419 行，14 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 23 | `—` | `void` | 1 |
| `check` | 33 | `condition: bool, message: String` | `void` | 1 |
| `load_chapters` | 39 | `—` | `Array` | 2 |
| `apply_levels` | 52 | `chapters: Array` | `void` | 7 |
| `dps` | 73 | `—` | `float` | 0 |
| `merged_act` | 77 | `act: Dictionary, chapter: Dictionary` | `Dictionary` | 2 |
| `duel_seconds` | 85 | `act: Dictionary` | `float` | 1 |
| `warden_seconds` | 96 | `act: Dictionary` | `float` | 1 |
| `act_seconds` | 104 | `act: Dictionary, chapter: Dictionary` | `float` | 2 |
| `story_seconds` | 120 | `chapter: Dictionary` | `float` | 7 |
| `has_field_mechanic` | 134 | `objective: Dictionary, chapter: Dictionary` | `bool` | 4 |
| `run` | 145 | `—` | `void` | 28 |
| `bot_target` | 398 | `—` | `—` | 4 |
| `fast_forward` | 413 | `—` | `void` | 2 |

### `tests/perf_probe.gd`（222 行，6 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 45 | `—` | `void` | 1 |
| `check` | 56 | `condition: bool, message: String` | `void` | 1 |
| `fast_forward` | 63 | `—` | `void` | 2 |
| `apply_load` | 72 | `—` | `Dictionary` | 3 |
| `measure` | 94 | `label: String` | `Dictionary` | 3 |
| `run` | 136 | `—` | `void` | 5 |

### `tests/player_feedback.gd`（55 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 7 | `—` | `—` | 1 |
| `check` | 10 | `ok: bool, text: String` | `—` | 1 |
| `buttons` | 13 | `node: Node` | `Array` | 2 |
| `run` | 19 | `—` | `—` | 2 |

### `tests/progression.gd`（66 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 10 | `—` | `void` | 1 |
| `check` | 15 | `ok: bool, detail: String` | `void` | 1 |
| `run` | 21 | `—` | `void` | 4 |

### `tests/quit_smoke.gd`（20 行，2 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 4 | `—` | `void` | 1 |
| `run` | 9 | `—` | `void` | 1 |

### `tests/repro.gd`（156 行，7 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 14 | `—` | `void` | 1 |
| `snapshot` | 19 | `name: String` | `void` | 0 |
| `canvas_rect` | 32 | `control: Control` | `Rect2` | 1 |
| `dump` | 41 | `label: String` | `void` | 8 |
| `set_canvas` | 77 | `width: int, height: int` | `void` | 0 |
| `play_lines` | 86 | `title: String, lines: Array` | `void` | 2 |
| `run` | 97 | `—` | `void` | 5 |

### `tests/repro_rest.gd`（165 行，10 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 17 | `—` | `void` | 1 |
| `report` | 26 | `tag: String` | `void` | 1 |
| `buttons` | 40 | `—` | `Array[Node]` | 0 |
| `count_buttons` | 43 | `—` | `int` | 0 |
| `click` | 47 | `control: Control` | `void` | 0 |
| `press_key` | 63 | `code: int` | `void` | 0 |
| `fast_forward` | 70 | `—` | `void` | 2 |
| `snapshot` | 79 | `name: String` | `void` | 1 |
| `force_meet_act` | 92 | `—` | `void` | 0 |
| `run` | 98 | `—` | `void` | 4 |

### `tests/runtime.gd`（264 行，7 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 21 | `—` | `void` | 1 |
| `check` | 32 | `condition: bool, message: String` | `void` | 1 |
| `clear_chapter_now` | 40 | `—` | `void` | 11 |
| `probe` | 73 | `label: String, expected_state: String` | `void` | 2 |
| `run` | 85 | `—` | `void` | 6 |
| `count_beacons` | 250 | `—` | `int` | 2 |
| `fast_forward` | 258 | `—` | `void` | 2 |

### `tests/runtime_freeze.gd`（224 行，7 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 30 | `—` | `void` | 1 |
| `check` | 35 | `condition: bool, message: String` | `void` | 1 |
| `file_md5` | 41 | `path: String` | `String` | 1 |
| `frames` | 46 | `count: int` | `void` | 1 |
| `to_playing` | 51 | `—` | `void` | 2 |
| `check_advances` | 58 | `actor: Node, label: String` | `void` | 0 |
| `run` | 63 | `—` | `void` | 5 |

### `tests/sandbox_guard.gd`（107 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 29 | `—` | `void` | 1 |
| `check` | 35 | `condition: bool, message: String` | `void` | 1 |
| `_code_only` | 48 | `source: String` | `String` | 2 |
| `run` | 57 | `—` | `void` | 0 |

### `tests/shots.gd`（111 行，7 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 11 | `—` | `void` | 1 |
| `check` | 22 | `condition: bool, message: String` | `void` | 1 |
| `run` | 28 | `—` | `void` | 4 |
| `finish` | 79 | `—` | `void` | 0 |
| `not_nonblank` | 85 | `image: Image` | `bool` | 3 |
| `count_color` | 94 | `image: Image, rect: Rect2, target: Color, tolerance: float` | `int` | 3 |
| `count_bright` | 104 | `image: Image, rect: Rect2` | `int` | 3 |

### `tests/smoke.gd`（255 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 6 | `—` | `void` | 1 |
| `check` | 10 | `condition: bool, message: String` | `void` | 1 |
| `run` | 15 | `—` | `void` | 12 |
| `capture` | 209 | `—` | `void` | 1 |

### `tests/state_vocab.gd`（145 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 25 | `—` | `void` | 1 |
| `check` | 32 | `condition: bool, message: String` | `void` | 1 |
| `_re` | 39 | `pattern: String` | `RegEx` | 0 |
| `_code_only` | 47 | `text: String` | `String` | 2 |
| `run` | 57 | `—` | `void` | 21 |

### `tests/story.gd`（419 行，10 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 9 | `—` | `void` | 1 |
| `step` | 14 | `label: String` | `void` | 0 |
| `check` | 18 | `condition: bool, message: String` | `void` | 1 |
| `clear_chapter_now` | 26 | `—` | `void` | 11 |
| `run` | 58 | `—` | `void` | 4 |
| `count_buttons` | 361 | `node: Node` | `int` | 2 |
| `material_vision_radius` | 369 | `—` | `float` | 0 |
| `check_path_ending` | 373 | `target, route: String, ending_id: String, option_path: Array` | `void` | 6 |
| `fast_forward` | 408 | `—` | `void` | 2 |
| `run_to_chronicle` | 416 | `—` | `void` | 0 |

### `tests/terrain.gd`（76 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 7 | `—` | `void` | 1 |
| `check` | 12 | `ok: bool, detail: String` | `void` | 1 |
| `run` | 18 | `—` | `void` | 0 |

### `tests/theme_shots.gd`（82 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 22 | `—` | `void` | 1 |
| `snapshot` | 28 | `path: String` | `void` | 0 |
| `run` | 38 | `—` | `void` | 1 |

### `tests/ttk.gd`（559 行，14 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 38 | `—` | `void` | 1 |
| `check` | 48 | `condition: bool, message: String` | `void` | 1 |
| `fast_forward` | 54 | `—` | `void` | 2 |
| `freeze_director` | 66 | `—` | `void` | 0 |
| `settle_transient` | 85 | `—` | `String` | 2 |
| `unfreeze_director` | 107 | `—` | `void` | 0 |
| `prepare` | 112 | `chapter_id: String, difficulty: String` | `void` | 0 |
| `screenshot_build` | 128 | `—` | `Dictionary` | 6 |
| `baseline_build` | 165 | `—` | `void` | 0 |
| `dps` | 181 | `—` | `float` | 0 |
| `measure_ttk` | 192 | `kind: String, chapter_id: String, difficulty: String, use_baseline: bool, level_71_stress: bool` | `Dictionary` | 7 |
| `measure_enemy_pressure` | 243 | `kind: String, chapter_id: String, difficulty: String, seconds: float` | `Dictionary` | 5 |
| `measure_density` | 310 | `chapter_id: String, difficulty: String, act_index: int, seconds: float` | `Dictionary` | 11 |
| `run` | 374 | `—` | `void` | 25 |

### `tests/tutorial.gd`（414 行，10 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 19 | `—` | `void` | 1 |
| `check` | 29 | `condition: bool, message: String` | `void` | 1 |
| `push_intro` | 37 | `—` | `void` | 3 |
| `step_intro` | 46 | `—` | `void` | 3 |
| `first_key_event` | 61 | `action: String` | `InputEvent` | 2 |
| `collect_text` | 68 | `node: Node` | `String` | 1 |
| `all_text_controls` | 75 | `node: Node` | `Array` | 2 |
| `all_labels` | 83 | `node: Node` | `Array` | 2 |
| `scan_hardcoded_keys` | 96 | `—` | `Array` | 6 |
| `run` | 124 | `—` | `void` | 25 |

### `tests/v040.gd`（416 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 10 | `—` | `void` | 1 |
| `advance` | 21 | `seconds: float` | `void` | 4 |
| `check` | 31 | `condition: bool, message: String` | `void` | 1 |
| `run` | 37 | `—` | `void` | 23 |

### `tests/v041_shots.gd`（129 行，5 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 9 | `—` | `void` | 1 |
| `snapshot` | 14 | `path: String` | `void` | 0 |
| `fast_forward` | 23 | `—` | `void` | 2 |
| `run` | 30 | `—` | `void` | 10 |
| `check_noop` | 127 | `condition: bool, label: String` | `void` | 1 |

### `tests/v060_shots.gd`（171 行，4 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 16 | `—` | `void` | 1 |
| `snapshot` | 21 | `path: String` | `void` | 0 |
| `fast_forward` | 35 | `—` | `void` | 2 |
| `run` | 42 | `—` | `void` | 11 |

### `tests/warnings.gd`（205 行，3 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 15 | `—` | `void` | 1 |
| `check` | 25 | `condition: bool, message: String` | `void` | 1 |
| `run` | 31 | `—` | `void` | 11 |

## tools/ — 1 个文件、1 个函数

### `tools/build_animations.gd`（31 行，1 个函数）

| 函数 | 行 | 形参 | 返回 | 分支 |
| --- | ---: | --- | --- | ---: |
| `_initialize` | 3 | `—` | `void` | 7 |
