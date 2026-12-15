# 代码手册 · 卷 3：界面层 scripts/ui/

> **自动生成，请勿手改。** 由 `python3 -m tools.docsite.codemanual` 从当前源码提取。
> 生成时间：2026-12-15T13:41:18+08:00 ｜ 基线提交：`d5c979f`（**有未提交改动**，本手册反映的是工作树内容。）
>
> 重新生成：`python3 tools/serve_docs.py --build`

界面层全部是 `Control` 或 `CanvasLayer` 子类，由 `game_ui.gd` 统一编排。`game_ui.setup()`按层级顺序挂载各子层，顺序即绘制顺序。

一个例外：`character_sheet.gd` 虽然放在 `ui/` 目录，却 `extends RefCounted`，是纯数据计算（状态表与升级增量预览），不是节点。

## 怎么读这一卷

每个函数固定给出十项：位置、用途、参数、返回值、调用时机、静态调用方、
关键算法与控制流、状态变化、边界条件、相关测试。其中：

- **用途**取自源码中紧邻函数定义的注释块。**源码没写注释的，这里如实写"源码未写注释"**，
  不代为编造。
- **静态调用方**来自全仓库文本匹配，**无法区分同名不同接收者的函数**。
  这是已知的度量缺陷（项目自己的 D-18 记录过同类错误），因此调用关系**必须点进源码确认**。
- **状态变化**只列出"写入了哪些本文件成员变量"，不声称写入了什么值。

---

本卷覆盖 **19** 个文件、**242** 个函数。

---

## `scripts/ui/achievement_page.gd`

**系统归属**：界面层 ｜ **行数**：255 ｜ **函数**：10

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/ui/achievement_page.gd:24`（成员函数，函数体 47 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `Vector2`、`new`、`Color`、`add_child`、`make_label`、`add_theme_constant_override`、`func`、`close`、`hide`
- **状态变化**：`world`、`title_label`、`summary_label`、`bar_fill`、`filter_row`、`back_button`、`scroll`、`list`、`hint_label`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `make_label`

- **位置**：`scripts/ui/achievement_page.gd:73`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`at`：Vector2、`size`：int、`color`：Color
- **返回值**：声明为 `Label`；函数体有 1 处 `return`：第 80 行 `return label`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/achievement_page.gd:24）、`setup`（scripts/ui/briefing_layer.gd:28）、`build_section`（scripts/ui/briefing_layer.gd:126）、`build_keys`（scripts/ui/briefing_layer.gd:161）、`_build_title_row`（scripts/ui/dialogue_layer.gd:131） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_font_size_override`、`add_theme_color_override`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `open`

- **位置**：`scripts/ui/achievement_page.gd:82`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`system_ref`：RefCounted、`close_cb`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`launch_run`（scripts/main.gd:748）、`handle_action_input`（scripts/main.gd:1638）、`list_backups`（scripts/systems/debug_director.gd:525）、`snapshot`（scripts/systems/developer_tools.gd:94） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `rebuild_filters`、`rebuild_list`、`show`、`queue_redraw`
- **状态变化**：`system`、`on_close`、`selected_category`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/dialogue_ui.gd`、`tests/features_v010.gd`

#### `close`

- **位置**：`scripts/ui/achievement_page.gd:91`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 93 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`save_impl`（scripts/systems/run_save.gd:69）、`setup`（scripts/ui/achievement_page.gd:24）、`_unhandled_input`（scripts/ui/achievement_page.gd:226）、`setup`（scripts/ui/briefing_layer.gd:28） 等 24 处
- **关键算法/控制流**：2 个分支判断；调用 `hide`、`is_valid`、`call`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/expansion.gd`

#### `rebuild_filters`

- **位置**：`scripts/ui/achievement_page.gd:98`（成员函数，函数体 32 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/achievement_page.gd:82）、`cycle_category`（scripts/ui/achievement_page.gd:245）
- **关键算法/控制流**：3 个分支判断；调用 `get_children`、`remove_child`、`queue_free`、`clear`、`append`、`get`、`totals`、`new`、`add_theme_font_size_override`、`Color` 等 16 个
- **状态变化**：`selected_category`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `rebuild_list`

- **位置**：`scripts/ui/achievement_page.gd:132`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 142 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/achievement_page.gd:82）、`rebuild_filters`（scripts/ui/achievement_page.gd:98）、`cycle_category`（scripts/ui/achievement_page.gd:245）
- **关键算法/控制流**：3 个分支判断；调用 `get_children`、`remove_child`、`queue_free`、`in_category`、`is_empty`、`new`、`add_theme_font_size_override`、`add_child`、`build_row`、`refresh_header`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `refresh_header`

- **位置**：`scripts/ui/achievement_page.gd:147`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild_list`（scripts/ui/achievement_page.gd:132）
- **关键算法/控制流**：0 个分支判断；调用 `totals`、`roundi`、`category_name`、`in_category`、`size`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_row`

- **位置**：`scripts/ui/achievement_page.gd:156`（成员函数，函数体 68 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`definition`：Dictionary
- **返回值**：声明为 `Control`；函数体有 1 处 `return`：第 224 行 `return panel`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild_list`（scripts/ui/achievement_page.gd:132）
- **关键算法/控制流**：2 个分支判断；调用 `is_unlocked`、`is_spoiler_locked`、`get`、`new`、`Color`、`set_border_width_all`、`set_corner_radius_all`、`add_theme_stylebox_override`、`add_theme_constant_override`、`add_child` 等 19 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_unhandled_input`

- **位置**：`scripts/ui/achievement_page.gd:226`（成员函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 228 行 `return`；第 242 行 `return`
- **调用时机**：输入事件未被界面消费时由引擎调用
- **静态调用方**：`run`（tests/achievements.gd:20）
- **关键算法/控制流**：3 个分支判断；调用 `close`、`cycle_category`、`maxi`、`get_viewport`、`set_input_as_handled`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `cycle_category`

- **位置**：`scripts/ui/achievement_page.gd:245`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`step`：int
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_unhandled_input`（scripts/ui/achievement_page.gd:226）、`run`（tests/achievements.gd:20）、`run`（tests/capture.gd:21）
- **关键算法/控制流**：2 个分支判断；调用 `append`、`find`、`size`、`rebuild_filters`、`rebuild_list`
- **状态变化**：`selected_category`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/capture.gd`

---

## `scripts/ui/battlefield_clip.gd`

**系统归属**：界面层 ｜ **行数**：8 ｜ **函数**：2

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `_ready`

- **位置**：`scripts/ui/battlefield_clip.gd:4`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：节点进入场景树后由引擎调用一次
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_process`

- **位置**：`scripts/ui/battlefield_clip.gd:6`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：每个渲染帧由引擎调用（delta 为秒）
- **静态调用方**：`run`（tests/features_v012.gd:14）、`run`（tests/features_v09.gd:18）、`run`（tests/markers_v012.gd:14）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/features_v012.gd`、`tests/features_v09.gd`、`tests/markers_v012.gd`

---

## `scripts/ui/briefing_layer.gd`

**系统归属**：界面层 ｜ **行数**：244 ｜ **函数**：8

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/briefings.json`

**依赖的脚本**：`scripts/systems/keymap_text.gd`、`scripts/ui/icon_vocabulary.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/ui/briefing_layer.gd:28`（成员函数，函数体 56 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`Color`、`Vector2`、`add_child`、`set_border_width_all`、`set_corner_radius_all`、`add_theme_stylebox_override`、`add_theme_constant_override`、`make_label`、`add_theme_font_size_override` 等 12 个
- **状态变化**：`scrim`、`panel`、`title_label`、`subtitle_label`、`scroll`、`list`、`always_button`、`start_button`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `make_label`

- **位置**：`scripts/ui/briefing_layer.gd:86`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`size`：int、`color`：Color
- **返回值**：声明为 `Label`；函数体有 1 处 `return`：第 91 行 `return label`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/achievement_page.gd:24）、`setup`（scripts/ui/briefing_layer.gd:28）、`build_section`（scripts/ui/briefing_layer.gd:126）、`build_keys`（scripts/ui/briefing_layer.gd:161）、`_build_title_row`（scripts/ui/dialogue_layer.gd:131） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_font_size_override`、`add_theme_color_override`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `open`

- **位置**：`scripts/ui/briefing_layer.gd:94`（成员函数，函数体 17 行）
- **用途**：打开说明。texts 已经由调用方替换过占位符。
- **参数**：`texts`：Dictionary、`keys`：Array、`on_close`：Callable、`show_checkbox`：bool（默认 `true`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`launch_run`（scripts/main.gd:748）、`handle_action_input`（scripts/main.gd:1638）、`list_backups`（scripts/systems/debug_director.gd:525）、`snapshot`（scripts/systems/developer_tools.gd:94） 等 27 处
- **关键算法/控制流**：3 个分支判断；调用 `get`、`get_children`、`remove_child`、`queue_free`、`add_child`、`build_section`、`is_empty`、`build_keys`、`show`、`grab_focus`
- **状态变化**：`on_done`、`skip_future`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/dialogue_ui.gd`、`tests/features_v010.gd`

#### `close`

- **位置**：`scripts/ui/briefing_layer.gd:113`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 115 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`save_impl`（scripts/systems/run_save.gd:69）、`setup`（scripts/ui/achievement_page.gd:24）、`_unhandled_input`（scripts/ui/achievement_page.gd:226）、`setup`（scripts/ui/briefing_layer.gd:28） 等 24 处
- **关键算法/控制流**：2 个分支判断；调用 `hide`、`is_valid`、`call`
- **状态变化**：`skip_future`、`on_done`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/expansion.gd`

#### `build_section`

- **位置**：`scripts/ui/briefing_layer.gd:126`（成员函数，函数体 33 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`section`：Dictionary
- **返回值**：声明为 `Control`；函数体有 1 处 `return`：第 159 行 `return row`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/briefing_layer.gd:94）
- **关键算法/控制流**：2 个分支判断；调用 `new`、`add_theme_constant_override`、`has`、`texture`、`get`、`label_for`、`Vector2`、`add_child`、`make_label`、`Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_keys`

- **位置**：`scripts/ui/briefing_layer.gd:161`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`keys`：Array
- **返回值**：声明为 `Control`；函数体有 1 处 `return`：第 176 行 `return column`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/briefing_layer.gd:94）
- **关键算法/控制流**：1 个分支判断；调用 `new`、`add_theme_constant_override`、`make_label`、`Color`、`add_child`、`entries`、`strip_edges`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_unhandled_input`

- **位置**：`scripts/ui/briefing_layer.gd:178`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 180 行 `return`
- **调用时机**：输入事件未被界面消费时由引擎调用
- **静态调用方**：`run`（tests/achievements.gd:20）
- **关键算法/控制流**：2 个分支判断；调用 `close`、`get_viewport`、`set_input_as_handled`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `_draw`

- **位置**：`scripts/ui/briefing_layer.gd:192`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/chapter_map.gd`

**系统归属**：界面层 ｜ **行数**：236 ｜ **函数**：9

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `right_column`

- **位置**：`scripts/ui/chapter_map.gd:36`（静态函数，函数体 21 行）
- **用途**：右栏各段的基线（相对 LEDGER_RECT 顶边）。 truncated 为真表示账本放不下，最后画的是"……共 N 条"那一行——它也要占一行的高度， 这正是上一版出重叠的地方。
- **参数**：`ledger_lines`：int、`relation_rows`：int（默认 `0`）、`ending_rows`：int（默认 `0`）
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 50 行 `return {`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/ui/chapter_map.gd:140）、`run`（tests/overlay.gd:137）
- **关键算法/控制流**：2 个分支判断；调用 `maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/overlay.gd`

#### `setup`

- **位置**：`scripts/ui/chapter_map.gd:59`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `Vector2`、`hide`、`new`、`add_theme_constant_override`、`add_child`、`func`、`close`
- **状态变化**：`world`、`tabs`、`close_button`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `open`

- **位置**：`scripts/ui/chapter_map.gd:76`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`graph_ref`：RefCounted、`archive_ref`：RefCounted、`route_id`：String、`close_cb`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`launch_run`（scripts/main.gd:748）、`handle_action_input`（scripts/main.gd:1638）、`list_backups`（scripts/systems/debug_director.gd:525）、`snapshot`（scripts/systems/developer_tools.gd:94） 等 27 处
- **关键算法/控制流**：1 个分支判断；调用 `route_ids`、`maxi`、`find`、`rebuild_tabs`、`show`、`queue_redraw`、`grab_focus`
- **状态变化**：`graph`、`archive`、`on_close`、`route_ids`、`selected`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/dialogue_ui.gd`、`tests/features_v010.gd`

#### `close`

- **位置**：`scripts/ui/chapter_map.gd:87`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`save_impl`（scripts/systems/run_save.gd:69）、`setup`（scripts/ui/achievement_page.gd:24）、`_unhandled_input`（scripts/ui/achievement_page.gd:226）、`setup`（scripts/ui/briefing_layer.gd:28） 等 24 处
- **关键算法/控制流**：1 个分支判断；调用 `hide`、`is_valid`、`call`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/expansion.gd`

#### `rebuild_tabs`

- **位置**：`scripts/ui/chapter_map.gd:92`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/chapter_map.gd:76）、`_unhandled_input`（scripts/ui/chapter_map.gd:115）
- **关键算法/控制流**：2 个分支判断；调用 `get_children`、`queue_free`、`size`、`new`、`route_meta`、`get`、`add_theme_font_size_override`、`func`、`queue_redraw`、`add_child`
- **状态变化**：`selected`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `chapters_of`

- **位置**：`scripts/ui/chapter_map.gd:108`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`route_id`：String
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 113 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/ui/chapter_map.gd:140）
- **关键算法/控制流**：2 个分支判断；调用 `route_of`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_unhandled_input`

- **位置**：`scripts/ui/chapter_map.gd:115`（成员函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 117 行 `return`
- **调用时机**：输入事件未被界面消费时由引擎调用
- **静态调用方**：`run`（tests/achievements.gd:20）
- **关键算法/控制流**：5 个分支判断；调用 `close`、`get_viewport`、`set_input_as_handled`、`size`、`rebuild_tabs`、`queue_redraw`
- **状态变化**：`selected`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `node_color`

- **位置**：`scripts/ui/chapter_map.gd:133`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`state`：String
- **返回值**：声明为 `Color`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/ui/chapter_map.gd:140）
- **关键算法/控制流**：1 个分支判断；调用 `Color`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw`

- **位置**：`scripts/ui/chapter_map.gd:140`（成员函数，函数体 96 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 142 行 `return`
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：22 个分支判断；调用 `is_instance_valid`、`is_empty`、`draw_rect`、`Rect2`、`Color`、`draw_string`、`Vector2`、`route_meta`、`get`、`chapters_of` 等 26 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/character_sheet.gd`

**系统归属**：界面层 ｜ **行数**：181 ｜ **函数**：8

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/upgrades.json`

**依赖的脚本**：`scripts/systems/keymap_text.gd`


### 函数清单

#### `field_value`

- **位置**：`scripts/ui/character_sheet.gd:18`（静态函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`key`：String
- **返回值**：声明为 `float`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：1 个分支判断；调用 `maxf`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `format_value`

- **位置**：`scripts/ui/character_sheet.gd:24`（静态函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`key`：String、`value`：float
- **返回值**：声明为 `String`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：1 个分支判断；调用 `roundi`、`absf`、`roundf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `upgrade_preview`

- **位置**：`scripts/ui/character_sheet.gd:33`（静态函数，函数体 64 行）
- **用途**：升级预览：把 effects 应用到一组临时数值上，返回每一行的“当前 → 之后（+增量）”。
- **参数**：`world`：Node、`offer`：Dictionary
- **返回值**：声明为 `String`；函数体有 3 处 `return`：第 38 行 `return "%s：%s → 已解锁｜%s"%[str(offer.get("name",id)),"已解锁" if id in world.player.unlocked_patterns else "未解锁",str(offer.ge`；第 39 行 `return str(offer.get("description", ""))`；第 97 行 `return "｜".join(lines)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`reopen_upgrade`（scripts/main.gd:2445）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：4 个分支判断；调用 `get`、`is_empty`、`append`、`_num`、`maxf`、`_sec`、`minf`、`mini`、`_pct`、`roundi` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v040.gd`

#### `sheet_text`

- **位置**：`scripts/ui/character_sheet.gd:100`（静态函数，函数体 65 行）
- **用途**：Tab 面板正文：完整角色状态（含资源循环、道具、遗物、场地与统计）。
- **参数**：`world`：Node
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 165 行 `return "\n".join(lines)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_build`（scripts/main.gd:2539）、`run`（tests/dialogue_ui.gd:131）、`run`（tests/hud_regression.gd:30）、`run`（tests/v040.gd:37）
- **关键算法/控制流**：16 个分支判断；调用 `append`、`ceili`、`roundi`、`xp_needed`、`format_value`、`field_value`、`_dps`、`current`、`_num`、`get` 等 30 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/hud_regression.gd`、`tests/v040.gd`

#### `_dps`

- **位置**：`scripts/ui/character_sheet.gd:167`（静态函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `float`；函数体有 2 处 `return`：第 171 行 `return p.damage*float(weapon.power)*(p.shots if weapon.kind=="ranged" else 1)/maxf(.01,world.weapons.interval(world))`；第 172 行 `return p.damage * p.shots * (1.0 / maxf(0.01, p.interval))`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：1 个分支判断；调用 `current`、`maxf`、`interval`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_num`

- **位置**：`scripts/ui/character_sheet.gd:174`（静态函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：float
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 175 行 `return "%.0f" % value if absf(value - roundf(value)) < 0.05 else "%.1f" % value`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`upgrade_preview`（scripts/ui/character_sheet.gd:33）、`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：0 个分支判断；调用 `absf`、`roundf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_sec`

- **位置**：`scripts/ui/character_sheet.gd:177`（静态函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：float
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 178 行 `return "%.2f 秒" % value`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`upgrade_preview`（scripts/ui/character_sheet.gd:33）、`sheet_text`（scripts/ui/character_sheet.gd:100）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_pct`

- **位置**：`scripts/ui/character_sheet.gd:180`（静态函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：float
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 181 行 `return "%d%%" % roundi(value * 100.0)`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`upgrade_preview`（scripts/ui/character_sheet.gd:33）
- **关键算法/控制流**：0 个分支判断；调用 `roundi`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/debug_sidebar.gd`

**系统归属**：界面层 ｜ **行数**：493 ｜ **函数**：43

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/debug_director.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/ui/debug_sidebar.gd:41`（成员函数，函数体 39 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`Color`、`Vector2`、`add_child`、`set_border_width_all`、`set_corner_radius_all`、`add_theme_stylebox_override`、`add_theme_constant_override`、`build_header`、`build_toolbar` 等 11 个
- **状态变化**：`world`、`backdrop`、`panel`、`scroll`、`list`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `build_header`

- **位置**：`scripts/ui/debug_sidebar.gd:82`（成员函数，函数体 21 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `HBoxContainer`；函数体有 1 处 `return`：第 103 行 `return row`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/debug_sidebar.gd:41）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_constant_override`、`Color`、`Vector2`、`add_child`、`add_theme_font_size_override`、`add_theme_color_override`、`make_button`、`close_sidebar`
- **状态变化**：`title_label`、`badge`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_toolbar`

- **位置**：`scripts/ui/debug_sidebar.gd:105`（成员函数，函数体 18 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `VBoxContainer`；函数体有 1 处 `return`：第 123 行 `return row`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/debug_sidebar.gd:41）
- **关键算法/控制流**：1 个分支判断；调用 `new`、`add_theme_constant_override`、`Vector2`、`add_theme_font_size_override`、`func`、`apply_filter`、`add_child`、`make_button`、`select_category`
- **状态变化**：`search`、`category_row`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_footer`

- **位置**：`scripts/ui/debug_sidebar.gd:125`（成员函数，函数体 25 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `VBoxContainer`；函数体有 1 处 `return`：第 150 行 `return column`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/debug_sidebar.gd:41）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_constant_override`、`add_theme_font_size_override`、`add_theme_color_override`、`Color`、`add_child`、`make_button`、`end_session`、`confirm_danger`
- **状态变化**：`status_label`、`danger_row`、`danger_label`、`confirm_button`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `make_button`

- **位置**：`scripts/ui/debug_sidebar.gd:152`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`text`：String、`callback`：Callable
- **返回值**：声明为 `Button`；函数体有 1 处 `return`：第 161 行 `return control`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_header`（scripts/ui/debug_sidebar.gd:82）、`build_toolbar`（scripts/ui/debug_sidebar.gd:105）、`build_footer`（scripts/ui/debug_sidebar.gd:125）、`add_row`（scripts/ui/debug_sidebar.gd:212）、`build_developer_rows`（scripts/ui/debug_sidebar.gd:436）
- **关键算法/控制流**：1 个分支判断；调用 `new`、`add_theme_font_size_override`、`func`、`play_sfx`、`call`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `open`

- **位置**：`scripts/ui/debug_sidebar.gd:165`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`launch_run`（scripts/main.gd:748）、`handle_action_input`（scripts/main.gd:1638）、`list_backups`（scripts/systems/debug_director.gd:525）、`snapshot`（scripts/systems/developer_tools.gd:94） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `rebuild`、`grab_focus`、`note`、`refresh_status`
- **状态变化**：`selected_category`、`pending_danger`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/dialogue_ui.gd`、`tests/features_v010.gd`

#### `close_sidebar`

- **位置**：`scripts/ui/debug_sidebar.gd:176`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 178 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_header`（scripts/ui/debug_sidebar.gd:82）、`_unhandled_key_input`（scripts/ui/debug_sidebar.gd:182）、`hide_debug`（scripts/ui/game_ui.gd:596）、`cancel_transient`（scripts/ui/game_ui.gd:603）、`capture_v031`（tests/capture.gd:138） 等 6 处
- **关键算法/控制流**：1 个分支判断；调用 `leave_debug_overlay`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/debug.gd`

#### `_unhandled_key_input`

- **位置**：`scripts/ui/debug_sidebar.gd:182`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 184 行 `return`
- **调用时机**：按键事件未被消费时由引擎调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：2 个分支判断；调用 `is_action_pressed`、`close_sidebar`、`get_viewport`、`set_input_as_handled`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`

#### `select_category`

- **位置**：`scripts/ui/debug_sidebar.gd:191`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_toolbar`（scripts/ui/debug_sidebar.gd:105）、`capture_v031`（tests/capture.gd:138）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `apply_filter`
- **状态变化**：`selected_category`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/capture.gd`、`tests/debug.gd`

#### `apply_filter`

- **位置**：`scripts/ui/debug_sidebar.gd:195`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_toolbar`（scripts/ui/debug_sidebar.gd:105）、`select_category`（scripts/ui/debug_sidebar.gd:191）、`rebuild`（scripts/ui/debug_sidebar.gd:252）、`capture_v031`（tests/capture.gd:138）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：1 个分支判断；调用 `strip_edges`、`to_lower`、`find`、`refresh_status`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/capture.gd`、`tests/debug.gd`

#### `visible_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:205`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array[Dictionary]`；函数体有 1 处 `return`：第 210 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh_status`（scripts/ui/debug_sidebar.gd:418）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：2 个分支判断；调用 `append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `add_row`

- **位置**：`scripts/ui/debug_sidebar.gd:212`（成员函数，函数体 38 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`category`：String、`title`：String、`subtitle`：String、`tags`：String、`actions`：Array
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_route_rows`（scripts/ui/debug_sidebar.gd:268）、`build_chapter_rows`（scripts/ui/debug_sidebar.gd:276）、`build_ending_rows`（scripts/ui/debug_sidebar.gd:290）、`build_legacy_rows`（scripts/ui/debug_sidebar.gd:297）、`build_difficulty_rows`（scripts/ui/debug_sidebar.gd:309） 等 10 处
- **关键算法/控制流**：2 个分支判断；调用 `new`、`Color`、`set_border_width_all`、`set_corner_radius_all`、`add_theme_stylebox_override`、`add_theme_constant_override`、`add_child`、`add_theme_font_size_override`、`add_theme_color_override`、`make_button` 等 13 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `rebuild`

- **位置**：`scripts/ui/debug_sidebar.gd:252`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`clear_combat_enemies`（scripts/main.gd:1627）、`_simulate`（scripts/main.gd:1746）、`tick`（scripts/systems/reaction_system.gd:58）、`restore_impl`（scripts/systems/run_save.gd:143） 等 16 处
- **关键算法/控制流**：1 个分支判断；调用 `get_children`、`remove_child`、`queue_free`、`clear`、`build_route_rows`、`build_chapter_rows`、`build_ending_rows`、`build_legacy_rows`、`build_difficulty_rows`、`build_combat_rows` 等 14 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/difficulty.gd`、`tests/expansion.gd`、`tests/features_v010.gd`、`tests/features_v012.gd`

#### `build_route_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:268`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild`（scripts/ui/debug_sidebar.gd:252）
- **关键算法/控制流**：1 个分支判断；调用 `route_progress_text`、`route_meta`、`get`、`add_row`、`jump_chapter`、`current_of_route`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_chapter_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:276`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild`（scripts/ui/debug_sidebar.gd:252）
- **关键算法/控制流**：3 个分支判断；调用 `chapter`、`get`、`kind_label`、`has`、`is_empty`、`add_row`、`title_of`、`jump_chapter`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_ending_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:290`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild`（scripts/ui/debug_sidebar.gd:252）
- **关键算法/控制流**：1 个分支判断；调用 `get`、`add_row`、`jump_ending`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_legacy_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:297`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild`（scripts/ui/debug_sidebar.gd:252）
- **关键算法/控制流**：3 个分支判断；调用 `jump_legacy`、`append`、`size`、`add_row`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_difficulty_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:309`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild`（scripts/ui/debug_sidebar.gd:252）
- **关键算法/控制流**：1 个分支判断；调用 `add_row`、`set_difficulty`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_combat_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:320`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild`（scripts/ui/debug_sidebar.gd:252）
- **关键算法/控制流**：1 个分支判断；调用 `state_label`、`combat_actions`、`add_row`、`run_action`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_achievement_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:327`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild`（scripts/ui/debug_sidebar.gd:252）
- **关键算法/控制流**：0 个分支判断；调用 `real_progress_summary`、`sandbox_progress_summary`、`add_row`、`open_achievements`、`size`、`join`、`slice`、`maxi`、`refresh_all`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_save_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:337`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild`（scripts/ui/debug_sidebar.gd:252）
- **关键算法/控制流**：0 个分支判断；调用 `real_progress_summary`、`sandbox_progress_summary`、`add_row`、`list_backups`、`restore_backup`、`reset_sandbox`、`reset_run`、`arm_danger`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `jump_chapter`

- **位置**：`scripts/ui/debug_sidebar.gd:351`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`chapter_id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_route_rows`（scripts/ui/debug_sidebar.gd:268）、`build_chapter_rows`（scripts/ui/debug_sidebar.gd:276）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `jump_ending`

- **位置**：`scripts/ui/debug_sidebar.gd:354`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`ending_id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_ending_rows`（scripts/ui/debug_sidebar.gd:290）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `jump_legacy`

- **位置**：`scripts/ui/debug_sidebar.gd:357`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`mode_id`：String、`difficulty`：String、`stage_index`：int、`cycle`：int（默认 `0`）
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_legacy_rows`（scripts/ui/debug_sidebar.gd:297）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `set_difficulty`

- **位置**：`scripts/ui/debug_sidebar.gd:360`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`difficulty`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`start_run`（scripts/main.gd:774）、`setup`（scripts/systems/audio_system.gd:39）、`build_difficulty_rows`（scripts/ui/debug_sidebar.gd:309）、`run`（tests/debug.gd:29） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 `invoke`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`、`tests/expansion.gd`

#### `run_action`

- **位置**：`scripts/ui/debug_sidebar.gd:363`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`action_id`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_combat_rows`（scripts/ui/debug_sidebar.gd:320）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`、`run_combat_action`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `reset_run`

- **位置**：`scripts/ui/debug_sidebar.gd:366`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`start_run`（scripts/main.gd:774）、`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `reset_sandbox`

- **位置**：`scripts/ui/debug_sidebar.gd:369`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `restore_backup`

- **位置**：`scripts/ui/debug_sidebar.gd:372`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`、`restore_latest_backup`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `list_backups`

- **位置**：`scripts/ui/debug_sidebar.gd:375`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_latest_backup`（scripts/systems/debug_director.gd:578）、`real_progress_summary`（scripts/systems/debug_director.gd:605）、`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `note`、`size`、`join`、`is_empty`、`refresh_all`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `open_achievements`

- **位置**：`scripts/ui/debug_sidebar.gd:380`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 383 行 `return "打开成就页（调试会话内为沙盒成就）")`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_achievement_rows`（scripts/ui/debug_sidebar.gd:327）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`、`show_achievements`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `end_session`

- **位置**：`scripts/ui/debug_sidebar.gd:385`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 389 行 `return "结束调试会话并返回标题（真实进度未被改动）")`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_footer`（scripts/ui/debug_sidebar.gd:125）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`、`exit_session`、`show_menu`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `arm_danger`

- **位置**：`scripts/ui/debug_sidebar.gd:392`（成员函数，函数体 4 行）
- **用途**：危险操作的两步确认：第一次点击只是“武装”，必须再点确认按钮才会执行。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_save_rows`（scripts/ui/debug_sidebar.gd:337）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 `real_progress_summary`、`grab_focus`
- **状态变化**：`pending_danger`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/debug.gd`

#### `confirm_danger`

- **位置**：`scripts/ui/debug_sidebar.gd:398`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 400 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_footer`（scripts/ui/debug_sidebar.gd:125）、`run`（tests/debug.gd:29）
- **关键算法/控制流**：1 个分支判断；调用 `invoke`、`clear_real_progress`
- **状态变化**：`pending_danger`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `invoke`

- **位置**：`scripts/ui/debug_sidebar.gd:405`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`action`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`jump_chapter`（scripts/ui/debug_sidebar.gd:351）、`jump_ending`（scripts/ui/debug_sidebar.gd:354）、`jump_legacy`（scripts/ui/debug_sidebar.gd:357）、`set_difficulty`（scripts/ui/debug_sidebar.gd:360）、`run_action`（scripts/ui/debug_sidebar.gd:363） 等 13 处
- **关键算法/控制流**：1 个分支判断；调用 `leave_debug_overlay`、`call`、`toast`、`refresh_all`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/debug.gd`

#### `refresh_all`

- **位置**：`scripts/ui/debug_sidebar.gd:414`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_achievement_rows`（scripts/ui/debug_sidebar.gd:327）、`list_backups`（scripts/ui/debug_sidebar.gd:375）、`invoke`（scripts/ui/debug_sidebar.gd:405）
- **关键算法/控制流**：1 个分支判断；调用 `rebuild`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `refresh_status`

- **位置**：`scripts/ui/debug_sidebar.gd:418`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 420 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/debug_sidebar.gd:165）、`apply_filter`（scripts/ui/debug_sidebar.gd:195）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`、`visible_rows`、`size`、`real_progress_summary`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `state_label`

- **位置**：`scripts/ui/debug_sidebar.gd:427`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`state`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 428 行 `return {"playing": "战斗中（打开侧边栏时已冻结）", "paused": "暂停", "story": "剧情/章节卡", "menu": "标题", "lost": "失败", "won": "通关", "ending`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_combat_rows`（scripts/ui/debug_sidebar.gd:320）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `kind_label`

- **位置**：`scripts/ui/debug_sidebar.gd:430`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`kind`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 431 行 `return {"survive": "生存", "purge": "肃清", "defend": "守灯", "duel": "决斗"}.get(kind, kind)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_chapter_rows`（scripts/ui/debug_sidebar.gd:276）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tool_action`

- **位置**：`scripts/ui/debug_sidebar.gd:433`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`command`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_developer_rows`（scripts/ui/debug_sidebar.gd:436）
- **关键算法/控制流**：0 个分支判断；调用 `invoke`、`execute`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `build_developer_rows`

- **位置**：`scripts/ui/debug_sidebar.gd:436`（成员函数，函数体 33 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`rebuild`（scripts/ui/debug_sidebar.gd:252）
- **关键算法/控制流**：15 个分支判断；调用 `add_row`、`back`、`get_child`、`new`、`Vector2`、`add_child`、`make_button`、`tool_action`、`strip_edges`、`contains` 等 13 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `add_tool`

- **位置**：`scripts/ui/debug_sidebar.gd:470`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`title`：String、`command`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_developer_rows`（scripts/ui/debug_sidebar.gd:436）
- **关键算法/控制流**：6 个分支判断；调用 `split`、`add_row`、`bind`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_process`

- **位置**：`scripts/ui/debug_sidebar.gd:482`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：每个渲染帧由引擎调用（delta 为秒）
- **静态调用方**：`run`（tests/features_v012.gd:14）、`run`（tests/features_v09.gd:18）、`run`（tests/markers_v012.gd:14）
- **关键算法/控制流**：2 个分支判断；调用 `is_instance_valid`、`snapshot`
- **状态变化**：`monitor_left`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/features_v012.gd`、`tests/features_v09.gd`、`tests/markers_v012.gd`

---

## `scripts/ui/dialogue_layer.gd`

**系统归属**：界面层 ｜ **行数**：426 ｜ **函数**：26

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/keymap_text.gd`、`scripts/ui/dialogue_portrait.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/ui/dialogue_layer.gd:65`（成员函数，函数体 29 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`Color`、`Vector2`、`add_child`、`set_border_width_all`、`set_corner_radius_all`、`add_theme_stylebox_override`、`add_theme_constant_override`、`_build_title_row`、`_build_speaker_layer` 等 14 个
- **状态变化**：`world`、`scrim`、`panel`、`fitted_size`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `fit_to_canvas`

- **位置**：`scripts/ui/dialogue_layer.gd:101`（成员函数，函数体 25 行）
- **用途**：按当前逻辑画布重排面板。默认画布是 1280×800，此时等价于常量 PANEL_RECT； 画布更窄（小窗口/测试改 content_scale_size）时整块面板等比收紧， 立绘与正文区一起让位，绝不把内容推到屏幕外。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 104 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/dialogue_layer.gd:65）、`_apply_motion`（scripts/ui/dialogue_layer.gd:255）、`tick`（scripts/ui/dialogue_layer.gd:380）
- **关键算法/控制流**：2 个分支判断；调用 `is_inside_tree`、`get_viewport_rect`、`Vector2`、`minf`、`maxf`、`_refresh_hint`
- **状态变化**：`fitted_size`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_build_title_row`

- **位置**：`scripts/ui/dialogue_layer.gd:131`（成员函数，函数体 11 行）
- **用途**：1 标题条：章节名占满剩余宽度并省略，进度固定在右端，二者不会互相挤压。
- **参数**：无
- **返回值**：声明为 `Control`；函数体有 1 处 `return`：第 142 行 `return row`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`setup`（scripts/ui/dialogue_layer.gd:65）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_constant_override`、`Vector2`、`make_label`、`Color`、`add_child`
- **状态变化**：`title_label`、`progress`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_build_speaker_layer`

- **位置**：`scripts/ui/dialogue_layer.gd:145`（成员函数，函数体 21 行）
- **用途**：2 说话人信息层：强调条 + 姓名 + 身份·关系。"谁在说话"只在这里出现一次。
- **参数**：无
- **返回值**：声明为 `Control`；函数体有 1 处 `return`：第 166 行 `return row`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`setup`（scripts/ui/dialogue_layer.gd:65）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_constant_override`、`Vector2`、`Color`、`add_child`、`make_label`
- **状态变化**：`accent`、`speaker_label`、`role_label`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_build_reading_area`

- **位置**：`scripts/ui/dialogue_layer.gd:169`（成员函数，函数体 22 行）
- **用途**：3 阅读区：左边立绘，右边固定高度的正文滚动区。
- **参数**：无
- **返回值**：声明为 `Control`；函数体有 1 处 `return`：第 191 行 `return row`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`setup`（scripts/ui/dialogue_layer.gd:65）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_constant_override`、`Vector2`、`add_child`、`make_label`、`Color`
- **状态变化**：`portrait`、`scroll`、`body`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_build_footer`

- **位置**：`scripts/ui/dialogue_layer.gd:194`（成员函数，函数体 20 行）
- **用途**：4 页脚：提示占满剩余宽度，跳过按钮固定在右端。
- **参数**：无
- **返回值**：声明为 `Control`；函数体有 1 处 `return`：第 214 行 `return row`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`setup`（scripts/ui/dialogue_layer.gd:65）
- **关键算法/控制流**：1 个分支判断；调用 `new`、`add_theme_constant_override`、`Vector2`、`make_label`、`Color`、`add_child`、`add_theme_font_size_override`、`func`、`play_sfx`、`skip_all`
- **状态变化**：`hint`、`skip_button`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `speaker_value`

- **位置**：`scripts/ui/dialogue_layer.gd:217`（成员函数，函数体 1 行）
- **用途**：当前行的说话人原文（空串表示旁白）。测试与界面共用同一个判定入口。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 218 行 `return speaker_name`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/dialogue_ui.gd:131）、`dump`（tests/repro.gd:41）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/repro.gd`

#### `is_narration`

- **位置**：`scripts/ui/dialogue_layer.gd:220`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 221 行 `return speaker_name.strip_edges() == ""`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/dialogue_ui.gd:131）、`dump`（tests/repro.gd:41）
- **关键算法/控制流**：0 个分支判断；调用 `strip_edges`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/repro.gd`

#### `make_label`

- **位置**：`scripts/ui/dialogue_layer.gd:223`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`size`：int、`color`：Color、`align`：int（默认 `HORIZONTAL_ALIGNMENT_LEFT`）
- **返回值**：声明为 `Label`；函数体有 1 处 `return`：第 229 行 `return label`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/achievement_page.gd:24）、`setup`（scripts/ui/briefing_layer.gd:28）、`build_section`（scripts/ui/briefing_layer.gd:126）、`build_keys`（scripts/ui/briefing_layer.gd:161）、`_build_title_row`（scripts/ui/dialogue_layer.gd:131） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_font_size_override`、`add_theme_color_override`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `play`

- **位置**：`scripts/ui/dialogue_layer.gd:234`（成员函数，函数体 19 行）
- **用途**：播放一组对话行；行结构为 {who, text}，who 为空表示旁白。结束后调用 on_finish。
- **参数**：`title`：String、`line_data`：Array、`on_finish`：Callable
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 247 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`configure`（scripts/actors/actor_base.gd:25）、`animate_tick`（scripts/actors/actor_base.gd:79）、`configure_identity`（scripts/actors/enemies/chapter_boss.gd:24）、`play_sfx`（scripts/systems/audio_system.gd:104）、`start_playlist_asset`（scripts/systems/audio_system.gd:151） 等 11 处
- **关键算法/控制流**：5 个分支判断；调用 `append`、`get`、`is_empty`、`hide`、`is_valid`、`call`、`show`、`_apply_motion`、`advance`
- **状态变化**：`lines`、`on_done`、`playing`、`index`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/repro.gd`、`tests/v041_shots.gd`

#### `_apply_motion`

- **位置**：`scripts/ui/dialogue_layer.gd:255`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`play`（scripts/ui/dialogue_layer.gd:234）
- **关键算法/控制流**：1 个分支判断；调用 `fit_to_canvas`、`bool`、`Color`、`create_tween`、`set_parallel`、`tween_property`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `advance`

- **位置**：`scripts/ui/dialogue_layer.gd:267`（成员函数，函数体 21 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 3 处 `return`：第 269 行 `return`；第 274 行 `return`；第 278 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`advance_story`（scripts/main.gd:1297）、`complete`（scripts/systems/story_graph.gd:473）、`play`（scripts/ui/dialogue_layer.gd:234）、`_unhandled_input`（scripts/ui/dialogue_layer.gd:400）、`advance_dialogue`（scripts/ui/game_ui.gd:340） 等 13 处
- **关键算法/控制流**：3 个分支判断；调用 `length`、`size`、`finish`、`_apply_speaker`、`_refresh_hint`
- **状态变化**：`shown`、`follow_scroll`、`index`、`full_text`、`speaker_name`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/capture.gd`、`tests/dialogue_ui.gd`、`tests/field.gd`、`tests/overlay.gd`

#### `_apply_speaker`

- **位置**：`scripts/ui/dialogue_layer.gd:291`（成员函数，函数体 8 行）
- **用途**：说话人信息层与立绘层共用同一份数据；缺字段时用中性缺省，绝不把旁白当成某个角色。
- **参数**：`name`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`advance`（scripts/ui/dialogue_layer.gd:267）
- **关键算法/控制流**：0 个分支判断；调用 `strip_edges`、`speaker_info`、`Color`、`get`、`add_theme_color_override`、`set_speaker`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `speaker_info`

- **位置**：`scripts/ui/dialogue_layer.gd:302`（成员函数，函数体 5 行）
- **用途**：数据来源是 story.json 的 speakers 表；没有剧情系统时返回空表（界面走中性缺省）。
- **参数**：`name`：String
- **返回值**：声明为 `Dictionary`；函数体有 3 处 `return`：第 304 行 `return {}`；第 306 行 `return world.speaker_info(name)`；第 307 行 `return {}`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_apply_speaker`（scripts/ui/dialogue_layer.gd:291）、`speaker_line`（scripts/ui/game_ui.gd:501）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：2 个分支判断；调用 `strip_edges`、`is_instance_valid`、`has_method`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `skip_all`

- **位置**：`scripts/ui/dialogue_layer.gd:309`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 311 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_build_footer`（scripts/ui/dialogue_layer.gd:194）、`_unhandled_input`（scripts/ui/dialogue_layer.gd:400）、`skip_dialogue`（scripts/ui/game_ui.gd:343）
- **关键算法/控制流**：1 个分支判断；调用 `length`、`finish`
- **状态变化**：`shown`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `cancel`

- **位置**：`scripts/ui/dialogue_layer.gd:316`（成员函数，函数体 8 行）
- **用途**：调试跳转前的硬取消：丢弃回调，避免旧章节的对白结束后把流程推进下去。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`tick`（scripts/systems/charged_attack.gd:14）、`release`（scripts/systems/charged_attack.gd:21）、`execute`（scripts/systems/developer_tools.gd:24）、`swap`（scripts/systems/weapon_system.gd:58） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 `hide`
- **状态变化**：`playing`、`on_done`、`lines`、`index`、`full_text`、`speaker_name`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/acts.gd`、`tests/dialogue_ui.gd`、`tests/difficulty.gd`、`tests/overlay.gd`

#### `finish`

- **位置**：`scripts/ui/dialogue_layer.gd:326`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`simulate`（scripts/main.gd:1741）、`on_player_died`（scripts/main.gd:2389）、`stage_cleared`（scripts/main.gd:2396）、`digest`（scripts/systems/run_save.gd:222）、`advance`（scripts/ui/dialogue_layer.gd:267） 等 7 处
- **关键算法/控制流**：1 个分支判断；调用 `hide`、`is_valid`、`call`
- **状态变化**：`playing`、`on_done`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/shots.gd`

#### `body_content_height`

- **位置**：`scripts/ui/dialogue_layer.gd:341`（成员函数，函数体 1 行）
- **用途**：正文超出阅读区高度时必须能回看：这是"必要时可滚动"的可测谓词。  不能用 body.size.y 判断：ScrollContainer 会把子节点的实际尺寸撑到至少等于自己， 于是 size.y == 容器高，但文字的真实高度更大——此时内容顶部会被裁掉却"检测不到溢出"。 真实内容高度只能取 get_combined_minimum_size()。
- **参数**：无
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 342 行 `return body.get_combined_minimum_size().y if is_instance_valid(body) else 0.0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`body_overflowing`（scripts/ui/dialogue_layer.gd:344）、`max_scroll`（scripts/ui/dialogue_layer.gd:347）
- **关键算法/控制流**：0 个分支判断；调用 `get_combined_minimum_size`、`is_instance_valid`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `body_overflowing`

- **位置**：`scripts/ui/dialogue_layer.gd:344`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 345 行 `return is_instance_valid(scroll) and body_content_height() > scroll.size.y + 0.5`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`scroll_body`（scripts/ui/dialogue_layer.gd:352）、`has_hidden_above`（scripts/ui/dialogue_layer.gd:361）、`at_scroll_bottom`（scripts/ui/dialogue_layer.gd:364）、`_refresh_hint`（scripts/ui/dialogue_layer.gd:369）、`tick`（scripts/ui/dialogue_layer.gd:380） 等 7 处
- **关键算法/控制流**：0 个分支判断；调用 `is_instance_valid`、`body_content_height`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/repro.gd`

#### `max_scroll`

- **位置**：`scripts/ui/dialogue_layer.gd:347`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 2 处 `return`：第 349 行 `return 0`；第 350 行 `return maxi(0, int(ceil(body_content_height() - scroll.size.y)))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`scroll_body`（scripts/ui/dialogue_layer.gd:352）、`at_scroll_bottom`（scripts/ui/dialogue_layer.gd:364）、`tick`（scripts/ui/dialogue_layer.gd:380）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`、`maxi`、`ceil`、`body_content_height`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `scroll_body`

- **位置**：`scripts/ui/dialogue_layer.gd:352`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`step`：float
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 354 行 `return false`；第 358 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_unhandled_input`（scripts/ui/dialogue_layer.gd:400）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：1 个分支判断；调用 `body_overflowing`、`clampi`、`max_scroll`、`_refresh_hint`
- **状态变化**：`follow_scroll`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `has_hidden_above`

- **位置**：`scripts/ui/dialogue_layer.gd:361`（成员函数，函数体 1 行）
- **用途**：正文被滚动过（上方还有没看到的字）：界面据此给出"上方还有内容"的提示。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 362 行 `return body_overflowing() and scroll.scroll_vertical > 0`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_refresh_hint`（scripts/ui/dialogue_layer.gd:369）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：0 个分支判断；调用 `body_overflowing`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `at_scroll_bottom`

- **位置**：`scripts/ui/dialogue_layer.gd:364`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 2 处 `return`：第 366 行 `return true`；第 367 行 `return scroll.scroll_vertical >= max_scroll() - 1`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/ui/dialogue_layer.gd:380）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：1 个分支判断；调用 `body_overflowing`、`max_scroll`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `_refresh_hint`

- **位置**：`scripts/ui/dialogue_layer.gd:369`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 371 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`fit_to_canvas`（scripts/ui/dialogue_layer.gd:101）、`advance`（scripts/ui/dialogue_layer.gd:267）、`scroll_body`（scripts/ui/dialogue_layer.gd:352）、`tick`（scripts/ui/dialogue_layer.gd:380）
- **关键算法/控制流**：3 个分支判断；调用 `is_instance_valid`、`label_for`、`body_overflowing`、`has_hidden_above`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/ui/dialogue_layer.gd:380`（成员函数，函数体 16 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 382 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：6 个分支判断；调用 `get_viewport_rect`、`fit_to_canvas`、`is_instance_valid`、`bool`、`body_overflowing`、`at_scroll_bottom`、`max_scroll`、`_refresh_hint`、`length`、`minf` 等 11 个
- **状态变化**：`shown`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `_unhandled_input`

- **位置**：`scripts/ui/dialogue_layer.gd:400`（成员函数，函数体 26 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体有 2 处 `return`：第 402 行 `return`；第 423 行 `return`
- **调用时机**：输入事件未被界面消费时由引擎调用
- **静态调用方**：`run`（tests/achievements.gd:20）
- **关键算法/控制流**：12 个分支判断；调用 `skip_all`、`get_viewport`、`set_input_as_handled`、`advance`、`scroll_body`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

---

## `scripts/ui/dialogue_portrait.gd`

**系统归属**：界面层 ｜ **行数**：186 ｜ **函数**：10

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `set_speaker`

- **位置**：`scripts/ui/dialogue_portrait.gd:24`（成员函数，函数体 13 行）
- **用途**：由对话层在每一行开始时调用：name 为空视为旁白。 info 来自数据（story.json 的 speakers 表），缺字段时用安全缺省，不抛错。
- **参数**：`name`：String、`info`：Dictionary（默认 `{}`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_apply_speaker`（scripts/ui/dialogue_layer.gd:291）
- **关键算法/控制流**：3 个分支判断；调用 `Color`、`get`、`strip_edges`、`is_instance_valid`、`queue_redraw`
- **状态变化**：`speaker`、`accent`、`key`、`texture`、`mode`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `is_narration`

- **位置**：`scripts/ui/dialogue_portrait.gd:40`（成员函数，函数体 1 行）
- **用途**：测试与 HUD 共用谓词：旁白永远不许出现角色头像。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 41 行 `return mode == State.NARRATION`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/dialogue_ui.gd:131）、`dump`（tests/repro.gd:41）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/repro.gd`

#### `has_portrait_texture`

- **位置**：`scripts/ui/dialogue_portrait.gd:43`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 44 行 `return mode == State.IMAGE and texture != null`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`

#### `fallback_kind`

- **位置**：`scripts/ui/dialogue_portrait.gd:46`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 47 行 `return mode`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/dialogue_ui.gd:131）、`dump`（tests/repro.gd:41）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/repro.gd`

#### `_draw`

- **位置**：`scripts/ui/dialogue_portrait.gd:49`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 51 行 `return`
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：2 个分支判断；调用 `_draw_narration`、`_draw_image`、`_draw_fallback`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw_narration`

- **位置**：`scripts/ui/dialogue_portrait.gd:61`（成员函数，函数体 17 行）
- **用途**：旁白：一条织线、一枚余烬、几道文本线。没有人形，没有文字。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_draw`（scripts/ui/dialogue_portrait.gd:49）
- **关键算法/控制流**：2 个分支判断；调用 `Color`、`draw_rect`、`Rect2`、`Vector2`、`draw_line`、`draw_circle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw_image`

- **位置**：`scripts/ui/dialogue_portrait.gd:81`（成员函数，函数体 13 行）
- **用途**：有立绘：等比缩放居中。图片用说话人的角色色轻微染色，保持与信息层一致。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 87 行 `return`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_draw`（scripts/ui/dialogue_portrait.gd:49）
- **关键算法/控制流**：1 个分支判断；调用 `draw_rect`、`Rect2`、`Color`、`trimmed`、`get_size`、`_draw_fallback`、`minf`、`draw_texture_rect`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `trimmed`

- **位置**：`scripts/ui/dialogue_portrait.gd:109`（静态函数，函数体 18 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`source`：Texture2D
- **返回值**：声明为 `Texture2D`；函数体有 4 处 `return`：第 111 行 `return null`；第 114 行 `return source`；第 116 行 `return _trim_cache[path]`；第 127 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw_image`（scripts/ui/dialogue_portrait.gd:81）
- **关键算法/控制流**：5 个分支判断；调用 `has`、`get_image`、`get_width`、`get_height`、`_alpha_region`、`new`、`Rect2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_alpha_region`

- **位置**：`scripts/ui/dialogue_portrait.gd:130`（静态函数，函数体 27 行）
- **用途**：非透明区域的包围盒（采样后外扩一圈安全边，再夹回原图范围内）。
- **参数**：`image`：Image
- **返回值**：声明为 `Rect2i`；函数体有 2 处 `return`：第 153 行 `return full`；第 157 行 `return rect.intersection(full)`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`trimmed`（scripts/ui/dialogue_portrait.gd:109）
- **关键算法/控制流**：5 个分支判断；调用 `Rect2i`、`get_width`、`get_height`、`duplicate`、`get_format`、`convert`、`maxi`、`resize`、`get_data`、`mini` 等 11 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw_fallback`

- **位置**：`scripts/ui/dialogue_portrait.gd:160`（成员函数，函数体 26 行）
- **用途**：缺图：程序剪影 + 虚线框。颜色区分角色，形状明确是占位而不是"某个人的脸"。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`_draw`（scripts/ui/dialogue_portrait.gd:49）、`_draw_image`（scripts/ui/dialogue_portrait.gd:81）
- **关键算法/控制流**：3 个分支判断；调用 `draw_rect`、`Rect2`、`Color`、`Vector2`、`draw_circle`、`draw_colored_polygon`、`PackedVector2Array`、`draw_line`、`minf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/equipment_page.gd`

**系统归属**：界面层 ｜ **行数**：77 ｜ **函数**：7

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/enemy_knowledge.json`

**依赖的脚本**：`scripts/systems/backpack_system.gd`、`scripts/systems/keymap_text.gd`、`scripts/ui/inventory_slot.gd`


### 函数清单

#### `open`

- **位置**：`scripts/ui/equipment_page.gd:6`（静态函数，函数体 9 行）
- **用途**：页面只展示与发出装备请求；物品拥有权由 WeaponSystem / ItemSystem 管理。
- **参数**：`world`：Node、`previous`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`launch_run`（scripts/main.gd:748）、`handle_action_input`（scripts/main.gd:1638）、`list_backups`（scripts/systems/debug_director.gd:525）、`snapshot`（scripts/systems/developer_tools.gd:94） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `display`、`label`、`current`、`label_for`、`get`、`grid`、`action_row`、`bind`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/dialogue_ui.gd`、`tests/features_v010.gd`

#### `close`

- **位置**：`scripts/ui/equipment_page.gd:17`（静态函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`save_impl`（scripts/systems/run_save.gd:69）、`setup`（scripts/ui/achievement_page.gd:24）、`_unhandled_input`（scripts/ui/achievement_page.gd:226）、`setup`（scripts/ui/briefing_layer.gd:28） 等 24 处
- **关键算法/控制流**：6 个分支判断；调用 `hide`、`show_rest_panel`、`current_act`、`get`、`show_shop`、`open_pause_menu`、`show_build`、`show_menu`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/expansion.gd`

#### `codex`

- **位置**：`scripts/ui/equipment_page.gd:26`（静态函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：4 个分支判断；调用 `display`、`get`、`has`、`else`、`read_json`、`ledger`、`document`、`button`、`bind`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `craft`

- **位置**：`scripts/ui/equipment_page.gd:43`（静态函数，函数体 1 行）
- **用途**：物品格与装备槽直接拖放，取消重复的逐物品装备按钮。
- **参数**：`world`：Node、`previous`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：1 个分支判断；调用 `open`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`

#### `grid`

- **位置**：`scripts/ui/equipment_page.gd:46`（静态函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`previous`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/equipment_page.gd:6）
- **关键算法/控制流**：5 个分支判断；调用 `label`、`can_equip`、`new`、`add_child`、`cell`、`size`、`entries`、`button`、`bind`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `restock`

- **位置**：`scripts/ui/equipment_page.gd:64`（静态函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`previous`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/campaign_v08.gd:16）
- **关键算法/控制流**：0 个分支判断；调用 `open`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`

#### `cell`

- **位置**：`scripts/ui/equipment_page.gd:66`（静态函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node、`parent`：Control、`data`：Dictionary、`target`：String、`index`：int、`previous`：String、`caption`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`spawn_enemy`（scripts/main.gd:1967）、`validate_targets`（scripts/systems/campaign_world.gd:60）、`waypoint`（scripts/systems/path_network.gd:73）、`rebuild`（scripts/systems/spatial_grid.gd:8）、`query_rect`（scripts/systems/spatial_grid.gd:15） 等 6 处
- **关键算法/控制流**：4 个分支判断；调用 `new`、`name_of`、`Vector2`、`has`、`get`、`definition`、`open`、`bind`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/game_ui.gd`

**系统归属**：界面层 ｜ **行数**：654 ｜ **函数**：53

**继承**：`CanvasLayer` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/ui/achievement_page.gd`、`scripts/ui/briefing_layer.gd`、`scripts/ui/chapter_map.gd`、`scripts/ui/debug_sidebar.gd`、`scripts/ui/dialogue_layer.gd`、`scripts/ui/help_layer.gd`、`scripts/ui/hud_layer.gd`、`scripts/ui/low_health_vignette.gd`、`scripts/ui/transition_layer.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/ui/game_ui.gd:39`（成员函数，函数体 99 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_child`、`Vector2`、`Color`、`add_theme_font_size_override`、`add_theme_color_override`、`set_border_width_all`、`set_corner_radius_all`、`add_theme_stylebox_override`、`add_theme_constant_override`
- **状态变化**：`world`、`vignette`、`hud`、`toast_panel`、`toast_label`、`transition_layer`、`panel`、`root_box`、`debug_banner_row`、`scroll`、`box`、`footer`、`xp_bar`、`xp_caption`、`dialogue_layer`、`briefing_layer`、`help_layer`、`map_layer`、`achievement_layer`、`debug_layer`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `clear_box`

- **位置**：`scripts/ui/game_ui.gd:142`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`display`（scripts/ui/game_ui.gd:148）、`cancel_transient`（scripts/ui/game_ui.gd:603）
- **关键算法/控制流**：2 个分支判断；调用 `get_children`、`remove_child`、`queue_free`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `display`

- **位置**：`scripts/ui/game_ui.gd:148`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`title`：String、`detail`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`show_mode_guide`（scripts/main.gd:524）、`show_menu_records`（scripts/main.gd:535）、`show_update_notice`（scripts/main.gd:560）、`open_pause_menu`（scripts/main.gd:630） 等 22 处
- **关键算法/控制流**：1 个分支判断；调用 `clear_box`、`refresh_debug_banner`、`Vector2`、`settle_panel`、`show`、`heading`、`subtitle`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/v060_shots.gd`

#### `heading`

- **位置**：`scripts/ui/game_ui.gd:161`（成员函数，函数体 15 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`display`（scripts/ui/game_ui.gd:148）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_constant_override`、`Color`、`Vector2`、`add_child`、`add_theme_font_size_override`、`add_theme_color_override`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `subtitle`

- **位置**：`scripts/ui/game_ui.gd:178`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`display`（scripts/ui/game_ui.gd:148）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_font_size_override`、`add_theme_color_override`、`Color`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `section`

- **位置**：`scripts/ui/game_ui.gd:187`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`show_mode_guide`（scripts/main.gd:524）、`show_rest_panel`（scripts/main.gd:2139）、`choice`（scripts/ui/game_ui.gd:347）、`ending`（scripts/ui/game_ui.gd:361）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_font_size_override`、`add_theme_color_override`、`Color`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `label`

- **位置**：`scripts/ui/game_ui.gd:195`（成员函数，函数体 6 行）
- **用途**：保留旧接口：纯文本标签。
- **参数**：`value`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`show_mode_guide`（scripts/main.gd:524）、`show_update_notice`（scripts/main.gd:560）、`render_result`（scripts/main.gd:2476）、`show_shop`（scripts/main.gd:2571） 等 10 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_font_size_override`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/v060_shots.gd`

#### `button`

- **位置**：`scripts/ui/game_ui.gd:203`（成员函数，函数体 17 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：String、`callback`：Callable、`fixed`：bool（默认 `false`）
- **返回值**：声明为 `Button`；函数体有 1 处 `return`：第 220 行 `return control`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`show_mode_guide`（scripts/main.gd:524）、`show_menu_records`（scripts/main.gd:535）、`show_update_notice`（scripts/main.gd:560）、`open_pause_menu`（scripts/main.gd:630） 等 20 处
- **关键算法/控制流**：3 个分支判断；调用 `new`、`add_theme_font_size_override`、`style_button`、`Color`、`func`、`play_sfx`、`call`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/v060_shots.gd`

#### `style_button`

- **位置**：`scripts/ui/game_ui.gd:222`（成员函数，函数体 25 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`control`：Button、`base`：Color
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`button`（scripts/ui/game_ui.gd:203）、`cards`（scripts/ui/game_ui.gd:250）、`action_row`（scripts/ui/game_ui.gd:380）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`Color`、`set_border_width_all`、`set_corner_radius_all`、`duplicate`、`add_theme_stylebox_override`、`add_theme_color_override`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `cards`

- **位置**：`scripts/ui/game_ui.gd:250`（成员函数，函数体 32 行）
- **用途**：卡片式选择：用于首页角色/玩法/难度，当前项高亮并带 ◆ 标记。
- **参数**：`items`：Array、`selected`：int、`callback`：Callable、`per_row`：int（默认 `1`）、`fixed`：bool（默认 `false`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）
- **关键算法/控制流**：7 个分支判断；调用 `size`、`new`、`add_theme_constant_override`、`add_child`、`get`、`add_theme_font_size_override`、`style_button`、`Color`、`get_theme_stylebox`、`duplicate` 等 15 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `selector`

- **位置**：`scripts/ui/game_ui.gd:284`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`title`：String、`options`：Array、`selected`：int、`callback`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `new`、`add_child`、`add_theme_font_size_override`、`add_item`、`select`、`callback`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `slider`

- **位置**：`scripts/ui/game_ui.gd:300`（成员函数，函数体 14 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`title`：String、`value`：float、`callback`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_settings`（scripts/main.gd:711）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_child`、`callback`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `document`

- **位置**：`scripts/ui/game_ui.gd:316`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`value`：String
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_codex`（scripts/main.gd:657）、`show_credits`（scripts/main.gd:727）、`show_build`（scripts/main.gd:2539）、`codex`（scripts/ui/equipment_page.gd:26）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_color_override`、`Color`、`Vector2`、`add_theme_font_size_override`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `hero_layout`

- **位置**：`scripts/ui/game_ui.gd:326`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）
- **关键算法/控制流**：0 个分支判断；调用 `Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `dialogue`

- **位置**：`scripts/ui/game_ui.gd:333`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`title`：String、`lines`：Array、`on_done`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`chapter_cleared`（scripts/main.gd:1235）、`begin_stage`（scripts/main.gd:1545）
- **关键算法/控制流**：0 个分支判断；调用 `hide`、`play`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `playing_dialogue`

- **位置**：`scripts/ui/game_ui.gd:337`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 338 行 `return dialogue_layer.playing`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`resume`（scripts/main.gd:1582）、`handle_action_input`（scripts/main.gd:1638）、`intro_pending`（scripts/ui/game_ui.gd:554）、`skip_intro`（scripts/ui/game_ui.gd:557）、`settle`（tests/achievements.gd:402） 等 11 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/dialogue_ui.gd`、`tests/runtime.gd`、`tests/runtime_freeze.gd`

#### `advance_dialogue`

- **位置**：`scripts/ui/game_ui.gd:340`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `advance`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `skip_dialogue`

- **位置**：`scripts/ui/game_ui.gd:343`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`resume`（scripts/main.gd:1582）、`skip_intro`（scripts/ui/game_ui.gd:557）、`settle`（tests/achievements.gd:402）、`run`（tests/campaign_v08_shots.gd:14）、`run`（tests/capture.gd:21） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 `skip_all`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08_shots.gd`、`tests/capture.gd`、`tests/expansion.gd`

#### `choice`

- **位置**：`scripts/ui/game_ui.gd:347`（成员函数，函数体 12 行）
- **用途**：章节或幕间的抉择：显示选项、后果与因果提示，支持数字键与鼠标。
- **参数**：`prompt`：String、`options`：Array、`callback`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`reopen_choice`（scripts/main.gd:1281）
- **关键算法/控制流**：4 个分支判断；调用 `display`、`section`、`size`、`button`、`get`、`call`、`add_theme_font_size_override`、`get_children`、`is_empty`、`grab_focus`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `ending`

- **位置**：`scripts/ui/game_ui.gd:361`（成员函数，函数体 12 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`ending_data`：Dictionary、`ledger`：Array、`relations`：Array、`buttons`：Array
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`render_ending`（scripts/main.gd:1329）
- **关键算法/控制流**：2 个分支判断；调用 `display`、`get`、`section`、`append`、`label`、`join`、`is_empty`、`action_row`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `action_row`

- **位置**：`scripts/ui/game_ui.gd:380`（成员函数，函数体 27 行）
- **用途**：固定在面板底部（页脚）的行动按钮行。  为什么不能放进滚动区：结局页的因果账本可以很长，按钮排在正文之后就会落到 "需要滚动才能看见"的位置。玩家第一眼看到的是空白下半屏，会以为界面坏了。 页脚在 ScrollContainer 之外，永远可见，且仍然是真正的 Button（鼠标/键盘/回车都能触发）。
- **参数**：`entries`：Array、`per_row`：int（默认 `3`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_rest_panel`（scripts/main.gd:2139）、`render_result`（scripts/main.gd:2476）、`open`（scripts/ui/equipment_page.gd:6）、`ending`（scripts/ui/game_ui.gd:361）
- **关键算法/控制流**：5 个分支判断；调用 `size`、`new`、`add_theme_constant_override`、`add_child`、`get`、`add_theme_font_size_override`、`Vector2`、`style_button`、`Color`、`func` 等 15 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `fit_panel`

- **位置**：`scripts/ui/game_ui.gd:419`（成员函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`footer_rows`：int（默认 `0`）
- **返回值**：声明为 `void`；函数体有 3 处 `return`：第 421 行 `return`；第 424 行 `return`；第 427 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`action_row`（scripts/ui/game_ui.gd:380）
- **关键算法/控制流**：4 个分支判断；调用 `is_inside_tree`、`get_viewport`、`get_visible_rect`、`maxi`、`Vector2`、`clampf`、`maxf`、`settle_panel`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `settle_panel`

- **位置**：`scripts/ui/game_ui.gd:452`（成员函数，函数体 21 行）
- **用途**：让面板把新尺寸真正下发到子节点。  踩过的坑：Container **不会**因为自己的尺寸变了就重排子节点——它只在收到 NOTIFICATION_SORT_CHILDREN（父容器要它排）时排一次。面板是 CanvasLayer 的自由子节点， 手动改 size 之后没有任何东西会再叫它排，于是 root_box 一直停在旧高度： 面板已经缩到 322，root_box 还是 536，页脚被摆到面板外面，里面三个按钮连 HBox 都没被量过，全部重叠在 (0,0)——而"重叠在面板内"能同时满足前两条断言， 只有单独量按钮尺寸与两两重叠才抓得到（tests/overlay.gd 抓到过两次）。  queue_sort() 是延迟调用，按登记顺序在同一次空闲里依次执行，所以这里的顺序就是 依赖顺序：先面板、再 root_box、再页脚、最后按钮行——每一层排的时候， 上一层刚把新矩形写下来。反过来就只能量到上一帧的旧矩形，永远差一拍。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`display`（scripts/ui/game_ui.gd:148）、`fit_panel`（scripts/ui/game_ui.gd:419）
- **关键算法/控制流**：3 个分支判断；调用 `get_theme_stylebox`、`Vector4`、`get_margin`、`Vector2`、`maxf`、`layout_action_rows`、`queue_sort`、`get_children`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `layout_action_rows`

- **位置**：`scripts/ui/game_ui.gd:476`（成员函数，函数体 20 行）
- **用途**：页脚里的行动按钮行：按已知行高显式摆位（页脚贴面板底边，按钮等分整行）。
- **参数**：`width`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`settle_panel`（scripts/ui/game_ui.gd:452）
- **关键算法/控制流**：5 个分支判断；调用 `get_children`、`append`、`maxi`、`size`、`maxf`、`Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `speaker_line`

- **位置**：`scripts/ui/game_ui.gd:501`（成员函数，函数体 20 行）
- **用途**：幕间节拍行：说话人 + 正文两栏。 这里刻意**不用**对话层的说话人信息层——那是"正在演出的对白"， 而这是菜单面板里的事后叙述。用【名字】前缀让玩家一眼分得清。
- **参数**：`who`：String、`text`：String
- **返回值**：声明为 `Control`；函数体有 1 处 `return`：第 521 行 `return row`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_rest_panel`（scripts/main.gd:2139）
- **关键算法/控制流**：1 个分支判断；调用 `new`、`add_theme_constant_override`、`add_theme_font_size_override`、`Color`、`is_instance_valid`、`has_method`、`speaker_info`、`get`、`add_theme_color_override`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `card`

- **位置**：`scripts/ui/game_ui.gd:523`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`title`：String、`detail`：String、`on_done`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`chapter_cleared`（scripts/main.gd:1235）
- **关键算法/控制流**：0 个分支判断；调用 `play_card`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `briefing`

- **位置**：`scripts/ui/game_ui.gd:528`（成员函数，函数体 2 行）
- **用途**：章节机制说明（图文）：进场前自动弹出或从暂停菜单重看。 on_done(skip_future) 里 skip_future 表示"以后不再自动弹"。
- **参数**：`texts`：Dictionary、`keys`：Array、`on_done`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open_chapter_briefing`（scripts/main.gd:940）、`show_chapter_briefing`（scripts/main.gd:964）
- **关键算法/控制流**：0 个分支判断；调用 `hide`、`open`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `briefing_open`

- **位置**：`scripts/ui/game_ui.gd:532`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 533 行 `return briefing_layer.visible`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`launch_run`（scripts/main.gd:748）、`show_chapter_briefing`（scripts/main.gd:964）、`resume`（scripts/main.gd:1582）、`handle_action_input`（scripts/main.gd:1638）、`run`（tests/achievements.gd:20） 等 11 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/dialogue_ui.gd`、`tests/expansion.gd`、`tests/features_v010.gd`

#### `help`

- **位置**：`scripts/ui/game_ui.gd:536`（成员函数，函数体 2 行）
- **用途**：教程 · 按键与机制速查（v0.6.0）。首页 / 设置 / 暂停 / 战斗中都用这一个入口。
- **参数**：`data`：Dictionary、`on_done`：Callable、`section_id`：String（默认 `""`）
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_help`（scripts/main.gd:987）
- **关键算法/控制流**：0 个分支判断；调用 `hide`、`open`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `hide_help`

- **位置**：`scripts/ui/game_ui.gd:540`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：0 个分支判断；调用 `hide`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/tutorial.gd`

#### `help_open`

- **位置**：`scripts/ui/game_ui.gd:543`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 544 行 `return help_layer.visible`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_help`（scripts/main.gd:987）、`close_help`（scripts/main.gd:996）、`handle_action_input`（scripts/main.gd:1638）、`run`（tests/dialogue_ui.gd:131）、`push_intro`（tests/tutorial.gd:37） 等 6 处
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/tutorial.gd`

#### `skip_help`

- **位置**：`scripts/ui/game_ui.gd:546`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`close_help`（scripts/main.gd:996）
- **关键算法/控制流**：0 个分支判断；调用 `close`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `skip_briefing`

- **位置**：`scripts/ui/game_ui.gd:549`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`resume`（scripts/main.gd:1582）、`skip_intro`（scripts/ui/game_ui.gd:557）、`step_intro`（tests/tutorial.gd:46）、`run`（tests/tutorial.gd:124）、`run`（tests/v041_shots.gd:30）
- **关键算法/控制流**：0 个分支判断；调用 `close`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/tutorial.gd`、`tests/v041_shots.gd`

#### `intro_pending`

- **位置**：`scripts/ui/game_ui.gd:554`（成员函数，函数体 1 行）
- **用途**：章节开场序列（章节卡 → 对话 → 首次机制说明）是否还没走完。 测试与调试跳转用它把开场一次性推到底，避免各自记三种挂起状态。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 555 行 `return transition_pending() or playing_dialogue() or briefing_layer.visible or help_layer.visible`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`fast_forward`（tests/acts.gd:35）、`fast_forward`（tests/debug.gd:322）、`fast_forward`（tests/difficulty.gd:793）、`run`（tests/drop_perf.gd:38）、`fast_forward`（tests/field.gd:570） 等 19 处
- **关键算法/控制流**：0 个分支判断；调用 `transition_pending`、`playing_dialogue`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/acts.gd`、`tests/debug.gd`、`tests/difficulty.gd`、`tests/drop_perf.gd`

#### `skip_intro`

- **位置**：`scripts/ui/game_ui.gd:557`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`fast_forward`（tests/acts.gd:35）、`fast_forward`（tests/debug.gd:322）、`fast_forward`（tests/difficulty.gd:793）、`run`（tests/drop_perf.gd:38）、`fast_forward`（tests/field.gd:570） 等 18 处
- **关键算法/控制流**：3 个分支判断；调用 `transition_pending`、`skip_transition`、`playing_dialogue`、`skip_dialogue`、`skip_briefing`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/acts.gd`、`tests/debug.gd`、`tests/difficulty.gd`、`tests/drop_perf.gd`

#### `skip_transition`

- **位置**：`scripts/ui/game_ui.gd:565`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`skip_intro`（scripts/ui/game_ui.gd:557）、`settle`（tests/achievements.gd:402）、`run`（tests/campaign_v08_shots.gd:14）、`run`（tests/capture.gd:21）、`return_to_chronicle`（tests/capture.gd:209） 等 20 处
- **关键算法/控制流**：0 个分支判断；调用 `finish_now`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08_shots.gd`、`tests/capture.gd`、`tests/expansion.gd`

#### `transition_pending`

- **位置**：`scripts/ui/game_ui.gd:568`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 569 行 `return transition_layer.pending.is_valid()`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`intro_pending`（scripts/ui/game_ui.gd:554）、`skip_intro`（scripts/ui/game_ui.gd:557）、`settle`（tests/achievements.gd:402）、`run`（tests/debug.gd:29）、`run`（tests/dialogue_ui.gd:131） 等 10 处
- **关键算法/控制流**：0 个分支判断；调用 `is_valid`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/debug.gd`、`tests/dialogue_ui.gd`、`tests/runtime.gd`

#### `flash`

- **位置**：`scripts/ui/game_ui.gd:571`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`on_mid`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `show_map`

- **位置**：`scripts/ui/game_ui.gd:574`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`graph`：RefCounted、`archive`：RefCounted、`route`：String、`on_close`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/campaign_flow_v08.gd:12）、`run`（tests/capture.gd:21）、`run`（tests/features_v010_shots.gd:14）、`run`（tests/features_v09_shots.gd:12） 等 8 处
- **关键算法/控制流**：0 个分支判断；调用 `hide`、`open`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/features_v010_shots.gd`、`tests/features_v09_shots.gd`

#### `hide_map`

- **位置**：`scripts/ui/game_ui.gd:578`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`close_map`（scripts/main.gd:601）
- **关键算法/控制流**：0 个分支判断；调用 `hide`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `show_achievements`

- **位置**：`scripts/ui/game_ui.gd:581`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`system`：RefCounted、`on_close`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open_achievements`（scripts/ui/debug_sidebar.gd:380）、`run`（tests/achievements.gd:20）、`run`（tests/capture.gd:21）、`run`（tests/dialogue_ui.gd:131）、`run`（tests/overlay.gd:137）
- **关键算法/控制流**：0 个分支判断；调用 `hide`、`open`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/achievements.gd`、`tests/capture.gd`、`tests/dialogue_ui.gd`、`tests/overlay.gd`

#### `hide_achievements`

- **位置**：`scripts/ui/game_ui.gd:585`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_achievements`（scripts/main.gd:646）、`close_achievements`（scripts/main.gd:654）、`run`（tests/capture.gd:21）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：0 个分支判断；调用 `hide`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/capture.gd`、`tests/dialogue_ui.gd`

#### `achievements_open`

- **位置**：`scripts/ui/game_ui.gd:588`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 589 行 `return achievement_layer.visible`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`run`（tests/achievements.gd:20）、`run`（tests/dialogue_ui.gd:131）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/dialogue_ui.gd`

#### `show_debug`

- **位置**：`scripts/ui/game_ui.gd:593`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open_debug_overlay`（scripts/main.gd:1604）
- **关键算法/控制流**：0 个分支判断；调用 `open`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `hide_debug`

- **位置**：`scripts/ui/game_ui.gd:596`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`leave_debug_overlay`（scripts/main.gd:1611）
- **关键算法/控制流**：0 个分支判断；调用 `close_sidebar`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `debug_open`

- **位置**：`scripts/ui/game_ui.gd:599`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 600 行 `return debug_layer.visible`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/debug.gd:29）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/debug.gd`

#### `cancel_transient`

- **位置**：`scripts/ui/game_ui.gd:603`（成员函数，函数体 9 行）
- **用途**：调试跳转前的统一清理：终止章节卡、对话、面板、章节图与成就页，不给它们触发回调的机会。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`show_menu`（scripts/main.gd:485）、`force_play_state`（scripts/main.gd:1619）、`_prepare_jump`（scripts/systems/debug_director.gd:431）、`_release_transient`（scripts/systems/debug_director.gd:437）、`reset_run`（scripts/systems/debug_director.gd:488） 等 8 处
- **关键算法/控制流**：5 个分支判断；调用 `cancel`、`is_instance_valid`、`hide`、`close_sidebar`、`clear_box`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/campaign_v08.gd`

#### `refresh_debug_banner`

- **位置**：`scripts/ui/game_ui.gd:616`（成员函数，函数体 3 行）
- **用途**：调试会话提示条：所有玩法面板（标题/暂停/失败/结局）在调试会话里都会看到这条红字。 控件在 setup 时创建一次，这里只切换可见性，避免被面板刷新回收。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 618 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`display`（scripts/ui/game_ui.gd:148）
- **关键算法/控制流**：1 个分支判断；调用 `is_instance_valid`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `map_open`

- **位置**：`scripts/ui/game_ui.gd:621`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 622 行 `return map_layer.visible`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`resume`（scripts/main.gd:1582）、`handle_action_input`（scripts/main.gd:1638）、`run`（tests/dialogue_ui.gd:131）、`open_and_close_map`（tests/overlay.gd:124）、`run`（tests/story.gd:58）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/overlay.gd`、`tests/story.gd`

#### `toast`

- **位置**：`scripts/ui/game_ui.gd:625`（成员函数，函数体 5 行）
- **用途**：克制的提示：一行文字，不改变状态机、不推进模拟。
- **参数**：`text`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 627 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`enter_stage`（scripts/actors/enemies/boss.gd:39）、`tick`（scripts/actors/enemies/boss.gd:57）、`configure_identity`（scripts/actors/enemies/chapter_boss.gd:24）、`configure_finale`（scripts/actors/enemies/chapter_boss.gd:48）、`enter_stage`（scripts/actors/enemies/chapter_boss.gd:83） 等 56 处
- **关键算法/控制流**：1 个分支判断；调用 `strip_edges`
- **状态变化**：`toast_timer`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/capture.gd`、`tests/v041_shots.gd`

#### `toast_visible`

- **位置**：`scripts/ui/game_ui.gd:632`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 633 行 `return toast_panel.visible`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/achievements.gd:20）、`run`（tests/tutorial.gd:124）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/tutorial.gd`

#### `toast_tick`

- **位置**：`scripts/ui/game_ui.gd:635`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 637 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh`（scripts/ui/game_ui.gd:644）
- **关键算法/控制流**：2 个分支判断；调用 `maxf`
- **状态变化**：`toast_timer`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `refresh`

- **位置**：`scripts/ui/game_ui.gd:644`（成员函数，函数体 10 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 646 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`use`（scripts/systems/item_system.gd:109）、`tick`（scripts/ui/hud_layer.gd:165）、`refresh_depth`（scripts/ui/hud_layer.gd:214）、`run`（tests/achievements.gd:20） 等 32 处
- **关键算法/控制流**：3 个分支判断；调用 `is_instance_valid`、`toast_tick`、`get_physics_process_delta_time`、`tick`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_perf_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/capture.gd`

---

## `scripts/ui/help_layer.gd`

**系统归属**：界面层 ｜ **行数**：341 ｜ **函数**：18

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：`data/tutorial.json`

**依赖的脚本**：`scripts/systems/keymap_text.gd`


### 函数清单

#### `setup`

- **位置**：`scripts/ui/help_layer.gd:37`（成员函数，函数体 50 行）
- **用途**：与其它界面层一样只接一个控制器参数；本层不反向依赖主控制器， 需要的数据（教程文本）在 open() 时传入，因此参数用下划线标注为有意不用。
- **参数**：`_controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`Color`、`Vector2`、`add_child`、`set_border_width_all`、`set_corner_radius_all`、`add_theme_stylebox_override`、`make_label`、`add_theme_constant_override`、`add_theme_font_size_override` 等 12 个
- **状态变化**：`scrim`、`panel`、`title_label`、`subtitle_label`、`nav_row`、`nav`、`scroll`、`list`、`close_button`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `make_label`

- **位置**：`scripts/ui/help_layer.gd:89`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`size`：int、`color`：Color
- **返回值**：声明为 `Label`；函数体有 1 处 `return`：第 94 行 `return label`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/achievement_page.gd:24）、`setup`（scripts/ui/briefing_layer.gd:28）、`build_section`（scripts/ui/briefing_layer.gd:126）、`build_keys`（scripts/ui/briefing_layer.gd:161）、`_build_title_row`（scripts/ui/dialogue_layer.gd:131） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_font_size_override`、`maxi`、`add_theme_color_override`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `layout`

- **位置**：`scripts/ui/help_layer.gd:107`（成员函数，函数体 25 行）
- **用途**：显式摆位：面板给死尺寸，标题/说明/分类栏/滚动区/关闭按钮各占一段已知高度。 这样正文有多长都不会改变面板尺寸——正文变长只会让滚动区里的内容变长。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/help_layer.gd:135）
- **关键算法/控制流**：2 个分支判断；调用 `Vector2`、`is_inside_tree`、`get_viewport`、`get_visible_rect`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `open`

- **位置**：`scripts/ui/help_layer.gd:135`（成员函数，函数体 17 行）
- **用途**：打开教程。data 来自 data/tutorial.json；keys 是按键动作表。
- **参数**：`data`：Dictionary、`on_close`：Callable、`section_id`：String（默认 `""`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`restore_overlay`（scripts/main.gd:607）、`launch_run`（scripts/main.gd:748）、`handle_action_input`（scripts/main.gd:1638）、`list_backups`（scripts/systems/debug_director.gd:525）、`snapshot`（scripts/systems/developer_tools.gd:94） 等 27 处
- **关键算法/控制流**：3 个分支判断；调用 `get`、`size`、`layout`、`build_nav`、`rebuild`、`show`、`grab_focus`
- **状态变化**：`on_done`、`tutorial`、`sections`、`current`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/dialogue_ui.gd`、`tests/features_v010.gd`

#### `close`

- **位置**：`scripts/ui/help_layer.gd:154`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 156 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`handle_action_input`（scripts/main.gd:1638）、`save_impl`（scripts/systems/run_save.gd:69）、`setup`（scripts/ui/achievement_page.gd:24）、`_unhandled_input`（scripts/ui/achievement_page.gd:226）、`setup`（scripts/ui/briefing_layer.gd:28） 等 24 处
- **关键算法/控制流**：2 个分支判断；调用 `hide`、`is_valid`、`call`
- **状态变化**：`on_done`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`、`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/expansion.gd`

#### `build_nav`

- **位置**：`scripts/ui/help_layer.gd:163`（成员函数，函数体 27 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`open`（scripts/ui/help_layer.gd:135）、`select_section`（scripts/ui/help_layer.gd:192）
- **关键算法/控制流**：3 个分支判断；调用 `get_children`、`remove_child`、`queue_free`、`append`、`get`、`size`、`new`、`add_theme_font_size_override`、`Vector2`、`Color` 等 16 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `select_section`

- **位置**：`scripts/ui/help_layer.gd:192`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`index`：int
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`build_nav`（scripts/ui/help_layer.gd:163）、`run`（tests/tutorial.gd:124）、`run`（tests/v060_shots.gd:42）
- **关键算法/控制流**：0 个分支判断；调用 `build_nav`、`rebuild`
- **状态变化**：`current`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/tutorial.gd`、`tests/v060_shots.gd`

#### `rebuild`

- **位置**：`scripts/ui/help_layer.gd:198`（成员函数，函数体 9 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`clear_combat`（scripts/main.gd:430）、`clear_combat_enemies`（scripts/main.gd:1627）、`_simulate`（scripts/main.gd:1746）、`tick`（scripts/systems/reaction_system.gd:58）、`restore_impl`（scripts/systems/run_save.gd:143） 等 16 处
- **关键算法/控制流**：3 个分支判断；调用 `get_children`、`remove_child`、`queue_free`、`get`、`find`、`_emit_section`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/difficulty.gd`、`tests/expansion.gd`、`tests/features_v010.gd`、`tests/features_v012.gd`

#### `_emit_section`

- **位置**：`scripts/ui/help_layer.gd:209`（成员函数，函数体 21 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`section`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`rebuild`（scripts/ui/help_layer.gd:198）
- **关键算法/控制流**：5 个分支判断；调用 `add_heading`、`get`、`add_key_table`、`add_entry_card`、`add_character`、`add_difficulty`、`add_field`、`add_text`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `add_heading`

- **位置**：`scripts/ui/help_layer.gd:233`（成员函数，函数体 6 行）
- **用途**：标题 + 说明。整段不换行的长句会被自动折行，避免 1280 宽下溢出。
- **参数**：`title`：String、`intro`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_emit_section`（scripts/ui/help_layer.gd:209）
- **关键算法/控制流**：2 个分支判断；调用 `make_label`、`Color`、`add_child`、`add_text`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `add_text`

- **位置**：`scripts/ui/help_layer.gd:241`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`text`：String
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 243 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_emit_section`（scripts/ui/help_layer.gd:209）、`add_heading`（scripts/ui/help_layer.gd:233）
- **关键算法/控制流**：1 个分支判断；调用 `strip_edges`、`make_label`、`Color`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `add_note`

- **位置**：`scripts/ui/help_layer.gd:250`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`text`：String、`color_name`：String（默认 `"9ab4b8"`）
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `make_label`、`Color`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `add_key_table`

- **位置**：`scripts/ui/help_layer.gd:258`（成员函数，函数体 24 行）
- **用途**：按键速查表：左边是**运行时从 InputMap 读出来的真实键位**，右边是动作说明。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_emit_section`（scripts/ui/help_layer.gd:209）
- **关键算法/控制流**：2 个分支判断；调用 `entries`、`get`、`new`、`add_theme_constant_override`、`make_label`、`Color`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `add_entry_card`

- **位置**：`scripts/ui/help_layer.gd:285`（成员函数，函数体 31 行）
- **用途**：单个条目只显示操作规则与具体例子。
- **参数**：`title`：String、`rule`：Array、`example`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_emit_section`（scripts/ui/help_layer.gd:209）、`add_character`（scripts/ui/help_layer.gd:318）、`add_difficulty`（scripts/ui/help_layer.gd:324）、`add_field`（scripts/ui/help_layer.gd:330）
- **关键算法/控制流**：2 个分支判断；调用 `new`、`Color`、`set_border_width_all`、`set_corner_radius_all`、`add_theme_stylebox_override`、`add_theme_constant_override`、`add_child`、`make_label`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `add_character`

- **位置**：`scripts/ui/help_layer.gd:318`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`data`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_emit_section`（scripts/ui/help_layer.gd:209）
- **关键算法/控制流**：0 个分支判断；调用 `add_entry_card`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `add_difficulty`

- **位置**：`scripts/ui/help_layer.gd:324`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`data`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_emit_section`（scripts/ui/help_layer.gd:209）
- **关键算法/控制流**：0 个分支判断；调用 `add_entry_card`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `add_field`

- **位置**：`scripts/ui/help_layer.gd:330`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String、`data`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_emit_section`（scripts/ui/help_layer.gd:209）
- **关键算法/控制流**：0 个分支判断；调用 `add_entry_card`、`get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_unhandled_input`

- **位置**：`scripts/ui/help_layer.gd:336`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 338 行 `return`
- **调用时机**：输入事件未被界面消费时由引擎调用
- **静态调用方**：`run`（tests/achievements.gd:20）
- **关键算法/控制流**：2 个分支判断；调用 `close`、`get_viewport`、`set_input_as_handled`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

---

## `scripts/ui/hotbar_slot.gd`

**系统归属**：界面层 ｜ **行数**：70 ｜ **函数**：4

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/ui/ui_tokens.gd`


### 函数清单

#### `_init`

- **位置**：`scripts/ui/hotbar_slot.gd:16`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：对象构造时调用
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_child`、`caption`
- **状态变化**：`icon`、`label`、`key_label`、`count_label`
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `caption`

- **位置**：`scripts/ui/hotbar_slot.gd:28`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`font_size`：int、`color`：Color
- **返回值**：声明为 `Label`；函数体有 1 处 `return`：第 36 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_init`（scripts/ui/hotbar_slot.gd:16）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_font_override`、`add_theme_font_size_override`、`add_theme_color_override`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `set_state`

- **位置**：`scripts/ui/hotbar_slot.gd:37`（成员函数，函数体 25 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`texture`：Texture2D、`key`：String、`count`：String、`left`：float、`total`：float、`selected`：bool、`enabled`：bool、`description`：String
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh_icons`（scripts/ui/hud_layer.gd:216）、`refresh_statuses`（scripts/ui/hud_layer.gd:273）
- **关键算法/控制流**：1 个分支判断；调用 `ceili`、`maxf`、`minf`、`Vector2`、`Color`、`queue_redraw`
- **状态变化**：`previous_model`、`remaining`、`duration`、`active`、`available`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_draw`

- **位置**：`scripts/ui/hotbar_slot.gd:63`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：节点需要重绘时由引擎调用（仅 CanvasItem）
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：2 个分支判断；调用 `draw_style_box`、`Rect2`、`clampf`、`draw_rect`、`Vector2`、`maxf`、`Color`、`draw_arc`、`draw_line`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/hud_layer.gd`

**系统归属**：界面层 ｜ **行数**：294 ｜ **函数**：15

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/keymap_text.gd`、`scripts/ui/hotbar_slot.gd`、`scripts/ui/icon_vocabulary.gd`、`scripts/ui/ui_tokens.gd`

**声明的信号**：`model_changed`（第 60 行）


### 函数清单

#### `invalidate`

- **位置**：`scripts/ui/hud_layer.gd:66`（成员函数，函数体 0 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`run`（tests/features_v012.gd:14）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：`tests/features_v012.gd`

#### `model_key`

- **位置**：`scripts/ui/hud_layer.gd:67`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `Array`；函数体有 1 处 `return`：第 70 行 `return [ceili(p.hp),roundi(p.max_hp),p.shield_charges,p.level,p.xp,world.inventory.gold,int(world.cargo.counts.get("灰烬碎片`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`tick`（scripts/ui/hud_layer.gd:165）
- **关键算法/控制流**：0 个分支判断；调用 `ceili`、`roundi`、`get`、`hash`、`cooldown_signature`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `setup`

- **位置**：`scripts/ui/hud_layer.gd:73`（成员函数，函数体 31 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：1 个分支判断；调用 `make_rect`、`Vector2`、`Color`、`make_label`、`make_icon`、`texture`、`hidden_label`、`setup_icon_bar`
- **状态变化**：`world`、`top_bar`、`name_label`、`hp_label`、`hp_track`、`hp_fill`、`status_label`、`title_label`、`objective_label`、`objective_icon`、`xp_label`、`xp_track`、`xp_fill`、`kit_label`、`resource_track`、`resource_fill`、`changes_label`、`field_label`、`mechanic_label`、`item_label`、`supply_label`、`cooldown_label`、`hint_label`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `make_label`

- **位置**：`scripts/ui/hud_layer.gd:106`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`at`：Vector2、`font_size`：int、`color`：Color、`align`：int（默认 `HORIZONTAL_ALIGNMENT_LEFT`）、`width`：float（默认 `-1.0`）
- **返回值**：声明为 `Label`；函数体有 1 处 `return`：第 117 行 `return label`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/achievement_page.gd:24）、`setup`（scripts/ui/briefing_layer.gd:28）、`build_section`（scripts/ui/briefing_layer.gd:126）、`build_keys`（scripts/ui/briefing_layer.gd:161）、`_build_title_row`（scripts/ui/dialogue_layer.gd:131） 等 17 处
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_theme_font_override`、`add_theme_font_size_override`、`add_theme_color_override`、`Vector2`、`maxf`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `hidden_label`

- **位置**：`scripts/ui/hud_layer.gd:118`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`at`：Vector2、`width`：float
- **返回值**：声明为 `Label`；函数体有 1 处 `return`：第 121 行 `return label`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/hud_layer.gd:73）
- **关键算法/控制流**：0 个分支判断；调用 `make_label`、`hide`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `make_rect`

- **位置**：`scripts/ui/hud_layer.gd:122`（成员函数，函数体 7 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`at`：Vector2、`box_size`：Vector2、`color`：Color
- **返回值**：声明为 `ColorRect`；函数体有 1 处 `return`：第 129 行 `return rect`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/hud_layer.gd:73）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `make_icon`

- **位置**：`scripts/ui/hud_layer.gd:130`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`at`：Vector2、`box_size`：Vector2
- **返回值**：声明为 `TextureRect`；函数体有 1 处 `return`：第 138 行 `return icon`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/hud_layer.gd:73）、`setup_icon_bar`（scripts/ui/hud_layer.gd:139）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`add_child`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `setup_icon_bar`

- **位置**：`scripts/ui/hud_layer.gd:139`（成员函数，函数体 25 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/hud_layer.gd:73）
- **关键算法/控制流**：5 个分支判断；调用 `size`、`new`、`Vector2`、`add_child`、`make_icon`、`append`、`hide`、`texture`、`make_label`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `tick`

- **位置**：`scripts/ui/hud_layer.gd:165`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`dt`：float
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_simulate`（scripts/main.gd:1746）、`_force_clear_chapter`（scripts/systems/debug_director.gd:440）、`execute`（scripts/systems/developer_tools.gd:24）、`refresh`（scripts/ui/game_ui.gd:644）、`run`（tests/campaign_flow_v08.gd:12） 等 28 处
- **关键算法/控制流**：5 个分支判断；调用 `is_instance_valid`、`begins_with`、`label_for`、`get`、`model_key`、`emit`、`refresh`
- **状态变化**：`key_refresh_left`、`invalidated`、`last_model`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_flow_v08.gd`、`tests/capture.gd`、`tests/completion_v010.gd`、`tests/difficulty.gd`

#### `refresh`

- **位置**：`scripts/ui/hud_layer.gd:178`（成员函数，函数体 35 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`from_model`：bool（默认 `false`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`use`（scripts/systems/item_system.gd:109）、`tick`（scripts/ui/hud_layer.gd:165）、`refresh_depth`（scripts/ui/hud_layer.gd:214）、`run`（tests/achievements.gd:20） 等 32 处
- **关键算法/控制流**：2 个分支判断；调用 `clear`、`is_instance_valid`、`current`、`ceili`、`roundi`、`clampf`、`maxf`、`Color`、`current_act`、`get` 等 21 个
- **状态变化**：`refresh_count`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/campaign_perf_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/capture.gd`

#### `refresh_depth`

- **位置**：`scripts/ui/hud_layer.gd:214`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `refresh`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `refresh_icons`

- **位置**：`scripts/ui/hud_layer.gd:216`（成员函数，函数体 56 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh`（scripts/ui/hud_layer.gd:178）
- **关键算法/控制流**：13 个分支判断；调用 `texture`、`get`、`begins_with`、`size`、`cooldown_left`、`definition`、`has`、`label_for`、`set_state`、`refresh_statuses` 等 12 个
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `refresh_statuses`

- **位置**：`scripts/ui/hud_layer.gd:273`（成员函数，函数体 13 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh_icons`（scripts/ui/hud_layer.gd:216）
- **关键算法/控制流**：6 个分支判断；调用 `append`、`size`、`set_state`、`texture`、`maxf`、`description`、`add_theme_font_size_override`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `draw_item_cooldowns`

- **位置**：`scripts/ui/hud_layer.gd:287`（成员函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `cooldown_signature`

- **位置**：`scripts/ui/hud_layer.gd:291`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `int`；函数体有 1 处 `return`：第 294 行 `return value`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`model_key`（scripts/ui/hud_layer.gd:67）
- **关键算法/控制流**：1 个分支判断；调用 `ceili`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/icon_vocabulary.gd`

**系统归属**：界面层 ｜ **行数**：34 ｜ **函数**：3

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `texture`

- **位置**：`scripts/ui/icon_vocabulary.gd:7`（静态函数，函数体 19 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `Texture2D`；函数体有 2 处 `return`：第 14 行 `return cache[key]`；第 26 行 `return cache[key]`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_overlay`（scripts/systems/depth_view.gd:77）、`build_section`（scripts/ui/briefing_layer.gd:126）、`setup`（scripts/ui/hud_layer.gd:73）、`setup_icon_bar`（scripts/ui/hud_layer.gd:139）、`refresh`（scripts/ui/hud_layer.gd:178） 等 9 处
- **关键算法/控制流**：5 个分支判断；调用 `get`、`has`、`exists`、`find`、`get_size`、`Vector2`、`new`、`Rect2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/hud_v011.gd`

#### `paint`

- **位置**：`scripts/ui/icon_vocabulary.gd:27`（静态函数，函数体 2 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`canvas`：CanvasItem、`id`：String、`at`：Vector2、`size`：float、`color`：Color（默认 `Color.WHITE`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`draw_ground`（scripts/systems/depth_view.gd:19）、`draw_marker`（scripts/systems/depth_view.gd:121）、`draw_record`（scripts/ui/world_marker_layout.gd:67）
- **关键算法/控制流**：1 个分支判断；调用 `texture`、`draw_texture_rect`、`Rect2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `description`

- **位置**：`scripts/ui/icon_vocabulary.gd:31`（静态函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`id`：String
- **返回值**：声明为 `String`；函数体有 1 处 `return`：第 34 行 `return str(LABELS.get(key,"未知标记"))+"："+str(explanations.get(key,"在F1教程或Tab详情中查看机制。"))`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup_act`（scripts/systems/campaign_world.gd:33）、`refresh_icons`（scripts/ui/hud_layer.gd:216）、`refresh_statuses`（scripts/ui/hud_layer.gd:273）
- **关键算法/控制流**：0 个分支判断；调用 `get`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/inventory_slot.gd`

**系统归属**：界面层 ｜ **行数**：24 ｜ **函数**：4

**继承**：`Button` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/backpack_system.gd`、`scripts/ui/ui_tokens.gd`

**声明的信号**：`transferred`（第 4 行）


### 函数清单

#### `_get_drag_data`

- **位置**：`scripts/ui/inventory_slot.gd:10`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_at`：Vector2
- **返回值**：声明为 `Variant`；函数体有 1 处 `return`：第 14 行 `return payload.duplicate()`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `is_empty`、`get`、`can_equip`、`new`、`name_of`、`set_drag_preview`、`duplicate`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_can_drop_data`

- **位置**：`scripts/ui/inventory_slot.gd:15`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_at`：Vector2、`data`：Variant
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 16 行 `return data is Dictionary and Backpack.can_move(world,data,target,slot,previous)`
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`run`（tests/player_feedback.gd:19）
- **关键算法/控制流**：0 个分支判断；调用 `can_move`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/player_feedback.gd`

#### `_drop_data`

- **位置**：`scripts/ui/inventory_slot.gd:17`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_at`：Vector2、`data`：Variant
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`run`（tests/player_feedback.gd:19）
- **关键算法/控制流**：1 个分支判断；调用 `move`、`emit`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/player_feedback.gd`

#### `_ready`

- **位置**：`scripts/ui/inventory_slot.gd:20`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：节点进入场景树后由引擎调用一次
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `add_theme_stylebox_override`、`frame`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/low_health_vignette.gd`

**系统归属**：界面层 ｜ **行数**：39 ｜ **函数**：4

**继承**：`ColorRect` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `_ready`

- **位置**：`scripts/ui/low_health_vignette.gd:11`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；无分支
- **调用时机**：节点进入场景树后由引擎调用一次
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：0 个分支判断；调用 `Vector2`、`Color`、`new`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；无分支，线性执行
- **相关测试**：静态匹配未找到引用该函数的测试

#### `refresh`

- **位置**：`scripts/ui/low_health_vignette.gd:21`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`use`（scripts/systems/item_system.gd:109）、`tick`（scripts/ui/hud_layer.gd:165）、`refresh_depth`（scripts/ui/hud_layer.gd:214）、`run`（tests/achievements.gd:20） 等 32 处
- **关键算法/控制流**：1 个分支判断；调用 `level_for`、`bool`、`set_shader_parameter`、`pulse_for`
- **状态变化**：`level`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/achievements.gd`、`tests/campaign_perf_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/capture.gd`

#### `level_for`

- **位置**：`scripts/ui/low_health_vignette.gd:31`（静态函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`hp`：float、`max_hp`：float、`low`：float（默认 `LOW_RATIO`）、`floor_ratio`：float（默认 `FLOOR_RATIO`）
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 36 行 `return clampf((low - ratio) / maxf(0.0001, low - floor_ratio), 0.0, 1.0)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh`（scripts/ui/low_health_vignette.gd:21）、`run`（tests/expansion.gd:15）
- **关键算法/控制流**：2 个分支判断；调用 `clampf`、`maxf`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/expansion.gd`

#### `pulse_for`

- **位置**：`scripts/ui/low_health_vignette.gd:38`（静态函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`time`：float、`reduced_motion`：bool
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 39 行 `return 1.0 if reduced_motion else 0.84 + 0.16 * sin(time * TAU / PULSE_PERIOD)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`refresh`（scripts/ui/low_health_vignette.gd:21）、`run`（tests/expansion.gd:15）
- **关键算法/控制流**：0 个分支判断；调用 `sin`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/expansion.gd`

---

## `scripts/ui/transition_layer.gd`

**系统归属**：界面层 ｜ **行数**：124 ｜ **函数**：9

**继承**：`Control` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `setup`

- **位置**：`scripts/ui/transition_layer.gd:13`（成员函数，函数体 37 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`controller`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/main.gd:222）、`create_player`（scripts/main.gd:397）、`start_run`（scripts/main.gd:774）、`setup_mission_actors`（scripts/main.gd:1020）、`spawn_altar`（scripts/main.gd:1052） 等 27 处
- **关键算法/控制流**：1 个分支判断；调用 `new`、`Color`、`Vector2`、`add_child`、`add_theme_font_size_override`、`add_theme_color_override`、`hide_all`
- **状态变化**：`world`、`fade`、`dim`、`bar_top`、`bar_bottom`、`card`、`subtitle`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/campaign_v08.gd`、`tests/campaign_v08_shots.gd`、`tests/completion_v010.gd`、`tests/dialogue_ui.gd`

#### `hide_all`

- **位置**：`scripts/ui/transition_layer.gd:52`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`setup`（scripts/ui/transition_layer.gd:13）、`play_card`（scripts/ui/transition_layer.gd:61）、`cancel`（scripts/ui/transition_layer.gd:86）、`finish_now`（scripts/ui/transition_layer.gd:94）
- **关键算法/控制流**：1 个分支判断；调用 未识别到对其它函数的调用
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `duration`

- **位置**：`scripts/ui/transition_layer.gd:57`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`base`：float
- **返回值**：声明为 `float`；函数体有 1 处 `return`：第 58 行 `return 0.01 if (is_instance_valid(world) and world.effects.reduced_motion) else base`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`play_card`（scripts/ui/transition_layer.gd:61）、`flash`（scripts/ui/transition_layer.gd:118）
- **关键算法/控制流**：0 个分支判断；调用 `is_instance_valid`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `play_card`

- **位置**：`scripts/ui/transition_layer.gd:61`（成员函数，函数体 21 行）
- **用途**：章节标题卡：淡入→停留→淡出，然后回调。
- **参数**：`title`：String、`detail`：String、`on_done`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`card`（scripts/ui/game_ui.gd:523）
- **关键算法/控制流**：1 个分支判断；调用 `create_tween`、`tween_property`、`duration`、`parallel`、`tween_interval`、`tween_callback`、`hide_all`、`_fire`
- **状态变化**：`pending`、`tween`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `cancel`

- **位置**：`scripts/ui/transition_layer.gd:86`（成员函数，函数体 4 行）
- **用途**：调试跳转前的“硬取消”：不触发回调，只把转场收干净。 与 finish_now() 的区别是绝不能调用 pending 回调，否则会继续跑到旧的章节流程里。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_physics_process`（scripts/main.gd:1717）、`tick`（scripts/systems/charged_attack.gd:14）、`release`（scripts/systems/charged_attack.gd:21）、`execute`（scripts/systems/developer_tools.gd:24）、`swap`（scripts/systems/weapon_system.gd:58） 等 17 处
- **关键算法/控制流**：1 个分支判断；调用 `is_valid`、`kill`、`hide_all`
- **状态变化**：`pending`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/acts.gd`、`tests/dialogue_ui.gd`、`tests/difficulty.gd`、`tests/overlay.gd`

#### `finish_now`

- **位置**：`scripts/ui/transition_layer.gd:94`（成员函数，函数体 6 行）
- **用途**：短暂黑幕，用于切章与死亡重开。 玩家按键/点击即可跳过章节卡；测试与“跳过剧情”走同一条路径。
- **参数**：无
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 96 行 `return`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`skip_transition`（scripts/ui/game_ui.gd:565）、`_unhandled_input`（scripts/ui/transition_layer.gd:108）
- **关键算法/控制流**：2 个分支判断；调用 `is_valid`、`kill`、`hide_all`、`_fire`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_fire`

- **位置**：`scripts/ui/transition_layer.gd:102`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：无
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：下划线开头但不在已知引擎回调表中，需人工确认调用时机。
- **静态调用方**：`play_card`（scripts/ui/transition_layer.gd:61）、`finish_now`（scripts/ui/transition_layer.gd:94）
- **关键算法/控制流**：1 个分支判断；调用 `is_valid`、`call`
- **状态变化**：`pending`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `_unhandled_input`

- **位置**：`scripts/ui/transition_layer.gd:108`（成员函数，函数体 8 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`event`：InputEvent
- **返回值**：声明为 `void`；函数体有 1 处 `return`：第 110 行 `return`
- **调用时机**：输入事件未被界面消费时由引擎调用
- **静态调用方**：`run`（tests/achievements.gd:20）
- **关键算法/控制流**：3 个分支判断；调用 `is_valid`、`finish_now`、`get_viewport`、`set_input_as_handled`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/achievements.gd`

#### `flash`

- **位置**：`scripts/ui/transition_layer.gd:118`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`on_mid`：Callable
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：静态匹配未找到调用方（可能是引擎回调、信号处理函数，或只被外部脚本调用）
- **关键算法/控制流**：1 个分支判断；调用 `create_tween`、`tween_property`、`duration`、`tween_callback`、`is_valid`、`call`
- **状态变化**：`tween`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/ui_tokens.gd`

**系统归属**：界面层 ｜ **行数**：21 ｜ **函数**：1

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：无 preload 依赖


### 函数清单

#### `frame`

- **位置**：`scripts/ui/ui_tokens.gd:15`（静态函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`active`：bool（默认 `false`）
- **返回值**：声明为 `StyleBoxFlat`；函数体有 1 处 `return`：第 21 行 `return style`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_ready`（scripts/ui/inventory_slot.gd:20）
- **关键算法/控制流**：0 个分支判断；调用 `new`、`Color`、`set_border_width_all`、`set_corner_radius_all`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

---

## `scripts/ui/world_marker_layout.gd`

**系统归属**：界面层 ｜ **行数**：78 ｜ **函数**：8

**继承**：`RefCounted` ｜ **class_name**：`（无）`

**职责**：源码文件头未写注释。

**读取的数据文件**：无直接读取

**依赖的脚本**：`scripts/systems/runtime_budget.gd`、`scripts/ui/icon_vocabulary.gd`、`scripts/ui/ui_tokens.gd`


### 函数清单

#### `begin`

- **位置**：`scripts/ui/world_marker_layout.gd:16`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`world`：Node
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`begin_chapter`（scripts/main.gd:835）、`handle_charge_input`（scripts/main.gd:2713）、`jump_chapter`（scripts/systems/debug_director.gd:89）、`_replay`（scripts/systems/debug_director.gd:358）、`draw_ground`（scripts/systems/depth_view.gd:19） 等 13 处
- **关键算法/控制流**：3 个分支判断；调用 `clear`、`reserve`、`Rect2`、`Vector2`、`is_instance_valid`
- **状态变化**：`rejected`、`request_count`
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/capture.gd`、`tests/features_v010.gd`、`tests/features_v012.gd`、`tests/overlay.gd`

#### `keys`

- **位置**：`scripts/ui/world_marker_layout.gd:22`（成员函数，函数体 6 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`rect`：Rect2
- **返回值**：声明为 `Array[Vector2i]`；函数体有 1 处 `return`：第 28 行 `return result`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`write`（scripts/systems/achievement_system.gd:312）、`begin_frame`（scripts/systems/path_network.gd:67）、`tick`（scripts/systems/reaction_system.gd:58）、`reserve`（scripts/ui/world_marker_layout.gd:29）、`free_space`（scripts/ui/world_marker_layout.gd:34） 等 9 处
- **关键算法/控制流**：2 个分支判断；调用 `Vector2i`、`floori`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/dialogue_ui.gd`、`tests/difficulty.gd`、`tests/pacing.gd`、`tests/repro.gd`

#### `reserve`

- **位置**：`scripts/ui/world_marker_layout.gd:29`（成员函数，函数体 4 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`rect`：Rect2
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_ground`（scripts/systems/depth_view.gd:19）、`begin`（scripts/ui/world_marker_layout.gd:16）、`place`（scripts/ui/world_marker_layout.gd:40）
- **关键算法/控制流**：2 个分支判断；调用 `size`、`append`、`keys`、`has`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `free_space`

- **位置**：`scripts/ui/world_marker_layout.gd:34`（成员函数，函数体 5 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`rect`：Rect2
- **返回值**：声明为 `bool`；函数体有 1 处 `return`：第 39 行 `return true`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`place`（scripts/ui/world_marker_layout.gd:40）
- **关键算法/控制流**：4 个分支判断；调用 `encloses`、`keys`、`get`、`intersects`、`grow`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：静态匹配未找到引用该函数的测试

#### `place`

- **位置**：`scripts/ui/world_marker_layout.gd:40`（成员函数，函数体 20 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`point`：Vector2、`id`：String、`text`：String（默认 `""`）、`priority`：int（默认 `50`）
- **返回值**：声明为 `Dictionary`；函数体有 1 处 `return`：第 59 行 `return place(point,id,"",priority)`
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`draw_record`（scripts/ui/world_marker_layout.gd:67）、`run`（tests/features_v012.gd:14）
- **关键算法/控制流**：5 个分支判断；调用 `value`、`get_ticks_msec`、`has`、`maxf`、`minf`、`get_string_size`、`Vector2`、`slice`、`Rect2`、`free_space` 等 12 个
- **状态变化**：`request_count`、`rejected`
- **边界条件**：提前返回处即边界条件，见上方 return 列表
- **相关测试**：`tests/features_v012.gd`

#### `paint`

- **位置**：`scripts/ui/world_marker_layout.gd:61`（成员函数，函数体 1 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`_canvas`：Node2D、`point`：Vector2、`id`：String、`text`：String、`color`：Color、`priority`：int（默认 `50`）
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`_draw`（scripts/systems/arena_view.gd:370）、`draw_ground`（scripts/systems/depth_view.gd:19）、`draw_marker`（scripts/systems/depth_view.gd:121）、`draw_record`（scripts/ui/world_marker_layout.gd:67）
- **关键算法/控制流**：1 个分支判断；调用 `size`、`value`、`append`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

#### `flush`

- **位置**：`scripts/ui/world_marker_layout.gd:63`（成员函数，函数体 3 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`canvas`：Node2D
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`request_quit`（scripts/main.gd:2495）、`draw_ground`（scripts/systems/depth_view.gd:19）、`tick`（scripts/systems/discovery_archive.gd:28）、`save_impl`（scripts/systems/run_save.gd:69）、`run`（tests/interwoven.gd:22）
- **关键算法/控制流**：1 个分支判断；调用 `sort_custom`、`draw_record`、`clear`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：`tests/interwoven.gd`

#### `draw_record`

- **位置**：`scripts/ui/world_marker_layout.gd:67`（成员函数，函数体 11 行）
- **用途**：**源码未写注释**，用途需读函数体；本手册不代为推断。
- **参数**：`canvas`：Node2D、`entry`：Dictionary
- **返回值**：声明为 `void`；函数体没有 `return`；有分支但全部汇合到末尾
- **调用时机**：由调用方决定；见上方调用方列表。
- **静态调用方**：`flush`（scripts/ui/world_marker_layout.gd:63）
- **关键算法/控制流**：3 个分支判断；调用 `place`、`is_empty`、`distance_squared_to`、`draw_line`、`Color`、`draw_circle`、`paint`、`draw_rect`、`draw_string`、`Vector2`
- **状态变化**：未识别到对本文件成员变量的写入
- **边界条件**：函数体无提前返回；分支判断见「关键算法/控制流」
- **相关测试**：静态匹配未找到引用该函数的测试

---

