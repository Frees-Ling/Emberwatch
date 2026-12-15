# 代码手册 · 卷 2：系统层 scripts/systems/

> **自动生成，请勿手改。** 由 `python3 -m tools.docsite.codemanual` 从当前源码提取。
> 生成时间：2026-12-15T13:41:18+08:00 ｜ 基线提交：`d5c979f`（**有未提交改动**，本手册反映的是工作树内容。）
>
> 重新生成：`python3 tools/serve_docs.py --build`

系统层承载真正的玩法算法。多数系统 `extends RefCounted`——它们不是场景节点，由主控制器创建并持有，只提供纯逻辑接口。

少数几个是 `Node2D`：`arena_view`（场地绘制）、`beacon`（灯芯）、`lamp`（次灯）、`oath_bell`（誓言钟）、`altar`（祭坛）、`ground_light`（受光层）、`effects_system`。**这些场地对象都不是 `ActorBase`**，主控制器遍历 `actors` 子节点时必须做类型判断——AGENTS.md 记录过因属性探测导致每帧报错的事故。

## 怎么读这一卷

每个函数固定给出十项：位置、用途、参数、返回值、调用时机、静态调用方、
关键算法与控制流、状态变化、边界条件、相关测试。其中：

- **用途**取自源码中紧邻函数定义的注释块。**源码没写注释的，这里如实写"源码未写注释"**，
  不代为编造。
- **静态调用方**来自全仓库文本匹配，**无法区分同名不同接收者的函数**。
  这是已知的度量缺陷（项目自己的 D-18 记录过同类错误），因此调用关系**必须点进源码确认**。
- **状态变化**只列出"写入了哪些本文件成员变量"，不声称写入了什么值。

---

本卷覆盖 **57** 个文件、**656** 个函数。

---

## `scripts/systems/achievement_system.gd`

**系统归属**：系统层 ｜ **行数**：331 ｜ **函数**：24

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/achievements.json`

**依赖的脚本**：`scripts/systems/player_storage.gd`

**声明的信号**：`unlocked`（第 11 行）


### 函数清单

#### `_init`

- **位置**：`scripts/systems/achievement_system.gd:28`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Variant（默认 `[]`）、`path`：String（默认 `""`）
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `path`、`_load_definitions`、`_load_save`、`evaluate_meta`
- **状态变化**：`save_path`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_load_definitions`

- **位置**：`scripts/systems/achievement_system.gd:34`（成员函数，函数体 23 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Variant
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_init`（scripts/systems/achievement_system.gd:28）
- **关键算法/控制流**：7 个分支判断；调用 `get`、`has`、`push_warning`、`duplicate`、`maxi`、`append`
- **状态变化**：`categories`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_load_save`

- **位置**：`scripts/systems/achievement_system.gd:59`（成员函数，函数体 33 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 68 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_init`（scripts/systems/achievement_system.gd:28）
- **关键算法/控制流**：12 个分支判断；调用 `new`、`get_value`、`clampi`、`target_of`、`size`、`get`、`maxi`、`bool`、`has_section`、`get_section_keys` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `target_of`

- **位置**：`scripts/systems/achievement_system.gd:96`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`definition`：Dictionary
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 97 行 `return maxi(1, int(definition.get("target", 1)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_load_save`（scripts/systems/achievement_system.gd:59）、`progress_text`（scripts/systems/achievement_system.gd:130）、`progress_ratio`（scripts/systems/achievement_system.gd:142）、`record`（scripts/systems/achievement_system.gd:173）、`grant`（scripts/systems/achievement_system.gd:214） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `maxi`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `count`

- **位置**：`scripts/systems/achievement_system.gd:99`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 100 行 `return int(progress.get(id, 0))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_update_resonance`（scripts/main.gd:1113）、`chapter_cleared`（scripts/main.gd:1235）、`toggle_ally_order`（scripts/main.gd:1351）、`progress_text`（scripts/systems/achievement_system.gd:130）、`progress_ratio`（scripts/systems/achievement_system.gd:142） 等 18 处
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_flow_v08.gd`、`tests/campaign_v08.gd`、`tests/debug.gd`

#### `is_unlocked`

- **位置**：`scripts/systems/achievement_system.gd:102`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 103 行 `return bool(unlocked_ids.get(id, false))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`is_spoiler_locked`（scripts/systems/achievement_system.gd:115）、`progress_text`（scripts/systems/achievement_system.gd:130）、`progress_ratio`（scripts/systems/achievement_system.gd:142）、`totals`（scripts/systems/achievement_system.gd:162）、`record`（scripts/systems/achievement_system.gd:173） 等 15 处
- **关键算法/控制流**：0 个分支判断；调用 `bool`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/field.gd`、`tests/v040.gd`

#### `distinct_values`

- **位置**：`scripts/systems/achievement_system.gd:105`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 106 行 `return sets.get(id, {}).size()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `unlocked_date`

- **位置**：`scripts/systems/achievement_system.gd:108`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 109 行 `return str(unlocked_at.get(id, ""))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`progress_text`（scripts/systems/achievement_system.gd:130）、`write`（scripts/systems/achievement_system.gd:312）、`run`（tests/achievements.gd:20）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `definition`

- **位置**：`scripts/systems/achievement_system.gd:111`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 112 行 `return definition_by_id.get(id, {})`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`report_unlocks`（scripts/main.gd:1535）、`buy_item`（scripts/main.gd:2600）、`is_spoiler_locked`（scripts/systems/achievement_system.gd:115）、`display_name`（scripts/systems/achievement_system.gd:119）、`display_description`（scripts/systems/achievement_system.gd:124） 等 16 处
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `is_spoiler_locked`

- **位置**：`scripts/systems/achievement_system.gd:115`（成员函数，函数体 2 行）
- **用途**：隐藏且未解锁：界面只能显示提示语，不能显示名称与说明。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 117 行 `return bool(entry.get("hidden", false)) and not is_unlocked(id)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`display_name`（scripts/systems/achievement_system.gd:119）、`display_description`（scripts/systems/achievement_system.gd:124）、`build_row`（scripts/ui/achievement_page.gd:156）、`run`（tests/achievements.gd:20）
- **关键算法/控制流**：0 个分支判断；调用 `definition`、`bool`、`get`、`is_unlocked`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `display_name`

- **位置**：`scripts/systems/achievement_system.gd:119`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 121 行 `return "？？？"`；第 122 行 `return str(definition(id).get("name", id))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_row`（scripts/ui/achievement_page.gd:156）、`run`（tests/achievements.gd:20）
- **关键算法/控制流**：1 个分支判断；调用 `is_spoiler_locked`、`definition`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `display_description`

- **位置**：`scripts/systems/achievement_system.gd:124`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 127 行 `return str(entry.get("hint", "尚未解锁的剧透成就。"))`；第 128 行 `return str(entry.get("description", ""))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_row`（scripts/ui/achievement_page.gd:156）、`run`（tests/achievements.gd:20）
- **关键算法/控制流**：1 个分支判断；调用 `definition`、`is_spoiler_locked`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `progress_text`

- **位置**：`scripts/systems/achievement_system.gd:130`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 4 处 `return`：第 133 行 `return "已达成" + (" · " + when if when != "" else "")`；第 137 行 `return "总目标 · 未达成"`；第 139 行 `return "未达成"`；第 140 行 `return "%d / %d" % [count(id), target_of(entry)]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`objective_line`（scripts/main.gd:2632）、`build_row`（scripts/ui/achievement_page.gd:156）、`refresh`（scripts/ui/hud_layer.gd:178）、`run`（tests/achievements.gd:20）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：3 个分支判断；调用 `is_unlocked`、`unlocked_date`、`definition`、`get`、`target_of`、`count`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/dialogue_ui.gd`

#### `progress_ratio`

- **位置**：`scripts/systems/achievement_system.gd:142`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 144 行 `return 1.0`；第 145 行 `return clampf(float(count(id)) / float(target_of(definition(id))), 0.0, 1.0)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_row`（scripts/ui/achievement_page.gd:156）
- **关键算法/控制流**：1 个分支判断；调用 `is_unlocked`、`clampf`、`count`、`target_of`、`definition`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `category_name`

- **位置**：`scripts/systems/achievement_system.gd:147`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`category_id`：String
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 150 行 `return str(entry.get("name", category_id))`；第 151 行 `return category_id`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh_header`（scripts/ui/achievement_page.gd:147）、`build_row`（scripts/ui/achievement_page.gd:156）
- **关键算法/控制流**：2 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `in_category`

- **位置**：`scripts/systems/achievement_system.gd:153`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`category_id`：String
- **返回值**：声明为 `Array`；函数体有 2 处 `return`：第 155 行 `return definitions.duplicate()`；第 160 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`totals`（scripts/systems/achievement_system.gd:162）、`rebuild_list`（scripts/ui/achievement_page.gd:132）、`refresh_header`（scripts/ui/achievement_page.gd:147）、`run`（tests/achievements.gd:20）
- **关键算法/控制流**：3 个分支判断；调用 `duplicate`、`get`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `totals`

- **位置**：`scripts/systems/achievement_system.gd:162`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`category_id`：String（默认 `""`）
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 168 行 `return {"unlocked": done, "total": pool.size(), "ratio": float(done) / maxf(1.0, float(pool.size()))}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu_records`（scripts/main.gd:535）、`show_codex`（scripts/main.gd:657）、`real_progress_summary`（scripts/systems/debug_director.gd:605）、`sandbox_progress_summary`（scripts/systems/debug_director.gd:618）、`rebuild_filters`（scripts/ui/achievement_page.gd:98） 等 7 处
- **关键算法/控制流**：2 个分支判断；调用 `in_category`、`is_unlocked`、`size`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `record`

- **位置**：`scripts/systems/achievement_system.gd:173`（成员函数，函数体 38 行）
- **用途**：上报一个游戏事件；返回本次新解锁的成就 id 列表（幂等，重复上报返回空）。
- **参数**：`event`：String、`context`：Dictionary（默认 `{}`）
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 211 行 `return gained`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chronicle_failed`（scripts/main.gd:1211）、`show_ending`（scripts/main.gd:1307）、`achieve`（scripts/main.gd:1517）、`stage_cleared`（scripts/main.gd:2396）、`finish`（scripts/main.gd:2461） 等 11 处
- **关键算法/控制流**：14 个分支判断；调用 `get`、`is_unlocked`、`_context_matches`、`count`、`has`、`size`、`mini`、`target_of`、`_mark_unlocked`、`append` 等 16 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/capture.gd`、`tests/expansion.gd`、`tests/field.gd`

#### `grant`

- **位置**：`scripts/systems/achievement_system.gd:214`（成员函数，函数体 14 行）
- **用途**：由剧情数据直接授予（StoryGraph 的 achievement 效果）。返回是否新解锁。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 217 行 `return false`；第 219 行 `return false`；第 228 行 `return fresh`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`drain_story_achievements`（scripts/main.gd:1526）、`buy_item`（scripts/main.gd:2600）、`execute`（scripts/systems/developer_tools.gd:24）、`resolve`（scripts/systems/expedition_system.gd:101）、`run`（tests/achievements.gd:20） 等 11 处
- **关键算法/控制流**：4 个分支判断；调用 `has`、`push_warning`、`is_unlocked`、`definition`、`get`、`target_of`、`_mark_unlocked`、`evaluate_meta`、`is_empty`、`write` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08.gd`、`tests/capture.gd`、`tests/debug.gd`

#### `_mark_unlocked`

- **位置**：`scripts/systems/achievement_system.gd:231`（成员函数，函数体 6 行）
- **用途**：标记解锁：只增不减，已解锁的成就不会被后面的版本或存档覆盖回未解锁。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 237 行 `return not was`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`record`（scripts/systems/achievement_system.gd:173）、`grant`（scripts/systems/achievement_system.gd:214）、`evaluate_meta`（scripts/systems/achievement_system.gd:241）
- **关键算法/控制流**：1 个分支判断；调用 `is_unlocked`、`get`、`get_date_string_from_system`、`maxi`、`count`、`target_of`、`definition`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `evaluate_meta`

- **位置**：`scripts/systems/achievement_system.gd:241`（成员函数，函数体 17 行）
- **用途**：总成就：需要列出的前置成就全部解锁，并且（可选）解锁数量达到门槛。 计数只统计非 meta 成就，避免“总成就算总成就”的循环定义。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 258 行 `return gained`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_init`（scripts/systems/achievement_system.gd:28）、`record`（scripts/systems/achievement_system.gd:173）、`grant`（scripts/systems/achievement_system.gd:214）
- **关键算法/控制流**：6 个分支判断；调用 `get`、`is_unlocked`、`_meta_ready`、`_mark_unlocked`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_meta_ready`

- **位置**：`scripts/systems/achievement_system.gd:260`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`definition`：Dictionary
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 263 行 `return false`；第 273 行 `return false`；第 274 行 `return true`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`evaluate_meta`（scripts/systems/achievement_system.gd:241）
- **关键算法/控制流**：7 个分支判断；调用 `get`、`is_unlocked`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_context_matches`

- **位置**：`scripts/systems/achievement_system.gd:276`（成员函数，函数体 32 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`definition`：Dictionary、`context`：Dictionary
- **返回值**：声明为 `bool`；函数体有 10 处 `return`：第 278 行 `return false`；第 280 行 `return false`；第 287 行 `return false`；第 289 行 `return false` 等 10 处
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`record`（scripts/systems/achievement_system.gd:173）、`run`（tests/achievements.gd:20）
- **关键算法/控制流**：14 个分支判断；调用 `get`、`is_equal_approx`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `write`

- **位置**：`scripts/systems/achievement_system.gd:312`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 314 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`record`（scripts/systems/achievement_system.gd:173）、`grant`（scripts/systems/achievement_system.gd:214）、`remember`（scripts/systems/story_archive.gd:34）、`record_ending`（scripts/systems/story_archive.gd:41）、`record_echoes`（scripts/systems/story_archive.gd:53） 等 9 处
- **关键算法/控制流**：7 个分支判断；调用 `new`、`set_value`、`count`、`get`、`keys`、`is_unlocked`、`unlocked_date`、`split`、`size`、`save` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

---

## `scripts/systems/altar.gd`

**系统归属**：系统层 ｜ **行数**：170 ｜ **函数**：10

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/systems/altar.gd:45`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`data`：Dictionary、`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `get`、`maxf`、`clampi`、`duplicate`、`Vector2`、`queue_redraw`
- **状态变化**：`world`、`title`、`radius`、`charge_time`、`risk_damage`、`emit_interval`、`emit_count`、`wave_pool`、`boon`、`boon_text`、`hint`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `active`

- **位置**：`scripts/systems/altar.gd:61`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 62 行 `return not spent`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup_map_theme`（scripts/main.gd:1139）、`draw_map_theme`（scripts/systems/arena_view.gd:609）、`_valid_spot`（scripts/systems/terrain.gd:75）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `player_inside`

- **位置**：`scripts/systems/altar.gd:65`（成员函数，函数体 3 行）
- **用途**：玩家是否站在充能圈内。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 67 行 `return false`；第 68 行 `return not world.player.dead and position.distance_to(world.player.position) <= radius`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`status_text`（scripts/systems/altar.gd:75）、`tick`（scripts/systems/altar.gd:87）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`、`distance_to`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `damage_taken_multiplier`

- **位置**：`scripts/systems/altar.gd:71`（成员函数，函数体 1 行）
- **用途**：风险倍率：充能期间玩家的受伤放大。由 CombatSystem 在结算伤害时读取。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 72 行 `return risk_damage if (charging and not spent) else 1.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hurt_player`（scripts/systems/combat_system.gd:76）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `status_text`

- **位置**：`scripts/systems/altar.gd:75`（成员函数，函数体 7 行）
- **用途**：HUD 用的一行状态。已熄灭返回空串，不占位置。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 4 处 `return`：第 77 行 `return ""`；第 79 行 `return "祭坛 %d%% 受伤×%.1f" % [roundi(progress * 100.0), risk_damage]`；第 81 行 `return "祭坛 站立充能 受伤×%.1f" % risk_damage`；第 82 行 `return "祭坛 %s" % (boon_text if boon_text != "" else "未充能")`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：3 个分支判断；调用 `roundi`、`player_inside`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `facts`

- **位置**：`scripts/systems/altar.gd:84`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 85 行 `return {"altar_used": spent, "altar_emitted": emitted}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_facts`（scripts/main.gd:1464）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `tick`

- **位置**：`scripts/systems/altar.gd:87`（成员函数，函数体 23 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world_ref`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 89 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：8 个分支判断；调用 `player_inside`、`toast`、`roundi`、`play_sfx`、`minf`、`_emit`、`_complete`、`maxf`、`queue_redraw`
- **状态变化**：`charging`、`last_event`、`progress`、`emit_timer`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `_emit`

- **位置**：`scripts/systems/altar.gd:113`（成员函数，函数体 22 行）
- **用途**：充能的代价：引一波敌人。数量与种类都来自数据，且受既有的容器上限与预算约束。
- **参数**：`world_ref`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/altar.gd:87）
- **关键算法/控制流**：6 个分支判断；调用 `is_empty`、`current`、`duplicate`、`size`、`randi_range`、`randf_range`、`rotated`、`clamp`、`spawn_enemy`、`ring` 等 14 个
- **状态变化**：`emitted`、`last_event`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_complete`

- **位置**：`scripts/systems/altar.gd:137`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world_ref`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/altar.gd:87）
- **关键算法/控制流**：0 个分支判断；调用 `ring`、`Color`、`text`、`Vector2`、`play_sfx`、`apply_boon`、`toast`、`else`、`queue_redraw`
- **状态变化**：`spent`、`charging`、`progress`、`last_event`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw`

- **位置**：`scripts/systems/altar.gd:149`（成员函数，函数体 21 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 154 行 `return`
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：4 个分支判断；调用 `draw_arc`、`Color`、`draw_string`、`Vector2`、`draw_circle`、`draw_line`、`rotated`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/animation_atlas.gd`

**系统归属**：系统层 ｜ **行数**：57 ｜ **函数**：3

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `frames`

- **位置**：`scripts/systems/animation_atlas.gd:4`（静态函数，函数体 20 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`kind`：String
- **返回值**：声明为 `SpriteFrames`；函数体有 1 处 `return`：第 24 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure`（scripts/actors/actor_base.gd:25）、`check_advances`（tests/runtime_freeze.gd:58）、`run`（tests/runtime_freeze.gd:63）
- **关键算法/控制流**：5 个分支判断；调用 `begins_with`、`get`、`has`、`exists`、`Vector2`、`get_width`、`get_height`、`new`、`remove_animation`、`add_animation` 等 15 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/runtime_freeze.gd`

#### `boss_frames`

- **位置**：`scripts/systems/animation_atlas.gd:26`（静态函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `SpriteFrames`；函数体有 1 处 `return`：第 45 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure_identity`（scripts/actors/enemies/chapter_boss.gd:24）
- **关键算法/控制流**：5 个分支判断；调用 `has`、`exists`、`find`、`Vector2`、`get_width`、`get_height`、`new`、`remove_animation`、`add_animation`、`set_animation_speed` 等 13 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `boss_form`

- **位置**：`scripts/systems/animation_atlas.gd:48`（静态函数，函数体 9 行）
- **用途**：两列七行：列=阶段2/3，行=七个章节身份；原图保留透明通道。
- **参数**：`id`：String、`stage`：int
- **返回值**：声明为 `Texture2D`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_form`（scripts/actors/enemies/chapter_boss.gd:204）
- **关键算法/控制流**：2 个分支判断；调用 `find`、`exists`、`has`、`Vector2`、`get_width`、`get_height`、`new`、`Rect2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/arena_view.gd`

**系统归属**：系统层 ｜ **行数**：670 ｜ **函数**：24

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/scene_art.gd`、`scripts/ui/icon_vocabulary.gd`


### 函数清单

#### `sprite`

- **位置**：`scripts/systems/arena_view.gd:5`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`key`：String、`p`：Vector2、`size`：float、`color`：Color
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`draw_home`（scripts/systems/arena_view.gd:639）
- **关键算法/控制流**：2 个分支判断；调用 `has`、`draw_texture_rect`、`Rect2`、`begins_with`、`draw_circle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_scatter`

- **位置**：`scripts/systems/arena_view.gd:39`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`rng`：RandomNumberGenerator、`count`：int、`margin`：float
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 44 行 `return out`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_dress_plain`（scripts/systems/arena_view.gd:66）、`_dress_frost`（scripts/systems/arena_view.gd:77）、`_dress_mire`（scripts/systems/arena_view.gd:87）、`_dress_wind`（scripts/systems/arena_view.gd:96）、`run`（tests/art_ground.gd:140）
- **关键算法/控制流**：1 个分支判断；调用 `grow`、`append`、`Vector2`、`randf_range`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/art_ground.gd`

#### `ensure_dressing`

- **位置**：`scripts/systems/arena_view.gd:47`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 50 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）
- **关键算法/控制流**：2 个分支判断；调用 `clear`、`new`、`_dress_frost`、`_dress_mire`、`_dress_wind`、`_dress_plain`
- **状态变化**：`_dressing_theme`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_dress_plain`

- **位置**：`scripts/systems/arena_view.gd:66`（成员函数，函数体 8 行）
- **用途**：alpha 取值区间：**由 tests/art_ground.gd 强制**为 [0.06, 0.32]。 下界来自实机：C9 之前用 0.03–0.10，截图里完全看不见（§2.2 的判读基线是 「缩到 640 宽仍能识别」，缩一半后 2px 折线只剩 1px，对比度再折半）。 上界来自 §1.6：地面不得与 Telegraph 抢读，再高就开始「喊叫」。
- **参数**：`rng`：RandomNumberGenerator
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`ensure_dressing`（scripts/systems/arena_view.gd:47）
- **关键算法/控制流**：3 个分支判断；调用 `_scatter`、`append`、`randf_range`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_dress_frost`

- **位置**：`scripts/systems/arena_view.gd:77`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`rng`：RandomNumberGenerator
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`ensure_dressing`（scripts/systems/arena_view.gd:47）
- **关键算法/控制流**：3 个分支判断；调用 `_scatter`、`append`、`randf_range`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_dress_mire`

- **位置**：`scripts/systems/arena_view.gd:87`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`rng`：RandomNumberGenerator
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`ensure_dressing`（scripts/systems/arena_view.gd:47）
- **关键算法/控制流**：2 个分支判断；调用 `_scatter`、`append`、`randf_range`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_dress_wind`

- **位置**：`scripts/systems/arena_view.gd:96`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`rng`：RandomNumberGenerator
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`ensure_dressing`（scripts/systems/arena_view.gd:47）
- **关键算法/控制流**：2 个分支判断；调用 `_scatter`、`append`、`randf_range`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_dressing`

- **位置**：`scripts/systems/arena_view.gd:105`（成员函数，函数体 82 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`run`（tests/art_ground.gd:140）
- **关键算法/控制流**：3 个分支判断；调用 `rotated`、`orthogonal`、`draw_polyline`、`PackedVector2Array`、`Color`、`append`、`draw_colored_polygon`、`Vector2`、`minf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/art_ground.gd`

#### `_pts`

- **位置**：`scripts/systems/arena_view.gd:224`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`raw`：Array、`o`：Vector2
- **返回值**：声明为 `PackedVector2Array`；函数体有 1 处 `return`：第 228 行 `return out`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_poly`（scripts/systems/arena_view.gd:233）、`_path`（scripts/systems/arena_view.gd:237）
- **关键算法/控制流**：1 个分支判断；调用 `PackedVector2Array`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_poly`

- **位置**：`scripts/systems/arena_view.gd:233`（成员函数，函数体 1 行）
- **用途**：所有多边形必须**凸**：`draw_colored_polygon` 按扇形三角化，凹多边形会画错。 因此断口、旗面这一类形状都拆成若干凸块，而不是画一个凹的整体。
- **参数**：`raw`：Array、`o`：Vector2、`c`：String、`a`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_contact_shadow`（scripts/systems/arena_view.gd:254）、`_landmark_bell_footing`（scripts/systems/arena_view.gd:261）、`_landmark_ice_pillar`（scripts/systems/arena_view.gd:284）、`_landmark_pier`（scripts/systems/arena_view.gd:308）、`_landmark_mast`（scripts/systems/arena_view.gd:331）
- **关键算法/控制流**：0 个分支判断；调用 `append`、`_pts`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_path`

- **位置**：`scripts/systems/arena_view.gd:237`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`raw`：Array、`o`：Vector2、`c`：String、`a`：float、`w`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_landmark_bell_footing`（scripts/systems/arena_view.gd:261）、`_landmark_ice_pillar`（scripts/systems/arena_view.gd:284）、`_landmark_pier`（scripts/systems/arena_view.gd:308）、`_landmark_mast`（scripts/systems/arena_view.gd:331）
- **关键算法/控制流**：0 个分支判断；调用 `append`、`_pts`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `ensure_landmarks`

- **位置**：`scripts/systems/arena_view.gd:241`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 244 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）
- **关键算法/控制流**：2 个分支判断；调用 `clear`、`_landmark_ice_pillar`、`_landmark_pier`、`_landmark_mast`、`_landmark_bell_footing`
- **状态变化**：`_landmark_theme`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_contact_shadow`

- **位置**：`scripts/systems/arena_view.gd:254`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`b`：Vector2、`half`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_landmark_bell_footing`（scripts/systems/arena_view.gd:261）、`_landmark_ice_pillar`（scripts/systems/arena_view.gd:284）
- **关键算法/控制流**：0 个分支判断；调用 `_poly`、`Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_landmark_bell_footing`

- **位置**：`scripts/systems/arena_view.gd:261`（成员函数，函数体 20 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`ensure_landmarks`（scripts/systems/arena_view.gd:241）
- **关键算法/控制流**：0 个分支判断；调用 `Vector2`、`_contact_shadow`、`_poly`、`_path`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_landmark_ice_pillar`

- **位置**：`scripts/systems/arena_view.gd:284`（成员函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`ensure_landmarks`（scripts/systems/arena_view.gd:241）
- **关键算法/控制流**：0 个分支判断；调用 `Vector2`、`_contact_shadow`、`_poly`、`_path`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_landmark_pier`

- **位置**：`scripts/systems/arena_view.gd:308`（成员函数，函数体 20 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`ensure_landmarks`（scripts/systems/arena_view.gd:241）
- **关键算法/控制流**：1 个分支判断；调用 `Vector2`、`_poly`、`_path`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_landmark_mast`

- **位置**：`scripts/systems/arena_view.gd:331`（成员函数，函数体 18 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`ensure_landmarks`（scripts/systems/arena_view.gd:241）
- **关键算法/控制流**：0 个分支判断；调用 `Vector2`、`_poly`、`_path`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_landmarks`

- **位置**：`scripts/systems/arena_view.gd:359`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`run`（tests/art_ground.gd:140）
- **关键算法/控制流**：3 个分支判断；调用 `Color`、`draw_colored_polygon`、`draw_polyline`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/art_ground.gd`

#### `_draw`

- **位置**：`scripts/systems/arena_view.gd:370`（成员函数，函数体 150 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 375 行 `return`
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：44 个分支判断；调用 `is_instance_valid`、`draw_rect`、`Rect2`、`Color`、`draw_home`、`current`、`region`、`get`、`Vector2`、`mini` 等 41 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_ward_links`

- **位置**：`scripts/systems/arena_view.gd:525`（成员函数，函数体 11 行）
- **用途**：祭司护佑链：一条从祭司指向被护佑者的发光细线 + 被护佑者身上的护佑弧。 画在地面之上、敌人之下，避免盖住任何预警（预警永远是最上层的信息）。 减少粒子时只画线不画光点，保持"能看懂"但不闪。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 527 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）
- **关键算法/控制流**：3 个分支判断；调用 `is_instance_valid`、`enabled`、`link_positions`、`draw_line`、`Color`、`draw_circle`、`lerp`、`draw_arc`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_terrain`

- **位置**：`scripts/systems/arena_view.gd:549`（成员函数，函数体 40 行）
- **用途**：地图主题的地面与预警：冰面反光、灰潮圈（先预警后生效）、风道箭头。 场地实体（v0.6.0）：障碍物、踩踏地块、风险收益点。  语汇纪律（§1.6，与 draw_dressing 同一条，但结论相反）： 陈设**不得**用危险圈语汇，因为它是静态装饰；场地实体**必须**用可读的预警语汇， 因为它是玩法信息。所以这里刻意分两套画法： · 障碍物 → **不规则多边形**（碎石堆 / 冰柱 / 栈桥桩）。它是"可绕行的实体"， 画成圆会被读成"危险圈"或"落点"，那正是 §1.6 点名的误读。 · 踩踏地块 → warn 用**扩张的闭合环 + 倒计时**（这是真实的落点预警，与 mire 同语汇）， active 用半透明填充圆，cooldown 完全不画。 · 风险收益点 → **菱形**（旋转 45° 的方块）+ 呼吸，与圆形的危险语汇区分开。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 552 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）
- **关键算法/控制流**：10 个分支判断；调用 `_draw_rubble`、`clampf`、`draw_circle`、`Color`、`draw_arc`、`draw_string`、`Vector2`、`maxf`、`bool`、`sin` 等 14 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw_rubble`

- **位置**：`scripts/systems/arena_view.gd:593`（成员函数，函数体 14 行）
- **用途**：障碍物的画法：不规则多边形（碎石 / 冰棱 / 桥桩的共用形状语言）。 用**确定性**的顶点偏移（由位置派生），因此每帧一致、不会闪烁。
- **参数**：`p`：Vector2、`radius`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`draw_terrain`（scripts/systems/arena_view.gd:549）
- **关键算法/控制流**：2 个分支判断；调用 `PackedVector2Array`、`sin`、`append`、`rotated`、`draw_colored_polygon`、`Color`、`size`、`draw_polyline`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_map_theme`

- **位置**：`scripts/systems/arena_view.gd:609`（成员函数，函数体 28 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 612 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`run`（tests/art_ground.gd:140）
- **关键算法/控制流**：7 个分支判断；调用 `active`、`draw_line`、`Vector2`、`Color`、`draw_rect`、`draw_circle`、`draw_arc`、`draw_string`、`orthogonal`、`draw_colored_polygon` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/art_ground.gd`

#### `draw_home`

- **位置**：`scripts/systems/arena_view.gd:639`（成员函数，函数体 31 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）
- **关键算法/控制流**：7 个分支判断；调用 `has`、`draw_texture_rect`、`Rect2`、`Color`、`draw_rect`、`draw_colored_polygon`、`PackedVector2Array`、`Vector2`、`draw_circle`、`fmod` 等 13 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/audio_cues.gd`

**系统归属**：系统层 ｜ **行数**：12 ｜ **函数**：2

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `reset`

- **位置**：`scripts/systems/audio_cues.gd:4`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`exit_session`（scripts/systems/debug_director.gd:72）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/metrics.gd`

#### `tick`

- **位置**：`scripts/systems/audio_cues.gd:5`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：4 个分支判断；调用 `has`、`get`、`tutorial_hint`、`play_sfx`
- **状态变化**：`last`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/systems/audio_system.gd`

**系统归属**：系统层 ｜ **行数**：266 ｜ **函数**：18

**继承**：`Node` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/audio.json`

**依赖的脚本**：`scripts/systems/music_director.gd`、`scripts/systems/player_storage.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/systems/audio_system.gd:39`（成员函数，函数体 42 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：12 个分支判断；调用 `get_bus_index`、`add_bus`、`set_bus_name`、`parse_string`、`get_file_as_string`、`get`、`set_difficulty`、`size`、`new`、`add_child` 等 16 个
- **状态变化**：`initialized`、`banks`、`playlists`、`pressure_layer`、`muted`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `apply_bus`

- **位置**：`scripts/systems/audio_system.gd:83`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`bus`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/systems/audio_system.gd:39）、`set_volume`（scripts/systems/audio_system.gd:88）、`set_muted`（scripts/systems/audio_system.gd:93）
- **关键算法/控制流**：0 个分支判断；调用 `get_bus_index`、`set_bus_volume_db`、`linear_to_db`、`maxf`、`set_bus_mute`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `set_volume`

- **位置**：`scripts/systems/audio_system.gd:88`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：float、`bus`：String、`save`：bool（默认 `true`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/smoke.gd:15）
- **关键算法/控制流**：1 个分支判断；调用 `clampf`、`apply_bus`、`save_settings`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/smoke.gd`

#### `set_muted`

- **位置**：`scripts/systems/audio_system.gd:93`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：bool
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`toggle_mute`（scripts/main.gd:738）
- **关键算法/控制流**：0 个分支判断；调用 `apply_bus`、`save_settings`
- **状态变化**：`muted`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `save_settings`

- **位置**：`scripts/systems/audio_system.gd:98`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`set_volume`（scripts/systems/audio_system.gd:88）、`set_muted`（scripts/systems/audio_system.gd:93）
- **关键算法/控制流**：1 个分支判断；调用 `new`、`set_value`、`save`、`path`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `play_sfx`

- **位置**：`scripts/systems/audio_system.gd:104`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`key`：String、`gain_db`：float（默认 `0.0`）、`cooldown`：float（默认 `0.06`）、`pitch`：float（默认 `1.0`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`enter_stage`（scripts/actors/enemies/boss.gd:39）、`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/brute.gd:2）、`tick`（scripts/actors/enemies/caster.gd:2） 等 60 处
- **关键算法/控制流**：5 个分支判断；调用 `has`、`get_ticks_msec`、`get`、`play`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/smoke.gd`

#### `play_music`

- **位置**：`scripts/systems/audio_system.gd:122`（成员函数，函数体 6 行）
- **用途**：current_track保存情境，current_asset保存具体曲目，避免每帧重置播放列表。
- **参数**：`key`：String、`source`：String（默认 `"legacy_transition"`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enter_stage`（scripts/actors/enemies/boss.gd:39）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`show_menu`（scripts/main.gd:485）、`begin_chapter`（scripts/main.gd:835）、`chronicle_failed`（scripts/main.gd:1211） 等 21 处
- **关键算法/控制流**：3 个分支判断；调用 `transition`、`get`、`has`、`fallback`、`start_playlist_asset`
- **状态变化**：`current_track`、`rotation_left`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/features_v010.gd`、`tests/features_v012.gd`、`tests/features_v09.gd`、`tests/music_live_v010.gd`

#### `set_music_state`

- **位置**：`scripts/systems/audio_system.gd:129`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`state`：String、`source`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 135 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`update_context`（scripts/systems/audio_system.gd:141）、`run`（tests/features_v012.gd:14）
- **关键算法/控制流**：7 个分支判断；调用 `transition`、`kill`、`stop`、`has`、`fallback`、`start_playlist_asset`、`ensure_music`
- **状态变化**：`fade`、`current_track`、`rotation_left`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v012.gd`

#### `update_context`

- **位置**：`scripts/systems/audio_system.gd:141`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`source`：String（默认 `"world_state"`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`_simulate`（scripts/main.gd:1746）
- **关键算法/控制流**：1 个分支判断；调用 `select`、`set_music_state`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `diagnostics`

- **位置**：`scripts/systems/audio_system.gd:144`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 146 行 `return {"state":director.state,"track":current_asset,"context":current_track,"position":active.get_playback_position() i`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`snapshot`（scripts/systems/runtime_diagnostics.gd:48）、`run`（tests/stability_v012.gd:30）
- **关键算法/控制流**：0 个分支判断；调用 `is_empty`、`get_playback_position`、`is_running`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/stability_v012.gd`

#### `force_recovery`

- **位置**：`scripts/systems/audio_system.gd:147`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_process`（scripts/systems/audio_system.gd:176）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/features_v012.gd:14）
- **关键算法/控制流**：2 个分支判断；调用 `stop`、`ensure_music`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/features_v012.gd`

#### `start_playlist_asset`

- **位置**：`scripts/systems/audio_system.gd:151`（成员函数，函数体 24 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`key`：String、`advance`：bool
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 162 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`play_music`（scripts/systems/audio_system.gd:122）、`set_music_state`（scripts/systems/audio_system.gd:129）、`_process`（scripts/systems/audio_system.gd:176）
- **关键算法/控制流**：6 个分支判断；调用 `get`、`filter`、`has`、`is_empty`、`fallback`、`size`、`ensure_music`、`kill`、`maxf`、`stop` 等 16 个
- **状态变化**：`current_asset`、`active_music`、`fade`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_process`

- **位置**：`scripts/systems/audio_system.gd:176`（成员函数，函数体 33 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 180 行 `return`
- **调用时机**：每个渲染帧由引擎调用（delta 为秒）
- **静态调用方**：`run`（tests/features_v012.gd:14）、`run`（tests/features_v09.gd:18）、`run`（tests/markers_v012.gd:14）
- **关键算法/控制流**：13 个分支判断；调用 `is_empty`、`ensure_music`、`get_driver_name`、`get_bus_index`、`maxf`、`get_bus_peak_volume_left_db`、`get_bus_peak_volume_right_db`、`fallback`、`force_recovery`、`pressure_gain` 等 15 个
- **状态变化**：`signal_gap`、`silence_streak`、`watchdog_left`、`signal_peak_db`、`max_signal_gap`、`current_asset`、`signal_silent_seconds`、`silent_seconds`、`max_silent_seconds`、`rotation_left`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v012.gd`、`tests/features_v09.gd`、`tests/markers_v012.gd`

#### `footsteps`

- **位置**：`scripts/systems/audio_system.gd:212`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`moving`：bool、`dashing`：bool
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）
- **关键算法/控制流**：1 个分支判断；调用 `play_sfx`
- **状态变化**：`step_timer`、`step_index`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `shutdown`

- **位置**：`scripts/systems/audio_system.gd:219`（成员函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`request_quit`（scripts/main.gd:2495）、`_exit_tree`（scripts/main.gd:2703）、`_exit_tree`（scripts/systems/audio_system.gd:238）、`run`（tests/achievements.gd:20）、`run`（tests/campaign_flow_v08.gd:12） 等 40 处
- **关键算法/控制流**：4 个分支判断；调用 `kill`、`stop`、`clear`
- **状态变化**：`initialized`、`fade`、`current_track`、`current_asset`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/campaign_flow_v08.gd`、`tests/campaign_perf_v08.gd`、`tests/campaign_ttk_v08.gd`

#### `_exit_tree`

- **位置**：`scripts/systems/audio_system.gd:238`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：节点离开场景树时由引擎调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `shutdown`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `set_difficulty`

- **位置**：`scripts/systems/audio_system.gd:241`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`difficulty`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`start_run`（scripts/main.gd:774）、`setup`（scripts/systems/audio_system.gd:39）、`build_difficulty_rows`（scripts/ui/debug_sidebar.gd:309）、`run`（tests/debug.gd:29） 等 6 处
- **关键算法/控制流**：2 个分支判断；调用 `has`、`stop`、`clear`
- **状态变化**：`current_bank`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/debug.gd`、`tests/expansion.gd`

#### `ensure_music`

- **位置**：`scripts/systems/audio_system.gd:251`（成员函数，函数体 15 行）
- **用途**：只恢复当前目标声道；不把音乐静音设置当故障，不每帧重新开曲。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`set_music_state`（scripts/systems/audio_system.gd:129）、`force_recovery`（scripts/systems/audio_system.gd:147）、`start_playlist_asset`（scripts/systems/audio_system.gd:151）、`_process`（scripts/systems/audio_system.gd:176）、`run`（tests/features_v010.gd:13） 等 6 处
- **关键算法/控制流**：8 个分支判断；调用 `is_empty`、`has`、`fallback`、`kill`、`stop`、`play`
- **状态变化**：`current_asset`、`current_track`、`fade`、`recovery_count`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/features_v010.gd`、`tests/music_live_v010.gd`

---

## `scripts/systems/backpack_system.gd`

**系统归属**：系统层 ｜ **行数**：49 ｜ **函数**：4

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `entries`

- **位置**：`scripts/systems/backpack_system.gd:4`（静态函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `Array[Dictionary]`；函数体有 1 处 `return`：第 11 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_codex`（scripts/main.gd:657）、`buy_item`（scripts/main.gd:2600）、`reopen_relic`（scripts/main.gd:2668）、`can_move`（scripts/systems/backpack_system.gd:12）、`award`（scripts/systems/cargo_system.gd:9） 等 14 处
- **关键算法/控制流**：5 个分支判断；调用 `append`、`kind_of`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`、`tests/interwoven.gd`

#### `can_move`

- **位置**：`scripts/systems/backpack_system.gd:12`（静态函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`payload`：Dictionary、`target`：String、`slot`：int、`previous`：String
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 20 行 `return (kind=="relic" and id in world.weapons.relics) or (kind=="active" and id in world.items.slots)`；第 21 行 `return false`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`move`（scripts/systems/backpack_system.gd:22）、`_can_drop_data`（scripts/ui/inventory_slot.gd:15）
- **关键算法/控制流**：6 个分支判断；调用 `can_equip`、`get`、`owns`、`entries`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `move`

- **位置**：`scripts/systems/backpack_system.gd:22`（静态函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`payload`：Dictionary、`target`：String、`slot`：int、`previous`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 39 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_drop_data`（scripts/ui/inventory_slot.gd:17）、`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：6 个分支判断；调用 `can_move`、`equip`、`erase`、`size`、`append`、`rebuild_routes`、`find`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`

#### `name_of`

- **位置**：`scripts/systems/backpack_system.gd:40`（静态函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`payload`：Dictionary
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 49 行 `return id if id!="" else "空位"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`cell`（scripts/ui/equipment_page.gd:66）、`_get_drag_data`（scripts/ui/inventory_slot.gd:10）
- **关键算法/控制流**：4 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/beacon.gd`

**系统归属**：系统层 ｜ **行数**：47 ｜ **函数**：5

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖

**声明的信号**：`destroyed`（第 3 行）


### 函数清单

#### `setup`

- **位置**：`scripts/systems/beacon.gd:13`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`beacon_name`：String、`beacon_hp`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `maxf`、`queue_redraw`
- **状态变化**：`title`、`max_hp`、`hp`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `take_damage`

- **位置**：`scripts/systems/beacon.gd:19`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`amount`：float
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 21 行 `return false`；第 28 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`damage_beacon`（scripts/main.gd:1903）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`hurt_player`（scripts/systems/combat_system.gd:76）、`hurt_ally`（scripts/systems/combat_system.gd:91） 等 22 处
- **关键算法/控制流**：2 个分支判断；调用 `maxf`、`emit`、`queue_redraw`
- **状态变化**：`hp`、`hit_flash`、`damaged`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/capture.gd`

#### `tick`

- **位置**：`scripts/systems/beacon.gd:30`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：0 个分支判断；调用 `maxf`、`queue_redraw`
- **状态变化**：`elapsed`、`hit_flash`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `ratio`

- **位置**：`scripts/systems/beacon.gd:35`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 36 行 `return clampf(hp / max_hp, 0.0, 1.0)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/beacon.gd:38）、`release`（scripts/systems/charged_attack.gd:21）、`draw_charge_meter`（scripts/systems/depth_view.gd:147）、`status_text`（scripts/systems/recovery_budget.gd:81）、`refresh`（scripts/ui/hud_layer.gd:178） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `clampf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`

#### `_draw`

- **位置**：`scripts/systems/beacon.gd:38`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `sin`、`draw_circle`、`Color`、`draw_arc`、`draw_rect`、`Rect2`、`ratio`、`draw_string`、`Vector2`、`roundi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/boss_phase.gd`

**系统归属**：系统层 ｜ **行数**：4 ｜ **函数**：1

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `for_ratio`

- **位置**：`scripts/systems/boss_phase.gd:3`（静态函数，函数体 1 行）
- **用途**：统一血量阶段阈值；具体招式与转阶段反馈由各首领控制器决定。
- **参数**：`ratio`：float
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 4 行 `return 3 if ratio<=.33 else (2 if ratio<=.66 else 1)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`stage_for_ratio`（scripts/actors/enemies/boss.gd:14）
- **关键算法/控制流**：0 个分支判断；调用 `else`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/campaign_balance.gd`

**系统归属**：系统层 ｜ **行数**：31 ｜ **函数**：8

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/encounter_baselines.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/systems/campaign_balance.gd:5`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `power_at`

- **位置**：`scripts/systems/campaign_balance.gd:6`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`position`：int
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 10 行 `return float(row.damage)*float(row.power)*float(row.shots)*float(row.focus)/maxf(.15,float(row.interval))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hp_floor`（scripts/systems/campaign_balance.gd:11）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`is_empty`、`clampi`、`size`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `hp_floor`

- **位置**：`scripts/systems/campaign_balance.gd:11`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`kind`：String、`position`：int、`act_index`：int、`mode_hp`：float、`elite`：bool（默认 `false`）
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 15 行 `return power_at(position)*seconds*act*mode_hp*(1.4 if elite else 1.0)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`clampi`、`power_at`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`

#### `compiled_baselines`

- **位置**：`scripts/systems/campaign_balance.gd:18`（静态函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 20 行 `return compiled`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`load_baselines`（scripts/systems/campaign_balance.gd:22）、`mission_for`（scripts/systems/story_graph.gd:573）
- **关键算法/控制流**：1 个分支判断；调用 `is_empty`、`parse_string`、`get_file_as_string`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `load_baselines`

- **位置**：`scripts/systems/campaign_balance.gd:22`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：0 个分支判断；调用 `compiled_baselines`
- **状态变化**：`baselines`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `act_baseline`

- **位置**：`scripts/systems/campaign_balance.gd:24`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`chapter`：String、`act`：int
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 25 行 `return baselines.get("acts",{}).get(chapter+":"+str(act),{})`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure_finale`（scripts/actors/enemies/chapter_boss.gd:48）、`spawn_enemy`（scripts/main.gd:1967）、`apply_act_environment`（scripts/main.gd:2074）、`enemy_stats`（scripts/systems/campaign_balance.gd:26）、`enemy_modifier`（scripts/systems/campaign_world.gd:119） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`

#### `enemy_stats`

- **位置**：`scripts/systems/campaign_balance.gd:26`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`kind`：String、`world`：Node
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 28 行 `return entry.get("enemies",world.data.enemies).get(kind,{}).duplicate(true)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）
- **关键算法/控制流**：0 个分支判断；调用 `act_baseline`、`get`、`duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `role_hp_multiplier`

- **位置**：`scripts/systems/campaign_balance.gd:29`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`kind`：String、`position`：int
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 31 行 `return float(row.get("base",1))+float(row.get("chapter_growth",0))*position`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/campaign_world.gd`

**系统归属**：系统层 ｜ **行数**：128 ｜ **函数**：15

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/difficulty_rules.json`

**依赖的脚本**：`scripts/systems/path_network.gd`、`scripts/ui/icon_vocabulary.gd`


### 函数清单

#### `setup_data`

- **位置**：`scripts/systems/campaign_world.gd:21`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：`chapters`、`regions`、`bosses`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `chapter`

- **位置**：`scripts/systems/campaign_world.gd:23`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`chapter_cleared`（scripts/main.gd:1235）、`reopen_choice`（scripts/main.gd:1281）、`chapter_facts`（scripts/main.gd:1464）、`_inject_missing_prerequisites`（scripts/systems/debug_director.gd:376） 等 16 处
- **关键算法/控制流**：6 个分支判断；调用 `get`、`clear`、`test`、`append`、`award`、`has_ally`、`spawn_ally`、`bool`、`maxf`、`toast`
- **状态变化**：`entry`、`tolls`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/debug.gd`、`tests/field.gd`

#### `setup_act`

- **位置**：`scripts/systems/campaign_world.gd:33`（成员函数，函数体 26 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_act_environment`（scripts/main.gd:2074）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/completion_v010.gd:14）、`run`（tests/features_v010_shots.gd:14）、`run`（tests/features_v09.gd:18） 等 6 处
- **关键算法/控制流**：11 个分支判断；调用 `clear`、`act_count`、`get`、`Rect2`、`grow`、`has_point`、`append`、`rules_for`、`assign`、`is_empty` 等 16 个
- **状态变化**：`active`、`opened`、`gate_left`、`echo_clock`、`gate`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/completion_v010.gd`、`tests/features_v010_shots.gd`、`tests/features_v09.gd`、`tests/features_v09_shots.gd`

#### `validate_targets`

- **位置**：`scripts/systems/campaign_world.gd:60`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`setup_act`（scripts/systems/campaign_world.gd:33）
- **关键算法/控制流**：6 个分支判断；调用 `closest_open`、`cell`、`Vector2`、`is_instance_valid`、`append`、`nodes`、`get_id_path`、`is_empty`、`clear`、`setup`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/systems/campaign_world.gd:72`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：8 个分支判断；调用 `begin_frame`、`size`、`rules_for`、`get`、`append`、`toast`、`grow`、`has_point`、`any`、`setup` 等 14 个
- **状态变化**：`echo_clock`、`gate_left`、`opened`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `switch_allowed`

- **位置**：`scripts/systems/campaign_world.gd:92`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`swap`（scripts/systems/weapon_system.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `toggle_gate`

- **位置**：`scripts/systems/campaign_world.gd:94`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 102 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/completion_v010.gd:14）
- **关键算法/控制流**：4 个分支判断；调用 `Rect2`、`has`、`erase`、`grow`、`has_point`、`any`、`append`、`setup`
- **状态变化**：`gate`、`opened`、`gate_left`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`

#### `boss_id`

- **位置**：`scripts/systems/campaign_world.gd:105`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 110 行 `return str(others[act_index%others.size()])`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`erase`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`

#### `boss_entry`

- **位置**：`scripts/systems/campaign_world.gd:111`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`spawn_boss`（scripts/main.gd:2297）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `shop_available`

- **位置**：`scripts/systems/campaign_world.gd:112`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 114 行 `return not (world.story.flags.get("lan_truth_hidden",false) and world.director.story_position>=4 and not world.expeditio`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_shop`（scripts/main.gd:2571）
- **关键算法/控制流**：1 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `price_multiplier`

- **位置**：`scripts/systems/campaign_world.gd:115`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`supply_price`（scripts/main.gd:2613）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `purchase`

- **位置**：`scripts/systems/campaign_world.gd:116`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`buy_item`（scripts/main.gd:2600）、`buy_supply`（scripts/main.gd:2617）
- **关键算法/控制流**：1 个分支判断；调用 `mini`、`toast`
- **状态变化**：`tolls`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `enemy_modifier`

- **位置**：`scripts/systems/campaign_world.gd:119`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`enemy`：Node2D、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）
- **关键算法/控制流**：2 个分支判断；调用 `act_baseline`、`get`、`randi_range`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `region_color`

- **位置**：`scripts/systems/campaign_world.gd:125`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Color`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `rules_for`

- **位置**：`scripts/systems/campaign_world.gd:127`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`difficulty`：String
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 128 行 `return difficulty_rules.get("rules",{}).get(difficulty,{})`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure_identity`（scripts/actors/enemies/chapter_boss.gd:24）、`setup_act`（scripts/systems/campaign_world.gd:33）、`tick`（scripts/systems/campaign_world.gd:72）、`tick`（scripts/systems/encounter_system.gd:8）、`tick`（scripts/systems/expedition_system.gd:39） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/cargo_system.gd`

**系统归属**：系统层 ｜ **行数**：34 ｜ **函数**：6

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/backpack_system.gd`


### 函数清单

#### `reset`

- **位置**：`scripts/systems/cargo_system.gd:6`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`exit_session`（scripts/systems/debug_director.gd:72）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/metrics.gd`

#### `kind_of`

- **位置**：`scripts/systems/cargo_system.gd:7`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 8 行 `return "material" if id=="灰烬碎片" else ("key" if id=="灯库钥匙" else "story")`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`entries`（scripts/systems/backpack_system.gd:4）
- **关键算法/控制流**：0 个分支判断；调用 `else`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `award`

- **位置**：`scripts/systems/cargo_system.gd:9`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`id`：String、`amount`：int（默认 `1`）
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 14 行 `return false`；第 18 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_enemy_died`（scripts/main.gd:2344）、`chapter`（scripts/systems/campaign_world.gd:23）、`resolve`（scripts/systems/expedition_system.gd:101）、`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：4 个分支判断；调用 `entries`、`size`、`toast`、`append`、`mini`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`

#### `consume`

- **位置**：`scripts/systems/cargo_system.gd:19`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`id`：String、`amount`：int
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 23 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`craft`（scripts/systems/cargo_system.gd:24）、`unlock_cache`（scripts/systems/cargo_system.gd:30）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`erase`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `craft`

- **位置**：`scripts/systems/cargo_system.gd:24`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`previous`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 29 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：1 个分支判断；调用 `can_equip`、`consume`、`stock`、`play_sfx`、`achieve`、`toast`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`

#### `unlock_cache`

- **位置**：`scripts/systems/cargo_system.gd:30`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 34 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`resolve`（scripts/systems/expedition_system.gd:101）
- **关键算法/控制流**：1 个分支判断；调用 `consume`、`stock`、`achieve`、`toast`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/character_kit.gd`

**系统归属**：系统层 ｜ **行数**：132 ｜ **函数**：14

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/systems/character_kit.gd:24`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`profile`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `duplicate`、`get`、`maxf`、`clear`
- **状态变化**：`params`、`kit`、`resource_name`、`resource_max`、`value`、`idle_time`、`since_gain`、`hits_since_mark`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `reset`

- **位置**：`scripts/systems/character_kit.gd:35`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`exit_session`（scripts/systems/debug_director.gd:72）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 `clear`
- **状态变化**：`value`、`idle_time`、`since_gain`、`hits_since_mark`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/metrics.gd`

#### `ratio`

- **位置**：`scripts/systems/character_kit.gd:42`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 43 行 `return clampf(value / resource_max, 0.0, 1.0)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/beacon.gd:38）、`release`（scripts/systems/charged_attack.gd:21）、`draw_charge_meter`（scripts/systems/depth_view.gd:147）、`status_text`（scripts/systems/recovery_budget.gd:81）、`refresh`（scripts/ui/hud_layer.gd:178） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `clampf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`

#### `text`

- **位置**：`scripts/systems/character_kit.gd:49`（成员函数，函数体 3 行）
- **用途**：HUD 资源行：只有数值与上限。 本幕的增益说明由 act_note_text() 单独给出，**不进这一行**—— 合在一起会把资源行撑出屏幕（2026-09-29 实机截图：金色文字越过右栏边界）。 说明的落点是状态页（C 键）的「场地与章节」，HUD 只留数值。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 51 行 `return ""`；第 52 行 `return "%s %d/%d" % [resource_name, roundi(value), roundi(resource_max)]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enter_stage`（scripts/actors/enemies/boss.gd:39）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`tutorial_hint`（scripts/main.gd:1011） 等 37 处
- **关键算法/控制流**：1 个分支判断；调用 `roundi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/completion_v010.gd`

#### `act_note_text`

- **位置**：`scripts/systems/character_kit.gd:55`（成员函数，函数体 1 行）
- **用途**：HUD 幕说明行用：本幕的角色资源增益（数据里 act.kit.note），没有则为空串。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 56 行 `return act_note`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`kit_act_note`（scripts/main.gd:1450）、`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `on_hit`

- **位置**：`scripts/systems/character_kit.gd:59`（成员函数，函数体 11 行）
- **用途**：造成伤害时调用（由 CombatSystem 转发）。远/近距离判定用命中距离。
- **参数**：`world`：Node、`enemy`：Node2D、`distance`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hurt_enemy`（scripts/systems/combat_system.gd:39）
- **关键算法/控制流**：4 个分支判断；调用 `_gain`、`get`、`is_instance_valid`、`get_instance_id`、`text`、`Vector2`、`Color`
- **状态变化**：`hits_since_mark`、`last_event`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `on_kill`

- **位置**：`scripts/systems/character_kit.gd:72`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_enemy_died`（scripts/main.gd:2344）
- **关键算法/控制流**：2 个分支判断；调用 `_gain`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `set_act_modifier`

- **位置**：`scripts/systems/character_kit.gd:80`（成员函数，函数体 2 行）
- **用途**：幕的"角色能力协同"：某些幕专门让某个循环转得更快（例如余温积攒 +50%）， 让同一角色在不同幕里的打法循环不一样，而不是全程同一条曲线。
- **参数**：`modifier`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_act_environment`（scripts/main.gd:2074）
- **关键算法/控制流**：0 个分支判断；调用 `maxf`、`get`
- **状态变化**：`act_gain_multiplier`、`act_note`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_gain`

- **位置**：`scripts/systems/character_kit.gd:84`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`amount`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`on_hit`（scripts/systems/character_kit.gd:59）、`on_kill`（scripts/systems/character_kit.gd:72）、`tick`（scripts/systems/character_kit.gd:88）、`near_controlled`（scripts/systems/character_kit.gd:130）
- **关键算法/控制流**：0 个分支判断；调用 `minf`
- **状态变化**：`value`、`since_gain`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/systems/character_kit.gd:88`（成员函数，函数体 22 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：8 个分支判断；调用 `get`、`maxf`、`is_instance_valid`、`length`、`_gain`、`append`、`erase`
- **状态变化**：`since_gain`、`value`、`idle_time`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `damage_multiplier`

- **位置**：`scripts/systems/character_kit.gd:113`（成员函数，函数体 5 行）
- **用途**：标记判定：砚对被标印的目标造成额外伤害（在 CombatSystem 里查询）。
- **参数**：`enemy`：Node2D
- **返回值**：声明为 `float`；函数体有 3 处 `return`：第 115 行 `return 1.0`；第 117 行 `return float(params.get("mark_bonus", 1.15))`；第 118 行 `return 1.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hurt_enemy`（scripts/systems/combat_system.gd:39）
- **关键算法/控制流**：2 个分支判断；调用 `is_instance_valid`、`has`、`get_instance_id`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `spend_all`

- **位置**：`scripts/systems/character_kit.gd:121`（成员函数，函数体 3 行）
- **用途**：消耗全部资源，返回消耗量（技能用）。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 124 行 `return spent`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`use_skill`（scripts/main.gd:1704）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`value`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `mark_count`

- **位置**：`scripts/systems/character_kit.gd:126`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 127 行 `return marks.size()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 `size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `near_controlled`

- **位置**：`scripts/systems/character_kit.gd:130`（成员函数，函数体 2 行）
- **用途**：朔：贴住被迟缓的敌人也能积攒（由主控制器在附近有迟缓敌人时调用）。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`kit_near_controlled`（scripts/main.gd:1887）
- **关键算法/控制流**：1 个分支判断；调用 `_gain`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/charged_attack.gd`

**系统归属**：系统层 ｜ **行数**：57 ｜ **函数**：5

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/charged_attacks.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `cancel`

- **位置**：`scripts/systems/charged_attack.gd:9`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`tick`（scripts/systems/charged_attack.gd:14）、`release`（scripts/systems/charged_attack.gd:21）、`execute`（scripts/systems/developer_tools.gd:24）、`swap`（scripts/systems/weapon_system.gd:58） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/acts.gd`、`tests/dialogue_ui.gd`、`tests/difficulty.gd`、`tests/overlay.gd`

#### `begin`

- **位置**：`scripts/systems/charged_attack.gd:10`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 13 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`handle_charge_input`（scripts/main.gd:2713）、`jump_chapter`（scripts/systems/debug_director.gd:89）、`_replay`（scripts/systems/debug_director.gd:358）、`draw_ground`（scripts/systems/depth_view.gd:19） 等 13 处
- **关键算法/控制流**：1 个分支判断；调用 `current`
- **状态变化**：`holding`、`elapsed`、`weapon_id`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/features_v010.gd`、`tests/features_v012.gd`、`tests/overlay.gd`

#### `tick`

- **位置**：`scripts/systems/charged_attack.gd:14`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：2 个分支判断；调用 `maxf`、`current`、`cancel`、`minf`
- **状态变化**：`recovery`、`elapsed`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `ratio`

- **位置**：`scripts/systems/charged_attack.gd:19`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 20 行 `return clampf(elapsed/float(configs.get(weapon_id,{"duration":1}).duration),0,1) if holding else 0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/beacon.gd:38）、`release`（scripts/systems/charged_attack.gd:21）、`draw_charge_meter`（scripts/systems/depth_view.gd:147）、`status_text`（scripts/systems/recovery_budget.gd:81）、`refresh`（scripts/ui/hud_layer.gd:178） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `clampf`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`

#### `release`

- **位置**：`scripts/systems/charged_attack.gd:21`（成员函数，函数体 36 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 57 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_charge_input`（scripts/main.gd:2713）、`run`（tests/features_v010.gd:13）、`run`（tests/weapon_input_v010.gd:20）
- **关键算法/控制流**：11 个分支判断；调用 `current`、`cancel`、`ratio`、`aim_position`、`normalized`、`Color`、`ring`、`play_sfx`、`duplicate`、`distance_to` 等 19 个
- **状态变化**：`recovery`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`、`tests/weapon_input_v010.gd`

---

## `scripts/systems/combat_system.gd`

**系统归属**：系统层 ｜ **行数**：254 ｜ **函数**：13

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/actors/enemies/chapter_boss.gd`、`scripts/systems/runtime_budget.gd`


### 函数清单

#### `fire`

- **位置**：`scripts/systems/combat_system.gd:7`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 10 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`_simulate`（scripts/main.gd:1746）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：7 个分支判断；调用 `distance_squared_to`、`normalized`、`aim_position`、`randf`、`shot_style`、`add_projectile`、`rotated`、`play_sfx`、`burst`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/interwoven.gd`

#### `add_projectile`

- **位置**：`scripts/systems/combat_system.gd:28`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`p`：Vector2、`v`：Vector2、`damage`：float、`friendly`：bool、`pierce`：int（默认 `0`）、`frost`：bool（默认 `false`）、`style`：Dictionary（默认 `{}`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`fire`（scripts/actors/ally.gd:62）、`release`（scripts/systems/charged_attack.gd:21）、`fire`（scripts/systems/combat_system.gd:7）、`enemy_shot`（scripts/systems/combat_system.gd:35）、`tick`（scripts/systems/combat_system.gd:116） 等 17 处
- **关键算法/控制流**：1 个分支判断；调用 `size`、`get`、`append`、`bool`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/expansion.gd`、`tests/interwoven.gd`、`tests/interwoven_soak.gd`

#### `enemy_shot`

- **位置**：`scripts/systems/combat_system.gd:35`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_world`：Node、`p`：Vector2、`direction`：Vector2、`speed`：float、`damage`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`fire_volley`（scripts/actors/enemies/archer.gd:3）、`tick`（scripts/actors/enemies/boss.gd:57）、`fire_volley`（scripts/actors/enemies/caster.gd:31）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`execute`（scripts/actors/enemies/chapter_boss.gd:159） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `play_sfx`、`add_projectile`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/smoke.gd`

#### `hurt_enemy`

- **位置**：`scripts/systems/combat_system.gd:39`（成员函数，函数体 35 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`enemy`：Node2D、`amount`：float、`critical`：bool（默认 `false`）、`element`：String（默认 `""`）
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 66 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`release`（scripts/systems/charged_attack.gd:21）、`explode`（scripts/systems/combat_system.gd:97）、`tick`（scripts/systems/combat_system.gd:116）、`use`（scripts/systems/item_system.gd:109）、`_apply_spin`（scripts/systems/item_system.gd:218） 等 10 处
- **关键算法/控制流**：11 个分支判断；调用 `hit`、`incoming_multiplier`、`damage_multiplier`、`is_instance_valid`、`resonance_damage_multiplier`、`distance_to`、`enabled`、`split`、`take_damage`、`text` 等 17 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/field.gd`、`tests/v040.gd`

#### `hurt_player`

- **位置**：`scripts/systems/combat_system.gd:76`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`amount`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`contact`（scripts/actors/enemies/enemy_base.gd:114）、`explode`（scripts/systems/combat_system.gd:97）、`tick`（scripts/systems/combat_system.gd:116）、`enemy_beam`（scripts/systems/combat_system.gd:185） 等 9 处
- **关键算法/控制流**：3 个分支判断；调用 `is_instance_valid`、`damage_taken_multiplier`、`take_damage`、`play_sfx`、`ring`、`Color`、`text`、`burst`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/expansion.gd`、`tests/smoke.gd`、`tests/v040.gd`

#### `hurt_ally`

- **位置**：`scripts/systems/combat_system.gd:91`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`amount`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`explode`（scripts/systems/combat_system.gd:97）、`enemy_beam`（scripts/systems/combat_system.gd:185）
- **关键算法/控制流**：2 个分支判断；调用 `has_ally`、`take_damage`、`play_sfx`、`text`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `explode`

- **位置**：`scripts/systems/combat_system.gd:97`（成员函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`p`：Vector2、`radius`：float、`amount`：float、`friendly`：bool
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/bomber.gd:3）、`next_attack_kind`（scripts/actors/enemies/boss.gd:25）、`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/brute.gd:2）、`execute`（scripts/actors/enemies/chapter_boss.gd:159） 等 17 处
- **关键算法/控制流**：10 个分支判断；调用 `play_sfx`、`ring`、`Color`、`burst`、`is_instance_valid`、`extinguish_in`、`duplicate`、`distance_to`、`hurt_enemy`、`hurt_escort` 等 13 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/expansion.gd`、`tests/field.gd`

#### `tick`

- **位置**：`scripts/systems/combat_system.gd:116`（成员函数，函数体 53 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 169 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：23 个分支判断；调用 `size`、`guide`、`add_projectile`、`rotated`、`burst`、`Color`、`normalized`、`orthogonal`、`cos`、`grow` 等 26 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `swept_circle_time`

- **位置**：`scripts/systems/combat_system.gd:171`（静态函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`start`：Vector2、`end`：Vector2、`center`：Vector2、`radius`：float
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 183 行 `return t if t >= 0 and t <= 1 else -1.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/systems/combat_system.gd:116）、`enemy_beam`（scripts/systems/combat_system.gd:185）、`run`（tests/smoke.gd:15）
- **关键算法/控制流**：3 个分支判断；调用 `length_squared`、`dot`、`sqrt`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/smoke.gd`

#### `enemy_beam`

- **位置**：`scripts/systems/combat_system.gd:185`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`start`：Vector2、`end`：Vector2、`radius`：float、`damage`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/sentinel.gd:4）、`run`（tests/field.gd:99）
- **关键算法/控制流**：3 个分支判断；调用 `play_sfx`、`is_instance_valid`、`extinguish_on_beam`、`swept_circle_time`、`hurt_player`、`has_ally`、`hurt_ally`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/field.gd`

#### `cast_skill`

- **位置**：`scripts/systems/combat_system.gd:196`（成员函数，函数体 32 行）
- **用途**：主动技能：`spent` 是本次消耗的角色资源（岚余温/砚弩势/朔灯愿）。 0 资源也能释放（最小效果），资源越多效果越强——这让“积攒→消耗”的循环有手感差异。
- **参数**：`world`：Node、`spent`：float（默认 `0.0`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`use_skill`（scripts/main.gd:1704）
- **关键算法/控制流**：8 个分支判断；调用 `distance_squared_to`、`normalized`、`minf`、`add_projectile`、`rotated`、`shot_style`、`ring`、`Color`、`distance_to`、`maxf` 等 13 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `shot_style`

- **位置**：`scripts/systems/combat_system.gd:230`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`target`：Node2D（默认 `null`）
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 231 行 `return {"guidance":"enemy" if world.director.difficulty == "story" else "mouse", "target_id":target.get_instance_id() if`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`fire`（scripts/systems/combat_system.gd:7）、`cast_skill`（scripts/systems/combat_system.gd:196）、`fire`（scripts/systems/weapon_system.gd:79）
- **关键算法/控制流**：0 个分支判断；调用 `get_instance_id`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `guide`

- **位置**：`scripts/systems/combat_system.gd:233`（成员函数，函数体 21 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`bullet`：Dictionary、`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/systems/combat_system.gd:116）
- **关键算法/控制流**：10 个分支判断；调用 `aim_position`、`instance_from_id`、`is_instance_valid`、`get_instance_id`、`distance_squared_to`、`wrapf`、`angle`、`rotated`、`clampf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/debug_director.gd`

**系统归属**：系统层 ｜ **行数**：660 ｜ **函数**：46

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/achievement_system.gd`、`scripts/systems/discovery_archive.gd`、`scripts/systems/player_storage.gd`、`scripts/systems/story_archive.gd`、`scripts/systems/story_graph.gd`


### 函数清单

#### `_init`

- **位置**：`scripts/systems/debug_director.gd:33`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`world`、`real_archive`、`real_achievements`、`real_story`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `note`

- **位置**：`scripts/systems/debug_director.gd:39`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`text`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 41 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`spawn_enemy`（scripts/main.gd:1967）、`enter_session`（scripts/systems/debug_director.gd:50）、`exit_session`（scripts/systems/debug_director.gd:72）、`jump_chapter`（scripts/systems/debug_director.gd:89） 等 21 处
- **关键算法/控制流**：2 个分支判断；调用 `append`、`size`、`remove_at`
- **状态变化**：`last_result`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v012.gd`、`tests/stability_v012.gd`

#### `enter_session`

- **位置**：`scripts/systems/debug_director.gd:50`（成员函数，函数体 19 行）
- **用途**：进入调试会话：换成沙盒存档/成就，并清空上一场战斗。重复调用是幂等的。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 53 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`jump_chapter`（scripts/systems/debug_director.gd:89）、`jump_ending`（scripts/systems/debug_director.gd:115）、`jump_legacy`（scripts/systems/debug_director.gd:147）、`run_combat_action`（scripts/systems/debug_director.gd:159）、`execute`（scripts/systems/developer_tools.gd:24） 等 7 处
- **关键算法/控制流**：3 个分支判断；调用 `developer_enabled`、`new`、`path`、`is_connected`、`world`、`load_routes`、`clear`、`note`
- **状态变化**：`real_archive`、`real_achievements`、`real_story`、`real_discovery`、`sandbox_archive`、`sandbox_achievements`、`session_active`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`、`tests/features_v012.gd`、`tests/stability_v012.gd`

#### `exit_session`

- **位置**：`scripts/systems/debug_director.gd:72`（成员函数，函数体 9 行）
- **用途**：退出调试会话：换回真实系统（真实系统的内存状态从未被改动过）。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 74 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`end_session`（scripts/ui/debug_sidebar.gd:385）、`run`（tests/completion_v010.gd:14）、`run`（tests/debug.gd:29）、`run`（tests/features_v010.gd:13）
- **关键算法/控制流**：1 个分支判断；调用 `reset`、`note`
- **状态变化**：`session_active`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`、`tests/debug.gd`、`tests/features_v010.gd`

#### `sandbox_paths`

- **位置**：`scripts/systems/debug_director.gd:83`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 84 行 `return [SANDBOX_ARCHIVE, SANDBOX_ACHIEVEMENTS]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`reset_sandbox`（scripts/systems/debug_director.gd:497）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `jump_chapter`

- **位置**：`scripts/systems/debug_director.gd:89`（成员函数，函数体 23 行）
- **用途**：跳到某个章节：先按路径回放得到合法状态，再走正常章节流程。
- **参数**：`chapter_id`：String
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 93 行 `return last_result`；第 112 行 `return last_result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_route_rows`（scripts/ui/debug_sidebar.gd:268）、`build_chapter_rows`（scripts/ui/debug_sidebar.gd:276）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：3 个分支判断；调用 `_graph`、`has`、`note`、`route_of`、`enter_session`、`_prepare_jump`、`find_path`、`bool`、`get`、`_replay` 等 19 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `jump_ending`

- **位置**：`scripts/systems/debug_director.gd:115`（成员函数，函数体 29 行）
- **用途**：跳到某个结局：回放到该结局的真实条件后走正常结局页。
- **参数**：`ending_id`：String
- **返回值**：声明为 `String`；函数体有 3 处 `return`：第 123 行 `return last_result`；第 129 行 `return last_result`；第 144 行 `return last_result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_ending_rows`（scripts/ui/debug_sidebar.gd:290）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：7 个分支判断；调用 `_graph`、`get`、`note`、`enter_session`、`_prepare_jump`、`find_ending_path`、`bool`、`_replay`、`_character_index`、`resolve_ending` 等 17 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `jump_legacy`

- **位置**：`scripts/systems/debug_director.gd:147`（成员函数，函数体 9 行）
- **用途**：跳到旧模式/无尽：清理后直接换模式重建。
- **参数**：`mode_id`：String、`difficulty`：String、`stage_index`：int、`cycle`：int（默认 `0`）
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 156 行 `return last_result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_legacy_rows`（scripts/ui/debug_sidebar.gd:297）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `enter_session`、`_prepare_jump`、`mode_index`、`start_run`、`maxi`、`begin_stage`、`clampi`、`size`、`note`、`mode_name`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `run_combat_action`

- **位置**：`scripts/systems/debug_director.gd:159`（成员函数，函数体 49 行）
- **用途**：跳到某个关键战斗状态的查看/演练（不改模式，只改场面）。
- **参数**：`action_id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 208 行 `return last_result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`execute`（scripts/systems/developer_tools.gd:24）、`run_action`（scripts/ui/debug_sidebar.gd:363）
- **关键算法/控制流**：8 个分支判断；调用 `combat_action_label`、`enter_session`、`mode_index`、`start_run`、`force_play_state`、`set_mission`、`maxf`、`maxi`、`level_up`、`show_relics` 等 23 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `set_difficulty`

- **位置**：`scripts/systems/debug_director.gd:210`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`difficulty`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 216 行 `return last_result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`start_run`（scripts/main.gd:774）、`setup`（scripts/systems/audio_system.gd:39）、`build_difficulty_rows`（scripts/ui/debug_sidebar.gd:309）、`run`（tests/debug.gd:29） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `note`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`、`tests/expansion.gd`

#### `find_path`

- **位置**：`scripts/systems/debug_director.gd:219`（成员函数，函数体 5 行）
- **用途**：章节图上做符号搜索；返回 {found, path:[{chapter, option}], flags, explored}。
- **参数**：`target`：String
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 223 行 `return {"found": false, "path": [], "explored": 0}`；第 224 行 `return _search(graph, route, target, "")`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`jump_chapter`（scripts/systems/debug_director.gd:89）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：1 个分支判断；调用 `_graph`、`route_of`、`_search`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `find_ending_path`

- **位置**：`scripts/systems/debug_director.gd:227`（成员函数，函数体 2 行）
- **用途**：结局路径：搜索到“结算出该结局”的终止状态。
- **参数**：`route`：String、`ending_id`：String
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 229 行 `return _search(graph, route, "", ending_id)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`jump_ending`（scripts/systems/debug_director.gd:115）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `_graph`、`_search`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `_search`

- **位置**：`scripts/systems/debug_director.gd:231`（成员函数，函数体 34 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`graph`：Story、`route`：String、`target_chapter`：String、`target_ending`：String
- **返回值**：声明为 `Dictionary`；函数体有 5 处 `return`：第 234 行 `return {"found": false, "path": [], "explored": 0}`；第 245 行 `return {"found": true, "path": state.path, "explored": explored, "flags": _active_flags(state.flags)}`；第 251 行 `return {"found": true, "path": state.path, "explored": explored, "flags": _active_flags(state.flags)}`；第 262 行 `return {"found": true, "path": path, "explored": explored, "flags": _active_flags(applied.flags)}` 等 5 处
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`find_path`（scripts/systems/debug_director.gd:219）、`find_ending_path`（scripts/systems/debug_director.gd:227）
- **关键算法/控制流**：9 个分支判断；调用 `current_of_route`、`is_empty`、`pop_front`、`get`、`_open_chapter`、`_active_flags`、`_available_options`、`_resolve_next`、`_symbolic_ending`、`_push_state` 等 13 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_push_state`

- **位置**：`scripts/systems/debug_director.gd:267`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`queue`：Array、`seen`：Dictionary、`chapter_id`：String、`state`：Dictionary、`path`：Array
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 270 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_search`（scripts/systems/debug_director.gd:231）
- **关键算法/控制流**：1 个分支判断；调用 `_state_key`、`has`、`append`、`duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_state_key`

- **位置**：`scripts/systems/debug_director.gd:274`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`chapter_id`：String、`flags`：Dictionary、`options`：Array
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 280 行 `return "%s|%s|%s" % [chapter_id, ",".join(active), ",".join(picked)]`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_push_state`（scripts/systems/debug_director.gd:267）
- **关键算法/控制流**：1 个分支判断；调用 `_active_flags`、`sort`、`append`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_active_flags`

- **位置**：`scripts/systems/debug_director.gd:282`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`flags`：Dictionary
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 287 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_search`（scripts/systems/debug_director.gd:231）、`_state_key`（scripts/systems/debug_director.gd:274）
- **关键算法/控制流**：2 个分支判断；调用 `bool`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_open_chapter`

- **位置**：`scripts/systems/debug_director.gd:290`（成员函数，函数体 8 行）
- **用途**：进入章节时的静态效果：on_clear 中不依赖 facts 的旗标与关系（与可达性分析同口径）。
- **参数**：`entry`：Dictionary、`state`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_search`（scripts/systems/debug_director.gd:231）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`has`、`_condition_ok`、`_apply_symbolic`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_available_options`

- **位置**：`scripts/systems/debug_director.gd:300`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`entry`：Dictionary、`state`：Dictionary
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 305 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_search`（scripts/systems/debug_director.gd:231）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`_condition_ok`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_apply_option`

- **位置**：`scripts/systems/debug_director.gd:307`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`state`：Dictionary、`option`：Dictionary
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 316 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_search`（scripts/systems/debug_director.gd:231）
- **关键算法/控制流**：3 个分支判断；调用 `duplicate`、`get`、`has`、`_condition_ok`、`_apply_symbolic`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_apply_symbolic`

- **位置**：`scripts/systems/debug_director.gd:318`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`effect`：Dictionary、`state`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_open_chapter`（scripts/systems/debug_director.gd:290）、`_apply_option`（scripts/systems/debug_director.gd:307）、`_symbolic_state`（scripts/systems/story_graph.gd:960）、`_clear_branches`（scripts/systems/story_graph.gd:979）
- **关键算法/控制流**：5 个分支判断；调用 `as_list`、`get`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_condition_ok`

- **位置**：`scripts/systems/debug_director.gd:329`（成员函数，函数体 5 行）
- **用途**：facts 条件在静态搜索里按“可能成立”处理，与 StoryGraph.validate() 的口径一致。
- **参数**：`condition`：Dictionary、`state`：Dictionary
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 331 行 `return true`；第 334 行 `return Story.matches(local, state.flags, state.relations, state.options, {})`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_open_chapter`（scripts/systems/debug_director.gd:290）、`_available_options`（scripts/systems/debug_director.gd:300）、`_apply_option`（scripts/systems/debug_director.gd:307）、`_resolve_next`（scripts/systems/debug_director.gd:336）、`_symbolic_ending`（scripts/systems/debug_director.gd:342）
- **关键算法/控制流**：1 个分支判断；调用 `is_empty`、`duplicate`、`erase`、`matches`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_resolve_next`

- **位置**：`scripts/systems/debug_director.gd:336`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`entry`：Dictionary、`state`：Dictionary
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 339 行 `return str(rule.get("to", ""))`；第 340 行 `return ""`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_search`（scripts/systems/debug_director.gd:231）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`_condition_ok`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_symbolic_ending`

- **位置**：`scripts/systems/debug_director.gd:342`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`route`：String、`state`：Dictionary
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 354 行 `return ""`；第 356 行 `return str(candidates[0].get("id", ""))`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_search`（scripts/systems/debug_director.gd:231）、`_advance`（scripts/systems/story_graph.gd:944）
- **关键算法/控制流**：7 个分支判断；调用 `get`、`_condition_ok`、`append`、`is_empty`、`sort_custom`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_replay`

- **位置**：`scripts/systems/debug_director.gd:358`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`graph`：Story、`route`：String、`path`：Array
- **返回值**：声明为 `Story`；函数体有 1 处 `return`：第 367 行 `return replayed`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`jump_chapter`（scripts/systems/debug_director.gd:89）、`jump_ending`（scripts/systems/debug_director.gd:115）
- **关键算法/控制流**：1 个分支判断；调用 `new`、`load_routes`、`start_route`、`get`、`begin`、`finish_chapter`、`choose`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_fresh_route`

- **位置**：`scripts/systems/debug_director.gd:369`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`graph`：Story、`route`：String
- **返回值**：声明为 `Story`；函数体有 1 处 `return`：第 373 行 `return fresh`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`jump_chapter`（scripts/systems/debug_director.gd:89）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`load_routes`、`start_route`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_inject_missing_prerequisites`

- **位置**：`scripts/systems/debug_director.gd:376`（成员函数，函数体 17 行）
- **用途**：回放后仍不满足的章节条件选项：注入前置旗标并登记，避免“跳到了却看不到分支”。
- **参数**：`chapter_id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`jump_chapter`（scripts/systems/debug_director.gd:89）
- **关键算法/控制流**：8 个分支判断；调用 `chapter`、`get`、`test`、`as_list`、`append`、`_probe_echo_variants`、`has`、`apply`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_probe_echo_variants`

- **位置**：`scripts/systems/debug_director.gd:396`（成员函数，函数体 4 行）
- **用途**：变体里引用到的回响旗标也一并提示（不默认注入，除非确实缺条件）。
- **参数**：`entry`：Dictionary、`missing`：Array[String]
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_inject_missing_prerequisites`（scripts/systems/debug_director.gd:376）
- **关键算法/控制流**：3 个分支判断；调用 `get`、`as_list`、`begins_with`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_injected_suffix`

- **位置**：`scripts/systems/debug_director.gd:402`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 404 行 `return ""`；第 405 行 `return " · 注入前置：" + "、".join(injected_flags)`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`jump_chapter`（scripts/systems/debug_director.gd:89）、`jump_ending`（scripts/systems/debug_director.gd:115）
- **关键算法/控制流**：1 个分支判断；调用 `is_empty`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_ending_flags`

- **位置**：`scripts/systems/debug_director.gd:407`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`ending_id`：String
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 417 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`jump_ending`（scripts/systems/debug_director.gd:115）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`as_list`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_character_index`

- **位置**：`scripts/systems/debug_director.gd:419`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`route`：String
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 422 行 `return i`；第 423 行 `return 0`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`jump_chapter`（scripts/systems/debug_director.gd:89）、`jump_ending`（scripts/systems/debug_director.gd:115）
- **关键算法/控制流**：2 个分支判断；调用 `size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_graph`

- **位置**：`scripts/systems/debug_director.gd:425`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Story`；函数体有 1 处 `return`：第 428 行 `return graph`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`jump_chapter`（scripts/systems/debug_director.gd:89）、`jump_ending`（scripts/systems/debug_director.gd:115）、`find_path`（scripts/systems/debug_director.gd:219）、`find_ending_path`（scripts/systems/debug_director.gd:227）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`load_routes`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_prepare_jump`

- **位置**：`scripts/systems/debug_director.gd:431`（成员函数，函数体 4 行）
- **用途**：跳转前的统一清理：退出调试遮罩、终止转场/对话/面板、清空战斗与音频转场。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`jump_chapter`（scripts/systems/debug_director.gd:89）、`jump_ending`（scripts/systems/debug_director.gd:115）、`jump_legacy`（scripts/systems/debug_director.gd:147）
- **关键算法/控制流**：0 个分支判断；调用 `leave_debug_overlay`、`cancel_transient`、`clear_combat`、`play_music`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_release_transient`

- **位置**：`scripts/systems/debug_director.gd:437`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `cancel_transient`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_force_clear_chapter`

- **位置**：`scripts/systems/debug_director.gd:440`（成员函数，函数体 35 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 455 行 `return`；第 463 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`run_combat_action`（scripts/systems/debug_director.gd:159）
- **关键算法/控制流**：10 个分支判断；调用 `get`、`mark_target_down`、`tick`、`choose_rest`、`choose_upgrade`、`act_kind`、`chronicle_tick`、`is_instance_valid`、`on_enemy_died`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_force_fail_chapter`

- **位置**：`scripts/systems/debug_director.gd:477`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 480 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`run_combat_action`（scripts/systems/debug_director.gd:159）
- **关键算法/控制流**：3 个分支判断；调用 `is_instance_valid`、`take_damage`、`is_chronicle`、`on_mission_failed`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `reset_run`

- **位置**：`scripts/systems/debug_director.gd:488`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 495 行 `return last_result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_run`（scripts/main.gd:774）、`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `leave_debug_overlay`、`cancel_transient`、`start_run`、`note`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `reset_sandbox`

- **位置**：`scripts/systems/debug_director.gd:497`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 509 行 `return last_result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：3 个分支判断；调用 `sandbox_paths`、`file_exists`、`remove_absolute`、`globalize_path`、`new`、`path`、`note`
- **状态变化**：`sandbox_archive`、`sandbox_achievements`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `backup_real_progress`

- **位置**：`scripts/systems/debug_director.gd:512`（成员函数，函数体 11 行）
- **用途**：真实进度清空前的可恢复备份；返回备份信息（路径 + 时间戳）。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 523 行 `return {"stamp": stamp, "files": saved}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_real_progress`（scripts/systems/debug_director.gd:557）
- **关键算法/控制流**：3 个分支判断；调用 `get_datetime_string_from_system`、`replace`、`make_dir_recursive_absolute`、`globalize_path`、`file_exists`、`copy_absolute`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `list_backups`

- **位置**：`scripts/systems/debug_director.gd:525`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 2 处 `return`：第 529 行 `return result`；第 538 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_latest_backup`（scripts/systems/debug_director.gd:578）、`real_progress_summary`（scripts/systems/debug_director.gd:605）、`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：3 个分支判断；调用 `open`、`list_dir_begin`、`get_next`、`current_is_dir`、`ends_with`、`append`、`list_dir_end`、`sort`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `_test_guard`

- **位置**：`scripts/systems/debug_director.gd:543`（成员函数，函数体 11 行）
- **用途**：测试进程的额外保护：用 `--script` 跑自动化时，禁止重置默认真实路径。 存在的理由：调试测试如果忘了把真实系统指向临时文件，就会清掉开发者的真实进度； 真实玩家直接运行游戏时不会带 --script，因此这条保护不会影响正常功能。
- **参数**：`path`：String
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 550 行 `return true`；第 553 行 `return false`；第 554 行 `return true`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`clear_real_progress`（scripts/systems/debug_director.gd:557）
- **关键算法/控制流**：4 个分支判断；调用 `get_cmdline_args`、`begins_with`、`path`、`note`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `clear_real_progress`

- **位置**：`scripts/systems/debug_director.gd:557`（成员函数，函数体 18 行）
- **用途**：危险操作：备份后清空真实进度；只能由界面在二次确认后调用。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 560 行 `return last_result`；第 575 行 `return last_result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`confirm_danger`（scripts/ui/debug_sidebar.gd:398）
- **关键算法/控制流**：5 个分支判断；调用 `_test_guard`、`backup_real_progress`、`file_exists`、`remove_absolute`、`globalize_path`、`new`、`load_routes`、`note`、`size`、`join` 等 11 个
- **状态变化**：`real_archive`、`real_achievements`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `restore_latest_backup`

- **位置**：`scripts/systems/debug_director.gd:578`（成员函数，函数体 23 行）
- **用途**：从最近一次备份恢复真实进度。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 582 行 `return last_result`；第 601 行 `return last_result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_backup`（scripts/ui/debug_sidebar.gd:372）
- **关键算法/控制流**：7 个分支判断；调用 `list_backups`、`is_empty`、`note`、`get_file`、`copy_absolute`、`globalize_path`、`append`、`new`、`join`
- **状态变化**：`real_archive`、`real_achievements`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `real_progress_summary`

- **位置**：`scripts/systems/debug_director.gd:605`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 606 行 `return {`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_achievement_rows`（scripts/ui/debug_sidebar.gd:327）、`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`arm_danger`（scripts/ui/debug_sidebar.gd:392）、`refresh_status`（scripts/ui/debug_sidebar.gd:418）
- **关键算法/控制流**：0 个分支判断；调用 `size`、`echo_count`、`totals`、`list_backups`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `sandbox_progress_summary`

- **位置**：`scripts/systems/debug_director.gd:618`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 620 行 `return {"memories": 0, "endings": 0, "echoes": 0, "victories": 0, "best_cycle": 0, "achievements": "0/%d" % world.data.a`；第 621 行 `return {`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_achievement_rows`（scripts/ui/debug_sidebar.gd:327）、`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：1 个分支判断；调用 `size`、`echo_count`、`totals`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `combat_actions`

- **位置**：`scripts/systems/debug_director.gd:634`（静态函数，函数体 20 行）
- **用途**：调试动作清单：界面按这个数据生成按钮，新增动作只需要改这里。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 635 行 `return [`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`combat_action_label`（scripts/systems/debug_director.gd:656）、`build_combat_rows`（scripts/ui/debug_sidebar.gd:320）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `combat_action_label`

- **位置**：`scripts/systems/debug_director.gd:656`（静态函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`action_id`：String
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 659 行 `return str(entry.name)`；第 660 行 `return action_id`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run_combat_action`（scripts/systems/debug_director.gd:159）
- **关键算法/控制流**：2 个分支判断；调用 `combat_actions`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/depth_view.gd`

**系统归属**：系统层 ｜ **行数**：151 ｜ **函数**：8

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/actors/enemies/chapter_boss.gd`、`scripts/systems/scene_art.gd`、`scripts/ui/icon_vocabulary.gd`、`scripts/ui/world_marker_layout.gd`


### 函数清单

#### `_draw`

- **位置**：`scripts/systems/depth_view.gd:11`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：3 个分支判断；调用 `is_instance_valid`、`draw_ground`、`draw_overlay`、`draw_debug_geometry`、`draw_charge_meter`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_ground`

- **位置**：`scripts/systems/depth_view.gd:19`（成员函数，函数体 56 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/depth_view.gd:11）
- **关键算法/控制流**：22 个分支判断；调用 `begin`、`prop`、`draw_rect`、`Color`、`paint`、`Vector2`、`is_instance_valid`、`draw_arc`、`maxi`、`ceil` 等 23 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_overlay`

- **位置**：`scripts/systems/depth_view.gd:77`（成员函数，函数体 37 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/depth_view.gd:11）
- **关键算法/控制流**：19 个分支判断；调用 `is_instance_valid`、`draw_boss_bars`、`get`、`get_instance_id`、`texture`、`draw_texture_rect`、`Rect2`、`Vector2`、`draw_rect`、`draw_string` 等 20 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `field`

- **位置**：`scripts/systems/depth_view.gd:116`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`row`：int、`state`：int、`point`：Vector2、`size`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_ground`（scripts/systems/depth_view.gd:19）
- **关键算法/控制流**：1 个分支判断；调用 `object`、`draw_texture_rect`、`Rect2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_marker`

- **位置**：`scripts/systems/depth_view.gd:121`（成员函数，函数体 1 行）
- **用途**：功能标记：救援为十字、契约为裂隙菱形、物资为箱；颜色只是第二识别通道。
- **参数**：`point`：Vector2、`id`：String、`color`：Color
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_ground`（scripts/systems/depth_view.gd:19）
- **关键算法/控制流**：0 个分支判断；调用 `paint`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_boss_bars`

- **位置**：`scripts/systems/depth_view.gd:123`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`boss`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_overlay`（scripts/systems/depth_view.gd:77）
- **关键算法/控制流**：2 个分支判断；调用 `Vector2`、`draw_rect`、`Rect2`、`Color`、`draw_string`、`else`、`phase_ratio`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_debug_geometry`

- **位置**：`scripts/systems/depth_view.gd:136`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/depth_view.gd:11）
- **关键算法/控制流**：8 个分支判断；调用 `is_instance_valid`、`enabled`、`draw_arc`、`Color`、`draw_line`、`enemy_focus`、`values`、`get`、`PackedVector2Array`、`size` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_charge_meter`

- **位置**：`scripts/systems/depth_view.gd:147`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/depth_view.gd:11）
- **关键算法/控制流**：1 个分支判断；调用 `ratio`、`draw_arc`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/developer_tools.gd`

**系统归属**：系统层 ｜ **行数**：101 ｜ **函数**：6

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/backpack_system.gd`、`scripts/systems/player_storage.gd`


### 函数清单

#### `_init`

- **位置**：`scripts/systems/developer_tools.gd:6`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `enabled`

- **位置**：`scripts/systems/developer_tools.gd:7`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`key`：String
- **返回值**：声明为 `bool`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`_simulate`（scripts/main.gd:1746）、`draw_ward_links`（scripts/systems/arena_view.gd:525）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`draw_debug_geometry`（scripts/systems/depth_view.gd:136） 等 10 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/difficulty.gd`

#### `tick`

- **位置**：`scripts/systems/developer_tools.gd:8`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：9 个分支判断；调用 `enabled`、`maxi`、`clear`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `reset`

- **位置**：`scripts/systems/developer_tools.gd:20`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`exit_session`（scripts/systems/debug_director.gd:72）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：2 个分支判断；调用 `clear`、`is_instance_valid`
- **状态变化**：`speed`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/metrics.gd`

#### `execute`

- **位置**：`scripts/systems/developer_tools.gd:24`（成员函数，函数体 69 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`command`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 93 行 `return "调试沙盒："+command`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`tool_action`（scripts/ui/debug_sidebar.gd:433）、`run`（tests/campaign_v08.gd:16）、`run`（tests/completion_v010.gd:14）、`run`（tests/features_v010.gd:13） 等 8 处
- **关键算法/控制流**：24 个分支判断；调用 `developer_enabled`、`enter_session`、`start_run`、`force_play_state`、`split`、`size`、`bool`、`get`、`clampf`、`clampi` 等 45 个
- **状态变化**：`speed`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/completion_v010.gd`、`tests/features_v010.gd`、`tests/features_v012.gd`

#### `snapshot`

- **位置**：`scripts/systems/developer_tools.gd:94`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 101 行 `return {"FPS":Engine.get_frames_per_second(),"敌人":world.enemies.size(),"弹丸":world.combat.projectiles.size(),"掉落":world.g`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`to_json`（scripts/systems/run_metrics.gd:292）、`save_impl`（scripts/systems/run_save.gd:69）、`finish`（scripts/systems/runtime_diagnostics.gd:37）、`export_report`（scripts/systems/runtime_diagnostics.gd:63）、`build_developer_rows`（scripts/ui/debug_sidebar.gd:436） 等 19 处
- **关键算法/控制流**：3 个分支判断；调用 `file_exists`、`open`、`get_length`、`get_frames_per_second`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/expansion.gd`、`tests/features_v012.gd`、`tests/features_v09.gd`

---

## `scripts/systems/difficulty_curve.gd`

**系统归属**：系统层 ｜ **行数**：253 ｜ **函数**：21

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/difficulty.json`

**依赖的脚本**：`scripts/systems/runtime_budget.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/systems/difficulty_curve.gd:26`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `is_empty`
- **状态变化**：`data`、`loaded`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `load_from`

- **位置**：`scripts/systems/difficulty_curve.gd:31`（成员函数，函数体 11 行）
- **用途**：从磁盘读；测试与主控制器共用这一条路径，避免两处各写一份解析。
- **参数**：`path`：String（默认 `DEFAULT_PATH`）
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 35 行 `return false`；第 40 行 `return false`；第 42 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）
- **关键算法/控制流**：2 个分支判断；调用 `file_exists`、`push_warning`、`setup`、`parse_string`、`get_file_as_string`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `positions`

- **位置**：`scripts/systems/difficulty_curve.gd:46`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 47 行 `return maxi(1, int((data.get("chapter_curve", {}) as Dictionary).get("positions", 7)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`pressure_index`（scripts/main.gd:1174）、`validate`（scripts/systems/difficulty_curve.gd:205）、`route_position`（scripts/systems/stage_director.gd:444）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 `maxi`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `curve_at`

- **位置**：`scripts/systems/difficulty_curve.gd:52`（成员函数，函数体 6 行）
- **用途**：章节在路线中的位置（1 起）→ 曲线数组下标（0 起）。 位置超出 7 时**不回落**，而是取最后一个值：无尽模式跑到第 9 轮时压力只会停在终章水平， 不会因为数组越界静默变回第一章难度（那正是 v0.5.0 那类"后期变简单"的成因）。
- **参数**：`key`：String、`position`：int
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 56 行 `return float(FALLBACK.get(key, 1.0))`；第 58 行 `return float(list[index])`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enemy_hp_multiplier`（scripts/systems/difficulty_curve.gd:79）、`enemy_damage_multiplier`（scripts/systems/difficulty_curve.gd:82）、`budget_multiplier`（scripts/systems/difficulty_curve.gd:85）、`spawn_multiplier`（scripts/systems/difficulty_curve.gd:113）、`extra_elites`（scripts/systems/difficulty_curve.gd:117） 等 8 处
- **关键算法/控制流**：1 个分支判断；调用 `get`、`is_empty`、`clampi`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `act_profile`

- **位置**：`scripts/systems/difficulty_curve.gd:60`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`act_index`：int
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 63 行 `return 1.0`；第 64 行 `return float(shape[clampi(act_index, 0, shape.size() - 1)])`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enemy_hp_multiplier`（scripts/systems/difficulty_curve.gd:79）、`enemy_damage_multiplier`（scripts/systems/difficulty_curve.gd:82）、`budget_multiplier`（scripts/systems/difficulty_curve.gd:85）、`spawn_multiplier`（scripts/systems/difficulty_curve.gd:113）、`swarm_budget`（scripts/systems/spawn_director.gd:197） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `get`、`is_empty`、`clampi`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `mode_value`

- **位置**：`scripts/systems/difficulty_curve.gd:66`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`difficulty`：String、`key`：String
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 70 行 `return float(entry[key])`；第 71 行 `return float(FALLBACK.get(key, 1.0))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`surge_state`（scripts/systems/difficulty_curve.gd:126）、`windup_seconds`（scripts/systems/difficulty_curve.gd:156）、`windup_cap`（scripts/systems/difficulty_curve.gd:162）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `enemy_hp_multiplier`

- **位置**：`scripts/systems/difficulty_curve.gd:79`（成员函数，函数体 1 行）
- **用途**：敌人生命 / 伤害 / 威胁预算 / 出怪间隔 的四条曲线。  profile 与 surge 是"形状层"，只改这一帧的压力，不改玩家对"这一章有多难"的认知； chapter 是"成长层"，它才是玩家感受到的"越走越深"。
- **参数**：`position`：int、`act_index`：int、`difficulty`：String
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 80 行 `return curve_at("hp", position) * act_profile(act_index)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`curve_hp`（scripts/systems/stage_director.gd:468）
- **关键算法/控制流**：0 个分支判断；调用 `curve_at`、`act_profile`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `enemy_damage_multiplier`

- **位置**：`scripts/systems/difficulty_curve.gd:82`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`position`：int、`act_index`：int、`difficulty`：String
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 83 行 `return curve_at("damage", position) * act_profile(act_index)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`curve_damage`（scripts/systems/stage_director.gd:473）
- **关键算法/控制流**：0 个分支判断；调用 `curve_at`、`act_profile`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `budget_multiplier`

- **位置**：`scripts/systems/difficulty_curve.gd:85`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`position`：int、`act_index`：int、`difficulty`：String
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 86 行 `return curve_at("budget", position) * act_profile(act_index)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`threat_budget`（scripts/systems/spawn_director.gd:127）、`pressure_value`（scripts/systems/stage_director.gd:486）
- **关键算法/控制流**：0 个分支判断；调用 `curve_at`、`act_profile`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `swarm_budget_base`

- **位置**：`scripts/systems/difficulty_curve.gd:99`（成员函数，函数体 2 行）
- **用途**：出怪间隔：压力 ∝ 1/间隔，所以 profile 与涌潮越大，间隔越小。 廉价小怪的**独立预算**（v0.6.0）。  与 threat budget 分开的理由是一次实测结论，不是口味：C7/C8 两轮实测显示 后期「加敌人无效」——威胁预算在末幕已饱和（late/nightmare 幕 6 有 101/104 次机会被挡）。 一个池子里昂贵单位会把廉价单位一起挤出去，于是屏幕上既没有清场规模， 也没有可读的压力分层。分开之后两条通道各自可调、互不挤占。  它走**自己的**章节曲线 `chapter_curve.swarm`（0.2→1.6），再乘 act_profile 与 surge。 不复用 budget（1.0→1.4）：那条管的是"威胁单位能花多少"，只涨 40%， 拿它当小怪曲线会让首章就堆满而终章只多四成——与需求方向相反（实测过一次）。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 101 行 `return maxf(0.0, float(cfg.get("base", 9.0)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`swarm_budget`（scripts/systems/spawn_director.gd:197）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `swarm_kinds`

- **位置**：`scripts/systems/difficulty_curve.gd:104`（成员函数，函数体 3 行）
- **用途**：swarm 角色名单。取不到数据时回落到最廉价的两个种类（缺数据也能跑）。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 107 行 `return list if list is Array else ["crawler", "runner"]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`role_of`（scripts/systems/spawn_director.gd:156）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `swarm_hard_cap_bonus`

- **位置**：`scripts/systems/difficulty_curve.gd:109`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 111 行 `return mini(preload("res://scripts/systems/runtime_budget.gd").value("enemies_chronicle_bonus_max",32),maxi(0, int(cfg.g`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hard_enemy_cap`（scripts/main.gd:71）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`mini`、`value`、`maxi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `spawn_multiplier`

- **位置**：`scripts/systems/difficulty_curve.gd:113`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`position`：int、`act_index`：int、`difficulty`：String
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 115 行 `return curve_at("spawn", position) / profile`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chronicle_tick`（scripts/systems/stage_director.gd:271）
- **关键算法/控制流**：0 个分支判断；调用 `maxf`、`act_profile`、`curve_at`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `extra_elites`

- **位置**：`scripts/systems/difficulty_curve.gd:117`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`position`：int、`act_index`：int
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 118 行 `return clampi(int(round(curve_at("elite", position))), 0, 4)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chronicle_tick`（scripts/systems/stage_director.gd:271）
- **关键算法/控制流**：0 个分支判断；调用 `clampi`、`round`、`curve_at`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `surge_state`

- **位置**：`scripts/systems/difficulty_curve.gd:126`（成员函数，函数体 23 行）
- **用途**：幕内短周期波动。返回 {budget, spawn, phase, warn_left}。  phase: calm / warn / surge / lull warn 段是"下一拍要加压"的预告，HUD 与音效据此提示；没有预告就不许加压。
- **参数**：`act_elapsed`：float、`difficulty`：String
- **返回值**：声明为 `Dictionary`；函数体有 5 处 `return`：第 129 行 `return {"budget": 1.0, "spawn": 1.0, "phase": "calm", "warn_left": 0.0}`；第 140 行 `return {`；第 146 行 `return {"budget": 1.0, "spawn": 1.0, "phase": "warn", "warn_left": surge_start - cycle_pos}`；第 148 行 `return {"budget": float(cfg.get("lull_budget", 0.8)), "spawn": float(cfg.get("lull_spawn", 1.15)), "phase": "lull", "war` 等 5 处
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chronicle_tick`（scripts/systems/stage_director.gd:271）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`is_empty`、`maxf`、`clampf`、`mode_value`、`fmod`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `windup_seconds`

- **位置**：`scripts/systems/difficulty_curve.gd:156`（成员函数，函数体 3 行）
- **用途**：预警时长：按难度缩放，然后**夹到公平线下限之上**。 反过来的方向（把预警压到 0.62 秒以下）在数据里也做不到， 因此"后期更难"永远不能通过"看不清预警"来实现。
- **参数**：`base`：float、`difficulty`：String
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 159 行 `return maxf(floor_seconds, scaled)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_windup`（scripts/actors/enemies/enemy_base.gd:123）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`mode_value`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `windup_cap`

- **位置**：`scripts/systems/difficulty_curve.gd:162`（成员函数，函数体 5 行）
- **用途**：同时蓄力上限（长夜纪事）：难度基数 + 每 3 章 +1，硬顶 4。
- **参数**：`position`：int、`difficulty`：String
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 167 行 `return clampi(base + int((maxi(1, position) - 1) / per), 1, hard)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`can_begin_attack`（scripts/main.gd:1921）、`run`（tests/difficulty.gd:52）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`maxi`、`mode_value`、`clampi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/metrics.gd`

#### `legacy_windup_cap`

- **位置**：`scripts/systems/difficulty_curve.gd:184`（成员函数，函数体 3 行）
- **用途**：同时蓄力上限（旧三幕 / 猎场 / 无尽）：`2 + 幕序号`，硬顶沿用同一条公平红线。  **为什么不能套用 windup_cap()**：两者的"进度"口径不同。 旧模式没有章节曲线，`route_position()` 对它们恒返回 1（避免与 `stage.scale` 阶梯重复计账）——那个理由对 hp/damage/budget/spawn 都成立， 但**对并发上限不成立**：它跟 `stage.scale` 没有关系，是纯粹的公平护栏。  事故（BAL-013）：v0.5.0 的写法是 `2 + director.index`，三幕正好 3 幕 （index 0/1/2），于是上限随幕从 **2 涨到 3、4**；C5 把它换成曲线时， 这个阶梯被 `route_position() == 1` 一起抹平成了恒定值，模式内失去了加压。 而 `route_position()` 的注释明写"不改既有手感"——即原意正是**保留**它。  基数是字面量 2 而不是按难度取值：旧模式的上限在 v0.5.0 本来就不随难度变， 恢复原样是修回归，不是调难度。炼狱是否该再加 1 是另一个问题， 那需要真人试玩判断，不在这里顺手改掉。
- **参数**：`stage_index`：int
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 187 行 `return clampi(2 + maxi(0, stage_index), 1, hard)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`windup_cap`（scripts/systems/stage_director.gd:438）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`clampi`、`maxi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `recovery_fraction`

- **位置**：`scripts/systems/difficulty_curve.gd:192`（成员函数，函数体 4 行）
- **用途**：每幕允许的恢复总量（按最大生命的比例）。
- **参数**：`difficulty`：String
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 195 行 `return maxf(0.0, float(table[difficulty]))`；第 196 行 `return float(FALLBACK.get("recovery", 1.0))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_act_environment`（scripts/main.gd:2074）、`setup`（scripts/systems/recovery_budget.gd:35）、`run`（tests/difficulty.gd:52）、`reset_bot_build`（tests/difficulty.gd:622）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`has`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `recovery_sources`

- **位置**：`scripts/systems/difficulty_curve.gd:198`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 199 行 `return ((data.get("recovery", {}) as Dictionary).get("sources", []) as Array).duplicate()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `validate`

- **位置**：`scripts/systems/difficulty_curve.gd:205`（成员函数，函数体 48 行）
- **用途**：曲线自身的健康检查，供 tests/difficulty.gd 与 tools/difficulty_report.py 共用。 返回问题列表（空 = 通过）。这样"曲线被调平/调反"会在自检里直接报出来。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 2 处 `return`：第 208 行 `return issues`；第 253 行 `return issues`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`validate_tutorial_keys`（scripts/main.gd:1002）、`run`（tests/achievements.gd:20）、`run`（tests/dialogue_ui.gd:131）、`run`（tests/difficulty.gd:52） 等 8 处
- **关键算法/控制流**：18 个分支判断；调用 `is_empty`、`get`、`positions`、`append`、`size`、`curve_at`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/dialogue_ui.gd`、`tests/difficulty.gd`、`tests/field.gd`

---

## `scripts/systems/discovery_archive.gd`

**系统归属**：系统层 ｜ **行数**：30 ｜ **函数**：4

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/player_storage.gd`


### 函数清单

#### `_init`

- **位置**：`scripts/systems/discovery_archive.gd:9`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`target`：String（默认 `""`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：5 个分支判断；调用 `path`、`new`、`get_section_keys`、`has_section`、`PackedStringArray`、`size`、`clampi`、`get_value`
- **状态变化**：`save_path`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `observe`

- **位置**：`scripts/systems/discovery_archive.gd:17`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`defeated`：bool（默认 `false`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`on_enemy_died`（scripts/main.gd:2344）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：2 个分支判断；调用 `size`、`has`、`mini`、`get`
- **状态变化**：`dirty`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/interwoven.gd`

#### `flush`

- **位置**：`scripts/systems/discovery_archive.gd:22`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`allowed`：bool
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`request_quit`（scripts/main.gd:2495）、`draw_ground`（scripts/systems/depth_view.gd:19）、`tick`（scripts/systems/discovery_archive.gd:28）、`save_impl`（scripts/systems/run_save.gd:69）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：4 个分支判断；调用 `new`、`set_value`、`save`
- **状态变化**：`dirty`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/interwoven.gd`

#### `tick`

- **位置**：`scripts/systems/discovery_archive.gd:28`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`allowed`：bool
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：1 个分支判断；调用 `flush`
- **状态变化**：`timer`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/systems/effects_system.gd`

**系统归属**：系统层 ｜ **行数**：190 ｜ **函数**：12

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/runtime_budget.gd`


### 函数清单

#### `burst`

- **位置**：`scripts/systems/effects_system.gd:13`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`p`：Vector2、`color`：Color、`count`：int（默认 `8`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`fire`（scripts/actors/ally.gd:62）、`tick`（scripts/actors/enemies/boss.gd:57）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`handle_action_input`（scripts/main.gd:1638）、`_simulate`（scripts/main.gd:1746） 等 19 处
- **关键算法/控制流**：1 个分支判断；调用 `mini`、`size`、`append`、`rotated`、`randf`、`randf_range`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/capture.gd`、`tests/completion_v010.gd`、`tests/markers_v012.gd`、`tests/readability_perf_v010.gd`

#### `ring`

- **位置**：`scripts/systems/effects_system.gd:17`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`p`：Vector2、`radius`：float、`color`：Color
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enter_stage`（scripts/actors/enemies/boss.gd:39）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`tick`（scripts/actors/enemies/summoner.gd:4）、`_update_resonance`（scripts/main.gd:1113） 等 31 处
- **关键算法/控制流**：1 个分支判断；调用 `size`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/capture.gd`、`tests/completion_v010.gd`、`tests/perf_probe.gd`、`tests/smoke.gd`

#### `text`

- **位置**：`scripts/systems/effects_system.gd:21`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`p`：Vector2、`value`：String、`color`：Color、`size`：int（默认 `17`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enter_stage`（scripts/actors/enemies/boss.gd:39）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83）、`tick`（scripts/actors/enemies/chapter_boss.gd:95）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`tutorial_hint`（scripts/main.gd:1011） 等 37 处
- **关键算法/控制流**：1 个分支判断；调用 `size`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/acts.gd`、`tests/completion_v010.gd`

#### `damage_number`

- **位置**：`scripts/systems/effects_system.gd:53`（成员函数，函数体 24 行）
- **用途**：伤害数字：带合并。`critical` 与普通伤害**不合并到一起**—— 暴击是要被看见的事件，把它平均进一堆白字里等于取消它。
- **参数**：`p`：Vector2、`amount`：float、`critical`：bool（默认 `false`）
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 69 行 `return`；第 71 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hurt_enemy`（scripts/systems/combat_system.gd:39）
- **关键算法/控制流**：6 个分支判断；调用 `get`、`bool`、`distance_to`、`maxf`、`_damage_text`、`size`、`append`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_damage_text`

- **位置**：`scripts/systems/effects_system.gd:79`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`item`：Dictionary
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 83 行 `return prefix + body + ("" if count <= 1 else " ×%d" % count)`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`damage_number`（scripts/systems/effects_system.gd:53）
- **关键算法/控制流**：0 个分支判断；调用 `bool`、`get`、`roundi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `note_kill`

- **位置**：`scripts/systems/effects_system.gd:90`（成员函数，函数体 7 行）
- **用途**：击杀计数：用于连杀合并反馈。  清场要有"一下清掉一片"的即时回报，但不能每只怪都播一次完整的死亡特效 + 浮字 + 音效—— 后期一次涌潮能同时死十几只，逐个播会既糊又卡。这里只是**累加**， 真正的反馈在 `tick()` 里按窗口合并播出一次。
- **参数**：`p`：Vector2、`critical`：bool（默认 `false`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_enemy_died`（scripts/main.gd:2344）
- **关键算法/控制流**：2 个分支判断；调用 `lerp`、`mini`
- **状态变化**：`combo_center`、`combo_count`、`combo_timer`、`combo_crit`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `flush_combo`

- **位置**：`scripts/systems/effects_system.gd:102`（成员函数，函数体 13 行）
- **用途**：连杀窗口到期：够 COMBO_MIN 就播一次合并反馈（一行字 + 一圈环 + 一个音效）， 不够就静默结束——零星的击杀本来就有各自的命中反馈，不需要再来一条。 返回本次合并播出的击杀数（0 = 没播），供测试断言"合并不是把反馈吞掉"。
- **参数**：`sfx`：Callable（默认 `Callable()`）
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 110 行 `return 0`；第 115 行 `return count`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/systems/effects_system.gd:126）
- **关键算法/控制流**：2 个分支判断；调用 `text`、`Vector2`、`Color`、`ring`、`is_valid`、`call`
- **状态变化**：`combo_count`、`combo_timer`、`combo_crit`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `combo_pending`

- **位置**：`scripts/systems/effects_system.gd:118`（成员函数，函数体 1 行）
- **用途**：供测试与 HUD 读：当前连杀窗口里累计了几只。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 119 行 `return combo_count`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `death_echo`

- **位置**：`scripts/systems/effects_system.gd:121`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`actor`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_enemy_died`（scripts/main.gd:2344）
- **关键算法/控制流**：2 个分支判断；调用 `has_animation`、`size`、`value`、`pop_front`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/systems/effects_system.gd:126`（成员函数，函数体 26 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：10 个分支判断；调用 `size`、`remove_at`、`exp`、`get`、`flush_combo`、`queue_redraw`
- **状态变化**：`combo_timer`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `clear`

- **位置**：`scripts/systems/effects_system.gd:158`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure_finale`（scripts/actors/enemies/chapter_boss.gd:48）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83）、`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`chapter_cleared`（scripts/main.gd:1235） 等 60 处
- **关键算法/控制流**：0 个分支判断；调用 `queue_redraw`
- **状态变化**：`combo_count`、`combo_timer`、`combo_crit`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/art_ground.gd`、`tests/campaign_ttk_v08.gd`、`tests/campaign_v08.gd`、`tests/completion_v010.gd`

#### `_draw`

- **位置**：`scripts/systems/effects_system.gd:168`（成员函数，函数体 22 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：6 个分支判断；调用 `mini`、`get_frame_count`、`get_frame_texture`、`draw_texture_rect`、`Rect2`、`Color`、`draw_circle`、`draw_arc`、`minf`、`draw_string` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/encounter_system.gd`

**系统归属**：系统层 ｜ **行数**：21 ｜ **函数**：2

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `reset`

- **位置**：`scripts/systems/encounter_system.gd:5`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`exit_session`（scripts/systems/debug_director.gd:72）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 `clear`
- **状态变化**：`timer`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/metrics.gd`

#### `tick`

- **位置**：`scripts/systems/encounter_system.gd:8`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：5 个分支判断；调用 `size`、`rules_for`、`get`、`append`、`play_sfx`、`pop_at`、`explode`、`damage_scale`
- **状态变化**：`timer`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/systems/expedition_system.gd`

**系统归属**：系统层 ｜ **行数**：140 ｜ **函数**：10

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/backpack_system.gd`、`scripts/systems/keymap_text.gd`


### 函数清单

#### `reset_run`

- **位置**：`scripts/systems/expedition_system.gd:23`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_run`（scripts/main.gd:774）、`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `clear`、`setup`
- **状态变化**：`rescued`、`contract`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `setup`

- **位置**：`scripts/systems/expedition_system.gd:26`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`act`：int
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `clampi`、`Vector2`、`clear`
- **状态变化**：`mode`、`escort_hp`、`escort_hit_cooldown`、`progress`、`phase_clock`、`hazard_clock`、`clock`、`event_index`、`needed`、`center`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `blocks_spawn`

- **位置**：`scripts/systems/expedition_system.gd:33`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`spawn_enemy`（scripts/main.gd:1967）、`apply_act_environment`（scripts/main.gd:2074）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/interwoven.gd`

#### `complete`

- **位置**：`scripts/systems/expedition_system.gd:34`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/systems/campaign_world.gd:72）、`tick`（scripts/systems/combat_system.gd:116）、`draw_ground`（scripts/systems/depth_view.gd:19）、`target_text`（scripts/systems/expedition_system.gd:35）、`tick`（scripts/systems/expedition_system.gd:39） 等 8 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/interwoven.gd`

#### `target_text`

- **位置**：`scripts/systems/expedition_system.gd:35`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 37 行 `return "%s %d/%d" % [names.get(mode,""),int(progress),int(needed)] if mode!="" and not complete() else ""`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh`（scripts/ui/hud_layer.gd:178）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`complete`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/systems/expedition_system.gd:39`（成员函数，函数体 35 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：18 个分支判断；调用 `maxf`、`complete`、`query_circle`、`distance_to`、`hurt_escort`、`Vector2`、`sin`、`cos`、`hurt_player`、`size` 等 19 个
- **状态变化**：`clock`、`phase_clock`、`escort_hit_cooldown`、`progress`、`center`、`hazard_clock`、`event_index`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `interact`

- **位置**：`scripts/systems/expedition_system.gd:76`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 86 行 `return true`；第 87 行 `return false`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/completion_v010.gd:14）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：5 个分支判断；调用 `complete`、`distance_to`、`toast`、`minf`、`play_sfx`、`duplicate`、`erase`、`render_choice`
- **状态变化**：`escort_hp`、`waiting`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`、`tests/interwoven.gd`

#### `render_choice`

- **位置**：`scripts/systems/expedition_system.gd:89`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`interact`（scripts/systems/expedition_system.gd:76）
- **关键算法/控制流**：2 个分支判断；调用 `is_empty`、`display`、`size`、`entries`、`has_relic`、`label`、`button`、`bind`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `resolve`

- **位置**：`scripts/systems/expedition_system.gd:101`（成员函数，函数体 28 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`accept`：bool
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 106 行 `return`；第 120 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`_simulate`（scripts/main.gd:1746）、`run`（tests/campaign_v08.gd:16）、`run`（tests/features_v012.gd:14） 等 7 处
- **关键算法/控制流**：11 个分支判断；调用 `is_empty`、`size`、`entries`、`has_relic`、`toast`、`clear`、`append`、`award`、`stock`、`acquire` 等 15 个
- **状态变化**：`rescued`、`contract`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/features_v012.gd`、`tests/interwoven.gd`、`tests/terrain.gd`

#### `hurt_escort`

- **位置**：`scripts/systems/expedition_system.gd:132`（成员函数，函数体 8 行）
- **用途**：车体受击有独立0.8秒保护；炼狱提高损伤。不会占用玩家恢复预算。
- **参数**：`world`：Node、`amount`：float
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 140 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`explode`（scripts/systems/combat_system.gd:97）、`tick`（scripts/systems/combat_system.gd:116）、`tick`（scripts/systems/expedition_system.gd:39）、`run`（tests/completion_v010.gd:14）
- **关键算法/控制流**：2 个分支判断；调用 `complete`、`rules_for`、`get`、`maxf`、`text`、`Vector2`、`roundi`、`Color`、`play_sfx`、`emit`
- **状态变化**：`escort_hit_cooldown`、`escort_hp`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`

---

## `scripts/systems/experience_gems.gd`

**系统归属**：系统层 ｜ **行数**：46 ｜ **函数**：3

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/runtime_budget.gd`


### 函数清单

#### `deposit`

- **位置**：`scripts/systems/experience_gems.gd:8`（静态函数，函数体 13 行）
- **用途**：超过上限时并入最近结晶，避免所有溢出经验聚在地图一角。
- **参数**：`gems`：Array[Dictionary]、`position`：Vector2、`value`：int
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 10 行 `return`；第 13 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_enemy_died`（scripts/main.gd:2344）、`trim_budget`（scripts/systems/experience_gems.gd:43）、`run`（tests/gems.gd:18）、`run`（tests/markers_v012.gd:14）、`run`（tests/readability_perf_v010.gd:14） 等 6 处
- **关键算法/控制流**：4 个分支判断；调用 `size`、`append`、`distance_squared_to`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/gems.gd`、`tests/markers_v012.gd`、`tests/readability_perf_v010.gd`、`tests/readability_perf_v011.gd`

#### `collect`

- **位置**：`scripts/systems/experience_gems.gd:24`（静态函数，函数体 16 行）
- **用途**：倒序删除拾取结晶，返回总经验与颗数；每帧至多播放一次反馈。
- **参数**：`gems`：Array[Dictionary]、`player_position`：Vector2、`magnet`：float、`dt`：float
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 40 行 `return {"xp": gained, "count": count}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`refresh`（scripts/systems/threat_hint.gd:27）、`run`（tests/gems.gd:18）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：3 个分支判断；调用 `size`、`distance_squared_to`、`move_toward`、`remove_at`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/gems.gd`、`tests/warnings.gd`

#### `trim_budget`

- **位置**：`scripts/systems/experience_gems.gd:43`（静态函数，函数体 3 行）
- **用途**：切幕预算降低时合并溢出经验，保持总量；最多180格，不删经验。
- **参数**：`gems`：Array[Dictionary]
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_act_environment`（scripts/main.gd:2074）
- **关键算法/控制流**：1 个分支判断；调用 `size`、`pop_back`、`deposit`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/game_data.gd`

**系统归属**：系统层 ｜ **行数**：54 ｜ **函数**：3

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/achievements.json`、`data/briefings.json`、`data/builds.json`、`data/characters.json`、`data/enemies.json`、`data/items.json`、`data/levels.json`、`data/maps.json`、`data/modes.json`、`data/progression.json`、`data/release_notes.json`、`data/relics.json`、`data/rests.json`、`data/spawns.json`、`data/stages.json`、`data/story.json`、`data/tutorial.json`、`data/upgrades.json`、`data/version.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `_init`

- **位置**：`scripts/systems/game_data.gd:22`（成员函数，函数体 21 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `read_json`
- **状态变化**：`characters`、`relics`、`modes`、`enemies`、`stages`、`upgrades`、`achievements`、`release_notes`、`story`、`items`、`maps`、`spawns`、`briefings`、`rests`、`levels`、`tutorial`、`builds`、`progression`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `read_json`

- **位置**：`scripts/systems/game_data.gd:44`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`path`：String
- **返回值**：声明为 `Variant`；函数体有 1 处 `return`：第 49 行 `return value`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`_init`（scripts/systems/game_data.gd:22）、`codex`（scripts/ui/equipment_page.gd:26）
- **关键算法/控制流**：0 个分支判断；调用 `open`、`parse_string`、`get_as_text`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `mode_index`

- **位置**：`scripts/systems/game_data.gd:50`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 53 行 `return i`；第 54 行 `return 0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`show_mode_guide`（scripts/main.gd:524）、`jump_legacy`（scripts/systems/debug_director.gd:147）、`run_combat_action`（scripts/systems/debug_director.gd:159）、`restore_impl`（scripts/systems/run_save.gd:143） 等 60 处
- **关键算法/控制流**：2 个分支判断；调用 `size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/campaign_perf_v08.gd`

---

## `scripts/systems/ground_light.gd`

**系统归属**：系统层 ｜ **行数**：106 ｜ **函数**：5

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/lamp.gd`


### 函数清单

#### `_ready`

- **位置**：`scripts/systems/ground_light.gd:37`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：节点进入场景树后由引擎调用一次
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `make_pool`
- **状态变化**：`_pool`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_process`

- **位置**：`scripts/systems/ground_light.gd:48`（成员函数，函数体 1 行）
- **用途**：重绘**自持**，不挂在主控制器的 `_physics_process` 上。  第一版把 `ground_light.queue_redraw()` 写在主控制器的物理帧里——游戏里能画， 但**截图里永远不出现**：`capture.gd` 与 `theme_shots.gd` 都会调用 `game.set_physics_process(false)` 冻结场景，那一行于是从不执行。 而截图正是这一层唯一的验收物（ART_BACKLOG §1.8：环境层改完必须看图）， 所以"在游戏里能跑"不够——**它必须在被冻结的场景里也画得出来**。
- **参数**：`_dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：每个渲染帧由引擎调用（delta 为秒）
- **静态调用方**：`run`（tests/features_v012.gd:14）、`run`（tests/features_v09.gd:18）、`run`（tests/markers_v012.gd:14）
- **关键算法/控制流**：0 个分支判断；调用 `queue_redraw`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/features_v012.gd`、`tests/features_v09.gd`、`tests/markers_v012.gd`

#### `make_pool`

- **位置**：`scripts/systems/ground_light.gd:55`（静态函数，函数体 13 行）
- **用途**：径向渐变：中心亮，到边缘渐隐为 **0**。 最后一段一定要落到 0——若在边缘留一个非零值，就会切出一条清晰的圆边， 那正是危险圈的语汇，也正是这一层最容易犯的错。
- **参数**：无
- **返回值**：声明为 `GradientTexture2D`；函数体有 1 处 `return`：第 68 行 `return t`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/systems/ground_light.gd:37）、`run`（tests/art_ground.gd:140）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`PackedFloat32Array`、`PackedColorArray`、`Color`、`Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/art_ground.gd`

#### `pool`

- **位置**：`scripts/systems/ground_light.gd:72`（成员函数，函数体 4 行）
- **用途**：在 p 处铺一团半径 radius 的光。tint 只取色相，强度由 strength 决定。
- **参数**：`p`：Vector2、`radius`：float、`tint`：Color、`strength`：float
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 74 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/ground_light.gd:79）
- **关键算法/控制流**：1 个分支判断；调用 `Color`、`clampf`、`draw_texture_rect`、`Rect2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/art_ground.gd`

#### `_draw`

- **位置**：`scripts/systems/ground_light.gd:79`（成员函数，函数体 23 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：9 个分支判断；调用 `is_instance_valid`、`effective_radius`、`pool`、`Color`、`get_children`、`is_lit`、`clampf`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/item_system.gd`

**系统归属**：系统层 ｜ **行数**：286 ｜ **函数**：21

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/items.json`

**依赖的脚本**：`scripts/systems/keymap_text.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/systems/item_system.gd:40`（成员函数，函数体 29 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`items_data`：Variant、`slot_count`：int（默认 `2`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：10 个分支判断；调用 `clear`、`get`、`append`、`bool`、`has`、`size`
- **状态变化**：`catalog`、`cap_blocked`、`_cap_warned`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `definition`

- **位置**：`scripts/systems/item_system.gd:71`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 74 行 `return entry`；第 75 行 `return {}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`report_unlocks`（scripts/main.gd:1535）、`buy_item`（scripts/main.gd:2600）、`is_spoiler_locked`（scripts/systems/achievement_system.gd:115）、`display_name`（scripts/systems/achievement_system.gd:119）、`display_description`（scripts/systems/achievement_system.gd:124） 等 16 处
- **关键算法/控制流**：2 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `count_owned`

- **位置**：`scripts/systems/item_system.gd:77`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 78 行 `return owned.size()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/campaign_v08.gd:16）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 `size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/v040.gd`

#### `owns`

- **位置**：`scripts/systems/item_system.gd:80`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 81 行 `return bool(owned.get(id, false))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`heal_gate`（scripts/main.gd:420）、`_simulate`（scripts/main.gd:1746）、`buy_item`（scripts/main.gd:2600） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 `bool`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/interwoven.gd`、`tests/v040.gd`

#### `grant`

- **位置**：`scripts/systems/item_system.gd:84`（成员函数，函数体 10 行）
- **用途**：商店/奖励获得道具：优先填空槽，否则替换第二个槽（保留第一个槽的直觉）。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 86 行 `return false`；第 94 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`drain_story_achievements`（scripts/main.gd:1526）、`buy_item`（scripts/main.gd:2600）、`execute`（scripts/systems/developer_tools.gd:24）、`resolve`（scripts/systems/expedition_system.gd:101）、`run`（tests/achievements.gd:20） 等 11 处
- **关键算法/控制流**：4 个分支判断；调用 `definition`、`is_empty`、`owns`、`size`、`append`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08.gd`、`tests/capture.gd`、`tests/debug.gd`

#### `cooldown_left`

- **位置**：`scripts/systems/item_system.gd:96`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 97 行 `return maxf(0.0, float(cooldowns.get(id, 0.0)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`ready`（scripts/systems/item_system.gd:99）、`status_text`（scripts/systems/item_system.gd:262）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`refresh_icons`（scripts/ui/hud_layer.gd:216）、`run`（tests/campaign_v08.gd:16） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `maxf`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/v040.gd`

#### `ready`

- **位置**：`scripts/systems/item_system.gd:99`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 100 行 `return owns(id) and cooldown_left(id) <= 0.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`use`（scripts/systems/item_system.gd:109）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 `owns`、`cooldown_left`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `use_slot`

- **位置**：`scripts/systems/item_system.gd:103`（成员函数，函数体 4 行）
- **用途**：使用槽位（0/1）。返回是否真的用出去了（用于按键盘口）。
- **参数**：`world`：Node、`index`：int
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 105 行 `return false`；第 107 行 `return use(world, id)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/features_v010.gd:13）、`run`（tests/features_v010_shots.gd:14）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：1 个分支判断；调用 `size`、`use`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`、`tests/features_v010_shots.gd`、`tests/v040.gd`

#### `use`

- **位置**：`scripts/systems/item_system.gd:109`（成员函数，函数体 52 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`id`：String
- **返回值**：声明为 `bool`；函数体有 6 处 `return`：第 111 行 `return false`；第 114 行 `return false`；第 125 行 `return true`；第 133 行 `return false` 等 6 处
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`use_slot`（scripts/systems/item_system.gd:103）、`run`（tests/interwoven.gd:22）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：14 个分支判断；调用 `ready`、`definition`、`is_empty`、`get`、`duplicate`、`detonate`、`append`、`achieve`、`pending_count`、`toast` 等 20 个
- **状态变化**：`cap_blocked`、`_cap_warned`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/interwoven.gd`、`tests/v040.gd`

#### `_use_spin`

- **位置**：`scripts/systems/item_system.gd:163`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`id`：String、`entry`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`use`（scripts/systems/item_system.gd:109）
- **关键算法/控制流**：0 个分支判断；调用 `append`、`get`、`ring`、`Color`、`toast`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_use_shock`

- **位置**：`scripts/systems/item_system.gd:168`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`id`：String、`entry`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`use`（scripts/systems/item_system.gd:109）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`explode`、`distance_to`、`maxf`、`ring`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `detonate`

- **位置**：`scripts/systems/item_system.gd:177`（成员函数，函数体 5 行）
- **用途**：提前引爆 / 到时引爆：两条路径共用，保证都能回收。
- **参数**：`world`：Node、`bomb`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`use`（scripts/systems/item_system.gd:109）、`tick`（scripts/systems/item_system.gd:185）
- **关键算法/控制流**：0 个分支判断；调用 `erase`、`get`、`explode`、`ring`、`Color`、`play_sfx`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/systems/item_system.gd:185`（成员函数，函数体 30 行）
- **用途**：只在该模拟的时候推进：所有计时都走这里。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 200 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：10 个分支判断；调用 `maxf`、`size`、`clampf`、`lerp`、`detonate`、`achieve`、`_apply_spin`、`distance_to`、`get`、`remove_at`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `_apply_spin`

- **位置**：`scripts/systems/item_system.gd:218`（成员函数，函数体 19 行）
- **用途**：旋转斩：清弹 + 伤害 + 冰缓。清弹只清敌方弹丸，不碰友方。
- **参数**：`world`：Node、`active`：Dictionary
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 236 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/item_system.gd:185）
- **关键算法/控制流**：8 个分支判断；调用 `get`、`size`、`bool`、`distance_to`、`remove_at`、`has`、`duplicate`、`get_instance_id`、`append`、`hurt_enemy` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `clear`

- **位置**：`scripts/systems/item_system.gd:240`（成员函数，函数体 4 行）
- **用途**：换幕 / 重开 / 失败：全部清空（含投掷中的炸弹与正在生效的效果）。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure_finale`（scripts/actors/enemies/chapter_boss.gd:48）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83）、`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`chapter_cleared`（scripts/main.gd:1235） 等 60 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`_cap_warned`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/art_ground.gd`、`tests/campaign_ttk_v08.gd`、`tests/campaign_v08.gd`、`tests/completion_v010.gd`

#### `action_for_slot`

- **位置**：`scripts/systems/item_system.gd:247`（成员函数，函数体 3 行）
- **用途**：第 index 个槽位绑定的动作 id。缺省为 item_1 / item_2（与 main.gd 的 InputMap 注册一致）。
- **参数**：`index`：int
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 249 行 `return slot_actions[index]`；第 250 行 `return ["item_1", "item_2"][index] if index >= 0 and index < 2 else ""`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`key_label_for`（scripts/systems/item_system.gd:254）、`status_text`（scripts/systems/item_system.gd:262）、`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：1 个分支判断；调用 `size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `key_label_for`

- **位置**：`scripts/systems/item_system.gd:254`（成员函数，函数体 1 行）
- **用途**：某个道具当前占用槽位的键位文本。不在槽里时返回空串。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 255 行 `return Keymap.label_for(action_for_slot(slots.find(id)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`buy_item`（scripts/main.gd:2600）
- **关键算法/控制流**：0 个分支判断；调用 `label_for`、`action_for_slot`、`find`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `pending_count`

- **位置**：`scripts/systems/item_system.gd:258`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 259 行 `return pending.size() + actives.size()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`use`（scripts/systems/item_system.gd:109）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 `size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `status_text`

- **位置**：`scripts/systems/item_system.gd:262`（成员函数，函数体 13 行）
- **用途**：HUD 用的一行状态：两个槽位的名称与冷却。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 275 行 `return "　".join(parts)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：3 个分支判断；调用 `size`、`definition`、`cooldown_left`、`label_for`、`action_for_slot`、`append`、`get`、`maxf`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `purchasable`

- **位置**：`scripts/systems/item_system.gd:278`（成员函数，函数体 5 行）
- **用途**：商店用：可购买但尚未拥有的道具。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 283 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_shop`（scripts/main.gd:2571）、`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：2 个分支判断；调用 `owns`、`get`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `clear_enemy_bullets`

- **位置**：`scripts/systems/item_system.gd:285`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`at`：Vector2、`radius`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`use`（scripts/systems/item_system.gd:109）
- **关键算法/控制流**：0 个分支判断；调用 `filter`、`distance_to`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/keymap_text.gd`

**系统归属**：系统层 ｜ **行数**：103 ｜ **函数**：5

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/tutorial.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `label_for`

- **位置**：`scripts/systems/keymap_text.gd:28`（静态函数，函数体 8 行）
- **用途**：单个动作的键位文本，例如 "W / ←"；动作不存在时返回空串。
- **参数**：`action`：String、`separator`：String（默认 `" / "`）
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 30 行 `return ""`；第 36 行 `return separator.join(parts)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`launch_run`（scripts/main.gd:748）、`toggle_ally_order`（scripts/main.gd:1351）、`show_build`（scripts/main.gd:2539）、`show_shop`（scripts/main.gd:2571）、`tick`（scripts/systems/expedition_system.gd:39） 等 19 处
- **关键算法/控制流**：3 个分支判断；调用 `has_action`、`action_get_events`、`event_text`、`append`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/tutorial.gd`、`tests/v040.gd`、`tests/weapon_input_v010.gd`

#### `event_text`

- **位置**：`scripts/systems/keymap_text.gd:38`（静态函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `String`；函数体有 3 处 `return`：第 44 行 `return str(SPECIAL[code])`；第 46 行 `return text.trim_prefix("Key ").to_upper() if text.begins_with("Key ") else text`；第 54 行 `return ""`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`label_for`（scripts/systems/keymap_text.gd:28）
- **关键算法/控制流**：7 个分支判断；调用 `has`、`get_keycode_string`、`trim_prefix`、`to_upper`、`begins_with`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `entries`

- **位置**：`scripts/systems/keymap_text.gd:59`（静态函数，函数体 12 行）
- **用途**：把 data/tutorial.json 里的 [{action, label, note}] 补全成可显示的 [{keys, label, note}]。 动作在 InputMap 里不存在时，keys 留空并**保留那一行**（由 validate 报错）， 而不是静默丢掉——丢掉会让"少了一行按键"几乎不可能被发现。
- **参数**：`rows`：Array
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 71 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_codex`（scripts/main.gd:657）、`buy_item`（scripts/main.gd:2600）、`reopen_relic`（scripts/main.gd:2668）、`can_move`（scripts/systems/backpack_system.gd:12）、`award`（scripts/systems/cargo_system.gd:9） 等 14 处
- **关键算法/控制流**：2 个分支判断；调用 `get`、`append`、`label_for`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`、`tests/interwoven.gd`

#### `hint_line`

- **位置**：`scripts/systems/keymap_text.gd:74`（静态函数，函数体 9 行）
- **用途**：HUD 底部的一行速查：只取最常用的动作，太长会挤掉别的信息。
- **参数**：`rows`：Array
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 83 行 `return "  ".join(parts)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：3 个分支判断；调用 `label_for`、`get`、`append`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `validate`

- **位置**：`scripts/systems/keymap_text.gd:87`（静态函数，函数体 16 行）
- **用途**：自检：声明的动作必须真的存在于 InputMap，且必须真的绑了键。 返回问题列表（空 = 通过）。tests/tutorial.gd 与启动自检共用。
- **参数**：`rows`：Array、`where`：String（默认 `""`）
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 103 行 `return issues`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`validate_tutorial_keys`（scripts/main.gd:1002）、`run`（tests/achievements.gd:20）、`run`（tests/dialogue_ui.gd:131）、`run`（tests/difficulty.gd:52） 等 8 处
- **关键算法/控制流**：5 个分支判断；调用 `append`、`get`、`has_action`、`label_for`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/dialogue_ui.gd`、`tests/difficulty.gd`、`tests/field.gd`

---

## `scripts/systems/lamp.gd`

**系统归属**：系统层 ｜ **行数**：110 ｜ **函数**：8

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/systems/lamp.gd:20`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`data`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `get`、`maxf`、`queue_redraw`
- **状态变化**：`title`、`radius`、`halo`、`charge_time`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `is_lit`

- **位置**：`scripts/systems/lamp.gd:28`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 29 行 `return state == State.LIT`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/ground_light.gd:79）、`lit_count`（scripts/systems/lamp_chain.gd:53）、`_charge_lamp`（scripts/systems/lamp_chain.gd:84）、`_snuff_lamp`（scripts/systems/lamp_chain.gd:97）、`_apply_halo`（scripts/systems/lamp_chain.gd:122） 等 9 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`

#### `ratio`

- **位置**：`scripts/systems/lamp.gd:31`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 32 行 `return 1.0 if state == State.LIT else clampf(charge, 0.0, 1.0)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/beacon.gd:38）、`release`（scripts/systems/charged_attack.gd:21）、`draw_charge_meter`（scripts/systems/depth_view.gd:147）、`status_text`（scripts/systems/recovery_budget.gd:81）、`refresh`（scripts/ui/hud_layer.gd:178） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `clampf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`

#### `charge_tick`

- **位置**：`scripts/systems/lamp.gd:35`（成员函数，函数体 18 行）
- **用途**：玩家在灯旁充能；返回本帧是否完成点亮。
- **参数**：`dt`：float、`in_range`：bool
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 37 行 `return false`；第 46 行 `return true`；第 53 行 `return false`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_charge_lamp`（scripts/systems/lamp_chain.gd:84）、`capture_v031`（tests/capture.gd:138）、`run`（tests/field.gd:99）、`run`（tests/v041_shots.gd:30）
- **关键算法/控制流**：5 个分支判断；调用 `queue_redraw`、`maxf`
- **状态变化**：`charge`、`state`、`lit_ever`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/field.gd`、`tests/v041_shots.gd`

#### `snuff_tick`

- **位置**：`scripts/systems/lamp.gd:56`（成员函数，函数体 12 行）
- **用途**：灰潮吹熄：进度到 1 就熄灭。返回本帧是否被吹熄。
- **参数**：`dt`：float、`pressure`：float
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 58 行 `return false`；第 64 行 `return true`；第 68 行 `return false`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_snuff_lamp`（scripts/systems/lamp_chain.gd:97）
- **关键算法/控制流**：4 个分支判断；调用 `minf`、`extinguish`、`maxf`、`queue_redraw`
- **状态变化**：`snuff`、`snuff_started`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `extinguish`

- **位置**：`scripts/systems/lamp.gd:71`（成员函数，函数体 8 行）
- **用途**：预警攻击（范围爆炸 / 光束）命中灯区：立刻熄灭，并在状态里保留原因。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 73 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`snuff_tick`（scripts/systems/lamp.gd:56）、`extinguish_in`（scripts/systems/lamp_chain.gd:142）、`extinguish_on_beam`（scripts/systems/lamp_chain.gd:154）、`run`（tests/difficulty.gd:52）、`run`（tests/field.gd:99）
- **关键算法/控制流**：1 个分支判断；调用 `queue_redraw`
- **状态变化**：`state`、`charge`、`snuff`、`snuff_started`、`hit_flash`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/field.gd`

#### `tick`

- **位置**：`scripts/systems/lamp.gd:81`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：0 个分支判断；调用 `maxf`、`queue_redraw`
- **状态变化**：`elapsed`、`hit_flash`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `_draw`

- **位置**：`scripts/systems/lamp.gd:86`（成员函数，函数体 24 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：6 个分支判断；调用 `Color`、`draw_circle`、`draw_arc`、`else`、`draw_string`、`Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/lamp_chain.gd`

**系统归属**：系统层 ｜ **行数**：188 ｜ **函数**：17

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/lamp.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/systems/lamp_chain.gd:31`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`mission`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：2 个分支判断；调用 `clear`、`maxf`、`get`、`size`、`new`、`duplicate`、`append`
- **状态变化**：`charge_mult`、`snuff_time`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `nodes`

- **位置**：`scripts/systems/lamp_chain.gd:47`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 48 行 `return lamps.duplicate()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`setup_mission_actors`（scripts/main.gd:1020）、`validate_targets`（scripts/systems/campaign_world.gd:60）、`snapshot`（scripts/systems/run_save.gd:46）、`restore_impl`（scripts/systems/run_save.gd:143） 等 14 处
- **关键算法/控制流**：0 个分支判断；调用 `duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/difficulty.gd`、`tests/field.gd`、`tests/tutorial.gd`

#### `count`

- **位置**：`scripts/systems/lamp_chain.gd:50`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 51 行 `return lamps.size()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_update_resonance`（scripts/main.gd:1113）、`chapter_cleared`（scripts/main.gd:1235）、`toggle_ally_order`（scripts/main.gd:1351）、`progress_text`（scripts/systems/achievement_system.gd:130）、`progress_ratio`（scripts/systems/achievement_system.gd:142） 等 18 处
- **关键算法/控制流**：0 个分支判断；调用 `size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_flow_v08.gd`、`tests/campaign_v08.gd`、`tests/debug.gd`

#### `lit_count`

- **位置**：`scripts/systems/lamp_chain.gd:53`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 58 行 `return total`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`resonance_damage_multiplier`（scripts/main.gd:1129）、`chapter_cleared`（scripts/main.gd:1235）、`all_lit`（scripts/systems/lamp_chain.gd:60）、`any_lit`（scripts/systems/lamp_chain.gd:63）、`_repair_beacon`（scripts/systems/lamp_chain.gd:133） 等 8 处
- **关键算法/控制流**：2 个分支判断；调用 `is_lit`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`

#### `all_lit`

- **位置**：`scripts/systems/lamp_chain.gd:60`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 61 行 `return not lamps.is_empty() and lit_count() == lamps.size()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_update_resonance`（scripts/main.gd:1113）、`chapter_cleared`（scripts/main.gd:1235）、`facts`（scripts/systems/lamp_chain.gd:187）、`run`（tests/field.gd:99）
- **关键算法/控制流**：0 个分支判断；调用 `is_empty`、`lit_count`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`

#### `any_lit`

- **位置**：`scripts/systems/lamp_chain.gd:63`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 64 行 `return lit_count() > 0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`facts`（scripts/systems/lamp_chain.gd:187）、`run`（tests/field.gd:99）
- **关键算法/控制流**：0 个分支判断；调用 `lit_count`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`

#### `nearest_lamp`

- **位置**：`scripts/systems/lamp_chain.gd:66`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`from`：Vector2
- **返回值**：声明为 `Node2D`；函数体有 1 处 `return`：第 71 行 `return best`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`toggle_ally_order`（scripts/main.gd:1351）
- **关键算法/控制流**：2 个分支判断；调用 `distance_squared_to`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/systems/lamp_chain.gd:73`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 75 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：2 个分支判断；调用 `is_empty`、`_charge_lamp`、`_snuff_lamp`、`_apply_halo`、`_repair_beacon`
- **状态变化**：`elapsed`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `_charge_lamp`

- **位置**：`scripts/systems/lamp_chain.gd:84`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`lamp`：Node2D、`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/lamp_chain.gd:73）
- **关键算法/控制流**：2 个分支判断；调用 `is_instance_valid`、`distance_to`、`is_lit`、`tutorial_hint`、`charge_tick`、`ring`、`Color`、`play_sfx`、`toast`
- **状态变化**：`relit_total`、`last_event`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_snuff_lamp`

- **位置**：`scripts/systems/lamp_chain.gd:97`（成员函数，函数体 22 行）
- **用途**：近战敌人站在灯旁会吹熄它；只有近战会这么做（远程与支援仍然盯着玩家）。
- **参数**：`lamp`：Node2D、`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 99 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/lamp_chain.gd:73）
- **关键算法/控制流**：7 个分支判断；调用 `is_lit`、`is_instance_valid`、`distance_to`、`minf`、`toast`、`play_sfx`、`snuff_tick`、`tutorial_hint`、`burst`、`Color`
- **状态变化**：`snuffed_total`、`last_event`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_apply_halo`

- **位置**：`scripts/systems/lamp_chain.gd:122`（成员函数，函数体 8 行）
- **用途**：灯区：亮着的次灯让灯区内的近战敌人迟缓（复用已有的减速字段，不新增敌人状态）。
- **参数**：`lamp`：Node2D、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 124 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/lamp_chain.gd:73）
- **关键算法/控制流**：4 个分支判断；调用 `is_lit`、`distance_to`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_repair_beacon`

- **位置**：`scripts/systems/lamp_chain.gd:133`（成员函数，函数体 6 行）
- **用途**：主灯缓慢修复：守灯章里唯一的恢复手段，代价是要花时间点灯。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 136 行 `return`；第 138 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/lamp_chain.gd:73）
- **关键算法/控制流**：2 个分支判断；调用 `lit_count`、`is_instance_valid`、`minf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `extinguish_in`

- **位置**：`scripts/systems/lamp_chain.gd:142`（成员函数，函数体 10 行）
- **用途**：预警攻击结算命中灯区：立刻打灭（由 CombatSystem 在爆炸/光束结算时调用）。
- **参数**：`p`：Vector2、`radius`：float
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 152 行 `return count`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`explode`（scripts/systems/combat_system.gd:97）
- **关键算法/控制流**：3 个分支判断；调用 `is_lit`、`distance_to`、`extinguish`
- **状态变化**：`snuffed_total`、`last_event`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `extinguish_on_beam`

- **位置**：`scripts/systems/lamp_chain.gd:154`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`start`：Vector2、`end`：Vector2、`radius`：float
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 164 行 `return count`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enemy_beam`（scripts/systems/combat_system.gd:185）
- **关键算法/控制流**：3 个分支判断；调用 `is_lit`、`_point_segment_distance`、`extinguish`
- **状态变化**：`snuffed_total`、`last_event`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_point_segment_distance`

- **位置**：`scripts/systems/lamp_chain.gd:166`（静态函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`p`：Vector2、`a`：Vector2、`b`：Vector2
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 170 行 `return p.distance_to(a)`；第 172 行 `return p.distance_to(a + ab * t)`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`extinguish_on_beam`（scripts/systems/lamp_chain.gd:154）
- **关键算法/控制流**：1 个分支判断；调用 `length_squared`、`distance_to`、`clampf`、`dot`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `status_text`

- **位置**：`scripts/systems/lamp_chain.gd:175`（成员函数，函数体 9 行）
- **用途**：HUD 用的一行状态：亮灯数 + 最危急的吹熄进度。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 177 行 `return ""`；第 184 行 `return text`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：3 个分支判断；调用 `is_empty`、`maxf`、`lit_count`、`size`、`roundi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `facts`

- **位置**：`scripts/systems/lamp_chain.gd:187`（成员函数，函数体 1 行）
- **用途**：章节结算事实：供 on_clear 的条件旗标使用。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 188 行 `return {"lamps_all_lit": all_lit(), "lamps_any_lit": any_lit(), "lamps_snuffed": snuffed_total}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_facts`（scripts/main.gd:1464）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 `all_lit`、`any_lit`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

---

## `scripts/systems/map_theme.gd`

**系统归属**：系统层 ｜ **行数**：215 ｜ **函数**：18

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/maps.json`

**依赖的脚本**：`scripts/systems/terrain.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/systems/map_theme.gd:28`（成员函数，函数体 23 行）
- **用途**：world 只为场地实体的**放置**服务（需要玩家位置与任务目标来排除禁区）。 缺 world 时（单测、旧调用点）场地实体不生成，其余机制照常——缺环境也要能跑。
- **参数**：`entry`：Dictionary、`world`：Node（默认 `null`）
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 39 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：2 个分支判断；调用 `clear`、`is_empty`、`get`、`duplicate`
- **状态变化**：`id`、`name`、`mechanic`、`params`、`timer`、`elapsed`、`warn_timer`、`phase`、`push`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `tint`

- **位置**：`scripts/systems/map_theme.gd:53`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 54 行 `return str(params.get("tint", ""))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `active`

- **位置**：`scripts/systems/map_theme.gd:56`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 57 行 `return mechanic != "none"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup_map_theme`（scripts/main.gd:1139）、`draw_map_theme`（scripts/systems/arena_view.gd:609）、`_valid_spot`（scripts/systems/terrain.gd:75）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `uses_inertia`

- **位置**：`scripts/systems/map_theme.gd:60`（成员函数，函数体 1 行）
- **用途**：玩家移动是否由主题接管（霜原用惯性移动，其它主题仍走默认速度）。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 61 行 `return mechanic == "ice"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_map_to_player`（scripts/main.gd:1155）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `friction`

- **位置**：`scripts/systems/map_theme.gd:63`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 64 行 `return float(params.get("player_friction", 1.9))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_map_to_player`（scripts/main.gd:1155）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `accel`

- **位置**：`scripts/systems/map_theme.gd:66`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 67 行 `return float(params.get("player_accel", 5.2))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_map_to_player`（scripts/main.gd:1155）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `enemy_friction`

- **位置**：`scripts/systems/map_theme.gd:69`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 70 行 `return float(params.get("enemy_friction", 2.4))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `speed_multiplier`

- **位置**：`scripts/systems/map_theme.gd:73`（成员函数，函数体 6 行）
- **用途**：当前位置的额外速度倍率（灰潮圈内变慢）。
- **参数**：`p`：Vector2
- **返回值**：声明为 `float`；函数体有 3 处 `return`：第 75 行 `return 1.0`；第 78 行 `return float(params.get("slow", 0.55))`；第 79 行 `return 1.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_map_to_player`（scripts/main.gd:1155）、`_simulate`（scripts/main.gd:1746）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：3 个分支判断；调用 `distance_to`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `push_vector`

- **位置**：`scripts/systems/map_theme.gd:82`（成员函数，函数体 1 行）
- **用途**：当前帧的推力（风道）。
- **参数**：无
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 83 行 `return push`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_map_to_player`（scripts/main.gd:1155）、`_simulate`（scripts/main.gd:1746）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `tick`

- **位置**：`scripts/systems/map_theme.gd:85`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 90 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：2 个分支判断；调用 `rewards_open`、`_tick_mire`、`_tick_wind`
- **状态变化**：`elapsed`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `_tick_mire`

- **位置**：`scripts/systems/map_theme.gd:97`（成员函数，函数体 43 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/map_theme.gd:85）
- **关键算法/控制流**：9 个分支判断；调用 `get`、`clear`、`mini`、`maxi`、`get_center`、`Vector2`、`randf_range`、`clamp`、`append`、`toast` 等 14 个
- **状态变化**：`timer`、`phase`、`warn_timer`、`last_event`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_tick_wind`

- **位置**：`scripts/systems/map_theme.gd:142`（成员函数，函数体 23 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/map_theme.gd:85）
- **关键算法/控制流**：5 个分支判断；调用 `get`、`randf_range`、`rotated`、`toast`、`play_sfx`
- **状态变化**：`timer`、`phase`、`warn_timer`、`wind_dir`、`last_event`、`push`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `rewards_open`

- **位置**：`scripts/systems/map_theme.gd:169`（成员函数，函数体 3 行）
- **用途**：风险收益点是否可拾取。灰潮主题**只在涨潮期**开放——这正是"风险—奖励—窗口" 里的那一环：结晶只在潮水里，想拿就得在减速区里站着。其余主题常开。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 171 行 `return phase == "active"`；第 172 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_terrain`（scripts/systems/arena_view.gd:549）、`tick`（scripts/systems/map_theme.gd:85）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `wind_shield_at`

- **位置**：`scripts/systems/map_theme.gd:175`（成员函数，函数体 1 行）
- **用途**：风道推力在 p 处的遮挡系数（1 = 无遮挡）。障碍物背风面才遮风。
- **参数**：`p`：Vector2、`wind_dir`：Vector2
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 176 行 `return terrain.wind_shield_at(p, wind_dir)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_map_to_player`（scripts/main.gd:1155）、`_simulate`（scripts/main.gd:1746）、`run`（tests/terrain.gd:18）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/terrain.gd`

#### `resolve`

- **位置**：`scripts/systems/map_theme.gd:179`（成员函数，函数体 1 行）
- **用途**：软推挤：把 p 推出障碍物。玩家与敌人共用同一条路径。
- **参数**：`p`：Vector2、`radius`：float
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 180 行 `return terrain.resolve(p, radius)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`_simulate`（scripts/main.gd:1746）、`run`（tests/campaign_v08.gd:16）、`run`（tests/features_v012.gd:14） 等 7 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/features_v012.gd`、`tests/interwoven.gd`、`tests/terrain.gd`

#### `clear`

- **位置**：`scripts/systems/map_theme.gd:182`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure_finale`（scripts/actors/enemies/chapter_boss.gd:48）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83）、`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`chapter_cleared`（scripts/main.gd:1235） 等 60 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`push`、`phase`、`warn_timer`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/art_ground.gd`、`tests/campaign_ttk_v08.gd`、`tests/campaign_v08.gd`、`tests/completion_v010.gd`

#### `status_text`

- **位置**：`scripts/systems/map_theme.gd:190`（成员函数，函数体 21 行）
- **用途**：HUD 用的一行状态（中文）。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 9 处 `return`：第 192 行 `return ""`；第 197 行 `return "灰潮将涨 %.1fs" % maxf(0.0, warn_timer)`；第 199 行 `return "涨潮 %d 处 · 结晶可拾" % zones.size()`；第 201 行 `return "退潮窗口 %.1fs" % maxf(0.0, timer)` 等 9 处
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：7 个分支判断；调用 `maxf`、`size`、`maxi`、`ceili`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `facts`

- **位置**：`scripts/systems/map_theme.gd:214`（成员函数，函数体 1 行）
- **用途**：结算事实：用于地图相关成就。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 215 行 `return {"map_id": id, "map_mechanic": mechanic}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_facts`（scripts/main.gd:1464）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

---

## `scripts/systems/music_director.gd`

**系统归属**：系统层 ｜ **行数**：27 ｜ **函数**：4

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/music_states.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `transition`

- **位置**：`scripts/systems/music_director.gd:9`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`next`：String、`origin`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 14 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`play_music`（scripts/systems/audio_system.gd:122）、`set_music_state`（scripts/systems/audio_system.gd:129）
- **关键算法/控制流**：2 个分支判断；调用 `has`、`get_ticks_msec`
- **状态变化**：`state`、`source`、`changed_msec`、`requested_track`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `select`

- **位置**：`scripts/systems/music_director.gd:15`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 25 行 `return "Exploration" if world.depth_enabled and world.director.act_elapsed<30 else "Combat"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`update_context`（scripts/systems/audio_system.gd:141）、`selector`（scripts/ui/game_ui.gd:284）
- **关键算法/控制流**：9 个分支判断；调用 `is_instance_valid`、`clampi`、`is_empty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `fallback`

- **位置**：`scripts/systems/music_director.gd:26`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`play_music`（scripts/systems/audio_system.gd:122）、`set_music_state`（scripts/systems/audio_system.gd:129）、`start_playlist_asset`（scripts/systems/audio_system.gd:151）、`_process`（scripts/systems/audio_system.gd:176）、`ensure_music`（scripts/systems/audio_system.gd:251） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/features_v012.gd`

#### `pressure_gain`

- **位置**：`scripts/systems/music_director.gd:27`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_process`（scripts/systems/audio_system.gd:176）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/oath_bell.gd`

**系统归属**：系统层 ｜ **行数**：193 ｜ **函数**：14

**继承**：`Node2D` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/systems/oath_bell.gd:38`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`data`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `get`、`maxf`、`clampf`、`clampi`、`duplicate`、`Vector2`、`queue_redraw`
- **状态变化**：`title`、`interval`、`first_delay`、`windup`、`break_fraction`、`oaths`、`adds`、`timer`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `sync_hp`

- **位置**：`scripts/systems/oath_bell.gd:52`（成员函数，函数体 4 行）
- **用途**：外部直接改动了目标生命（调试动作、剧情脚本）时同步打断计分基线， 否则这段差值会被当成“玩家打断”的伤害记账。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/field.gd:99）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`
- **状态变化**：`last_target_hp`、`break_progress`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/field.gd`

#### `bind_target`

- **位置**：`scripts/systems/oath_bell.gd:61`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`target`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_duel_target`（scripts/main.gd:2113）、`restore_impl`（scripts/systems/run_save.gd:143）、`run`（tests/field.gd:99）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`_target_ref`、`last_target_hp`、`break_progress`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/field.gd`

#### `active_oaths`

- **位置**：`scripts/systems/oath_bell.gd:66`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 67 行 `return maxi(0, oaths - oaths_broken)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`status_text`（scripts/systems/oath_bell.gd:73）、`facts`（scripts/systems/oath_bell.gd:80）、`_break_oath`（scripts/systems/oath_bell.gd:133）、`_apply_oath_regen`（scripts/systems/oath_bell.gd:172）、`_draw`（scripts/systems/oath_bell.gd:179） 等 7 处
- **关键算法/控制流**：0 个分支判断；调用 `maxi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`

#### `tolling`

- **位置**：`scripts/systems/oath_bell.gd:69`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 70 行 `return phase == "tolling"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`status_text`（scripts/systems/oath_bell.gd:73）、`_draw`（scripts/systems/oath_bell.gd:179）、`collect_field`（scripts/systems/threat_hint.gd:74）、`run`（tests/field.gd:99）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/field.gd`

#### `status_text`

- **位置**：`scripts/systems/oath_bell.gd:73`（成员函数，函数体 5 行）
- **用途**：HUD 用的一行状态：剩余誓言 + 下一次钟声 / 打断进度。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 3 处 `return`：第 75 行 `return ""`；第 77 行 `return "打断 %d%%" % roundi(clampf(break_progress / maxf(1.0, break_needed), 0.0, 1.0) * 100.0)`；第 78 行 `return "誓言 %d/%d 钟%d秒" % [active_oaths(), oaths, maxi(0, ceili(timer))]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：2 个分支判断；调用 `tolling`、`roundi`、`clampf`、`maxf`、`active_oaths`、`maxi`、`ceili`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `facts`

- **位置**：`scripts/systems/oath_bell.gd:80`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 81 行 `return {"oaths_all_broken": active_oaths() == 0, "toll_failed": tolls_failed > 0}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_facts`（scripts/main.gd:1464）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：0 个分支判断；调用 `active_oaths`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `tick`

- **位置**：`scripts/systems/oath_bell.gd:83`（成员函数，函数体 29 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 85 行 `return`；第 90 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：8 个分支判断；调用 `queue_redraw`、`is_instance_valid`、`maxf`、`_apply_oath_regen`、`_begin_toll`、`_account_damage`、`_break_oath`、`_fail_toll`
- **状态变化**：`elapsed`、`last_target_hp`、`break_needed`、`channel_left`、`stagger`、`timer`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `_begin_toll`

- **位置**：`scripts/systems/oath_bell.gd:114`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`target`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/oath_bell.gd:83）
- **关键算法/控制流**：0 个分支判断；调用 `maxf`、`ring`、`Color`、`play_sfx`、`toast`
- **状态变化**：`phase`、`timer`、`break_progress`、`break_needed`、`channel_left`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_account_damage`

- **位置**：`scripts/systems/oath_bell.gd:127`（成员函数，函数体 4 行）
- **用途**：只统计窗口内的净伤害：回复造成的血量上升不计入。
- **参数**：`target`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/oath_bell.gd:83）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`break_progress`、`last_target_hp`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_break_oath`

- **位置**：`scripts/systems/oath_bell.gd:133`（成员函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`target`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/oath_bell.gd:83）
- **关键算法/控制流**：2 个分支判断；调用 `maxf`、`ring`、`Color`、`text`、`Vector2`、`play_sfx`、`active_oaths`、`toast`
- **状态变化**：`oaths_broken`、`phase`、`timer`、`stagger`、`channel_left`、`last_event`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_fail_toll`

- **位置**：`scripts/systems/oath_bell.gd:152`（成员函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`target`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/oath_bell.gd:83）
- **关键算法/控制流**：2 个分支判断；调用 `minf`、`text`、`Vector2`、`Color`、`play_sfx`、`size`、`spawn_enemy`、`toast`
- **状态变化**：`tolls_failed`、`phase`、`timer`、`channel_left`、`last_target_hp`、`last_event`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_apply_oath_regen`

- **位置**：`scripts/systems/oath_bell.gd:172`（成员函数，函数体 5 行）
- **用途**：誓言未破时目标缓慢回复：硬拼可行但更慢，不靠“伤害减免”惩罚玩家。
- **参数**：`dt`：float、`target`：Node2D
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 174 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/oath_bell.gd:83）
- **关键算法/控制流**：2 个分支判断；调用 `active_oaths`、`minf`、`maxf`
- **状态变化**：`last_target_hp`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw`

- **位置**：`scripts/systems/oath_bell.gd:179`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：2 个分支判断；调用 `Color`、`tolling`、`draw_circle`、`draw_arc`、`draw_colored_polygon`、`PackedVector2Array`、`Vector2`、`draw_rect`、`Rect2`、`clampf` 等 13 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/path_network.gd`

**系统归属**：系统层 ｜ **行数**：101 ｜ **函数**：9

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/runtime_budget.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/systems/path_network.gd:16`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`bounds`：Rect2、`obstacles`：Array、`rectangles`：Array（默认 `[]`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：2 个分支判断；调用 `assign`、`clear`、`Rect2i`、`ceil`、`update`、`Vector2i`、`get_point_position`、`set_point_solid`、`walkable`
- **状态变化**：`arena`、`generation`、`initialized`、`frame_budget`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `walkable`

- **位置**：`scripts/systems/path_network.gd:28`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`p`：Vector2、`radius`：float
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 34 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/systems/path_network.gd:16）、`resolve`（scripts/systems/path_network.gd:87）、`run`（tests/completion_v010.gd:14）
- **关键算法/控制流**：5 个分支判断；调用 `grow`、`has_point`、`distance_to`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`

#### `visible`

- **位置**：`scripts/systems/path_network.gd:35`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`a`：Vector2、`b`：Vector2、`radius`：float（默认 `26`）
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 44 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`waypoint`（scripts/systems/path_network.gd:73）、`run`（tests/campaign_v08.gd:16）、`run`（tests/features_v012.gd:14）
- **关键算法/控制流**：6 个分支判断；调用 `is_finite`、`grow`、`has_point`、`intersects_rect`、`get_closest_point_to_segment`、`distance_squared_to`、`pow`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/features_v012.gd`

#### `intersects_rect`

- **位置**：`scripts/systems/path_network.gd:45`（静态函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`a`：Vector2、`b`：Vector2、`rect`：Rect2
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 55 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`visible`（scripts/systems/path_network.gd:35）、`run`（tests/features_v012.gd:14）
- **关键算法/控制流**：5 个分支判断；调用 `absf`、`maxf`、`minf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v012.gd`

#### `cell`

- **位置**：`scripts/systems/path_network.gd:56`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`p`：Vector2
- **返回值**：声明为 `Vector2i`；函数体有 1 处 `return`：第 58 行 `return v.clamp(Vector2i.ZERO,astar.region.end-Vector2i.ONE)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`validate_targets`（scripts/systems/campaign_world.gd:60）、`waypoint`（scripts/systems/path_network.gd:73）、`rebuild`（scripts/systems/spatial_grid.gd:8）、`query_rect`（scripts/systems/spatial_grid.gd:15） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `Vector2i`、`floor`、`clamp`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `closest_open`

- **位置**：`scripts/systems/path_network.gd:59`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：Vector2i
- **返回值**：声明为 `Vector2i`；函数体有 1 处 `return`：第 66 行 `return id`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`validate_targets`（scripts/systems/campaign_world.gd:60）、`waypoint`（scripts/systems/path_network.gd:73）
- **关键算法/控制流**：5 个分支判断；调用 `is_point_solid`、`Vector2i`、`is_in_boundsv`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `begin_frame`

- **位置**：`scripts/systems/path_network.gd:67`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`enemies`：Array
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/systems/campaign_world.gd:72）
- **关键算法/控制流**：3 个分支判断；调用 `get_instance_id`、`keys`、`has`、`erase`
- **状态变化**：`frame_budget`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `waypoint`

- **位置**：`scripts/systems/path_network.gd:73`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：int、`start`：Vector2、`target`：Vector2
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 86 行 `return points[0] if points.size()>0 else target`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`move_to`（scripts/actors/enemies/enemy_base.gd:99）、`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：6 个分支判断；调用 `visible`、`closest_open`、`cell`、`is_point_solid`、`get`、`is_empty`、`get_point_path`、`size`、`has`、`distance_to` 等 11 个
- **状态变化**：`frame_budget`、`searches`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`

#### `resolve`

- **位置**：`scripts/systems/path_network.gd:87`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`from`：Vector2、`to`：Vector2、`radius`：float
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 101 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`_simulate`（scripts/main.gd:1746）、`run`（tests/campaign_v08.gd:16）、`run`（tests/features_v012.gd:14） 等 7 处
- **关键算法/控制流**：6 个分支判断；调用 `is_finite`、`get_center`、`value`、`limit_length`、`maxf`、`mini`、`maxi`、`ceil`、`distance_to`、`walkable` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/features_v012.gd`、`tests/interwoven.gd`、`tests/terrain.gd`

---

## `scripts/systems/player_storage.gd`

**系统归属**：系统层 ｜ **行数**：48 ｜ **函数**：6

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/version.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `metadata`

- **位置**：`scripts/systems/player_storage.gd:5`（静态函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 7 行 `return value if value is Dictionary else {}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`developer_enabled`（scripts/systems/player_storage.gd:11）、`prepare`（scripts/systems/player_storage.gd:19）、`snapshot`（scripts/systems/run_save.gd:46）、`_read`（scripts/systems/run_save.gd:94）
- **关键算法/控制流**：0 个分支判断；调用 `parse_string`、`get_file_as_string`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `domain`

- **位置**：`scripts/systems/player_storage.gd:8`（静态函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 10 行 `return "debug" if OS.is_debug_build() else "release"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`developer_enabled`（scripts/systems/player_storage.gd:11）、`path`（scripts/systems/player_storage.gd:13）、`prepare`（scripts/systems/player_storage.gd:19）、`run`（tests/features_v010.gd:13）
- **关键算法/控制流**：1 个分支判断；调用 `get_user_data_dir`、`rstrip`、`get_file`、`begins_with`、`is_debug_build`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`

#### `developer_enabled`

- **位置**：`scripts/systems/player_storage.gd:11`（静态函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 12 行 `return domain() != "release" and bool(metadata().get("developer_tools_enabled", false))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`show_settings`（scripts/main.gd:711）、`open_debug_overlay`（scripts/main.gd:1604）、`enter_session`（scripts/systems/debug_director.gd:50）、`execute`（scripts/systems/developer_tools.gd:24）
- **关键算法/控制流**：0 个分支判断；调用 `domain`、`bool`、`metadata`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `path`

- **位置**：`scripts/systems/player_storage.gd:13`（静态函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`name`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 17 行 `return root + "/" + name`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_update_notice`（scripts/main.gd:560）、`acknowledge_update`（scripts/main.gd:569）、`_init`（scripts/systems/achievement_system.gd:28）、`setup`（scripts/systems/audio_system.gd:39）、`save_settings`（scripts/systems/audio_system.gd:98） 等 11 处
- **关键算法/控制流**：1 个分支判断；调用 `domain`、`make_dir_recursive_absolute`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `prepare`

- **位置**：`scripts/systems/player_storage.gd:19`（静态函数，函数体 14 行）
- **用途**：可注入沙盒根目录进行破坏性重置验证；运行入口固定传user://。
- **参数**：`root`：String（默认 `"user://"`）、`selected_domain`：String（默认 `""`）、`generation`：String（默认 `""`）
- **返回值**：声明为 `Error`；函数体有 1 处 `return`：第 33 行 `return state.save(marker)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`run`（tests/features_v010.gd:13）、`measure_ttk`（tests/ttk.gd:192）、`measure_enemy_pressure`（tests/ttk.gd:243）、`measure_density`（tests/ttk.gd:310）
- **关键算法/控制流**：5 个分支判断；调用 `domain`、`metadata`、`get`、`path_join`、`new`、`get_value`、`clear_directory`、`make_dir_recursive_absolute`、`clear`、`set_value` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`、`tests/ttk.gd`

#### `clear_directory`

- **位置**：`scripts/systems/player_storage.gd:34`（静态函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`root`：String
- **返回值**：声明为 `Error`；函数体有 1 处 `return`：第 48 行 `return OK`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`prepare`（scripts/systems/player_storage.gd:19）
- **关键算法/控制流**：7 个分支判断；调用 `open`、`get_open_error`、`get_files`、`remove_absolute`、`path_join`、`get_directories`、`is_link`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/reaction_system.gd`

**系统归属**：系统层 ｜ **行数**：90 ｜ **函数**：6

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/reactions.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `_init`

- **位置**：`scripts/systems/reaction_system.gd:7`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：2 个分支判断；调用 `parse_string`、`get_file_as_string`、`has`、`append`
- **状态变化**：`max_queue`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `clear`

- **位置**：`scripts/systems/reaction_system.gd:18`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure_finale`（scripts/actors/enemies/chapter_boss.gd:48）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83）、`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`chapter_cleared`（scripts/main.gd:1235） 等 60 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`pulse`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/art_ground.gd`、`tests/campaign_ttk_v08.gd`、`tests/campaign_v08.gd`、`tests/completion_v010.gd`

#### `has`

- **位置**：`scripts/systems/reaction_system.gd:23`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`enemy`：Node2D、`tag`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 24 行 `return float(states.get(enemy.get_instance_id(), {}).get(tag, 0.0)) > 0.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`start_run`（scripts/main.gd:774）、`begin_chapter`（scripts/main.gd:835）、`spawn_altar`（scripts/main.gd:1052）、`_simulate`（scripts/main.gd:1746） 等 60 处
- **关键算法/控制流**：0 个分支判断；调用 `get`、`get_instance_id`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_v08.gd`、`tests/completion_v010.gd`

#### `apply`

- **位置**：`scripts/systems/reaction_system.gd:26`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`enemy`：Node2D、`tag`：String、`duration`：float（默认 `4.0`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_rest`（scripts/main.gd:2229）、`release`（scripts/systems/charged_attack.gd:21）、`jump_ending`（scripts/systems/debug_director.gd:115）、`_inject_missing_prerequisites`（scripts/systems/debug_director.gd:376）、`execute`（scripts/systems/developer_tools.gd:24） 等 20 处
- **关键算法/控制流**：3 个分支判断；调用 `size`、`has`、`get_instance_id`、`minf`、`get`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/acts.gd`、`tests/campaign_v08_shots.gd`、`tests/features_v09.gd`、`tests/interwoven.gd`

#### `hit`

- **位置**：`scripts/systems/reaction_system.gd:34`（成员函数，函数体 22 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`enemy`：Node2D、`tag`：String、`damage`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`release`（scripts/systems/charged_attack.gd:21）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`execute`（scripts/systems/developer_tools.gd:24）、`use`（scripts/systems/item_system.gd:109）、`swap`（scripts/systems/weapon_system.gd:58） 等 7 处
- **关键算法/控制流**：8 个分支判断；调用 `get`、`has`、`owns`、`get_instance_id`、`erase`、`text`、`Color`、`ring`、`play_sfx`、`size` 等 12 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/interwoven.gd`

#### `tick`

- **位置**：`scripts/systems/reaction_system.gd:58`（成员函数，函数体 32 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：19 个分支判断；调用 `get_instance_id`、`keys`、`has`、`erase`、`maxf`、`is_empty`、`duplicate`、`clear`、`rebuild`、`hurt_enemy` 等 18 个
- **状态变化**：`pulse`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

---

## `scripts/systems/recovery_budget.gd`

**系统归属**：系统层 ｜ **行数**：101 ｜ **函数**：8

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/difficulty.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/systems/recovery_budget.gd:35`（成员函数，函数体 6 行）
- **用途**：主控制器在开局时装配：curve 提供难度系数，mode 是当前难度 id。 曲线缺失时 enabled=false，所有恢复不限量（保持 v0.5.0 行为，缺数据也能跑）。
- **参数**：`curve`、`mode`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `is_empty`、`recovery_fraction`
- **状态变化**：`difficulty`、`enabled`、`fraction`、`capacity`、`spent`、`act_index`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `begin_act`

- **位置**：`scripts/systems/recovery_budget.gd:47`（成员函数，函数体 5 行）
- **用途**：进入新的一幕：预算按当前最大生命重新计算并回满。  max_hp 在幕间可能因为休整/升级变高，所以每幕都要重算，不能只在开局算一次。 fraction 来自难度曲线（难度越高越小）。
- **参数**：`ratio_in`：float、`max_hp`：float、`index`：int
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_act_environment`（scripts/main.gd:2074）、`reset_bot_build`（tests/difficulty.gd:622）、`run`（tests/metrics.gd:58）、`run`（tests/metrics_probe.gd:190）
- **关键算法/控制流**：0 个分支判断；调用 `maxf`
- **状态变化**：`fraction`、`act_index`、`spent`、`last_clipped`、`capacity`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/difficulty.gd`、`tests/metrics.gd`、`tests/metrics_probe.gd`

#### `remaining`

- **位置**：`scripts/systems/recovery_budget.gd:54`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 55 行 `return maxf(0.0, capacity - spent)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rest_preview`（scripts/main.gd:2196）、`exhausted`（scripts/systems/recovery_budget.gd:57）、`ratio`（scripts/systems/recovery_budget.gd:62）、`request`（scripts/systems/recovery_budget.gd:69）、`status_text`（scripts/systems/recovery_budget.gd:81）
- **关键算法/控制流**：0 个分支判断；调用 `maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `exhausted`

- **位置**：`scripts/systems/recovery_budget.gd:57`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 59 行 `return false`；第 60 行 `return remaining() <= 0.001`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`status_text`（scripts/systems/recovery_budget.gd:81）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：1 个分支判断；调用 `remaining`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `ratio`

- **位置**：`scripts/systems/recovery_budget.gd:62`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 64 行 `return 1.0`；第 65 行 `return clampf(remaining() / capacity, 0.0, 1.0)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/beacon.gd:38）、`release`（scripts/systems/charged_attack.gd:21）、`draw_charge_meter`（scripts/systems/depth_view.gd:147）、`status_text`（scripts/systems/recovery_budget.gd:81）、`refresh`（scripts/ui/hud_layer.gd:178） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `clampf`、`remaining`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v010.gd`

#### `request`

- **位置**：`scripts/systems/recovery_budget.gd:69`（成员函数，函数体 9 行）
- **用途**：申请恢复 amount 点生命，返回**实际允许**的量（可能被预算削掉一部分或全部）。 调用方必须用返回值，而不是自己再算一次。
- **参数**：`amount`：float
- **返回值**：声明为 `float`；函数体有 3 处 `return`：第 71 行 `return 0.0`；第 74 行 `return amount`；第 78 行 `return allowed`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`heal_gate`（scripts/main.gd:420）
- **关键算法/控制流**：2 个分支判断；调用 `minf`、`remaining`、`maxf`
- **状态变化**：`spent`、`last_clipped`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `status_text`

- **位置**：`scripts/systems/recovery_budget.gd:81`（成员函数，函数体 9 行）
- **用途**：HUD 用的一行状态：只在预算吃紧时才显示，避免常驻噪音。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 4 处 `return`：第 85 行 `return ""`；第 87 行 `return "本幕恢复已用尽（%d/%d）" % [roundi(capacity), roundi(capacity)]`；第 89 行 `return "本幕恢复 %d/%d" % [roundi(remaining()), roundi(capacity)]`；第 90 行 `return ""`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：3 个分支判断；调用 `exhausted`、`roundi`、`ratio`、`remaining`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `validate_table`

- **位置**：`scripts/systems/recovery_budget.gd:93`（静态函数，函数体 8 行）
- **用途**：自检：预算必须随难度单调不增，否则"炼狱更简单"。
- **参数**：`table`：Dictionary
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 101 行 `return issues`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：2 个分支判断；调用 `size`、`get`、`append`、`s`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/rest_system.gd`

**系统归属**：系统层 ｜ **行数**：83 ｜ **函数**：4

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `roll`

- **位置**：`scripts/systems/rest_system.gd:12`（成员函数，函数体 12 行）
- **用途**：从候选里无放回抽 count 个；已经用过的条目不会因为重复抽取而失效（每次都能选）。
- **参数**：`source`：Dictionary、`rng`：RandomNumberGenerator、`count`：int
- **返回值**：声明为 `Array`；函数体有 2 处 `return`：第 17 行 `return []`；第 24 行 `return picked`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_act_finished`（scripts/main.gd:2126）、`level_up`（scripts/main.gd:2432）、`show_relics`（scripts/main.gd:2517）、`run`（tests/acts.gd:123）、`run`（tests/expansion.gd:15） 等 7 处
- **关键算法/控制流**：3 个分支判断；调用 `get`、`append`、`is_empty`、`clampi`、`size`、`randi_range`、`remove_at`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/expansion.gd`、`tests/smoke.gd`、`tests/v040.gd`

#### `risk_offer`

- **位置**：`scripts/systems/rest_system.gd:27`（成员函数，函数体 2 行）
- **用途**：只在完整篇章附加一项风险选择，保留三项普通候选。
- **参数**：`source`：Dictionary、`rng`：RandomNumberGenerator
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 29 行 `return pool[rng.randi_range(0,pool.size()-1)].duplicate(true) if not pool.is_empty() else {}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_act_finished`（scripts/main.gd:2126）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`randi_range`、`size`、`duplicate`、`is_empty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `can_afford`

- **位置**：`scripts/systems/rest_system.gd:30`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`entry`：Dictionary
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 32 行 `return world.player.hp>world.player.max_hp*float(e.get("hp_cost_fraction",0)) and world.player.armor>=float(e.get("armor`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/summoner.gd:4）、`show_rest_panel`（scripts/main.gd:2139）、`choose_rest`（scripts/main.gd:2229）、`apply`（scripts/systems/rest_system.gd:36）、`choose_kind`（scripts/systems/spawn_director.gd:56） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v09.gd`

#### `apply`

- **位置**：`scripts/systems/rest_system.gd:36`（成员函数，函数体 47 行）
- **用途**：应用一项休整。返回一句给玩家看的结果说明。 所有效果都有上限：补给 3、护甲 8、速度 340，避免长章节里数值无限膨胀。
- **参数**：`world`：Node、`entry`：Dictionary、`source`：Dictionary
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 83 行 `return "、".join(notes)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_rest`（scripts/main.gd:2229）、`release`（scripts/systems/charged_attack.gd:21）、`jump_ending`（scripts/systems/debug_director.gd:115）、`_inject_missing_prerequisites`（scripts/systems/debug_director.gd:376）、`execute`（scripts/systems/developer_tools.gd:24） 等 20 处
- **关键算法/控制流**：5 个分支判断；调用 `can_afford`、`get`、`append`、`ceili`、`heal`、`roundi`、`minf`、`maxf`、`stock`、`has_ally` 等 12 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/campaign_v08_shots.gd`、`tests/features_v09.gd`、`tests/interwoven.gd`

---

## `scripts/systems/run_inventory.gd`

**系统归属**：系统层 ｜ **行数**：124 ｜ **函数**：9

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `reset_stage`

- **位置**：`scripts/systems/run_inventory.gd:14`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`begin_stage`（scripts/main.gd:1545）、`set_mission`（scripts/systems/stage_director.gd:79）、`pressure_run`（tests/field.gd:545）
- **关键算法/控制流**：0 个分支判断；调用 `clear`
- **状态变化**：`chest_spawned`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/field.gd`

#### `roll`

- **位置**：`scripts/systems/run_inventory.gd:18`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`pool`：Array、`rng`：RandomNumberGenerator、`player`：Node2D（默认 `null`）
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 27 行 `return offers`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_act_finished`（scripts/main.gd:2126）、`level_up`（scripts/main.gd:2432）、`show_relics`（scripts/main.gd:2517）、`run`（tests/acts.gd:123）、`run`（tests/expansion.gd:15） 等 7 处
- **关键算法/控制流**：2 个分支判断；调用 `filter`、`clear`、`is_empty`、`size`、`randi_range`、`append`、`pop_at`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/expansion.gd`、`tests/smoke.gd`、`tests/v040.gd`

#### `acquire`

- **位置**：`scripts/systems/run_inventory.gd:29`（成员函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`player`：Node2D
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 46 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_relic`（scripts/main.gd:2528）、`choose_depth_relic`（scripts/main.gd:2681）、`execute`（scripts/systems/developer_tools.gd:24）、`resolve`（scripts/systems/expedition_system.gd:101）、`run`（tests/campaign_v08.gd:16） 等 11 处
- **关键算法/控制流**：2 个分支判断；调用 `append`、`mini`、`maxf`、`minf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/expansion.gd`、`tests/interwoven.gd`

#### `use_supply`

- **位置**：`scripts/systems/run_inventory.gd:48`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`world`：Node
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 57 行 `return false`；第 67 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/difficulty.gd:52）、`run`（tests/expansion.gd:15）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`heal`、`toast`、`maxf`、`filter`、`explode`、`play_sfx`、`ring`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/expansion.gd`

#### `orbital_positions`

- **位置**：`scripts/systems/run_inventory.gd:69`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`player`：Node2D
- **返回值**：声明为 `Array[Vector2]`；函数体有 1 处 `return`：第 73 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`tick`（scripts/systems/run_inventory.gd:75）
- **关键算法/控制流**：1 个分支判断；调用 `append`、`rotated`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/systems/run_inventory.gd:75`（成员函数，函数体 27 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 97 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：10 个分支判断；调用 `orbital_positions`、`explode`、`append`、`get_center`、`Vector2`、`text`、`Color`、`size`、`distance_to`、`remove_at` 等 14 个
- **状态变化**：`orbit_clock`、`shield_clock`、`chest_spawned`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `on_kill`

- **位置**：`scripts/systems/run_inventory.gd:104`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`enemy`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_enemy_died`（scripts/main.gd:2344）
- **关键算法/控制流**：2 个分支判断；调用 `heal`、`size`、`randf`、`append`、`randi_range`
- **状态变化**：`gold`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `stock`

- **位置**：`scripts/systems/run_inventory.gd:112`（成员函数，函数体 8 行）
- **用途**：储备不参与战斗快捷键，在安全点转移；两处总量不凭空增加。
- **参数**：`id`：String、`amount`：int（默认 `1`）
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 120 行 `return overflow`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_boon`（scripts/main.gd:1067）、`craft`（scripts/systems/cargo_system.gd:24）、`unlock_cache`（scripts/systems/cargo_system.gd:30）、`resolve`（scripts/systems/expedition_system.gd:101）、`apply`（scripts/systems/rest_system.gd:36） 等 7 处
- **关键算法/控制流**：1 个分支判断；调用 `has`、`mini`
- **状态变化**：`gold`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`

#### `restock`

- **位置**：`scripts/systems/run_inventory.gd:121`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：1 个分支判断；调用 `mini`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`

---

## `scripts/systems/run_metrics.gd`

**系统归属**：系统层 ｜ **行数**：293 ｜ **函数**：15

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/difficulty.json`、`data/spawns.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `_init`

- **位置**：`scripts/systems/run_metrics.gd:90`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `get_environment`
- **状态变化**：`detailed`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `reset`

- **位置**：`scripts/systems/run_metrics.gd:94`（成员函数，函数体 24 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`exit_session`（scripts/systems/debug_director.gd:72）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 `clear`
- **状态变化**：`run_index`、`chapter_id`、`act_index`、`attempt_index`、`spawn_opportunities`、`spawn_attempts`、`spawn_success`、`spawn_blocked_soft_cap`、`spawn_blocked_hard_cap`、`spawn_blocked_budget`、`spawn_blocked_quota`、`spawn_no_valid_kind`、`peak_enemy_count`、`peak_threat_cost`、`peak_projectiles`、`peak_windups`、`_sample_timer`、`attack_started`、`attack_blocked_concurrency`、`attack_blocked_other`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/metrics.gd`

#### `begin_chapter`

- **位置**：`scripts/systems/run_metrics.gd:122`（成员函数，函数体 3 行）
- **用途**：进入新的一章：换分段，并把尝试计数归 1。
- **参数**：`id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_chronicle`（scripts/main.gd:819）、`restart_chapter`（scripts/main.gd:1224）、`advance_story`（scripts/main.gd:1297）、`jump_chapter`（scripts/systems/debug_director.gd:89）、`restore_impl`（scripts/systems/run_save.gd:143） 等 36 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`chapter_id`、`act_index`、`attempt_index`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/campaign_ttk_v08.gd`

#### `begin_attempt`

- **位置**：`scripts/systems/run_metrics.gd:130`（成员函数，函数体 1 行）
- **用途**：同一章的重燃（死亡重开）：**不重置** run 级累计，只推进尝试序号， 否则「一次通过」与「重打三次」在报告里分不出来。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restart_chapter`（scripts/main.gd:1224）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`attempt_index`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/metrics.gd`

#### `begin_act`

- **位置**：`scripts/systems/run_metrics.gd:134`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`index`：int
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_act_environment`（scripts/main.gd:2074）、`reset_bot_build`（tests/difficulty.gd:622）、`run`（tests/metrics.gd:58）、`run`（tests/metrics_probe.gd:190）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`act_index`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/difficulty.gd`、`tests/metrics.gd`、`tests/metrics_probe.gd`

#### `note_spawn_opportunity`

- **位置**：`scripts/systems/run_metrics.gd:140`（成员函数，函数体 1 行）
- **用途**：一次出怪机会（spawn timer 到点）。机会数 ≠ 尝试数：软上限不足时 机会存在但没有进入决策流程。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`spawn_opportunities`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/metrics.gd`

#### `note_spawn`

- **位置**：`scripts/systems/run_metrics.gd:145`（成员函数，函数体 14 行）
- **用途**：记录一次出怪的**终止结果**。每次尝试只调用一次，保证口径互斥。
- **参数**：`source`：String、`outcome`：String、`kind`：String（默认 `""`）、`combo`：String（默认 `""`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`tick`（scripts/actors/enemies/summoner.gd:4）、`_simulate`（scripts/main.gd:1746）、`spawn_enemy`（scripts/main.gd:1967）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：3 个分支判断；调用 `get`
- **状态变化**：`spawn_attempts`、`spawn_success`、`spawn_blocked_soft_cap`、`spawn_blocked_hard_cap`、`spawn_blocked_budget`、`spawn_blocked_quota`、`spawn_no_valid_kind`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/metrics.gd`

#### `note_attack_started`

- **位置**：`scripts/systems/run_metrics.gd:180`（成员函数，函数体 1 行）
- **用途**：敌人希望发动特殊攻击时调用。  **口径关键**：被挡住时不能每帧都记一次。敌人 `attack_timer <= 0` 却拿不到令牌时， 下一帧会再调一次，一直空转到成功——按调用次数统计会把「98% 被挡」这种数字 放大成假象（实测某格 12184 次调用 / 1200 帧 ≈ 10 次/帧，而全屏才 27 只敌人）。 因此由调用方用 `waited` 标志去重：**每个等待中的敌人只记一次**， 于是 `blocked_concurrency` 变成「当前有多少敌人在排队等令牌」的近似，而不是帧计数。  outcome 必须区分「被并发上限挡住」与「其它原因（如誓言钟唱钟窗口）」—— 只有前者才说明「攻击令牌已饱和」。 起手：**必须**在 begin_windup() 里调用。  为什么不计在 can_begin_attack()：那是「问许可」的地方，调用方语义并不一致—— `bomber.gd:14` 在 110px 内**每帧**都问一次（没有 attack_timer 守卫）， 于是「起手数」被放大到物理上不可能的值（实测某格 33.5 次/秒，而位置 1 的 并发上限只有 3、windup 时长 0.7~1.3 秒）。 begin_windup() 是全部蓄力型攻击的唯一咽喉（bomber/boss/caster/archer/brute/ charger/sentinel/summoner 都经过它），在那里计数与调用方无关。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_windup`（scripts/actors/enemies/enemy_base.gd:123）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`attack_started`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/metrics.gd`

#### `note_attack_blocked`

- **位置**：`scripts/systems/run_metrics.gd:186`（成员函数，函数体 4 行）
- **用途**：被挡：在 can_begin_attack() 里调用，**每个等待中的敌人只记一次** （去重由调用方用 enemy.attack_gate_waited 保证）。
- **参数**：`reason`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`can_begin_attack`（scripts/main.gd:1921）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：2 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`attack_blocked_concurrency`、`attack_blocked_other`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/metrics.gd`

#### `attack_attempts_total`

- **位置**：`scripts/systems/run_metrics.gd:194`（成员函数，函数体 1 行）
- **用途**：尝试数由三部分**推导**，不单独累加——避免与起手/被挡的口径打架。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 195 行 `return attack_started + attack_blocked_concurrency + attack_blocked_other`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`snapshot`（scripts/systems/run_metrics.gd:246）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/metrics.gd`

#### `attack_rate`

- **位置**：`scripts/systems/run_metrics.gd:200`（成员函数，函数体 1 行）
- **用途**：真正能回答「攻击压力够不够」的指标：**实际起手的次数 / 秒**。 attempts 会被空转放大，blocked 也同理；只有 started 是真实吞吐。
- **参数**：`seconds`：float
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 201 行 `return float(attack_started) / maxf(0.001, seconds)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `sample`

- **位置**：`scripts/systems/run_metrics.gd:205`（成员函数，函数体 28 行）
- **用途**：人口采样。dt 由调用方给（不读时钟，便于固定种子复现）。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 208 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）
- **关键算法/控制流**：5 个分支判断；调用 `get`、`size`、`maxi`、`maxf`、`append`、`current`、`threat_budget`
- **状态变化**：`_sample_timer`、`peak_enemy_count`、`peak_threat_cost`、`peak_projectiles`、`peak_windups`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `current_threat_cost`

- **位置**：`scripts/systems/run_metrics.gd:237`（成员函数，函数体 5 行）
- **用途**：当前这一刻的实际威胁成本与预算，供报告计算占用率。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 242 行 `return cost`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`snapshot`（scripts/systems/run_metrics.gd:246）
- **关键算法/控制流**：2 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `snapshot`

- **位置**：`scripts/systems/run_metrics.gd:246`（成员函数，函数体 42 行）
- **用途**：结构化快照。报告工具读它，不读内部字段。
- **参数**：`world`：Node
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 251 行 `return {`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`to_json`（scripts/systems/run_metrics.gd:292）、`save_impl`（scripts/systems/run_save.gd:69）、`finish`（scripts/systems/runtime_diagnostics.gd:37）、`export_report`（scripts/systems/runtime_diagnostics.gd:63）、`build_developer_rows`（scripts/ui/debug_sidebar.gd:436） 等 19 处
- **关键算法/控制流**：2 个分支判断；调用 `duplicate`、`current_threat_cost`、`threat_budget`、`current`、`hard_enemy_cap`、`has_method`、`attack_attempts_total`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/expansion.gd`、`tests/features_v012.gd`、`tests/features_v09.gd`

#### `to_json`

- **位置**：`scripts/systems/run_metrics.gd:292`（成员函数，函数体 1 行）
- **用途**：报告用的一行摘要（只在 detailed 或显式调用时使用）。
- **参数**：`world`：Node
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 293 行 `return JSON.stringify(snapshot(world))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `stringify`、`snapshot`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/run_save.gd`

**系统归属**：系统层 ｜ **行数**：225 ｜ **函数**：16

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/actors/enemies/chapter_boss.gd`、`scripts/systems/player_storage.gd`


### 函数清单

#### `_init`

- **位置**：`scripts/systems/run_save.gd:14`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`target`：String（默认 `""`）
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `script_names`

- **位置**：`scripts/systems/run_save.gd:15`（静态函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`object`：Object
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 23 行 `return names`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`capture`（scripts/systems/run_save.gd:24）、`apply`（scripts/systems/run_save.gd:34）
- **关键算法/控制流**：3 个分支判断；调用 `get_script`、`get_script_property_list`、`append`、`get_base_script`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `capture`

- **位置**：`scripts/systems/run_save.gd:24`（静态函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`object`：Object、`omit`：Array（默认 `[]`）
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 33 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`snapshot`（scripts/systems/run_save.gd:46）、`run`（tests/expansion.gd:15）、`run`（tests/smoke.gd:15）
- **关键算法/控制流**：6 个分支判断；调用 `script_names`、`get`、`duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/expansion.gd`、`tests/smoke.gd`

#### `apply`

- **位置**：`scripts/systems/run_save.gd:34`（静态函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`object`：Object、`values`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_rest`（scripts/main.gd:2229）、`release`（scripts/systems/charged_attack.gd:21）、`jump_ending`（scripts/systems/debug_director.gd:115）、`_inject_missing_prerequisites`（scripts/systems/debug_director.gd:376）、`execute`（scripts/systems/developer_tools.gd:24） 等 20 处
- **关键算法/控制流**：3 个分支判断；调用 `script_names`、`get`、`set`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/acts.gd`、`tests/campaign_v08_shots.gd`、`tests/features_v09.gd`、`tests/interwoven.gd`

#### `resume_state`

- **位置**：`scripts/systems/run_save.gd:40`（静态函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 44 行 `return "rest" if origin=="rest" else "playing"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`snapshot`（scripts/systems/run_save.gd:46）、`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：2 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`

#### `snapshot`

- **位置**：`scripts/systems/run_save.gd:46`（成员函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 62 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`to_json`（scripts/systems/run_metrics.gd:292）、`save_impl`（scripts/systems/run_save.gd:69）、`finish`（scripts/systems/runtime_diagnostics.gd:37）、`export_report`（scripts/systems/runtime_diagnostics.gd:63）、`build_developer_rows`（scripts/ui/debug_sidebar.gd:436） 等 19 处
- **关键算法/控制流**：8 个分支判断；调用 `metadata`、`character_id`、`resume_state`、`capture`、`duplicate`、`get`、`get_instance_id`、`append`、`is_instance_valid`、`nodes`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/expansion.gd`、`tests/features_v012.gd`、`tests/features_v09.gd`

#### `save`

- **位置**：`scripts/systems/run_save.gd:63`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`isolated_test`：bool（默认 `false`）
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 68 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`acknowledge_update`（scripts/main.gd:569）、`request_quit`（scripts/main.gd:2495）、`save_run`（scripts/main.gd:2706）、`write`（scripts/systems/achievement_system.gd:312） 等 16 处
- **关键算法/控制流**：0 个分支判断；调用 `get_ticks_usec`、`save_impl`、`mark`、`note`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08.gd`、`tests/features_v09.gd`、`tests/stability_v012.gd`

#### `save_impl`

- **位置**：`scripts/systems/run_save.gd:69`（成员函数，函数体 24 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`isolated_test`：bool（默认 `false`）
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 82 行 `return false`；第 88 行 `return false`；第 92 行 `return false`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`save`（scripts/systems/run_save.gd:63）
- **关键算法/控制流**：8 个分支判断；调用 `var_to_bytes`、`snapshot`、`size`、`open`、`store_buffer`、`to_ascii_buffer`、`store_32`、`digest`、`flush`、`close` 等 14 个
- **状态变化**：`message`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_read`

- **位置**：`scripts/systems/run_save.gd:94`（成员函数，函数体 41 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`target`：String、`world`：Node
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 135 行 `return d`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`save_impl`（scripts/systems/run_save.gd:69）、`restore_impl`（scripts/systems/run_save.gd:143）
- **关键算法/控制流**：34 个分支判断；调用 `file_exists`、`open`、`get_length`、`get_buffer`、`get_string_from_ascii`、`get_32`、`size`、`digest`、`bytes_to_var`、`get` 等 12 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `exists`

- **位置**：`scripts/systems/run_save.gd:136`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure`（scripts/actors/actor_base.gd:25）、`_ready`（scripts/main.gd:222）、`load_portraits`（scripts/main.gd:361）、`show_menu`（scripts/main.gd:485）、`_draw`（scripts/main.gd:2644） 等 12 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `restore`

- **位置**：`scripts/systems/run_save.gd:137`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 142 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_run`（scripts/main.gd:2709）、`run`（tests/campaign_v08.gd:16）、`run`（tests/features_v09.gd:18）、`run`（tests/stability_v012.gd:30）
- **关键算法/控制流**：0 个分支判断；调用 `get_ticks_usec`、`restore_impl`、`mark`、`note`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/features_v09.gd`、`tests/stability_v012.gd`

#### `restore_impl`

- **位置**：`scripts/systems/run_save.gd:143`（成员函数，函数体 61 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 204 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore`（scripts/systems/run_save.gd:137）
- **关键算法/控制流**：31 个分支判断；调用 `_read`、`is_empty`、`mode_index`、`size`、`start_run`、`cancel_transient`、`apply`、`has`、`set`、`begin_chapter` 等 29 个
- **状态变化**：`message`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_remap`

- **位置**：`scripts/systems/run_save.gd:205`（静态函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`values`：Dictionary、`ids`：Dictionary
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 209 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`restore_impl`（scripts/systems/run_save.gd:143）
- **关键算法/控制流**：2 个分支判断；调用 `has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `checkpoint`

- **位置**：`scripts/systems/run_save.gd:210`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`rest`：bool（默认 `false`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`resume`（scripts/main.gd:1582）、`show_rest_panel`（scripts/main.gd:2139）
- **关键算法/控制流**：3 个分支判断；调用 `save`
- **状态变化**：`checkpoint_key`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `retire`

- **位置**：`scripts/systems/run_save.gd:216`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_run`（scripts/main.gd:774）、`show_ending`（scripts/main.gd:1307）、`on_player_died`（scripts/main.gd:2389）
- **关键算法/控制流**：3 个分支判断；调用 `file_exists`、`remove_absolute`、`globalize_path`
- **状态变化**：`checkpoint_key`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `digest`

- **位置**：`scripts/systems/run_save.gd:222`（静态函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`bytes`：PackedByteArray
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 225 行 `return context.finish().hex_encode()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`save_impl`（scripts/systems/run_save.gd:69）、`_read`（scripts/systems/run_save.gd:94）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`start`、`update`、`finish`、`hex_encode`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/runtime_budget.gd`

**系统归属**：系统层 ｜ **行数**：11 ｜ **函数**：1

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/runtime_budgets.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `value`

- **位置**：`scripts/systems/runtime_budget.gd:5`（静态函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`key`：String、`fallback`：int
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 11 行 `return maxi(1,int(data.get(key,fallback)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`apply_act_environment`（scripts/main.gd:2074）、`swarm_hard_cap_bonus`（scripts/systems/difficulty_curve.gd:109）、`death_echo`（scripts/systems/effects_system.gd:121）、`resolve`（scripts/systems/path_network.gd:87） 等 13 处
- **关键算法/控制流**：2 个分支判断；调用 `parse_string`、`get_file_as_string`、`maxi`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`、`tests/markers_v012.gd`、`tests/readability_perf_v010.gd`、`tests/readability_perf_v011.gd`

---

## `scripts/systems/runtime_diagnostics.gd`

**系统归属**：系统层 ｜ **行数**：69 ｜ **函数**：6

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/runtime_budget.gd`


### 函数清单

#### `note`

- **位置**：`scripts/systems/runtime_diagnostics.gd:18`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`kind`：String、`details`：Dictionary（默认 `{}`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`spawn_enemy`（scripts/main.gd:1967）、`enter_session`（scripts/systems/debug_director.gd:50）、`exit_session`（scripts/systems/debug_director.gd:72）、`jump_chapter`（scripts/systems/debug_director.gd:89） 等 21 处
- **关键算法/控制流**：5 个分支判断；调用 `get_ticks_msec`、`append`、`duplicate`、`trim_events`
- **状态变化**：`last_spawn_msec`、`spawn_window_msec`、`spawn_window_count`、`last_bulk_spawn_msec`、`last_transition_msec`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/features_v012.gd`、`tests/stability_v012.gd`

#### `trim_events`

- **位置**：`scripts/systems/runtime_diagnostics.gd:29`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`now`：int
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`note`（scripts/systems/runtime_diagnostics.gd:18）、`snapshot`（scripts/systems/runtime_diagnostics.gd:48）
- **关键算法/控制流**：1 个分支判断；调用 `is_empty`、`size`、`value`、`pop_front`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `mark`

- **位置**：`scripts/systems/runtime_diagnostics.gd:31`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`scope`：String、`start_usec`：int
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`_simulate`（scripts/main.gd:1746）、`save`（scripts/systems/run_save.gd:63）、`restore`（scripts/systems/run_save.gd:137）、`finish`（scripts/systems/runtime_diagnostics.gd:37）
- **关键算法/控制流**：3 个分支判断；调用 `has`、`append`、`get_ticks_usec`、`size`、`pop_front`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `finish`

- **位置**：`scripts/systems/runtime_diagnostics.gd:37`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`start_usec`：int、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`simulate`（scripts/main.gd:1741）、`on_player_died`（scripts/main.gd:2389）、`stage_cleared`（scripts/main.gd:2396）、`digest`（scripts/systems/run_save.gd:222）、`advance`（scripts/ui/dialogue_layer.gd:267） 等 7 处
- **关键算法/控制流**：3 个分支判断；调用 `get_ticks_usec`、`get_ticks_msec`、`mark`、`get_environment`、`get_physics_process_delta_time`、`snapshot`、`append`、`duplicate`、`size`、`value` 等 12 个
- **状态变化**：`physics_ms`、`last_heartbeat_msec`、`tick_count`、`enabled`、`sample_left`、`last_snapshot`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/shots.gd`

#### `snapshot`

- **位置**：`scripts/systems/runtime_diagnostics.gd:48`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 62 行 `return {"wall_msec":now,"FPS":Engine.get_frames_per_second(),"frame_ms":Performance.get_monitor(Performance.TIME_PROCESS`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`to_json`（scripts/systems/run_metrics.gd:292）、`save_impl`（scripts/systems/run_save.gd:69）、`finish`（scripts/systems/runtime_diagnostics.gd:37）、`export_report`（scripts/systems/runtime_diagnostics.gd:63）、`build_developer_rows`（scripts/ui/debug_sidebar.gd:436） 等 19 处
- **关键算法/控制流**：7 个分支判断；调用 `is_empty`、`pop_back`、`get_children`、`append`、`get_ticks_msec`、`trim_events`、`duplicate`、`sort`、`size`、`mini` 等 16 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/expansion.gd`、`tests/features_v012.gd`、`tests/features_v09.gd`

#### `export_report`

- **位置**：`scripts/systems/runtime_diagnostics.gd:63`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 69 行 `return ProjectSettings.globalize_path(path)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`execute`（scripts/systems/developer_tools.gd:24）
- **关键算法/控制流**：2 个分支判断；调用 `open`、`store_string`、`stringify`、`snapshot`、`globalize_path`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/scene_art.gd`

**系统归属**：系统层 ｜ **行数**：26 ｜ **函数**：5

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `region`

- **位置**：`scripts/systems/scene_art.gd:4`（静态函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `Texture2D`；函数体有 1 处 `return`：第 7 行 `return piece("regions",Vector2i(at%2,at/2),Vector2i(2,2))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）
- **关键算法/控制流**：1 个分支判断；调用 `find`、`piece`、`Vector2i`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `object`

- **位置**：`scripts/systems/scene_art.gd:8`（静态函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`row`：int、`state`：int
- **返回值**：声明为 `Texture2D`；函数体有 1 处 `return`：第 9 行 `return piece("field-objects",Vector2i(clampi(state,0,3),clampi(row,0,5)),Vector2i(4,6))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field`（scripts/systems/depth_view.gd:116）
- **关键算法/控制流**：0 个分支判断；调用 `piece`、`Vector2i`、`clampi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `piece`

- **位置**：`scripts/systems/scene_art.gd:10`（静态函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`name`：String、`at`：Vector2i、`layout`：Vector2i
- **返回值**：声明为 `Texture2D`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`region`（scripts/systems/scene_art.gd:4）、`object`（scripts/systems/scene_art.gd:8）、`prop`（scripts/systems/scene_art.gd:20）、`status`（scripts/systems/scene_art.gd:23）
- **关键算法/控制流**：2 个分支判断；调用 `has`、`exists`、`Vector2`、`get_width`、`get_height`、`new`、`Rect2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `prop`

- **位置**：`scripts/systems/scene_art.gd:20`（静态函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：int
- **返回值**：声明为 `Texture2D`；函数体有 1 处 `return`：第 21 行 `return piece("region-props",Vector2i(id%4,id/4),Vector2i(4,2))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_ground`（scripts/systems/depth_view.gd:19）
- **关键算法/控制流**：0 个分支判断；调用 `piece`、`Vector2i`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `status`

- **位置**：`scripts/systems/scene_art.gd:23`（静态函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `Texture2D`；函数体有 1 处 `return`：第 26 行 `return piece("status-icons",Vector2i(at%4,at/4),Vector2i(4,4))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `find`、`piece`、`Vector2i`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/scene_script.gd`

**系统归属**：系统层 ｜ **行数**：19 ｜ **函数**：2

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `normalize`

- **位置**：`scripts/systems/scene_script.gd:3`（静态函数，函数体 7 行）
- **用途**：过场与对话的纯数据工具：把章节文本切成对话层可播放的行，避免界面层解析数据。
- **参数**：`lines`：Array
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 10 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`joined`（scripts/systems/scene_script.gd:12）
- **关键算法/控制流**：3 个分支判断；调用 `append`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `joined`

- **位置**：`scripts/systems/scene_script.gd:12`（静态函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`lines`：Array
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 19 行 `return "\n".join(parts)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：3 个分支判断；调用 `normalize`、`append`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/spatial_grid.gd`

**系统归属**：系统层 ｜ **行数**：39 ｜ **函数**：5

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/runtime_budget.gd`


### 函数清单

#### `cell`

- **位置**：`scripts/systems/spatial_grid.gd:6`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`p`：Vector2
- **返回值**：声明为 `Vector2i`；函数体有 1 处 `return`：第 7 行 `return Vector2i(floori(p.x / cell_size), floori(p.y / cell_size))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`validate_targets`（scripts/systems/campaign_world.gd:60）、`waypoint`（scripts/systems/path_network.gd:73）、`rebuild`（scripts/systems/spatial_grid.gd:8）、`query_rect`（scripts/systems/spatial_grid.gd:15） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `Vector2i`、`floori`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `rebuild`

- **位置**：`scripts/systems/spatial_grid.gd:8`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`actors`：Array
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`clear_combat_enemies`（scripts/main.gd:1627）、`_simulate`（scripts/main.gd:1746）、`tick`（scripts/systems/reaction_system.gd:58）、`restore_impl`（scripts/systems/run_save.gd:143） 等 16 处
- **关键算法/控制流**：3 个分支判断；调用 `clear`、`is_instance_valid`、`cell`、`has`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/difficulty.gd`、`tests/expansion.gd`、`tests/features_v010.gd`、`tests/features_v012.gd`

#### `query_rect`

- **位置**：`scripts/systems/spatial_grid.gd:15`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`bounds`：Rect2
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 24 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/systems/combat_system.gd:116）、`query_circle`（scripts/systems/spatial_grid.gd:25）
- **关键算法/控制流**：4 个分支判断；调用 `cell`、`get`、`Vector2i`、`is_instance_valid`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `query_circle`

- **位置**：`scripts/systems/spatial_grid.gd:25`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`p`：Vector2、`radius`：float
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 27 行 `return candidates.filter(func(actor): return p.distance_squared_to(actor.position) <= radius * radius)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/systems/expedition_system.gd:39）、`tick`（scripts/systems/reaction_system.gd:58）、`separation`（scripts/systems/spatial_grid.gd:28）、`run`（tests/features_v012.gd:14）、`run`（tests/smoke.gd:15）
- **关键算法/控制流**：0 个分支判断；调用 `query_rect`、`Rect2`、`filter`、`distance_squared_to`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v012.gd`、`tests/smoke.gd`

#### `separation`

- **位置**：`scripts/systems/spatial_grid.gd:28`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`actor`：Node2D
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 39 行 `return force.limit_length(1.5)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）
- **关键算法/控制流**：3 个分支判断；调用 `query_circle`、`length`、`get_instance_id`、`limit_length`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/spawn_director.gd`

**系统归属**：系统层 ｜ **行数**：253 ｜ **函数**：18

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/difficulty.json`、`data/spawns.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `combos_available`

- **位置**：`scripts/systems/spawn_director.gd:9`（成员函数，函数体 6 行）
- **用途**：出怪组合（C37）：按章节序号/轮次解锁模板，模板只改“出什么”，预算与安全出生仍然照旧。
- **参数**：`world`：Node
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 15 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`pick_combo`（scripts/systems/spawn_director.gd:17）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：2 个分支判断；调用 `pressure_index`、`get`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `pick_combo`

- **位置**：`scripts/systems/spawn_director.gd:17`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `Dictionary`；函数体有 3 处 `return`：第 20 行 `return {}`；第 28 行 `return combo`；第 29 行 `return pool[pool.size() - 1]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_kind`（scripts/systems/spawn_director.gd:56）
- **关键算法/控制流**：4 个分支判断；调用 `combos_available`、`is_empty`、`maxi`、`get`、`randi_range`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `apply_elite_aura`

- **位置**：`scripts/systems/spawn_director.gd:36`（成员函数，函数体 18 行）
- **用途**：精英协同（C37）：精英给附近敌人小幅加速/增伤，逼迫玩家先处理精英，而不是无脑绕圈。  v0.6.0 修正：`aura_damage` 从 C37 起就被写入，但**全项目从来没有读取点**—— data/spawns.json 里声明的 +8% 增伤一直是死数据。现在由 EnemyBase.hit_contact() 读取并乘进接触伤害，精英的"协同"才真的同时包含速度与伤害两条。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 39 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：7 个分支判断；调用 `get`、`is_empty`、`distance_to`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `choose_kind`

- **位置**：`scripts/systems/spawn_director.gd:56`（成员函数，函数体 40 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `String`；函数体有 3 处 `return`：第 85 行 `return ""`；第 93 行 `return ""`；第 96 行 `return str(pool[world.rng.randi_range(0, pool.size() - 1)])`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：4 个分支判断；调用 `current`、`duplicate`、`pick_combo`、`is_empty`、`get`、`filter`、`warmup_seconds`、`size`、`quota_allows`、`can_afford` 等 11 个
- **状态变化**：`last_block`、`last_combo`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `position_for`

- **位置**：`scripts/systems/spawn_director.gd:97`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`radius`：float
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 112 行 `return best`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`spawn_director_batch`（scripts/main.gd:2012）、`run`（tests/smoke.gd:15）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：4 个分支判断；调用 `randi_range`、`Vector2`、`randf_range`、`distance_to`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/smoke.gd`、`tests/v040.gd`

#### `warmup_seconds`

- **位置**：`scripts/systems/spawn_director.gd:115`（成员函数，函数体 2 行）
- **用途**：幕首热身时长：数据可调，缺省 4 秒。取不到导演数据时返回 0（不热身）。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 117 行 `return maxf(0.0, value)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_kind`（scripts/systems/spawn_director.gd:56）
- **关键算法/控制流**：0 个分支判断；调用 `get`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `threat_budget`

- **位置**：`scripts/systems/spawn_director.gd:127`（成员函数，函数体 9 行）
- **用途**：威胁预算：决定"场上同时能有多少敌人"。这是后期压力的主旋钮。  三层来历，缺一层都会退化成"后期只变肉不变难"： v0.4.0 用 director.index，长夜纪事恒为 0 → 首章与终章同屏上限一样； v0.4.1 改用 pressure_index()（按章节在路线里的位置），但那只是 per_index=2 的线性项； v0.6.0 把线性项交给 data/difficulty.json 的 chapter_curve.budget（可表格化、可断言）， 再乘上幕内峰谷与涌潮。同时**cap 仍然生效**：预算是"能花多少"， cap 是"屏幕上最多几只"，两者必须同时满足。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 131 行 `return 12.0 + legacy_index * 7.0 + minf(world.director.elapsed * 0.18, 16.0) + minf(world.director.cycle * 3.0, 12.0)`；第 136 行 `return base`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`sample`（scripts/systems/run_metrics.gd:205）、`snapshot`（scripts/systems/run_metrics.gd:246）、`can_afford`（scripts/systems/spawn_director.gd:138）、`swarm_budget`（scripts/systems/spawn_director.gd:197）、`run`（tests/pacing.gd:145）
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`minf`、`budget_multiplier`、`route_position`、`maxf`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/pacing.gd`

#### `can_afford`

- **位置**：`scripts/systems/spawn_director.gd:138`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`kind`：String
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 141 行 `return swarm_spent(world) + cost_of(kind) <= swarm_budget(world)`；第 145 行 `return spent + cost_of(kind) <= threat_budget(world)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/summoner.gd:4）、`show_rest_panel`（scripts/main.gd:2139）、`choose_rest`（scripts/main.gd:2229）、`apply`（scripts/systems/rest_system.gd:36）、`choose_kind`（scripts/systems/spawn_director.gd:56） 等 6 处
- **关键算法/控制流**：3 个分支判断；调用 `role_of`、`swarm_spent`、`cost_of`、`swarm_budget`、`threat_budget`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v09.gd`

#### `cost_of`

- **位置**：`scripts/systems/spawn_director.gd:151`（成员函数，函数体 1 行）
- **用途**：威胁成本：表里没有的 kind 回落到 1.0，而不是抛 KeyError。 `charger` 就是这种情况——它在 COSTS 里没有条目，但脚本存在且可被 summoner 之外的路径生成。
- **参数**：`kind`：String
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 152 行 `return float(COSTS.get(kind, 1.0))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`can_afford`（scripts/systems/spawn_director.gd:138）、`swarm_spent`（scripts/systems/spawn_director.gd:210）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `role_of`

- **位置**：`scripts/systems/spawn_director.gd:156`（成员函数，函数体 7 行）
- **用途**：角色分工。数据来自 data/spawns.json → roles.assign；缺数据时回落到「按成本二分」 ——只用 COSTS 也能得出合理分组，保证没有 spawns.json 时行为不变。
- **参数**：`world`：Node、`kind`：String
- **返回值**：声明为 `String`；函数体有 3 处 `return`：第 159 行 `return str(assign[kind])`；第 162 行 `return "swarm"`；第 163 行 `return "heavy"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`can_afford`（scripts/systems/spawn_director.gd:138）、`role_counts`（scripts/systems/spawn_director.gd:175）、`quota_allows`（scripts/systems/spawn_director.gd:189）、`swarm_spent`（scripts/systems/spawn_director.gd:210）、`batch_size`（scripts/systems/spawn_director.gd:221）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`has`、`swarm_kinds`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `role_quota`

- **位置**：`scripts/systems/spawn_director.gd:166`（成员函数，函数体 6 行）
- **用途**：某一角色的同屏配额（按章节位置）。返回 0 表示**不设配额**（由 `quota_allows` 显式放行）。
- **参数**：`world`：Node、`role`：String
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 170 行 `return 0`；第 172 行 `return maxi(0, int(list[clampi(position - 1, 0, list.size() - 1)]))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`quota_allows`（scripts/systems/spawn_director.gd:189）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`is_empty`、`route_position`、`is_chronicle`、`maxi`、`clampi`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `role_counts`

- **位置**：`scripts/systems/spawn_director.gd:175`（成员函数，函数体 7 行）
- **用途**：场上各角色的存活数。一次遍历，O(n)。
- **参数**：`world`：Node
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 182 行 `return counts`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`threat_count`（scripts/main.gd:82）、`quota_allows`（scripts/systems/spawn_director.gd:189）
- **关键算法/控制流**：2 个分支判断；调用 `role_of`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `quota_allows`

- **位置**：`scripts/systems/spawn_director.gd:189`（成员函数，函数体 5 行）
- **用途**：配额闸门：**只约束威胁类角色**，swarm 不占配额（配额 0 = 不设限）。  为什么 swarm 不设配额：它的规模由 swarm 预算决定，而预算已经随章节曲线增长—— 再加一道固定配额，等于用一个常数去卡一条曲线，后期会先把小怪卡死， 那正是"怪潮加不上去"的老问题换了个位置复发。
- **参数**：`world`：Node、`kind`：String
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 193 行 `return true`；第 194 行 `return int(role_counts(world).get(role, 0)) < quota`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_kind`（scripts/systems/spawn_director.gd:56）
- **关键算法/控制流**：1 个分支判断；调用 `role_of`、`role_quota`、`role_counts`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `swarm_budget`

- **位置**：`scripts/systems/spawn_director.gd:197`（成员函数，函数体 11 行）
- **用途**：swarm 预算：base × 章节曲线 × 幕内峰谷 × 涌潮。与威胁预算同源同形，只是池子分开。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 200 行 `return threat_budget(world)`；第 208 行 `return base`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`can_afford`（scripts/systems/spawn_director.gd:138）
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`threat_budget`、`swarm_budget_base`、`curve_at`、`route_position`、`act_profile`、`maxf`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `swarm_spent`

- **位置**：`scripts/systems/spawn_director.gd:210`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 217 行 `return spent`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`can_afford`（scripts/systems/spawn_director.gd:138）
- **关键算法/控制流**：3 个分支判断；调用 `role_of`、`cost_of`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `batch_size`

- **位置**：`scripts/systems/spawn_director.gd:221`（成员函数，函数体 12 行）
- **用途**：一次出怪机会应该放几只。威胁单位恒为 1（每条预警都要能被单独读到）； swarm 角色在后期成群入场，从**同一条边**进来，形成压迫站位而不是四面均匀刷新。
- **参数**：`world`：Node、`kind`：String
- **返回值**：声明为 `int`；函数体有 5 处 `return`：第 224 行 `return 1`；第 227 行 `return 1`；第 229 行 `return 1`；第 232 行 `return 1` 等 5 处
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_director_batch`（scripts/main.gd:2012）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`is_empty`、`route_position`、`is_chronicle`、`bool`、`role_of`、`maxi`、`clampi`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `squad_spread`

- **位置**：`scripts/systems/spawn_director.gd:235`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 236 行 `return maxf(0.0, float(world.data.spawns.get("squads", {}).get("spread", 0.0)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_director_batch`（scripts/main.gd:2012）
- **关键算法/控制流**：0 个分支判断；调用 `maxf`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `squad_offsets`

- **位置**：`scripts/systems/spawn_director.gd:242`（成员函数，函数体 7 行）
- **用途**：同一条边上的小队成员偏移：沿出生边排列，不是随机散布—— 队形协同要"看起来像一队"，随机散布会读成"同时刷了几只"。  边与轴向由 `position_for` 决定，所以这里只给一个沿边的标量偏移，由主控制器施加。
- **参数**：`count`：int、`spread`：float
- **返回值**：声明为 `Array`；函数体有 2 处 `return`：第 245 行 `return [0.0]`；第 249 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_director_batch`（scripts/main.gd:2012）
- **关键算法/控制流**：2 个分支判断；调用 `append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/stage_director.gd`

**系统归属**：系统层 ｜ **行数**：487 ｜ **函数**：41

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/difficulty.json`

**依赖的脚本**：`scripts/systems/difficulty_curve.gd`

**声明的信号**：`boss_requested`（第 13 行）、`elite_requested`（第 14 行）、`wave_requested`（第 15 行）、`event_requested`（第 16 行）、`act_started`（第 18 行）、`act_finished`（第 20 行）、`mission_finished`（第 21 行）、`mission_failed`（第 22 行）、`surge_warning`（第 25 行）


### 函数清单

#### `setup`

- **位置**：`scripts/systems/stage_director.gd:72`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`stage_data`：Array
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`stages`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `is_chronicle`

- **位置**：`scripts/systems/stage_director.gd:75`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 76 行 `return not mission.is_empty()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hard_enemy_cap`（scripts/main.gd:71）、`health_gate_active`（scripts/main.gd:426）、`pressure_index`（scripts/main.gd:1174）、`restart_chapter`（scripts/main.gd:1224）、`enemy_focus`（scripts/main.gd:1915） 等 41 处
- **关键算法/控制流**：0 个分支判断；调用 `is_empty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`、`tests/interwoven.gd`、`tests/metrics.gd`、`tests/pacing.gd`

#### `set_mission`

- **位置**：`scripts/systems/stage_director.gd:79`（成员函数，函数体 2 行）
- **用途**：章节任务：{kind, duration, kills, cap, pool, acts, warden_kind, beacon..., target, ally, hazard, events}
- **参数**：`source`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_run`（scripts/main.gd:774）、`begin_chapter`（scripts/main.gd:835）、`run_combat_action`（scripts/systems/debug_director.gd:159）、`run`（tests/field.gd:99）、`run`（tests/story.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 `duplicate`、`reset_stage`
- **状态变化**：`mission`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/field.gd`、`tests/story.gd`

#### `acts`

- **位置**：`scripts/systems/stage_director.gd:86`（成员函数，函数体 4 行）
- **用途**：幕列表。没有声明 acts 的章节退化为"整章一幕"，旧三幕与旧数据继续可用。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 2 处 `return`：第 89 行 `return list`；第 90 行 `return [{}]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`act_after_lines`（scripts/main.gd:2172）、`act_after_variants`（scripts/main.gd:2183）、`act_count`（scripts/systems/stage_director.gd:92）、`current_act`（scripts/systems/stage_director.gd:98）、`_enter_act`（scripts/systems/stage_director.gd:122） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `get`、`is_empty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`

#### `act_count`

- **位置**：`scripts/systems/stage_director.gd:92`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 93 行 `return acts().size()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure_finale`（scripts/actors/enemies/chapter_boss.gd:48）、`show_rest_panel`（scripts/main.gd:2139）、`setup_act`（scripts/systems/campaign_world.gd:33）、`execute`（scripts/systems/developer_tools.gd:24）、`is_final_act`（scripts/systems/stage_director.gd:95） 等 12 处
- **关键算法/控制流**：0 个分支判断；调用 `acts`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/difficulty.gd`、`tests/metrics_probe.gd`、`tests/pacing.gd`

#### `is_final_act`

- **位置**：`scripts/systems/stage_director.gd:95`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 96 行 `return act_index >= act_count() - 1`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`next_act`（scripts/systems/stage_director.gd:152）、`finish_act`（scripts/systems/stage_director.gd:163）
- **关键算法/控制流**：0 个分支判断；调用 `act_count`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `current_act`

- **位置**：`scripts/systems/stage_director.gd:98`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 100 行 `return list[clampi(act_index, 0, list.size() - 1)]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_act_environment`（scripts/main.gd:2074）、`spawn_boss`（scripts/main.gd:2297）、`restore_impl`（scripts/systems/run_save.gd:143）、`act_value`（scripts/systems/stage_director.gd:103）、`has_warden`（scripts/systems/stage_director.gd:313） 等 8 处
- **关键算法/控制流**：0 个分支判断；调用 `acts`、`clampi`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/pacing.gd`

#### `act_value`

- **位置**：`scripts/systems/stage_director.gd:103`（成员函数，函数体 4 行）
- **用途**：当前幕的取参优先级：幕 → 章节 mission → 缺省值。
- **参数**：`key`：String、`fallback`：Variant
- **返回值**：声明为 `Variant`；函数体有 2 处 `return`：第 106 行 `return act[key]`；第 107 行 `return mission.get(key, fallback)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_boss`（scripts/main.gd:2297）、`current_events`（scripts/systems/stage_director.gd:109）、`act_kind`（scripts/systems/stage_director.gd:114）、`current`（scripts/systems/stage_director.gd:183）、`chronicle_tick`（scripts/systems/stage_director.gd:271） 等 13 处
- **关键算法/控制流**：1 个分支判断；调用 `current_act`、`has`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/story.gd`

#### `current_events`

- **位置**：`scripts/systems/stage_director.gd:109`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 111 行 `return list if list is Array else []`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chronicle_tick`（scripts/systems/stage_director.gd:271）
- **关键算法/控制流**：0 个分支判断；调用 `act_value`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `act_kind`

- **位置**：`scripts/systems/stage_director.gd:114`（成员函数，函数体 1 行）
- **用途**：幕的说明（含目标类型、时长、场地机关），供说明层与 HUD 使用。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 115 行 `return str(act_value("kind", mission.get("kind", "survive")))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`objective_met`（scripts/systems/stage_director.gd:322）、`objective_text`（scripts/systems/stage_director.gd:380）、`progress_text`（scripts/systems/stage_director.gd:401）、`finish_chapter`（tests/achievements.gd:427） 等 11 处
- **关键算法/控制流**：0 个分支判断；调用 `act_value`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_flow_v08.gd`、`tests/field.gd`、`tests/metrics_probe.gd`

#### `_enter_act`

- **位置**：`scripts/systems/stage_director.gd:122`（成员函数，函数体 27 行）
- **用途**：进入第 index 幕：重置该幕的目标计数、敌群修正与事件进度。  第一幕同样会发 act_started —— 场地主题与角色增益的装配挂在这个信号上， 如果第一幕不发，本幕就永远是上一章留下的环境。提示文字由主控制器决定是否显示 （第一幕交给章节卡与机制说明，不叠提示）。
- **参数**：`next_index`：int、`_silent`：bool（默认 `false`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`execute`（scripts/systems/developer_tools.gd:24）、`next_act`（scripts/systems/stage_director.gd:152）、`reset_stage`（scripts/systems/stage_director.gd:225）、`run`（tests/dialogue_ui.gd:131）、`run`（tests/hud_regression.gd:30）
- **关键算法/控制流**：5 个分支判断；调用 `acts`、`clampi`、`size`、`clear`、`get`、`append`、`emit`
- **状态变化**：`act_index`、`act_elapsed`、`kills`、`spawn_timer`、`boss_active`、`elite_spawned`、`event_index`、`target_down`、`act_interval`、`act_name`、`act_brief`、`act_extra_elites`、`surge_warned`、`surge`、`extra_elites`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/dialogue_ui.gd`、`tests/hud_regression.gd`、`tests/metrics_probe.gd`

#### `next_act`

- **位置**：`scripts/systems/stage_director.gd:152`（成员函数，函数体 8 行）
- **用途**：主控制器在休整结束后调用：进入下一幕；已经是最后一幕就结束章节。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 154 行 `return false`；第 157 行 `return false`；第 160 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_rest`（scripts/main.gd:2229）、`measure_acts`（tests/difficulty.gd:754）、`measure_density`（tests/ttk.gd:310）
- **关键算法/控制流**：2 个分支判断；调用 `is_chronicle`、`is_final_act`、`finish_mission`、`_enter_act`
- **状态变化**：`phase`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/metrics_probe.gd`、`tests/ttk.gd`

#### `finish_act`

- **位置**：`scripts/systems/stage_director.gd:163`（成员函数，函数体 7 行）
- **用途**：当前幕达成：非最终幕停在 act_clear 等休整；最终幕直接结算。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 165 行 `return`；第 168 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chronicle_tick`（scripts/systems/stage_director.gd:271）、`mark_target_down`（scripts/systems/stage_director.gd:337）、`mark_warden_down`（scripts/systems/stage_director.gd:348）
- **关键算法/控制流**：2 个分支判断；调用 `is_final_act`、`finish_mission`、`emit`
- **状态变化**：`phase`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `act_text`

- **位置**：`scripts/systems/stage_director.gd:173`（成员函数，函数体 3 行）
- **用途**：HUD 用：当前幕。旧三幕没有幕数据，返回空串。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 175 行 `return ""`；第 176 行 `return "第 %d/%d 幕 · %s" % [act_index + 1, act_count(), act_name]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/acts.gd:123）、`run`（tests/pacing.gd:145）
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`act_count`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/pacing.gd`

#### `act_brief_text`

- **位置**：`scripts/systems/stage_director.gd:178`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 179 行 `return act_brief`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `current`

- **位置**：`scripts/systems/stage_director.gd:183`（成员函数，函数体 28 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 185 行 `return legacy_stage()`；第 211 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`tick`（scripts/actors/enemies/summoner.gd:4）、`begin_stage`（scripts/main.gd:1545）、`_simulate`（scripts/main.gd:1746） 等 35 处
- **关键算法/控制流**：6 个分支判断；调用 `is_empty`、`legacy_stage`、`act_value`、`duplicate`、`append`、`erase`、`get`、`act_count`、`objective_text`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/completion_v010.gd`、`tests/debug.gd`、`tests/expansion.gd`、`tests/pacing.gd`

#### `legacy_stage`

- **位置**：`scripts/systems/stage_director.gd:213`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 215 行 `return {}`；第 223 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`current`（scripts/systems/stage_director.gd:183）
- **关键算法/控制流**：3 个分支判断；调用 `is_empty`、`clampi`、`size`、`duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `reset_stage`

- **位置**：`scripts/systems/stage_director.gd:225`（成员函数，函数体 22 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`next_index`：int
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`begin_stage`（scripts/main.gd:1545）、`set_mission`（scripts/systems/stage_director.gd:79）、`pressure_run`（tests/field.gd:545）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`is_chronicle`、`clear`、`_enter_act`
- **状态变化**：`index`、`elapsed`、`spawn_timer`、`boss_active`、`elite_spawned`、`phase`、`event_index`、`target_down`、`extra_elites`、`act_index`、`act_elapsed`、`act_interval`、`act_name`、`act_brief`、`act_extra_elites`、`surge_warned`、`surge`、`kills`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/field.gd`

#### `tick`

- **位置**：`scripts/systems/stage_director.gd:251`（成员函数，函数体 18 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `bool`；函数体有 4 处 `return`：第 256 行 `return chronicle_tick()`；第 264 行 `return false`；第 268 行 `return true`；第 269 行 `return false`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：5 个分支判断；调用 `is_chronicle`、`chronicle_tick`、`current`、`emit`、`maxf`
- **状态变化**：`elapsed`、`spawn_timer`、`act_elapsed`、`elite_spawned`、`boss_active`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `chronicle_tick`

- **位置**：`scripts/systems/stage_director.gd:271`（成员函数，函数体 39 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 4 处 `return`：第 290 行 `return false`；第 300 行 `return false`；第 309 行 `return true`；第 310 行 `return false`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`tick`（scripts/systems/stage_director.gd:251）、`finish_chapter`（tests/achievements.gd:427）、`force_meet_act`（tests/acts.gd:109）、`run`（tests/acts.gd:123） 等 17 处
- **关键算法/控制流**：10 个分支判断；调用 `surge_state`、`emit`、`current_events`、`size`、`get`、`act_value`、`extra_elites`、`route_position`、`maxi`、`objective_met` 等 15 个
- **状态变化**：`surge`、`surge_warned`、`event_index`、`elite_spawned`、`boss_active`、`spawn_timer`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/difficulty.gd`

#### `has_warden`

- **位置**：`scripts/systems/stage_director.gd:313`（成员函数，函数体 5 行）
- **用途**：本章（或当前幕）是否声明了守卫。声明了守卫就必须打到守卫倒下。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 315 行 `return false`；第 318 行 `return str(current_act().get("warden_kind", "none")) != "none"`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chronicle_tick`（scripts/systems/stage_director.gd:271）、`mark_target_down`（scripts/systems/stage_director.gd:337）、`run`（tests/acts.gd:123）、`run`（tests/campaign_flow_v08.gd:12）、`run`（tests/pacing.gd:145）
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`current_act`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/campaign_flow_v08.gd`、`tests/pacing.gd`

#### `objective_met`

- **位置**：`scripts/systems/stage_director.gd:322`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 5 处 `return`：第 325 行 `return elapsed >= float(current().duration) and kills >= int(current().kills)`；第 328 行 `return kills >= int(act_value("kills", 0))`；第 330 行 `return act_elapsed >= float(act_value("duration", 0.0))`；第 332 行 `return target_down` 等 5 处
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chronicle_tick`（scripts/systems/stage_director.gd:271）、`mark_target_down`（scripts/systems/stage_director.gd:337）
- **关键算法/控制流**：3 个分支判断；调用 `is_valid`、`call`、`is_chronicle`、`current`、`act_kind`、`act_value`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `mark_target_down`

- **位置**：`scripts/systems/stage_director.gd:337`（成员函数，函数体 8 行）
- **用途**：决斗目标倒下（由主脚本在敌人死亡时调用）。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 340 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_enemy_died`（scripts/main.gd:2344）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`finish_chapter`（tests/achievements.gd:427）、`run`（tests/campaign_flow_v08.gd:12）、`clear_chapter_now`（tests/field.gd:67） 等 8 处
- **关键算法/控制流**：3 个分支判断；调用 `is_chronicle`、`objective_met`、`has_warden`、`finish_act`、`emit`
- **状态变化**：`target_down`、`boss_active`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_flow_v08.gd`、`tests/field.gd`、`tests/metrics_probe.gd`

#### `mark_warden_down`

- **位置**：`scripts/systems/stage_director.gd:348`（成员函数，函数体 3 行）
- **用途**：守卫倒下（旧战役与长夜纪事共用）。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_enemy_died`（scripts/main.gd:2344）
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`finish_act`
- **状态变化**：`boss_active`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `finish_mission`

- **位置**：`scripts/systems/stage_director.gd:353`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 355 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`next_act`（scripts/systems/stage_director.gd:152）、`finish_act`（scripts/systems/stage_director.gd:163）、`run`（tests/runtime_freeze.gd:63）
- **关键算法/控制流**：1 个分支判断；调用 `emit`
- **状态变化**：`phase`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/pacing.gd`、`tests/runtime_freeze.gd`

#### `fail_mission`

- **位置**：`scripts/systems/stage_director.gd:359`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`reason`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 361 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `emit`
- **状态变化**：`phase`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `kill_target`

- **位置**：`scripts/systems/stage_director.gd:373`（成员函数，函数体 1 行）
- **用途**：本幕的击杀要求。**0 表示「本幕没有击杀要求」**，不是一个"要击败 0 只"的目标。  这个读法由 objective_met() 自己印证：`kills >= 0` 恒真，所以 0 只可能是"没有这条要求"。 数据里 lan_1_gate 的第 3、6 幕就是这么写的——纯生存幕，只要求活满时长。  为什么必须单独有这个口径（2026-09-29 实机截图）：把 0 当普通数值塞进格式化字符串， 会印出「坚持 300 秒 · 击败 0 只 · 167/300 秒 · 185/0 只」。分母为 0 在玩家看来 不是"无要求"，是一个坏掉的数字——而"击败 0 只"读起来甚至像"一个都别杀"。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 374 行 `return maxi(0, int(act_value("kills", 0)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`needs_kills`（scripts/systems/stage_director.gd:377）、`objective_text`（scripts/systems/stage_director.gd:380）、`progress_text`（scripts/systems/stage_director.gd:401）
- **关键算法/控制流**：0 个分支判断；调用 `maxi`、`act_value`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `needs_kills`

- **位置**：`scripts/systems/stage_director.gd:377`（成员函数，函数体 1 行）
- **用途**：本幕是否要求击杀。HUD 与文案都走它，避免各处自己解释 0 的含义。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 378 行 `return kill_target() > 0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`objective_text`（scripts/systems/stage_director.gd:380）、`progress_text`（scripts/systems/stage_director.gd:401）
- **关键算法/控制流**：0 个分支判断；调用 `kill_target`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `objective_text`

- **位置**：`scripts/systems/stage_director.gd:380`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 7 处 `return`：第 382 行 `return str(current().get("goal", ""))`；第 388 行 `return "肃清：清空场上敌人"`；第 389 行 `return "肃清：击败 %d 只敌人" % kill_target()`；第 391 行 `return "守灯：守住%s %d 秒" % [str(mission.get("beacon_name", "灯芯")), int(act_value("duration", 0.0))]` 等 7 处
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`chapter_cleared`（scripts/main.gd:1235）、`show_build`（scripts/main.gd:2539）、`objective_line`（scripts/main.gd:2632）、`current`（scripts/systems/stage_director.gd:183） 等 6 处
- **关键算法/控制流**：4 个分支判断；调用 `is_chronicle`、`current`、`get`、`act_kind`、`needs_kills`、`kill_target`、`act_value`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `progress_text`

- **位置**：`scripts/systems/stage_director.gd:401`（成员函数，函数体 23 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 8 处 `return`：第 408 行 `return "时间 %d/%d 秒 · 击杀 %d" % [elapsed, int(stage.get("duration", 0.0)), kills]`；第 409 行 `return "时间 %d/%d 秒 · 击败 %d/%d" % [elapsed, int(stage.duration), kills, stage_target]`；第 412 行 `return "%d/%d 秒 · 击杀 %d" % [int(act_elapsed), int(act_value("duration", 0.0)), kills]`；第 415 行 `return "时间 %d 秒 · 击杀 %d" % [int(act_elapsed), kills]` 等 8 处
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`objective_line`（scripts/main.gd:2632）、`build_row`（scripts/ui/achievement_page.gd:156）、`refresh`（scripts/ui/hud_layer.gd:178）、`run`（tests/achievements.gd:20）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：5 个分支判断；调用 `is_chronicle`、`current`、`maxi`、`get`、`act_kind`、`act_value`、`needs_kills`、`kill_target`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/dialogue_ui.gd`

#### `warden_requested`

- **位置**：`scripts/systems/stage_director.gd:426`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 427 行 `return boss_active`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/acts.gd:123）、`run`（tests/pacing.gd:145）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/pacing.gd`

#### `windup_cap`

- **位置**：`scripts/systems/stage_director.gd:438`（成员函数，函数体 3 行）
- **用途**：章节在路线里的位置（1 起）。这是难度曲线唯一认可的"进度"口径。  v0.5.0 有两套口径互相打架：`index` 会被分支章节复用（lan_4_together 与 lan_4_alone 都是 4）， 而 `main.pressure_index()` 用的是 `story.order.find(id) % 7`——后者依赖"每条路线恰好 7 章且连续存放"， 一旦某条路线加到第 8 章就会静默错位。这里改成直接按路线的 start 链走一遍， 位置由剧情图自己决定，不再依赖文件顺序。 并发蓄力上限的唯一入口。**进度口径与章节曲线不同**，所以不共用 route_position()： 纪事按章节位置走曲线，旧三幕/猎场/无尽按**幕序号**走它们原有的阶梯（2/3/4）。 分开的理由写在 difficulty_curve.legacy_windup_cap() 的注释里（事故 BAL-013）。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 440 行 `return curve.windup_cap(route_position(), difficulty)`；第 441 行 `return curve.legacy_windup_cap(index)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`can_begin_attack`（scripts/main.gd:1921）、`run`（tests/difficulty.gd:52）、`run`（tests/metrics.gd:58）
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`route_position`、`legacy_windup_cap`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/metrics.gd`

#### `route_position`

- **位置**：`scripts/systems/stage_director.gd:444`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 449 行 `return 1`；第 450 行 `return clampi(story_position, 1, curve.positions())`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`pressure_index`（scripts/main.gd:1174）、`threat_budget`（scripts/systems/spawn_director.gd:127）、`role_quota`（scripts/systems/spawn_director.gd:166）、`swarm_budget`（scripts/systems/spawn_director.gd:197）、`batch_size`（scripts/systems/spawn_director.gd:221） 等 11 处
- **关键算法/控制流**：1 个分支判断；调用 `is_chronicle`、`clampi`、`positions`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `hp_scale`

- **位置**：`scripts/systems/stage_director.gd:456`（成员函数，函数体 1 行）
- **用途**：敌人生命倍率：难度基线 × 无尽轮次 × 难度曲线（跨章成长 + 幕内峰谷）。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 457 行 `return float(MODES[difficulty].hp) * (1.0 + cycle * 0.28) * curve_hp()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`run`（tests/expansion.gd:15）
- **关键算法/控制流**：0 个分支判断；调用 `curve_hp`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/expansion.gd`

#### `damage_scale`

- **位置**：`scripts/systems/stage_director.gd:460`（成员函数，函数体 1 行）
- **用途**：敌人伤害倍率：同上。v0.5.0 这里缺的正是曲线项 —— 于是第 7 章和第 1 章的敌人打人一样疼。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 461 行 `return float(MODES[difficulty].damage) * (1.0 + cycle * 0.12) * curve_damage()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`tick`（scripts/systems/encounter_system.gd:8）、`_tick_hazards`（scripts/systems/terrain.gd:223）、`run`（tests/expansion.gd:15）
- **关键算法/控制流**：0 个分支判断；调用 `curve_damage`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/expansion.gd`

#### `curve_active`

- **位置**：`scripts/systems/stage_director.gd:465`（成员函数，函数体 1 行）
- **用途**：曲线项只对长夜纪事生效：旧三幕/猎场/无尽有自己的 stage.scale 阶梯， 再叠一层章节曲线是重复计账，也会改掉 v0.5.0 已验证的手感（AGENTS：新增规则不得破坏旧模式）。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 466 行 `return is_chronicle()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`curve_hp`（scripts/systems/stage_director.gd:468）、`curve_damage`（scripts/systems/stage_director.gd:473）
- **关键算法/控制流**：0 个分支判断；调用 `is_chronicle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `curve_hp`

- **位置**：`scripts/systems/stage_director.gd:468`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 470 行 `return 1.0`；第 471 行 `return curve.enemy_hp_multiplier(route_position(), act_index, difficulty)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`hp_scale`（scripts/systems/stage_director.gd:456）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：1 个分支判断；调用 `curve_active`、`enemy_hp_multiplier`、`route_position`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `curve_damage`

- **位置**：`scripts/systems/stage_director.gd:473`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 475 行 `return 1.0`；第 476 行 `return curve.enemy_damage_multiplier(route_position(), act_index, difficulty)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`damage_scale`（scripts/systems/stage_director.gd:460）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：1 个分支判断；调用 `curve_active`、`enemy_damage_multiplier`、`route_position`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `mission_hp_scale`

- **位置**：`scripts/systems/stage_director.gd:479`（成员函数，函数体 1 行）
- **用途**：章节里的敌人生命/伤害修正与难度倍率相乘；旧战役修正为 1.0。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 480 行 `return float(act_value("enemy_hp", 1.0)) if is_chronicle() else 1.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）
- **关键算法/控制流**：0 个分支判断；调用 `act_value`、`is_chronicle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `mission_damage_scale`

- **位置**：`scripts/systems/stage_director.gd:482`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 483 行 `return float(act_value("enemy_damage", 1.0)) if is_chronicle() else 1.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）
- **关键算法/控制流**：0 个分支判断；调用 `act_value`、`is_chronicle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `pressure_value`

- **位置**：`scripts/systems/stage_director.gd:486`（成员函数，函数体 1 行）
- **用途**：HUD 与报告用：当前这一刻的综合压力（1.0 = 第一章第 1 幕的中性水平）。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 487 行 `return curve.budget_multiplier(route_position(), act_index, difficulty) * maxf(0.3, float(surge.get("budget", 1.0)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `budget_multiplier`、`route_position`、`maxf`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/story_archive.gd`

**系统归属**：系统层 ｜ **行数**：88 ｜ **函数**：7

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/player_storage.gd`


### 函数清单

#### `_init`

- **位置**：`scripts/systems/story_archive.gd:16`（成员函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`path`：String（默认 `""`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：9 个分支判断；调用 `path`、`new`、`get_value`、`size`、`append`、`bool`、`maxi`
- **状态变化**：`save_path`、`victories`、`best_cycle`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `remember`

- **位置**：`scripts/systems/story_archive.gd:34`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 36 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`chapter_cleared`（scripts/main.gd:1235）、`begin_stage`（scripts/main.gd:1545）、`stage_cleared`（scripts/main.gd:2396）、`run`（tests/debug.gd:29） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `size`、`append`、`write`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`、`tests/expansion.gd`

#### `record_ending`

- **位置**：`scripts/systems/story_archive.gd:41`（成员函数，函数体 9 行）
- **用途**：结局只记录一次；重复抵达同一结局不会让记录无限增长。
- **参数**：`id`：String、`labels`：Array（默认 `[]`）
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 50 行 `return fresh`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_ending`（scripts/main.gd:1307）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：3 个分支判断；调用 `size`、`append`、`write`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `record_echoes`

- **位置**：`scripts/systems/story_archive.gd:53`（成员函数，函数体 12 行）
- **用途**：跨线回响：只保存剧情数据声明 persist 的旗标 key；返回本次新增的键（成就事件用）。
- **参数**：`keys`：Array
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 65 行 `return fresh`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_ending`（scripts/main.gd:1307）
- **关键算法/控制流**：4 个分支判断；调用 `size`、`has`、`bool`、`get`、`append`、`write`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `echo_count`

- **位置**：`scripts/systems/story_archive.gd:67`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 72 行 `return total`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_build`（scripts/main.gd:2539）、`real_progress_summary`（scripts/systems/debug_director.gd:605）、`sandbox_progress_summary`（scripts/systems/debug_director.gd:618）、`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：2 个分支判断；调用 `bool`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `record`

- **位置**：`scripts/systems/story_archive.gd:74`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`won`：bool、`cycle`：int
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chronicle_failed`（scripts/main.gd:1211）、`show_ending`（scripts/main.gd:1307）、`achieve`（scripts/main.gd:1517）、`stage_cleared`（scripts/main.gd:2396）、`finish`（scripts/main.gd:2461） 等 11 处
- **关键算法/控制流**：1 个分支判断；调用 `maxi`、`write`
- **状态变化**：`victories`、`best_cycle`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/capture.gd`、`tests/expansion.gd`、`tests/field.gd`

#### `write`

- **位置**：`scripts/systems/story_archive.gd:79`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`record`（scripts/systems/achievement_system.gd:173）、`grant`（scripts/systems/achievement_system.gd:214）、`remember`（scripts/systems/story_archive.gd:34）、`record_ending`（scripts/systems/story_archive.gd:41）、`record_echoes`（scripts/systems/story_archive.gd:53） 等 9 处
- **关键算法/控制流**：2 个分支判断；调用 `new`、`set_value`、`save`、`push_warning`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`

---

## `scripts/systems/story_graph.gd`

**系统归属**：系统层 ｜ **行数**：1288 ｜ **函数**：77

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/enemies.json`、`data/levels.json`、`data/maps.json`

**依赖的脚本**：`scripts/systems/campaign_balance.gd`

**声明的信号**：`changed`（第 10 行）


### 函数清单

#### `setup_levels`

- **位置**：`scripts/systems/story_graph.gd:57`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_init`（scripts/systems/story_graph.gd:60）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：`levels`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_init`

- **位置**：`scripts/systems/story_graph.gd:60`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Dictionary（默认 `{}`）、`archive`：RefCounted（默认 `null`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：6 个分支判断；调用 `get`、`_load_enemy_names`、`file_exists`、`parse_string`、`get_file_as_string`、`setup_levels`、`flag_persists`、`bool`
- **状态变化**：`meta`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_load_enemy_names`

- **位置**：`scripts/systems/story_graph.gd:75`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 77 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_init`（scripts/systems/story_graph.gd:60）
- **关键算法/控制流**：3 个分支判断；调用 `file_exists`、`parse_string`、`get_file_as_string`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `load_routes`

- **位置**：`scripts/systems/story_graph.gd:84`（成员函数，函数体 12 行）
- **用途**：路线文件在运行时读取（导出时 data/*.json 已在包内）。测试可以先加载再手工 add_chapters。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`enter_session`（scripts/systems/debug_director.gd:50）、`_replay`（scripts/systems/debug_director.gd:358）、`_fresh_route`（scripts/systems/debug_director.gd:369）、`_graph`（scripts/systems/debug_director.gd:425） 等 12 处
- **关键算法/控制流**：5 个分支判断；调用 `get`、`file_exists`、`append`、`parse_string`、`get_file_as_string`、`add_chapters`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/capture.gd`、`tests/dialogue_ui.gd`、`tests/field.gd`

#### `add_chapters`

- **位置**：`scripts/systems/story_graph.gd:98`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Array
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`load_routes`（scripts/systems/story_graph.gd:84）、`run`（tests/achievements.gd:20）
- **关键算法/控制流**：3 个分支判断；调用 `has`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`

#### `as_list`

- **位置**：`scripts/systems/story_graph.gd:111`（静态函数，函数体 5 行）
- **用途**：旗标/关系写入允许字符串或数组两种写法，避免数据作者漏写方括号。
- **参数**：`value`：Variant
- **返回值**：声明为 `Array`；函数体有 3 处 `return`：第 113 行 `return []`；第 115 行 `return value`；第 116 行 `return [value]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_apply_symbolic`（scripts/systems/debug_director.gd:318）、`_inject_missing_prerequisites`（scripts/systems/debug_director.gd:376）、`_probe_echo_variants`（scripts/systems/debug_director.gd:396）、`_ending_flags`（scripts/systems/debug_director.gd:407）、`apply_one`（scripts/systems/story_graph.gd:345） 等 10 处
- **关键算法/控制流**：2 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `start_route`

- **位置**：`scripts/systems/story_graph.gd:120`（成员函数，函数体 22 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`route_id`：String、`archive`：RefCounted（默认 `null`）
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 142 行 `return current`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_chronicle`（scripts/main.gd:819）、`_replay`（scripts/systems/debug_director.gd:358）、`_fresh_route`（scripts/systems/debug_director.gd:369）、`run`（tests/capture.gd:21）、`run`（tests/overlay.gd:137） 等 8 处
- **关键算法/控制流**：5 个分支判断；调用 `clear`、`get`、`flag_persists`、`bool`、`begin`、`current_of_route`
- **状态变化**：`route`、`current`、`ending_resolved`、`facts`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/overlay.gd`、`tests/story.gd`、`tests/v041_shots.gd`

#### `current_of_route`

- **位置**：`scripts/systems/story_graph.gd:144`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`route_id`：String
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 147 行 `return str(entry.start)`；第 148 行 `return ""`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_search`（scripts/systems/debug_director.gd:231）、`start_route`（scripts/systems/story_graph.gd:120）、`build_route_rows`（scripts/ui/debug_sidebar.gd:268）
- **关键算法/控制流**：2 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `chapter`

- **位置**：`scripts/systems/story_graph.gd:150`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 151 行 `return chapters.get(id, {})`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`chapter_cleared`（scripts/main.gd:1235）、`reopen_choice`（scripts/main.gd:1281）、`chapter_facts`（scripts/main.gd:1464）、`_inject_missing_prerequisites`（scripts/systems/debug_director.gd:376） 等 16 处
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`、`tests/field.gd`

#### `flag_label`

- **位置**：`scripts/systems/story_graph.gd:153`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 154 行 `return str(meta.get("flags", {}).get(id, {}).get("label", id))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_codex`（scripts/main.gd:657）、`apply_one`（scripts/systems/story_graph.gd:345）、`ledger`（scripts/systems/story_graph.gd:519）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `flag_desc`

- **位置**：`scripts/systems/story_graph.gd:156`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 157 行 `return str(meta.get("flags", {}).get(id, {}).get("desc", ""))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_codex`（scripts/main.gd:657）、`ledger`（scripts/systems/story_graph.gd:519）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `flag_persists`

- **位置**：`scripts/systems/story_graph.gd:159`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 160 行 `return bool(meta.get("flags", {}).get(id, {}).get("persist", false))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_codex`（scripts/main.gd:657）、`_init`（scripts/systems/story_graph.gd:60）、`start_route`（scripts/systems/story_graph.gd:120）、`ledger`（scripts/systems/story_graph.gd:519）、`run`（tests/story.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 `bool`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/story.gd`

#### `speaker_info`

- **位置**：`scripts/systems/story_graph.gd:165`（成员函数，函数体 13 行）
- **用途**：说话人信息层的数据来源：story.json 的 speakers 表 + 本局关系值。 界面层（dialogue_layer / dialogue_portrait）只读这里，缺字段时用中性缺省， 因此"没登记过的说话人"不会借用某个已知角色的颜色或立绘。
- **参数**：`name`：String
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 178 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_apply_speaker`（scripts/ui/dialogue_layer.gd:291）、`speaker_line`（scripts/ui/game_ui.gd:501）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`is_empty`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `declared_speakers`

- **位置**：`scripts/systems/story_graph.gd:181`（成员函数，函数体 7 行）
- **用途**：数据里出现过的全部说话人（启动时与 speakers 表交叉校验）。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 188 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：3 个分支判断；调用 `_all_lines`、`get`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `chapter_lines`

- **位置**：`scripts/systems/story_graph.gd:191`（成员函数，函数体 1 行）
- **用途**：章节里会出现给玩家看的全部台词行（开场 / 结算 / 条件变体），供校验与测试读取。
- **参数**：`id`：String
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 192 行 `return _all_lines(chapters.get(id, {}))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：0 个分支判断；调用 `_all_lines`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `_all_lines`

- **位置**：`scripts/systems/story_graph.gd:197`（成员函数，函数体 15 行）
- **用途**：注意：不要写 `value or []`——GDScript 的 or 返回 bool（不是 Python 那样返回操作数）， `for line in value or []` 会变成遍历 true 并抛 "Unable to iterate on object of type 'bool'"。 所有取值都必须显式做类型判断。
- **参数**：`entry`：Dictionary
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 212 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`declared_speakers`（scripts/systems/story_graph.gd:181）、`chapter_lines`（scripts/systems/story_graph.gd:191）、`_validate_lines`（scripts/systems/story_graph.gd:1222）
- **关键算法/控制流**：7 个分支判断；调用 `_collect_lines`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_collect_lines`

- **位置**：`scripts/systems/story_graph.gd:214`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Variant、`into`：Array
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 216 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_all_lines`（scripts/systems/story_graph.gd:197）
- **关键算法/控制流**：3 个分支判断；调用 `append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `begin`

- **位置**：`scripts/systems/story_graph.gd:221`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`handle_charge_input`（scripts/main.gd:2713）、`jump_chapter`（scripts/systems/debug_director.gd:89）、`_replay`（scripts/systems/debug_director.gd:358）、`draw_ground`（scripts/systems/depth_view.gd:19） 等 13 处
- **关键算法/控制流**：1 个分支判断；调用 `size`、`append`、`emit`
- **状态变化**：`current`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/capture.gd`、`tests/features_v010.gd`、`tests/features_v012.gd`、`tests/overlay.gd`

#### `title_of`

- **位置**：`scripts/systems/story_graph.gd:227`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 229 行 `return str(entry.get("chapter_label", "")) + " · " + str(entry.get("title", ""))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_codex`（scripts/main.gd:657）、`begin_chapter`（scripts/main.gd:835）、`chapter_cleared`（scripts/main.gd:1235）、`jump_chapter`（scripts/systems/debug_director.gd:89）、`finish_chapter`（scripts/systems/story_graph.gd:455） 等 8 处
- **关键算法/控制流**：0 个分支判断；调用 `chapter`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/story.gd`

#### `route_meta`

- **位置**：`scripts/systems/story_graph.gd:231`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`route_id`：String（默认 `""`）
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 235 行 `return entry`；第 236 行 `return {}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_positions_for`（scripts/systems/story_graph.gd:267）、`rebuild_tabs`（scripts/ui/chapter_map.gd:92）、`_draw`（scripts/ui/chapter_map.gd:140）、`build_route_rows`（scripts/ui/debug_sidebar.gd:268）
- **关键算法/控制流**：2 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `route_ids`

- **位置**：`scripts/systems/story_graph.gd:238`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 242 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/chapter_map.gd:76）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `route_of`

- **位置**：`scripts/systems/story_graph.gd:244`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 245 行 `return str(chapters.get(id, {}).get("route", ""))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`route_progress_text`（scripts/main.gd:545）、`show_codex`（scripts/main.gd:657）、`choose_story_option`（scripts/main.gd:1286）、`chapter_facts`（scripts/main.gd:1464）、`jump_chapter`（scripts/systems/debug_director.gd:89） 等 9 处
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `position_of`

- **位置**：`scripts/systems/story_graph.gd:257`（成员函数，函数体 7 行）
- **用途**：章节在它自己路线里的位置（1 起）。难度曲线唯一认可的"进度"口径。  为什么不用 story.order 的下标：order 是把三条路线的文件内容按顺序拼起来的， `find(id) % 7` 只在"每条路线恰好 7 章且连续存放"时成立；任何一条路线加到第 8 章， 后面两条路线的位置会整体错位成 0 起——也就是**后期被当成前期**， 而症状是"难度没涨"这种几乎不可能反查到索引上的表现。  这里的做法是从该路线的 start 出发，沿 next 规则（忽略条件，取所有可能分支） 做一次 BFS，第一次到达的距离就是位置。两条分支共享同一个位置， 因此"走哪条分支"不会改变难度，只有"走到第几章"会。
- **参数**：`id`：String
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 260 行 `return 1`；第 264 行 `return int((position_cache[route_id] as Dictionary).get(id, 1))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）
- **关键算法/控制流**：2 个分支判断；调用 `route_of`、`has`、`_positions_for`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_positions_for`

- **位置**：`scripts/systems/story_graph.gd:267`（成员函数，函数体 23 行）
- **用途**：从路线起点沿 next 规则（忽略条件，取所有可能分支）BFS 出每个章节的深度 + 1。
- **参数**：`route_id`：String
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 271 行 `return result`；第 290 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`position_of`（scripts/systems/story_graph.gd:257）
- **关键算法/控制流**：6 个分支判断；调用 `route_meta`、`get`、`has`、`size`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `test`

- **位置**：`scripts/systems/story_graph.gd:294`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`condition`：Dictionary
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 295 行 `return matches(condition, flags, relations, choices, facts)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`act_after_variants`（scripts/main.gd:2183）、`chapter`（scripts/systems/campaign_world.gd:23）、`_inject_missing_prerequisites`（scripts/systems/debug_director.gd:376）、`intro_lines`（scripts/systems/story_graph.gd:400）、`variant_rewards`（scripts/systems/story_graph.gd:408） 等 8 处
- **关键算法/控制流**：0 个分支判断；调用 `matches`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `matches`

- **位置**：`scripts/systems/story_graph.gd:299`（静态函数，函数体 25 行）
- **用途**：条件求值：flags / flags_any / not_flags / relations(最小值) / options / facts(相等)。 空条件恒为真，所以“平淡”结局不需要额外规则就能兜底。
- **参数**：`condition`：Dictionary、`state_flags`：Dictionary、`state_relations`：Dictionary、`state_options`：Array、`state_facts`：Dictionary（默认 `{}`）
- **返回值**：声明为 `bool`；函数体有 7 处 `return`：第 302 行 `return false`；第 305 行 `return false`；第 314 行 `return false`；第 317 行 `return false` 等 7 处
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_condition_ok`（scripts/systems/debug_director.gd:329）、`test`（scripts/systems/story_graph.gd:294）、`apply`（scripts/systems/story_graph.gd:327）、`_symbolic_test`（scripts/systems/story_graph.gd:999）、`run`（tests/story.gd:58）
- **关键算法/控制流**：14 个分支判断；调用 `get`、`bool`、`is_empty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/story.gd`

#### `apply`

- **位置**：`scripts/systems/story_graph.gd:327`（成员函数，函数体 11 行）
- **用途**：应用效果数组，返回 {rewards, battle, messages, applied}。未声明的旗标只记录不写入。
- **参数**：`effects`：Array、`context`：Dictionary（默认 `{}`）
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 338 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_rest`（scripts/main.gd:2229）、`release`（scripts/systems/charged_attack.gd:21）、`jump_ending`（scripts/systems/debug_director.gd:115）、`_inject_missing_prerequisites`（scripts/systems/debug_director.gd:376）、`execute`（scripts/systems/developer_tools.gd:24） 等 20 处
- **关键算法/控制流**：4 个分支判断；调用 `duplicate`、`has`、`matches`、`apply_one`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/campaign_v08_shots.gd`、`tests/features_v09.gd`、`tests/interwoven.gd`

#### `note_issue`

- **位置**：`scripts/systems/story_graph.gd:341`（成员函数，函数体 2 行）
- **用途**：数据问题只保留有限条数：异常数据在反复重试时也不会让容器无限增长。
- **参数**：`message`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_one`（scripts/systems/story_graph.gd:345）、`merge_battle`（scripts/systems/story_graph.gd:379）
- **关键算法/控制流**：1 个分支判断；调用 `size`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `apply_one`

- **位置**：`scripts/systems/story_graph.gd:345`（成员函数，函数体 32 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`entry`：Dictionary、`result`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply`（scripts/systems/story_graph.gd:327）、`variant_rewards`（scripts/systems/story_graph.gd:408）
- **关键算法/控制流**：15 个分支判断；调用 `as_list`、`get`、`has`、`note_issue`、`append`、`flag_label`、`clampi`、`size`、`merge_battle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `merge_battle`

- **位置**：`scripts/systems/story_graph.gd:379`（成员函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`target`：Dictionary、`source`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_one`（scripts/systems/story_graph.gd:345）、`choose`（scripts/systems/story_graph.gd:430）
- **关键算法/控制流**：8 个分支判断；调用 `note_issue`、`get`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `intro_lines`

- **位置**：`scripts/systems/story_graph.gd:400`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 406 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）
- **关键算法/控制流**：2 个分支判断；调用 `append_array`、`chapter`、`get`、`test`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `variant_rewards`

- **位置**：`scripts/systems/story_graph.gd:408`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 417 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`mission_for`（scripts/systems/story_graph.gd:573）
- **关键算法/控制流**：4 个分支判断；调用 `chapter`、`get`、`test`、`has`、`apply_one`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `options_for`

- **位置**：`scripts/systems/story_graph.gd:420`（成员函数，函数体 5 行）
- **用途**：由条件过滤后的选项：不满足前置的选项不会出现，避免“假选项”。
- **参数**：`id`：String
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 425 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`reopen_choice`（scripts/main.gd:1281）、`handle_action_input`（scripts/main.gd:1638）、`has_choice`（scripts/systems/story_graph.gd:427）、`choose`（scripts/systems/story_graph.gd:430）、`walk_path_to_ending`（tests/achievements.gd:457） 等 10 处
- **关键算法/控制流**：2 个分支判断；调用 `chapter`、`get`、`test`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/expansion.gd`、`tests/field.gd`、`tests/runtime_freeze.gd`

#### `has_choice`

- **位置**：`scripts/systems/story_graph.gd:427`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 428 行 `return not options_for(id).is_empty()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`after_chapter_outcome`（scripts/main.gd:1273）、`_draw`（scripts/ui/chapter_map.gd:140）、`run`（tests/capture.gd:21）、`run`（tests/overlay.gd:137）、`run`（tests/v041_shots.gd:30）
- **关键算法/控制流**：0 个分支判断；调用 `options_for`、`is_empty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/overlay.gd`、`tests/v041_shots.gd`

#### `choose`

- **位置**：`scripts/systems/story_graph.gd:430`（成员函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`option_id`：String、`context`：Dictionary（默认 `{}`）
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 437 行 `return {}`；第 446 行 `return outcome`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_story_option`（scripts/main.gd:1286）、`_replay`（scripts/systems/debug_director.gd:358）、`run`（tests/capture.gd:21）、`run`（tests/overlay.gd:137）、`run`（tests/story.gd:58） 等 7 处
- **关键算法/控制流**：6 个分支判断；调用 `options_for`、`is_empty`、`apply`、`get`、`size`、`append`、`merge_battle`、`push_log`、`emit`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/overlay.gd`、`tests/story.gd`、`tests/v041_shots.gd`

#### `push_log`

- **位置**：`scripts/systems/story_graph.gd:448`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`title`：String、`messages`：Array、`kind`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose`（scripts/systems/story_graph.gd:430）、`finish_chapter`（scripts/systems/story_graph.gd:455）、`resolve_ending`（scripts/systems/story_graph.gd:487）
- **关键算法/控制流**：1 个分支判断；调用 `append`、`duplicate`、`size`、`remove_at`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `finish_chapter`

- **位置**：`scripts/systems/story_graph.gd:455`（成员函数，函数体 7 行）
- **用途**：章节结算第一步：应用 on_clear、记录事实，返回本奖励与提示。 与 advance() 分开是必需的：章节末尾的抉择会改变跳转目标，先应用选项再解析下一章。
- **参数**：`id`：String、`context`：Dictionary（默认 `{}`）
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 462 行 `return outcome`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_cleared`（scripts/main.gd:1235）、`_replay`（scripts/systems/debug_director.gd:358）、`complete`（scripts/systems/story_graph.gd:473）、`run`（tests/achievements.gd:20）、`walk_path_to_ending`（tests/achievements.gd:457） 等 8 处
- **关键算法/控制流**：2 个分支判断；调用 `apply`、`chapter`、`get`、`is_empty`、`push_log`、`title_of`、`emit`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/capture.gd`、`tests/overlay.gd`、`tests/v041_shots.gd`

#### `advance`

- **位置**：`scripts/systems/story_graph.gd:465`（成员函数，函数体 5 行）
- **用途**：章节结算第二步：按当前旗标解析下一章；没有下一章时结算结局。
- **参数**：`id`：String
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 470 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`advance_story`（scripts/main.gd:1297）、`complete`（scripts/systems/story_graph.gd:473）、`play`（scripts/ui/dialogue_layer.gd:234）、`_unhandled_input`（scripts/ui/dialogue_layer.gd:400）、`advance_dialogue`（scripts/ui/game_ui.gd:340） 等 13 处
- **关键算法/控制流**：1 个分支判断；调用 `resolve_next`、`resolve_ending`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/dialogue_ui.gd`、`tests/field.gd`、`tests/overlay.gd`

#### `complete`

- **位置**：`scripts/systems/story_graph.gd:473`（成员函数，函数体 5 行）
- **用途**：便捷组合（测试与文档使用）：结算 + 前进。
- **参数**：`id`：String、`context`：Dictionary（默认 `{}`）
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 478 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/systems/campaign_world.gd:72）、`tick`（scripts/systems/combat_system.gd:116）、`draw_ground`（scripts/systems/depth_view.gd:19）、`target_text`（scripts/systems/expedition_system.gd:35）、`tick`（scripts/systems/expedition_system.gd:39） 等 8 处
- **关键算法/控制流**：0 个分支判断；调用 `finish_chapter`、`advance`、`emit`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/interwoven.gd`

#### `resolve_next`

- **位置**：`scripts/systems/story_graph.gd:480`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 484 行 `return target if chapters.has(target) else ""`；第 485 行 `return ""`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`advance`（scripts/systems/story_graph.gd:465）、`run`（tests/story.gd:58）
- **关键算法/控制流**：2 个分支判断；调用 `chapter`、`get`、`test`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/story.gd`

#### `resolve_ending`

- **位置**：`scripts/systems/story_graph.gd:487`（成员函数，函数体 29 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 3 处 `return`：第 489 行 `return {}`；第 506 行 `return {}`；第 516 行 `return resolved`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`jump_ending`（scripts/systems/debug_director.gd:115）、`advance`（scripts/systems/story_graph.gd:465）、`check_path_ending`（tests/story.gd:373）
- **关键算法/控制流**：14 个分支判断；调用 `get`、`test`、`append`、`is_empty`、`sort_custom`、`has`、`as_list`、`size`、`push_log`、`ledger` 等 11 个
- **状态变化**：`ending_resolved`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/story.gd`

#### `ledger`

- **位置**：`scripts/systems/story_graph.gd:519`（成员函数，函数体 8 行）
- **用途**：因果线索：本局已点亮的旗标（结局页、章节图与暂停面板共用）。
- **参数**：`only_persist`：bool（默认 `false`）
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 527 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_ending`（scripts/main.gd:1307）、`render_ending`（scripts/main.gd:1329）、`show_build`（scripts/main.gd:2539）、`resolve_ending`（scripts/systems/story_graph.gd:487）、`_draw`（scripts/ui/chapter_map.gd:140） 等 10 处
- **关键算法/控制流**：3 个分支判断；调用 `get`、`bool`、`flag_persists`、`append`、`flag_label`、`flag_desc`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/expansion.gd`、`tests/story.gd`

#### `relation_snapshot`

- **位置**：`scripts/systems/story_graph.gd:529`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 533 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`render_ending`（scripts/main.gd:1329）、`_draw`（scripts/ui/chapter_map.gd:140）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `take_achievements`

- **位置**：`scripts/systems/story_graph.gd:536`（成员函数，函数体 3 行）
- **用途**：主脚本在每次剧情状态变化后取走待授予的成就 id。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 539 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`drain_story_achievements`（scripts/main.gd:1526）
- **关键算法/控制流**：0 个分支判断；调用 `duplicate`、`clear`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `declared_achievements`

- **位置**：`scripts/systems/story_graph.gd:542`（成员函数，函数体 11 行）
- **用途**：数据里出现的全部成就 id（启动时与成就表交叉校验，防止写错 id 静默失效）。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 553 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`run`（tests/achievements.gd:20）
- **关键算法/控制流**：7 个分支判断；调用 `get`、`as_list`、`append`、`_all_effects`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `_all_effects`

- **位置**：`scripts/systems/story_graph.gd:555`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`entry`：Dictionary
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 562 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`declared_achievements`（scripts/systems/story_graph.gd:542）
- **关键算法/控制流**：2 个分支判断；调用 `append_array`、`get`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `consume_pending`

- **位置**：`scripts/systems/story_graph.gd:565`（成员函数，函数体 3 行）
- **用途**：待应用的战场修正，章节开始时被主脚本消费一次。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 568 行 `return battle`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`mission_for`（scripts/systems/story_graph.gd:573）
- **关键算法/控制流**：0 个分支判断；调用 `duplicate`、`clear`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `mission_for`

- **位置**：`scripts/systems/story_graph.gd:573`（成员函数，函数体 67 行）
- **用途**：把章节数据、条件变体与待应用修正合成一个可直接交给 StageDirector 的任务字典。
- **参数**：`id`：String
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 640 行 `return mission`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`run`（tests/story.gd:58）
- **关键算法/控制流**：7 个分支判断；调用 `chapter`、`get`、`duplicate`、`compiled_baselines`、`size`、`has`、`_merge_level`、`variant_rewards`、`is_empty`、`_merge_objective` 等 17 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/story.gd`

#### `_merge_level`

- **位置**：`scripts/systems/story_graph.gd:647`（成员函数，函数体 16 行）
- **用途**：合并 data/levels.json 的关卡个性：逐幕地图主题、逐幕落焰、可选祭坛。  为什么在 mission_for 里合并而不是改章节 JSON：见 tools/apply_v06_levels.py 的文件头。 这里只覆盖**幕级**的 map/hazard（章级 map 是章节图坐标，绝不能动）， 并保留章节里已经显式声明的祭坛（数据作者写的那一份优先）。
- **参数**：`id`：String、`objective`：Dictionary
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 650 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`mission_for`（scripts/systems/story_graph.gd:573）
- **关键算法/控制流**：6 个分支判断；调用 `get`、`is_empty`、`size`、`has`、`duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_parse_lamps`

- **位置**：`scripts/systems/story_graph.gd:666`（成员函数，函数体 13 行）
- **用途**：次灯数据：位置、半径、点灯时间与灯区半径都来自章节数据；缺省值只用于容错。
- **参数**：`objective`：Dictionary
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 679 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`mission_for`（scripts/systems/story_graph.gd:573）
- **关键算法/控制流**：2 个分支判断；调用 `get`、`append`、`Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_parse_bell`

- **位置**：`scripts/systems/story_graph.gd:682`（成员函数，函数体 14 行）
- **用途**：誓言钟数据：只识别声明过的字段，未知字段忽略（由 validate 报出）。
- **参数**：`objective`：Dictionary
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 685 行 `return {}`；第 687 行 `return {`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`mission_for`（scripts/systems/story_graph.gd:573）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`is_empty`、`Vector2`、`duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_parse_altar`

- **位置**：`scripts/systems/story_graph.gd:699`（成员函数，函数体 10 行）
- **用途**：余烬祭坛（v0.6.0）。位置缺省时留空，由主控制器按主灯/场地中心推一个不压目标的位置。
- **参数**：`objective`：Dictionary
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 702 行 `return {}`；第 709 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`mission_for`（scripts/systems/story_graph.gd:573）
- **关键算法/控制流**：3 个分支判断；调用 `get`、`is_empty`、`duplicate`、`has`、`Vector2`、`erase`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_merge_objective`

- **位置**：`scripts/systems/story_graph.gd:711`（成员函数，函数体 93 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`objective`：Dictionary、`patch`：Dictionary、`changes`：Array
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`mission_for`（scripts/systems/story_graph.gd:573）、`run`（tests/completion_v010.gd:14）
- **关键算法/控制流**：36 个分支判断；调用 `get`、`has`、`maxf`、`append`、`erase`、`enemy_label`、`is_equal_approx`、`roundi`、`ally_label`、`maxi` 等 14 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/completion_v010.gd`

#### `enemy_label`

- **位置**：`scripts/systems/story_graph.gd:806`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`kind`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 807 行 `return str(enemy_names.get(kind, kind))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_merge_objective`（scripts/systems/story_graph.gd:711）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `ally_label`

- **位置**：`scripts/systems/story_graph.gd:809`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 811 行 `return str(profiles.get(id, id))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_ally`（scripts/main.gd:1187）、`_merge_objective`（scripts/systems/story_graph.gd:711）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `validate`

- **位置**：`scripts/systems/story_graph.gd:816`（成员函数，函数体 87 行）
- **用途**：结构检查 + 穷举可达性：每个章节都必须可达，每条路线三种结局都能走到。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 903 行 `return issues`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`validate_tutorial_keys`（scripts/main.gd:1002）、`run`（tests/achievements.gd:20）、`run`（tests/dialogue_ui.gd:131）、`run`（tests/difficulty.gd:52） 等 8 处
- **关键算法/控制流**：36 个分支判断；调用 `append`、`get`、`has`、`_enemy_known`、`is_empty`、`size`、`_validate_lamp`、`_validate_bell`、`_validate_altar`、`_validate_effects` 等 17 个
- **状态变化**：`data_issues`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/dialogue_ui.gd`、`tests/difficulty.gd`、`tests/field.gd`

#### `reachability`

- **位置**：`scripts/systems/story_graph.gd:907`（成员函数，函数体 34 行）
- **用途**：穷举所有选项组合后的可达章节与可达结局；规模由 MAX_PATHS / MAX_DEPTH 限制。 顺序很重要：先应用选项效果，再解析下一章，否则“选项决定分支”的章节会被判成不可达。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 2 处 `return`：第 918 行 `return result`；第 941 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）、`run`（tests/achievements.gd:20）、`run`（tests/story.gd:58）
- **关键算法/控制流**：10 个分支判断；调用 `get`、`has`、`_symbolic_state`、`is_empty`、`size`、`pop_back`、`_clear_branches`、`_symbolic_test`、`append`、`_advance`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/story.gd`

#### `_advance`

- **位置**：`scripts/systems/story_graph.gd:944`（成员函数，函数体 14 行）
- **用途**：从当前状态走到下一章；没有下一章时结算结局。
- **参数**：`state`：Dictionary、`result`：Dictionary、`stack`：Array
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 955 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`reachability`（scripts/systems/story_graph.gd:907）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`_symbolic_test`、`has`、`_symbolic_ending`、`_symbolic_state`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_symbolic_state`

- **位置**：`scripts/systems/story_graph.gd:960`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`state_flags`：Dictionary、`state_relations`：Dictionary、`state_options`：Array、`option`：Variant（默认 `null`）
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 970 行 `return state`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`reachability`（scripts/systems/story_graph.gd:907）、`_advance`（scripts/systems/story_graph.gd:944）
- **关键算法/控制流**：4 个分支判断；调用 `duplicate`、`get`、`has`、`_symbolic_test`、`_apply_symbolic`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_apply_symbolic`

- **位置**：`scripts/systems/story_graph.gd:972`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`effect`：Dictionary、`state`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_open_chapter`（scripts/systems/debug_director.gd:290）、`_apply_option`（scripts/systems/debug_director.gd:307）、`_symbolic_state`（scripts/systems/story_graph.gd:960）、`_clear_branches`（scripts/systems/story_graph.gd:979）
- **关键算法/控制流**：3 个分支判断；调用 `as_list`、`get`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_clear_branches`

- **位置**：`scripts/systems/story_graph.gd:979`（成员函数，函数体 18 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`state`：Dictionary
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 997 行 `return branches`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`reachability`（scripts/systems/story_graph.gd:907）
- **关键算法/控制流**：8 个分支判断；调用 `get`、`has`、`duplicate`、`_apply_symbolic`、`append`、`size`、`_symbolic_test`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_symbolic_test`

- **位置**：`scripts/systems/story_graph.gd:999`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`condition`：Dictionary、`state`：Dictionary
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 1001 行 `return true`；第 1007 行 `return false`；第 1008 行 `return unknown_facts or true`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`reachability`（scripts/systems/story_graph.gd:907）、`_advance`（scripts/systems/story_graph.gd:944）、`_symbolic_state`（scripts/systems/story_graph.gd:960）、`_clear_branches`（scripts/systems/story_graph.gd:979）、`_symbolic_ending`（scripts/systems/story_graph.gd:1010）
- **关键算法/控制流**：2 个分支判断；调用 `is_empty`、`has`、`duplicate`、`erase`、`matches`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_symbolic_ending`

- **位置**：`scripts/systems/story_graph.gd:1010`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`state`：Dictionary
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 1023 行 `return ""`；第 1025 行 `return str(candidates[0].get("id", ""))`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_search`（scripts/systems/debug_director.gd:231）、`_advance`（scripts/systems/story_graph.gd:944）
- **关键算法/控制流**：7 个分支判断；调用 `route_of`、`get`、`_symbolic_test`、`append`、`is_empty`、`sort_custom`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_acyclic`

- **位置**：`scripts/systems/story_graph.gd:1027`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 1031 行 `return false`；第 1032 行 `return true`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）
- **关键算法/控制流**：2 个分支判断；调用 `_has_cycle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_has_cycle`

- **位置**：`scripts/systems/story_graph.gd:1034`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`colors`：Dictionary
- **返回值**：声明为 `bool`；函数体有 4 处 `return`：第 1036 行 `return true`；第 1038 行 `return false`；第 1043 行 `return true`；第 1045 行 `return false`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_acyclic`（scripts/systems/story_graph.gd:1027）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_enemy_known`

- **位置**：`scripts/systems/story_graph.gd:1047`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`kind`：String
- **返回值**：声明为 `bool`；函数体有 3 处 `return`：第 1049 行 `return false`；第 1051 行 `return true`；第 1052 行 `return enemy_names.has(kind)`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）、`_validate_acts`（scripts/systems/story_graph.gd:1121）、`_validate_battle`（scripts/systems/story_graph.gd:1264）
- **关键算法/控制流**：2 个分支判断；调用 `is_empty`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_lamp`

- **位置**：`scripts/systems/story_graph.gd:1055`（成员函数，函数体 12 行）
- **用途**：次灯与誓言钟的数值边界：位置必须在竞技场内，参数要在可玩范围内。
- **参数**：`lamp`：Variant、`chapter_id`：String、`issues`：Array[String]
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1058 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）
- **关键算法/控制流**：4 个分支判断；调用 `append`、`get`、`size`、`has_point`、`Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_altar`

- **位置**：`scripts/systems/story_graph.gd:1070`（成员函数，函数体 22 行）
- **用途**：余烬祭坛校验（v0.6.0）。规则：位置必须在竞技场内、半径/时长/风险倍率都在安全区间， 且**必须**声明至少一项奖励——一个不给东西的祭坛只会让玩家白挨一轮打。
- **参数**：`altar`：Variant、`chapter_id`：String、`issues`：Array[String]、`known`：Callable
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1073 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）
- **关键算法/控制流**：9 个分支判断；调用 `append`、`has`、`size`、`has_point`、`Vector2`、`get`、`is_empty`、`call`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_bell`

- **位置**：`scripts/systems/story_graph.gd:1094`（成员函数，函数体 21 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`bell`：Variant、`chapter_id`：String、`issues`：Array[String]、`known`：Callable
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1097 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）
- **关键算法/控制流**：8 个分支判断；调用 `append`、`get`、`size`、`has_point`、`Vector2`、`call`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_acts`

- **位置**：`scripts/systems/story_graph.gd:1121`（成员函数，函数体 66 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Variant、`chapter_id`：String、`issues`：Array[String]
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 1124 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）
- **关键算法/控制流**：26 个分支判断；调用 `is_empty`、`append`、`size`、`get`、`as_list`、`_enemy_known`、`has`、`_validate_map`、`_validate_effects`、`_validate_after` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_after`

- **位置**：`scripts/systems/story_graph.gd:1190`（成员函数，函数体 12 行）
- **用途**：幕间节拍：说话人必须登记、正文非空且不超预算。与章节台词同一套标准。
- **参数**：`lines`：Array、`where`：String、`issues`：Array[String]
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_validate_acts`（scripts/systems/story_graph.gd:1121）
- **关键算法/控制流**：5 个分支判断；调用 `append`、`get`、`has`、`length`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_map`

- **位置**：`scripts/systems/story_graph.gd:1205`（成员函数，函数体 12 行）
- **用途**：地图主题必须能在 data/maps.json 里找到；空串表示默认广场。
- **参数**：`wanted`：Variant、`chapter_id`：String、`issues`：Array[String]
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 1208 行 `return`；第 1215 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）、`_validate_acts`（scripts/systems/story_graph.gd:1121）
- **关键算法/控制流**：5 个分支判断；调用 `parse_string`、`get_file_as_string`、`get`、`append`、`is_empty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_lines`

- **位置**：`scripts/systems/story_graph.gd:1222`（成员函数，函数体 15 行）
- **用途**：对话数据校验（v0.4.1）：说话人必须在 speakers 表里登记、单行不超过预算、 每章至少有 MIN_SPOKEN_LINES 行是"有人在说"。这三条共同保证 "说话人信息层不会拿到未登记的名字"与"章节不是靠大段旁白推进"。
- **参数**：`entry`：Dictionary、`chapter_id`：String、`issues`：Array[String]
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）
- **关键算法/控制流**：6 个分支判断；调用 `_all_lines`、`size`、`append`、`get`、`has`、`length`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_effects`

- **位置**：`scripts/systems/story_graph.gd:1239`（成员函数，函数体 23 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`effects`：Array、`where`：String、`issues`：Array[String]、`variants`：bool（默认 `false`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）、`_validate_acts`（scripts/systems/story_graph.gd:1121）
- **关键算法/控制流**：13 个分支判断；调用 `append`、`has`、`_validate_condition`、`_validate_battle`、`_validate_reward`、`as_list`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_battle`

- **位置**：`scripts/systems/story_graph.gd:1264`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`battle`：Dictionary、`where`：String、`issues`：Array[String]
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_validate_effects`（scripts/systems/story_graph.gd:1239）
- **关键算法/控制流**：6 个分支判断；调用 `append`、`get`、`_enemy_known`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_reward`

- **位置**：`scripts/systems/story_graph.gd:1276`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`reward`：Dictionary、`where`：String、`issues`：Array[String]
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_validate_effects`（scripts/systems/story_graph.gd:1239）
- **关键算法/控制流**：2 个分支判断；调用 `append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_validate_condition`

- **位置**：`scripts/systems/story_graph.gd:1281`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`condition`：Dictionary、`where`：String、`issues`：Array[String]
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`validate`（scripts/systems/story_graph.gd:816）、`_validate_acts`（scripts/systems/story_graph.gd:1121）、`_validate_effects`（scripts/systems/story_graph.gd:1239）
- **关键算法/控制流**：5 个分支判断；调用 `get`、`has`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/terrain.gd`

**系统归属**：系统层 ｜ **行数**：374 ｜ **函数**：19

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/maps.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/systems/terrain.gd:45`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`entry`：Dictionary、`source_rng`：RandomNumberGenerator、`world`：Node
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 49 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：1 个分支判断；调用 `clear`、`get`、`duplicate`、`is_empty`、`_place_obstacles`、`_place_hazards`、`_place_rewards`
- **状态变化**：`params`、`rng`、`enabled`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `clear`

- **位置**：`scripts/systems/terrain.gd:56`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure_finale`（scripts/actors/enemies/chapter_boss.gd:48）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83）、`clear_combat`（scripts/main.gd:430）、`start_run`（scripts/main.gd:774）、`chapter_cleared`（scripts/main.gd:1235） 等 60 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：`last_damage`、`enabled`、`params`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/art_ground.gd`、`tests/campaign_ttk_v08.gd`、`tests/campaign_v08.gd`、`tests/completion_v010.gd`

#### `placement_failures`

- **位置**：`scripts/systems/terrain.gd:69`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array[String]`；函数体有 1 处 `return`：第 70 行 `return _failures.duplicate()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_valid_spot`

- **位置**：`scripts/systems/terrain.gd:75`（成员函数，函数体 34 行）
- **用途**：候选点位是否合法。五条排除：边界、玩家、任务目标、已有实体、彼此间距。
- **参数**：`p`：Vector2、`radius`：float、`world`：Node、`spacing`：float
- **返回值**：声明为 `bool`；函数体有 10 处 `return`：第 78 行 `return false`；第 80 行 `return false`；第 82 行 `return false`；第 95 行 `return false` 等 10 处
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_pick`（scripts/systems/terrain.gd:151）
- **关键算法/控制流**：13 个分支判断；调用 `is_instance_valid`、`distance_to`、`_declared_targets`、`active`、`nodes`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_declared_targets`

- **位置**：`scripts/systems/terrain.gd:116`（成员函数，函数体 25 行）
- **用途**：章节数据里**声明**的任务目标位置。这是放置判据的主来源—— 它与调用顺序无关，而活节点判据会因"放置发生在 setup_mission_actors 之前"而全部落空。  位置字段有两种写法（历史原因）：`Vector2`（story_graph 解析后）与 `[x, y]` 数组 （原始 JSON）。这里两种都收，缺一个都会让某个章节的灯芯被压住。
- **参数**：`world`：Node
- **返回值**：声明为 `Array[Vector2]`；函数体有 2 处 `return`：第 120 行 `return result`；第 141 行 `return result`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_valid_spot`（scripts/systems/terrain.gd:75）
- **关键算法/控制流**：10 个分支判断；调用 `get`、`_as_point`、`append`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_as_point`

- **位置**：`scripts/systems/terrain.gd:143`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：Variant
- **返回值**：声明为 `Variant`；函数体有 3 处 `return`：第 145 行 `return value`；第 147 行 `return Vector2(float(value[0]), float(value[1]))`；第 148 行 `return null`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_declared_targets`（scripts/systems/terrain.gd:116）
- **关键算法/控制流**：2 个分支判断；调用 `size`、`Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_pick`

- **位置**：`scripts/systems/terrain.gd:151`（成员函数，函数体 8 行）
- **用途**：采一个合法点位；采样 24 次仍失败就放弃（**不无限重试**），并记下原因。
- **参数**：`world`：Node、`radius`：float、`spacing`：float、`label`：String
- **返回值**：声明为 `Variant`；函数体有 2 处 `return`：第 157 行 `return p`；第 159 行 `return null`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_place_obstacles`（scripts/systems/terrain.gd:161）、`_place_hazards`（scripts/systems/terrain.gd:177）、`_place_rewards`（scripts/systems/terrain.gd:196）
- **关键算法/控制流**：2 个分支判断；调用 `Vector2`、`randf_range`、`_valid_spot`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_place_obstacles`

- **位置**：`scripts/systems/terrain.gd:161`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 164 行 `return`；第 170 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`setup`（scripts/systems/terrain.gd:45）
- **关键算法/控制流**：3 个分支判断；调用 `get`、`is_empty`、`mini`、`maxi`、`maxf`、`_pick`、`append`、`clampf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_place_hazards`

- **位置**：`scripts/systems/terrain.gd:177`（成员函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 180 行 `return`；第 186 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`setup`（scripts/systems/terrain.gd:45）
- **关键算法/控制流**：3 个分支判断；调用 `get`、`is_empty`、`mini`、`maxi`、`maxf`、`_pick`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_place_rewards`

- **位置**：`scripts/systems/terrain.gd:196`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 199 行 `return`；第 204 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`setup`（scripts/systems/terrain.gd:45）
- **关键算法/控制流**：3 个分支判断；调用 `get`、`is_empty`、`mini`、`maxi`、`_pick`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/systems/terrain.gd:216`（成员函数，函数体 5 行）
- **用途**：rewards_open 由主题给出（灰潮只在涨潮期开放风险收益点）。缺省 true。
- **参数**：`dt`：float、`world`：Node、`rewards_open`：bool（默认 `true`）
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 218 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：2 个分支判断；调用 `_tick_hazards`、`_tick_rewards`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `_tick_hazards`

- **位置**：`scripts/systems/terrain.gd:223`（成员函数，函数体 42 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/terrain.gd:216）
- **关键算法/控制流**：10 个分支判断；调用 `get`、`maxf`、`clampf`、`play_sfx`、`_player_inside`、`bool`、`damage_scale`、`take_damage`、`text`、`roundi` 等 11 个
- **状态变化**：`last_damage`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_player_inside`

- **位置**：`scripts/systems/terrain.gd:267`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`zone`：Dictionary
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 269 行 `return false`；第 270 行 `return world.player.position.distance_to(zone.p) <= float(zone.radius) + world.player.radius`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_tick_hazards`（scripts/systems/terrain.gd:223）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`、`distance_to`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_tick_rewards`

- **位置**：`scripts/systems/terrain.gd:272`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`tick`（scripts/systems/terrain.gd:216）
- **关键算法/控制流**：4 个分支判断；调用 `bool`、`is_instance_valid`、`distance_to`、`_grant`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_grant`

- **位置**：`scripts/systems/terrain.gd:286`（成员函数，函数体 12 行）
- **用途**：风险收益点的发放：走**已有的**库存入口，不新造奖励通道。 这样"奖励不会绕过恢复预算"这条既有约束自动成立（补给进背包，嗑药仍受预算限制）。
- **参数**：`world`：Node、`item`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_tick_rewards`（scripts/systems/terrain.gd:272）
- **关键算法/控制流**：1 个分支判断；调用 `randi_range`、`size`、`mini`、`maxi`、`text`、`Vector2`、`Color`、`play_sfx`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `wind_shield_at`

- **位置**：`scripts/systems/terrain.gd:307`（成员函数，函数体 15 行）
- **用途**：风道推力在 p 处被障碍物遮挡后的系数。返回 0..1（1 = 无遮挡）。  几何口径：障碍物的**背风面**（沿风向的下游一侧）才遮风—— 挡在风源上游只会让自己被吹，不构成掩体。这个口径让"站到障碍物后面" 成为一个有方向的走位决策，而不是"靠近障碍物就安全"。
- **参数**：`p`：Vector2、`wind_dir`：Vector2
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 309 行 `return 1.0`；第 322 行 `return best`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`apply_map_to_player`（scripts/main.gd:1155）、`_simulate`（scripts/main.gd:1746）、`run`（tests/terrain.gd:18）
- **关键算法/控制流**：4 个分支判断；调用 `is_empty`、`length`、`dot`、`normalized`、`maxf`、`minf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/terrain.gd`

#### `resolve`

- **位置**：`scripts/systems/terrain.gd:329`（成员函数，函数体 14 行）
- **用途**：软推挤：把 p 推出所有障碍物。返回修正后的位置。  这是"绕行"的全部实现——没有物理体、没有寻路。敌人仍然朝目标直线走， 只是被推回来，于是自然沿边滑过。**刻意不做最小转向路径**： 那需要寻路，而本项目的地图宪法是不引入寻路。
- **参数**：`p`：Vector2、`radius`：float
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 343 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`_simulate`（scripts/main.gd:1746）、`run`（tests/campaign_v08.gd:16）、`run`（tests/features_v012.gd:14） 等 7 处
- **关键算法/控制流**：3 个分支判断；调用 `length`、`rotated`、`size`、`normalized`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/features_v012.gd`、`tests/interwoven.gd`、`tests/terrain.gd`

#### `status_text`

- **位置**：`scripts/systems/terrain.gd:346`（成员函数，函数体 16 行）
- **用途**：HUD 用的一行状态。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 348 行 `return ""`；第 362 行 `return " · ".join(parts)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：7 个分支判断；调用 `is_empty`、`append`、`size`、`maxf`、`bool`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `facts`

- **位置**：`scripts/systems/terrain.gd:365`（成员函数，函数体 9 行）
- **用途**：结算事实（与其它系统的 facts() 同一条汇总路径）。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 374 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`chapter_facts`（scripts/main.gd:1464）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：2 个分支判断；调用 `size`、`bool`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

---

## `scripts/systems/threat_hint.gd`

**系统归属**：系统层 ｜ **行数**：136 ｜ **函数**：7

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/systems/threat_hint.gd:19`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`vision_radius`：float
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `Vector2`
- **状态变化**：`radius`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `refresh`

- **位置**：`scripts/systems/threat_hint.gd:27`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`radius_override`：float（默认 `0.0`）
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 38 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`use`（scripts/systems/item_system.gd:109）、`tick`（scripts/ui/hud_layer.gd:165）、`refresh_depth`（scripts/ui/hud_layer.gd:214）、`run`（tests/achievements.gd:20） 等 32 处
- **关键算法/控制流**：2 个分支判断；调用 `bool`、`clear`、`queue_redraw`、`collect`、`collect_field`
- **状态变化**：`radius`、`reduced_motion`、`elapsed`、`marks`、`field_marks`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_perf_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/capture.gd`

#### `collect`

- **位置**：`scripts/systems/threat_hint.gd:44`（静态函数，函数体 27 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`origin`：Vector2、`enemies`：Array、`visible_radius`：float、`arena`：Rect2、`ring_radius`：float、`limit`：int
- **返回值**：声明为 `Array[Dictionary]`；函数体有 1 处 `return`：第 71 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`refresh`（scripts/systems/threat_hint.gd:27）、`run`（tests/gems.gd:18）、`run`（tests/warnings.gd:31）
- **关键算法/控制流**：8 个分支判断；调用 `has_area_warning`、`length`、`append`、`angle`、`urgency_for`、`sort_custom`、`size`、`absf`、`angle_difference`、`rotated` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/gems.gd`、`tests/warnings.gd`

#### `collect_field`

- **位置**：`scripts/systems/threat_hint.gd:74`（静态函数，函数体 25 行）
- **用途**：场地物件提示：只提示“需要你注意”的视野外目标——熄灭或正在被吹熄的次灯、正在敲钟或即将敲钟的誓言钟。
- **参数**：`world`：Node、`visible_radius`：float、`ring_radius`：float、`arena`：Rect2
- **返回值**：声明为 `Array[Dictionary]`；函数体有 1 处 `return`：第 99 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh`（scripts/systems/threat_hint.gd:27）
- **关键算法/控制流**：9 个分支判断；调用 `is_instance_valid`、`nodes`、`is_lit`、`length`、`append`、`angle`、`tolling`、`active_oaths`、`sort_custom`、`size` 等 12 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `urgency_for`

- **位置**：`scripts/systems/threat_hint.gd:101`（静态函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`enemy`：Node2D
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 104 行 `return 1.0`；第 105 行 `return clampf(1.0 - enemy.windup / WINDUP_REFERENCE, 0.45, 1.0)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`collect`（scripts/systems/threat_hint.gd:44）
- **关键算法/控制流**：1 个分支判断；调用 `clampf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `pulse_scale`

- **位置**：`scripts/systems/threat_hint.gd:107`（静态函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`time`：float、`reduced_motion`：bool
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 109 行 `return 1.0 if reduced_motion else 0.84 + 0.16 * sin(time * TAU / 1.15)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/threat_hint.gd:111）、`run`（tests/expansion.gd:15）
- **关键算法/控制流**：0 个分支判断；调用 `sin`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/expansion.gd`

#### `_draw`

- **位置**：`scripts/systems/threat_hint.gd:111`（成员函数，函数体 25 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：4 个分支判断；调用 `pulse_scale`、`PackedVector2Array`、`Vector2`、`draw_colored_polygon`、`Color`、`draw_polyline`、`minf`、`draw_circle`、`draw_arc`、`orthogonal`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/tutorial_state.gd`

**系统归属**：系统层 ｜ **行数**：57 ｜ **函数**：7

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/player_storage.gd`


### 函数清单

#### `_init`

- **位置**：`scripts/systems/tutorial_state.gd:14`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`save_path`：String（默认 `""`）
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `path`、`load_seen`
- **状态变化**：`path`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `load_seen`

- **位置**：`scripts/systems/tutorial_state.gd:18`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 3 处 `return`：第 21 行 `return`；第 24 行 `return`；第 28 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_init`（scripts/systems/tutorial_state.gd:14）
- **关键算法/控制流**：4 个分支判断；调用 `clear`、`file_exists`、`new`、`has_section`、`get_section_keys`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `has_seen`

- **位置**：`scripts/systems/tutorial_state.gd:32`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`key`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 33 行 `return bool(seen.get(key, false))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open_chapter_briefing`（scripts/main.gd:940）、`show_chapter_briefing`（scripts/main.gd:964）、`mark_seen`（scripts/systems/tutorial_state.gd:36）、`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：0 个分支判断；调用 `bool`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/tutorial.gd`

#### `mark_seen`

- **位置**：`scripts/systems/tutorial_state.gd:36`（成员函数，函数体 5 行）
- **用途**：首次看到时返回 true，调用方据此决定要不要弹说明；重复调用只会返回 false。
- **参数**：`key`：String
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 38 行 `return false`；第 41 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open_chapter_briefing`（scripts/main.gd:940）、`mark_briefings_seen`（scripts/main.gd:959）、`show_chapter_briefing`（scripts/main.gd:964）、`first_time`（scripts/systems/tutorial_state.gd:44）、`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：1 个分支判断；调用 `has_seen`、`write`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/tutorial.gd`

#### `first_time`

- **位置**：`scripts/systems/tutorial_state.gd:44`（成员函数，函数体 1 行）
- **用途**：首次满足条件时返回 true（不写盘），用于战斗中的语境提示。
- **参数**：`key`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 45 行 `return mark_seen(key)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tutorial_hint`（scripts/main.gd:1011）
- **关键算法/控制流**：0 个分支判断；调用 `mark_seen`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `forget_all`

- **位置**：`scripts/systems/tutorial_state.gd:47`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/tutorial.gd:124）、`run`（tests/v041_shots.gd:30）、`run`（tests/v060_shots.gd:42）
- **关键算法/控制流**：0 个分支判断；调用 `clear`、`write`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/tutorial.gd`、`tests/v041_shots.gd`、`tests/v060_shots.gd`

#### `write`

- **位置**：`scripts/systems/tutorial_state.gd:51`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 53 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`record`（scripts/systems/achievement_system.gd:173）、`grant`（scripts/systems/achievement_system.gd:214）、`remember`（scripts/systems/story_archive.gd:34）、`record_ending`（scripts/systems/story_archive.gd:41）、`record_echoes`（scripts/systems/story_archive.gd:53） 等 9 处
- **关键算法/控制流**：2 个分支判断；调用 `new`、`set_value`、`save`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

---

## `scripts/systems/upgrade_system.gd`

**系统归属**：系统层 ｜ **行数**：51 ｜ **函数**：2

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `roll`

- **位置**：`scripts/systems/upgrade_system.gd:7`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`pool`：Array、`player`：Node2D、`rng`：RandomNumberGenerator、`character_id`：String（默认 `""`）
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 22 行 `return offers`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`on_act_finished`（scripts/main.gd:2126）、`level_up`（scripts/main.gd:2432）、`show_relics`（scripts/main.gd:2517）、`run`（tests/acts.gd:123）、`run`（tests/expansion.gd:15） 等 7 处
- **关键算法/控制流**：4 个分支判断；调用 `get`、`eligible`、`append`、`size`、`randi_range`、`resize`、`mini`
- **状态变化**：`offers`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/expansion.gd`、`tests/smoke.gd`、`tests/v040.gd`

#### `eligible`

- **位置**：`scripts/systems/upgrade_system.gd:25`（成员函数，函数体 26 行）
- **用途**：单条候选是否还没到上限（有上限的条目到顶后不再出现）。
- **参数**：`item`：Dictionary、`player`：Node2D
- **返回值**：声明为 `bool`；函数体有 13 处 `return`：第 28 行 `return not str(item.id) in player.unlocked_patterns`；第 30 行 `return player.bounces < 2`；第 32 行 `return player.crit_chance < 0.6`；第 34 行 `return player.pierce < 4` 等 13 处
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`roll`（scripts/systems/upgrade_system.gd:7）
- **关键算法/控制流**：1 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/systems/vision_system.gd`

**系统归属**：系统层 ｜ **行数**：43 ｜ **函数**：3

**继承**：`CanvasLayer` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/threat_hint.gd`


### 函数清单

#### `_ready`

- **位置**：`scripts/systems/vision_system.gd:11`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：节点进入场景树后由引擎调用一次
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`Vector2`、`add_child`、`setup`
- **状态变化**：`mask`、`material`、`hint`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `effective_radius`

- **位置**：`scripts/systems/vision_system.gd:24`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 26 行 `return radius * (BLACKOUT_RATIO if world.blackout > 0 else 1.0)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/ground_light.gd:79）、`refresh`（scripts/systems/vision_system.gd:28）、`run`（tests/art_ground.gd:140）、`run`（tests/story.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/art_ground.gd`、`tests/story.gd`

#### `refresh`

- **位置**：`scripts/systems/vision_system.gd:28`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`use`（scripts/systems/item_system.gd:109）、`tick`（scripts/ui/hud_layer.gd:165）、`refresh_depth`（scripts/ui/hud_layer.gd:214）、`run`（tests/achievements.gd:20） 等 32 处
- **关键算法/控制流**：2 个分支判断；调用 `set_shader_parameter`、`effective_radius`、`clear`、`get`、`size`、`append`、`Vector3`、`duplicate`、`resize`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/campaign_perf_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/capture.gd`

---

## `scripts/systems/ward_link.gd`

**系统归属**：系统层 ｜ **行数**：128 ｜ **函数**：7

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/briefings.json`、`data/spawns.json`

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/systems/ward_link.gd:33`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`config`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：1 个分支判断；调用 `duplicate`、`maxf`、`get`、`clampi`、`clampf`、`clear`
- **状态变化**：`radius`、`max_links`、`transfer`、`sources`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `enabled`

- **位置**：`scripts/systems/ward_link.gd:43`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 44 行 `return max_links > 0 and transfer > 0.0 and not sources.is_empty()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`_simulate`（scripts/main.gd:1746）、`draw_ward_links`（scripts/systems/arena_view.gd:525）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`draw_debug_geometry`（scripts/systems/depth_view.gd:136） 等 10 处
- **关键算法/控制流**：0 个分支判断；调用 `is_empty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

#### `rebuild`

- **位置**：`scripts/systems/ward_link.gd:47`（成员函数，函数体 42 行）
- **用途**：每个敌人被谁护佑（instance_id → 祭司 instance_id）。每帧重建，不做增量。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 50 行 `return`；第 65 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`clear_combat_enemies`（scripts/main.gd:1627）、`_simulate`（scripts/main.gd:1746）、`tick`（scripts/systems/reaction_system.gd:58）、`restore_impl`（scripts/systems/run_save.gd:143） 等 16 处
- **关键算法/控制流**：14 个分支判断；调用 `clear`、`enabled`、`append`、`is_empty`、`filter`、`distance_to`、`size`、`sort_custom`、`distance_squared_to`、`get_instance_id`
- **状态变化**：`_previous_total`、`last_event`、`link_events`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/expansion.gd`、`tests/features_v010.gd`、`tests/features_v012.gd`

#### `clear_marks`

- **位置**：`scripts/systems/ward_link.gd:93`（成员函数，函数体 4 行）
- **用途**：在敌人被清除或被击杀之后调用一次，清掉它留下的 ward_source 标记。 由于 EnemyBase.ward_source 随节点一起销毁，这里只需要在**换幕前**把还活着的敌人清干净。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）
- **关键算法/控制流**：1 个分支判断；调用 `clear`
- **状态变化**：`_previous_total`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `split`

- **位置**：`scripts/systems/ward_link.gd:101`（成员函数，函数体 8 行）
- **用途**：伤害结算入口：amount 打在被护佑的敌人身上时，返回 {to_target, to_guardian}。 guardian 无效（已死/已释放）时全额给目标，不会凭空吃掉伤害。
- **参数**：`world`：Node、`enemy`：Node2D、`amount`：float
- **返回值**：声明为 `Dictionary`；函数体有 3 处 `return`：第 103 行 `return {"to_target": amount, "to_guardian": 0.0, "guardian": null}`；第 107 行 `return {"to_target": amount, "to_guardian": 0.0, "guardian": null}`；第 109 行 `return {"to_target": amount - moved, "to_guardian": moved, "guardian": guardian}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_stage`（scripts/main.gd:1545）、`speaker_lines`（scripts/main.gd:1568）、`selected_rest_lines`（scripts/main.gd:2164）、`show_stage_intermission`（scripts/main.gd:2418）、`finish`（scripts/main.gd:2461） 等 19 处
- **关键算法/控制流**：2 个分支判断；调用 `enabled`、`instance_from_id`、`is_instance_valid`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/art_ground.gd`、`tests/features_v09.gd`、`tests/repro_rest.gd`、`tests/sandbox_guard.gd`

#### `status_text`

- **位置**：`scripts/systems/ward_link.gd:112`（成员函数，函数体 3 行）
- **用途**：HUD 用：只在场上有链时才显示。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 2 处 `return`：第 114 行 `return ""`；第 115 行 `return "护佑 %d 链" % _previous_total`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`field_status_parts`（scripts/main.gd:1401）、`sheet_text`（scripts/ui/character_sheet.gd:100）、`run`（tests/difficulty.gd:52）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`、`tests/v040.gd`

#### `link_positions`

- **位置**：`scripts/systems/ward_link.gd:118`（成员函数，函数体 10 行）
- **用途**：渲染用：返回 [[祭司位置, 被护佑者位置], ...]。渲染层只读，不改状态。
- **参数**：`world`：Node
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 128 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_ward_links`（scripts/systems/arena_view.gd:525）、`run`（tests/difficulty.gd:52）
- **关键算法/控制流**：4 个分支判断；调用 `instance_from_id`、`is_instance_valid`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/difficulty.gd`

---

## `scripts/systems/weapon_system.gd`

**系统归属**：系统层 ｜ **行数**：158 ｜ **函数**：17

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/backpack_system.gd`、`scripts/systems/reaction_system.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/systems/weapon_system.gd:21`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Dictionary、`character`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：4 个分支判断；调用 `clear`、`assign`、`else`、`append`、`clear_field`
- **状态变化**：`active`、`hits`、`switch_cd`、`empowered`、`echo_ready`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `clear_field`

- **位置**：`scripts/systems/weapon_system.gd:32`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`apply_act_environment`（scripts/main.gd:2074）、`setup`（scripts/systems/weapon_system.gd:21）
- **关键算法/控制流**：0 个分支判断；调用 `clear`
- **状态变化**：`impact`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `owns`

- **位置**：`scripts/systems/weapon_system.gd:35`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`heal_gate`（scripts/main.gd:420）、`_simulate`（scripts/main.gd:1746）、`buy_item`（scripts/main.gd:2600） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/interwoven.gd`、`tests/v040.gd`

#### `current`

- **位置**：`scripts/systems/weapon_system.gd:36`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Dictionary`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/enemies/boss.gd:57）、`execute`（scripts/actors/enemies/chapter_boss.gd:159）、`tick`（scripts/actors/enemies/summoner.gd:4）、`begin_stage`（scripts/main.gd:1545）、`_simulate`（scripts/main.gd:1746） 等 35 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/completion_v010.gd`、`tests/debug.gd`、`tests/expansion.gd`、`tests/pacing.gd`

#### `can_equip`

- **位置**：`scripts/systems/weapon_system.gd:37`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`state`：String
- **返回值**：声明为 `bool`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`can_move`（scripts/systems/backpack_system.gd:12）、`craft`（scripts/systems/cargo_system.gd:24）、`equip`（scripts/systems/weapon_system.gd:39）、`grid`（scripts/ui/equipment_page.gd:46）、`_get_drag_data`（scripts/ui/inventory_slot.gd:10）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `equip`

- **位置**：`scripts/systems/weapon_system.gd:39`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`slot`：int、`state`：String
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 43 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`move`（scripts/systems/backpack_system.gd:22）、`execute`（scripts/systems/developer_tools.gd:24）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：1 个分支判断；调用 `can_equip`、`erase`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/interwoven.gd`

#### `has_relic`

- **位置**：`scripts/systems/weapon_system.gd:45`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `bool`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_depth_relics`（scripts/main.gd:2661）、`execute`（scripts/systems/developer_tools.gd:24）、`render_choice`（scripts/systems/expedition_system.gd:89）、`resolve`（scripts/systems/expedition_system.gd:101）、`acquire`（scripts/systems/weapon_system.gd:47）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `acquire`

- **位置**：`scripts/systems/weapon_system.gd:47`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`world`：Node（默认 `null`）
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 52 行 `return true`；第 56 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`choose_relic`（scripts/main.gd:2528）、`choose_depth_relic`（scripts/main.gd:2681）、`execute`（scripts/systems/developer_tools.gd:24）、`resolve`（scripts/systems/expedition_system.gd:101）、`run`（tests/campaign_v08.gd:16） 等 11 处
- **关键算法/控制流**：3 个分支判断；调用 `has`、`has_relic`、`size`、`entries`、`append`、`toast`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/expansion.gd`、`tests/interwoven.gd`

#### `swap`

- **位置**：`scripts/systems/weapon_system.gd:58`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 70 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/interwoven.gd:22）、`run`（tests/interwoven_soak.gd:10）
- **关键算法/控制流**：4 个分支判断；调用 `switch_allowed`、`cancel`、`minf`、`ring`、`Color`、`play_sfx`、`owns`、`distance_to`、`hit`、`tutorial_hint`
- **状态变化**：`active`、`switch_cd`、`empowered`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/interwoven.gd`、`tests/interwoven_soak.gd`

#### `direction`

- **位置**：`scripts/systems/weapon_system.gd:72`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `Vector2`；函数体有 1 处 `return`：第 77 行 `return (nearest.position-world.player.position).normalized() if nearest else world.player.facing`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_overlay`（scripts/systems/depth_view.gd:77）、`fire`（scripts/systems/weapon_system.gd:79）
- **关键算法/控制流**：3 个分支判断；调用 `aim_position`、`normalized`、`distance_squared_to`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `fire`

- **位置**：`scripts/systems/weapon_system.gd:79`（成员函数，函数体 32 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/actors/ally.gd:42）、`_simulate`（scripts/main.gd:1746）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：14 个分支判断；调用 `current`、`direction`、`owns`、`else`、`get`、`ring`、`Color`、`duplicate`、`length`、`normalized` 等 18 个
- **状态变化**：`hits`、`empowered`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/interwoven.gd`

#### `interval`

- **位置**：`scripts/systems/weapon_system.gd:113`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_dps`（scripts/ui/character_sheet.gd:167）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/interwoven.gd`

#### `hit`

- **位置**：`scripts/systems/weapon_system.gd:115`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`enemy`：Node2D、`tag`：String、`amount`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`release`（scripts/systems/charged_attack.gd:21）、`hurt_enemy`（scripts/systems/combat_system.gd:39）、`execute`（scripts/systems/developer_tools.gd:24）、`use`（scripts/systems/item_system.gd:109）、`swap`（scripts/systems/weapon_system.gd:58） 等 7 处
- **关键算法/控制流**：6 个分支判断；调用 `get`、`apply`、`has`、`owns`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/interwoven.gd`

#### `on_dash`

- **位置**：`scripts/systems/weapon_system.gd:124`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/interwoven.gd:22）、`run`（tests/interwoven_soak.gd:10）
- **关键算法/控制流**：6 个分支判断；调用 `owns`、`size`、`append`、`distance_to`、`text`、`Color`
- **状态变化**：`empowered`、`echo_ready`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/interwoven.gd`、`tests/interwoven_soak.gd`

#### `tick`

- **位置**：`scripts/systems/weapon_system.gd:134`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float、`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：6 个分支判断；调用 `maxf`、`any`、`distance_to`、`size`、`apply`、`remove_at`
- **状态变化**：`switch_cd`、`echo_ready`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `ledger`

- **位置**：`scripts/systems/weapon_system.gd:147`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 152 行 `return "\n".join(lines)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_ending`（scripts/main.gd:1307）、`render_ending`（scripts/main.gd:1329）、`show_build`（scripts/main.gd:2539）、`resolve_ending`（scripts/systems/story_graph.gd:487）、`_draw`（scripts/ui/chapter_map.gd:140） 等 10 处
- **关键算法/控制流**：3 个分支判断；调用 `PackedStringArray`、`append`、`join`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/expansion.gd`、`tests/story.gd`

#### `rebuild_routes`

- **位置**：`scripts/systems/weapon_system.gd:154`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`move`（scripts/systems/backpack_system.gd:22）
- **关键算法/控制流**：1 个分支判断；调用 `clear`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

