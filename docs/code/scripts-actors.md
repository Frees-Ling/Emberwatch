# 代码手册 · 卷 4：角色与敌人 scripts/actors/

> **自动生成，请勿手改。** 由 `python3 -m tools.docsite.codemanual` 从当前源码提取。
> 生成时间：2026-10-03T01:05:40+08:00 ｜ 基线提交：`07796db`（**有未提交改动**，本手册反映的是工作树内容。）
>
> 重新生成：`python3 tools/serve_docs.py --build`

继承链只有一条主干，且全项目**没有任何 `class_name`**——类型引用一律靠 `preload()` 加字符串 `extends`，因此编辑器无法提供跨文件类型检查。

```
Node2D
└── ActorBase            scripts/actors/actor_base.gd
    ├── Player
    ├── Ally
    └── EnemyBase        scripts/actors/enemies/enemy_base.gd
        ├── Chaser / Charger / Brute / Bomber
        ├── Summoner / Sentinel / Boss
        └── Caster
            └── Archer   ← 全项目唯一的三层玩法继承链
```

`ActorBase` 负责公共生命与视觉，`Player` 负责输入与技能，`EnemyBase` 负责公共敌人机制；具体攻击由子类覆写 `tick()` 实现。

## 怎么读这一卷

每个函数固定给出十项：位置、用途、参数、返回值、调用时机、静态调用方、
关键算法与控制流、状态变化、边界条件、相关测试。其中：

- **用途**取自源码中紧邻函数定义的注释块。**源码没写注释的，这里如实写"源码未写注释"**，
  不代为编造。
- **静态调用方**来自全仓库文本匹配，**无法区分同名不同接收者的函数**。
  这是已知的度量缺陷（项目自己的 D-18 记录过同类错误），因此调用关系**必须点进源码确认**。
- **状态变化**只列出"写入了哪些本文件成员变量"，不声称写入了什么值。

---

本卷覆盖 **14** 个文件、**65** 个函数。

---

## `scripts/actors/actor_base.gd`

**系统归属**：角色与敌人 ｜ **行数**：127 ｜ **函数**：6

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/animation_atlas.gd`

**声明的信号**：`died`（第 3 行）


### 函数清单

#### `configure`

- **位置**：`scripts/actors/actor_base.gd:25`（成员函数，函数体 32 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`stats`：Dictionary、`texture`：Texture2D、`color`：Color
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/actors/ally.gd:19）、`setup`（scripts/actors/enemies/enemy_base.gd:81）、`setup`（scripts/actors/player.gd:50）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`new`、`add_child`、`maxf`、`get_width`、`get_height`、`frames`、`exists`、`hide`、`has_animation` 等 14 个
- **状态变化**：`max_hp`、`hp`、`radius`、`speed`、`fallback_color`、`visual`、`sprite`、`hit_material`、`animation`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `take_damage`

- **位置**：`scripts/actors/actor_base.gd:59`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`amount`：float
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 61 行 `return false`；第 67 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`damage_beacon`（scripts/main.gd:1903）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`hurt_player`（scripts/systems/combat_system.gd:76）、`hurt_ally`（scripts/systems/combat_system.gd:91） 等 22 处
- **关键算法/控制流**：2 个分支判断；调用 `maxf`、`emit`
- **状态变化**：`hp`、`hit_flash`、`dead`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/capture.gd`

#### `set_animation_frozen`

- **位置**：`scripts/actors/actor_base.gd:74`（成员函数，函数体 3 行）
- **用途**：统一冻结/还原静态图动画：主控制器在章节卡、剧情、暂停、升级与结算帧统一调用， 恢复模拟时还原播放速度；缺动画资源（animation 为空）时安全跳过。 存在的理由（v0.3.0 缺陷）：主控制器此前直接读 `actor.animation` 来做冻结， 而守灯灯芯等场地对象是普通 Node2D、没有该属性，暂停/剧情时每帧抛 SCRIPT ERROR。 因此冻结必须走这个显式接口，任何非 ActorBase 的 actors 子节点都不会被误访问。
- **参数**：`frozen`：bool
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 76 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/runtime_freeze.gd`

#### `animate_tick`

- **位置**：`scripts/actors/actor_base.gd:79`（成员函数，函数体 27 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`tick`（scripts/actors/enemies/bomber.gd:3）、`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/brute.gd:2）、`tick`（scripts/actors/enemies/caster.gd:2） 等 11 处
- **关键算法/控制流**：5 个分支判断；调用 `maxf`、`length`、`sin`、`Vector2`、`set_shader_parameter`、`animation_name`、`has_animation`、`play`、`get_frame_count`、`get_animation_speed` 等 14 个
- **状态变化**：`anim_time`、`cast_pose`、`interact_pose`、`hit_flash`、`attack_pose`、`pose_clock`、`last_pose`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw`

- **位置**：`scripts/actors/actor_base.gd:108`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：2 个分支判断；调用 `draw_set_transform`、`Vector2`、`draw_circle`、`Color`、`draw_rect`、`Rect2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `animation_name`

- **位置**：`scripts/actors/actor_base.gd:121`（成员函数，函数体 6 行）
- **用途**：子类覆写专属动作，不通过属性探测猜实体类型。
- **参数**：`moving`：bool
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 127 行 `return "walk" if moving else "idle"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`animate_tick`（scripts/actors/actor_base.gd:79）
- **关键算法/控制流**：5 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/actors/ally.gd`

**系统归属**：角色与敌人 ｜ **行数**：92 ｜ **函数**：8

**继承**：`"res://scripts/actors/actor_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖

**声明的信号**：`downed`（第 4 行）


### 函数清单

#### `setup`

- **位置**：`scripts/actors/ally.gd:19`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`display_name`：String、`texture`：Texture2D、`hp_value`：float、`shot_damage`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：1 个分支判断；调用 `configure`、`fallback_tint`
- **状态变化**：`ally_id`、`title`、`damage`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `fallback_tint`

- **位置**：`scripts/actors/ally.gd:28`（静态函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `Color`；函数体有 1 处 `return`：第 29 行 `return {"mi": Color("f0d6a8"), "lan": Color("efcf92"), "yin": Color("89cbed"), "suo": Color("cc9de5")}.get(id, Color("f0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/actors/ally.gd:19）、`fire`（scripts/actors/ally.gd:62）、`_draw`（scripts/actors/ally.gd:85）
- **关键算法/控制流**：0 个分支判断；调用 `Color`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `set_order`

- **位置**：`scripts/actors/ally.gd:32`（成员函数，函数体 3 行）
- **用途**：下达指令：silent 为真时不弹提示（换幕/清理用）。
- **参数**：`new_order`：String、`point`：Vector2
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`toggle_ally_order`（scripts/main.gd:1351）
- **关键算法/控制流**：0 个分支判断；调用 `queue_redraw`
- **状态变化**：`order`、`guard_point`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `goal_point`

- **位置**：`scripts/actors/ally.gd:37`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 40 行 `return want.clamp(world.ARENA.position + Vector2.ONE * (radius + 6.0), world.ARENA.end - Vector2.ONE * (radius + 6.0))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`run`（tests/field.gd:99）
- **关键算法/控制流**：0 个分支判断；调用 `clamp`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`

#### `tick`

- **位置**：`scripts/actors/ally.gd:42`（成员函数，函数体 18 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：5 个分支判断；调用 `goal_point`、`waypoint`、`get_instance_id`、`distance_to`、`normalized`、`clamp`、`resolve`、`fire`、`animate_tick`
- **状态变化**：`elapsed`、`shot_timer`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `fire`

- **位置**：`scripts/actors/ally.gd:62`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 73 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`_simulate`（scripts/main.gd:1746）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：5 个分支判断；调用 `distance_to`、`normalized`、`add_projectile`、`burst`、`fallback_tint`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/interwoven.gd`

#### `take_damage`

- **位置**：`scripts/actors/ally.gd:79`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`amount`：float
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 83 行 `return accepted`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`damage_beacon`（scripts/main.gd:1903）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`hurt_player`（scripts/systems/combat_system.gd:76）、`hurt_ally`（scripts/systems/combat_system.gd:91） 等 22 处
- **关键算法/控制流**：1 个分支判断；调用 `emit`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/capture.gd`

#### `_draw`

- **位置**：`scripts/actors/ally.gd:85`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `draw_arc`、`Color`、`draw_rect`、`Rect2`、`draw_string`、`Vector2`、`fallback_tint`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/actors/enemies/archer.gd`

**系统归属**：角色与敌人 ｜ **行数**：5 ｜ **函数**：1

**继承**：`"res://scripts/actors/enemies/caster.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `fire_volley`

- **位置**：`scripts/actors/enemies/archer.gd:3`（成员函数，函数体 2 行）
- **用途**：复用远程站位与锁线蓄力，只替换弹型；扇形留出走位窗口。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/caster.gd:2）
- **关键算法/控制流**：1 个分支判断；调用 `enemy_shot`、`rotated`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/actors/enemies/bomber.gd`

**系统归属**：角色与敌人 ｜ **行数**：20 ｜ **函数**：1

**继承**：`"res://scripts/actors/enemies/enemy_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `tick`

- **位置**：`scripts/actors/enemies/bomber.gd:3`（成员函数，函数体 17 行）
- **用途**：近身后锁定自身位置；红圈内蓄力1.1秒，自爆可提前击杀取消。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 11 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：4 个分支判断；调用 `explode`、`take_damage`、`move_to`、`distance_to`、`can_begin_attack`、`begin_windup`、`play_sfx`、`animate_tick`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/actors/enemies/boss.gd`

**系统归属**：角色与敌人 ｜ **行数**：145 ｜ **函数**：4

**继承**：`"res://scripts/actors/enemies/enemy_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/boss_phase.gd`、`scripts/systems/run_metrics.gd`


### 函数清单

#### `stage_for_ratio`

- **位置**：`scripts/actors/enemies/boss.gd:14`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`ratio`：float
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 15 行 `return preload("res://scripts/systems/boss_phase.gd").for_ratio(ratio)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）
- **关键算法/控制流**：0 个分支判断；调用 `for_ratio`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `next_attack_kind`

- **位置**：`scripts/actors/enemies/boss.gd:25`（成员函数，函数体 11 行）
- **用途**：本次 windup 结束后**实际**会执行的招式类型，供预警使用。  为什么单独抽一个函数：此前预警固定按 `pattern % 2` 判定，而结算是按 `stage` 再分 `pattern % 2` 或 `pattern % 3`，两套判据不一致。后果： · 第 3 阶段的 `% 2 == 0` 是**环射**，却给玩家位置画了**落点圈**； · 第 2 阶段的召唤（`% 3 == 2`）拿到一个与召唤无关的圈。 预警在说谎——比没有预警更糟。现在两者共用这一个谓词，不可能再漂移。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 29 行 `return KIND_RING`；第 36 行 `return KIND_AREA if pattern % 2 == 0 else KIND_RING`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：2 个分支判断；调用 `explode`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/warnings.gd`

#### `enter_stage`

- **位置**：`scripts/actors/enemies/boss.gd:39`（成员函数，函数体 17 行）
- **用途**：阶段切换：清场式环波（有预警）＋ 一次明确的文字与音效反馈。
- **参数**：`world`：Node、`next_stage`：int
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`run`（tests/completion_v010.gd:14）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：1 个分支判断；调用 `text`、`Vector2`、`Color`、`play_music`、`ring`、`play_sfx`、`toast`、`achieve`、`clear_warning`
- **状态变化**：`stage`、`depth_exposure`、`stage_flash`、`pattern`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/completion_v010.gd`、`tests/warnings.gd`

#### `tick`

- **位置**：`scripts/actors/enemies/boss.gd:57`（成员函数，函数体 88 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：25 个分支判断；调用 `maxf`、`owns`、`size`、`append`、`toast`、`distance_to`、`stage_for_ratio`、`enter_stage`、`enemy_shot`、`rotated` 等 26 个
- **状态变化**：`depth_exposure`、`depth_hazard_clock`、`stage_flash`、`enraged`、`pattern`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/actors/enemies/brute.gd`

**系统归属**：角色与敌人 ｜ **行数**：22 ｜ **函数**：1

**继承**：`"res://scripts/actors/enemies/enemy_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `tick`

- **位置**：`scripts/actors/enemies/brute.gd:2`（成员函数，函数体 20 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：4 个分支判断；调用 `explode`、`clear_warning`、`move_to`、`can_begin_attack`、`distance_to`、`play_sfx`、`begin_windup`、`contact`、`animate_tick`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/actors/enemies/caster.gd`

**系统归属**：角色与敌人 ｜ **行数**：32 ｜ **函数**：2

**继承**：`"res://scripts/actors/enemies/enemy_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `tick`

- **位置**：`scripts/actors/enemies/caster.gd:2`（成员函数，函数体 27 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：6 个分支判断；调用 `distance_to`、`fire_volley`、`clear_warning`、`move_to`、`can_begin_attack`、`play_sfx`、`begin_windup`、`normalized`、`clamp`、`contact` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `fire_volley`

- **位置**：`scripts/actors/enemies/caster.gd:31`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/caster.gd:2）
- **关键算法/控制流**：0 个分支判断；调用 `enemy_shot`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/actors/enemies/chapter_boss.gd`

**系统归属**：角色与敌人 ｜ **行数**：229 ｜ **函数**：15

**继承**：`"res://scripts/actors/enemies/enemy_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/boss_combos.json`

**依赖的脚本**：`scripts/systems/boss_phase.gd`


### 函数清单

#### `configure_identity`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:24`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`profile`：Dictionary、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）
- **关键算法/控制流**：2 个分支判断；调用 `rules_for`、`get`、`duplicate`、`boss_frames`、`new`、`add_child`、`play`、`hide`、`get_frame_texture`、`maxf` 等 16 个
- **状态变化**：`difficulty_extra_moves`、`identity`、`title`、`moves`、`add_charge`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `configure_finale`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:48`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）
- **关键算法/控制流**：2 个分支判断；调用 `act_count`、`act_baseline`、`get`、`clear`、`append`、`reduce`、`toast`
- **状态变化**：`finale`、`transition_seconds`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `remaining_after_stage`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:58`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 61 行 `return total`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`phase_ratio`（scripts/actors/enemies/chapter_boss.gd:62）、`take_damage`（scripts/actors/enemies/chapter_boss.gd:64）、`run`（tests/features_v010_shots.gd:14）、`run`（tests/features_v09_shots.gd:12）
- **关键算法/控制流**：1 个分支判断；调用 `size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010_shots.gd`、`tests/features_v09_shots.gd`

#### `phase_ratio`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:62`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 63 行 `return clampf((hp-remaining_after_stage())/maxf(1,phase_hp[stage-1]),0,1) if finale else hp/maxf(1,max_hp)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_boss_bars`（scripts/systems/depth_view.gd:123）
- **关键算法/控制流**：0 个分支判断；调用 `clampf`、`remaining_after_stage`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `take_damage`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:64`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`amount`：float
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 72 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`damage_beacon`（scripts/main.gd:1903）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`hurt_player`（scripts/systems/combat_system.gd:76）、`hurt_ally`（scripts/systems/combat_system.gd:91） 等 22 处
- **关键算法/控制流**：5 个分支判断；调用 `remaining_after_stage`、`maxf`
- **状态变化**：`pending_stage`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/capture.gd`

#### `available_moves`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:73`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 80 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`select_attack`（scripts/actors/enemies/chapter_boss.gd:147）、`run`（tests/features_v09.gd:18）
- **关键算法/控制流**：4 个分支判断；调用 `duplicate`、`slice`、`mini`、`size`、`append`、`append_array`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v09.gd`

#### `stage_for_ratio`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:82`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`ratio`：float
- **返回值**：声明为 `int`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `enter_stage`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:83`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`next_stage`：int
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`run`（tests/completion_v010.gd:14）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：0 个分支判断；调用 `clear`、`clear_warning`、`ring`、`Color`、`text`、`Vector2`、`toast`、`achieve`
- **状态变化**：`barrage_waves`、`combo_name`、`stage`、`stage_flash`、`pattern`、`depth_exposure`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/completion_v010.gd`、`tests/warnings.gd`

#### `next_attack_kind`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:93`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 94 行 `return str(attack.get("warning",KIND_AREA))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/warnings.gd`

#### `tick`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:95`（成员函数，函数体 48 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：17 个分支判断；调用 `maxf`、`distance_to`、`enter_stage`、`play_sfx`、`animate_tick`、`apply_form`、`stage_for_ratio`、`play_music`、`enemy_shot`、`rotated` 等 25 个
- **状态变化**：`depth_exposure`、`depth_hazard_clock`、`stage_flash`、`pending_stage`、`transition_left`、`barrage_clock`、`barrage_waves`、`guard_active`、`pattern`、`combo_steps`、`combo_name`、`attack`、`weak_hits`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `select_attack`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:147`（成员函数，函数体 11 行）
- **用途**：连招是有上限的顺序队列：每一步重新锁位置、申请预警名额，再结算。 不把多种伤害同帧叠到玩家身上；转阶段清队列，末步提供反击恢复窗口。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 156 行 `return combo_queue.pop_front()`；第 158 行 `return pool[(pattern+stage if stage>=2 and identity=="heart" else pattern)%pool.size()].duplicate(true)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`run`（tests/completion_v010.gd:14）
- **关键算法/控制流**：4 个分支判断；调用 `is_empty`、`pop_front`、`get`、`filter`、`size`、`slice`、`append`、`duplicate`、`available_moves`
- **状态变化**：`combo_started`、`combo_name`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`

#### `execute`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:159`（成员函数，函数体 37 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`tool_action`（scripts/ui/debug_sidebar.gd:433）、`run`（tests/campaign_v08.gd:16）、`run`（tests/completion_v010.gd:14）、`run`（tests/features_v010.gd:13） 等 8 处
- **关键算法/控制流**：13 个分支判断；调用 `get`、`text`、`Vector2`、`Color`、`explode`、`enemy_shot`、`rotated`、`resolve`、`get_closest_point_to_segment`、`distance_to` 等 21 个
- **状态变化**：`barrage_waves`、`barrage_clock`、`charges_spent`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/completion_v010.gd`、`tests/features_v010.gd`、`tests/features_v012.gd`

#### `incoming_multiplier`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:197`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 201 行 `return 1.4 if depth_exposure>0 else 1.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hurt_enemy`（scripts/systems/combat_system.gd:39）
- **关键算法/控制流**：2 个分支判断；调用 `normalized`、`dot`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `apply_form`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:204`（成员函数，函数体 14 行）
- **用途**：保留碰撞体，视觉阶段变化仅作用在美术节点；冠片/肩翼使轮廓也不同。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`run`（tests/features_v010_shots.gd:14）、`run`（tests/features_v09_shots.gd:12）
- **关键算法/控制流**：7 个分支判断；调用 `boss_form`、`new`、`add_child`、`maxf`、`get_width`、`get_height`、`show`、`hide`、`Color`、`queue_redraw`
- **状态变化**：`phase_sprite`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/features_v010_shots.gd`、`tests/features_v09_shots.gd`

#### `_draw`

- **位置**：`scripts/actors/enemies/chapter_boss.gd:219`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：4 个分支判断；调用 `Color`、`PackedVector2Array`、`Vector2`、`draw_colored_polygon`、`draw_polyline`、`draw_line`、`absf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/actors/enemies/charger.gd`

**系统归属**：角色与敌人 ｜ **行数**：33 ｜ **函数**：1

**继承**：`"res://scripts/actors/enemies/enemy_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `tick`

- **位置**：`scripts/actors/enemies/charger.gd:3`（成员函数，函数体 30 行）
- **用途**：朝向在预警开始时锁定；玩家可横向闪避。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：4 个分支判断；调用 `move_to`、`can_begin_attack`、`distance_to`、`play_sfx`、`begin_windup`、`normalized`、`clear_warning`、`clamp`、`contact`、`animate_tick`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/actors/enemies/chaser.gd`

**系统归属**：角色与敌人 ｜ **行数**：4 ｜ **函数**：1

**继承**：`"res://scripts/actors/enemies/enemy_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `tick`

- **位置**：`scripts/actors/enemies/chaser.gd:2`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：0 个分支判断；调用 `contact`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/actors/enemies/enemy_base.gd`

**系统归属**：角色与敌人 ｜ **行数**：161 ｜ **函数**：14

**继承**：`"res://scripts/actors/actor_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/difficulty.json`、`data/spawns.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `clear_warning`

- **位置**：`scripts/actors/enemies/enemy_base.gd:57`（成员函数，函数体 4 行）
- **用途**：预警字段的生命周期：开始预警时写字段，解析/取消时必须调用 clear_warning()。 真实事故（玩家可见）：冲锋兵/咒师/哨戒在预警结束后只清了 warning_line， 留下 warning_radius(250/300/500) 与默认的 warning_position(0,0)， 渲染层把它当成圆形预警画在**左上角**；炼狱的方位提示也会指向那个幽灵方向。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enter_stage`（scripts/actors/enemies/boss.gd:39）、`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/brute.gd:2）、`tick`（scripts/actors/enemies/caster.gd:2）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83） 等 9 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`warning_line`、`warning_radius`、`warning_position`、`warning_kind`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `has_line_warning`

- **位置**：`scripts/actors/enemies/enemy_base.gd:64`（成员函数，函数体 1 行）
- **用途**：线状预警：冲锋/扇形/光束的锁线。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 65 行 `return warning_line and warning_radius > 0.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/warnings.gd`

#### `has_area_warning`

- **位置**：`scripts/actors/enemies/enemy_base.gd:69`（成员函数，函数体 2 行）
- **用途**：区域预警：**只有真实落点**才画实心圆，且落点必须在竞技场内 （默认的 (0,0) 视为没有预警）。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 70 行 `return ((not warning_line) and warning_kind == KIND_AREA`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`collect`（scripts/systems/threat_hint.gd:44）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/warnings.gd`

#### `has_ring_warning`

- **位置**：`scripts/actors/enemies/enemy_base.gd:74`（成员函数，函数体 1 行）
- **用途**：环射预警：从自身向四周发散，用环+放射刻度表达，不承诺受击区域。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 75 行 `return (not warning_line) and warning_kind == KIND_RING and warning_radius > 0.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/warnings.gd`

#### `has_summon_warning`

- **位置**：`scripts/actors/enemies/enemy_base.gd:78`（成员函数，函数体 1 行）
- **用途**：召唤预警：自身施法，产物出现在别处，不承诺任何受击区域。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 79 行 `return (not warning_line) and warning_kind == KIND_SUMMON and warning_radius > 0.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/warnings.gd`

#### `setup`

- **位置**：`scripts/actors/enemies/enemy_base.gd:81`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`enemy_kind`：String、`stats`：Dictionary、`texture`：Texture2D、`scale_factor`：float、`is_elite`：bool（默认 `false`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：1 个分支判断；调用 `duplicate`、`configure`、`Color`、`get`
- **状态变化**：`contact_damage`、`xp_value`、`elite`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `tick`

- **位置**：`scripts/actors/enemies/enemy_base.gd:93`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：0 个分支判断；调用 `move_to`、`enemy_focus`、`animate_tick`
- **状态变化**：`attack_timer`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `move_to`

- **位置**：`scripts/actors/enemies/enemy_base.gd:99`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`target`：Vector2、`move_speed`：float、`dt`：float
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 103 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/brute.gd:2）、`tick`（scripts/actors/enemies/caster.gd:2）、`tick`（scripts/actors/enemies/chapter_boss.gd:95） 等 11 处
- **关键算法/控制流**：1 个分支判断；调用 `waypoint`、`normalized`
- **状态变化**：`facing_direction`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/expansion.gd`、`tests/field.gd`

#### `hit_damage`

- **位置**：`scripts/actors/enemies/enemy_base.gd:111`（成员函数，函数体 1 行）
- **用途**：接触伤害：精英光环的增伤在这里生效（远程弹丸走的是 spawn 时算好的 contact_damage， 因此光环对近战更明显——这正好把"贴着精英的怪更危险"变成可读的空间信息）。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 112 行 `return contact_damage * aura_damage`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`contact`（scripts/actors/enemies/enemy_base.gd:114）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `contact`

- **位置**：`scripts/actors/enemies/enemy_base.gd:114`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/brute.gd:2）、`tick`（scripts/actors/enemies/caster.gd:2）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`tick`（scripts/actors/enemies/charger.gd:3） 等 8 处
- **关键算法/控制流**：1 个分支判断；调用 `distance_to`、`hurt_player`、`hit_damage`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `begin_windup`

- **位置**：`scripts/actors/enemies/enemy_base.gd:123`（成员函数，函数体 9 行）
- **用途**：进入预警：所有敌人都必须走这里设置 windup。  公平护栏（data/difficulty.json → fairness.reaction_floor）在这里统一生效： 预警时长按难度缩放后会**夹到 0.62 秒以上**，因此"后期更难"永远不能通过 "看不清预警"来实现。取不到 world 时退回原始值（缺环境也要能跑）。
- **参数**：`world`：Node、`seconds`：float
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 132 行 `return value`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/brute.gd:2）、`tick`（scripts/actors/enemies/caster.gd:2）、`tick`（scripts/actors/enemies/chapter_boss.gd:95） 等 9 处
- **关键算法/控制流**：2 个分支判断；调用 `has_method`、`windup_seconds`、`note_attack_started`
- **状态变化**：`windup`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/metrics.gd`

#### `_draw`

- **位置**：`scripts/actors/enemies/enemy_base.gd:134`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：3 个分支判断；调用 `draw_arc`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `animation_name`

- **位置**：`scripts/actors/enemies/enemy_base.gd:155`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`moving`：bool
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 157 行 `return super.animation_name(moving)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`animate_tick`（scripts/actors/actor_base.gd:79）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `take_damage`

- **位置**：`scripts/actors/enemies/enemy_base.gd:159`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`amount`：float
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 161 行 `return super.take_damage(amount)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`damage_beacon`（scripts/main.gd:1903）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`hurt_player`（scripts/systems/combat_system.gd:76）、`hurt_ally`（scripts/systems/combat_system.gd:91） 等 22 处
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/capture.gd`

---

## `scripts/actors/enemies/sentinel.gd`

**系统归属**：角色与敌人 ｜ **行数**：27 ｜ **函数**：1

**继承**：`"res://scripts/actors/enemies/enemy_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `tick`

- **位置**：`scripts/actors/enemies/sentinel.gd:4`（成员函数，函数体 23 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：4 个分支判断；调用 `maxf`、`enemy_beam`、`clear_warning`、`move_to`、`can_begin_attack`、`begin_windup`、`normalized`、`play_sfx`、`contact`、`animate_tick`
- **状态变化**：`beam_flash`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/actors/enemies/summoner.gd`

**系统归属**：角色与敌人 ｜ **行数**：44 ｜ **函数**：1

**继承**：`"res://scripts/actors/enemies/enemy_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/run_metrics.gd`


### 函数清单

#### `tick`

- **位置**：`scripts/actors/enemies/summoner.gd:4`（成员函数，函数体 40 行）
- **用途**：支援型：召唤仍受普通预算、软上限与安全出生距离限制。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：11 个分支判断；调用 `size`、`current`、`note_spawn`、`can_afford`、`spawn_enemy`、`ring`、`Color`、`clear_warning`、`distance_to`、`move_to` 等 16 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/actors/player.gd`

**系统归属**：角色与敌人 ｜ **行数**：180 ｜ **函数**：9

**继承**：`"res://scripts/actors/actor_base.gd"` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/actors/player.gd:50`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`texture`：Texture2D、`profile`：Dictionary（默认 `{}`）
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `get`、`configure`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `tick`

- **位置**：`scripts/actors/player.gd:54`（成员函数，函数体 27 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`arena`：Rect2、`direction`：Vector2
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：6 个分支判断；调用 `maxf`、`normalized`、`lerp`、`clampf`、`clamp`、`animate_tick`
- **状态变化**：`slow_time`、`invulnerable`、`dash_cd`、`orbit_timer`、`skill_cd`、`dash_time`、`shot_timer`、`aura_timer`、`facing`、`move_velocity`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `dash`

- **位置**：`scripts/actors/player.gd:83`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 85 行 `return false`；第 89 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/smoke.gd:15）
- **关键算法/控制流**：1 个分支判断；调用 `maxf`
- **状态变化**：`dash_time`、`dash_cd`、`invulnerable`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/smoke.gd`

#### `heal`

- **位置**：`scripts/actors/player.gd:99`（成员函数，函数体 13 行）
- **用途**：返回**实际回复**的生命值。预算不足时可能小于 amount，甚至为 0。 只申请"真正缺的那部分"，所以满血时不会白白吃掉预算。
- **参数**：`amount`：float
- **返回值**：声明为 `float`；函数体有 4 处 `return`：第 101 行 `return 0.0`；第 104 行 `return 0.0`；第 109 行 `return 0.0`；第 112 行 `return hp - before`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_upgrade`（scripts/actors/player.gd:138）、`apply_boon`（scripts/main.gd:1067）、`chapter_cleared`（scripts/main.gd:1235）、`apply_rewards`（scripts/main.gd:1501）、`stage_cleared`（scripts/main.gd:2396） 等 11 处
- **关键算法/控制流**：4 个分支判断；调用 `minf`、`is_valid`、`clampf`、`call`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `take_damage`

- **位置**：`scripts/actors/player.gd:114`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`amount`：float
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 116 行 `return false`；第 120 行 `return false`；第 126 行 `return accepted`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`damage_beacon`（scripts/main.gd:1903）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`hurt_player`（scripts/systems/combat_system.gd:76）、`hurt_ally`（scripts/systems/combat_system.gd:91） 等 22 处
- **关键算法/控制流**：3 个分支判断；调用 `maxf`
- **状态变化**：`shield_charges`、`invulnerable`、`slow_time`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/capture.gd`

#### `xp_needed`

- **位置**：`scripts/actors/player.gd:128`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 130 行 `return 5 + level * 3`；第 136 行 `return base + linear * level + ceili(bend * late * late)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`resume`（scripts/main.gd:1582）、`force_play_state`（scripts/main.gd:1619）、`_simulate`（scripts/main.gd:1746）、`level_up`（scripts/main.gd:2432）、`sheet_text`（scripts/ui/character_sheet.gd:100） 等 11 处
- **关键算法/控制流**：1 个分支判断；调用 `is_empty`、`maxi`、`get`、`maxf`、`ceili`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/interwoven.gd`、`tests/progression.gd`、`tests/runtime.gd`、`tests/runtime_freeze.gd`

#### `apply_upgrade`

- **位置**：`scripts/actors/player.gd:138`（成员函数，函数体 20 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_upgrade`（scripts/main.gd:2453）、`run`（tests/expansion.gd:15）、`screenshot_build`（tests/ttk.gd:128）
- **关键算法/控制流**：2 个分支判断；调用 `append`、`mini`、`minf`、`maxf`、`heal`
- **状态变化**：`shot_pattern`、`bounces`、`crit_chance`、`pierce`、`armor`、`dash_interval`、`damage`、`interval`、`shots`、`magnet`、`aura`、`skill_interval`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/expansion.gd`、`tests/ttk.gd`

#### `apply_character`

- **位置**：`scripts/actors/player.gd:160`（成员函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`profile`：Dictionary、`texture`：Texture2D（默认 `null`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`create_player`（scripts/main.gd:397）
- **关键算法/控制流**：2 个分支判断；调用 `bool`、`Color`、`maxf`、`get_width`、`get_height`
- **状态变化**：`character_id`、`damage`、`interval`、`shots`、`aura`、`crit_chance`、`pierce`、`dash_burst`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `animation_name`

- **位置**：`scripts/actors/player.gd:178`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`moving`：bool
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 180 行 `return super.animation_name(moving)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`animate_tick`（scripts/actors/actor_base.gd:79）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

