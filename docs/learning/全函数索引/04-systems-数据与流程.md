# 全函数索引 · 卷四：数据 / 剧情 / 存档 / 音频 / 调试

> 本卷扫描时间：2026-09-29 15:37 CST ｜ 工作树 HEAD：97e44c0 ｜ 分支：feature/v0.6.0-difficulty-depth
> 未提交变动：scripts/systems/run_metrics.gd 正被并发修改；本索引以最后扫描的工作树版本为准。
> v0.6.0 仍在开发中；动态数值与精确断言数请以代码或自动报告为准。

**核实修正（`git status --porcelain -- scripts/systems` 实测输出）**：除 `run_metrics.gd` 外，工作树中
`combat_system.gd`、`difficulty_curve.gd`、`effects_system.gd`、`spawn_director.gd` 也处于已修改未提交状态，
另有未跟踪的 `ground_light.gd.uid`、`run_metrics.gd.uid`。这四个文件均**不在本卷覆盖范围内**，
不影响本卷 199 条索引的完整性；但 `run_metrics.gd` 的行号引用请以重新扫描为准。

## 本卷覆盖

| 文件 | 函数数 | 角色 |
| --- | ---: | --- |
| `scripts/systems/story_graph.gd` | 77 | 章节图：旗标、关系、选项后效、战场修正、结局判定、数据校验与可达性 |
| `scripts/systems/debug_director.gd` | 46 | F12 调试侧边栏背后的逻辑（沙盒存档、跳转、重置、备份） |
| `scripts/systems/achievement_system.gd` | 24 | 事件驱动本地成就（v2），只增不减、幂等、剧透保护 |
| `scripts/systems/run_metrics.gd` | 15 | 运行时度量：出怪三闸门计数、人口峰值、攻击调度 |
| `scripts/systems/audio_system.gd` | 11 | 有限音效池、重复限流、双轨淡入淡出、音量持久化 |
| `scripts/systems/story_archive.gd` | 7 | 跨局档案：章节记忆、结局、回响 |
| `scripts/systems/tutorial_state.gd` | 7 | 「看过就不再弹」的新手说明状态 |
| `scripts/systems/keymap_text.gd` | 5 | 按键文案的唯一来源（运行时读 InputMap） |
| `scripts/systems/game_data.gd` | 3 | data/*.json 集中加载 |
| `scripts/systems/upgrade_system.gd` | 2 | 升级候选过滤与滚动三选一 |
| `scripts/systems/scene_script.gd` | 2 | 过场文本切行工具 |
| **合计** | **199** | |

`rg -n "^\s*(static\s+)?func " scripts/systems/<每个文件>` 逐文件计数与上表一致，合计 199，无出入。

## 阅读约定

- **签名**照抄源码；源码未标注返回类型或参数类型时写「源码未声明」，不做推断。
- **调用方 / 触发入口**均为 `rg` 可搜到的真实调用点。标注 `内部` 表示只被本文件内其它函数调用，
  不存在外部调用者，**不是**可手工调用的 API。
- **状态与副作用**中出现的 `user://` 一律写全文件名。
- 「无专门测试」表示 `tests/` 下没有直接断言该函数的套件。

---

# 一、`scripts/systems/story_graph.gd`（77）

`extends RefCounted`。数据驱动的章节图模型：从 `data/story.json` + 各路线 JSON 加载章节，
在局内维护旗标 / 关系 / 抉择记录，把章节数据与战场修正合成为 `StageDirector` 可消费的任务字典，
并在 `validate()` 里做结构检查与穷举可达性分析。跨局痕迹只有声明 `persist` 的回响旗标会写进 `story_archive`。

**状态边界常量**（`MAX_LOG=60`、`MAX_CHOICES=40`、`MAX_VISITED=32`、`MAX_PATHS=20000`、`MAX_DEPTH=24`、
`MAX_ISSUES=64`、`MAX_PENDING_ACHIEVEMENTS=32`）是本文件所有容器上限的出处，下文不再重复。

---

### `setup_levels(source: Dictionary) -> void`

- **签名**：`func setup_levels(source: Dictionary) -> void`
- **功能与适用状态**：把 `data/levels.json` 解析结果里的 `levels` 段装进 `levels` 成员。v0.6.0 关卡个性
  （逐幕地图主题、逐幕落焰、可选祭坛）的入口。构造后、`mission_for()` 之前调用才有意义。
- **调用方 / 触发入口**：仅内部 —— `_init()` 第 69 行在 `res://data/levels.json` 存在时自行调用。
  无外部调用者。
- **执行原理 / 关键分支**：`source is Dictionary` 时取 `source["levels"]`，否则退化为 `{}`；
  强制 `as Dictionary` 转型。O(1)。
- **状态与副作用**：只写 `levels`。不发信号，不写 `user://`。
- **调用例子 / 最短调用链**：`Story.new(data.story, archive)` → `_init()` → `setup_levels(parsed)`。
- **相关测试 / 调试办法**：无专门测试；`tests/pacing.gd:51` 用同口径最小合并做旁证，`tools/apply_v06_levels.py` 是数据生成方。

### `_init(source: Dictionary = {}, archive: RefCounted = null) -> void`

- **签名**：`func _init(source: Dictionary = {}, archive: RefCounted = null) -> void`
- **功能与适用状态**：构造函数。把 `story.json` 全量存进 `meta`，按 `meta.flags` 初始化旗标字典，
  加载敌人名表，自行加载 `levels.json`，并在传入 archive 时还原声明 `persist` 的回响。
- **调用方 / 触发入口**：`Story.new(...)` —— `scripts/main.gd:225`；
  `scripts/systems/debug_director.gd:60, 352, 363, 419, 565`；`tests/story.gd:69, 119, 127, 133, 138, 234, 304, 377`；
  `tests/field.gd:104, 118`；`tests/achievements.gd:59, 187` 等。
- **执行原理 / 关键分支**：O(F) 遍历 `meta.flags` 建 key；`_load_enemy_names()` 走一次 JSON 解析；
  `FileAccess.file_exists("res://data/levels.json")` 为假时跳过关卡个性；`archive and "echoes" in archive`
  才做回响还原 —— 用 `"echoes" in archive` 而不是 `has_method`，因此传 `null` 与传旧版 archive 都安全。
- **状态与副作用**：写 `meta`、`chapters`、`order`、`flags`、`enemy_names`、`levels`。不发信号。
  读 `user://` 无，写 `user://` 无（archive 自身的读写由 story_archive.gd 负责）。
- **调用例子 / 最短调用链**：`main.gd:225 story = Story.new(data.story, archive)` → `_init()`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/field.gd`、`tests/smoke.gd:27`（`game.story.order.size() == 21`）。

### `_load_enemy_names() -> void`

- **签名**：`func _load_enemy_names() -> void`
- **功能与适用状态**：读 `res://data/enemies.json`，把 `kind → name` 存进 `enemy_names`，
  供 `enemy_label()` 把内部 id 翻成中文名。
- **调用方 / 触发入口**：内部 —— 仅 `_init()` 第 64 行。
- **执行原理 / 关键分支**：文件不存在直接 return（`enemy_names` 保持空）；
  `JSON.parse_string` 结果不是 Dictionary 也 return。O(E) 遍历敌人种类。
- **状态与副作用**：写 `enemy_names`。副作用是 `_enemy_known()` 的判定结果依赖它是否为空 ——
  空表时 `_enemy_known` 一律返回 true（跳过校验），这是数据缺失时的容错。
- **调用例子 / 最短调用链**：`Story.new(...)` → `_init()` → `_load_enemy_names()`。
- **相关测试 / 调试办法**：`tests/field.gd:106` 间接断言（`graph.validate().is_empty()`）。

### `load_routes() -> void`

- **签名**：`func load_routes() -> void`
- **功能与适用状态**：按 `meta.routes` 里的 `file` 字段逐个读取路线 JSON 并 `add_chapters()`。
  构造之后、`start_route()` 之前必须调用，否则 `chapters` 为空、`order` 为空。
- **调用方 / 触发入口**：`scripts/main.gd` 启动路径（经 `story.load_routes()`）；
  `scripts/systems/debug_director.gd:61, 353, 364, 420, 566`；
  `tests/story.gd:70, 120, 128, 134`；`tests/dialogue_ui.gd:538`；`tests/achievements.gd:59, 187, 298`；`tests/field.gd`。
- **执行原理 / 关键分支**：O(R) 遍历路线。三条失败分支各自 `data_issues.append`：
  `file` 为空 → 跳过（不记问题）；文件不存在 → 「路线文件缺失」；解析结果不是 Array → 「路线文件格式错误」。
  路径是运行时读的，导出时 `data/*.json` 需在包内。
- **状态与副作用**：写 `chapters`、`order`（经 `add_chapters`）、`data_issues`。不发信号，不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd` 启动 → `story.load_routes()` → `add_chapters(parsed)`。
- **相关测试 / 调试办法**：`tests/story.gd`（`graph.load_routes()` 后直接断言章节数）；`tests/field.gd:104`。

### `add_chapters(source: Array) -> void`

- **签名**：`func add_chapters(source: Array) -> void`
- **功能与适用状态**：把一批章节字典注册进 `chapters`，同时把 id 追加到 `order`。测试可先构造再手工灌数据。
- **调用方 / 触发入口**：内部 —— `load_routes()` 第 94 行；外部 —— `tests/achievements.gd:172`
  （`big.add_chapters(chapters)`，为可达性压力测试灌入大量章节）。
- **执行原理 / 关键分支**：O(N) 遍历。三条拒绝分支：不是 Dictionary 或缺 `id` → 「章节缺少 id」；
  `chapters.has(chapter.id)` → 「章节 id 重复」；两者都只记 `data_issues` 并 `continue`。**先到先得**，
  重复 id 不会覆盖已注册的章节。
- **状态与副作用**：写 `chapters`、`order`、`data_issues`。不写 `user://`。
- **调用例子 / 最短调用链**：`load_routes()` → `add_chapters(parsed)`。
- **相关测试 / 调试办法**：`tests/achievements.gd:172`。

### `static func as_list(value: Variant) -> Array`

- **签名**：`static func as_list(value: Variant) -> Array`（**static**）
- **功能与适用状态**：把「字符串或数组」两种数据写法统一成数组。数据作者漏写方括号时的容错层。
- **调用方 / 触发入口**：内部 `apply_one`、`declared_achievements`、`resolve_ending`、`_validate_acts`、`_validate_effects`；
  外部 `scripts/systems/debug_director.gd:312, 315, 376, 379, 391, 405, 407`。
- **执行原理 / 关键分支**：`null → []`；`Array → 原样返回`（**不复制**）；其余 → `[value]`。O(1)。
- **状态与副作用**：纯函数，无状态改动。注意返回的可能是调用方传入的**同一个数组引用**。
- **调用例子 / 最短调用链**：`debug_director.gd:312 for id in Story.as_list(effect.get("flag", []))`。
- **相关测试 / 调试办法**：无专门测试（被 `tests/story.gd` 的旗标断言间接覆盖）。

### `start_route(route_id: String, archive: RefCounted = null) -> String`

- **签名**：`func start_route(route_id: String, archive: RefCounted = null) -> String`
- **功能与适用状态**：开一局新路线：清空全部局内状态，按 `meta` 重置旗标与关系，还原持久回响，
  再 `begin()` 到该路线的起始章。返回起始章 id。state 无关，但只在进入一局时调用一次。
- **调用方 / 触发入口**：`scripts/systems/debug_director.gd:354, 365`（`_replay` / `_fresh_route`）；
  `tests/story.gd:110, 112, 121, 129, 135, 140`；`tests/capture.gd:114`；`tests/v041_shots.gd:99`。
- **执行原理 / 关键分支**：O(F+R) —— 清空后重建 `flags` / `relations`，再 O(F) 还原 persist 回响。
  最后 `begin(current_of_route(route_id))`；路线 id 不存在时 `current_of_route` 返回 `""`，
  `begin("")` 会把 `current` 置空串并给 `visited` 追加一个空串（**没有防护**）。
- **状态与副作用**：重置 `route`/`current`/`ending_resolved`/`flags`/`relations`/`choices`/`visited`/
  `log_lines`/`pending_battle`/`pending_achievements`/`facts`；emit `changed`（经 `begin`）。
  不写 `user://`。`facts` 被重建为 `{"ally_alive": true}`。
- **调用例子 / 最短调用链**：`main.gd` 开局 → `story.start_route(route, archive)` → `begin(start)`。
- **相关测试 / 调试办法**：`tests/story.gd:110-141`。

### `current_of_route(route_id: String) -> String`

- **签名**：`func current_of_route(route_id: String) -> String`
- **功能与适用状态**：查某条路线的起始章 id。O(R) 线性查找，找不到返回 `""`。
- **调用方 / 触发入口**：内部 `start_route`；`scripts/systems/debug_director.gd:225`（`_search` 取 BFS 起点）；
  `scripts/ui/debug_sidebar.gd:272`（「跳到第一章」按钮）。
- **执行原理 / 关键分支**：`str(entry.id) == route_id` 命中即返回 `str(entry.start)`；遍历完返回 `""`。
- **状态与副作用**：纯查询，无副作用。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:272 jump_chapter(world.story.current_of_route(route))`。
- **相关测试 / 调试办法**：`tests/debug.gd`（跳转链路间接覆盖）。

### `chapter(id: String) -> Dictionary`

- **签名**：`func chapter(id: String) -> Dictionary`
- **功能与适用状态**：取章节字典，不存在时返回 `{}`（不返回 null）。全流程的章节数据读取口。
- **调用方 / 触发入口**：`scripts/main.gd:1121, 1122, 1141, 1324`；
  `scripts/systems/debug_director.gd:371`；`tests/field.gd:110`；内部多处。
- **执行原理 / 关键分支**：`chapters.get(id, {})`，O(1)。**返回值是内部字典的引用，不是副本** ——
  调用方若修改会污染章节数据（`mission_for` 因此用 `duplicate(true)` 再改）。
- **状态与副作用**：纯查询，无副作用。
- **调用例子 / 最短调用链**：`main.gd:1141 story.chapter(story.current).get("choice", {})`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/field.gd:110`。

### `flag_label(id: String) -> String`

- **签名**：`func flag_label(id: String) -> String`
- **功能与适用状态**：取旗标的中文标签，未登记时回落为 id 本身。
- **调用方 / 触发入口**：`scripts/main.gd:567`（因果账本逐行渲染）；
  内部 `apply_one`（写日志）、`ledger`。
- **执行原理 / 关键分支**：`meta.flags[id].label`，三层 `get` 链，任一层缺失返回 `id`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`main.gd:567 lines += "★ %s —— %s\n" % [story.flag_label(flag_id), ...]`。
- **相关测试 / 调试办法**：无专门测试。

### `flag_desc(id: String) -> String`

- **签名**：`func flag_desc(id: String) -> String`
- **功能与适用状态**：取旗标说明，未登记时返回空串。与 `flag_label` 同构。
- **调用方 / 触发入口**：`scripts/main.gd:567`；内部 `ledger`。
- **执行原理 / 关键分支**：`meta.flags[id].desc`，缺省 `""`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：同 `flag_label`。
- **相关测试 / 调试办法**：无专门测试。

### `flag_persists(id: String) -> bool`

- **签名**：`func flag_persists(id: String) -> bool`
- **功能与适用状态**：判定某旗标是否声明为跨局持久（回响）。决定该旗标是否会写进 `story_archive`。
- **调用方 / 触发入口**：内部 `_init`、`start_route`、`ledger`；
  `scripts/main.gd:565`（`if not story.flag_persists(flag_id): continue`）；`tests/story.gd:307`。
- **执行原理 / 关键分支**：`bool(meta.flags[id].persist)`，缺省 false。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`main.gd:565 for flag_id in ...: if not story.flag_persists(flag_id): continue`。
- **相关测试 / 调试办法**：`tests/story.gd:307`。

### `speaker_info(name: String) -> Dictionary`

- **签名**：`func speaker_info(name: String) -> Dictionary`
- **功能与适用状态**：说话人信息层的数据来源：`story.json` 的 `speakers` 表 + 本局关系值。
  返回 `{key, color, role, known}`。界面层只读这里，缺字段时给中性缺省，
  因此「没登记过的说话人」不会借用某个已知角色的颜色或立绘。
- **调用方 / 触发入口**：`scripts/main.gd:304`（`world.speaker_info` 转发）→
  `scripts/ui/dialogue_layer.gd:302-306`；`tests/dialogue_ui.gd:559, 562`。
- **执行原理 / 关键分支**：默认 `color = "8fa9ad"`、`role = "身份未记录（数据里没有登记这个说话人）"`、
  `known = not entry.is_empty()`。若条目声明了 `relation` 且该关系在当前 `relations` 里值非 0，
  把 `role` 拼成 `"<role> · 关系 %+d"`。O(1)。
- **状态与副作用**：纯查询，读 `relations` 但不修改。
- **调用例子 / 最短调用链**：`dialogue_layer.gd:293 var info := speaker_info(name)` →
  `main.gd:304 story.speaker_info(name)`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd:558-562`（断言未登记说话人不借用立绘、已登记说话人带 key）。

### `declared_speakers() -> Array[String]`

- **签名**：`func declared_speakers() -> Array[String]`
- **功能与适用状态**：数据里出现过的全部说话人 id（去重、保持首次出现顺序）。启动时与 `speakers` 表交叉校验。
- **调用方 / 触发入口**：`tests/dialogue_ui.gd:558`。生产代码中无调用者。
- **执行原理 / 关键分支**：O(章节数 × 每章行数) 双重循环；内层 `not who in result` 是 O(已收集数) 的线性查找，
  整体最坏 O(N²)。空 `who` 被跳过。
- **状态与副作用**：纯查询，不改状态。
- **调用例子 / 最短调用链**：`tests/dialogue_ui.gd:558 graph.declared_speakers().size() >= 8`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd:558`。

### `chapter_lines(id: String) -> Array`

- **签名**：`func chapter_lines(id: String) -> Array`
- **功能与适用状态**：章节里会出现给玩家看的全部台词行（开场 / 结算 / 条件变体 / 幕间节拍），供校验与测试读取。
- **调用方 / 触发入口**：`tests/dialogue_ui.gd:546`。生产代码无调用者（生产走 `intro_lines` / `chapter()`）。
- **执行原理 / 关键分支**：直接转发 `_all_lines(chapters.get(id, {}))`；
  章节不存在时传 `{}`，`_all_lines` 会对空字典逐个 `get` 返回空数组，结果为空数组而非报错。O(N)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`tests/dialogue_ui.gd:546 var lines: Array = graph.chapter_lines(id)`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd:538-562`（行长预算、说话人登记）。

### `_all_lines(entry: Dictionary) -> Array`

- **签名**：`func _all_lines(entry: Dictionary) -> Array`
- **功能与适用状态**：把一章（或一幕）里所有「给玩家看的台词」收集成一个扁平数组。
  覆盖 `lines`、`outcome_lines`、`variants[].lines_add`、`objective.acts[].after`、`acts[].after_if[].lines_add`。
- **调用方 / 触发入口**：内部 —— `declared_speakers`、`chapter_lines`、`_validate_lines`。
- **执行原理 / 关键分支**：顺序收集五类来源，全部经 `_collect_lines` 做类型过滤。
  源码注释明确警告：**不要写 `value or []`** —— GDScript 的 `or` 返回 bool，
  `for line in value or []` 会变成遍历 `true` 并抛 "Unable to iterate on object of type 'bool'"，
  因此所有取值都必须显式做类型判断。O(N)。
- **状态与副作用**：纯查询，返回新数组。
- **调用例子 / 最短调用链**：`_validate_lines(entry, id, issues)` → `_all_lines(entry)`。
- **相关测试 / 调试办法**：间接由 `tests/dialogue_ui.gd`、`tests/pacing.gd` 覆盖。

### `_collect_lines(source: Variant, into: Array) -> void`

- **签名**：`func _collect_lines(source: Variant, into: Array) -> void`
- **功能与适用状态**：把 `source` 里所有 Dictionary 元素追加进 `into`，非数组与非字典元素静默丢弃。
- **调用方 / 触发入口**：内部 —— 仅 `_all_lines`。
- **执行原理 / 关键分支**：`not source is Array` 直接 return；逐元素 `is Dictionary` 过滤。O(N)。
- **状态与副作用**：原地修改传入的 `into` 数组（无返回值）。
- **调用例子 / 最短调用链**：`_all_lines` → `_collect_lines(entry.get("lines", []), result)`。
- **相关测试 / 调试办法**：无专门测试。

### `begin(id: String) -> void`

- **签名**：`func begin(id: String) -> void`
- **功能与适用状态**：把 `current` 切到指定章节，并把它记进 `visited`（不重复、不超 `MAX_VISITED`），
  最后 emit `changed`。所有章节进入路径的最终收敛点。
- **调用方 / 触发入口**：`scripts/main.gd:706`（`begin_chapter` 内）；
  `scripts/systems/debug_director.gd:98, 357`；
  `tests/overlay.gd:156`；`tests/story.gd:383`；`tests/v041_shots.gd:102`；`tests/capture.gd:117`；
  内部 `start_route`。
- **执行原理 / 关键分支**：`not id in visited and visited.size() < MAX_VISITED` 两个条件同时成立才追加 ——
  到达 32 章后 `visited` 不再增长（**不是**覆盖最旧，而是直接丢弃）。O(1)。
- **状态与副作用**：写 `current`、`visited`；emit `changed`。不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd:706 begin_chapter(id)` → `story.begin(chapter_id)` → `changed.emit()`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/overlay.gd`、`tests/runtime.gd`。

### `title_of(id: String) -> String`

- **签名**：`func title_of(id: String) -> String`
- **功能与适用状态**：拼出「章节号 · 标题」的显示名。
- **调用方 / 触发入口**：`scripts/main.gd:561, 732, 1129`；`scripts/systems/debug_director.gd:104`；
  `scripts/ui/debug_sidebar.gd:285`；`tests/story.gd:187`；内部 `finish_chapter`、`mission_for`。
- **执行原理 / 关键分支**：`"<chapter_label> · <title>"`，两段都缺失时结果是 `" · "`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`main.gd:1129 ui.dialogue(story.title_of(story.current), lines, after_chapter_outcome)`。
- **相关测试 / 调试办法**：`tests/story.gd:187`。

### `route_meta(route_id: String = "") -> Dictionary`

- **签名**：`func route_meta(route_id: String = "") -> Dictionary`
- **功能与适用状态**：取路线元数据字典；`route_id` 为空串时用当前 `route`。
- **调用方 / 触发入口**：`scripts/ui/chapter_map.gd:97, 145`；`scripts/ui/debug_sidebar.gd:270`；内部 `_positions_for`。
- **执行原理 / 关键分支**：O(R) 线性查找，未命中返回 `{}`。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`chapter_map.gd:97 var entry: Dictionary = graph.route_meta(str(route_ids[i]))`。
- **相关测试 / 调试办法**：`tests/story.gd`（章节图渲染链路）。

### `route_ids() -> Array[String]`

- **签名**：`func route_ids() -> Array[String]`
- **功能与适用状态**：按 `meta.routes` 声明顺序返回全部路线 id。
- **调用方 / 触发入口**：`scripts/ui/chapter_map.gd:80`（`route_ids = graph.route_ids()`）。
- **执行原理 / 关键分支**：O(R) 顺序追加，不去重。
- **状态与副作用**：纯查询，返回新数组。
- **调用例子 / 最短调用链**：`chapter_map.gd:80 route_ids = graph.route_ids()`。
- **相关测试 / 调试办法**：`tests/story.gd`。

### `route_of(id: String) -> String`

- **签名**：`func route_of(id: String) -> String`
- **功能与适用状态**：查某章节属于哪条路线。缺失时返回 `""`。
- **调用方 / 触发入口**：`scripts/main.gd:449, 559, 1148, 1322`；`scripts/systems/debug_director.gd:87, 214`；
  `scripts/ui/chapter_map.gd:111`；内部 `position_of`、`_symbolic_ending`。
- **执行原理 / 关键分支**：`chapters[id].route`，O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`main.gd:1148 achieve("choice_made", {..., "route": story.route_of(story.current)})`。
- **相关测试 / 调试办法**：`tests/story.gd`。

### `position_of(id: String) -> int`

- **签名**：`func position_of(id: String) -> int`
- **功能与适用状态**：章节在它自己路线里的位置（**1 起**）。难度曲线唯一认可的「进度」口径。
  仅在路线已加载、章节已注册时有意义。
- **调用方 / 触发入口**：`scripts/main.gd:714`（`director.story_position = story.position_of(chapter_id)`）。
- **执行原理 / 关键分支**：**为什么不用 `story.order` 的下标** —— `order` 是把三条路线文件内容按顺序
  拼起来的，`find(id) % 7` 只在「每条路线恰好 7 章且连续存放」时成立；任何一条路线加到第 8 章，
  后面两条路线的位置会整体错位成 0 起，也就是**后期被当成前期**，症状是「难度没涨」这种
  几乎不可能反查到索引上的表现。这里的做法：从该路线 `start` 出发沿 `next` 规则（**忽略条件，取所有
  可能分支**）做一次 BFS，第一次到达的距离就是位置；两条分支共享同一个位置，因此「走哪条分支」
  不改变难度，只有「走到第几章」会。`route_of` 返回空串时直接返回 1。
  **按路线缓存**（`position_cache[route_id]`）：章节图是静态数据，第二次直接命中，不重走 BFS。
  单次代价 O(V+E)，摊还后 O(1)。
- **状态与副作用**：首次调用写 `position_cache`（**只增不清**，但键数被路线数上限约束）。不发信号。
- **调用例子 / 最短调用链**：`main.gd:706 begin_chapter()` → `main.gd:714 story.position_of(chapter_id)` → `director.story_position`。
- **相关测试 / 调试办法**：`tests/difficulty.gd`（难度曲线依赖此值）；`main.gd:1023` 注释记录了这次口径变更。

### `_positions_for(route_id: String) -> Dictionary`

- **签名**：`func _positions_for(route_id: String) -> Dictionary`
- **功能与适用状态**：从路线起点沿 `next` 规则（忽略条件，取所有可能分支）BFS 出每个章节的深度 + 1。
  `position_of` 的缓存填充器。
- **调用方 / 触发入口**：内部 —— 仅 `position_of` 第 263 行。
- **执行原理 / 关键分支**：`distance = {start: 0}`，队列 BFS。三个跳过条件：
  `to == ""`、`not chapters.has(to)`、`distance.has(to)`（已访问）。
  循环条件 `head < queue.size() and distance.size() <= MAX_VISITED` —— 用 `MAX_VISITED`（32）
  作为扩展上限；章节图本身有环检测（`validate` 的 `_acyclic`），但这里仍要防数据损坏导致的无限扩展。
  返回前把每个深度 +1，使位置从 1 起。复杂度 O(V+E)，V 被 32 截断。
- **状态与副作用**：无（返回新字典，写由 `position_of` 负责）。
- **调用例子 / 最短调用链**：`position_of(id)` → 缓存未命中 → `_positions_for(route_id)`。
- **相关测试 / 调试办法**：`tests/difficulty.gd` 间接覆盖。

### `test(condition: Dictionary) -> bool`

- **签名**：`func test(condition: Dictionary) -> bool`
- **功能与适用状态**：用**当前局内状态**求值一个条件字典。选项过滤、变体筛选、跳转规则的核心判定。
- **调用方 / 触发入口**：`scripts/main.gd:1915`（`story.test(variant.get("if", {}))`）；
  `scripts/systems/debug_director.gd:374`；内部 `intro_lines`、`variant_rewards`、`options_for`、
  `resolve_next`、`resolve_ending`。
- **执行原理 / 关键分支**：直接转发静态方法 `matches(condition, flags, relations, choices, facts)`。
  O(条件字段数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`main.gd:1915 if variant is Dictionary and story.test(variant.get("if", {}))`。
- **相关测试 / 调试办法**：`tests/story.gd:144-146`（条件选项在未满足时不出现）。

### `static func matches(condition: Dictionary, state_flags: Dictionary, state_relations: Dictionary, state_options: Array, state_facts: Dictionary = {}) -> bool`

- **签名**：`static func matches(condition: Dictionary, state_flags: Dictionary, state_relations: Dictionary, state_options: Array, state_facts: Dictionary = {}) -> bool`（**static**）
- **功能与适用状态**：条件求值的唯一实现。支持六类子句：`flags`（全满足）、`flags_any`（命中一个）、
  `not_flags`（全不成立）、`relations`（不低于阈值）、`options`（选项 id 已选过）、`facts`（相等）。
- **调用方 / 触发入口**：`tests/story.gd:99-104`（逐条断言六类子句）；内部 `test`、`apply`；
  `scripts/systems/debug_director.gd:327`（`_condition_ok`）。
- **执行原理 / 关键分支**：**顺序短路** —— `flags` 逐项 `not state_flags.get(id, false)` 即 false；
  `flags_any` 非空时必须命中一个（`break` 提前退出）；`relations` 用 `<` 判不足；
  `options` 用 `in` 线性查找（O(选项数)）；`facts` 用 `bool() != bool()` 严格比较。
  **空条件恒为真**，所以「平淡」结局不需要额外规则就能兜底。O(子句总数)。
- **状态与副作用**：纯函数（static），不改任何状态。
- **调用例子 / 最短调用链**：`story.test(cond)` → `matches(cond, flags, relations, choices, facts)`。
- **相关测试 / 调试办法**：`tests/story.gd:99-104`；`tests/achievements.gd:74-76` 对同构的 `_context_matches` 有对应断言。

### `apply(effects: Array, context: Dictionary = {}) -> Dictionary`

- **签名**：`func apply(effects: Array, context: Dictionary = {}) -> Dictionary`
- **功能与适用状态**：应用一个效果数组，返回 `{rewards, battle, messages, applied}`。
  选项 `effects`、章节 `on_clear` 都走这里。
- **调用方 / 触发入口**：内部 `choose`、`finish_chapter`；`scripts/systems/debug_director.gd:129, 384`
  （`world.story.apply([{"flag": flag_id}])` 注入前置旗标）。
- **执行原理 / 关键分支**：先 `facts.duplicate()` 得到 `evaluation`，再用 `context` 覆盖同名键 ——
  所以 `context` 是「本次结算的事实假设」（如 `ally_alive`），不会污染长期 `facts`。
  逐条效果：`entry.has("if")` 且 `matches(...)` 为假则 `continue`（条件效果）。
  **未声明的旗标只记录不写入** —— 由 `apply_one` 里的 `note_issue` 负责。O(效果数 × 条件大小)。
- **状态与副作用**：写 `flags`、`relations`、`pending_achievements`（经 `apply_one`）、`data_issues`。
  **不直接写 `pending_battle`** —— 战场修正放在返回值的 `battle` 里，由调用方决定去向。
  不发信号（`choose` / `finish_chapter` 各自 emit）。
- **调用例子 / 最短调用链**：`choose()` → `apply(chosen.get("effects", []), context)` → `apply_one()` 逐条。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/achievements.gd:203-229`。

### `note_issue(message: String) -> void`

- **签名**：`func note_issue(message: String) -> void`
- **功能与适用状态**：登记一条数据问题。**有上限**：异常数据在反复重试时也不会让容器无限增长。
- **调用方 / 触发入口**：内部 —— `apply_one`、`merge_battle`。
- **执行原理 / 关键分支**：`data_issues.size() < MAX_ISSUES`（64）**且** `not message in data_issues`
  （去重）才追加。两个条件任一不成立就静默丢弃。O(现有问题数)。
- **状态与副作用**：写 `data_issues`；超过 64 条后**后续问题全部丢失**（这是有意的边界）。
- **调用例子 / 最短调用链**：`apply_one({"flag": ["未声明旗标"]}, result)` → `note_issue("未声明的旗标：...")`。
- **相关测试 / 调试办法**：`tests/field.gd:122`（构造坏数据断言语义）。

### `apply_one(entry: Dictionary, result: Dictionary) -> void`

- **签名**：`func apply_one(entry: Dictionary, result: Dictionary) -> void`
- **功能与适用状态**：单条效果的落地实现：旗标、清旗标、关系、奖励、成就线索、战场修正。
- **调用方 / 触发入口**：内部 —— `apply`、`variant_rewards`。
- **执行原理 / 关键分支**：六段，**顺序固定**：
  1. `flag`：必须是已声明旗标，否则 `note_issue("未声明的旗标：")` 且 `continue`；命中则写 true、
     追加到 `result.applied` 与 `result.messages`（消息用 `flag_label`）。
  2. `clear_flag`：只在**已存在**时置 false（未声明的静默忽略，不记问题）。
  3. `relation`：未声明则记问题；否则 `clampi(+Δ, -5, 5)` —— 关系值被硬夹在 `[-5, 5]`。
  4. `reward`：key 必须在 `REWARD_KEYS`（`hp/max_hp/damage/gold/speed/armor`），非法 key 记问题；
     合法则**累加**到 `result.rewards`。
  5. `achievement`：去重且 `pending_achievements.size() < MAX_PENDING_ACHIEVEMENTS`（32）才入队，
     并追加一条 `"成就线索"` 消息。**只在效果真正应用时入队**（真实事件，不看界面文案）。
  6. `battle`：交给 `merge_battle`。
  O(条目字段数)。
- **状态与副作用**：写 `flags`、`relations`、`pending_achievements`、`data_issues`；原地修改 `result`。
  不写 `user://`，不发信号。
- **调用例子 / 最短调用链**：`apply_one({"flag": "gate_open", "reward": {"gold": 10}}, result)`。
- **相关测试 / 调试办法**：`tests/story.gd`（旗标/奖励断言）、`tests/achievements.gd:208-212`。

### `merge_battle(target: Dictionary, source: Dictionary) -> void`

- **签名**：`func merge_battle(target: Dictionary, source: Dictionary) -> void`
- **功能与适用状态**：把一份战场修正合并进目标字典。三类字段三种合并策略。
- **调用方 / 触发入口**：内部 —— `apply_one`、`choose`（合并进 `pending_battle`）。
- **执行原理 / 关键分支**：key 必须在 `BATTLE_KEYS`（18 个），否则 `note_issue("未知战场修正：")` 且跳过。
  - `pool_add` / `pool_remove`：**去重并集**（`not str(value) in merged` 才 append）。
  - `note`：**去重并集**（收集成数组）。
  - 其余：**直接覆盖**（`target[key] = source[key]`）—— 因此同类修正不会叠加，
    除非调用方先自己合并数值（`_merge_objective` 就是这么做的）。
  O(键数)。
- **状态与副作用**：原地修改 `target`；写 `data_issues`。不写 `user://`。
- **调用例子 / 最短调用链**：`choose()` → `merge_battle(pending_battle, outcome.battle)`。
- **相关测试 / 调试办法**：`tests/story.gd:124-130`（`mission_for` 里合并结果的断言）。

### `intro_lines(id: String) -> Array`

- **签名**：`func intro_lines(id: String) -> Array`
- **功能与适用状态**：章节开场台词 = 固定 `lines` + 满足条件的 `variants[].lines_add`。
- **调用方 / 触发入口**：`scripts/main.gd:743`（章节开场对话序列）。
- **执行原理 / 关键分支**：先 `append_array(chapter(id).lines)`，再对每个 variant 调 `test()` 过滤后追加。
  `chapter` 返回 `{}` 时其 `.get("lines", [])` 为空数组，安全。O(变体数)。
- **状态与副作用**：纯查询（`test` 不写状态）。返回新数组。
- **调用例子 / 最短调用链**：`main.gd:743 ui.dialogue(title, story.intro_lines(chapter_id), func(): ...)`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`、`tests/v041_shots.gd`。

### `variant_rewards(id: String) -> Dictionary`

- **签名**：`func variant_rewards(id: String) -> Dictionary`
- **功能与适用状态**：满足条件的章节变体所带来的奖励与战场修正。结构同 `apply` 的返回值。
- **调用方 / 触发入口**：内部 —— `mission_for`（把 `.battle` 合进 objective、把 `.rewards` 挂到任务上）。
- **执行原理 / 关键分支**：对每个 variant 先 `test(variant.if)` 过滤；命中后只处理 `reward` 与 `battle`
  两个键（各自包成一次 `apply_one`）—— **变体里的 `flag` 不会被应用**，这是与 `on_clear` 的关键差别。
  O(变体数)。
- **状态与副作用**：通过 `apply_one` 可能写 `data_issues`（非法 key 时）、`flags`（本处不会，因为只传 reward/battle）。
  返回新字典，不改 `pending_battle`。
- **调用例子 / 最短调用链**：`mission_for()` → `variant_rewards(id)` → `_merge_objective(objective, variant_data.battle, changes)`。
- **相关测试 / 调试办法**：`tests/story.gd:124-130`（`mission_for` 的变体断言）。

### `options_for(id: String) -> Array`

- **签名**：`func options_for(id: String) -> Array`
- **功能与适用状态**：由条件过滤后的选项列表：**不满足前置的选项不会出现**，避免「假选项」。
- **调用方 / 触发入口**：`scripts/main.gd:1142`（`reopen_choice` 重画面板）；
  `tests/runtime_freeze.gd:163`；`tests/expansion.gd:379`；`tests/story.gd:144, 146, 384`；`tests/achievements.gd:464`；
  内部 `has_choice`、`choose`。
- **执行原理 / 关键分支**：遍历 `chapter(id).choice.options`，逐个 `test(option.if)` 过滤。O(选项数 × 条件大小)。
- **状态与副作用**：纯查询，返回新数组（元素是章节数据的**引用**）。
- **调用例子 / 最短调用链**：`main.gd:1142 ui.choice(prompt, story.options_for(story.current), choose_story_option)`。
- **相关测试 / 调试办法**：`tests/story.gd:144-146`（未满足时不出现、公开真相后出现第三个选项）。

### `has_choice(id: String) -> bool`

- **签名**：`func has_choice(id: String) -> bool`
- **功能与适用状态**：该章在当前状态下是否有可选项。决定章节结算后是弹抉择面板还是直接推进。
- **调用方 / 触发入口**：`scripts/main.gd:1133`（`after_chapter_outcome`）；
  `scripts/ui/chapter_map.gd:189`；`tests/overlay.gd:158`；`tests/capture.gd:119`；`tests/v041_shots.gd:104`。
- **执行原理 / 关键分支**：`not options_for(id).is_empty()`。**代价是完整跑一遍 `options_for`**，
  因此是一个 O(选项数) 的查询而非 O(1) 标志位。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`main.gd:1133 if story.has_choice(story.current): reopen_choice(); return`。
- **相关测试 / 调试办法**：`tests/overlay.gd:158`。

### `choose(id: String, option_id: String, context: Dictionary = {}) -> Dictionary`

- **签名**：`func choose(id: String, option_id: String, context: Dictionary = {}) -> Dictionary`
- **功能与适用状态**：玩家在抉择面板选了一个选项。只在 state 为 `choice` 时有意义
  （调用方 `main.gd:1144 choose_story_option` 有 `if state != "choice": return` 守卫）。
- **调用方 / 触发入口**：`scripts/main.gd:1146`（`choose_story_option` 回调内）；
  `scripts/systems/debug_director.gd:359`（回放）；`tests/story.gd:122, 136, 141`；
  `tests/overlay.gd:159`；`tests/capture.gd:120`；`tests/v041_shots.gd:105`。
- **执行原理 / 关键分支**：在 `options_for(id)` 的结果里按 `option.id` 线性查找到 `chosen`；
  **未命中直接返回 `{}`**（调用方据此判定无效选择）。命中后 `apply(chosen.effects, context)`。
  随后：`choices.size() < MAX_CHOICES`（40）才记录选项 id（**到顶后静默丢弃，不覆盖最旧**）；
  `outcome.battle.size() > 0` 时 `merge_battle(pending_battle, outcome.battle)`；
  有消息才 `push_log("抉择：<label>", ..., "choice")`。O(选项数 × 效果数)。
- **状态与副作用**：写 `choices`、`pending_battle`、`flags` / `relations`（经 `apply`）、
  `pending_achievements`、`log_lines`（经 `push_log`，上限 60，超出 `remove_at(0)` 丢最旧）；emit `changed`。
  不写 `user://`。**选择的战场修正不会在本章生效，而是留给下一章**（`pending_battle` 由
  `mission_for` → `consume_pending` 消费）。
- **调用例子 / 最短调用链**：`main.gd:1144 choose_story_option(option_id)` →
  `main.gd:1155 advance_story()` → `main.gd:1156 story.advance(story.current)`。
- **相关测试 / 调试办法**：`tests/story.gd:122-141`；`tests/achievements.gd:203-212`；`tests/runtime_freeze.gd:163`。

### `push_log(title: String, messages: Array, kind: String) -> void`

- **签名**：`func push_log(title: String, messages: Array, kind: String) -> void`
- **功能与适用状态**：往本局日志追加一条 `{kind, title, items}`，供结算页与账本展示。
- **调用方 / 触发入口**：内部 —— `choose`、`finish_chapter`、`resolve_ending`。
- **执行原理 / 关键分支**：`messages.duplicate()` 深拷贝一份（防止调用方后续改动）；
  然后 `while log_lines.size() > MAX_LOG: log_lines.remove_at(0)` —— 超 60 条丢最旧。
  **用 while 而非 if**，因此即使一次追加多条也不会漏清。O(丢弃数)。
- **状态与副作用**：写 `log_lines`（上限 60）。`kind` 取值有 `"choice"` / `"chapter"` / `"ending"`。
- **调用例子 / 最短调用链**：`choose()` → `push_log("抉择：守灯", messages, "choice")`。
- **相关测试 / 调试办法**：`tests/story.gd`（账本相关断言）。

### `finish_chapter(id: String, context: Dictionary = {}) -> Dictionary`

- **签名**：`func finish_chapter(id: String, context: Dictionary = {}) -> Dictionary`
- **功能与适用状态**：章节结算**第一步**：把 `context` 写进 `facts`、应用 `on_clear`、返回本章奖励与提示。
  与 `advance()` 分开是**必需的**：章节末尾的抉择会改变跳转目标，必须先应用选项再解析下一章。
- **调用方 / 触发入口**：`scripts/systems/debug_director.gd:358`（回放）；
  `tests/overlay.gd:157`；`tests/capture.gd:118`；`tests/v041_shots.gd:103`；
  内部 `complete`。生产路径由 `main.gd` 的章节结算流程驱动。
- **执行原理 / 关键分支**：先 `for key in context: facts[key] = context[key]` —— **`facts` 被永久更新**
  （例如 `ally_alive` 会一直保留到下次 `start_route`）。再 `apply(chapter(id).on_clear, context)`；
  有消息才 `push_log("章节完成：<title>", ..., "chapter")`。最后 `changed.emit()`。
  O(on_clear 条数)。
- **状态与副作用**：写 `facts`、`flags`、`relations`、`pending_achievements`、`log_lines`、`data_issues`；
  emit `changed`。不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd` 章节胜利 → `story.finish_chapter(story.current, {"ally_alive": has_ally()})`
  →（若有抉择）`choose()` → `advance()`。
- **相关测试 / 调试办法**：`tests/story.gd:192-197`（阵亡时本章 `on_clear` 尚未应用）；`tests/overlay.gd:157`。

### `advance(id: String) -> Dictionary`

- **签名**：`func advance(id: String) -> Dictionary`
- **功能与适用状态**：章节结算**第二步**：按**当前旗标**解析下一章；没有下一章时结算结局。
  返回 `{next, ending}`。
- **调用方 / 触发入口**：`scripts/main.gd:1156`（`advance_story` 内）；
  `tests/story.gd:396`；内部 `complete`。
- **执行原理 / 关键分支**：`resolve_next(id)`；若返回空串则 `result.ending = resolve_ending()`。O(跳转规则数)。
  注意：`next_id` 非空但目标章节不存在时，`resolve_next` 已经把它过滤成 `""`，因此同样走结局分支。
- **状态与副作用**：本函数自身不改状态；但经 `resolve_ending` 可能写 `ending_resolved`、
  `pending_achievements`、`log_lines` 并 emit `changed`。
- **调用例子 / 最短调用链**：`main.gd:1155 advance_story()` → `main.gd:1156 story.advance(story.current)` →
  `begin_chapter(result.next)` 或 `show_ending(result.ending)`。
- **相关测试 / 调试办法**：`tests/story.gd:396`。

### `complete(id: String, context: Dictionary = {}) -> Dictionary`

- **签名**：`func complete(id: String, context: Dictionary = {}) -> Dictionary`
- **功能与适用状态**：便捷组合（**测试与文档使用**）：结算 + 前进，把两步结果并成一个字典。
- **调用方 / 触发入口**：生产代码无调用者（`rg` 在 `scripts/` 下只命中定义行）。测试中亦未见直接调用。
- **执行原理 / 关键分支**：`finish_chapter` → `advance` → 拼成 `{next, ending, rewards, messages}` 并 emit `changed`。
  注意 **`changed` 会被 emit 两次**（`finish_chapter` 一次 + 本函数一次）。O(两步之和)。
- **状态与副作用**：同 `finish_chapter` + `advance` 的并集；额外多一次 `changed` 信号。
- **调用例子 / 最短调用链**：`graph.complete("lan_3_yin", {"ally_alive": true})`。
- **相关测试 / 调试办法**：无专门测试（生产与测试均未使用，属预留 API）。

### `resolve_next(id: String) -> String`

- **签名**：`func resolve_next(id: String) -> String`
- **功能与适用状态**：按当前旗标在 `next` 规则里找**第一条**满足条件的跳转。
- **调用方 / 触发入口**：内部 —— `advance`；`tests/story.gd:137, 142`。
- **执行原理 / 关键分支**：**首次命中即返回**（顺序敏感，数据作者的规则顺序决定优先级）；
  目标章节不存在时返回 `""` 而不是该 id —— 这一步把「指向不存在章节」的坏数据变成「本章收尾」。
  O(规则数 × 条件大小)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`advance()` → `resolve_next(id)`。
- **相关测试 / 调试办法**：`tests/story.gd:137, 142`（相信砚→同行分支、独自下炉心→独行分支）。

### `resolve_ending() -> Dictionary`

- **签名**：`func resolve_ending() -> Dictionary`
- **功能与适用状态**：结算当前路线的结局。**幂等**：已结算过则返回 `{}`。
- **调用方 / 触发入口**：`scripts/systems/debug_director.gd:125, 131`（跳转结局）；
  `tests/story.gd:402`；内部 `advance`。
- **执行原理 / 关键分支**：四段式回退：
  1. 只收集 `route` 匹配**且** `test(condition)` 通过的结局；
  2. 空则回退到该路线 `kind == "quiet"` 的结局；
  3. 还空则取该路线**第一个**结局（`break`）；
  4. 仍空则返回 `{}`。
  然后按 `priority` **降序** `sort_custom`，取 `candidates[0]`。
  命中后置 `ending_resolved = true`（后续调用一律返回 `{}`），
  并把结局声明的 `achievement` 去重入 `pending_achievements`（受 32 上限约束），
  再 `push_log("结局：<title>", ledger(true), "ending")` —— 日志里带的是**只含持久旗标**的账本。
  O(结局数 log 结局数 + 旗标数)。
- **状态与副作用**：写 `ending_resolved`、`pending_achievements`、`log_lines`；emit `changed`；不写 `user://`。
- **调用例子 / 最短调用链**：`advance()` → 无下一章 → `resolve_ending()` → `main.gd show_ending()`。
- **相关测试 / 调试办法**：`tests/story.gd:402`（结局不会重复触发）；`tests/achievements.gd`（结局成就）。

### `ledger(only_persist: bool = false) -> Array`

- **签名**：`func ledger(only_persist: bool = false) -> Array`
- **功能与适用状态**：因果线索：本局已点亮的旗标列表。结局页、章节图与暂停面板共用。
  `only_persist = true` 时只列声明 `persist` 的回响 —— `main.gd:1168` 用它算要写进档案的键。
- **调用方 / 触发入口**：`scripts/main.gd:1168`（`show_ending` 收集 `persist_keys`）、`main.gd:1196`（结局页渲染）；
  `scripts/ui/chapter_map.gd:196`；`tests/achievements.gd:208, 212`；`tests/expansion.gd:392`；`tests/story.gd:192, 197`。
- **执行原理 / 关键分支**：遍历 `meta.flags`（**不是 `flags`**，因此顺序等于数据声明顺序），
  跳过值为 false 的；`only_persist` 时再跳过非 persist 的。每项返回
  `{id, label, desc, persist}`。O(旗标总数)。
- **状态与副作用**：纯查询，返回新数组。
- **调用例子 / 最短调用链**：`main.gd:1168 for item in story.ledger(true): persist_keys.append(item.id)` → `archive.record_echoes(...)`。
- **相关测试 / 调试办法**：`tests/expansion.gd:392`（`ledger().size() <= meta.flags.size()`，容器有界）。

### `relation_snapshot() -> Array`

- **签名**：`func relation_snapshot() -> Array`
- **功能与适用状态**：本局各关系当前值的快照，供结局页与章节图展示。
- **调用方 / 触发入口**：`scripts/main.gd:1196`（`ui.ending(ending_data, story.ledger(), story.relation_snapshot(), buttons)`）；
  `scripts/ui/chapter_map.gd:196`。
- **执行原理 / 关键分支**：遍历 `meta.relations`，每项 `{id, name, value, desc}`；`value` 缺省 0。O(关系数)。
- **状态与副作用**：纯查询，返回新数组。
- **调用例子 / 最短调用链**：`show_ending()` → `story.relation_snapshot()` → 结局页。
- **相关测试 / 调试办法**：无专门测试。

### `take_achievements() -> Array[String]`

- **签名**：`func take_achievements() -> Array[String]`
- **功能与适用状态**：主脚本在每次剧情状态变化后取走待授予的成就 id。**取走即清空**（一次性队列语义）。
- **调用方 / 触发入口**：`scripts/main.gd:1379`（`drain_story_achievements`）。
- **执行原理 / 关键分支**：`pending_achievements.duplicate()` 后 `clear()`。O(队列长度)。
  **只有 `take_achievements` 会清空它**；`start_route` 也会清（开局时）。
- **状态与副作用**：清空 `pending_achievements`。不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd:1379 var pending: Array = story.take_achievements()` →
  `achievements.grant(id)` → `report_unlocks()`。
- **相关测试 / 调试办法**：`tests/achievements.gd`（剧情成就链路）。

### `declared_achievements() -> Array[String]`

- **签名**：`func declared_achievements() -> Array[String]`
- **功能与适用状态**：数据里出现过的全部成就 id。启动时与成就表交叉校验，**防止写错 id 静默失效**。
- **调用方 / 触发入口**：`scripts/main.gd:231`（启动自检）；`tests/achievements.gd:60, 62`。
- **执行原理 / 关键分支**：先扫 `meta.endings[].achievement`，再对每个章节经 `_all_effects` 扫
  `achievement` 键；两处都用 `not str(id) in result` 去重（O(n) 查找，最坏 O(N²)）。
- **状态与副作用**：纯查询，返回新数组。
- **调用例子 / 最短调用链**：`main.gd:231 for id in story.declared_achievements(): ...`（与 `achievements.definition` 对照）。
- **相关测试 / 调试办法**：`tests/achievements.gd:60-62`。

### `_all_effects(entry: Dictionary) -> Array`

- **签名**：`func _all_effects(entry: Dictionary) -> Array`
- **功能与适用状态**：收集一章里所有可能带 `achievement` 的效果条目：`on_clear`、全部 `variants`、
  全部 `choice.options[].effects`。
- **调用方 / 触发入口**：内部 —— 仅 `declared_achievements`。
- **执行原理 / 关键分支**：三类来源直接 `append` / `append_array`，**不做类型过滤**
  （调用方只 `.get("achievement", [])`，非字典元素会被 `as_list` 包成单元素数组，但 `get` 调用会失败 ——
  实际上只有 Dictionary 才走得到那一行）。O(效果数)。
- **状态与副作用**：纯查询，返回新数组。
- **调用例子 / 最短调用链**：`declared_achievements()` → `_all_effects(chapters[id])`。
- **相关测试 / 调试办法**：`tests/achievements.gd:60` 间接覆盖。

### `consume_pending() -> Dictionary`

- **签名**：`func consume_pending() -> Dictionary`
- **功能与适用状态**：取出待应用的战场修正，**章节开始时被主脚本消费一次**。
- **调用方 / 触发入口**：内部 —— 仅 `mission_for` 第 582 行。
- **执行原理 / 关键分支**：`duplicate(true)` 深拷贝后 `clear()`。O(键数)。
  **`pending_battle` 只保存「下一个章节」的修正**，章节开始时被消费，不会累积 —— 这是状态边界的核心保证。
- **状态与副作用**：清空 `pending_battle`。
- **调用例子 / 最短调用链**：`begin_chapter()` → `story.mission_for(id)` → `consume_pending()`。
- **相关测试 / 调试办法**：`tests/story.gd:124-130`（选项的战场修正出现在下一章任务上）。

### `mission_for(id: String) -> Dictionary`

- **签名**：`func mission_for(id: String) -> Dictionary`
- **功能与适用状态**：把章节数据、条件变体与待应用修正合成一个可直接交给 `StageDirector` 的任务字典。
  `begin_chapter` 的核心数据装配点。
- **调用方 / 触发入口**：`scripts/main.gd:711`（`begin_chapter` 首次进入本章时）；
  `tests/story.gd:124, 130, 238`；`tools/apply_v06_levels.py` 文档引用。
- **执行原理 / 关键分支**：**合并顺序是关键**：
  1. `objective` 深拷贝自章节数据；
  2. `_merge_level(id, objective)` 先合并 `data/levels.json` 的关卡个性；
  3. `variant_rewards(id).battle` 覆盖它 —— **玩家选择优先于章节预设**；
  4. `consume_pending()` 最后覆盖 —— 上一章抉择的修正优先级最高。
  每次合并都把人类可读的变化描述追加进 `changes`，最终拼成 `objective_note`（`"｜".join(changes)`）。
  任务字典含 30+ 个字段（`kind/title/duration/kills/cap/spawn_interval/scale/elite_at/tint/pool/
  warden_*/beacon_*/lamps/lamp_charge/snuff_time/bell/altar/ally/hazard/map/acts/events/
  enemy_hp/enemy_damage/extra_elite/variant_rewards` 等）。
  两个特判：`kind == "defend"` 且 `beacon_hp <= 0` 时强制回落到 120.0；
  `map` **不能**回落到 `entry["map"]` —— 那是章节图上的节点坐标数组 `[x, y]`，
  回落会把 `"[0.08, 0.86]"` 当成主题名（源码有显式警告）。O(章节数据规模)。
- **状态与副作用**：**消费 `pending_battle`**（经 `consume_pending`，清空）；可能写 `data_issues`（经
  `variant_rewards`）。不改 `flags`。不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd:706 begin_chapter(id)` → `main.gd:711 chapter_mission = story.mission_for(chapter_id)`
  → `director.set_mission(chapter_mission)`。
- **相关测试 / 调试办法**：`tests/story.gd:124-130, 238`；`tests/pacing.gd`（幕时长模型）。

### `_merge_level(id: String, objective: Dictionary) -> void`

- **签名**：`func _merge_level(id: String, objective: Dictionary) -> void`
- **功能与适用状态**：合并 `data/levels.json` 的关卡个性：逐幕地图主题、逐幕落焰、可选祭坛。
- **调用方 / 触发入口**：内部 —— 仅 `mission_for` 第 577 行。
- **执行原理 / 关键分支**：**只覆盖幕级 `map`/`hazard`，绝不动章级 `map`**（章级 `map` 是章节图坐标）。
  祭坛只在 `objective` 未显式声明时补入（**数据作者写的那一份优先**）。`levels` 无此章条目时直接 return。
  O(幕数)。
- **状态与副作用**：原地修改 `objective`（含 `acts` 数组里的字典）。
- **调用例子 / 最短调用链**：`mission_for()` → `_merge_level(id, objective)`。
- **相关测试 / 调试办法**：`tests/pacing.gd:51` 用同口径最小合并做旁证；`tools/apply_v06_levels.py`。

### `_parse_lamps(objective: Dictionary) -> Array`

- **签名**：`func _parse_lamps(objective: Dictionary) -> Array`
- **功能与适用状态**：把章节数据里的 `lamps` 解析成次灯对象数组（位置、半径、点灯时间、灯区半径）。
  缺省值只用于容错。
- **调用方 / 触发入口**：内部 —— 仅 `mission_for` 第 608 行。
- **执行原理 / 关键分支**：非 Dictionary 条目跳过；`position` 缺省 `[640, 430]`；
  `radius` 缺省 96.0、`halo` 缺省 0.0、`charge` 缺省 2.4。
  **`position` 被转成 `Vector2`**（章节 JSON 里是 `[x, y]` 数组）。O(灯数)。
- **状态与副作用**：纯构造，返回新数组。
- **调用例子 / 最短调用链**：`mission_for()` → `_parse_lamps(objective)` → 任务字典的 `"lamps"`。
- **相关测试 / 调试办法**：`tests/field.gd:106`（灯链数据校验）；`tests/pacing.gd:382`。

### `_parse_bell(objective: Dictionary) -> Dictionary`

- **签名**：`func _parse_bell(objective: Dictionary) -> Dictionary`
- **功能与适用状态**：解析誓言钟数据。**只识别声明过的字段，未知字段忽略**（由 `validate` 报出）。
- **调用方 / 触发入口**：内部 —— 仅 `mission_for` 第 611 行。
- **执行原理 / 关键分支**：`bell` 为空字典时返回 `{}`（→ 不生成钟）。
  字段与缺省：`name="誓言钟"`、`position=[640,330]`（转 `Vector2`）、`interval=9.5`、`first=4.0`、
  `windup=2.4`、`break_fraction=0.12`、`oaths=3`、`adds=["crawler","crawler"]`（`duplicate()`）。O(1)。
- **状态与副作用**：纯构造。
- **调用例子 / 最短调用链**：`mission_for()` → `_parse_bell(objective)` → 任务字典的 `"bell"`。
- **相关测试 / 调试办法**：`tests/field.gd:106`；数据侧 `data/story*.json`。

### `_parse_altar(objective: Dictionary) -> Dictionary`

- **签名**：`func _parse_altar(objective: Dictionary) -> Dictionary`
- **功能与适用状态**：余烬祭坛（v0.6.0）：风险换收益的场地抉择。**不在数据里声明就不生成**。
- **调用方 / 触发入口**：内部 —— 仅 `mission_for` 第 613 行。
- **执行原理 / 关键分支**：空字典或非 Dictionary → `{}`。否则 `duplicate(true)` 全量拷贝
  （与 `_parse_bell` 的「白名单」策略相反，祭坛允许透传扩展字段）；
  声明了 `position` 就转成 `Vector2`，未声明则**显式 `erase("position")`**，
  由主控制器按主灯/场地中心推一个不压目标的位置。O(1)。
- **状态与副作用**：纯构造。
- **调用例子 / 最短调用链**：`mission_for()` → `_parse_altar(objective)` → 任务字典的 `"altar"`。
- **相关测试 / 调试办法**：`tests/v060_shots.gd`（祭坛截图）；校验在 `_validate_altar`。

### `_merge_objective(objective: Dictionary, patch: Dictionary, changes: Array) -> void`

- **签名**：`func _merge_objective(objective: Dictionary, patch: Dictionary, changes: Array) -> void`
- **功能与适用状态**：把一份 `BATTLE_KEYS` 形式的战场修正**叠加**到 objective 上，
  并把人类可读描述追加进 `changes`。`mission_for` 里被调用两次（变体、待应用修正）。
- **调用方 / 触发入口**：内部 —— 仅 `mission_for` 第 581、584 行。
- **执行原理 / 关键分支**：逐键处理，**每类都有自己的合并语义与夹取边界**：
  `pool_add`（去重追加）、`pool_remove`（`erase`）、`enemy_hp` / `enemy_damage`（**乘法**叠加，
  `is_equal_approx(..., 1.0)` 时跳过并**不记变化**）、`extra_elite`（加法）、`ally`
  （`"none"` 表示清空）、`hazard`、`kills_delta`（`maxi(1, ...)` 下限 1）、
  `duration_delta`（`maxf(10.0, ...)` 下限 10 秒）、`beacon_hp_delta`（`maxf(30.0, ...)` 下限 30）、
  `spawn_interval`（乘法，`maxf(0.2, ...)`）、`warden`、`lamp_charge` / `snuff_time`（乘法）、
  `lamp_add`（循环追加，**没有备用位置时把第一盏灯按主灯镜像**：
  `spot = [beacon.x*2 - lamp.x, beacon.y*2 - lamp.y]`，保证灯仍落在战场上）、
  `bell_interval`（乘法，`maxf(3.0, ...)`）、`bell_break`（乘法后 `clampf(..., 0.02, 0.6)`）、
  `oath_add`（加法后 `clampi(..., 1, 6)`）、`note`（去重追加进 `changes`）。
  O(修正键数)。
- **状态与副作用**：原地修改 `objective` 与 `changes`；可能修改嵌套的 `beacon` / `warden` / `bell` 字典。
- **调用例子 / 最短调用链**：`main.gd:1144 choose_story_option()` → `main.gd:1146 story.choose(...)` → `merge_battle(pending_battle, ...)` →
  下一章 `mission_for` → `_merge_objective(objective, pending, changes)`。
- **相关测试 / 调试办法**：`tests/story.gd:124-130, 238`（精英/变体修正断言）。

### `enemy_label(kind: String) -> String`

- **签名**：`func enemy_label(kind: String) -> String`
- **功能与适用状态**：把敌人 kind 翻成中文名，未收录时回落为 kind 本身。
- **调用方 / 触发入口**：内部 —— 仅 `_merge_objective` 第 708、750 行。
- **执行原理 / 关键分支**：`enemy_names.get(kind, kind)`。`enemy_names` 为空（enemies.json 缺失）时
  等于恒等映射。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`_merge_objective` → `enemy_label("crawler")`。
- **相关测试 / 调试办法**：无专门测试。

### `ally_label(id: String) -> String`

- **签名**：`func ally_label(id: String) -> String`
- **功能与适用状态**：同行者 id 转中文名。
- **调用方 / 触发入口**：`scripts/main.gd:1047, 1051`；内部 `_merge_objective` 第 728 行。
- **执行原理 / 关键分支**：**硬编码字典** `{"mi": "织灯人弥", "lan": "守夜人岚", "yin": "弩手砚", "suo": "执灯者朔"}`
  —— 与 `ALLY_IDS` 常量同源，但不从数据读。未收录时回落 id。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`main.gd:1047 ally.setup(ally_id, story.ally_label(ally_id), ...)`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/field.gd`（`ally` 字段合法性）。

### `validate() -> Array[String]`

- **签名**：`func validate() -> Array[String]`
- **功能与适用状态**：**结构检查 + 穷举可达性**：每个章节都必须可达，每条路线三种结局（`complete`/`quiet`/`tragedy`）
  都能走到。启动自检与数据评审的主入口。
- **调用方 / 触发入口**：`tests/smoke.gd:27`（`game.story.order.size() == 21 and game.story.validate().is_empty()`）；
  `tests/field.gd:106, 122`；`tests/difficulty.gd:60`（对另一系统同名方法，非本函数）。
- **执行原理 / 关键分支**：按顺序做十组检查，每条问题 `append` 进局部 `issues`（**不去重**，与 `note_issue` 不同）：
  1. 把已有 `data_issues` 并入（去重）；
  2. 每条路线的 `start` 必须存在；
  3. 逐章：`route` 已声明、`objective.kind ∈ KINDS`、`pool` / `warden.kind` 敌人已知、
     `duel` 必须有已知 `target`、`ally ∈ ALLY_IDS`、次灯数 `<= MAX_LAMPS`（4）、
     `_validate_lamp` / `_validate_bell` / `_validate_altar`、`hazard ∈ {none, ashfall}`、
     `on_clear` 效果、台词（`_validate_lines`）、幕（`_validate_acts`）、地图主题（`_validate_map`）、
     `branch ∈ {alone, together}`、变体、选项 id 不重复 + 条件 + 效果、`next` 目标存在且**不跨路线**；
  4. `_acyclic()` 有环则报；
  5. `reachability()`：`truncated` / `depth_limited` 各自上报，逐章检查可达性，逐路线检查结局可达性与三种 kind 齐备；
  6. **把 `issues` 写回 `data_issues`** 并返回 —— 因此 `validate()` **会覆盖**之前累积的问题列表。
  复杂度 = 结构检查 O(章节 × 字段) + 可达性搜索代价。
- **状态与副作用**：**写 `data_issues`（整体替换）**；间接触发 `reachability`（无状态写入）与
  `_validate_map` 读 `res://data/maps.json`。不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd` 启动自检 → `story.validate()` → 非空则推送问题列表。
- **相关测试 / 调试办法**：`tests/smoke.gd:27`、`tests/field.gd:106-122`（含故意构造坏数据的负例）。

### `reachability() -> Dictionary`

- **签名**：`func reachability() -> Dictionary`
- **功能与适用状态**：**穷举所有选项组合后的可达章节与可达结局**；规模由 `MAX_PATHS` / `MAX_DEPTH` 限制。
  返回 `{chapters, endings, paths, truncated, depth_limited}`。
- **调用方 / 触发入口**：内部 —— `validate()` 第 864 行；`tests/story.gd:77`；`tests/achievements.gd:158, 173`。
- **执行原理 / 关键分支**：**每一条路线独立跑一次显式栈 DFS（不是递归）**：
  - 栈元素是符号状态 `{id, flags, relations, options, depth}`，起点 `_symbolic_state(start, {}, {}, [])`；
  - **路径上限**：`result.paths >= MAX_PATHS (20000)` 或 `stack.size() > MAX_PATHS` 时
    置 `truncated = true` 并**立即 return**（注释明确：触顶必须显式报告，
    否则内容增长后可能悄悄漏掉不可达的结局）；
  - **深度上限**：`state.depth > MAX_DEPTH (24)` 时置 `depth_limited = true` 并 `continue`
    （跳过该分支但不中断整体搜索）；
  - 每弹出一个状态 `paths += 1`，把 `state.id` 记进 `chapters`；
  - 对 `_clear_branches(id, state)` 产生的每个分支（`facts` 条件的真假两种结果都探索），
    用 `_symbolic_test` 过滤出可用选项；**没有选项**就直接 `_advance`，
    有选项则**每个选项各派生一个状态**（`_symbolic_state(..., option)`）再 `_advance`；
  - `_advance` 里没有下一章就调 `_symbolic_ending` 记结局。
  **顺序很重要**：先应用选项效果，再解析下一章 —— 否则「选项决定分支」的章节会被判成不可达。
  穷举规模最坏可达 `MAX_PATHS` 个状态；分支因子 = 每章选项数 × facts 分支数（`_clear_branches` 每个
  facts 效果最多把分支数翻倍，单个效果上限 `expanded.size() < 8`）。
- **状态与副作用**：**纯函数式** —— 不改任何成员变量，不改 `flags` / `relations`（全部走 `duplicate()`）。
  不 emit 信号，不写 `user://`。
- **调用例子 / 最短调用链**：`story.validate()` → `reachability()` → 逐章/逐结局可达性判定。
- **相关测试 / 调试办法**：`tests/story.gd:77`；`tests/achievements.gd:158, 173`（含用 `add_chapters` 灌大量章节触发截断的用例）。

### `_advance(state: Dictionary, result: Dictionary, stack: Array) -> void`

- **签名**：`func _advance(state: Dictionary, result: Dictionary, stack: Array) -> void`
- **功能与适用状态**：可达性搜索的内部推进：从当前符号状态走到下一章；没有下一章时结算结局。
- **调用方 / 触发入口**：内部 —— 仅 `reachability()` 第 919、924 行。
- **执行原理 / 关键分支**：按 `next` 规则**首次命中**（顺序短路）取 `next_id`；
  `next_id == ""` 或目标不存在 → `_symbolic_ending(state)`，非空则记进 `result.endings`；
  否则派生 `next_state`、`depth + 1`、压栈。O(规则数)。
- **状态与副作用**：原地修改 `result`（`endings`）与 `stack`；不碰成员变量。
- **调用例子 / 最短调用链**：`reachability()` → `_advance(branch, result, stack)`。
- **相关测试 / 调试办法**：`tests/story.gd:77` 间接覆盖。

### `_symbolic_state(id: String, state_flags: Dictionary, state_relations: Dictionary, state_options: Array, option: Variant = null) -> Dictionary`

- **签名**：`func _symbolic_state(id: String, state_flags: Dictionary, state_relations: Dictionary, state_options: Array, option: Variant = null) -> Dictionary`
- **功能与适用状态**：构造一个符号状态；传入 `option` 时**先应用该选项的效果再记录选项 id**。
- **调用方 / 触发入口**：内部 —— 仅 `reachability()` 第 897、922 行与 `_advance` 第 940 行。
- **执行原理 / 关键分支**：三个字典/数组全部 `duplicate()`（浅拷贝，够用因为值是 bool/int/String）。
  `option is Dictionary` 时逐条 `effects`：`effect.has("if")` 且 `_symbolic_test` 为假则跳过，
  否则 `_apply_symbolic`；最后 `state.options.append(str(option.id))`。`depth` 一律初始化为 0
  （由调用方设置）。O(选项效果数)。
- **状态与副作用**：纯构造，返回新字典。
- **调用例子 / 最短调用链**：`reachability()` → `_symbolic_state(id, branch.flags, branch.relations, branch.options, option)`。
- **相关测试 / 调试办法**：`tests/story.gd:77` 间接覆盖。

### `_apply_symbolic(effect: Dictionary, state: Dictionary) -> void`

- **签名**：`func _apply_symbolic(effect: Dictionary, state: Dictionary) -> void`
- **功能与适用状态**：符号效果应用：**只处理 `flag` 与 `relation` 两类** —— 静态分析不关心奖励与战场修正。
- **调用方 / 触发入口**：内部 —— `_symbolic_state`、`_clear_branches`。
- **执行原理 / 关键分支**：`flag` 经 `as_list` 后**无条件置 true**（不校验是否声明 —— 与运行时
  `apply_one` 的「未声明旗标只记录不写入」**口径不同**，静态分析里未知旗标也会被点亮）；
  `relation` 无条件累加且**没有 clamp 到 [-5, 5]**（与运行时的 `clampi` 也不同）。
  这是刻意的保守近似：宁可多探索也不漏结局。O(效果字段数)。
- **状态与副作用**：原地修改 `state.flags` / `state.relations`。
- **调用例子 / 最短调用链**：`_symbolic_state(...)` → `_apply_symbolic(effect, state)`。
- **相关测试 / 调试办法**：无直接测试（由 `tests/story.gd:77` 的可达性断言间接覆盖）。

### `_clear_branches(id: String, state: Dictionary) -> Array`

- **签名**：`func _clear_branches(id: String, state: Dictionary) -> Array`
- **功能与适用状态**：处理 `on_clear` 效果，并在遇到**带 `facts` 条件**的效果时**把状态一分为二**
  （应用 / 不应用各一份），因为 `facts` 在静态可达性里无法判定。
- **调用方 / 触发入口**：内部 —— 仅 `reachability()` 第 912 行。
- **执行原理 / 关键分支**：`branches` 初始为 `[state]`。对每条 `on_clear` 效果：
  - 若 `effect.has("if")` 且该 `if` 含 `facts` 键 → **每个现有分支派生两份**：
    一份深拷贝后 `_apply_symbolic`，一份原样深拷贝；**膨胀上限由 `expanded.size() < 8` 控制**
    （单条效果最多把分支数翻倍至 8 份，超过则不再追加「未应用」的那一份）。
  - 否则 → 对每个分支按 `_symbolic_test` 条件过滤后原地应用。
  O(效果数 × 分支数)，分支数被 8 截断。
- **状态与副作用**：可能原地修改传入的 `state`（非 facts 分支路径）；返回新数组。
  **注意**：返回的 `state` 元素可能就是传入的那个对象（`branches = [state]`），调用方改了它会串味。
- **调用例子 / 最短调用链**：`reachability()` → `for branch in _clear_branches(id, state): branch.id = id`。
- **相关测试 / 调试办法**：`tests/story.gd:77`；`tests/achievements.gd:158`。

### `_symbolic_test(condition: Dictionary, state: Dictionary) -> bool`

- **签名**：`func _symbolic_test(condition: Dictionary, state: Dictionary) -> bool`
- **功能与适用状态**：静态可达性专用的条件求值：**`facts` 条件一律按「可能成立」处理**。
- **调用方 / 触发入口**：内部 —— `reachability`、`_advance`、`_symbolic_state`、`_clear_branches`。
- **执行原理 / 关键分支**：空条件返回 true；否则 `duplicate(true)` 后 `erase("facts")`，
  把**剥掉 facts 的副本**交给 `matches(..., {})`（第五参数传空字典）。
  即：`facts` 子句**永不否决** —— 注释写明「宁可多探索也不漏结局」。
  返回语句 `return unknown_facts or true` 恒为 `true`，是 `unknown_facts` 计算后遗留的写法。
  O(条件字段数)。
- **状态与副作用**：纯查询（`duplicate` 保证不改传入条件）。
- **调用例子 / 最短调用链**：`_advance()` → `_symbolic_test(rule.get("if", {}), state)`。
- **相关测试 / 调试办法**：`tests/story.gd`（含 `facts` 的章节可达性）。

### `_symbolic_ending(state: Dictionary) -> String`

- **签名**：`func _symbolic_ending(state: Dictionary) -> String`
- **功能与适用状态**：静态判定当前状态会收敛到哪个结局 id。`resolve_ending` 的静态镜像。
- **调用方 / 触发入口**：内部 —— 仅 `_advance` 第 936 行。
- **执行原理 / 关键分支**：按 `route_of(state.id)` 取路线，收集条件通过者；
  空则回退到该路线 `kind == "quiet"`；仍空则返回 `""`（**注意与运行时 `resolve_ending` 的第三级回退
  「取该路线第一个结局」不同** —— 静态版没有这一级）。命中后按 `priority` 降序排序取首个 id。
  O(结局数 log 结局数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`_advance()` → 无下一章 → `_symbolic_ending(state)` → `result.endings[id] = true`。
- **相关测试 / 调试办法**：`tests/story.gd:77`、`tests/achievements.gd:158`。

### `_acyclic() -> bool`

- **签名**：`func _acyclic() -> bool`
- **功能与适用状态**：章节图无环检测（三色标记法入口）。
- **调用方 / 触发入口**：内部 —— 仅 `validate()` 第 862 行。
- **执行原理 / 关键分支**：对 `order` 里每个章节调 `_has_cycle(id, colors)`，
  `colors` 跨章节共享（因此是 O(V+E) 而不是每章重新遍历）。任一命中即有环。
- **状态与副作用**：纯查询（`colors` 是局部变量）。
- **调用例子 / 最短调用链**：`validate()` → `_acyclic()` → 有环则 push「章节图存在环，路线可能永远走不到结局」。
- **相关测试 / 调试办法**：`tests/field.gd:122`（坏数据负例）。

### `_has_cycle(id: String, colors: Dictionary) -> bool`

- **签名**：`func _has_cycle(id: String, colors: Dictionary) -> bool`
- **功能与适用状态**：DFS 三色环检测的递归实现：`0` 未访问、`1` 在栈上、`2` 已完成。
- **调用方 / 触发入口**：内部 —— `_acyclic` 与自身递归。
- **执行原理 / 关键分支**：`colors[id] == 1` → 命中环返回 true；`== 2` → 已确认无环返回 false；
  否则标 1，对每个 `next` 目标（**目标必须已注册**才递归）递归，最后标 2。
  **递归深度等于最长章节链**，受章节图规模约束；`_positions_for` 里另设了 `MAX_VISITED` 兜底。
  O(V+E)。
- **状态与副作用**：原地修改传入的 `colors`（跨调用共享的访问状态）。
- **调用例子 / 最短调用链**：`_acyclic()` → `_has_cycle(id, colors)`。
- **相关测试 / 调试办法**：`tests/field.gd:122`。

### `_enemy_known(kind: String) -> bool`

- **签名**：`func _enemy_known(kind: String) -> bool`
- **功能与适用状态**：判定敌人 kind 是否已知（用于数据校验）。
- **调用方 / 触发入口**：内部 —— `validate`、`_validate_acts`、`_validate_battle`、`_validate_altar`、`_validate_bell`。
- **执行原理 / 关键分支**：空串 → false；**`enemy_names` 为空时一律返回 true**（数据缺失时跳过校验的容错）；
  否则 `enemy_names.has(kind)`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`validate()` → `_enemy_known("crawler")`。
- **相关测试 / 调试办法**：`tests/field.gd:106` 间接覆盖。

### `_validate_lamp(lamp: Variant, chapter_id: String, issues: Array[String]) -> void`

- **签名**：`func _validate_lamp(lamp: Variant, chapter_id: String, issues: Array[String]) -> void`
- **功能与适用状态**：次灯数值边界校验：**位置必须在竞技场内，参数要在可玩范围内**。
- **调用方 / 触发入口**：内部 —— 仅 `validate()` 第 834 行（逐灯调用）。
- **执行原理 / 关键分支**：非 Dictionary → 记问题并 return。三条边界：
  `position` 少于 2 个分量或不在 `ARENA`（`Rect2(48, 126, 1184, 604)`，**与 main.gd 的竞技场常量保持一致，
  `tests/field.gd` 会断言两处相等**）；`radius ∈ [30.0, 220.0]`；`charge ∈ [0.5, 10.0]`。O(1)。
- **状态与副作用**：追加进 `issues`。
- **调用例子 / 最短调用链**：`validate()` → `_validate_lamp(lamp, id, issues)`。
- **相关测试 / 调试办法**：`tests/field.gd:106, 122`。

### `_validate_altar(altar: Variant, chapter_id: String, issues: Array[String], known: Callable) -> void`

- **签名**：`func _validate_altar(altar: Variant, chapter_id: String, issues: Array[String], known: Callable) -> void`
- **功能与适用状态**：余烬祭坛校验（v0.6.0）。规则：位置必须在竞技场内、半径/时长/风险倍率都在安全区间，
  且**必须声明至少一项奖励** —— 一个不给东西的祭坛只会让玩家白挨一轮打。
- **调用方 / 触发入口**：内部 —— 仅 `validate()` 第 838 行（`_enemy_known` 以 Callable 形式传入）。
- **执行原理 / 关键分支**：非 Dictionary → 记问题。`position` **可选**（未声明则跳过位置检查）。
  边界：`radius ∈ [40.0, 200.0]`、`charge ∈ [2.0, 20.0]`、`risk_damage ∈ [1.0, 3.0]`；
  `boon` 为空 → 「祭坛没有任何奖励」；`pool` 里每个 kind 经 `known.call(str(kind))` 校验。O(1 + 波次)。
- **状态与副作用**：追加进 `issues`。
- **调用例子 / 最短调用链**：`validate()` → `_validate_altar(objective.altar, id, issues, _enemy_known)`。
- **相关测试 / 调试办法**：`tests/v060_shots.gd`（截图）；校验随 `game.story.validate()` 在 `tests/smoke.gd:27` 覆盖。

### `_validate_bell(bell: Variant, chapter_id: String, issues: Array[String], known: Callable) -> void`

- **签名**：`func _validate_bell(bell: Variant, chapter_id: String, issues: Array[String], known: Callable) -> void`
- **功能与适用状态**：誓言钟数值边界校验。
- **调用方 / 触发入口**：内部 —— 仅 `validate()` 第 836 行。
- **执行原理 / 关键分支**：非 Dictionary → 记问题。位置缺省 `[640, 330]`，必须在 `ARENA` 内。
  边界：`interval ∈ [3.0, 30.0]`、`windup ∈ [0.8, 6.0]`、`break_fraction ∈ [0.02, 0.6]`、
  `oaths ∈ [1, 6]`；`adds` 里每个 kind 经 `known.call` 校验。O(1 + adds)。
- **状态与副作用**：追加进 `issues`。
- **调用例子 / 最短调用链**：`validate()` → `_validate_bell(objective.bell, id, issues, _enemy_known)`。
- **相关测试 / 调试办法**：`tests/field.gd:106`。

### `_validate_acts(source: Variant, chapter_id: String, issues: Array[String]) -> void`

- **签名**：`func _validate_acts(source: Variant, chapter_id: String, issues: Array[String]) -> void`
- **功能与适用状态**：幕数据校验（v0.4.1）：一章由若干幕组成，每幕要有名字、说明、合法目标类型与合理数值。
  **目标时长的「是否够长」由 `tests/pacing.gd` 用可复算模型判定，这里只管结构与合法性。**
- **调用方 / 触发入口**：内部 —— 仅 `validate()` 第 843 行。
- **执行原理 / 关键分支**：`source` 非 Array 或为空 → 记「没有幕数据」。逐幕检查：
  `name` / `brief` 非空、`kind ∈ KINDS`、`duration ∈ [0.0, 1800.0]`、`kills ∈ [0, 400]`、
  **非 duel 幕不能同时 `duration <= 0` 且 `kills <= 0`**（否则会立刻满足）、
  `spawn_interval ∈ (0.0, 4.0]`、`elite ∈ [0, 4]`、`pool_add`/`pool_remove` 敌人已知、
  幕级 `map` / `hazard`、`events` 必须有 `at` 与 `kind`、`effects`、
  幕间节拍 `after` / `after_if`（经 `_validate_after`）。
  **幕间节拍只读**：出现 `flag`/`clear_flag`/`relation`/`reward`/`battle`/`achievement` 任一键即报错
  （`key != "elite"` 的条件是死代码，因为 `elite` 不在这个列表里）。
  最后一条硬规则：**最后一幕必须是守卫幕** —— `kind != "duel"` 且 `warden_kind ∈ {"", "none"}` 时报
  「收尾战会退化成普通清场」。O(幕数 × 每幕字段)。
- **状态与副作用**：追加进 `issues`；调用 `_validate_map` 时会读 `res://data/maps.json`。
- **调用例子 / 最短调用链**：`validate()` → `_validate_acts(objective.get("acts", entry.get("acts", [])), id, issues)`。
- **相关测试 / 调试办法**：`tests/acts.gd`、`tests/pacing.gd`。

### `_validate_after(lines: Array, where: String, issues: Array[String]) -> void`

- **签名**：`func _validate_after(lines: Array, where: String, issues: Array[String]) -> void`
- **功能与适用状态**：幕间节拍校验：说话人必须登记、正文非空且不超预算。与章节台词同一套标准。
- **调用方 / 触发入口**：内部 —— 仅 `_validate_acts` 第 1157、1163 行。
- **执行原理 / 关键分支**：非 Dictionary 行 → 记问题；`who` 非空且不在 `meta.speakers` → 记问题；
  `text` 为空 → 记问题；`text.length() > MAX_LINE_CHARS (150)` → 记问题。O(行数)。
- **状态与副作用**：追加进 `issues`。
- **调用例子 / 最短调用链**：`_validate_acts()` → `_validate_after(as_list(act.get("after", [])), where, issues)`。
- **相关测试 / 调试办法**：`tests/pacing.gd`、`tests/dialogue_ui.gd`。

### `_validate_map(wanted: Variant, chapter_id: String, issues: Array[String]) -> void`

- **签名**：`func _validate_map(wanted: Variant, chapter_id: String, issues: Array[String]) -> void`
- **功能与适用状态**：地图主题必须能在 `data/maps.json` 里找到；**空串表示默认广场**（合法，直接 return）。
- **调用方 / 触发入口**：内部 —— `validate()` 第 844 行、`_validate_acts` 第 1143 行。
- **执行原理 / 关键分支**：**每次调用都重新读并解析一次 `res://data/maps.json`**（没有缓存）——
  在 `validate()` 里被逐章、逐幕调用，是本文件里少见的重复 IO。
  `maps.json` 解析失败或 `maps` 数组为空时**直接 return 不报错**（容错）。O(地图数)。
- **状态与副作用**：追加进 `issues`；读 `res://data/maps.json`。
- **调用例子 / 最短调用链**：`validate()` → `_validate_map(objective.get("map", ""), id, issues)`。
- **相关测试 / 调试办法**：`tests/smoke.gd:27`（整体 validate 为空）；`docs/theme-*-v0.6.png` 是目视验证。

### `_validate_lines(entry: Dictionary, chapter_id: String, issues: Array[String]) -> void`

- **签名**：`func _validate_lines(entry: Dictionary, chapter_id: String, issues: Array[String]) -> void`
- **功能与适用状态**：对话数据校验（v0.4.1）：说话人必须在 `speakers` 表里登记、单行不超过预算、
  每章至少有 `MIN_SPOKEN_LINES` 行是「有人在说」。这三条共同保证
  「说话人信息层不会拿到未登记的名字」与「章节不是靠大段旁白推进」。
- **调用方 / 触发入口**：内部 —— 仅 `validate()` 第 842 行。
- **执行原理 / 关键分支**：`_all_lines(entry)` 取全部行。总数 `< MIN_LINES (3)` → 记问题。
  逐行：`who` 非空则 `spoken += 1` 并检查登记；`text.length() > MAX_LINE_CHARS (150)` → 记问题。
  `spoken < MIN_SPOKEN_LINES (2)` → 记问题。O(行数)。
  数据侧的速率依据写在源码注释里：46 字/秒下 150 字≈3.3 秒、40 字≈0.9 秒，都在可读区间内。
- **状态与副作用**：追加进 `issues`。
- **调用例子 / 最短调用链**：`validate()` → `_validate_lines(entry, id, issues)`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd:538-562`；`tests/pacing.gd`。

### `_validate_effects(effects: Array, where: String, issues: Array[String], variants: bool = false) -> void`

- **签名**：`func _validate_effects(effects: Array, where: String, issues: Array[String], variants: bool = false) -> void`
- **功能与适用状态**：效果数组校验。`variants = true` 时走「宽容模式」：只校验 battle / reward，
  **不校验旗标与关系声明**（变体允许引用尚未声明的旗标）。
- **调用方 / 触发入口**：内部 —— `validate()` 第 841、847、854 行；`_validate_acts` 第 1154 行。
- **执行原理 / 关键分支**：非 Dictionary → 记问题。有 `if` 先 `_validate_condition`。
  `variants == true` 时：有 `battle` / `reward` 就校验后 `continue`（**跳过 flag/relation 检查**）。
  否则：`flag` 必须在 `meta.flags`、`relation` 必须在 `meta.relations`，
  再校验 `battle` / `reward`。O(效果数)。
- **状态与副作用**：追加进 `issues`。
- **调用例子 / 最短调用链**：`validate()` → `_validate_effects(entry.get("on_clear", []), "章节 %s 的 on_clear" % id, issues)`。
- **相关测试 / 调试办法**：`tests/field.gd:122`（坏数据负例）。

### `_validate_battle(battle: Dictionary, where: String, issues: Array[String]) -> void`

- **签名**：`func _validate_battle(battle: Dictionary, where: String, issues: Array[String]) -> void`
- **功能与适用状态**：战场修正字典校验。
- **调用方 / 触发入口**：内部 —— `_validate_effects` 第 1232、1244 行。
- **执行原理 / 关键分支**：key 必须 ∈ `BATTLE_KEYS`；`pool_add` 里敌人必须已知；
  `ally` 非 `"none"` 时必须 ∈ `ALLY_IDS`；`hazard` 必须 ∈ `{none, ashfall}`。O(键数)。
- **状态与副作用**：追加进 `issues`。
- **调用例子 / 最短调用链**：`_validate_effects(...)` → `_validate_battle(entry.battle, where, issues)`。
- **相关测试 / 调试办法**：`tests/field.gd:106`。

### `_validate_reward(reward: Dictionary, where: String, issues: Array[String]) -> void`

- **签名**：`func _validate_reward(reward: Dictionary, where: String, issues: Array[String]) -> void`
- **功能与适用状态**：奖励字典校验：key 必须 ∈ `REWARD_KEYS`（`hp/max_hp/damage/gold/speed/armor`）。
- **调用方 / 触发入口**：内部 —— `_validate_effects` 第 1233、1245 行。
- **执行原理 / 关键分支**：O(键数) 单层循环。
- **状态与副作用**：追加进 `issues`。
- **调用例子 / 最短调用链**：`_validate_effects(...)` → `_validate_reward(entry.reward, where, issues)`。
- **相关测试 / 调试办法**：`tests/field.gd:106`。

### `_validate_condition(condition: Dictionary, where: String, issues: Array[String]) -> void`

- **签名**：`func _validate_condition(condition: Dictionary, where: String, issues: Array[String]) -> void`
- **功能与适用状态**：条件字典校验：只能引用已声明的旗标与关系。
- **调用方 / 触发入口**：内部 —— `validate()` 第 853、861 行；`_validate_effects` 第 1229 行；`_validate_acts` 第 1162 行。
- **执行原理 / 关键分支**：`flags` / `flags_any` / `not_flags` 三类逐个查 `meta.flags`；
  `relations` 查 `meta.relations`。**不校验 `options` 与 `facts`** —— 前者是选项 id（无法静态验证先后），
  后者是运行时事实。O(条件字段数)。
- **状态与副作用**：追加进 `issues`。
- **调用例子 / 最短调用链**：`validate()` → `_validate_condition(rule.get("if", {}), "章节 %s 的跳转" % id, issues)`。
- **相关测试 / 调试办法**：`tests/field.gd:122`；`tests/story.gd:99-104`（求值侧）。

---

# 二、`scripts/systems/debug_director.gd`（46）

`extends RefCounted`。**F12 调试侧边栏背后的逻辑（仅测试用途，不参与正常玩法）。**

**硬约束**（源码文件头写明，避免以后被绕过）：
- 任何跳转都进入「调试会话」，使用独立的沙盒存档与沙盒成就（`user://debug-sandbox-*.cfg`），
  真实档案（`story.cfg` / `achievements.cfg`）在会话期间不被写入；会话结束时换回真实系统。
- 跳转前统一清理战斗、转场、对话与面板，再按正常流程重建。
- 条件章节与结局优先「按路径回放」（在章节图上做符号搜索得到真实可达路径），
  回放后仍缺前置时才注入旗标，并把注入内容显式写进会话记录与界面标记。
- 重置真实进度必须显式二次确认，并先把现有档案复制到 `user://debug-backup/`。

常量：`SANDBOX_ARCHIVE = "user://debug-sandbox-story.cfg"`、
`SANDBOX_ACHIEVEMENTS = "user://debug-sandbox-achievements.cfg"`、`BACKUP_DIR = "user://debug-backup"`、
`MAX_STATES = 4000`（路径搜索状态上限）、`MAX_LOG = 40`（会话日志上限）。

**入口**：F12（Mac 上 Fn+F12）或 F10 → `scripts/main.gd` 的 `debug_menu` 动作 →
`main.gd:1455 open_debug_overlay()` → `scripts/ui/debug_sidebar.gd`；侧边栏所有动作经 `invoke()` 转给本文件。

---

### `_init(controller: Node) -> void`

- **签名**：`func _init(controller: Node) -> void`
- **功能与适用状态**：构造并抓住世界控制器与「真实系统」三件套。
- **调用方 / 触发入口**：`scripts/main.gd:276`（`debug = DebugDirector.new(self)`）。
- **执行原理 / 关键分支**：`world = controller`，并从 controller 上取 `archive` / `achievements` / `story`
  存入 `real_*` 三个成员。O(1)。
- **状态与副作用**：写 `world`、`real_archive`、`real_achievements`、`real_story`。
- **调用例子 / 最短调用链**：`main.gd:276 debug = DebugDirector.new(self)`。
- **相关测试 / 调试办法**：`tests/debug.gd:45-52`（测试会把 `real_*` 换成临时文件）。

### `note(text: String) -> void`

- **签名**：`func note(text: String) -> void`
- **功能与适用状态**：往调试会话记一行结果，同时更新 `last_result`。所有 `jump_*` / `reset_*` 都返回它。
- **调用方 / 触发入口**：内部全部跳转/重置函数；`scripts/main.gd:277`（启动时记一行「侧边栏就绪」）；
  `scripts/ui/debug_sidebar.gd:172, 375`。
- **执行原理 / 关键分支**：空串直接 return（不写日志）。`session_log.append` 后
  `while session_log.size() > MAX_LOG: remove_at(0)` —— 超 40 条丢最旧。O(丢弃数)。
- **状态与副作用**：写 `session_log`、`last_result`。不发信号，不写 `user://`。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:172 world.debug.note("打开调试侧边栏（战斗与剧情已冻结）")`。
- **相关测试 / 调试办法**：`tests/debug.gd`（断言 `last_result` 内容）。

### `enter_session() -> void`

- **签名**：`func enter_session() -> void`
- **功能与适用状态**：进入调试会话：换成沙盒存档/成就，并清空上一场战斗。**重复调用是幂等的**。
- **调用方 / 触发入口**：内部 —— `jump_chapter`、`jump_ending`、`jump_legacy`、`run_combat_action`。
  无外部直接调用者（`tests/debug.gd` 经侧边栏间接触发）。
- **执行原理 / 关键分支**：`if session_active: return`（幂等守卫）。
  重新从 `world` 抓取 `real_*`（**每次进入都刷新，防止外部换过系统**），
  新建 `Archive.new(SANDBOX_ARCHIVE)` 与 `Achievements.new(world.data.achievements, SANDBOX_ACHIEVEMENTS)`，
  用 `is_connected` 去重后把沙盒成就的 `unlocked` 信号连到 `world.on_achievement_unlocked`，
  然后替换 `world.archive` / `world.achievements` / `world.story`（新 Story 挂沙盒 archive），
  再 `load_routes()`。最后 `injected_flags.clear()`。O(F)。
- **状态与副作用**：写 `real_archive` / `real_achievements` / `real_story` / `sandbox_archive` /
  `sandbox_achievements` / `session_active` / `injected_flags`；
  **改 `world.archive` / `world.achievements` / `world.story`**；连接信号 `unlocked`；
  经 `note()` 写 `session_log`。真实档案文件在本会话期间**不被写入**。
- **调用例子 / 最短调用链**：`tests/debug.gd:136 sidebar.jump_chapter(...)` → `invoke()` → `world.debug.jump_chapter()` → `enter_session()`。
- **相关测试 / 调试办法**：`tests/debug.gd`（沙盒隔离断言）、`tests/sandbox_guard.gd`。

### `exit_session() -> void`

- **签名**：`func exit_session() -> void`
- **功能与适用状态**：退出调试会话：换回真实系统（**真实系统的内存状态从未被改动过**）。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:385`；`tests/debug.gd:244, 276`。
- **执行原理 / 关键分支**：`if not session_active: return`（幂等）。三个 `real_*` 直接赋回 `world`。
  **不重新 `load_routes()`** —— 真实的 story 对象一直在内存里，章节数据未变。O(1)。
- **状态与副作用**：写 `session_active`；改 `world.archive` / `world.achievements` / `world.story`；
  经 `note()` 写 `session_log`。不写 `user://`。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:385 world.debug.exit_session()`。
- **相关测试 / 调试办法**：`tests/debug.gd:244, 276`。

### `sandbox_paths() -> Array[String]`

- **签名**：`func sandbox_paths() -> Array[String]`
- **功能与适用状态**：返回两个沙盒文件路径，供 `reset_sandbox` 删除。
- **调用方 / 触发入口**：内部 —— 仅 `reset_sandbox` 第 492 行。
- **执行原理 / 关键分支**：返回字面量数组 `[SANDBOX_ARCHIVE, SANDBOX_ACHIEVEMENTS]`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`reset_sandbox()` → `for path in sandbox_paths()`。
- **相关测试 / 调试办法**：`tests/debug.gd`（重置沙盒不碰真实进度）。

### `jump_chapter(chapter_id: String) -> String`

- **签名**：`func jump_chapter(chapter_id: String) -> String`
- **功能与适用状态**：跳到某个章节：**先按路径回放得到合法状态，再走正常章节流程**。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd`（章节行的回调）；`tests/debug.gd:136, 154, 183, 193`。
- **执行原理 / 关键分支**：
  1. 新建 `_graph()` 校验章节存在，不存在则 `note("跳转失败：没有章节 ...")` 并返回；
  2. `enter_session()` + `_prepare_jump()`；
  3. `find_path(chapter_id)`：
     **找到**（`found == true`）→ `_replay()` 得到真实路径状态，`payload = "路径回放（N 步）"`；
     **没找到** → `_fresh_route()` 从路线起点重建，`payload = "注入前置（未找到路径）"`；
  4. `world.story.begin(chapter_id)` → `_inject_missing_prerequisites(chapter_id)`
     （回放后仍不满足的选项前置旗标会被注入）；
  5. `world.selected_character = _character_index(route)`；
  6. **清空 `world.chapter_missions` / `world.chapter_rewarded`** —— 防止跳转后复用旧任务的战场修正；
  7. `world.begin_chapter(chapter_id)`。
  最后 `note("跳转章节：<title> · <payload><注入后缀>")`。复杂度 = `find_path` 的搜索代价。
- **状态与副作用**：改 `world.story`、`world.selected_character`、`world.chapter_missions`、
  `world.chapter_rewarded`；经 `_inject_missing_prerequisites` 可能写 `world.story.flags` 与
  `injected_flags`；经 `note` 写 `session_log` / `last_result`；
  `world.begin_chapter` 会进一步写 `world.chapter_mission`、`state`、`archive.remember(...)` 等
  （写的是**沙盒** archive，落 `user://debug-sandbox-story.cfg`）。
- **调用例子 / 最短调用链**：F12 → 侧边栏「章节」分类 → 点某章 → `debug_sidebar.invoke()` →
  `jump_chapter(id)` → `find_path()` → `_replay()` → `world.begin_chapter(id)`。
- **相关测试 / 调试办法**：`tests/debug.gd:136-193`（含条件章节回放、注入前置的断言）。

### `jump_ending(ending_id: String) -> String`

- **签名**：`func jump_ending(ending_id: String) -> String`
- **功能与适用状态**：跳到某个结局：回放到该结局的真实条件后走正常结局页。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:352-353`；`tests/debug.gd:165`（遍历全部结局逐个跳）。
- **执行原理 / 关键分支**：
  1. 从 `world.data.story.endings` 查 `route`；找不到 → `note("跳转失败：没有结局 ...")` 返回；
  2. `enter_session()` + `_prepare_jump()`；
  3. `find_ending_path(route, ending_id)`；**找不到直接失败返回**（注释：数据校验应已阻止这种情况）；
  4. `_replay()` → `selected_character` → `world.story.resolve_ending()`；
  5. **收敛校验**：解析出的结局 id 与目标不符时，遍历 `_ending_flags(ending_id)` 逐个
     `world.story.apply([{"flag": flag_id}])` 注入并记入 `injected_flags`，再重新 `resolve_ending()`；
  6. 标记 `kind`：有注入则 `"注入结局条件"`，否则 `"路径回放（N 步）"`；
  7. `world.show_ending(resolved)`。
- **状态与副作用**：同 `jump_chapter` 的 `world` 侧改动，另外 `world.show_ending` 会写沙盒 archive
  （`record_ending` / `record` / `record_echoes` → `user://debug-sandbox-story.cfg`）并置 `world.state = "ending"`。
  经 `note` 写 `session_log`。
- **调用例子 / 最短调用链**：F12 → 侧边栏「结局」→ 点某结局 → `jump_ending(id)` →
  `find_ending_path()` → `_replay()` → `resolve_ending()` → `world.show_ending()`。
- **相关测试 / 调试办法**：`tests/debug.gd:158-170`（全部结局都能跳到且收敛）。

### `jump_legacy(mode_id: String, difficulty: String, stage_index: int, cycle: int = 0) -> String`

- **签名**：`func jump_legacy(mode_id: String, difficulty: String, stage_index: int, cycle: int = 0) -> String`
- **功能与适用状态**：跳到旧模式（三幕 / 猎场 / 无尽）：清理后直接换模式重建。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:301, 302, 304`；
  经 `debug_sidebar.invoke()`。`tests/debug.gd` 未直接覆盖。
- **执行原理 / 关键分支**：`enter_session()` + `_prepare_jump()`；
  `world.selected_mode = world.data.mode_index(mode_id)`；
  `difficulty` 不在 `["story","normal","nightmare"]` 时回落 `"normal"`；
  `world.start_run(difficulty)`；`world.director.cycle = maxi(0, cycle)`；
  `world.begin_stage(clampi(stage_index, 0, world.data.stages.size() - 1))` —— **舞台下标被夹取**。
- **状态与副作用**：改 `world.selected_mode` / `world.selected_difficulty` / `world.director.cycle`；
  `start_run` / `begin_stage` 会重置大量局内状态并重写 `world.state`。经 `note` 写日志。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:302 jump_legacy(id, world.selected_difficulty, world.data.stages.size() - 1)`。
- **相关测试 / 调试办法**：`tests/debug.gd`（旧模式跳转在侧边栏链路中被覆盖）；`tests/runtime.gd`。

### `run_combat_action(action_id: String) -> String`

- **签名**：`func run_combat_action(action_id: String) -> String`
- **功能与适用状态**：跳到某个关键战斗状态的查看/演练（**不改模式，只改场面**）。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:362`（按钮来自 `combat_actions()` 清单）。
- **执行原理 / 关键分支**：`enter_session()`；**菜单状态下先起一局**
  （`selected_mode = mode_index("chronicle")`、`selected_character = 0`、`start_run("story")`），
  因为战斗类动作需要「正在进行的战斗」；再 `world.force_play_state()` 把任何面板/剧情状态归位到 `playing`。
  若动作是 `clear_chapter` / `fail_chapter` 且 `director.phase != "active"`（上一轮结算已把任务标成 done/failed），
  **重新 `set_mission` 同一任务**，保证调试动作可重复。
  然后按 `match action_id` 分派 **18 个动作**：
  `heal_full`（回满）、`low_health`（18%）、`level5`（等级/damage/max_hp 提升并回满）、
  `level_up_panel`（`world.level_up()`）、`relic_offer`（`world.show_relics()`）、
  `shop`（灰币 ≥50 后 `world.show_shop()`）、`elite`（`spawn_elite`）、
  `boss`（**纪事模式且本章无守卫时直接放一只通用 Boss 供查看，不接管章节结算**，
  否则 `spawn_boss`）、`wave`（6 只，`i % 3 != 2` 时 crawler 否则 runner）、
  `hazard`（`handle_event({"kind":"hazard","count":3})`）、`blackout`（6 秒）、
  `supplies`（回复药/护盾符/爆燃瓶各 3）、`ally_down`（同行者受 999999 伤害）、
  `kill_all`（`clear_combat_enemies`）、`clear_chapter`（`_force_clear_chapter`）、
  `fail_chapter`（`_force_fail_chapter`）、`time_skip`（`elapsed += 20.0`）、
  `cooldowns`（`dash_cd = 0` / `skill_cd = 0`）。
  `_` 分支（未知 id）→ `note("未知调试动作：...")` 并**提前返回**（不写成功日志）。
- **状态与副作用**：直接改 `world.player.*`、`world.inventory.*`、`world.director.*`，并触发
  `world` 的多个方法（可能改 `world.state`、生成敌人、写沙盒档案）。经 `note` 写 `session_log`。
- **调用例子 / 最短调用链**：F12 → 侧边栏「战斗与状态」→ 点「满生命」→
  `debug_sidebar.invoke()` → `run_combat_action("heal_full")` → `world.player.hp = world.player.max_hp`。
- **相关测试 / 调试办法**：`tests/debug.gd`（侧边栏分类与动作可执行）。

### `set_difficulty(difficulty: String) -> String`

- **签名**：`func set_difficulty(difficulty: String) -> String`
- **功能与适用状态**：局内即时切难度，**用于查看预警与视野差异**。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:358-359`；`tests/debug.gd:178, 180`。
- **执行原理 / 关键分支**：只在 `difficulty in ["story", "normal", "nightmare"]` 时生效（**否则静默不改，也不记日志**）。
  同步三处：`world.selected_difficulty`、`world.director.difficulty`、`world.audio.set_difficulty(difficulty)`
  （后者会重载音效库）。**不调用 `enter_session()`** —— 切难度不算跳转。
- **状态与副作用**：改 `world.selected_difficulty` / `world.director.difficulty`；
  `audio.set_difficulty` 会清空并重载 `sounds`。经 `note` 写日志。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:358 set_difficulty("nightmare")` → `world.debug.set_difficulty(...)`。
- **相关测试 / 调试办法**：`tests/debug.gd:176-182`。

### `find_path(target: String) -> Dictionary`

- **签名**：`func find_path(target: String) -> Dictionary`
- **功能与适用状态**：章节图上做符号搜索，返回 `{found, path:[{chapter, option}], flags, explored}`。
- **调用方 / 触发入口**：内部 —— `jump_chapter` 第 90 行；`tests/debug.gd:135, 152`。
- **执行原理 / 关键分支**：`_graph()` 取路线，空路线返回 `{found: false, path: [], explored: 0}`；
  否则委托 `_search(graph, route, target, "")`（无目标结局）。复杂度见 `_search`。
- **状态与副作用**：无副作用（`_graph()` 新建临时图对象）。
- **调用例子 / 最短调用链**：`tests/debug.gd:135 check(game.debug.find_path("lan_4_together").found, ...)`。
- **相关测试 / 调试办法**：`tests/debug.gd:135, 152`。

### `find_ending_path(route: String, ending_id: String) -> Dictionary`

- **签名**：`func find_ending_path(route: String, ending_id: String) -> Dictionary`
- **功能与适用状态**：结局路径：搜索到「结算出该结局」的终止状态。
- **调用方 / 触发入口**：内部 —— `jump_ending` 第 119 行；`tests/debug.gd:161`。
- **执行原理 / 关键分支**：委托 `_search(graph, route, "", ending_id)` —— **章节目标传空串**
  （只以结局为终止条件）。O(同 `_search`)。
- **状态与副作用**：无。
- **调用例子 / 最短调用链**：`tests/debug.gd:161 game.debug.find_ending_path(str(ending.route), str(ending.id))`。
- **相关测试 / 调试办法**：`tests/debug.gd:158-170`（**每个结局**都必须找得到路径）。

### `_search(graph: Story, route: String, target_chapter: String, target_ending: String) -> Dictionary`

- **签名**：`func _search(graph: Story, route: String, target_chapter: String, target_ending: String) -> Dictionary`
- **功能与适用状态**：**BFS（`pop_front`）**在章节图上搜索到目标章节或目标结局的路径。
- **调用方 / 触发入口**：内部 —— `find_path`、`find_ending_path`。
- **执行原理 / 关键分支**：起点 `graph.current_of_route(route)`，空则失败。
  队列元素 `{chapter, flags, relations, options, path}`。
  **状态上限 `MAX_STATES = 4000`**：`while not queue.is_empty() and explored < MAX_STATES`，
  触顶时返回 `{found: false, path: [], explored: 4000}`（调用方会转而走「注入前置」分支）。
  每个弹出状态先 `_open_chapter`（应用不依赖 facts 的 `on_clear` 效果）；
  命中 `target_chapter` 即返回（**路径已记录**）；
  无可选项 → `_resolve_next`，无下一章时判定 `_symbolic_ending(route, state) == target_ending`，
  命中则返回；有选项 → **每个选项派生一条新路径**（`path` 深拷贝后追加 `{chapter, option}`），
  应用选项效果后同样 `_resolve_next` 并判定结局，再 `_push_state` 去重入队。
  **去重键** `_state_key` = `章节 | 排序后的活跃旗标 | 已选选项`。
  复杂度：O(状态数 × 每状态选项数)，状态数被 4000 截断；每条路径的 `path.duplicate()` + `duplicate(true)`
  让内存代价随路径长度线性增长。
- **状态与副作用**：纯搜索 —— `seen` / `queue` / `explored` 都是局部；不改 `world` 与自身成员。
- **调用例子 / 最短调用链**：`find_path("lan_4_together")` → `_search(graph, "lan", "lan_4_together", "")`。
- **相关测试 / 调试办法**：`tests/debug.gd:135-170`。

### `_push_state(queue: Array, seen: Dictionary, chapter_id: String, state: Dictionary, path: Array) -> void`

- **签名**：`func _push_state(queue: Array, seen: Dictionary, chapter_id: String, state: Dictionary, path: Array) -> void`
- **功能与适用状态**：去重后把新状态压进 BFS 队列。
- **调用方 / 触发入口**：内部 —— `_search` 第 246、257 行。
- **执行原理 / 关键分支**：`_state_key(chapter_id, state.flags, state.options)` 命中 `seen` 则**丢弃**；
  否则登记并 `queue.append`，其中 `flags` / `relations` / `options` 各 `duplicate()`，
  `path` 用 `duplicate(true)` 深拷贝。O(键长)。
- **状态与副作用**：写 `seen`、`queue`（均为调用方局部）。
- **调用例子 / 最短调用链**：`_search()` → `_push_state(queue, seen, next_id, applied, path)`。
- **相关测试 / 调试办法**：`tests/debug.gd` 间接覆盖。

### `_state_key(chapter_id: String, flags: Dictionary, options: Array) -> String`

- **签名**：`func _state_key(chapter_id: String, flags: Dictionary, options: Array) -> String`
- **功能与适用状态**：生成 BFS 去重键：`"<章节>|<逗号分隔的活跃旗标>|<逗号分隔的已选选项>"`。
- **调用方 / 触发入口**：内部 —— 仅 `_push_state`。
- **执行原理 / 关键分支**：`_active_flags(flags)` 后 **`sort()`** —— 旗标顺序不影响键，
  因此「同一组旗标的不同到达顺序」会被正确判定为同一状态。
  已选选项**不排序**（顺序有意义：选项是逐步累积的）。O(旗标数 log 旗标数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`_push_state()` → `_state_key(chapter_id, state.flags, state.options)`。
- **相关测试 / 调试办法**：`tests/debug.gd` 间接覆盖。

### `_active_flags(flags: Dictionary) -> Array`

- **签名**：`func _active_flags(flags: Dictionary) -> Array`
- **功能与适用状态**：从旗标字典里挑出值为 true 的 key。
- **调用方 / 触发入口**：内部 —— `_state_key`、`_search`（构造返回值 `flags` 字段）。
- **执行原理 / 关键分支**：O(F) 单次遍历，`bool(flags[key])` 为真才 append。顺序 = 字典插入序（未排序）。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`_state_key()` → `_active_flags(flags)`。
- **相关测试 / 调试办法**：无专门测试。

### `_open_chapter(entry: Dictionary, state: Dictionary) -> void`

- **签名**：`func _open_chapter(entry: Dictionary, state: Dictionary) -> void`
- **功能与适用状态**：进入章节时的静态效果：`on_clear` 中**不依赖 facts** 的旗标与关系（与可达性分析同口径）。
- **调用方 / 触发入口**：内部 —— 仅 `_search` 第 236 行。
- **执行原理 / 关键分支**：非 Dictionary 效果跳过；有 `if` 且 `_condition_ok` 为假则跳过；
  **`if` 里含 `facts` 键的效果一律跳过**（静态搜索无法判定同伴存活）。
  O(on_clear 条数)。
- **状态与副作用**：原地修改 `state.flags` / `state.relations`（经 `_apply_symbolic`）。
- **调用例子 / 最短调用链**：`_search()` → `_open_chapter(entry, state)`。
- **相关测试 / 调试办法**：`tests/debug.gd` 间接覆盖。

### `_available_options(entry: Dictionary, state: Dictionary) -> Array`

- **签名**：`func _available_options(entry: Dictionary, state: Dictionary) -> Array`
- **功能与适用状态**：当前状态下可用的选项列表（`StoryGraph.options_for` 的调试版）。
- **调用方 / 触发入口**：内部 —— 仅 `_search` 第 239 行。
- **执行原理 / 关键分支**：遍历 `choice.options`，`_condition_ok(option.if, state)` 过滤。O(选项数)。
- **状态与副作用**：纯查询，返回新数组（元素是引用）。
- **调用例子 / 最短调用链**：`_search()` → `var options := _available_options(entry, state)`。
- **相关测试 / 调试办法**：`tests/debug.gd` 间接覆盖。

### `_apply_option(state: Dictionary, option: Dictionary) -> Dictionary`

- **签名**：`func _apply_option(state: Dictionary, option: Dictionary) -> Dictionary`
- **功能与适用状态**：派生一个应用了某选项的新状态（**不改原状态**）。
- **调用方 / 触发入口**：内部 —— 仅 `_search` 第 251 行。
- **执行原理 / 关键分支**：先 `duplicate` 三件套；逐条 `effects`：有 `if` 且 `_condition_ok` 为假则跳过，
  否则 `_apply_symbolic`；最后 `result.options.append(option.id)`。O(效果数)。
- **状态与副作用**：纯构造，返回新字典（原 `state` 不被修改）。
- **调用例子 / 最短调用链**：`_search()` → `var applied := _apply_option(state, option)`。
- **相关测试 / 调试办法**：`tests/debug.gd` 间接覆盖。

### `_apply_symbolic(effect: Dictionary, state: Dictionary) -> void`

- **签名**：`func _apply_symbolic(effect: Dictionary, state: Dictionary) -> void`
- **功能与适用状态**：符号效果应用：**处理 `flag`、`clear_flag`、`relation` 三类**
  （比 `StoryGraph._apply_symbolic` 多一个 `clear_flag`）。
- **调用方 / 触发入口**：内部 —— `_open_chapter` 第 291 行、`_apply_option` 第 307 行。
- **执行原理 / 关键分支**：`flag` 经 `Story.as_list` 后置 true；`clear_flag` 同法置 false；
  `relation` 累加（**不 clamp**）。O(效果字段数)。
- **状态与副作用**：原地修改 `state.flags` / `state.relations`。
- **调用例子 / 最短调用链**：`_apply_option()` → `_apply_symbolic(effect, result)`。
- **相关测试 / 调试办法**：`tests/debug.gd:135-170` 间接覆盖。

### `_condition_ok(condition: Dictionary, state: Dictionary) -> bool`

- **签名**：`func _condition_ok(condition: Dictionary, state: Dictionary) -> bool`
- **功能与适用状态**：**`facts` 条件在静态搜索里按「可能成立」处理**，与 `StoryGraph.validate()` 的口径一致。
- **调用方 / 触发入口**：内部 —— `_open_chapter`、`_available_options`、`_apply_option`、`_resolve_next`、`_symbolic_ending`。
- **执行原理 / 关键分支**：空条件 true；`duplicate(true)` 后 `erase("facts")`，
  再交给 `Story.matches(local, state.flags, state.relations, state.options, {})`。O(条件字段数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`_search()` → `_condition_ok(option.get("if", {}), state)`。
- **相关测试 / 调试办法**：`tests/debug.gd` 间接覆盖。

### `_resolve_next(entry: Dictionary, state: Dictionary) -> String`

- **签名**：`func _resolve_next(entry: Dictionary, state: Dictionary) -> String`
- **功能与适用状态**：按符号状态解析下一章 id，无则返回 `""`。
- **调用方 / 触发入口**：内部 —— 仅 `_search` 第 241、252 行。
- **执行原理 / 关键分支**：`next` 规则**首次命中即返回**。**注意：不像 `StoryGraph.resolve_next` 那样
  校验目标章节是否存在** —— 返回的 id 可能指向不存在的章节（随后 `_search` 会因
  `graph.chapters.get(id, {})` 返回 `{}` 而走结局分支）。O(规则数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`_search()` → `var next_id := _resolve_next(entry, state)`。
- **相关测试 / 调试办法**：`tests/debug.gd` 间接覆盖。

### `_symbolic_ending(route: String, state: Dictionary) -> String`

- **签名**：`func _symbolic_ending(route: String, state: Dictionary) -> String`
- **功能与适用状态**：静态判定该状态收敛到哪个结局 id（`jump_ending` 的**本文件独立实现**，
  与 `StoryGraph._symbolic_ending` 同构但不是同一个函数）。
- **调用方 / 触发入口**：内部 —— 仅 `_search` 第 243、254 行。
- **执行原理 / 关键分支**：数据源是 `world.data.story.endings`（**原始 JSON，不是走 StoryGraph**）。
  条件过滤 → 空则回退 `kind == "quiet"` → 仍空返回 `""`；命中按 `priority` 降序取首个 id。
  O(结局数 log 结局数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`_search()` → `_symbolic_ending(route, applied) == target_ending`。
- **相关测试 / 调试办法**：`tests/debug.gd:158-170`。

### `_replay(graph: Story, route: String, path: Array) -> Story`

- **签名**：`func _replay(graph: Story, route: String, path: Array) -> Story`
- **功能与适用状态**：把搜索出来的路径**真的走一遍**，得到一个合法的 StoryGraph 实例。
- **调用方 / 触发入口**：内部 —— `jump_chapter` 第 93 行、`jump_ending` 第 123 行。
- **执行原理 / 关键分支**：新建 Story（挂 `world.archive`，即**沙盒**）→ `load_routes()` →
  `start_route(route, world.archive)`；然后对路径每一步依次
  `begin(chapter_id)` → `finish_chapter(chapter_id, {"ally_alive": true})` →
  `choose(chapter_id, step.option, {"ally_alive": true})`。
  **`ally_alive` 一律按 true 回放** —— 因此回放得到的 `facts` 是「同伴存活」分支。
  O(路径长度 × 章节数据规模)。
- **状态与副作用**：**不改 `world`**，只返回新对象；但会经 `finish_chapter` / `choose` 写新对象的
  `pending_battle` / `flags` / `log_lines` 等。`world.archive` 未被写入（StoryGraph 不写盘）。
- **调用例子 / 最短调用链**：`jump_chapter()` → `world.story = _replay(graph, route, found.path)`。
- **相关测试 / 调试办法**：`tests/debug.gd:136-155`（回放后状态与条件选项一致性）。

### `_fresh_route(graph: Story, route: String) -> Story`

- **签名**：`func _fresh_route(graph: Story, route: String) -> Story`
- **功能与适用状态**：`find_path` 失败时的退路：从路线起点建一个干净 Story，之后再注入前置旗标。
- **调用方 / 触发入口**：内部 —— 仅 `jump_chapter` 第 96 行。
- **执行原理 / 关键分支**：新建 Story（挂沙盒 archive）→ `load_routes()` → `start_route(route, world.archive)`。
  与 `_replay` 的区别是**不重放任何步骤**。O(章节数)。
- **状态与副作用**：不改 `world`。
- **调用例子 / 最短调用链**：`jump_chapter()` → `world.story = _fresh_route(graph, route)`。
- **相关测试 / 调试办法**：`tests/debug.gd`（「注入前置」分支）。

### `_inject_missing_prerequisites(chapter_id: String) -> void`

- **签名**：`func _inject_missing_prerequisites(chapter_id: String) -> void`
- **功能与适用状态**：回放后仍不满足的章节条件选项：注入前置旗标并登记，
  **避免「跳到了却看不到分支」**。
- **调用方 / 触发入口**：内部 —— 仅 `jump_chapter` 第 99 行。
- **执行原理 / 关键分支**：
  1. 遍历该章 `choice.options`，`graph.test(option.if)` 已满足则跳过；
  2. 未满足的选项：收集其 `if.flags` 里当前为 false 的 id，以及 `if.flags_any` 里的**全部 id**
     （`flags_any` 只要命中一个就行，这里**不做择优，全收**）；
  3. `_probe_echo_variants` 补充变体里引用的 `echo_` 前缀旗标；
  4. 逐个注入：**只在该旗标确实已声明**（`graph.flags.has(id)`）时才 `graph.apply([{"flag": id}])`
     并记入 `injected_flags`。
  O(选项数 × 条件字段数)。
- **状态与副作用**：写 `world.story.flags`（经 `apply`，可能同时写 `pending_achievements` / `log_lines`）
  与 `injected_flags`；`_injected_suffix()` 会把注入内容显示在侧边栏结果里。
- **调用例子 / 最短调用链**：`jump_chapter("lan_5_gate_of_ash")` → `_inject_missing_prerequisites(...)` →
  `_injected_suffix()` → `note("跳转章节：... · 注入前置：...")`。
- **相关测试 / 调试办法**：`tests/debug.gd:183-200`（注入前置并显式标注）。

### `_probe_echo_variants(entry: Dictionary, missing: Array[String]) -> void`

- **签名**：`func _probe_echo_variants(entry: Dictionary, missing: Array[String]) -> void`
- **功能与适用状态**：变体里引用到的回响旗标也一并提示（**不默认注入，除非确实缺条件** ——
  它只是把 id 加进 `missing` 候选，真正的注入由 `_inject_missing_prerequisites` 第 4 步的
  `graph.flags.has(id)` 与 `graph.apply` 决定）。
- **调用方 / 触发入口**：内部 —— 仅 `_inject_missing_prerequisites` 第 381 行。
- **执行原理 / 关键分支**：遍历 `entry.variants[].if.flags`，**只收 `echo_` 前缀**且当前为 false 的 id。
  注意与第 2 步不同：这里**不做去重**，同一个 id 可能被重复追加。O(变体数)。
- **状态与副作用**：原地修改传入的 `missing` 数组。
- **调用例子 / 最短调用链**：`_inject_missing_prerequisites()` → `_probe_echo_variants(entry, missing)`。
- **相关测试 / 调试办法**：`tests/debug.gd` 间接覆盖。

### `_injected_suffix() -> String`

- **签名**：`func _injected_suffix() -> String`
- **功能与适用状态**：把注入过的旗标拼成一行后缀，附在 `last_result` 后面。
- **调用方 / 触发入口**：内部 —— `jump_chapter` 第 104 行、`jump_ending` 第 135 行。
- **执行原理 / 关键分支**：`injected_flags` 为空返回空串；否则 `" · 注入前置：" + "、".join(...)`。O(注入数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`note("跳转章节：%s · %s%s" % [title, payload, _injected_suffix()])`。
- **相关测试 / 调试办法**：`tests/debug.gd`（断言注入被显式标注）。

### `_ending_flags(ending_id: String) -> Array[String]`

- **签名**：`func _ending_flags(ending_id: String) -> Array[String]`
- **功能与适用状态**：取某结局条件里需要点亮的旗标 id，供 `jump_ending` 收敛失败时注入。
- **调用方 / 触发入口**：内部 —— 仅 `jump_ending` 第 128 行。
- **执行原理 / 关键分支**：按 id 找到结局后，收 `condition.flags` 全部 + `condition.flags_any` 的
  **第一个**（`break`，与 `_inject_missing_prerequisites` 全收的策略不同）——
  `flags_any` 命中一个就够。O(结局数)。
- **状态与副作用**：纯查询，返回新数组。
- **调用例子 / 最短调用链**：`jump_ending()` → `for flag_id in _ending_flags(ending_id): world.story.apply([{"flag": flag_id}])`。
- **相关测试 / 调试办法**：`tests/debug.gd:158-170`。

### `_character_index(route: String) -> int`

- **签名**：`func _character_index(route: String) -> int`
- **功能与适用状态**：把路线 id 映射成角色下标（路线名与角色 id 同名）。
- **调用方 / 触发入口**：内部 —— `jump_chapter` 第 100 行、`jump_ending` 第 124 行。
- **执行原理 / 关键分支**：O(C) 线性查找 `world.data.characters[i].id == route`；**找不到返回 0**
  （回落第一个角色，不报错）。O(角色数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`jump_chapter()` → `world.selected_character = _character_index(route)`。
- **相关测试 / 调试办法**：`tests/debug.gd` 间接覆盖。

### `_graph() -> Story`

- **签名**：`func _graph() -> Story`
- **功能与适用状态**：造一个**临时**的 StoryGraph 用于搜索/校验。
- **调用方 / 触发入口**：内部 —— `jump_chapter`、`jump_ending`、`find_path`、`find_ending_path`。
- **执行原理 / 关键分支**：`Story.new(world.data.story, null)` —— **archive 传 null**，
  因此这个临时图不读取也不写入任何档案（纯静态分析对象）→ `load_routes()`。O(章节数)。
- **状态与副作用**：不改 `world`；返回新对象（调用方负责丢弃）。
- **调用例子 / 最短调用链**：`find_path()` → `var graph: Story = _graph()`。
- **相关测试 / 调试办法**：`tests/debug.gd`（沙盒不被搜索污染）间接覆盖。

### `_prepare_jump() -> void`

- **签名**：`func _prepare_jump() -> void`
- **功能与适用状态**：跳转前的统一清理：退出调试遮罩、终止转场/对话/面板、清空战斗与音频转场。
- **调用方 / 触发入口**：内部 —— `jump_chapter`、`jump_ending`、`jump_legacy`、`run_combat_action`。
- **执行原理 / 关键分支**：固定四步：`world.leave_debug_overlay()` → `world.ui.cancel_transient()` →
  `world.clear_combat()` → `world.audio.play_music("ambient")`。**顺序有意义**：
  先收面板再清战斗，最后把音乐拉回环境轨。O(场上对象数)。
- **状态与副作用**：改 `world.debug_overlay`、终止 UI 转场、清空敌人/弹幕容器、切背景音乐。
- **调用例子 / 最短调用链**：`jump_chapter()` → `_prepare_jump()` → `world.begin_chapter(id)`。
- **相关测试 / 调试办法**：`tests/debug.gd`（跳转后场面干净）。

### `_release_transient() -> void`

- **签名**：`func _release_transient() -> void`
- **功能与适用状态**：**死代码** —— 只调 `world.ui.cancel_transient()`，与 `_prepare_jump()` 的第一步重复。
- **调用方 / 触发入口**：**无任何调用者**（`rg "_release_transient" scripts/ tests/` 只命中定义行）。
- **执行原理 / 关键分支**：单行转发。O(1)。
- **状态与副作用**：若有调用会终止 UI 转场；实际不执行。
- **调用例子 / 最短调用链**：（无）。
- **相关测试 / 调试办法**：无专门测试。

### `_force_clear_chapter() -> void`

- **签名**：`func _force_clear_chapter() -> void`
- **功能与适用状态**：`run_combat_action("clear_chapter")` 的实现：**一键看到结算**。
- **调用方 / 触发入口**：内部 —— 仅 `run_combat_action` 第 195 行。
- **执行原理 / 关键分支**：
  1. 按任务 `kind` 直接满足目标：`purge` → `director.kills = 目标`；`duel` → `mark_target_down()`；
     其余（survive/defend）→ `elapsed = 目标时长` 且 `kills = 目标击杀`；
  2. `director.tick(0.01)` 推一次判定；
  3. **逐幕推完（最多 32 轮）** —— v0.5 起一章有 6 幕，只看当前幕推一次会停在第一幕。
     循环体：遇到 `intermission`/`lost`/`won`/`ending`/`menu` 直接 return；
     `rest` → `world.choose_rest(-1)`；`upgrade` → `world.choose_upgrade(0)`；
     非 `playing` 也 return；`duel` 幕 → `mark_target_down()`；
     否则把 `act_elapsed` 设 99999、`kills` 设 999、`spawn_timer` 设 99 后 `chronicle_tick()`；
  4. 内层再推 6 次（每轮检查 `state == "playing"` 且 `warden` 有效），对守卫调 `world.on_enemy_died`
     并 `chronicle_tick()`。
  O(32 × 幕数)。
- **状态与副作用**：直接改 `world.director.*`，并经 `main` 的回调推进 `world.state`、
  选择休整/升级、击杀守卫 —— 会连锁触发奖励、成就、对话与档案写入（沙盒）。
- **调用例子 / 最短调用链**：`run_combat_action("clear_chapter")` → `_force_clear_chapter()` → 多次 `chronicle_tick()`。
- **相关测试 / 调试办法**：`tests/debug.gd`（`clear_chapter` 动作可重复执行）。

### `_force_fail_chapter() -> void`

- **签名**：`func _force_fail_chapter() -> void`
- **功能与适用状态**：`run_combat_action("fail_chapter")` 的实现：强制本章失败。
- **调用方 / 触发入口**：内部 —— 仅 `run_combat_action` 第 196 行。
- **执行原理 / 关键分支**：**优先打灯芯** —— 若 `world.beacon` 有效且 `hp > 0`，
  给它 999999 伤害后 `return`（守灯章的失败路径）；否则纪事模式走 `world.on_mission_failed(...)`，
  非纪事模式直接 `world.player.take_damage(999999.0)`。O(1)。
- **状态与副作用**：改 `world.beacon.hp` 或 `world.player.hp`，并触发 `main` 的失败流程
  （可能改 `world.state`）。
- **调用例子 / 最短调用链**：`run_combat_action("fail_chapter")` → `_force_fail_chapter()`。
- **相关测试 / 调试办法**：`tests/debug.gd`（失败面板与重燃本章）。

### `reset_run() -> String`

- **签名**：`func reset_run() -> String`
- **功能与适用状态**：重置本局状态：重新开始当前模式（**沙盒内**）。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:343, 364-365`；`tests/debug.gd:251`。
- **执行原理 / 关键分支**：`world.leave_debug_overlay()` → `world.ui.cancel_transient()`；
  取 `world.director.difficulty` 作为模式 → `world.selected_difficulty = mode` → `world.start_run(mode)`。
  **不调用 `enter_session()`** —— 若不在会话中，重置会作用在真实系统上（这是侧边栏「重置本局」按钮的语义：
  只重开当前模式，不碰档案文件）。O(1)。
- **状态与副作用**：`start_run` 会重置大量 `world` 状态；经 `note` 写日志。**不删除任何 `user://` 文件**。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:343` 按钮 → `reset_run()` → `world.debug.reset_run()` → `world.start_run(mode)`。
- **相关测试 / 调试办法**：`tests/debug.gd:249-253`。

### `reset_sandbox() -> String`

- **签名**：`func reset_sandbox() -> String`
- **功能与适用状态**：删除两个沙盒文件并重建沙盒系统；**真实进度不受影响**。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:341, 367-368`；`tests/debug.gd:256`。
- **执行原理 / 关键分支**：对 `sandbox_paths()` 里每个存在文件 `DirAccess.remove_absolute(...)` 并计数；
  重建 `sandbox_archive` / `sandbox_achievements`；**仅在 `session_active` 时**把新对象挂回 `world`。
  `removed` 计数写进日志。O(1)。
- **状态与副作用**：**删除 `user://debug-sandbox-story.cfg` 与 `user://debug-sandbox-achievements.cfg`**；
  改 `sandbox_archive` / `sandbox_achievements`，会话中还会改 `world.archive` / `world.achievements`。
  **不连接 `unlocked` 信号**（若会话中重建，信号连接会丢失 —— 与 `enter_session` 的差别）。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:341` → `reset_sandbox()` → 删文件 → 重建沙盒。
- **相关测试 / 调试办法**：`tests/debug.gd:254-260`。

### `backup_real_progress() -> Dictionary`

- **签名**：`func backup_real_progress() -> Dictionary`
- **功能与适用状态**：真实进度清空前的可恢复备份；返回备份信息（路径 + 时间戳）。
- **调用方 / 触发入口**：内部 —— 仅 `clear_real_progress` 第 554 行。
- **执行原理 / 关键分支**：时间戳 `Time.get_datetime_string_from_system()` 把 `:` 换成 `-`、空格换成 `_`
  （**避免文件名在 Windows/macOS 上非法**）；`make_dir_recursive_absolute` 建 `user://debug-backup`；
  对 story / achievements 两个档案：文件存在才 `DirAccess.copy_absolute`，
  `error == OK` 才计入 `saved`。返回 `{stamp, files}`。O(1)。
- **状态与副作用**：**写 `user://debug-backup/<stamp>-story.cfg` 与 `<stamp>-achievements.cfg`**。
- **调用例子 / 最短调用链**：`clear_real_progress()` → `backup_real_progress()` → 返回 `{stamp, files}`。
- **相关测试 / 调试办法**：`tests/debug.gd:39, 265, 292`（备份基线与列出备份）。

### `list_backups() -> Array[String]`

- **签名**：`func list_backups() -> Array[String]`
- **功能与适用状态**：列出 `user://debug-backup` 下的全部 `.cfg` 备份，**按文件名排序**。
- **调用方 / 触发入口**：内部 —— `real_progress_summary`；`scripts/ui/debug_sidebar.gd:339, 375`；
  `tests/debug.gd:39, 265, 292`。
- **执行原理 / 关键分支**：`DirAccess.open(BACKUP_DIR)` 为 null（目录不存在）返回空数组；
  `list_dir_begin` / `get_next` 经典遍历，`not dir.current_is_dir() and name.ends_with(".cfg")` 过滤，
  路径拼成 `BACKUP_DIR + "/" + name`；最后 `result.sort()`（**按时间戳排序即按时间排序**）。
  O(文件数 log 文件数)。
- **状态与副作用**：纯查询（只读目录）。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:339` → `list_backups()` → 显示前几项。
- **相关测试 / 调试办法**：`tests/debug.gd:39, 292`。

### `_test_guard(path: String) -> bool`

- **签名**：`func _test_guard(path: String) -> bool`
- **功能与适用状态**：**测试进程的额外保护**：用 `--script` 跑自动化时，禁止重置默认真实路径。
  存在的理由：调试测试如果忘了把真实系统指向临时文件，就会清掉开发者的真实进度；
  真实玩家直接运行游戏时不会带 `--script`，因此这条保护不影响正常功能。
- **调用方 / 触发入口**：内部 —— 仅 `clear_real_progress` 第 552 行。
- **执行原理 / 关键分支**：扫描 `OS.get_cmdline_args()`，有 `--script` 前缀参数则 `under_script = true`；
  不是脚本模式 → 一律放行（返回 true）；是脚本模式且 `path` 恰好等于 `user://story.cfg`
  或 `user://achievements.cfg` → `note("已阻止：...")` 并返回 false。O(参数数)。
  **只拦默认路径**：测试若把路径换成 `user://test-*.cfg`，guard 放行 —— 这正是 `tests/debug.gd` 的做法。
- **状态与副作用**：拦截时经 `note` 写 `session_log` / `last_result`。
- **调用例子 / 最短调用链**：`clear_real_progress()` → `_test_guard("user://story.cfg")` → false → 提前返回。
- **相关测试 / 调试办法**：`tests/sandbox_guard.gd`、`tests/isolate_guard.gd`。

### `clear_real_progress() -> String`

- **签名**：`func clear_real_progress() -> String`
- **功能与适用状态**：**危险操作**：备份后清空真实进度；**只能由界面在二次确认后调用**
  （`scripts/ui/debug_sidebar.gd:401`，危险按钮）。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:401`（经 `invoke()`，前置 `pending_danger` 二次确认）。
- **执行原理 / 关键分支**：
  1. 对两个真实路径逐个 `_test_guard` —— **任一被拦即整体放弃**并返回；
  2. `backup_real_progress()` 先备份；
  3. 删除存在的档案并计数 `cleared`；
  4. 用**同一个 `save_path`** 重建 `real_archive` / `real_achievements`
     （原有内存对象被丢弃，避免残留旧进度）；
  5. **仅在非会话中**才把新对象挂回 `world` 并重建 `world.story` + `load_routes()`
     —— 会话中真实系统不参与 `world`。
  最后 `note(...)` 汇报清空数与备份文件列表。O(1)。
- **状态与副作用**：**删除 `user://story.cfg` 与 `user://achievements.cfg`**（受 `_test_guard` 保护）；
  写 `user://debug-backup/*.cfg`（备份）；改 `real_archive` / `real_achievements`；
  非会话时改 `world.archive` / `world.achievements` / `world.story`。
- **调用例子 / 最短调用链**：F12 → 侧边栏「存档与重置」→ 危险按钮 → 二次确认 →
  `clear_real_progress()` → 备份 → 删除 → 重建。
- **相关测试 / 调试办法**：`tests/debug.gd`（危险确认与临时路径保护）、`tests/sandbox_guard.gd`。

### `restore_latest_backup() -> String`

- **签名**：`func restore_latest_backup() -> String`
- **功能与适用状态**：从最近一次备份恢复真实进度。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:371`。
- **执行原理 / 关键分支**：`list_backups()`（**已按名排序**）；空则 `note("没有可恢复的备份")` 返回。
  对每个备份文件：文件名里含 `"story"` → 目标是 story 档案；含 `"achievements"` → 成就档案；
  都不含则跳过。`copy_absolute` 成功才计入 `restored`。
  **注意是「按文件名包含子串」判定，不是解析时间戳** —— 且**会把所有备份都覆盖一遍**，
  排序后最后写入的那一份生效（即最新的那份）。
  最后重建 `real_archive` / `real_achievements`；非会话时挂回 `world`（**不重建 `world.story`**，
  与 `clear_real_progress` 不同）。O(备份数)。
- **状态与副作用**：**覆盖写 `user://story.cfg` 与 `user://achievements.cfg`**；改 `real_*` 与（非会话时）`world.archive` / `world.achievements`。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:371` → `restore_latest_backup()` → `copy_absolute` 覆盖回真实路径。
- **相关测试 / 调试办法**：无专门测试（`tests/debug.gd:265-292` 覆盖了 `list_backups` 与备份链路）。

### `real_progress_summary() -> Dictionary`

- **签名**：`func real_progress_summary() -> Dictionary`
- **功能与适用状态**：真实档案的汇总视图，供侧边栏显示。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:326, 336, 393, 423`。
- **执行原理 / 关键分支**：返回 `{memories, endings, echoes, victories, best_cycle, achievements, story_path, achievements_path, backups}`；
  `achievements` 是 `"<已解锁>/<总数>"` 字符串；`backups` 来自 `list_backups().size()`（**会遍历备份目录**）。O(备份数)。
- **状态与副作用**：纯查询（读 `real_archive` / `real_achievements` / 备份目录）。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:423 status_label.text += "｜真实进度：%s" % str(world.debug.real_progress_summary().achievements)`。
- **相关测试 / 调试办法**：`tests/debug.gd`（侧边栏状态行）。

### `sandbox_progress_summary() -> Dictionary`

- **签名**：`func sandbox_progress_summary() -> Dictionary`
- **功能与适用状态**：沙盒档案的汇总视图。**未进入会话时返回全零占位**
  （`"0/<总数>"`，路径写死为沙盒常量）。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:327, 337`；`tests/debug.gd:238`。
- **执行原理 / 关键分支**：`sandbox_archive == null` → 返回占位字典（`backups: 0`）；
  否则同 `real_progress_summary` 的字段结构。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`tests/debug.gd:238 check(game.debug.sandbox_progress_summary().achievements != "0/%d" % ..., ...)`。
- **相关测试 / 调试办法**：`tests/debug.gd:238`。

### `static func combat_actions() -> Array`

- **签名**：`static func combat_actions() -> Array`（**static**）
- **功能与适用状态**：调试动作清单：**界面按这个数据生成按钮，新增动作只需要改这里**。
- **调用方 / 触发入口**：`scripts/ui/debug_sidebar.gd:320`（`for entry in DebugDirectorStatic.combat_actions()`）；
  内部 `combat_action_label`。
- **执行原理 / 关键分支**：返回 18 个 `{id, name, detail}` 字面量字典（`heal_full` … `cooldowns`）。
  **未知 id 由 `run_combat_action` 的 `match _` 分支处理，本清单不是白名单** —— `run_combat_action`
  可以接受清单外的 id。O(1)。
- **状态与副作用**：纯函数（static），无状态。
- **调用例子 / 最短调用链**：`debug_sidebar.gd:320` → 生成「战斗与状态」分类的按钮。
- **相关测试 / 调试办法**：`tests/debug.gd`（侧边栏按钮与 `run_combat_action` 的一致性）。

### `static func combat_action_label(action_id: String) -> String`

- **签名**：`static func combat_action_label(action_id: String) -> String`（**static**）
- **功能与适用状态**：把动作 id 翻成中文名；**未收录时回落为 id 本身**。
- **调用方 / 触发入口**：内部 —— 仅 `run_combat_action` 第 153 行（生成 `note` 文案）。
- **执行原理 / 关键分支**：遍历 `combat_actions()`，`str(entry.id) == action_id` 命中即返回 `entry.name`；
  遍历完返回 `action_id`。O(动作数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`run_combat_action("shop")` → `var label := combat_action_label("shop")` → `note("调试动作：行商（+50 灰币）")`。
- **相关测试 / 调试办法**：无专门测试。

---

# 三、`scripts/systems/achievement_system.gd`（24）

`extends RefCounted`。事件驱动的本地成就系统（v2）。`signal unlocked(definition: Dictionary)`。

**设计约束**：数据驱动（分类与成就全部来自 `data/achievements.json`，代码不认识任何具体 id）；
解锁只增不减；幂等（同一事件重复上报不重复计数，集合类用「不同值」计数）；剧透保护
（`hidden` 且未解锁时只显示提示语与分类）；兼容 v1 存档（只有 `progress` 段的旧档按 id 原样读入，
认不出的键在写回时保留）。

常量：`SAVE_VERSION = 2`、`MAX_SET_VALUES = 64`（集合类上限）、`MAX_META_PASSES = 4`（meta 成就迭代轮数上限）。
默认 `save_path = "user://achievements.cfg"`。

---

### `_init(source: Variant = [], path: String = "user://achievements.cfg") -> void`

- **签名**：`func _init(source: Variant = [], path: String = "user://achievements.cfg") -> void`
- **功能与适用状态**：构造：装定义 → 读档 → 结算 meta 成就。
- **调用方 / 触发入口**：`Achievements.new(...)` —— `scripts/main.gd:191`（`Achievements.new(data.achievements)`，默认路径）；
  `scripts/systems/debug_director.gd:55, 497, 561, 589`（沙盒 / 真实路径）；
  `tests/debug.gd:49`；`tests/achievements.gd` 多处。
- **执行原理 / 关键分支**：三步**顺序固定**：`_load_definitions(source)` → `_load_save()` → `evaluate_meta()`。
  最后一步让「读档后已经满足的 meta 成就」立刻解锁（否则要等下一次事件上报）。O(定义数)。
- **状态与副作用**：写 `save_path`、`definitions`、`definition_by_id`、`categories`、`progress`、`sets`、
  `unlocked_ids`、`unlocked_at`、`legacy`。`evaluate_meta` 可能触发 `write()` → **写 `user://achievements.cfg`**
  （沙盒路径由调用方决定）。
- **调用例子 / 最短调用链**：`main.gd:191 achievements = Achievements.new(data.achievements)`。
- **相关测试 / 调试办法**：`tests/achievements.gd`（全套）、`tests/expansion.gd:27-29`、`tests/v040.gd:391`。

### `_load_definitions(source: Variant) -> void`

- **签名**：`func _load_definitions(source: Variant) -> void`
- **功能与适用状态**：解析成就定义。**兼容两种数据形态**：v2 字典 `{categories, achievements}` 与 v1 纯数组。
- **调用方 / 触发入口**：内部 —— 仅 `_init` 第 29 行。
- **执行原理 / 关键分支**：`source is Dictionary` → 取 `categories` / `achievements`；
  `source is Array`（**v1 数据也能工作**）→ 归入单一分类
  `[{"id": "general", "name": "通用", "desc": "早期版本留下的成就。"}]`。
  逐条定义：非 Dictionary 或缺 `id` 跳过；**id 重复 `push_warning` 并忽略**；
  `duplicate(true)` 后补默认值：`category = "general"`、
  `kind = "counter" if has("event") else "meta"`（**有 event 就是计数类，否则是总成就**）、
  `target = maxi(1, ...)`。O(定义数)。
- **状态与副作用**：写 `categories`、`definitions`、`definition_by_id`；可能 `push_warning`。
- **调用例子 / 最短调用链**：`Achievements.new(data.achievements)` → `_init` → `_load_definitions(source)`。
- **相关测试 / 调试办法**：`tests/achievements.gd`（含 v1 旧档迁移断言）。

### `_load_save() -> void`

- **签名**：`func _load_save() -> void`
- **功能与适用状态**：读存档。**先把所有定义的进度清零建表，再按档覆盖** —— 因此新增成就从零开始。
- **调用方 / 触发入口**：内部 —— 仅 `_init` 第 30 行。
- **调用方补充**：`ConfigFile.load(save_path) != OK`（文件不存在）时**直接 return**，表已初始化完毕。
- **执行原理 / 关键分支**：
  1. 逐定义初始化 `progress = 0` / `sets = {}` / `unlocked_ids = false` / `unlocked_at = ""`；
  2. 读档失败直接返回；
  3. 逐定义读回：`progress` 被 `clampi(saved, 0, target_of(definition))`（**夹到目标值**）；
     `distinct` 逐值入集合，**超过 `MAX_SET_VALUES`（64）则 `break`**；
     集合类额外 `progress = maxi(progress, sets.size())`（**以集合大小为准，只增不减**）；
     `unlocked_ids = 存档标记 or progress >= target`（**双条件**，所以分数够也算解锁）；
  4. **保留认不出的旧键**：遍历四个 section 的 key，不在 `definition_by_id` 的存进 `legacy["section/key"]`，
     写回时不丢数据。O(定义数 + 存档键数)。
- **状态与副作用**：写 `progress`、`sets`、`unlocked_ids`、`unlocked_at`、`legacy`。只读 `save_path`。
- **调用例子 / 最短调用链**：`Achievements.new(data.achievements, "user://achievements.cfg")` → `_load_save()`。
- **相关测试 / 调试办法**：`tests/achievements.gd:77-97`（旧档迁移、只增不减）。

### `target_of(definition: Dictionary) -> int`

- **签名**：`func target_of(definition: Dictionary) -> int`
- **功能与适用状态**：取某定义的目标值，**至少为 1**（防止除零与「目标 0 立刻解锁」）。
- **调用方 / 触发入口**：内部 —— `_load_save`、`record`、`grant`、`_mark_unlocked`、`progress_text`、`progress_ratio`。
  生产与测试代码中无外部调用者。
- **执行原理 / 关键分支**：`maxi(1, int(definition.get("target", 1)))`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`record()` → `if count(id) >= target_of(definition): _mark_unlocked(id)`。
- **相关测试 / 调试办法**：无专门测试（被 `tests/achievements.gd` 的进度断言间接覆盖）。

### `count(id: String) -> int`

- **签名**：`func count(id: String) -> int`
- **功能与适用状态**：取某成就的当前计数（未定义时返回 0）。
- **调用方 / 触发入口**：`tests/expansion.gd:27, 29`；`tests/v040.gd:391`；`tests/achievements.gd:78-83, 97`；
  `scripts/ui/achievement_page.gd`（经 `progress_text` / `progress_ratio` 间接）；内部多处。
- **执行原理 / 关键分支**：`int(progress.get(id, 0))`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`tests/achievements.gd:78 check(system.count("hundred_kills") == 42, "旧档进度按 id 迁移")`。
- **相关测试 / 调试办法**：`tests/achievements.gd:78`、`tests/expansion.gd:27`。

### `is_unlocked(id: String) -> bool`

- **签名**：`func is_unlocked(id: String) -> bool`
- **功能与适用状态**：判定某成就是否已解锁。
- **调用方 / 触发入口**：`scripts/ui/achievement_page.gd:158`；`tests/achievements.gd:77-97, 126-133`；
  内部 `record`、`grant`、`_mark_unlocked`、`_meta_ready`、`evaluate_meta`、`totals`、
  `is_spoiler_locked`、`progress_text`、`progress_ratio`、`write`。
- **执行原理 / 关键分支**：`bool(unlocked_ids.get(id, false))`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`achievement_page.gd:158 var unlocked: bool = system.is_unlocked(id)`。
- **相关测试 / 调试办法**：`tests/achievements.gd:77-97`。

### `distinct_values(id: String) -> int`

- **签名**：`func distinct_values(id: String) -> int`
- **功能与适用状态**：取集合类成就的「不同值」计数。
- **调用方 / 触发入口**：**无任何调用者**（`rg "\.distinct_values\(" scripts/ tests/` 为空）。
  界面走 `progress_text` / `progress_ratio`，内部走 `sets[id].size()`。属预留 API。
- **执行原理 / 关键分支**：`sets.get(id, {}).size()`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：（无）。
- **相关测试 / 调试办法**：无专门测试。

### `unlocked_date(id: String) -> String`

- **签名**：`func unlocked_date(id: String) -> String`
- **功能与适用状态**：取解锁日期字符串（`YYYY-MM-DD`），未解锁时为空串。
- **调用方 / 触发入口**：`tests/achievements.gd:307, 374`；内部 `progress_text`、`write`。
- **执行原理 / 关键分支**：`str(unlocked_at.get(id, ""))`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`tests/achievements.gd:307 check(game.achievements.unlocked_date("first_blood") != "", "解锁时间被记录")`。
- **相关测试 / 调试办法**：`tests/achievements.gd:307, 374`（后者断言精确到 `"2026-09-28"`，用 `timestamp_override`）。

### `definition(id: String) -> Dictionary`

- **签名**：`func definition(id: String) -> Dictionary`
- **功能与适用状态**：取成就定义字典，未定义时返回 `{}`。
- **调用方 / 触发入口**：`scripts/main.gd:1389`（`report_unlocks` 取名字）；
  内部 `is_spoiler_locked`、`display_name`、`display_description`、`progress_text`、`progress_ratio`、
  `grant`、`_mark_unlocked`、`record`（emit 参数）。
- **执行原理 / 关键分支**：`definition_by_id.get(id, {})`。O(1)。**返回值是内部字典引用**。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`main.gd:1389 var entry: Dictionary = achievements.definition(str(id))` → `ui.toast("成就解锁：" + ...)`。
- **相关测试 / 调试办法**：`tests/achievements.gd` 多处。

### `is_spoiler_locked(id: String) -> bool`

- **签名**：`func is_spoiler_locked(id: String) -> bool`
- **功能与适用状态**：**隐藏且未解锁**：界面只能显示提示语，不能显示名称与说明。
- **调用方 / 触发入口**：`scripts/ui/achievement_page.gd:159`；`tests/achievements.gd:126, 133, 321`；
  内部 `display_name`、`display_description`。
- **执行原理 / 关键分支**：`definition(id).get("hidden", false) and not is_unlocked(id)` —— **两个条件缺一不可**。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`achievement_page.gd:159 var spoiler: bool = system.is_spoiler_locked(id)` → 决定 `meta` 行是否加「· 剧透已隐藏」。
- **相关测试 / 调试办法**：`tests/achievements.gd:126-133`（未解锁隐藏、解锁后显示真实名称）。

### `display_name(id: String) -> String`

- **签名**：`func display_name(id: String) -> String`
- **功能与适用状态**：界面显示的成就名；剧透锁定时返回 `"？？？"`。
- **调用方 / 触发入口**：`scripts/ui/achievement_page.gd:187`；`tests/achievements.gd:127, 133`。
- **执行原理 / 关键分支**：先 `is_spoiler_locked` 短路；否则 `definition(id).get("name", id)`（**回落 id**）。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`achievement_page.gd:187 name_label.text = ("◆ " if unlocked else "◇ ") + system.display_name(id)`。
- **相关测试 / 调试办法**：`tests/achievements.gd:127, 133`。

### `display_description(id: String) -> String`

- **签名**：`func display_description(id: String) -> String`
- **功能与适用状态**：界面显示的成就说明；剧透锁定时改显示 `hint`（提示语）。
- **调用方 / 触发入口**：`scripts/ui/achievement_page.gd:192`；`tests/achievements.gd:128`。
- **执行原理 / 关键分支**：剧透锁定 → `entry.get("hint", "尚未解锁的剧透成就。")`；否则 `entry.get("description", "")`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`achievement_page.gd:192 description.text = system.display_description(id)`。
- **相关测试 / 调试办法**：`tests/achievements.gd:128`。

### `progress_text(id: String) -> String`

- **签名**：`func progress_text(id: String) -> String`
- **功能与适用状态**：进度文案。四段分支。
- **调用方 / 触发入口**：`scripts/ui/achievement_page.gd:209`；`tests/achievements.gd:99`。
  （`main.gd:2293` 与 `tests/dialogue_ui.gd:389` 的 `progress_text` 属于 `stage_director.gd`，**不是本函数**。）
- **执行原理 / 关键分支**：已解锁 → `"已达成"` +（有日期则 `" · <date>"`）；
  `kind == "meta"` → `"总目标 · 未达成"`；`target <= 1` → `"未达成"`（**不给分母**）；
  否则 `"%d / %d"`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`achievement_page.gd:209 status.text = system.progress_text(id)`。
- **相关测试 / 调试办法**：`tests/achievements.gd:99`。

### `progress_ratio(id: String) -> float`

- **签名**：`func progress_ratio(id: String) -> float`
- **功能与适用状态**：进度条填充比例，`[0, 1]`。
- **调用方 / 触发入口**：`scripts/ui/achievement_page.gd:221`。
- **执行原理 / 关键分支**：已解锁直接返回 1.0；否则 `clampf(count / target_of(definition), 0.0, 1.0)`。
  **分母经 `target_of` 保证 ≥ 1**，不会除零。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`achievement_page.gd:221 fill.custom_minimum_size = Vector2(200.0 * system.progress_ratio(id), 10)`。
- **相关测试 / 调试办法**：无专门测试。

### `category_name(category_id: String) -> String`

- **签名**：`func category_name(category_id: String) -> String`
- **功能与适用状态**：分类 id 转显示名；未登记时回落 id 本身。
- **调用方 / 触发入口**：`scripts/ui/achievement_page.gd:152, 200`。
- **执行原理 / 关键分支**：O(分类数) 线性查找。O(C)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`achievement_page.gd:200 meta.text = "%s%s" % [system.category_name(category), ...]`。
- **相关测试 / 调试办法**：无专门测试。

### `in_category(category_id: String) -> Array`

- **签名**：`func in_category(category_id: String) -> Array`
- **功能与适用状态**：取某分类下的定义列表；`""` 或 `"all"` 返回全部。
- **调用方 / 触发入口**：`scripts/ui/achievement_page.gd:136, 153`；`tests/achievements.gd:129, 318, 320`。
- **执行原理 / 关键分支**：`""`/`"all"` 走 `definitions.duplicate()`（**浅拷贝**，元素仍是引用）；
  否则 O(N) 过滤。O(定义数)。
- **状态与副作用**：纯查询，返回新数组。
- **调用例子 / 最短调用链**：`achievement_page.gd:136 var entries: Array = system.in_category(selected_category)`。
- **相关测试 / 调试办法**：`tests/achievements.gd:318`（切换分类只显示该类别）。

### `totals(category_id: String = "") -> Dictionary`

- **签名**：`func totals(category_id: String = "") -> Dictionary`
- **功能与适用状态**：某分类（默认全部）的解锁统计，返回 `{unlocked, total, ratio}`。
- **调用方 / 触发入口**：`scripts/main.gd:439, 595`；`scripts/ui/achievement_page.gd:108, 148`；
  `scripts/systems/debug_director.gd:605, 620`；`tests/achievements.gd:130, 194, 270, 275, 280, 306`。
- **执行原理 / 关键分支**：`in_category(category_id)` 取池，逐项 `is_unlocked` 计数。
  `ratio = done / maxf(1.0, pool.size())` —— **空池也不会除零**。O(分类内定义数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`debug_director.gd:605 "%d/%d" % [real_achievements.totals().unlocked, real_achievements.totals().total]`。
- **相关测试 / 调试办法**：`tests/achievements.gd:275-280, 306`。

### `record(event: String, context: Dictionary = {}) -> Array[String]`

- **签名**：`func record(event: String, context: Dictionary = {}) -> Array[String]`
- **功能与适用状态**：**上报一个游戏事件**；返回本次新解锁的成就 id 列表（幂等，重复上报返回空）。
  生产路径由 `main.gd:1370 achieve()` 统一转发（自动带上 `difficulty` / `mode`，在 `main.gd:1373` 调 `record`）。
- **调用方 / 触发入口**：`scripts/main.gd:1373`（`achieve()` 内）；`tests/capture.gd:94`；
  `tests/achievements.gd:105-112`；`tests/expansion.gd:27`；`tests/v040.gd:391`。
- **执行原理 / 关键分支**：遍历**全部定义**（O(N)），四道过滤：
  `kind == "meta"` 或 `"plot"` 跳过（这两类不走事件）；
  `definition.event != event` 跳过；已解锁跳过；`_context_matches` 不通过跳过。
  然后分两路：
  - `kind == "set"`：取 `distinct_field` 指定的上下文值，空值跳过、**已存在则跳过（幂等）**、
    集合满（`MAX_SET_VALUES` = 64）跳过；命中则 `sets[id][value] = true`，`progress = sets.size()`。
  - 其它：`progress = mini(target, before + 1)` —— **单次上报最多 +1，且夹到目标**。
  只要 `changed` 为真：追加 `evaluate_meta()` 的结果，并 `write()` 落盘。
  最后逐个 `unlocked.emit(definition(id))`。O(定义数 × 上下文比较)。
- **状态与副作用**：写 `progress`、`sets`、`unlocked_ids`、`unlocked_at`（经 `_mark_unlocked`）；
  **写 `user://achievements.cfg`**（或构造时传入的 `save_path`）；发 `unlocked` 信号（每个新解锁一次）。
- **调用例子 / 最短调用链**：`main.gd` 击杀敌人 → `achieve("enemy_killed", {"enemy_kind": "crawler"})` →
  `achievements.record(event, context)` → `_mark_unlocked` → `write()` → `unlocked.emit()` →
  `main.gd on_achievement_unlocked` → `ui.toast()`。
- **相关测试 / 调试办法**：`tests/achievements.gd:105-112`、`tests/expansion.gd:27-29`、`tests/v040.gd:391`。

### `grant(id: String) -> bool`

- **签名**：`func grant(id: String) -> bool`
- **功能与适用状态**：**由剧情数据直接授予**（`StoryGraph` 的 `achievement` 效果）。返回是否新解锁。
- **调用方 / 触发入口**：`scripts/main.gd:1382`（`drain_story_achievements`）；
  内部 `record`/`evaluate_meta` 链路不含它；`tests/debug.gd:50`；`tests/capture.gd:95, 96`。
- **执行原理 / 关键分支**：未声明 → `push_warning("未声明的成就：...")` 且返回 false；
  已解锁 → 返回 false（幂等）。否则**把进度直接拉满到 target**（不是 +1），
  再 `_mark_unlocked`，并跑 `evaluate_meta()`。
  **只要 `fresh` 或 meta 有新增就 `write()`**；最后 `unlocked.emit(entry)` ——
  **注意：即使 `fresh == false`（重复授予）也仍然 emit**，与 `record` 的行为不同。O(定义数)。
- **状态与副作用**：写 `progress` / `unlocked_ids` / `unlocked_at`；**写 `user://achievements.cfg`**；发 `unlocked`。
- **调用例子 / 最短调用链**：`story.take_achievements()` → `main.gd:1379` → `main.gd:1382 achievements.grant(id)`
  → `report_unlocks()` → `ui.toast("成就解锁：...")`。
- **相关测试 / 调试办法**：`tests/debug.gd:50`、`tests/capture.gd:95-96`。

### `_mark_unlocked(id: String) -> bool`

- **签名**：`func _mark_unlocked(id: String) -> bool`
- **功能与适用状态**：标记解锁：**只增不减**，已解锁的成就不会被后面的版本或存档覆盖回未解锁。
  返回「本次是否由未解锁变为已解锁」。
- **调用方 / 触发入口**：内部 —— `record`、`grant`、`evaluate_meta`。
- **执行原理 / 关键分支**：先记 `was = is_unlocked(id)`；置 `unlocked_ids[id] = true`；
  **只在时间戳为空时**写日期（`timestamp_override` 优先，否则 `Time.get_date_string_from_system()`）——
  因此重复解锁不会刷新日期；最后 `progress = maxi(count, target_of(...))`。返回 `not was`。
  **本函数不落盘**，由调用方决定。O(1)。
- **状态与副作用**：写 `unlocked_ids`、`unlocked_at`、`progress`。
- **调用例子 / 最短调用链**：`record()` → `if count(id) >= target_of(definition): _mark_unlocked(id)`。
- **相关测试 / 调试办法**：`tests/achievements.gd:374`（用 `timestamp_override` 断言精确日期）。

### `evaluate_meta() -> Array[String]`

- **签名**：`func evaluate_meta() -> Array[String]`
- **功能与适用状态**：总成就（`kind == "meta"`）结算：需要列出的前置成就全部解锁，
  并且（可选）解锁数量达到门槛。返回本次新解锁的 id 列表。
- **调用方 / 触发入口**：内部 —— `_init`、`record`、`grant`。
- **执行原理 / 关键分支**：**多轮迭代，最多 `MAX_META_PASSES`（4）轮** ——
  因为一个 meta 成就解锁后可能让另一个 meta 成就也满足条件（链式）。每轮里没有任何新增就 `break`。
  **计数只统计非 meta 成就**，避免「总成就算总成就」的循环定义（见 `_meta_ready`）。
  **不落盘**，由调用方决定。O(4 × 定义数 × 前置数)。
- **状态与副作用**：经 `_mark_unlocked` 写 `unlocked_ids` / `unlocked_at` / `progress`。不发信号
  （emit 由 `record` / `grant` 负责）。
- **调用例子 / 最短调用链**：`record()` → `gained.append_array(evaluate_meta())` → `write()`。
- **相关测试 / 调试办法**：`tests/achievements.gd`（meta 成就断言）。

### `_meta_ready(definition: Dictionary) -> bool`

- **签名**：`func _meta_ready(definition: Dictionary) -> bool`
- **功能与适用状态**：判定一个 meta 成就的解锁条件是否已满足。
- **调用方 / 触发入口**：内部 —— 仅 `evaluate_meta`。
- **执行原理 / 关键分支**：两段：
  1. `requires` 数组里的每个前置必须已解锁（**线性遍历 `is_unlocked`**）；
  2. 统计**所有非 meta 定义**里已解锁的数量 `counted`；
     若声明了 `requires_count`，则 `counted < requires_count.count` 时返回 false
     （`requires_count` 缺 `count` 键时默认 1）。
  **`counted` 在两次调用间会被重算**（O(定义数)），因此 `evaluate_meta` 的整体代价是
  O(轮数 × 定义数²)。O(定义数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`evaluate_meta()` → `_meta_ready(definition)`。
- **相关测试 / 调试办法**：`tests/achievements.gd` 间接覆盖。

### `_context_matches(definition: Dictionary, context: Dictionary) -> bool`

- **签名**：`func _context_matches(definition: Dictionary, context: Dictionary) -> bool`
- **功能与适用状态**：把事件上下文与定义声明的筛选条件做匹配。
- **调用方 / 触发入口**：内部 —— 仅 `record`；`tests/achievements.gd:74-76`（**直接调用私有方法做单元断言**）。
- **执行原理 / 关键分支**：五段：
  1. `difficulty` / `mode` 不为 `"any"` 时必须与上下文相等；
  2. `context` 字典逐个键比对，**三类特殊处理**：
     - 期望值为字符串 `"any"` → 只要求该字段「有意义」（非 null、非 false、非空串）；
     - 任一值为 bool → **必须双方都是 bool 且相等**（Godot 不允许把 null 直接传给 `bool()`，
       所以源码里显式做了 `not actual is bool or not expected is bool` 的守卫）；
     - 双方都是数值 → 用 `is_equal_approx` 比较（**JSON 里的数字一律是 float，
       而事件上下文可能是 int，必须按数值比较**）；
     - 其余 → `str()` 比较；
  3. `min_context` 字典遍历，`float(context[key]) < float(min)` 即不匹配（**用于「至少 N」类阈值**）。
  O(条件字段数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`record("enemy_killed", ctx)` → `_context_matches(definition, ctx)`。
- **相关测试 / 调试办法**：`tests/achievements.gd:74-76`（缺失布尔上下文安全地不匹配、真值可匹配、假值不误匹配）。

### `write() -> void`

- **签名**：`func write() -> void`
- **功能与适用状态**：落盘。
- **调用方 / 触发入口**：内部 —— `record`、`grant`、`_init`（经 `evaluate_meta` 链路不落盘，实际由 `record`/`grant` 调）；
  `tests/achievements.gd:81, 372`。
- **执行原理 / 关键分支**：`persist == false` **直接 return**（测试用开关）。
  写 `meta/version = SAVE_VERSION`；逐定义写 `progress/<id>`、
  **集合类额外写 `distinct/<id>`**（`sets[id].keys()`）、`unlocked/<id>`、
  **日期非空才写** `unlocked_at/<id>`；最后把 `legacy` 里的键按 `section/key` **拆回原 section 写回**
  （**保证旧版本遗留的键不丢**）；`config.save(save_path)` 失败则 `push_warning`。
  O(定义数 + legacy 数)。
- **状态与副作用**：**写 `user://achievements.cfg`**（或构造时传入的路径；沙盒模式写
  `user://debug-sandbox-achievements.cfg`）；可能 `push_warning`。不改内存状态。
- **调用例子 / 最短调用链**：`record("enemy_killed", ...)` → 有新解锁 → `write()` → `user://achievements.cfg`。
- **相关测试 / 调试办法**：`tests/achievements.gd:81-83, 372-374`（写回后再读一致、时间戳持久化）。

---

# 四、`scripts/systems/run_metrics.gd`（15）

`extends RefCounted`。**运行时度量（RunMetrics，v0.6.0）：把「后期到底是谁在约束」变成可测的问题。**

**为什么需要它**（源码文件头）：出怪路径上有三个各自独立的闸门，此前**全部静默** ——
① 软上限 `main.gd` 的 `enemies.size() < director.current().cap`（不成立就跳过，无记录）；
② 威胁预算 `spawn_director.gd` 的 `pool.filter(can_afford)`（买不起的种类被剔除，池子空掉就 `return ""`，无记录）；
③ 硬上限 `spawn_enemy` 的 `enemies.size() >= 64`（返回 null，无记录）。
于是「本次出怪被哪一步挡住」代码答不出来，而没有计数就只能盲调。

**设计约束**：① **默认不落盘**（正常游玩只在内存累加整数，不写 `user://`、不上传）；
② `EMBERWATCH_METRICS=1` 只用来开启**高粒度时间序列采样**与导出，基础计数始终存在；
③ 无 UI 依赖、无存档依赖、可在固定种子下复现、可 `snapshot`。

**口径（互斥，禁止一次尝试同时记两个失败原因）**：一次出怪机会 → 恰好一条终止记录：
`success` / `blocked_soft_cap` / `blocked_hard_cap` / `blocked_budget` / `blocked_quota` / `no_valid_kind`。
**同时蓄力上限不是出怪约束**，它属于攻击调度，单独记在 `attack_*` 里，绝不出现在 `spawn_blocked_*` 中。

常量：`SPAWN_SUCCESS` / `SPAWN_BLOCKED_SOFT_CAP` / `SPAWN_BLOCKED_HARD_CAP` / `SPAWN_BLOCKED_BUDGET` /
`SPAWN_BLOCKED_QUOTA` / `SPAWN_NO_VALID_KIND`；`ATTACK_STARTED` / `ATTACK_BLOCKED_CONCURRENCY` /
`ATTACK_BLOCKED_OTHER`；`HARD_CAP = 64`（**基数**，实际生效值以 `world.hard_enemy_cap()` 为准）；
`SAMPLE_PERIOD = 0.5` 秒；`SAMPLE_CAP = 1024`（时间序列环形缓冲上限）。

---

### `_init() -> void`

- **签名**：`func _init() -> void`
- **功能与适用状态**：构造。**唯一的职责是读环境变量决定是否开启高粒度采样**。
- **调用方 / 触发入口**：`Metrics.new()` —— `scripts/main.gd:203`；`tests/metrics.gd:60`。
- **执行原理 / 关键分支**：`detailed = OS.get_environment("EMBERWATCH_METRICS") == "1"`。O(1)。
- **状态与副作用**：写 `detailed`。不写 `user://`，不碰网络。
- **调用例子 / 最短调用链**：`main.gd:203 metrics = Metrics.new()`。
- **相关测试 / 调试办法**：`tests/metrics.gd`；`tests/metrics_probe.gd`（导出用探针）。

### `reset() -> void`

- **签名**：`func reset() -> void`
- **功能与适用状态**：开新的一局，清空全部计数；**唯独 `run_index` 自增**（用于区分报告里的分段）。
- **调用方 / 触发入口**：`scripts/main.gd:674`（`start_run` 内）；`tests/metrics.gd:99`。
- **执行原理 / 关键分支**：`run_index += 1`；把 `chapter_id` 清空、`act_index` / `attempt_index` 归零；
  七个出怪计数 + `spawn_by_kind` / `spawn_by_combo` / `spawn_by_source` 三表 + 四个峰值 +
  `samples` + `_sample_timer` + 三个攻击计数全部清零。O(1)。
- **状态与副作用**：重置本类几乎全部成员（**除 `detailed` 与 `run_index`**）。**不写 `user://`**。
- **调用例子 / 最短调用链**：`main.gd start_run()` → `metrics.reset()` → 新分段。
- **相关测试 / 调试办法**：`tests/metrics.gd:99-100`（新的一局完整重置）。

### `begin_chapter(id: String) -> void`

- **签名**：`func begin_chapter(id: String) -> void`
- **功能与适用状态**：进入新的一章：换分段，并把尝试计数归 1。
- **调用方 / 触发入口**：`scripts/main.gd:714` 附近的 `begin_chapter()` 内（`metrics.begin_chapter(chapter_id)`）；
  `tests/metrics.gd` 间接；`tests/runtime.gd` 走的是 `game.begin_chapter`（**不同函数**）。
- **执行原理 / 关键分支**：写 `chapter_id`，`act_index = 0`，`attempt_index = 1`。O(1)。
  **不重置 run 级累计** —— 章与章之间出怪计数是累加的。
- **状态与副作用**：写 `chapter_id`、`act_index`、`attempt_index`。
- **调用例子 / 最短调用链**：`main.gd begin_chapter(id)` → `metrics.begin_chapter(chapter_id)`。
- **相关测试 / 调试办法**：`tests/metrics.gd`、`tests/metrics_probe.gd:244`。

### `begin_attempt() -> void`

- **签名**：`func begin_attempt() -> void`
- **功能与适用状态**：同一章的**重燃（死亡重开）**：**不重置 run 级累计**，只推进尝试序号，
  否则「一次通过」与「重打三次」在报告里分不出来。
- **调用方 / 触发入口**：`scripts/main.gd:1089`（重燃本章路径）；`tests/metrics.gd:93, 94`。
- **执行原理 / 关键分支**：`attempt_index += 1`。O(1)。
- **状态与副作用**：写 `attempt_index`。
- **调用例子 / 最短调用链**：`main.gd:1089 metrics.begin_attempt()` → 报告里本段 `attempt = 3`。
- **相关测试 / 调试办法**：`tests/metrics.gd:93-94, 100`（重燃不重置 run 级累计）。

### `begin_act(index: int) -> void`

- **签名**：`func begin_act(index: int) -> void`
- **功能与适用状态**：进入本幕。**`act_index` 会被写进每条 detailed 样本**，因此逐幕的 cap / budget 可还原。
- **调用方 / 触发入口**：`scripts/main.gd:1839`（`metrics.begin_act(director.act_index)`）；
  `tests/metrics.gd:97`；`tests/metrics_probe.gd:244`。
- **执行原理 / 关键分支**：`act_index = index`。O(1)。
- **状态与副作用**：写 `act_index`。
- **调用例子 / 最短调用链**：`main.gd:1839 metrics.begin_act(director.act_index)`。
- **相关测试 / 调试办法**：`tests/metrics.gd:97`、`tests/metrics_probe.gd:244`。

### `note_spawn_opportunity() -> void`

- **签名**：`func note_spawn_opportunity() -> void`
- **功能与适用状态**：一次出怪机会（spawn timer 到点）。
  **机会数 ≠ 尝试数**：软上限不足时机会存在但没有进入决策流程。
- **调用方 / 触发入口**：`scripts/main.gd:1584`；`tests/metrics.gd:63, 64`。
- **执行原理 / 关键分支**：`spawn_opportunities += 1`。O(1)。
- **状态与副作用**：写 `spawn_opportunities`。
- **调用例子 / 最短调用链**：`main.gd:1584 metrics.note_spawn_opportunity()`。
- **相关测试 / 调试办法**：`tests/metrics.gd:63-64`。

### `note_spawn(source: String, outcome: String, kind: String = "", combo: String = "") -> void`

- **签名**：`func note_spawn(source: String, outcome: String, kind: String = "", combo: String = "") -> void`
- **功能与适用状态**：记录一次出怪的**终止结果**。**每次尝试只调用一次，保证口径互斥**。
- **调用方 / 触发入口**：`tests/metrics.gd:68-72`（六种结果逐个断言）；
  生产调用点在 `spawn_director.gd` / `main.gd` 的出怪路径（经 `metrics.note_spawn`）。
- **执行原理 / 关键分支**：先 `spawn_attempts += 1`、`spawn_by_source[source] += 1`（**无论结果都记来源**）；
  再 `match outcome` 六分支：`success` 额外按 `kind`（非空）与 `combo`（非空）分表计数；
  其余五个分支各 +1 对应计数。**未知 outcome 会被静默忽略**（match 无 `_` 分支），
  但 `spawn_attempts` 已经 +1 —— 这会造成「尝试数 > 各原因之和」，是口径破坏的信号。
- **状态与副作用**：写 `spawn_attempts`、`spawn_by_source`、五个 `spawn_blocked_*` / `spawn_no_valid_kind`、
  `spawn_success`、`spawn_by_kind`、`spawn_by_combo`。**不写 `user://`**。
- **调用例子 / 最短调用链**：`main.gd` 出怪判定 → `metrics.note_spawn("director", Metrics.SPAWN_BLOCKED_QUOTA)`。
- **相关测试 / 调试办法**：`tests/metrics.gd:68-72, 135`（失败原因之和 == 尝试数）。

### `note_attack_started() -> void`

- **签名**：`func note_attack_started() -> void`
- **功能与适用状态**：**起手**：真实发起的攻击次数。**必须在 `begin_windup()` 里调用**。
- **调用方 / 触发入口**：`scripts/actors/enemies/enemy_base.gd:124`（`world.metrics.note_attack_started()`）；
  `tests/metrics.gd:81`。
- **执行原理 / 关键分支**：`attack_started += 1`。O(1)。
  **为什么不计在 `can_begin_attack()`**：那是「问许可」的地方，调用方语义并不一致 ——
  `bomber.gd:14` 在 110px 内**每帧**都问一次（没有 `attack_timer` 守卫），
  于是「起手数」被放大到物理上不可能的值（实测某格 33.5 次/秒，而位置 1 的并发上限只有 3、
  windup 时长 0.7~1.3 秒）。`begin_windup()` 是全部蓄力型攻击的唯一咽喉
  （bomber/boss/caster/archer/brute/charger/sentinel/summoner 都经过它），在那里计数与调用方无关。
- **状态与副作用**：写 `attack_started`。
- **调用例子 / 最短调用链**：敌人蓄力 → `enemy_base.gd:124 world.metrics.note_attack_started()`。
- **相关测试 / 调试办法**：`tests/metrics.gd:81, 135`。

### `note_attack_blocked(reason: String) -> void`

- **签名**：`func note_attack_blocked(reason: String) -> void`
- **功能与适用状态**：被挡：在 `can_begin_attack()` 里调用，**每个等待中的敌人只记一次**
  （去重由调用方用 `enemy.attack_gate_waited` 保证）。
- **调用方 / 触发入口**：`scripts/main.gd:1707`（`ATTACK_BLOCKED_OTHER`）、
  `scripts/main.gd:1732`（`ATTACK_BLOCKED_CONCURRENCY`）；`tests/metrics.gd:82, 83`。
- **执行原理 / 关键分支**：`reason == ATTACK_BLOCKED_CONCURRENCY` → `attack_blocked_concurrency += 1`；
  **其余一切 reason 都计入 `attack_blocked_other`**（包括未知字符串）。
  **口径关键**：被挡住时不能每帧都记一次。敌人 `attack_timer <= 0` 却拿不到令牌时，
  下一帧会再调一次，一直空转到成功 —— 按调用次数统计会把「98% 被挡」这种数字
  放大成假象（实测某格 12184 次调用 / 1200 帧 ≈ 10 次/帧，而全屏才 27 只敌人）。
  因此由调用方用 `waited` 标志去重，于是 `blocked_concurrency` 变成
  「当前有多少敌人在排队等令牌」的近似，而不是帧计数。
  outcome 必须区分「被并发上限挡住」与「其它原因（如誓言钟唱钟窗口）」—— 只有前者才说明「攻击令牌已饱和」。
- **状态与副作用**：写 `attack_blocked_concurrency` 或 `attack_blocked_other`。
- **调用例子 / 最短调用链**：`main.gd:1732 metrics.note_attack_blocked(Metrics.ATTACK_BLOCKED_CONCURRENCY)`。
- **相关测试 / 调试办法**：`tests/metrics.gd:82-83`。

### `attack_attempts_total() -> int`

- **签名**：`func attack_attempts_total() -> int`
- **功能与适用状态**：攻击尝试总数。**由三部分推导，不单独累加** —— 避免与起手/被挡的口径打架。
- **调用方 / 触发入口**：`tests/metrics.gd:87, 100, 135`；内部 `snapshot`。
- **执行原理 / 关键分支**：`attack_started + attack_blocked_concurrency + attack_blocked_other`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`tests/metrics.gd:87 check(m.attack_attempts_total() == 3, ...)`。
- **相关测试 / 调试办法**：`tests/metrics.gd:87, 100, 135`。

### `attack_rate(seconds: float) -> float`

- **签名**：`func attack_rate(seconds: float) -> float`
- **功能与适用状态**：真正能回答「攻击压力够不够」的指标：**实际起手的次数 / 秒**。
  attempts 会被空转放大，blocked 也同理；只有 started 是真实吞吐。
- **调用方 / 触发入口**：**无任何调用者**（`rg "attack_rate" scripts/ tests/ tools/` 只命中定义行）。
  报告工具改从 `snapshot()` 里取 `attack.started` 自行换算。属预留 API。
- **执行原理 / 关键分支**：`float(attack_started) / maxf(0.001, seconds)` —— **分母下限 0.001 防除零**。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：（无）。
- **相关测试 / 调试办法**：无专门测试（`tests/metrics.gd:135` 只断言 `attack_attempts_total >= attack_started`）。

### `sample(dt: float, world: Node) -> void`

- **签名**：`func sample(dt: float, world: Node) -> void`
- **功能与适用状态**：人口采样。**dt 由调用方给（不读时钟，便于固定种子复现）**。
- **调用方 / 触发入口**：`scripts/main.gd:1572`（`metrics.sample(dt, self)`）。
- **执行原理 / 关键分支**：累加 `_sample_timer`，**未到 `SAMPLE_PERIOD`（0.5 秒）直接 return**
  （因此每 0.5 秒才做一次 O(敌人数) 遍历）。
  一次遍历 `world.enemies`：跳过 `dead`；计数；累计威胁成本
  `COSTS[kind] * (1.5 if elite else 1.0)`（缺省成本 9.0）；`phase in ["windup","charge"]` 计入 `windups`。
  另取 `world.combat.projectiles.size()`。
  四个峰值用 `maxi` / `maxf` 更新（**峰值始终记录**）。
  `detailed` 且 `samples.size() < SAMPLE_CAP`（1024）时追加一条样本：
  `{act, n, cost, proj, windup, cap, budget}`。
  **cap 与 budget 必须随样本一起记** —— 它们逐幕变化，事后无法还原；
  不记它们就只能拿最后一幕的 cap 去除整局平均，比例会失真。O(敌人数)，每 0.5 秒一次。
- **状态与副作用**：写 `_sample_timer`、`peak_enemy_count`、`peak_threat_cost`、`peak_projectiles`、
  `peak_windups`、`samples`（上限 1024，**到顶后不再追加，不覆盖最旧**）。
  **不写 `user://`**。
- **调用例子 / 最短调用链**：`main.gd` 每帧 → `main.gd:1572 metrics.sample(dt, self)` → 每 0.5 秒更新峰值。
- **相关测试 / 调试办法**：`tests/metrics.gd:137`（经 `snapshot`）；`tests/metrics_probe.gd:214`。

### `current_threat_cost(world: Node) -> float`

- **签名**：`func current_threat_cost(world: Node) -> float`
- **功能与适用状态**：当前这一刻的实际威胁成本，供报告计算占用率。
- **调用方 / 触发入口**：内部 —— 仅 `snapshot`（`population.threat_cost` 字段）。
- **执行原理 / 关键分支**：遍历 `world.enemies`，跳过 `dead`，
  累加 `COSTS[kind] * (1.5 if elite else 1.0)`（缺省 9.0）。
  **与 `sample` 里的成本公式完全一致**（同一份逻辑写了两遍）。O(敌人数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`tests/metrics.gd:137 mm.snapshot(game)` → `current_threat_cost(world)`。
- **相关测试 / 调试办法**：`tests/metrics.gd:137`、`tests/metrics_probe.gd:214`。

### `snapshot(world: Node) -> Dictionary`

- **签名**：`func snapshot(world: Node) -> Dictionary`
- **功能与适用状态**：**结构化快照。报告工具读它，不读内部字段。**
- **调用方 / 触发入口**：`tests/metrics.gd:137`；`tests/metrics_probe.gd:214, 246, 247, 253`；
  `tools/balance_report.py` / `tools/difficulty_report.py` 消费其 JSON 形态（经 `to_json`）。
- **执行原理 / 关键分支**：返回四段：
  - `segment`：`{run, chapter, act, attempt, difficulty, character, seed}`
    （**注意 `difficulty` / `character` / `seed_value` 这三个成员本文件从不写入** ——
    需由外部赋值，否则永远是默认值 `"normal"` / `""` / `0`）；
  - `spawn`：七个计数 + 三张分表（各 `duplicate()` 深拷贝一份）；
  - `population`：当前 `enemy_count` / `threat_cost` / `threat_budget` / `soft_cap` /
    `hard_cap`（**取 `world.hard_enemy_cap()`，拿不到时回落 `HARD_CAP = 64`**）+ 四个峰值；
  - `attack`：`attempts`（推导）/ `started` / `blocked_concurrency` / `blocked_other`；
  - `samples`：**样本条数**（不是样本内容）。
  O(敌人数)。
- **状态与副作用**：纯查询（副本由 `duplicate()` 保证调用方改不动内部表）。**不写 `user://`**。
- **调用例子 / 最短调用链**：`tests/metrics_probe.gd:214 var snap: Dictionary = game.metrics.snapshot(game)`。
- **相关测试 / 调试办法**：`tests/metrics.gd:137`、`tests/metrics_probe.gd:214-253`。

### `to_json(world: Node) -> String`

- **签名**：`func to_json(world: Node) -> String`
- **功能与适用状态**：报告用的一行摘要（**只在 `detailed` 或显式调用时使用**）。
- **调用方 / 触发入口**：**无任何调用者**（`rg "to_json" scripts/ tests/ tools/` 只命中定义行）。
  导出路径目前由 `tests/metrics_probe.gd` 自行组织。属预留 API。
- **执行原理 / 关键分支**：`JSON.stringify(snapshot(world))` —— 一行转发。O(同 `snapshot`)。
- **状态与副作用**：纯查询，返回字符串。
- **调用例子 / 最短调用链**：（无）。
- **相关测试 / 调试办法**：无专门测试（等价输出由 `tests/metrics_probe.gd` 覆盖）。

---

# 五、`scripts/systems/audio_system.gd`（11）

`extends Node`。有限音效池、重复限流、独立总线、双轨淡入淡出与本地设置。

**结构**：16 个 `AudioStreamPlayer` 挂在 `SFX` 总线（`voices`）作为音效池；
2 个挂在 `Music` 总线（`music`）做 A/B 双轨交叉淡入淡出（`active_music` 在 0/1 之间翻转）。
默认音量 `{"Master": 0.75, "Music": 0.45, "SFX": 0.7}`。

---

### `setup() -> void`

- **签名**：`func setup() -> void`
- **功能与适用状态**：一次性初始化：建总线、读 `data/audio.json`、建播放器池、读用户设置。
  **必须在任何播放调用之前执行**。
- **调用方 / 触发入口**：`scripts/main.gd:266`（`audio.setup()`）。
- **执行原理 / 关键分支**：
  1. 为 `Music` / `SFX` 两个总线各 `add_bus()` + `set_bus_name`（**已存在则跳过**）；
  2. 解析 `res://data/audio.json`：`banks = config.banks`；
  3. `set_difficulty("story")` —— 先装默认音效库（**注意这是在读用户设置之前**）；
  4. 逐个加载 `config.music[key]`，**强制 `stream.loop = true`**，存进 `tracks`；
  5. 建 16 个 SFX 播放器 + 2 个 Music 播放器并 `add_child`；
  6. 读 `user://audio.cfg`（**失败则用默认音量**），逐个 `clampf(..., 0, 1)`，
     `muted` 从 `"audio"/"mute"` 读；
  7. 对每个总线 `apply_bus`。
  O(音效数 + 音乐数)。**没有对 `parse_string` 结果为 null 的防护** —— `audio.json` 缺失会在这里崩。
- **状态与副作用**：写 `banks`、`tracks`、`voices`、`music`、`volume`、`muted`、`current_bank`、`sounds`；
  `add_child` 挂 18 个节点；改 `AudioServer` 的总线表。**只读 `user://audio.cfg`，不写**。
- **调用例子 / 最短调用链**：`main.gd:266 audio.setup()` → 之后 `audio.play_music("ambient")`。
- **相关测试 / 调试办法**：`tests/smoke.gd:31-38`（`play_sfx` 限流与 `set_volume`）；`tests/expansion.gd:253`。

### `apply_bus(bus: String) -> void`

- **签名**：`func apply_bus(bus: String) -> void`
- **功能与适用状态**：把 `volume[bus]` 与 `muted` 落到 `AudioServer` 上。
- **调用方 / 触发入口**：内部 —— `setup`、`set_volume`、`set_muted`。
- **执行原理 / 关键分支**：`set_bus_volume_db(index, linear_to_db(maxf(0.0001, volume[bus])))`
  —— **下限 0.0001 防止 `linear_to_db(0)` 得到 `-inf`**；
  `set_bus_mute(index, (bus == "Master" and muted) or volume[bus] <= 0)`
  —— **静音只作用于 Master 总线**，但**任何**总线音量为 0 也会静音该总线。O(1)。
- **状态与副作用**：改 `AudioServer` 的总线音量与静音状态。
- **调用例子 / 最短调用链**：`set_muted(true)` → `apply_bus("Master")` → `AudioServer.set_bus_mute(...)`。
- **相关测试 / 调试办法**：`tests/smoke.gd:36-38`。

### `set_volume(value: float, bus: String, save: bool = true) -> void`

- **签名**：`func set_volume(value: float, bus: String, save: bool = true) -> void`
- **功能与适用状态**：设置某总线音量并（默认）落盘。
- **调用方 / 触发入口**：`tests/smoke.gd:36, 38`（**传 `save = false` 避免污染测试机的 `user://audio.cfg`**）；
  生产路径由设置面板调用。
- **执行原理 / 关键分支**：`clampf(value, 0, 1)` → `apply_bus(bus)` → `if save: save_settings()`。O(1)。
  `bus` **不校验是否存在** —— 未知 key 会新建 `volume` 条目，随后 `apply_bus` 里
  `AudioServer.get_bus_index` 返回 -1，会写到一个非法索引上。
- **状态与副作用**：写 `volume[bus]`；改 `AudioServer`；`save = true` 时**写 `user://audio.cfg`**。
- **调用例子 / 最短调用链**：`tests/smoke.gd:36 game.audio.set_volume(0, "Music", false)`。
- **相关测试 / 调试办法**：`tests/smoke.gd:36-38`。

### `set_muted(value: bool) -> void`

- **签名**：`func set_muted(value: bool) -> void`
- **功能与适用状态**：全局静音开关（只影响 Master 总线），**总是立即落盘**。
- **调用方 / 触发入口**：`scripts/main.gd:633`（`audio.set_muted(not audio.muted)`，静音切换按钮）。
- **执行原理 / 关键分支**：写 `muted` → `apply_bus("Master")` → `save_settings()`。O(1)。
  **没有 `save` 参数** —— 与 `set_volume` 不同，测试无法阻止它写盘。
- **状态与副作用**：写 `muted`；改 `AudioServer`；**写 `user://audio.cfg`**。
- **调用例子 / 最短调用链**：`main.gd:633 audio.set_muted(not audio.muted)`。
- **相关测试 / 调试办法**：无专门测试（`tests/smoke.gd` 只覆盖 `set_volume`）。

### `save_settings() -> void`

- **签名**：`func save_settings() -> void`
- **功能与适用状态**：把音量与静音写入本地设置文件。
- **调用方 / 触发入口**：内部 —— `set_volume`、`set_muted`。
- **执行原理 / 关键分支**：`ConfigFile` 逐总线写 `"audio"/<bus>`，再写 `"audio"/"mute"`；
  `settings.save("user://audio.cfg")`。**返回值未检查**（与 story_archive / achievement_system
  会 `push_warning` 的做法不同）。O(总线数)。
- **状态与副作用**：**写 `user://audio.cfg`**（section `audio`，键为三个总线名 + `mute`）。
- **调用例子 / 最短调用链**：设置面板拖音量 → `set_volume(v, "Music")` → `save_settings()` → `user://audio.cfg`。
- **相关测试 / 调试办法**：无专门测试。

### `play_sfx(key: String, gain_db: float = 0.0, cooldown: float = 0.06, pitch: float = 1.0) -> void`

- **签名**：`func play_sfx(key: String, gain_db: float = 0.0, cooldown: float = 0.06, pitch: float = 1.0) -> void`
- **功能与适用状态**：播放一个音效，**带重复限流与池耗尽保护**。
- **调用方 / 触发入口**：`scripts/main.gd:269, 985, 988` 等多处；`tests/smoke.gd:31, 33`；
  内部 `footsteps`。
- **执行原理 / 关键分支**：四步，**每步都能静默失败**：
  1. `not sounds.has(key)` → 直接 return（当前难度库里没有这个音效）；
  2. `now - last_played[key] < cooldown` → 直接 return（**限流**，默认 60 ms）；
  3. 找第一个 `not candidate.playing` 的 voice；**全部在播则 return**（**池耗尽 = 丢音，不排队**）；
  4. 设置 `stream` / `volume_db` / `pitch_scale` 后 `play()`，并 `played_events[key] += 1`。
  时间源是 `Time.get_ticks_msec() / 1000.0`。O(池大小 16)。
- **状态与副作用**：写 `last_played[key]`、`played_events[key]`；改某个 `AudioStreamPlayer` 的状态。
  `played_events` **无上限**（键数受音效总数约束）。不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd:985 audio.play_sfx("upgrade", -6, 0.2)`。
- **相关测试 / 调试办法**：`tests/smoke.gd:31-33`（**连调两次、cooldown 传 10 秒，断言只播一次**）。

### `play_music(key: String) -> void`

- **签名**：`func play_music(key: String) -> void`
- **功能与适用状态**：切换背景音乐，**A/B 双轨 1.2 秒交叉淡入淡出**。
- **调用方 / 触发入口**：`scripts/main.gd:404, 729, 1075, 1101`；`scripts/systems/debug_director.gd:428`；
  `tests/smoke.gd` 间接。
- **执行原理 / 关键分支**：`key == current_track`（**同一首不重播**）或 `not tracks.has(key)` → return。
  否则：`fade.kill()` 杀掉上一段补间；`active_music = 1 - active_music` 换轨；
  新轨 `stop()` → 设 stream → `volume_db = -48` → `play()`；
  用 `create_tween().set_parallel(true)` 同时把新轨从 -48 升到 **-7.0**、
  把旧轨从当前值降到 -48.0，各 1.2 秒；`fade.chain().tween_callback(previous.stop)` 在补间结束后停旧轨。
  **`chain()` 的语义是「接在这条并行补间之后」**，所以 `stop` 只在淡出完成后触发。O(1)。
- **状态与副作用**：写 `current_track`、`active_music`、`fade`；改两个 Music 播放器的 stream / 音量 / 播放态。
  不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd:729 audio.play_music("ambient")`（进章节）。
- **相关测试 / 调试办法**：`tests/warnings.gd`、`tests/runtime.gd`（音频生命周期）。

### `footsteps(dt: float, moving: bool, dashing: bool) -> void`

- **签名**：`func footsteps(dt: float, moving: bool, dashing: bool) -> void`
- **功能与适用状态**：脚步音效节拍器。**只在角色移动且未冲刺时**出声。
- **调用方 / 触发入口**：`scripts/main.gd:1580`（`audio.footsteps(dt, player.velocity.length() > 5, player.dash_time > 0)`）。
- **执行原理 / 关键分支**：`step_timer -= dt`；三个条件同时成立才触发：
  `moving`、`not dashing`、`step_timer <= 0`。触发时重置 `step_timer = 0.32`（**固定 0.32 秒一步**），
  `step_index = 1 - step_index`（**左右脚交替**），再 `play_sfx("step1"/"step2", -15, 0.1)`。
  O(1)。
- **状态与副作用**：写 `step_timer`、`step_index`；经 `play_sfx` 写 `last_played` / `played_events`。
- **调用例子 / 最短调用链**：`main.gd:1580 audio.footsteps(dt, player.velocity.length() > 5, player.dash_time > 0)`。
- **相关测试 / 调试办法**：无专门测试。

### `shutdown() -> void`

- **签名**：`func shutdown() -> void`
- **功能与适用状态**：停止全部播放并释放资源引用。**可重入**（`fade` 置 null 后再次调用安全）。
- **调用方 / 触发入口**：内部 —— `_exit_tree`；`tests/warnings.gd:200`；`tests/expansion.gd:397`；
  `tests/metrics_probe.gd:274`；`tests/runtime.gd:241`；`tests/v040.gd:409`。
- **执行原理 / 关键分支**：`fade` 非空则 `kill()` 并置 null；逐个 voice / music `stop()` 且 **`stream = null`**
  （断开对 AudioStream 资源的引用）；最后 `sounds.clear()`、`tracks.clear()`。
  **注意 `banks` 与 `current_bank` 不清** —— 它们只是 String 路径表，重 `setup()` 会覆盖。O(池大小)。
- **状态与副作用**：清空 `sounds`、`tracks`；`fade = null`；停止 18 个播放器。不写 `user://`。
- **调用例子 / 最短调用链**：场景退出 → `_exit_tree()` → `shutdown()`；测试收尾 → `game.audio.shutdown()`。
- **相关测试 / 调试办法**：`tests/warnings.gd:200`、`tests/runtime.gd:241`、`tests/v040.gd:409`。

### `_exit_tree() -> void`

- **签名**：`func _exit_tree() -> void`
- **功能与适用状态**：Godot 生命周期回调，节点离开场景树时自动触发。
- **调用方 / 触发入口**：引擎回调（**无显式调用者**）。内容只有一行 `shutdown()`。
- **执行原理 / 关键分支**：直接转发 `shutdown()`。O(同 `shutdown`)。
- **状态与副作用**：同 `shutdown()`。
- **调用例子 / 最短调用链**：场景树移除 Audio 节点 → 引擎调 `_exit_tree()` → `shutdown()`。
- **相关测试 / 调试办法**：`tests/quit_smoke.gd`（退出路径不报错）。

### `set_difficulty(difficulty: String) -> void`

- **签名**：`func set_difficulty(difficulty: String) -> void`
- **功能与适用状态**：换音效库。**不同难度用不同音效集**（`data/audio.json` 的 `banks`）。
- **调用方 / 触发入口**：`scripts/main.gd:403`（切难度）、`scripts/main.gd:678`（开局）；
  `scripts/systems/debug_director.gd:207`；`tests/expansion.gd:253`；`tests/debug.gd:178, 180`（经侧边栏）；
  内部 `setup()`（初始化默认库）。
- **执行原理 / 关键分支**：`current_bank = difficulty if banks.has(difficulty) else "story"`
  —— **未知难度静默回落到 `"story"`**。
  然后**停掉全部 voice、清空 `sounds` 与 `last_played`**，最后逐个 `load(banks[current_bank][key])` 重建音效表。
  **`last_played` 的清空是必要的**：换库后同一 key 可能指向不同音效，旧时间戳会误限流。O(音效数)。
- **状态与副作用**：写 `current_bank`、`sounds`、`last_played`；停止 16 个 voice。
  **不重新加载 `tracks`**（音乐库与难度无关）。不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd:403 audio.set_difficulty(selected_difficulty)` → 音效表重建。
- **相关测试 / 调试办法**：`tests/expansion.gd:253`、`tests/debug.gd:176-182`。

---

# 六、`scripts/systems/story_archive.gd`（7）

`extends RefCounted`。**故事记录独立于局内构筑**：章节记忆、结局、跨线回响都写在本机，
**不保存半局，也不提供永久数值强化**。所有容器都有上限，回响只保存剧情数据里声明 `persist` 的旗标。

常量：`MAX_MEMORIES = 96`、`MAX_ENDINGS = 24`、`MAX_ECHOES = 24`。默认 `save_path = "user://story.cfg"`。

---

### `_init(path: String = "user://story.cfg") -> void`

- **签名**：`func _init(path: String = "user://story.cfg") -> void`
- **功能与适用状态**：构造并从 `user://story.cfg` 读回档案。
- **调用方 / 触发入口**：`Archive.new(...)` —— `scripts/main.gd:190`（默认路径）；
  `scripts/systems/debug_director.gd:54, 496, 560, 588`；`tests/expansion.gd:361, 365`；`tests/debug.gd:46`。
- **执行原理 / 关键分支**：`config.load(save_path) != OK` → **直接 return**（首次运行，全空）。
  四段读回，**每段都做类型与上限双重过滤**：
  - `memories`：`id is String` 且未重复且 `size < MAX_MEMORIES`（96）才收；
  - `endings`：同法，上限 24；
  - `echoes`：`stored` 必须是 Dictionary；**逐个 key 检查 `echoes.size() >= MAX_ECHOES`（24）则 `break`**；
    只收值为 true 的；
  - `victories` / `best_cycle`：`maxi(0, ...)` **夹掉负数**。O(存档条目数)。
- **状态与副作用**：写 `save_path`、`memories`、`endings`、`echoes`、`victories`、`best_cycle`。
  **只读 `user://story.cfg`，不写**。
- **调用例子 / 最短调用链**：`main.gd:190 archive = Archive.new()` → 读回上次的结局与回响。
- **相关测试 / 调试办法**：`tests/expansion.gd:361-365`；`tests/story.gd:304-307`（回响继承）。

### `remember(id: String) -> void`

- **签名**：`func remember(id: String) -> void`
- **功能与适用状态**：记一条章节记忆，**立即落盘**。
- **调用方 / 触发入口**：`scripts/main.gd:731`（章节开始）、`main.gd:1098`（？见下）、
  `main.gd:1410`（角色开场）、`main.gd:2108`（旧模式关卡）；`tests/debug.gd:47`；`tests/expansion.gd:362`。
- **执行原理 / 关键分支**：`id in memories`（**O(n) 线性查找**）或 `size >= MAX_MEMORIES`（96）→ **直接 return**，
  **不写盘**。否则 append 后 `write()`。O(记忆数)。
  调用方传的 id 格式是 `"<角色>:<章节>"` 或 `"<角色>:intro"`（见 `main.gd:731`）。
- **状态与副作用**：写 `memories`（上限 96）；**写 `user://story.cfg`**。
- **调用例子 / 最短调用链**：`main.gd:706 begin_chapter(id)` → `main.gd:731 archive.remember("%s:%s" % [character_id(), chapter_id])`
  → `write()` → `user://story.cfg`。
- **相关测试 / 调试办法**：`tests/expansion.gd:362`、`tests/debug.gd:47`。

### `record_ending(id: String, labels: Array = []) -> bool`

- **签名**：`func record_ending(id: String, labels: Array = []) -> bool`
- **功能与适用状态**：记录一次结局；**结局只记录一次**（重复抵达同一结局不会让记录无限增长）。
  `labels` 是同时要写入的回响键。返回「是否是首次」。
- **调用方 / 触发入口**：`scripts/main.gd:1174`（`show_ending`）；`tests/debug.gd:48`。
- **执行原理 / 关键分支**：`fresh = not id in endings`；**只有 `fresh` 且未到上限（24）才 append**
  （已见过的结局不会因 `labels` 而重复写）。
  然后遍历 `labels`：**任一时刻 `echoes.size() >= MAX_ECHOES`（24）则 `break`**（超过后全部丢弃）。
  **无论是否 fresh 都会 `write()`** —— 因为 `labels` 可能带来新的回响。O(结局数 + labels 数)。
- **状态与副作用**：写 `endings`（上限 24）、`echoes`（上限 24）；**写 `user://story.cfg`**。
- **调用例子 / 最短调用链**：`main.gd:1165 show_ending(ending_data)` → `main.gd:1174 archive.record_ending(str(ending_data.id))`
  → `write()`。
- **相关测试 / 调试办法**：`tests/debug.gd:48`；结局链路在 `tests/story.gd` / `tests/achievements.gd`。

### `record_echoes(keys: Array) -> Array[String]`

- **签名**：`func record_echoes(keys: Array) -> Array[String]`
- **功能与适用状态**：跨线回响：**只保存剧情数据声明 `persist` 的旗标 key**；返回本次新增的键（成就事件用）。
- **调用方 / 触发入口**：`scripts/main.gd:1170`（`show_ending` 里用 `story.ledger(true)` 的 id 列表）。
- **执行原理 / 关键分支**：遍历 `keys`：
  **`echoes.size() >= MAX_ECHOES`（24）且该 key 尚未存在时 `break`** —— 已存在的不受影响；
  只对值为 false / 不存在 的 key 置 true 并追加进 `fresh`。
  **只要有新增才 `write()`**（与 `record_ending` 的「总是写」不同）。O(keys 数)。
  **调用方负责只传 persist 旗标** —— 本函数不判断 `persist`。
- **状态与副作用**：写 `echoes`（上限 24）；**写 `user://story.cfg`**。
- **调用例子 / 最短调用链**：`main.gd:1168 for item in story.ledger(true): persist_keys.append(item.id)`
  → `main.gd:1170 archive.record_echoes(persist_keys)` → `write()`。
- **相关测试 / 调试办法**：`tests/story.gd:304-307`（回响跨局继承）。

### `echo_count() -> int`

- **签名**：`func echo_count() -> int`
- **功能与适用状态**：统计值为 true 的回响条数。
- **调用方 / 触发入口**：`scripts/main.gd:2246`；`scripts/ui/character_sheet.gd:137`；
  `scripts/systems/debug_director.gd:602, 617`。
- **执行原理 / 关键分支**：O(E) 遍历 `echoes` 计 `bool(echoes[key])` 为真者。
  **理论上等于 `echoes.size()`**（写入时只写 true），保留这个判断是为了兼容手工改过的存档。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`character_sheet.gd:137 lines.append("... 本机回响 %d 条" % world.archive.echo_count())`。
- **相关测试 / 调试办法**：无专门测试。

### `record(won: bool, cycle: int) -> void`

- **签名**：`func record(won: bool, cycle: int) -> void`
- **功能与适用状态**：记录一次通关结果与最高轮数；**总是落盘**。
- **调用方 / 触发入口**：`scripts/main.gd:1074`（失败）、`main.gd:1175`（结局成功）、
  `main.gd:2112`（旧模式失败）、`main.gd:2165`（旧模式/无尽收尾）；`tests/expansion.gd:364`。
- **执行原理 / 关键分支**：`won` 时 `victories += 1`；`best_cycle = maxi(best_cycle, cycle)`
  —— **只增不减，且负数 cycle 不会拉低记录**（因为 `maxi` 与已有正值比较）。O(1)。
- **状态与副作用**：写 `victories`、`best_cycle`；**写 `user://story.cfg`**。
- **调用例子 / 最短调用链**：`main.gd:1175 archive.record(true, 0)`（纪事结局）；`main.gd:2165 archive.record(won, ...)`（无尽轮数）。
- **相关测试 / 调试办法**：`tests/expansion.gd:364`。

### `write() -> void`

- **签名**：`func write() -> void`
- **功能与适用状态**：落盘。**`persist` 为 false 时完全不写**（测试开关）。
- **调用方 / 触发入口**：内部 —— `remember`、`record_ending`、`record_echoes`、`record`。
- **执行原理 / 关键分支**：`ConfigFile` 写 `story/memories`、`story/endings`、`story/echoes`、
  `story/victories`、`story/best_cycle` 五个键；`config.save(save_path)` 失败则
  `push_warning("故事记录保存失败：...")`。O(容器大小)。
- **状态与副作用**：**写 `user://story.cfg`**（或构造时传入的路径；调试沙盒写 `user://debug-sandbox-story.cfg`）。
  改内存状态的职责在调用方。
- **调用例子 / 最短调用链**：`remember("lan:lan_1_gate")` → 未重复 → `write()` → `user://story.cfg`。
- **相关测试 / 调试办法**：`tests/expansion.gd:361-365`、`tests/debug.gd:46-48`。

---

# 七、`scripts/systems/tutorial_state.gd`（7）

`extends RefCounted`。新手说明的「看过就不再自动弹」状态。

**为什么单独一个文件**：写在 `user://tutorial.cfg`，与剧情档案（`story.cfg`）和成就（`achievements.cfg`）
分开 —— **重置进度不会连带把「已经学会怎么守灯」这件事一起清掉**；
测试里 `persist = false` 时完全不落盘（见 `tests/tutorial.gd` 与 `tools/test_isolated.py`）。
**只记录「看过哪些说明/提示」，不记录任何战斗数值，也不参与成就判定。**

---

### `_init(save_path: String = "user://tutorial.cfg") -> void`

- **签名**：`func _init(save_path: String = "user://tutorial.cfg") -> void`
- **功能与适用状态**：构造并读回已看过的键。
- **调用方 / 触发入口**：`Tutorial.new()` —— `scripts/main.gd:193`（默认路径）。
- **执行原理 / 关键分支**：写 `path` 后调 `load_seen()`。O(1) + 读档代价。
- **状态与副作用**：写 `path`、`seen`。**只读 `user://tutorial.cfg`，不写**。
- **调用例子 / 最短调用链**：`main.gd:193 tutorial = Tutorial.new()`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`（全套）、`tools/test_isolated.py`。

### `load_seen() -> void`

- **签名**：`func load_seen() -> void`
- **功能与适用状态**：重新从磁盘读回「看过」集合（**先清空** `seen`）。
- **调用方 / 触发入口**：内部 —— 仅 `_init`。
- **执行原理 / 关键分支**：`seen.clear()`；文件不存在 → return；
  `config.load(path) != OK` → return；
  **`if not config.has_section("seen"): return`** —— 源码注释解释了为什么必须先问：
  首次运行时文件里还没有 `seen` 段，**直接调用 `get_section_keys()` 会打引擎 ERROR**，
  而「首次运行」正是最常见的情况。
  最后逐个 key 写进 `seen`（**全部置 true**）。O(键数)。
- **状态与副作用**：写 `seen`。只读 `user://tutorial.cfg`。
- **调用例子 / 最短调用链**：`Tutorial.new()` → `load_seen()`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`（首次运行无 ERROR）。

### `has_seen(key: String) -> bool`

- **签名**：`func has_seen(key: String) -> bool`
- **功能与适用状态**：判定某个说明/提示是否已经展示过。
- **调用方 / 触发入口**：`scripts/main.gd:805, 834`；`tests/tutorial.gd:199, 264, 276`；
  内部 `mark_seen`。
- **执行原理 / 关键分支**：`bool(seen.get(key, false))`。O(1)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`main.gd:834 if not forced and tutorial.has_seen(key): return`。
- **相关测试 / 调试办法**：`tests/tutorial.gd:199, 264, 276`。

### `mark_seen(key: String) -> bool`

- **签名**：`func mark_seen(key: String) -> bool`
- **功能与适用状态**：**首次看到时返回 true**，调用方据此决定要不要弹说明；重复调用只会返回 false。
- **调用方 / 触发入口**：`scripts/main.gd:811, 823, 840`；`tests/tutorial.gd:286`；内部 `first_time`。
- **执行原理 / 关键分支**：`has_seen(key)` 为真 → 返回 false（**不写盘**）；
  否则置 true、`write()`、返回 true。O(1)。
- **状态与副作用**：写 `seen`；**写 `user://tutorial.cfg`**（`persist = false` 时跳过）。
- **调用例子 / 最短调用链**：`main.gd:823 tutorial.mark_seen("briefing:" + str(kind))`（机制说明弹过一次就不再自动弹）。
- **相关测试 / 调试办法**：`tests/tutorial.gd:286`、`tests/v041_shots.gd:37`、`tests/v060_shots.gd:50`。

### `first_time(key: String) -> bool`

- **签名**：`func first_time(key: String) -> bool`
- **功能与适用状态**：首次满足条件时返回 true，**用于战斗中的语境提示**。
- **调用方 / 触发入口**：`scripts/main.gd:876`（`if line == "" or not tutorial.first_time("hint:" + key): return`）。
- **执行原理 / 关键分支**：**直接转发 `mark_seen(key)`**。源码注释说「不写盘」，但实际上
  `mark_seen` 会调用 `write()` —— **注释与实现不一致**（`persist = false` 时才真的不写）。
  这是 `hint:` 前缀键与 `briefing:` 前缀键共用同一份存储的体现。O(1)。
- **状态与副作用**：同 `mark_seen`。
- **调用例子 / 最短调用链**：玩家首次站进次灯圈 → `main.gd:876 tutorial.first_time("hint:lamp_enter")` → 弹提示。
- **相关测试 / 调试办法**：`tests/tutorial.gd:264, 272`（`hint:lamp_enter` / `hint:beacon_hurt`）。

### `forget_all() -> void`

- **签名**：`func forget_all() -> void`
- **功能与适用状态**：清空全部「看过」记录（**重置教程**）。
- **调用方 / 触发入口**：`tests/tutorial.gd:131, 259, 272`；`tests/v041_shots.gd:37`；`tests/v060_shots.gd:50`
  （**主要用途是截图/测试前把教程恢复到首次状态**）。生产路径无调用者。
- **执行原理 / 关键分支**：`seen.clear()` 后 `write()`。O(1)。
- **状态与副作用**：清空 `seen`；**写 `user://tutorial.cfg`**（写成一个空文件 / 只有 `[seen]` 空段）。
- **调用例子 / 最短调用链**：`tests/tutorial.gd:131 game.tutorial.forget_all()` → 教程回到首次状态。
- **相关测试 / 调试办法**：`tests/tutorial.gd:131, 259, 272`。

### `write() -> void`

- **签名**：`func write() -> void`
- **功能与适用状态**：落盘。**`persist` 为 false 时完全不写**。
- **调用方 / 触发入口**：内部 —— `mark_seen`、`forget_all`（`first_time` 经 `mark_seen` 间接）。
- **执行原理 / 关键分支**：`ConfigFile` 逐 key 写 `"seen"/<key> = true`；`config.save(path)`。
  **返回值未检查**（无 `push_warning`）。O(键数)。
  **只有 true 会被写入** —— 因为 `seen` 字典里本来就只存 true。
- **状态与副作用**：**写 `user://tutorial.cfg`**（section `seen`）。
- **调用例子 / 最短调用链**：`mark_seen("briefing:defend")` → `write()` → `user://tutorial.cfg` 出现 `[seen] briefing:defend=true`。
- **相关测试 / 调试办法**：`tests/tutorial.gd:199`。

---

# 八、`scripts/systems/keymap_text.gd`（5）

`extends RefCounted`。**按键文案的唯一来源（v0.6.0）：所有给玩家看的按键提示都从这里取，不写死字面量。**

**为什么必须这样**：按键写死在文案里，一旦 `InputMap` 改了键，说明书就成了假话，
而「照着说明按却没反应」是玩家最难自己排查的一类问题。
这里把「哪个动作」和「显示成什么」分开：动作 id 写在 `data/tutorial.json`（数据）；
键位文本在运行时从 `InputMap` 读出来（真值）。于是**数据不可能和 `InputMap` 不一致** ——
不一致时要么读不到（`validate` 会报），要么显示的本来就是真实键位。

特殊键用中文名（空格的 `"Space"` 与方向键的箭头符号在中文界面里更易读）；
其余交给 `OS.get_keycode_string()`，避免自己维护一张会过期的键名表。

常量 `SPECIAL`：`KEY_SPACE → "空格"`、`KEY_ESCAPE → "Esc"`、`KEY_TAB → "Tab"`、`KEY_ENTER → "回车"`、
`KEY_LEFT → "←"`、`KEY_RIGHT → "→"`、`KEY_UP → "↑"`、`KEY_DOWN → "↓"`。

**全部 5 个函数都是 `static`** —— 纯函数，无实例状态。

---

### `static func label_for(action: String, separator: String = " / ") -> String`

- **签名**：`static func label_for(action: String, separator: String = " / ") -> String`（**static**）
- **功能与适用状态**：单个动作的键位文本，例如 `"W / ←"`；**动作不存在时返回空串**。
- **调用方 / 触发入口**：`tests/v040.gd:210, 223, 233`；`tests/tutorial.gd:156, 160, 376`；
  内部 `entries`、`hint_line`、`validate`。
- **执行原理 / 关键分支**：`InputMap.has_action(action)` 为假 → 返回 `""`。
  否则遍历 `InputMap.action_get_events(action)`，每个事件经 `event_text` 转文本，
  **非空且不重复**（`not text in parts`，O(n) 线性）才收；最后 `separator.join(parts)`。
  **默认分隔符是 `" / "`**。O(事件数²)（最坏情况）。返回新数组。
- **状态与副作用**：纯函数，无状态。
- **调用例子 / 最短调用链**：`tests/v040.gd:210 var label_z: String = keymap.label_for("item_1")`。
- **相关测试 / 调试办法**：`tests/tutorial.gd:156-160`（**断言显示出来的键真的触发对应动作**）、
  `tests/v040.gd:206-233`（改键后文案跟着变、还原后恢复）。

### `static func event_text(event: InputEvent) -> String`

- **签名**：`static func event_text(event: InputEvent) -> String`
- **功能与适用状态**：把单个输入事件翻成玩家可读的键名。
- **调用方 / 触发入口**：内部 —— 仅 `label_for`。
- **执行原理 / 关键分支**：
  - `InputEventKey`：**优先取 `physical_keycode`**，为 0 时回落到 `keycode`
    （物理键位保证在非 QWERTY 布局上也是同一个物理位置）；
    命中 `SPECIAL` 表则返回中文名；否则 `OS.get_keycode_string(code)`，
    **若以 `"Key "` 开头则 `trim_prefix("Key ").to_upper()`**（把 `"Key W"` 变成 `"W"`）；
  - `InputEventMouseButton`：左/中/右 → `"鼠标左键"` / `"鼠标右键"` / `"鼠标中键"`；
  - **其余类型一律返回空串**（手柄事件不会显示成乱码）。
  O(1)。
- **状态与副作用**：纯函数，无状态。
- **调用例子 / 最短调用链**：`label_for("dash")` → `event_text(<InputEventKey>)` → `"空格"`。
- **相关测试 / 调试办法**：`tests/tutorial.gd:160`（间接，经 `InputMap.event_is_action` 反查）。

### `static func entries(rows: Array) -> Array`

- **签名**：`static func entries(rows: Array) -> Array`（**static**）
- **功能与适用状态**：把 `data/tutorial.json` 里的 `[{action, label, note}]` 补全成可显示的
  `[{keys, label, note, action}]`。
- **调用方 / 触发入口**：`scripts/main.gd:591`（机制说明）；`scripts/ui/help_layer.gd:262`（帮助页）；
  `scripts/ui/briefing_layer.gd:159`（开场简报）。
- **执行原理 / 关键分支**：非 Dictionary 行跳过；其余按 `action` 生成 `keys`（经 `label_for`）、
  保留 `action` 原值、`label` 缺省回落 `action`、`note` 缺省 `""`。
  **动作在 InputMap 里不存在时，`keys` 留空但那一行仍然保留**（由 `validate` 报错），
  而不是静默丢掉 —— **丢掉会让「少了一行按键」几乎不可能被发现**。O(行数)。
- **状态与副作用**：纯函数，返回新数组。
- **调用例子 / 最短调用链**：`help_layer.gd:262 var rows: Array = Keymap.entries(tutorial.get("keys", []))`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`（帮助页 / 简报渲染）。

### `static func hint_line(rows: Array) -> String`

- **签名**：`static func hint_line(rows: Array) -> String`（**static**）
- **功能与适用状态**：HUD 底部的一行速查：**只取最常用的动作，太长会挤掉别的信息**。
- **调用方 / 触发入口**：`scripts/ui/hud_layer.gd:193`（`hint_label.text = Keymap.hint_line(HINT_ACTIONS)`）；
  `tests/tutorial.gd:376`。
- **执行原理 / 关键分支**：非 Dictionary 跳过；`keys == ""`（动作不存在或没绑键）**跳过整行**；
  否则拼成 `"<keys> <label>"`；最后用 **两个空格** `"  ".join(parts)` 连接。O(行数)。
- **状态与副作用**：纯函数，返回字符串。
- **调用例子 / 最短调用链**：`hud_layer.gd:193 hint_label.text = Keymap.hint_line(HINT_ACTIONS)` →
  HUD 底部显示 `"W / ← 上移  A / → 下移 ..."`。
- **相关测试 / 调试办法**：`tests/tutorial.gd:376`（速查里出现冲刺的真实键位）。

### `static func validate(rows: Array, where: String = "") -> Array[String]`

- **签名**：`static func validate(rows: Array, where: String = "") -> Array[String]`（**static**）
- **功能与适用状态**：**自检**：声明的动作必须真的存在于 `InputMap`，且必须真的绑了键。
  返回问题列表（空 = 通过）。`tests/tutorial.gd` 与启动自检共用。
- **调用方 / 触发入口**：`tests/tutorial.gd:156-160`（遍历 `data/tutorial.json` 的全部动作）；
  启动自检（`main.gd` 经 `Keymap.validate` 链路）。
- **执行原理 / 关键分支**：`where` 非空时前缀 `"<where>："`。逐行三条检查：
  非 Dictionary → 「按键条目不是字典」；
  `action == ""` → 「按键条目缺少 action（不允许写死键位文本）」；
  `not InputMap.has_action(action)` → 「InputMap 里没有动作 X」并 **`continue`**；
  `label_for(action) == ""` → 「动作 X 没有绑定任何按键」。
  O(行数)。**不检查 `label` / `note` 的文案质量** —— 那是 `_validate_lines` 的领域。
- **状态与副作用**：纯函数，返回新数组。
- **调用例子 / 最短调用链**：`tests/tutorial.gd:156 check(Keymap.label_for(action) != "", ...)` 同套件内的自检。
- **相关测试 / 调试办法**：`tests/tutorial.gd:55-95, 156-160`（**该测试甚至有一条规则专门豁免
  `keymap_text.gd` 自己与注释行**，因为它是唯一的键名表来源）。

---

# 九、`scripts/systems/game_data.gd`（3）

`extends RefCounted`。数据集中加载；**导出时 `data/*.json` 必须包含在包内**。

字段：`characters`、`relics`、`modes`、`enemies`、`stages`、`upgrades`、`achievements`、`release_notes`、
`story`、`items`、`maps`、`spawns`、`briefings`、`rests`、`levels`（v0.6.0 关卡个性）、`tutorial`（v0.6.0 教程文本）。

---

### `_init() -> void`

- **签名**：`func _init() -> void`
- **功能与适用状态**：构造即加载全部 16 份数据文件。
- **调用方 / 触发入口**：`Data.new()` —— `scripts/main.gd:188`（唯一调用点，`const Data = preload("res://scripts/systems/game_data.gd")`）。
- **执行原理 / 关键分支**：**16 行顺序 `read_json`，没有并行、没有缓存**；
  任一文件缺失或格式错误都会在 `read_json` 的 `assert` 上**直接崩**（见下）。O(全部数据量)。
- **状态与副作用**：写 16 个成员字段。读 16 个 `res://data/*.json`。不写 `user://`。
- **调用例子 / 最短调用链**：`main.gd:188 data = Data.new()` → 之后 `data.achievements` / `data.story` 等被各系统取用。
- **相关测试 / 调试办法**：`tests/smoke.gd`（加载即校验）；`tools/build.py` / `tools/release.py`（导出时确认 data 在包内）。

### `read_json(path: String) -> Variant`

- **签名**：`func read_json(path: String) -> Variant`
- **功能与适用状态**：读并解析一份 JSON。
- **调用方 / 触发入口**：内部 —— 仅 `_init` 的 16 行。
- **执行原理 / 关键分支**：`FileAccess.open(path, READ)`；**`assert(file != null, "无法读取数据：" + path)"`**
  —— 文件缺失时直接断言失败（**不是 soft fail**，是设计意图：数据缺了游戏就不该跑）；
  `JSON.parse_string(file.get_as_text())`；**`assert(value != null, "JSON 格式错误：" + path)`**。
  返回类型是 `Variant`（可能是 Dictionary 或 Array，取决于文件）。
  **注意**：`assert` 在 release 导出里被剥离，因此正式包中坏数据会静默返回 null 并在下游爆掉。
- **状态与副作用**：纯读取，无状态改动。
- **调用例子 / 最短调用链**：`Data.new()` → `read_json("res://data/characters.json")`。
- **相关测试 / 调试办法**：`tests/smoke.gd`；`tools/test_isolated.py`。

### `mode_index(id: String) -> int`

- **签名**：`func mode_index(id: String) -> int`
- **功能与适用状态**：模式 id 转下标。**未找到时返回 0**（回落第一个模式，不报错）。
- **调用方 / 触发入口**：`scripts/main.gd`（模式切换路径）；`scripts/systems/debug_director.gd:143, 158`；
  `tests/warnings.gd:40`；`tests/repro.gd:108`；`tests/runtime.gd:97, 187, 198`；`tests/difficulty.gd:200`。
- **执行原理 / 关键分支**：O(M) 线性查找 `str(modes[i].id) == id`；遍历完返回 0。O(模式数)。
- **状态与副作用**：纯查询。
- **调用例子 / 最短调用链**：`debug_director.gd:143 world.selected_mode = world.data.mode_index(mode_id)`。
- **相关测试 / 调试办法**：`tests/runtime.gd:97`、`tests/warnings.gd:40`。

---

# 十、`scripts/systems/upgrade_system.gd`（2）

`extends RefCounted`。升级候选：按当前构筑与角色过滤，滚动三选一。

**v0.4.0**：角色专属升级（`data` 里的 `for` 字段）只对对应角色出现；
上限过滤仍然按数值判断，**候选池耗尽时会自然给出更少选项**。
`var offers: Array = []` —— 抽出的候选会被存下来，供面板重画时复用（`main.gd:2144` 的注释说明了这一点）。

---

### `roll(pool: Array, player: Node2D, rng: RandomNumberGenerator, character_id: String = "") -> Array`

- **签名**：`func roll(pool: Array, player: Node2D, rng: RandomNumberGenerator, character_id: String = "") -> Array`
- **功能与适用状态**：从升级池里筛出合法候选，**Fisher-Yates 洗牌**后截取前 3 个。
- **调用方 / 触发入口**：`scripts/main.gd:2141`（`upgrades.roll(data.upgrades, player, rng, character_id())`）；
  `tests/smoke.gd:89`；`tests/v040.gd:362, 370, 371`；`tests/expansion.gd:249`。
- **执行原理 / 关键分支**：
  1. `offers = []`（**清空上一次的结果**）；
  2. 逐条过滤：`for` 字段非空且不等于 `character_id` → 跳过（**角色专属**）；
     `eligible(item, player)` 为假 → 跳过（**已达上限**）；
  3. **倒序 Fisher-Yates**：`for i in range(size - 1, 0, -1)` 取 `j = rng.randi_range(0, i)` 交换
     —— **原地洗牌，均匀分布，O(n)**；
  4. `resize(mini(3, size))` —— **不足 3 个就返回全部，不补位、不重复**。
  写入 `offers` 成员并返回它（**返回的就是成员引用**）。O(池大小)。
- **状态与副作用**：写 `offers`；**原地打乱传入的 `pool` 里元素的顺序？不 —— 打乱的是 `offers` 这个新数组**，
  `pool` 本身只是被遍历与 `append`，**不会被打乱**。经 `rng` 消耗随机数（**影响固定种子的可复现性**）。
- **调用例子 / 最短调用链**：玩家升级 → `main.gd:2141 upgrades.roll(data.upgrades, player, rng, character_id())`
  → `main.gd` 用 `upgrades.offers` 渲染三选一面板。
- **相关测试 / 调试办法**：`tests/smoke.gd:89`、`tests/v040.gd:362-371`（角色专属升级只对该角色出现）、
  `tests/expansion.gd:249`。

### `eligible(item: Dictionary, player: Node2D) -> bool`

- **签名**：`func eligible(item: Dictionary, player: Node2D) -> bool`
- **功能与适用状态**：单条候选是否还没到上限（**有上限的条目到顶后不再出现**）。
- **调用方 / 触发入口**：内部 —— 仅 `roll`。（`tests/` 中未见直接调用。）
- **执行原理 / 关键分支**：对 `item.id` 做 **13 分支 `match`**，每个分支比较玩家的一个属性与硬上限：

  | id | 条件 |
  | --- | --- |
  | `wave` / `return` / `split` | `not id in player.unlocked_patterns`（**弹道形态，只能拿一次**） |
  | `ricochet` | `player.bounces < 2` |
  | `crit` | `player.crit_chance < 0.6` |
  | `pierce` | `player.pierce < 4` |
  | `barrier` | `player.armor < 8` |
  | `dash` | `player.dash_interval > 1.0` |
  | `shots` | `player.shots < 5` |
  | `rate` | `player.interval > 0.15` |
  | `speed` | `player.speed < 340` |
  | `magnet` | `player.magnet < 300` |
  | `aura` | `player.aura < 5` |
  | `skill` | `player.skill_interval > 4.0` |

  **`match` 没有 `_` 分支，但函数末尾有 `return true`** —— 因此**任何未列出的 id 都天然合法**
  （数据作者加新升级时不用改代码）。上限值**硬编码在这里**，与 `main.gd:1363-1368` 的
  `apply_rewards` 里的 `minf` / 夹取上界**成对出现**（改一处要改两处）。
  `dash` / `rate` / `skill` 是**递减型**（越小越强），所以判据是「还没降到下限」。
  O(1)。
- **状态与副作用**：纯查询（读 `player` 属性，不修改）。
- **调用例子 / 最短调用链**：`roll()` → `eligible(item, player)` → 洗牌。
- **相关测试 / 调试办法**：`tests/v040.gd:362-371`、`tests/expansion.gd:249`（经 `roll` 间接）。

---

# 十一、`scripts/systems/scene_script.gd`（2）

`extends RefCounted`。过场与对话的纯数据工具：把章节文本切成对话层可播放的行，**避免界面层解析数据**。

**重要发现：本文件当前是死代码。** `rg -n "scene_script" . --glob '!.git'` 在整个工作树里
**只命中文件自身**，没有任何 `preload` / `load` / 引用点。两个函数也各自无调用者。
可能是早期版本（对话层尚未独立时）的遗留工具，或为后续过场系统预留。

**两个函数都是 `static`。**

---

### `static func normalize(lines: Array) -> Array`

- **签名**：`static func normalize(lines: Array) -> Array`（**static**）
- **功能与适用状态**：把异质的台词数组统一成 `{who, text}` 结构。
- **调用方 / 触发入口**：**无任何调用者**。
- **执行原理 / 关键分支**：逐元素：Dictionary → `{who: str(line.who 或 ""), text: str(line.text 或 "")}`；
  **其它类型（裸字符串）→ `{who: "", text: str(line)}`** —— 也就是「无说话人的旁白」。
  **`who` 为空串是「旁白」的唯一表示**，与 `joined()` 的判定口径一致。
  O(行数)。
- **状态与副作用**：纯函数，返回新数组。
- **调用例子 / 最短调用链**：（无）。
- **相关测试 / 调试办法**：无专门测试。

### `static func joined(lines: Array) -> String`

- **签名**：`static func joined(lines: Array) -> String`（**static**）
- **功能与适用状态**：把台词数组拼成一段纯文本（用于日志、无障碍朗读或截图字幕）。
- **调用方 / 触发入口**：**无任何调用者**。
- **执行原理 / 关键分支**：先 `normalize(lines)` 归一；逐行：
  `who == ""` → 只放 `text`（旁白）；否则 `"%s：%s" % [who, text]`（**中文全角冒号**）。
  最后 `"\n".join(parts)`。先归一再拼接是必要的 —— 否则裸字符串行会在 `.who` 上崩。
  O(行数)。
- **状态与副作用**：纯函数，返回字符串。
- **调用例子 / 最短调用链**：（无）。
- **相关测试 / 调试办法**：无专门测试。

---

# 未覆盖名单

**本卷无未覆盖函数。** 核对结果：

| 核对项 | 结果 |
| --- | --- |
| `rg -n "^\s*(static\s+)?func " scripts/systems/<11 个文件>` 逐文件计数 | story_graph 77 / debug_director 46 / achievement_system 24 / run_metrics 15 / audio_system 11 / story_archive 7 / tutorial_state 7 / keymap_text 5 / game_data 3 / upgrade_system 2 / scene_script 2 |
| 合计 | **199**，与任务给定数字一致 |
| 本卷条目数 | **199** |
| 差异 | **0** |

**`scripts/systems/` 全目录合计 474 个函数（33 个文件）**，本卷只覆盖任务指定的 11 个文件（199）。
未被本卷覆盖的另外 22 个文件（`character_kit` 14、`arena_view` 22、`lamp` 8、`difficulty_curve` 21、
`effects_system` 11、`beacon` 5、`combat_system` 13、`ground_light` 5、`altar` 10、`encounter_system` 2、
`map_theme` 15、`item_system` 20、`rest_system` 2、`spatial_grid` 5、`oath_bell` 14、`recovery_budget` 8、
`spawn_director` 18、`lamp_chain` 17、`ward_link` 7、`run_inventory` 7、`stage_director` 41、`vision_system` 3、
`threat_hint` 7）应由其它分卷处理。

## 扫描中发现的不一致 / 值得注意的代码事实

以下都是 `rg` 可复核的事实，不是推断：

1. **`scripts/systems/scene_script.gd` 是死代码** —— 全工作树无任何引用点，两个函数均无调用者。
2. **`debug_director._release_transient()` 是死代码** —— 与 `_prepare_jump()` 第一步重复，无调用者。
3. **`achievement_system.distinct_values()`、`run_metrics.attack_rate()`、`run_metrics.to_json()`
   无任何调用者**（生产与测试都没有），属预留 API。
4. **`run_metrics.snapshot()` 的 `segment.difficulty` / `character` / `seed_value` 三个成员
   在 `run_metrics.gd` 内部从不被赋值** —— 若外部不写，报告里的分段身份会一直是默认值。
5. **`run_metrics.note_spawn()` 的 `match outcome` 没有 `_` 分支，但 `spawn_attempts` 已经先 +1** ——
   传入未知 outcome 会破坏「失败原因之和 == 尝试数」的口径。
6. **`story_graph.complete()` 会 emit 两次 `changed`**（`finish_chapter` 一次 + 自己一次）。
7. **`tutorial_state.first_time()` 的注释说「不写盘」，但实现直接转发 `mark_seen()`，后者会 `write()`** ——
   注释与实现不一致。
8. **`story_graph.validate()` 会整体替换 `data_issues`** —— 之前累积的问题列表被覆盖。
9. **`story_graph._symbolic_test()` 的 `return unknown_facts or true` 恒为 `true`** ——
   `unknown_facts` 计算后未被使用（语义正确，代码冗余）。
10. **`story_graph._apply_symbolic()` 与运行时 `apply_one()` 的口径不同**：
    前者对未声明旗标也置 true、关系不 clamp；后者拒绝未声明旗标、关系 `clampi(-5, 5)`。
    这是静态分析的**有意保守近似**，但两处若不同步修改会静默产生分歧。
11. **`story_graph._validate_map()` 每次调用都重新解析一次 `res://data/maps.json`**，
    而它在 `validate()` 里被逐章、逐幕调用 —— 无缓存。
12. **`story_graph.add_chapters()` 对重复 id 是先到先得**，不覆盖已注册章节。
13. **`audio_system.set_muted()` 没有 `save` 参数** —— 测试无法阻止它写 `user://audio.cfg`。
14. **`audio_system.set_volume()` 不校验 `bus` 是否存在**，未知总线会写到非法索引。
15. **`audio_system.save_settings()` 与 `tutorial_state.write()` 都不检查 `config.save()` 的返回值**，
    而 `story_archive.write()` 与 `achievement_system.write()` 会 `push_warning`。
16. **`game_data.read_json()` 用 `assert` 守卫数据缺失** —— release 导出里 assert 被剥离，
    坏数据会静默返回 null 并在下游爆掉。
17. **`worktree` 中 `combat_system.gd` / `difficulty_curve.gd` / `effects_system.gd` /
    `spawn_director.gd` / `run_metrics.gd` 均处于已修改未提交状态**，本卷只覆盖其中 `run_metrics.gd`。
