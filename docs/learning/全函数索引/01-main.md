# 全函数索引 · 卷 1：`scripts/main.gd`

> 本卷扫描时间：2026-09-29 15:55 CST ｜ 工作树 HEAD：`97e44c0`（`feature/v0.6.0-difficulty-depth`）
> 未提交变动：`scripts/main.gd` **正在被并发修改**（`git status` 显示 ` M scripts/main.gd`）。
> 本索引以最后扫描的工作树版本为准；行号会随并发修改漂移，**函数名与调用关系不受影响**。
> v0.6.0 仍在开发中；动态数值与精确断言数请以代码或自动报告为准。
>
> 本卷覆盖 1 个文件、**146 个函数**。核对命令：
> `rg -c '^\s*(static\s+)?func ' scripts/main.gd` → 应为 146（本卷扫描时实测 146）。

## 阅读提示

`main.gd` 是**主协调器**，不是「游戏逻辑」。它的职责边界写在文件头：

> 主协调器：生命周期、状态流转、系统连接。**不实现具体敌人攻击或绘图。**

所以本卷里绝大多数函数是**编排类**函数：它们读别的系统的状态、按顺序调用它们、
或者把状态翻译成界面。真正的算法在 `scripts/systems/` 与 `scripts/actors/` 里
（见本索引卷 2、卷 3、卷 4）。

按职责把 146 个函数分成 14 组：

| 组 | 条目 | 主题 |
| --- | --- | --- |
| A | 1–10 | 顶层常量查询与生命周期 |
| B | 11–32 | 标题页、设置、遮罩（章节图/成就/手记） |
| C | 33–49 | 开局与章节流程、机制说明 |
| D | 50–61 | 场地对象、灯链共鸣、地图、同伴 |
| E | 62–73 | 章节结算、抉择、结局、失败 |
| F | 74–88 | HUD 文本行与成就上报 |
| G | 89–91 | 旧三幕路径与 `resume()` |
| H | 92–95 | 调试入口 |
| I | 96–99 | 输入与帧循环 |
| J | 100–110 | 出怪与攻击调度 |
| K | 111–119 | 幕切换与幕间休整 |
| L | 120–127 | 章节事件、Boss、死亡 |
| M | 128–135 | 升级、结算页、退出 |
| N | 136–146 | 遗物、商店、查询接口、编辑器预览 |

---

# A. 顶层常量查询与生命周期

### 1. `func hard_enemy_cap() -> int`

- **功能与适用状态**：返回本局的**敌人数量硬上限**。硬上限是性能/稳定护栏，不是难度旋钮。
- **调用方 / 触发入口**：`spawn_enemy()` 第 1 行（`main.gd:1749`）、`run_metrics.snapshot()`（`run_metrics.gd:275`，带 `has_method` 守卫）。
- **执行原理 / 关键分支**：非长夜纪事直接返回常量 `HARD_ENEMY_CAP = 64`；长夜纪事返回 `64 + curve.swarm_hard_cap_bonus()`（数据里 `swarm.hard_cap_bonus`，默认 0，`data/difficulty.json` 当前为 32）。
- **状态与副作用**：只读 `director` / `curve`，无副作用。**O(1)**。
- **调用例子 / 最短调用链**：`spawn_enemy → enemies.size() >= hard_enemy_cap() → return null（并记 metrics）`。
- **相关测试 / 调试办法**：`run_metrics.snapshot()` 的 `population.hard_cap` 字段；`tests/metrics.gd`。

### 2. `func threat_count() -> int`

- **功能与适用状态**：统计场上**威胁单位**（非 swarm 角色）的数量。这是 `act.cap` 的比较对象。
- **调用方 / 触发入口**：`simulate()` 的出怪分支（`main.gd:1585`）。
- **执行原理 / 关键分支**：调 `spawner.role_counts(self)` 得到 `{角色: 数量}`，累加除 `"swarm"` 之外的所有角色。**注意 `str(role) != "swarm"` 用的是字符串比较**，因为 `role_counts()` 返回的字典键来自 `role_of()`（字符串）。
- **状态与副作用**：只读 `spawner` 与 `enemies`。**O(n)**（一次遍历，n = 敌人数）。
- **调用例子 / 最短调用链**：`simulate → threat_count() >= director.current().cap → metrics.note_spawn("director", SPAWN_BLOCKED_SOFT_CAP)`。
- **相关测试 / 调试办法**：`tests/metrics.gd`；F12 调试侧栏可看当前敌人构成。
- **备注**：注释解释了为什么不用 `enemies.size()` —— 一个总上限下廉价小怪与远程单位会互相挤占。

### 3. `func _ready() -> void`

- **功能与适用状态**：引擎回调，节点进入场景树时执行一次。**编辑器里只画预览**。
- **调用方 / 触发入口**：Godot 引擎自动调用（`scenes/main.tscn` 的根节点）。
- **执行原理 / 关键分支**：先 `if Engine.is_editor_hint(): queue_redraw(); return` 拦截编辑器。然后按**固定顺序**做 14 件事：`auto_accept_quit = false` → `rng.randomize()` → `Data.new()` → 建各系统（`Inventory`/`Archive`/`Achievements`/`Tutorial`/`Rests`/`Encounters`/`Combat`/`CurveData`+`load_from()`+`validate()`/`Recovery`/`Metrics`/`Director`+连 9 个信号/`Upgrades`/`Grid`/`Spawner`/`CharacterKit`/`ItemSystem`/`WardLink`/`MapTheme`/`Story`+`load_routes()`+`validate()`）→ 交叉校验剧情引用的成就 id → 载入道具图标 → 载入贴图 → `load_portraits()` → `setup_inputs()` → `validate_tutorial_keys()` → 建 view / ground_light / actors / effects / audio → 建 vision / ui → 建 debug → `create_player()` → `show_menu()` → `show_update_notice()`。
- **状态与副作用**：**创建全部运行时节点与系统对象**；连接 9 个 `director` 信号 1 个 `achievements` 信号；`push_warning` 报告曲线/剧情/按键校验问题。
- **调用例子 / 最短调用链**：引擎 → `main._ready()` → `show_menu()` → `ui.display(...)`。
- **相关测试 / 调试办法**：`tests/runtime.gd`、`tests/smoke.gd`；启动时的 `push_warning` 输出是数据自检的入口。
- **顺序陷阱**：`validate_tutorial_keys()` **必须在 `setup_inputs()` 之后**（InputMap 动作是运行时注册的）。源码注释记录了第一次写错顺序的教训。

### 4. `func load_portraits() -> void`

- **功能与适用状态**：载入四名角色的对话立绘，三级回退。
- **调用方 / 触发入口**：`_ready()`（`main.gd:244`）。
- **执行原理 / 关键分支**：对 `PORTRAIT_KEYS = ["lan","yin","suo","mi"]` 逐个尝试：① `assets/generated/portraits/<key>.png` → ② `assets/generated/player_<key>.png` → ③（仅 `lan`）`assets/generated/player.png`。每一级都用 `ResourceLoader.exists()` 判断，命中即写入 `textures["portrait_<key>"]` 并 `continue`。
- **状态与副作用**：写 `textures` 字典。**缺图时不写任何键**（界面层会回退到程序剪影）。
- **调用例子 / 最短调用链**：`_ready → load_portraits → textures["portrait_mi"]` → `dialogue_portrait` 读取。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`；`docs/repro-speaker-unknown.png` 是相关截图。
- **备注**：注释明确「旧 PNG 一律不改名、不覆盖：`portraits/` 是新目录，用户把新图放进去即可生效」。

### 5. `func speaker_info(name: String) -> Dictionary`

- **功能与适用状态**：说话人信息层的查询入口（界面层用）。
- **调用方 / 触发入口**：`scripts/ui/dialogue_layer.gd`、`scripts/ui/dialogue_portrait.gd`（经 `world.speaker_info(名字)`）。
- **执行原理 / 关键分支**：转发给 `story.speaker_info(name)`；`story` 无效时返回 `{}`。因此界面层**不写死任何角色表**。
- **状态与副作用**：只读。**O(1)**（字典查表）。
- **调用例子 / 最短调用链**：`dialogue_layer 渲染一行台词 → world.speaker_info("弥") → story.speaker_info → {key, color, role, known}`。
- **相关测试 / 调试办法**：`tests/story.gd` 校验说话人登记；`docs/repro-speaker-unknown.png` 记录「未登记说话人」的回退表现。

### 6. `func setup_inputs() -> void`

- **功能与适用状态**：在运行时注册全部 InputMap 动作。
- **调用方 / 触发入口**：`_ready()`（`main.gd:245`）。
- **执行原理 / 关键分支**：遍历一个 20 项的动作→键码字典；`has_action` 不成立就 `add_action`；对每个键码建 `InputEventKey` 并设 `physical_keycode`，`action_has_event` 不成立才 `action_add_event`。**幂等**。`debug_menu` 同时绑 `F12` 与 `F10`（部分 Mac 键盘需要 Fn）。
- **状态与副作用**：修改全局 `InputMap`。**这是 `project.godot` 里没有 `[input]` 段的原因**。
- **调用例子 / 最短调用链**：`_ready → setup_inputs() → 之后 Keymap.label_for("dash") 才能返回 "空格"`。
- **相关测试 / 调试办法**：`validate_tutorial_keys()`（紧随其后）；`tests/tutorial.gd`。
- **顺序陷阱**：任何在它之前调用 `Keymap.label_for` 的代码都会拿到空串。

### 7. `func create_player() -> void`

- **功能与适用状态**：创建（或重建）玩家节点。
- **调用方 / 触发入口**：`_ready()`（`main.gd:278`）、`start_run()`（`main.gd:658`）。
- **执行原理 / 关键分支**：若已有有效 `player` 先 `remove_child` + `queue_free`；新建 `Player`；`setup(textures.player, profile)` 设基础值；`apply_character(profile, textures["player_<id>"] 或 player)` 覆盖为角色数值；`kit.setup(profile)`；位置设 `ARENA.get_center()`；连 `died` 信号；**`player.heal_gate = heal_gate`**（恢复预算注入）；`actors.add_child(player)`。
- **状态与副作用**：替换 `player` 引用；重置 `kit`；写 InputMap 无关。
- **调用例子 / 最短调用链**：`start_run → create_player → player.apply_character(岚档案)`。
- **相关测试 / 调试办法**：`tests/smoke.gd`；F12 调试侧栏可切换角色后重建。

### 8. `func heal_gate(amount: float) -> float`

- **功能与适用状态**：恢复预算的闸门回调，被注入到 `player.heal_gate`。
- **调用方 / 触发入口**：`Player.heal()`（`player.gd:104`，经 `heal_gate.call(needed)`）。
- **执行原理 / 关键分支**：`if not health_gate_active(): return amount`（不限制）；否则 `return recovery.request(amount)`（可能被削）。
- **状态与副作用**：经 `recovery.request()` **累加 `spent`** 并写 `last_clipped`。这是它唯一的副作用。
- **调用例子 / 最短调用链**：`inventory.use_supply("heal") → player.heal(45) → heal_gate.call(45) → recovery.request(45)`。
- **相关测试 / 调试办法**：`tests/difficulty.gd`；HUD 的 `recovery.status_text()`。
- **备注**：函数名与成员变量名同名（`heal_gate`），GDScript 允许但阅读时要分清「传的是 Callable，调的是方法」。

### 9. `func health_gate_active() -> bool`

- **功能与适用状态**：恢复预算此刻是否生效。
- **调用方 / 触发入口**：`heal_gate()`（`main.gd:338`）、`rest_preview()`（`main.gd:1932`）。
- **执行原理 / 关键分支**：`recovery != null and recovery.enabled and director.is_chronicle()`。**三个条件都要满足**——所以旧三幕 / 猎场 / 无尽永远不受恢复预算影响。
- **状态与副作用**：只读。**O(1)**。
- **调用例子 / 最短调用链**：`heal_gate → health_gate_active() → false（旧三幕）→ 直接放行`。
- **相关测试 / 调试办法**：`tests/difficulty.gd`。
- **备注**：注释说明「守卫条件集中在这里，避免'界面按 A 判断、结算按 B 判断'」。

### 10. `func clear_combat() -> void`

- **功能与适用状态**：清空一切战斗对象与瞬时状态。换幕 / 重开 / 死亡 / 回标题都会走。
- **调用方 / 触发入口**：`show_menu()`、`start_run()`、`begin_chapter()`、`begin_stage()`。
- **执行原理 / 关键分支**：四条清理路径：① 遍历 `enemies` 移出并 `queue_free` 后 `clear()`；② `gems.clear()` + `combat.projectiles.clear()`；③ 把 `[ally, beacon, warden, duel_target, altar] + lamp_chain.nodes() + [oath_bell]` 组成 `field_nodes` 逐个判断 `get_parent() == actors` 再移除；④ 引用置 null（`ally`/`beacon`/`warden`/`duel_target`/`lamp_chain`/`oath_bell`/`altar`）并把 `resonance_active = false`；⑤ `ward.clear_marks(self)`；⑥ 同伴指令复位（`ally_order = "follow"` 等）；⑦ `items.clear()` / `map_theme.clear()`；⑧ `blackout`/`blackout_used`/`beacon_damaged`/`hazard_timer` 复位；⑨ `inventory.reset_stage()` / `encounters.reset()`；⑩ `grid.rebuild(enemies)` / `effects.clear()`。
- **状态与副作用**：**大量**。这是本项目最重要的清理收口点。
- **调用例子 / 最短调用链**：`chapter_cleared → begin_chapter → clear_combat`。
- **相关测试 / 调试办法**：`tests/runtime.gd`、`tests/field.gd`；`AGENTS.md` 明确「任何'遍历容器并访问成员'的代码都要先明确容器里可能有哪些类型；新增场地对象时同步更新清理路径与冻结路径」。
- **维护提醒**：**新增场地对象时必须把它加进 `field_nodes` 数组**，否则会跨章残留。

---

# B. 标题页、设置与遮罩

### 11. `func mode_id() -> String`

- **功能与适用状态**：当前玩法（`chronicle` / `campaign` / `hunt` / `endless`）的 id。
- **调用方 / 触发入口**：`start_run()`、`achieve()` 的上下文、`director.run_mode` 赋值。
- **执行原理 / 关键分支**：`data.modes[clampi(selected_mode, 0, size-1)].id`，**带越界夹紧**。
- **状态与副作用**：只读。**O(1)**。
- **调用例子 / 最短调用链**：`start_run → director.run_mode = mode_id()`。
- **相关测试 / 调试办法**：`tests/acts.gd`（纪事路径依赖它）。

### 12. `func mode_name() -> String`

- **功能与适用状态**：当前玩法的显示名（「长夜纪事」等）。
- **调用方 / 触发入口**：目前**生产代码零调用**（`rg "mode_name" scripts/` 只命中定义）。界面用的是 `data.modes[...].name` 直接取。
- **执行原理 / 关键分支**：与 `mode_id()` 同构，取 `.name`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：无生产链路。
- **相关测试 / 调试办法**：无专门测试。
- **备注**：这是一个**保留接口**（与 `mode_id()` 成对），当前无消费者。

### 13. `func character_id() -> String`

- **功能与适用状态**：当前所选角色的 id（`lan` / `yin` / `suo`）。
- **调用方 / 触发入口**：`show_map()`、`chapter_cleared()`、`stage_cleared()`、`achieve` 上下文、`level_up()`、`chapter_facts()`。
- **执行原理 / 关键分支**：`data.characters[clampi(selected_character, 0, size-1)].id`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`begin_chapter → archive.remember("%s:%s" % [character_id(), chapter_id])`。
- **相关测试 / 调试办法**：`tests/story.gd`。

### 14. `func show_menu() -> void`

- **功能与适用状态**：进入/返回标题页。`state = "menu"`。
- **调用方 / 触发入口**：`_ready()`、`acknowledge_update()`、`select_*()`、`restore_overlay()` 的兜底分支、各面板的「返回标题」按钮、`quit_flow()`。
- **执行原理 / 关键分支**：设 state → `audio.set_difficulty` + `play_music("ambient")` → `clear_combat()` → `actors.hide()` → **`ui.cancel_transient()` + `ui.hide_map()`**（收掉章节卡/对话/说明/章节图/成就页/教程页）→ `ui.display/hero_layout/button/section/cards/subtitle` 重建整个首页。
- **状态与副作用**：重建界面；`clear_combat()` 的全部副作用。
- **调用例子 / 最短调用链**：`玩家点「返回标题」→ show_menu → ui.cards(角色卡) → 玩家点卡片 → select_character(i) → show_menu`（重入）。
- **相关测试 / 调试办法**：`tests/overlay.gd`（遮罩返回）、`tests/shots.gd`；截图 `docs/home-v0.3.png`。
- **事故记录**：源码注释记录了 v0.6.0 截图评审时发现的「返回标题后背景还压着上一局的章节卡」——因此有了 `cancel_transient()` 这一行。

### 15. `func route_progress_text(route_id: String) -> String`

- **功能与适用状态**：首页角色卡上的本机进度摘要（`长夜纪事 3/6 章 · 已见结局 1/3`）。
- **调用方 / 触发入口**：`show_menu()`（构造 `character_items` 的 `detail`）、`show_codex()`。
- **执行原理 / 关键分支**：两轮统计：① 遍历 `story.order`，`route_of(id) == route_id` 时 `total += 1`，若 `"路线:章节" in archive.memories` 则 `seen += 1`；② 遍历 `story.meta.endings`，同路线统计 `ending_total/ending_seen`。**两个 O(n) 遍历**（n = 章节数 21 + 结局数 9）。
- **状态与副作用**：只读 `story` 与 `archive`。
- **调用例子 / 最短调用链**：`show_menu → ui.cards([{label, detail: route_progress_text("lan")}])`。
- **相关测试 / 调试办法**：`tests/story.gd`；`docs/repro-*` 里有长文本截图。

### 16. `func show_update_notice() -> void`

- **功能与适用状态**：版本更新说明页，**同一版本只显示一次**。
- **调用方 / 触发入口**：`_ready()` 最后一步（`main.gd:280`）。
- **执行原理 / 关键分支**：读 `user://updates.cfg` 的 `updates/last_seen`；等于 `data.release_notes.version` 就直接 return；否则 `ui.display(标题, 摘要)` + 逐条 `ui.label("• " + change)` + 一个按钮。
- **状态与副作用**：**不写盘**（写盘在 `acknowledge_update()`）。
- **调用例子 / 最短调用链**：`_ready → show_update_notice → ui.button("了解更新 · 进入游戏", acknowledge_update)`。
- **相关测试 / 调试办法**：截图 `docs/update-v0.6.0.png`。
- **验证方法**：删掉 `user://updates.cfg` 就会再次显示。

### 17. `func acknowledge_update() -> void`

- **功能与适用状态**：把「已看过更新说明」写盘并回标题。
- **调用方 / 触发入口**：更新说明页的按钮（`main.gd:467`）。
- **执行原理 / 关键分支**：`ConfigFile.set_value("updates", "last_seen", 版本)` → `save("user://updates.cfg")`；失败则 `push_warning`。然后 `show_menu()`。
- **状态与副作用**：**写 `user://updates.cfg`**。
- **调用例子 / 最短调用链**：玩家点按钮 → `acknowledge_update → config.save → show_menu`。
- **相关测试 / 调试办法**：`tools/test_isolated.py` 的 `REAL_FILES` 里包含 `updates.cfg`，用于哈希校验「测试没有污染真实档案」。

### 18. `func select_character(index: int) -> void`

- **功能与适用状态**：切换所选角色并重建首页。
- **调用方 / 触发入口**：`ui.cards(..., select_character)` 的卡片回调（`main.gd:426`）。
- **执行原理 / 关键分支**：`selected_character = clampi(index, 0, size-1)` → `show_menu()`。**没有直接改 player**（玩家在 `start_run` 时重建）。
- **状态与副作用**：写 `selected_character`；触发整页重建。
- **调用例子 / 最短调用链**：点角色卡 → `select_character(1)` → `show_menu()`。
- **相关测试 / 调试办法**：`tests/shots.gd`。

### 19. `func select_mode(index: int) -> void`

- **功能与适用状态**：切换玩法（长夜纪事 / 三幕战役 / 守卫猎场 / 无尽长夜）。
- **调用方 / 触发入口**：`ui.cards(..., select_mode, 2)` 的回调（`main.gd:431`）。
- **执行原理 / 关键分支**：夹紧 → 写 `selected_mode` → `show_menu()`。
- **状态与副作用**：写 `selected_mode`。
- **调用例子 / 最短调用链**：点玩法卡 → `select_mode → show_menu`。
- **相关测试 / 调试办法**：`tests/acts.gd`、`tests/pacing.gd`。

### 20. `func select_difficulty(index: int) -> void`

- **功能与适用状态**：切换三档难度。
- **调用方 / 触发入口**：`ui.cards(..., select_difficulty, 3, true)` 的回调（页脚固定区）。
- **执行原理 / 关键分支**：`["story","normal","nightmare"][clampi(index, 0, 2)]`。**用字面量数组而不是字典**，所以顺序即索引。
- **状态与副作用**：写 `selected_difficulty`。
- **调用例子 / 最短调用链**：点难度卡 → `select_difficulty(2)` → 炼狱 → `show_menu`。
- **相关测试 / 调试办法**：`tests/difficulty.gd`。

### 21. `func remember_overlay() -> void`

- **功能与适用状态**：打开遮罩前记下「回来时要重建哪个界面」。
- **调用方 / 触发入口**：`show_map()`、`show_achievements()`、`show_chapter_briefing()`、`show_help()`。
- **执行原理 / 关键分支**：`if state not in ["map", "achievements"]: overlay_return = state`。**遮罩之间互相跳转时不覆盖恢复点**。
- **状态与副作用**：写 `overlay_return`。
- **调用例子 / 最短调用链**：`战斗中按 M → show_map → remember_overlay() → overlay_return = "playing"`。
- **相关测试 / 调试办法**：`tests/overlay.gd`。
- **已知边界**：`"briefing"` / `"help"` / `"rest"` / `"shop"` / `"won"` / `"lost"` **不在 `restore_overlay()` 的 match 列表里**。从这些状态打开章节图/成就页会落入兜底的 `show_menu()`。目前可达的路径只有「机制说明打开时按 F1 打开教程」——见条目 24 的说明。

### 22. `func show_map() -> void`

- **功能与适用状态**：打开章节图 · 因果账本。`state = "map"`。
- **调用方 / 触发入口**：首页按钮、暂停菜单按钮、结局页按钮、`_unhandled_key_input` 的 `chapter_map` 动作（M 键，`state in ["playing","paused"]`）。
- **执行原理 / 关键分支**：`if state in ["quitting", "map"]: return`（防重入）→ `remember_overlay()` → `state = "map"` → `ui.show_map(story, archive, character_id(), close_map)` → `ui.panel.hide()`。
- **状态与副作用**：改 state、隐藏面板、构建章节图。
- **调用例子 / 最短调用链**：按 M → `show_map → ui.show_map → chapter_map.open()`。
- **相关测试 / 调试办法**：`tests/overlay.gd`；截图 `docs/chapter-map-v0.3.png`。

### 23. `func close_map() -> void`

- **功能与适用状态**：关闭章节图并恢复原界面。
- **调用方 / 触发入口**：作为回调传给 `ui.show_map(...)`（章节图的关闭按钮/Esc）。
- **执行原理 / 关键分支**：`ui.hide_map()` → `restore_overlay()`。
- **状态与副作用**：经 `restore_overlay()` 重建界面。
- **调用例子 / 最短调用链**：章节图关闭 → `close_map → restore_overlay → 依 overlay_return 分派`。
- **相关测试 / 调试办法**：`tests/overlay.gd`。

### 24. `func restore_overlay() -> void`

- **功能与适用状态**：遮罩关闭后的**统一恢复**。这是「不允许出现空白页」的收口点。
- **调用方 / 触发入口**：`close_map()`、成就页回调、`show_chapter_briefing()` 的回调、`show_help()` 的回调。
- **执行原理 / 关键分支**：取 `overlay_return` 到局部变量后**立即清空**，然后 `match`：`paused → open_pause_menu()`、`build → show_build()`、`shop → show_shop()`、`upgrade → reopen_upgrade()`、`choice → reopen_choice()`、`lost/won → render_result()`、`ending → render_ending()`、`settings/codex/credits → show_settings()`、`playing/story/intermission/relic → state = target + ui.panel.hide()`、`_ → show_menu()`。
- **状态与副作用**：**重建界面但不重新结算**——注释强调「重建只画界面、不重新结算（不写存档、不重复发成就）」。
- **调用例子 / 最短调用链**：结局页 → 开章节图 → 返回 → `restore_overlay → render_ending()`。
- **相关测试 / 调试办法**：`tests/overlay.gd`；截图 `docs/ending-returned-v0.4.1.png`。
- **事故记录**：注释记录了 v0.4.1 验收时的真实阻断事故——「在最终结算页点『查看章节图』，返回时 `close_map()` 只处理了 `menu` 与 `paused`，`ending` 没有恢复路径：章节图关掉了、结局面板也没回来，页面停在空白，结局按钮全部失效，玩家只能强退。」
- **已知边界（读代码推导，未实机复现）**：`match` 的 `"credits"` 分支不可达——`show_credits()` 自己不写 `state`，它是在 `state == "settings"` 时渲染的子页。另外 `"briefing"`/`"help"`/`"rest"`/`"shop"` 不在列表里，从这些状态打开章节图再返回会落到 `show_menu()`。

### 25. `func open_pause_menu() -> void`

- **功能与适用状态**：打开暂停菜单。`state = "paused"`，战斗冻结。
- **调用方 / 触发入口**：`_unhandled_key_input` 的 `pause` 动作（Esc，`state == "playing"`）；`restore_overlay()` 的 `"paused"` 分支。
- **执行原理 / 关键分支**：`ui.display("长夜暂歇", ...)` + 最多 7 个按钮：继续 / 本章机制说明（只在有说明数据时出现）/ 按键速查 / 章节图 / 成就 / 本局构筑 / 返回标题。
- **状态与副作用**：改 state；重建面板。
- **调用例子 / 最短调用链**：战斗中按 Esc → `open_pause_menu → ui.button("继续", resume)`。
- **相关测试 / 调试办法**：`tests/runtime_freeze.gd`、`tests/overlay.gd`。

### 26. `func show_achievements() -> void`

- **功能与适用状态**：打开独立成就页。`state = "achievements"`。
- **调用方 / 触发入口**：首页按钮、暂停菜单按钮、设置页按钮。
- **执行原理 / 关键分支**：防重入 → `remember_overlay()` → `state = "achievements"` → `ui.show_achievements(achievements, 回调)`，回调里 `ui.hide_achievements()` + `restore_overlay()`。
- **状态与副作用**：构建成就列表（`achievement_page.rebuild_list()`）。
- **调用例子 / 最短调用链**：首页点「成就 · 已解锁 N/M」→ `show_achievements`。
- **相关测试 / 调试办法**：`tests/achievements.gd`；截图 `docs/achievements-v0.3.png`。

### 27. `func close_achievements() -> void`

- **功能与适用状态**：只关成就层，不恢复。
- **调用方 / 触发入口**：目前**生产代码零调用**（`rg "close_achievements" scripts/` 只命中定义）。真正的关闭走 `show_achievements()` 里传的内联回调。
- **执行原理 / 关键分支**：`ui.hide_achievements()`。
- **状态与副作用**：隐藏界面层。
- **调用例子 / 最短调用链**：无生产链路。
- **相关测试 / 调试办法**：无专门测试。
- **备注**：**保留接口**；与内联回调并存，容易误导读者以为它是主路径。

### 28. `func show_codex() -> void`

- **功能与适用状态**：人物手记页（`state = "codex"`）：角色介绍、逐章解锁状态、回响、已见结局、敌人图鉴、关卡机制、按键表、成就分类统计。
- **调用方 / 触发入口**：设置页的「人物手记 · 回响 · 结局收集」按钮（`main.gd:613`）。
- **执行原理 / 关键分支**：用 `lines` 字符串累加 8 段内容，最后 `ui.document(lines)` 一次性显示。其中：`story.order` 逐章判断 `archive.memories`；`story.flag_persists()` 过滤回响；`briefing_texts({}, kind)` 取四类关卡的**缺省数值**文案（避免把 `{lamp_radius}` 印给玩家）；`Keymap.entries(data.briefings.keys)` 生成按键行；`achievements.totals()` 逐分类统计。
- **状态与副作用**：只读。构建一个长字符串（**O(章节数 + 旗标数 + 成就数)**）。
- **调用例子 / 最短调用链**：设置 → 点手记 → `show_codex → ui.document(lines)`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`（长文本与溢出）；截图 `docs/repro-long-text.png`。
- **设计点**：注释说明手记没有「当前章节」，所以用 `briefing_texts({}, kind)` 的缺省值替换占位符。

### 29. `func show_settings() -> void`

- **功能与适用状态**：设置与手记入口页（`state = "settings"`）。
- **调用方 / 触发入口**：首页「设置与手记」按钮；`toggle_mute()` / `toggle_effects()`；`restore_overlay()` 的 `settings/codex/credits` 分支；`show_credits()` 与 `show_codex()` 的返回按钮。
- **执行原理 / 关键分支**：三条 `ui.slider`（Master/Music/SFX，回调 `audio.set_volume.bind(bus)`）+ 9 个按钮。
- **状态与副作用**：重建界面。
- **调用例子 / 最短调用链**：`resume → show_settings → ui.slider → 拖动 → audio.set_volume("Music", v)`。
- **相关测试 / 调试办法**：截图 `docs/settings-preview.png`。
- **备注**：它是 `codex` 与 `credits` 两个子页的「家」——那两个页面自己不写 state。

### 30. `func show_credits() -> void`

- **功能与适用状态**：素材与引擎许可页。**注意它不写 `state`**，是 `settings` 的一个子页。
- **调用方 / 触发入口**：设置页的「完整素材与引擎许可」按钮（`main.gd:617`）。
- **执行原理 / 关键分支**：拼三段文本：`res://assets/licenses/audio-credits.txt`（`FileAccess.get_file_as_string`）、Noto Sans SC 的 OFL、`Engine.get_license_text()`；再加 `Engine.get_copyright_info()` 与 `Engine.get_license_info()` 的 JSON。
- **状态与副作用**：只读文件与引擎信息。
- **调用例子 / 最短调用链**：设置 → 许可 → `show_credits → ui.document(text)`。
- **相关测试 / 调试办法**：无专门测试。
- **文档相关**：`restore_overlay()` 的 `"credits"` 分支因此不可达（见条目 24）。

### 31. `func toggle_mute() -> void`

- **功能与适用状态**：静音开关。
- **调用方 / 触发入口**：设置页的静音按钮（`main.gd:610`）。
- **执行原理 / 关键分支**：`audio.set_muted(not audio.muted)` → `show_settings()`（重建以刷新按钮文案）。
- **状态与副作用**：经 `audio.set_muted` **写 `user://audio.cfg`**（注意 `set_muted` 没有 `save` 参数，测试无法阻止它落盘）。
- **调用例子 / 最短调用链**：设置 → 点静音 → `toggle_mute → audio.set_muted(true) → 写 cfg`。
- **相关测试 / 调试办法**：`tools/test_isolated.py` 的 `REAL_FILES` 含 `audio.cfg`。

### 32. `func toggle_effects() -> void`

- **功能与适用状态**：「减少粒子与动态」开关。
- **调用方 / 触发入口**：设置页按钮（`main.gd:611`）。
- **执行原理 / 关键分支**：`effects.reduced_motion = not effects.reduced_motion` → `show_settings()`。
- **状态与副作用**：写全局开关；**不落盘**（每次启动都是关）。被 9 处读取（见第 04 章）。
- **调用例子 / 最短调用链**：设置 → 点开关 → `toggle_effects → effects.reduced_motion = true` → 所有过场 Tween 变 0.01 秒。
- **相关测试 / 调试办法**：`tests/overlay.gd`、`tests/tutorial.gd`；`docs/help-1024x640-v0.6.0.png` 等截图在减少动态下的表现。

---

# C. 开局与章节流程

### 33. `func launch_run() -> void`

- **功能与适用状态**：首页「点亮灯塔 · 开始游戏」的入口。
- **调用方 / 触发入口**：`ui.button("点亮灯塔 · 开始游戏", launch_run, true)`（`main.gd:433`）。
- **执行原理 / 关键分支**：一行——`start_run(selected_difficulty)`。**它存在的意义是把界面回调与带参数的 `start_run` 隔开**（`Callable` 不能直接绑定带默认参数的调用）。
- **状态与副作用**：见条目 34。
- **调用例子 / 最短调用链**：点按钮 → `launch_run → start_run("nightmare")`。
- **相关测试 / 调试办法**：`tests/smoke.gd`。

### 34. `func start_run(mode: String = "story", seed_override: int = 0) -> void`

- **功能与适用状态**：**开一局的唯一入口**。清场、重置 RNG、装配曲线与恢复预算，然后进入长夜纪事或旧三幕。
- **调用方 / 触发入口**：`launch_run()`、`restart_chronicle()`、`restart_chapter()` 的退化分支、结算页的「重新守夜」（`start_run.bind(director.difficulty)`）。
- **执行原理 / 关键分支**：`clear_combat()` → `create_player()` → 重建 `Inventory` → 清 `shop_stock`/`chapter_missions`/`chapter_rewarded` → `items.clear()` + `map_theme.setup({})` → **`rng.randomize()`** → `if seed_override != 0: rng.seed = seed_override` → `director.cycle = 0` / `run_mode = mode_id()` / `difficulty = mode`（非 MODES 键则回落 `"story"`）→ `recovery.setup(curve, difficulty)` → `metrics.reset()` + 三个身份字段 + **`metrics.seed_value = int(rng.seed)`** → `audio.set_difficulty` → 局内计数清零 → `if mode_id() == "chronicle": start_chronicle() else: director.set_mission({}); begin_stage(0)`。
- **状态与副作用**：**重置几乎所有局内状态**。`rng.randomize()` 会覆盖外部设的种子——这是它必须带 `seed_override` 参数的原因。
- **调用例子 / 最短调用链**：`launch_run → start_run("story") → start_chronicle → begin_chapter`。
- **相关测试 / 调试办法**：`tests/difficulty.gd` 的确定性小节（事故 BAL-016 的回归）、`tests/metrics.gd`。
- **事故记录（BAL-016）**：注释完整记录了「三个套件把 `game.rng.seed = X` 写在 `start_run()` **之前**，被这里的 `randomize()` 冲掉——固定种子成了空操作，而且看不出来：套件照样通过，只是不再可复现。」

### 35. `func start_chronicle() -> void`

- **功能与适用状态**：长夜纪事开局。`story.start_route(路线, 档案)` → `begin_chapter(起始章)`。
- **调用方 / 触发入口**：`start_run()`（`mode_id() == "chronicle"` 时）。
- **执行原理 / 关键分支**：路线 id 就是 `character_id()`；`story.start_route` 会重置全部旗标/关系/选项，并按 `persist` 还原回响；`achieve("chapter_started")` 上报。
- **状态与副作用**：重置 `story` 局内状态；写 `archive` 无关。
- **调用例子 / 最短调用链**：`start_run → start_chronicle → begin_chapter("lan_1_gate")`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/achievements.gd`。

### 36. `func restart_chronicle() -> void`

- **功能与适用状态**：结局页「重走这条线 · 换一组抉择」。
- **调用方 / 触发入口**：`ui.ending(...)` 的按钮回调（`main.gd:1192`）。
- **执行原理 / 关键分支**：一行——`start_run(director.difficulty)`（**保留当前难度**）。
- **状态与副作用**：整局重置（构筑、章节任务缓存、局内统计全清）。
- **调用例子 / 最短调用链**：结局页点按钮 → `restart_chronicle → start_run("normal")`。
- **相关测试 / 调试办法**：`tests/overlay.gd`。

### 37. `func begin_chapter(chapter_id: String) -> void`

- **功能与适用状态**：**章节开始**：解析任务、布置场上对象、播章节卡与对话。
- **调用方 / 触发入口**：`start_chronicle()`、`advance_story()`、`restart_chapter()`。
- **执行原理 / 关键分支**：`clear_combat()` → `actors.show()` → `story.begin(id)` → **任务缓存检查**：`chapter_missions` 里已有就 `duplicate(true)` 复用（死亡重燃本章时不重复叠加战场修正），否则 `story.mission_for(id)` 并写入缓存 → `director.story_position = story.position_of(id)` → `metrics.begin_chapter(id)` → `director.set_mission(chapter_mission)`（会发 `act_started`，场地主题在那里装配）→ 玩家复位（位置/无敌/三个冷却）→ `setup_mission_actors()` → 首次进入本章则 `apply_rewards(variant_rewards)` → `state = "story"` → 播音乐 → `archive.remember` → 拼章节卡文本（标题 + 目标 + `objective_note` + `briefing_card_hint`）→ `ui.card(标题, brief, → ui.dialogue(→ open_chapter_briefing(resume)))`。
- **状态与副作用**：`chapter_mission` / `chapter_rewarded` / `director.story_position` / `metrics` 章节分段；写 `archive`；建场地对象。
- **调用例子 / 最短调用链**：`start_chronicle → begin_chapter("lan_1_gate") → ui.card → ui.dialogue → open_chapter_briefing → resume → state = "playing"`。
- **相关测试 / 调试办法**：`tests/acts.gd`、`tests/story.gd`；截图 `docs/chapter-card-v0.3.png`。
- **设计点**：开场序列**固定为章节卡 → 剧情对话 →（首次）机制说明 → 战斗**，注释解释「玩家先知道'为什么打'，再知道'怎么打'」。

### 38. `func briefing_data(source: Dictionary = {}) -> Dictionary`

- **功能与适用状态**：按**目标类型**取机制说明的原始数据。
- **调用方 / 触发入口**：`briefing_texts()`、`briefing_card_hint()`、`tutorial_hint()`。
- **执行原理 / 关键分支**：参数为空时用 `chapter_mission`；取 `mission.kind`，为空返回 `{}`；否则从 `data.briefings.briefings[kind]` 取。
- **状态与副作用**：只读。**O(1)**。
- **调用例子 / 最短调用链**：`begin_chapter → briefing_card_hint() → briefing_data() → card_hint`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`。

### 39. `func briefing_key(source: Dictionary = {}) -> String`

- **功能与适用状态**：机制说明在 `user://tutorial.cfg` 里的键名（`"briefing:defend"`）。
- **调用方 / 触发入口**：`open_chapter_briefing()`、`show_chapter_briefing()`。
- **执行原理 / 关键分支**：`"briefing:" + mission.kind`。**与 `mark_briefings_seen()` 必须一致**。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`open_chapter_briefing → briefing_key() → tutorial.has_seen("briefing:defend")`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`。

### 40. `func briefing_texts(source: Dictionary = {}, kind_override: String = "") -> Dictionary`

- **功能与适用状态**：把说明文案里的占位符替换成**该章节的真实数值**，返回可显示结构。
- **调用方 / 触发入口**：`open_chapter_briefing()`、`show_chapter_briefing()`、`show_codex()`、`show_pause_menu()` 的条件判断。
- **执行原理 / 关键分支**：`kind_override` 非空时把 mission 换成 `{"kind": kind_override}`（用于手记这种「没有当前章节」的场景）；从 `mission.lamps[0]` 取 `radius`/`halo`（缺省 96/150）；构造 7 个占位符映射（`{beacon_name}`/`{beacon_hp}`/`{duration}`/`{target}`/`{lamp_radius}`/`{lamp_halo}`/`{lamp_repair}`）；逐节 `text.replace(token, value)`。
- **状态与副作用**：只读。**O(节数 × 7)**。
- **调用例子 / 最短调用链**：`show_chapter_briefing → briefing_texts() → ui.briefing(texts, keys, 回调)`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`；截图 `docs/briefing-defend-v0.4.1.png`。
- **设计点**：注释强调「说明里的规则必须与代码一致，所以数值不能写死在文案里」；`{lamp_repair}` 取自 `LampChain.REPAIR_PER_LAMP` **常量本身**，所以常量改了文案跟着变。

### 41. `func briefing_card_hint(source: Dictionary = {}) -> String`

- **功能与适用状态**：章节卡上的一行机制摘要。
- **调用方 / 触发入口**：`begin_chapter()`（拼章节卡文本）、`mechanic_line()`。
- **执行原理 / 关键分支**：`briefing_data(source).get("card_hint", "")` 转字符串。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`begin_chapter → brief += briefing_card_hint()`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`（HUD 行长度）。
- **设计点**：注释「每一章进场前都能看到，不依赖'第一次自动弹过'」。

### 42. `func open_chapter_briefing(then: Callable) -> void`

- **功能与适用状态**：进场前的图文说明，**只在第一次遇到该类章节时自动弹出**。
- **调用方 / 触发入口**：`begin_chapter()` 的对话回调（`main.gd:744`）。
- **执行原理 / 关键分支**：取 `briefing_key()` 与 `briefing_texts()`；空或 `tutorial.has_seen(key)` 成立则**直接调用 `then`**（不打开）；否则 `state = "briefing"` → `ui.briefing(texts, keys, 回调)`，回调里按勾选状态决定 `tutorial.mark_seen(key)`，然后把 state 设回 `"story"` 并 `then.call()`。
- **状态与副作用**：可能写 `user://tutorial.cfg`（勾了「以后不再自动显示」时）。
- **调用例子 / 最短调用链**：`begin_chapter → ui.dialogue(...) 结束 → open_chapter_briefing(resume) → （首次）state="briefing" → 玩家点「开始这一章」→ 回调 → state="story" → resume()`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`；截图 `docs/briefing-defend-v0.4.1.png`。

### 43. `func mark_briefings_seen() -> void`

- **功能与适用状态**：**测试与调试专用**：把所有机制说明标记为「已看过」。
- **调用方 / 触发入口**：测试脚本（`tests/` 里）与调试侧栏。
- **执行原理 / 关键分支**：遍历 `data.briefings.briefings` 的键，逐个 `tutorial.mark_seen("briefing:" + kind)`。
- **状态与副作用**：**写 `user://tutorial.cfg`**（沙盒里）。
- **调用例子 / 最短调用链**：测试 `_ready` 后 → `game.mark_briefings_seen()` → 之后的开场序列变成「章节卡 → 对话 → 战斗」。
- **相关测试 / 调试办法**：`tests/tutorial.gd` **刻意不调用它**（它要测新手说明自身的行为）。
- **设计点**：注释解释了它存在的理由——每个隔离测试沙盒的 `user://` 都是全新的，于是所有测试都会被当成首次运行。

### 44. `func show_chapter_briefing(forced: bool = true) -> bool`

- **功能与适用状态**：随时重看本章机制说明（H 键 / 暂停菜单）。
- **调用方 / 触发入口**：`_unhandled_key_input` 的 `briefing` 动作（H，`state in ["playing","paused","intermission"]`）、暂停菜单按钮。
- **执行原理 / 关键分支**：`state == "quitting" or ui.briefing_open()` 时返回 false；无说明数据时 `ui.toast("本章没有额外的机制说明：目标见 HUD 顶部")` 并返回 false；`not forced and tutorial.has_seen(key)` 返回 false；否则 `remember_overlay()` → `state = "briefing"` → `ui.briefing(..., 回调)`（回调里 `restore_overlay()`）。
- **状态与副作用**：改 state；可能写 tutorial.cfg。
- **调用例子 / 最短调用链**：战斗中按 H → `show_chapter_briefing() → remember_overlay()（overlay_return="playing"）→ ui.briefing → 关闭 → restore_overlay() → state="playing"`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`。
- **返回值语义**：`bool` 表示「是否真的打开了」。

### 45. `func show_help(section_id: String = "") -> bool`

- **功能与适用状态**：教程 · 按键与机制速查（F1）。`state = "help"`，**打开期间战斗完全冻结**。
- **调用方 / 触发入口**：`_unhandled_key_input` 的 `help` 动作、首页按钮、设置页按钮、暂停菜单按钮。
- **执行原理 / 关键分支**：防重入 → `remember_overlay()` → `state = "help"` → `ui.help(data.tutorial, func(): restore_overlay(), section_id)`。
- **状态与副作用**：改 state。
- **调用例子 / 最短调用链**：战斗中按 F1 → `show_help() → state="help" → ui.help → 关闭 → restore_overlay()`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`（用真实帧断言打开期间世界冻结）；截图 `docs/help-*.png` 共 6 张。
- **设计点**：`simulate()` 只在 `playing` 下执行，所以冻结是**结构性的**，不需要额外代码。

### 46. `func close_help() -> void`

- **功能与适用状态**：关闭教程层（F1 的第二次按下）。
- **调用方 / 触发入口**：`_unhandled_key_input`（`main.gd:1494`）。
- **执行原理 / 关键分支**：`if ui.help_open(): ui.skip_help()`。
- **状态与副作用**：触发 `help_layer` 的关闭回调（内部会调 `restore_overlay()`）。
- **调用例子 / 最短调用链**：按 F1 打开 → 再按 F1 → `close_help → ui.skip_help → restore_overlay`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`。

### 47. `func validate_tutorial_keys() -> Array[String]`

- **功能与适用状态**：启动自检——教程/说明/HUD 里声明的每个 action 必须真的存在于 InputMap 且真的绑了键。
- **调用方 / 触发入口**：`_ready()`（`main.gd:249`，**必须在 `setup_inputs()` 之后**）。
- **执行原理 / 关键分支**：三次 `Keymap.validate()`（`data.tutorial.keys` / `data.briefings.keys` / `HudLayer.HINT_ACTIONS`），把问题数组拼接返回。
- **状态与副作用**：只读。**O(按键条目数)**。
- **调用例子 / 最短调用链**：`_ready → validate_tutorial_keys() → push_warning("教程按键校验：" + issue)`。
- **相关测试 / 调试办法**：`tests/tutorial.gd` 直接调用它。
- **设计点**：注释「这条检查的意义是'说明书不可能和输入配置不一致'——写错 action 会在控制台直接报出来」。

### 48. `func tutorial_hint(key: String, text: String) -> void`

- **功能与适用状态**：战斗中的语境提示，**同一句只提示一次**。
- **调用方 / 触发入口**：`damage_beacon()`（灯芯被啃）、`lamp_chain._charge_lamp()`（站进次灯圈）、`lamp_chain._snuff_lamp()`（次灯被吹熄）。
- **执行原理 / 关键分支**：先从 `briefing_data().hints` 里找该 key 的覆盖文案（找不到用传入的 `text`）；空串或 `not tutorial.first_time("hint:" + key)` 则返回；否则 `ui.toast(line)` + `effects.text(player.position - Vector2(0, 46), line, ...)`（**两处都发**：界面一行 + 世界里一行）。
- **状态与副作用**：写 `user://tutorial.cfg`（记录已提示）。
- **调用例子 / 最短调用链**：近战怪贴住灯芯 → `damage_beacon → tutorial_hint("beacon_hurt", "...")`。
- **相关测试 / 调试办法**：`tests/field.gd`、`tests/tutorial.gd`。

### 49. `func setup_mission_actors() -> void`

- **功能与适用状态**：按章节任务布置**场地对象**：灯芯、灯链、同伴、誓言钟、决斗目标、祭坛。
- **调用方 / 触发入口**：`begin_chapter()`（`main.gd:724`）。
- **执行原理 / 关键分支**：`chapter_mission` 为空直接 return。然后按序：① `kind == "defend"` → 建 `Beacon`（连 `destroyed` 信号）+ 若 `lamps` 非空则建 `LampChain` 并把每盏灯加进 `actors`；② `ally` 字段非空 → `spawn_ally()`；③ `kind == "duel"` → 若声明 `bell` 则建 `OathBell`，然后 `spawn_duel_target()`；④ 若声明 `altar` 则 `spawn_altar()`。
- **状态与副作用**：创建节点并加入 `actors`；写 `beacon`/`lamp_chain`/`oath_bell`/`duel_target`/`altar`/`ally` 引用。
- **调用例子 / 最短调用链**：`begin_chapter → setup_mission_actors → actors.add_child(Beacon)`。
- **相关测试 / 调试办法**：`tests/field.gd`（灯链与誓言钟）；截图 `docs/lamp-chain-v0.3.1.png`、`docs/oath-bell-v0.3.1.png`、`docs/altar-charging-v0.6.0.png`。
- **设计点**：**全部数据驱动**——「只有章节数据声明了 `lamps` 才生成」、「旧三幕完全不受影响」。

---

# D. 场地对象、灯链共鸣、地图与同伴

### 50. `func spawn_altar(data: Dictionary) -> void`

- **功能与适用状态**：生成余烬祭坛（v0.6.0 的风险换收益场地）。
- **调用方 / 触发入口**：`setup_mission_actors()`（`main.gd:910`）。
- **执行原理 / 关键分支**：已有有效 `altar` 则 return；`data.duplicate(true)` 后**若没有 `position`** 就自动算：以主灯（无灯芯则场地中心）为锚点偏移 `(-210, -140)`，并夹到竞技场内缩 90 像素的范围；`altar.setup(source, self)`；`actors.add_child`；`ui.toast`。
- **状态与副作用**：创建节点；写 `altar`。
- **调用例子 / 最短调用链**：`结构：setup_mission_actors → spawn_altar({"radius": 86, "boon": {...}})`。
- **相关测试 / 调试办法**：`tests/acts.gd`；截图 `docs/altar-charging-v0.6.0.png`、`docs/altar-spent-v0.6.0.png`。
- **设计点**：默认位置在对角线上，注释「保证它既不压住任务目标，也不在玩家出生点正下方」。

### 51. `func apply_boon(boon: Dictionary, source_name: String) -> String`

- **功能与适用状态**：祭坛奖励的统一入口（也用于任何「一组键值效果」）。
- **调用方 / 触发入口**：`Altar._complete()`（`altar.gd:145`）。
- **执行原理 / 关键分支**：遍历 `boon` 的每个键，`match` 9 个分支：`damage`（`player.damage += v`）、`max_hp`（上限 + 立刻 `heal`）、`heal_fraction`（`heal(max_hp * v)` 并记录**实际回复量**）、`armor`（`minf(8, ...)`）、`speed`（`minf(340, ...)`）、`gold`（`inventory.gold += int(v)`）、`resource_max`（`kit.resource_max *= (1 + v/100)`）、`skill_reset`（`player.skill_cd = 0`）、`aid`（三类补给各 +v，夹到 3）；未知键记 `"未知效果：X"`。有任一 note 时 `achieve("altar_used", {"altar": source_name})`，返回 `"名字 回应：note1、note2"`。
- **状态与副作用**：改玩家/库存/资源；发成就事件；返回给调用方做 toast。
- **调用例子 / 最短调用链**：`Altar._complete → main.apply_boon(boon, "余烬祭坛") → "余烬祭坛 回应：伤害 +8、灰币 +40"`。
- **相关测试 / 调试办法**：`tests/acts.gd`（BAL-020 的 `altar.facts()` 汇总断言）。
- **设计点**：注释「数据里声明的键与 rest/upgrade 的效果键**同名**，因此'祭坛给什么'不需要新语法，也不需要新界面」。

### 52. `func _update_resonance() -> void`

- **功能与适用状态**：灯链共鸣的状态机（v0.6.0）。全部次灯亮着时给一次场内增益。
- **调用方 / 触发入口**：`simulate()` 第 17 步（`main.gd:1631`）。
- **执行原理 / 关键分支**：`wanted = lamp_chain 有效 and count() > 0 and all_lit()`；**与 `resonance_active` 相同就直接 return**（只在变化的那一帧做副作用）；写入新值后同步 `lamp_chain.halo_multiplier = resonance_halo_multiplier()`；开启时 toast + 圆环 + 升级音，中断时 toast + 警告音。
- **状态与副作用**：写 `resonance_active` 与 `lamp_chain.halo_multiplier`；播音效。
- **调用例子 / 最短调用链**：最后一盏次灯点亮 → 下一帧 `_update_resonance → resonance_active = true → 伤害 ×(1+0.04×亮灯数)`。
- **相关测试 / 调试办法**：`tests/field.gd`；截图 `docs/resonance-hud-v0.6.0.png`。

### 53. `func resonance_damage_multiplier() -> float`

- **功能与适用状态**：共鸣的伤害加成。
- **调用方 / 触发入口**：`combat_system.hurt_enemy()`（`combat_system.gd:44`）。
- **执行原理 / 关键分支**：非共鸣或灯链无效返回 1.0；否则 `1.0 + 0.04 * lit_count()`。**注意它依赖 `resonance_active` 而不是 `all_lit()`**。
- **状态与副作用**：只读。**O(1)**（`lit_count()` 是 O(灯数)，灯数 ≤ 4）。
- **调用例子 / 最短调用链**：`hurt_enemy → world.resonance_damage_multiplier() → 1.12（3 盏亮）`。
- **相关测试 / 调试办法**：`tests/field.gd`。
- **设计点**：注释「1.02 是在残灯数 0~1 时的平滑过渡，避免'多一盏灯就跳一大截'」。

### 54. `func resonance_halo_multiplier() -> float`

- **功能与适用状态**：共鸣时灯区放大倍率。
- **调用方 / 触发入口**：`_update_resonance()`（`main.gd:981`）。
- **执行原理 / 关键分支**：`1.18 if resonance_active else 1.0`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`_update_resonance → lamp_chain.halo_multiplier = resonance_halo_multiplier()`。
- **相关测试 / 调试办法**：`tests/field.gd`。

### 55. `func setup_map_theme(source: Dictionary) -> void`

- **功能与适用状态**：按 id 查表装配地图主题。
- **调用方 / 触发入口**：`begin_stage()`（旧三幕）、`apply_act_environment()`（纪事每一幕）。
- **执行原理 / 关键分支**：`map` 为空 → `map_theme.setup({})` 回默认并 return；遍历 `data.maps.maps` 找 id 匹配项 → `setup(entry)`，若 `active()` 则 toast 描述；**遍历完没找到也 `setup({})`**。
- **状态与副作用**：写 `map_theme` 的 `id`/`name`/`mechanic`/`params`/`timer`/`phase`/`zones`/`push`。
- **调用例子 / 最短调用链**：`apply_act_environment → setup_map_theme({"map": "frostfield"}) → ui.toast("地图·霜原滑地：…")`。
- **相关测试 / 调试办法**：`tests/field.gd`；截图 `docs/theme-{plain,mire,wind,frostfield}-v0.6.png`。
- **设计点**：两条回默认路径是**清理路径**——「没有声明 `map` 时必须回到默认战场，而不是把上一张图的机制留在场上」。

### 56. `func apply_map_to_player() -> void`

- **功能与适用状态**：把地图主题效果写进玩家的五个字段。**主循环与测试共用同一条路径**。
- **调用方 / 触发入口**：`simulate()` 第 4 步（`main.gd:1574`）。
- **执行原理 / 关键分支**：五行赋值：`speed_multiplier`（按玩家位置查灰潮圈）、`external_push`（风道推力）、`inertia`/`inertia_accel`/`inertia_friction`（霜原）。
- **状态与副作用**：写 `player` 的五个字段。
- **调用例子 / 最短调用链**：`simulate → apply_map_to_player → player.tick 读这五个字段`。
- **相关测试 / 调试办法**：`tests/field.gd`。
- **顺序陷阱**：**必须在 `player.tick()` 之前**，否则玩家用的是上一帧的主题参数。

### 57. `func pressure_index() -> int`

- **功能与适用状态**：后期压力指数，用于解锁出怪组合（`data/spawns.json` 的 `combos[].from_index`）。
- **调用方 / 触发入口**：`spawner.combos_available()`（`spawn_director.gd:10`）。
- **执行原理 / 关键分支**：纪事：`span = maxi(1, curve.positions() - 1)`，`scaled = roundi((route_position() - 1) * 6.0 / span)`，夹到 0..9；非纪事：`clampi(director.index + mini(director.cycle, 3), 0, 9)`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`choose_kind → pick_combo → combos_available → world.pressure_index()`。
- **相关测试 / 调试办法**：`tests/pacing.gd`。
- **设计点**：注释解释了为什么把 6 个位置线性铺到 0..6（位置 1→0、2→1、3→2、4→4、5→5、6→6，只有 3 被跳过）——「否则终章会**少解锁一组组合**」。同时说明旧口径 `story.order.find(id) % 7` 的隐患：任何路线加到第 8 章就会**往低报**。

### 58. `func enemy_speed_multiplier() -> float`

- **功能与适用状态**：敌人移动倍率（霜原让敌人也打滑）。
- **调用方 / 触发入口**：**生产代码零调用**（`rg "enemy_speed_multiplier" scripts/` 只命中定义）。`map_theme.enemy_friction()` 同样零调用。
- **执行原理 / 关键分支**：`map_theme.mechanic == "ice"` 时返回 0.9，否则 1.0。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：无生产链路。
- **相关测试 / 调试办法**：无专门测试。
- **备注**：**悬挂接口**——「霜原敌人也打滑」这件事目前在代码里没有真正的实现点。

### 59. `func spawn_ally(ally_id: String) -> void`

- **功能与适用状态**：生成同行同伴。
- **调用方 / 触发入口**：`setup_mission_actors()`（`main.gd:898`，`chapter_mission.ally` 非空时）。
- **执行原理 / 关键分支**：新建 `Ally`；`setup(ally_id, story.ally_label(ally_id), textures["player_<id>"] 或 player, ALLY_HP[difficulty], player.damage * 0.45 + 4.0)`；位置 = 玩家位置 + `(-70, 40)`；连 `downed` 信号；加入 `actors`；飘字提示。
- **状态与副作用**：写 `ally`；创建节点。伤害快照取自当前 `player.damage`（**之后玩家变强，同伴不会跟着变强**）。
- **调用例子 / 最短调用链**：`begin_chapter → setup_mission_actors → spawn_ally("yin") → effects.text("砚同行")`。
- **相关测试 / 调试办法**：`tests/field.gd`、`tests/acts.gd`。

### 60. `func on_ally_downed(_node: Node2D) -> void`

- **功能与适用状态**：同伴被击倒的信号回调。
- **调用方 / 触发入口**：`Ally.downed` 信号（`ally.gd:79`）。参数带下划线表示不使用。
- **执行原理 / 关键分支**：同伴指令复位（`ally_order = "follow"` / `ally_guard_kind = ""`）；世界里飘一行「同行者倒下了」；播 `defeat` 音；toast「同行者倒下：这一章仍然继续，但结局线索已经改变」。
- **状态与副作用**：重置同伴指令状态；播音效。**不改玩家数值**。
- **调用例子 / 最短调用链**：同伴被打死 → `ally.downed.emit` → `on_ally_downed` → `chapter_facts()["ally_alive"] = false`。
- **相关测试 / 调试办法**：`tests/acts.gd`、`tests/story.gd`。

### 61. `func on_beacon_destroyed(_node: Node2D) -> void`

- **功能与适用状态**：灯芯被摧毁的信号回调 → 章节失败。
- **调用方 / 触发入口**：`Beacon.destroyed` 信号（`main.gd:888` 连接）。
- **执行原理 / 关键分支**：`if state != "playing": return`；否则 `chronicle_failed("灯火熄灭", "<灯芯名>被灰潮压碎。守夜人没能替它挡住这一夜。")`。
- **状态与副作用**：见条目 63。
- **调用例子 / 最短调用链**：`damage_beacon → beacon.take_damage → hp<=0 → destroyed.emit → on_beacon_destroyed → chronicle_failed`。
- **相关测试 / 调试办法**：`tests/field.gd`；截图 `docs/defend-v0.3.png`。

---

# E. 章节结算、抉择、结局与失败

### 62. `func on_mission_failed(reason: String) -> void`

- **功能与适用状态**：`director.mission_failed` 信号的回调。
- **调用方 / 触发入口**：`StageDirector.fail_mission()`（`stage_director.gd:356`）。
- **执行原理 / 关键分支**：`if state != "playing": return`；`chronicle_failed("任务失败", reason)`。
- **状态与副作用**：见条目 63。
- **调用例子 / 最短调用链**：`director.fail_mission("…") → mission_failed.emit → on_mission_failed → chronicle_failed`。
- **相关测试 / 调试办法**：`tests/acts.gd`。
- **备注**：**生产代码目前没有调用 `director.fail_mission()` 的地方**（除调试侧栏）——章节失败实际上由灯芯摧毁与玩家死亡两条路径驱动。

### 63. `func chronicle_failed(title: String, detail: String) -> void`

- **功能与适用状态**：剧情战斗失败：保留旗标与构筑，可以只重燃本章。
- **调用方 / 触发入口**：`on_beacon_destroyed()`、`on_mission_failed()`、`on_player_died()`（纪事分支）、`choose_rest()` 的异常兜底。
- **执行原理 / 关键分支**：`if state in ["lost", "won", "ending"]: return`（防重复结算）→ `archive.record(false, 0)` → 播 ambient 音乐与 defeat 音 → 写 `last_result = "chronicle_lost"` / `last_result_title` / `last_result_text`（追加「本局旗标与关系保留；重燃本章不会重复触发已完成的抉择。」）→ `render_result()`。
- **状态与副作用**：**写 `user://story.cfg`**（`archive.record`）；改 `last_result_*`；改 state（经 `render_result`）。
- **调用例子 / 最短调用链**：玩家死亡 → `on_player_died → chronicle_failed → render_result → state="lost"`。
- **相关测试 / 调试办法**：`tests/acts.gd`、`tests/state_vocab.gd`。
- **历史备注**：注释记录了 `lost_choice` 曾是**幽灵状态值**（全仓库没有写入点），由 `tests/state_vocab.gd` 静态守卫保证不再出现。

### 64. `func restart_chapter() -> void`

- **功能与适用状态**：重燃本章（保留旗标与构筑）。
- **调用方 / 触发入口**：失败页的「重燃本章 · 保留旗标与构筑」按钮（`main.gd:2185`）。
- **执行原理 / 关键分支**：`state == "quitting"` 返回；`story.current` 为空或非纪事 → 退化为 `start_run(director.difficulty)`；否则 `metrics.begin_attempt()`（**只推进尝试序号，不重置 run 级累计**）→ `begin_chapter(story.current)`。
- **状态与副作用**：`metrics.attempt_index += 1`；重建本章。
- **调用例子 / 最短调用链**：失败 → 点按钮 → `restart_chapter → metrics.begin_attempt → begin_chapter(同一章)`。
- **相关测试 / 调试办法**：`tests/metrics.gd`、`tests/acts.gd`。
- **设计点**：注释「否则报告分不出『一次通过』与『重打三次』」。

### 65. `func chapter_cleared() -> void`

- **功能与适用状态**：**章节战斗目标达成**：收经验、结算 `on_clear`、播过场。`state = "intermission"`。
- **调用方 / 触发入口**：`director.mission_finished` 信号（`main.gd:214` 连接）。
- **执行原理 / 关键分支**：`state != "playing"` 返回 → `state = "intermission"` → `achieve("chapter_cleared", chapter_facts())` → `drain_story_achievements()` → `archive.remember` → **把散落结晶直接转成经验**（`for gem in gems: player.xp += value` 后 `gems.clear()`）→ 音乐与音效 → 取 `context = chapter_facts()` → **灯链奖励**（每盏亮灯 +6 灰币，全亮额外 `heal(15)`）→ `story.finish_chapter(current, context)` → `apply_rewards(outcome.rewards)` → 拼结算台词（`outcome` 字段 + `outcome_lines` + `act_after_lines(act_index)` + `act_after_variants(act_index)` + 「本章写入：…」）→ `ui.card("章节完成", ..., → ui.dialogue(..., after_chapter_outcome))`。
- **状态与副作用**：state、经验、灰币、`player.heal`、`story` 状态、成就队列。
- **调用例子 / 最短调用链**：`最后一幕守卫倒下 → mark_warden_down → finish_act → finish_mission → mission_finished → chapter_cleared → ui.card → 抉择 → advance_story`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/acts.gd`、`tests/achievements.gd`；截图 `docs/chapter-card-v0.3.png`。
- **顺序要点**：注释说明「结算上下文用完整事实（同伴生死、灯链、誓言钟、守护指令）：`on_clear` 的条件分支依赖这些事实」。

### 66. `func after_chapter_outcome() -> void`

- **功能与适用状态**：章节结算过场结束后的分派点。
- **调用方 / 触发入口**：`chapter_cleared()` 的 `ui.dialogue` 回调。
- **执行原理 / 关键分支**：`state == "quitting"` 返回；`story.has_choice(current)` 为真 → `reopen_choice()`；否则 `advance_story()`。
- **状态与副作用**：改 state（经被调用者）。
- **调用例子 / 最短调用链**：`章节结算对话结束 → after_chapter_outcome → reopen_choice / advance_story`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/overlay.gd`。

### 67. `func reopen_choice() -> void`

- **功能与适用状态**：抉择面板（重）画。`state = "choice"`。
- **调用方 / 触发入口**：`after_chapter_outcome()`、`restore_overlay()` 的 `"choice"` 分支。
- **执行原理 / 关键分支**：`state = "choice"` → 取 `story.chapter(current).choice` → `ui.choice(prompt, story.options_for(current), choose_story_option)`。**选项由旗标条件实时过滤**（`options_for`），且**重画不会重复应用效果**（因为效果只在 `choose` 里应用）。
- **状态与副作用**：改 state；重建面板。
- **调用例子 / 最短调用链**：`after_chapter_outcome → reopen_choice → ui.choice`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/overlay.gd`；截图 `docs/choice-v0.3.png`。

### 68. `func choose_story_option(option_id: String) -> void`

- **功能与适用状态**：玩家选了一个抉择。
- **调用方 / 触发入口**：`ui.choice(...)` 的按钮回调（`main.gd:1142`）；`_unhandled_key_input` 的数字键 1/2/3 分支。
- **执行原理 / 关键分支**：`state != "choice"` 返回 → `story.choose(current, option_id, {"ally_alive": has_ally()})` → **返回空字典就 return**（选到不满足条件的选项时是空操作）→ `achieve("choice_made", {...})` → `drain_story_achievements()` → `apply_rewards(outcome.rewards)` → 有 messages 则 toast「写入旗标：…」→ `advance_story()`。
- **状态与副作用**：写 `story` 旗标/关系/`pending_battle`/`choices`；发成就；可能改玩家数值。
- **调用例子 / 最短调用链**：点「相信砚」→ `choose_story_option("trust_yin") → story.choose → 写 lan_yin_trusted → advance_story → begin_chapter("lan_4_together")`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/achievements.gd`。
- **设计点**：`context` 传 `ally_alive` 让带 `if: {facts: {ally_alive: true}}` 的选项能被正确过滤。

### 69. `func advance_story() -> void`

- **功能与适用状态**：解析下一章或结局。
- **调用方 / 触发入口**：`after_chapter_outcome()`、`choose_story_option()`。
- **执行原理 / 关键分支**：`story.advance(current)` → `if not result.ending.is_empty(): show_ending(result.ending); return` → `if result.next != "": begin_chapter(result.next); return` → 兜底 `show_ending({})`。
- **状态与副作用**：改 state；可能 `resolve_ending()`（有副作用：写 `pending_achievements`、`push_log`、`ending_resolved`）。
- **调用例子 / 最短调用链**：`choose_story_option → advance_story → begin_chapter("lan_5_gate_of_ash")`。
- **相关测试 / 调试办法**：`tests/story.gd`。
- **设计点**：三层 fallback 保证了「既没有 next 也没有 ending」时不会卡住。

### 70. `func show_ending(ending_data: Dictionary) -> void`

- **功能与适用状态**：进入结局页。`state = "ending"`。
- **调用方 / 触发入口**：`advance_story()`。
- **执行原理 / 关键分支**：`state = "ending"` → 收集 `story.ledger(true)` 的 id → `archive.record_echoes(ids)` 得到**新增回响** → 每个新回响 `achieve("echo_written", ...)` → 若 `ending_data` 非空：`archive.record_ending(id)` + `archive.record(true, 0)` + `achieve("ending_seen", {ending_id, kind, route})` → `drain_story_achievements()` → 按 `kind == "tragedy"` 选音效 → 存 `last_ending` → `render_ending()`。
- **状态与副作用**：**写 `user://story.cfg` 两次**（echoes 与 endings）；发多个成就事件。
- **调用例子 / 最短调用链**：`advance_story → show_ending({"id":"lan_complete", ...}) → archive.record_echoes → render_ending`。
- **相关测试 / 调试办法**：`tests/story.gd`、`tests/achievements.gd`；截图 `docs/ending-v0.3.png`。

### 71. `func render_ending() -> void`

- **功能与适用状态**：**结局页重画：只画界面，不做任何结算。**
- **调用方 / 触发入口**：`show_ending()`、`restore_overlay()` 的 `"ending"` 分支。
- **执行原理 / 关键分支**：`state = "ending"` → 取 `last_ending`；为空时用一段默认文案（`{title: "长夜未尽", ...}`）→ 组三个按钮（重走这条线 / 切换角色 / 查看章节图）→ `ui.ending(ending_data, story.ledger(), story.relation_snapshot(), buttons)`。
- **状态与副作用**：只读 + 重建界面。
- **调用例子 / 最短调用链**：结局页 → 开章节图 → 返回 → `restore_overlay → render_ending()（不重复写结局）`。
- **相关测试 / 调试办法**：`tests/overlay.gd`；截图 `docs/ending-chapter-map-v0.4.1.png`、`docs/ending-returned-v0.4.1.png`。
- **设计点**：注释「从结局页开章节图再返回时走这里，因此**不会重复写结局、回响或成就**」。

### 72. `func quit_flow() -> void`

- **功能与适用状态**：测试与调试专用：把当前章节流程干净结束（不写旗标），回到可继续的状态。
- **调用方 / 触发入口**：测试脚本；调试侧栏。
- **执行原理 / 关键分支**：`state in ["quitting", "menu"]` 返回；否则 `state = "menu"`。**只改状态，不重建界面**。
- **状态与副作用**：写 `state`。
- **调用例子 / 最短调用链**：测试里 `game.quit_flow()` → 之后可以重新 `start_run`。
- **相关测试 / 调试办法**：`tests/acts.gd`、`tests/pacing.gd`。

### 73. `func has_ally() -> bool`

- **功能与适用状态**：同行者是否活着。
- **调用方 / 触发入口**：`chapter_facts()`（两次）、`toggle_ally_order()`、`ally_order_text()`、`choose_story_option()` 的 context、`simulate()`、`rest_preview()`、`hurt_ally()`（经 `world.has_ally()`）。
- **执行原理 / 关键分支**：`is_instance_valid(ally) and not ally.dead`。**两个条件都要**（节点可能存在但已死）。
- **状态与副作用**：只读。**O(1)**。
- **调用例子 / 最短调用链**：`chapter_facts → has_ally() → facts.ally_alive`。
- **相关测试 / 调试办法**：`tests/field.gd`、`tests/story.gd`。

---

# F. HUD 文本行与成就上报

### 74. `func toggle_ally_order() -> bool`

- **功能与适用状态**：同伴指令「跟随 ⇄ 守护」。
- **调用方 / 触发入口**：`_unhandled_key_input` 的 `ally_order` 动作（G 键，`state == "playing"`）。
- **执行原理 / 关键分支**：`not has_ally()` 返回 false（**完全空操作，不弹提示不消耗**）；`follow → guard` 时按优先级解析守护点：① 主灯（`beacon.position + (0,52)`）→ ② 最近的次灯（`lamp_chain.nearest_lamp(player.position) + (0,44)`）→ ③ 玩家当前位置；调 `ally.set_order("guard", point)` + toast + 圆环 + 飘字；否则复位为跟随。
- **状态与副作用**：写 `ally_order` / `ally_guard_kind` / `ally_guard_point` / `ally_guard_used`；调 `ally.set_order`；播音效。
- **调用例子 / 最短调用链**：按 G → `toggle_ally_order → ally.set_order("guard", 主灯位置) → HUD 显示「弥：守护 主灯（G 切换指令）」`。
- **相关测试 / 调试办法**：`tests/field.gd`；截图 `docs/ally-guard-v0.3.1.png`。
- **返回值语义**：是否真的切换了（没有同伴时 false）。

### 75. `func guard_label() -> String`

- **功能与适用状态**：守护目标的中文名。
- **调用方 / 触发入口**：`toggle_ally_order()`（toast）、`ally_order_text()`。
- **执行原理 / 关键分支**：`match ally_guard_kind`：`beacon → "主灯"`、`lamp → "最近次灯"`、`point → "原地"`、默认 `"当前位置"`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`toggle_ally_order → ui.toast("弥守在这里：" + guard_label())`。
- **相关测试 / 调试办法**：`tests/field.gd`。

### 76. `func ally_order_text() -> String`

- **功能与适用状态**：HUD 用：同伴指令状态一行。**没有同伴时返回空串**（HUD 不显示这一行）。
- **调用方 / 触发入口**：`field_status_parts()`。
- **执行原理 / 关键分支**：`not has_ally()` → `""`；否则 `"%s：%s（G 切换指令）"`，其中状态是「跟随」或「守护 <目标>」。**键位用 `Keymap.label_for("ally_order")`**。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`field_status_parts → ally_order_text → "弥：跟随（G 切换指令）"`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`（HUD 行长度与段数）。

### 77. `func field_status_text() -> String`

- **功能与适用状态**：HUD 场地行（把分段用「　·　」拼起来）。
- **调用方 / 触发入口**：`hud_layer.gd`。
- **执行原理 / 关键分支**：`"　·　".join(field_status_parts())`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`hud.refresh → world.field_status_text()`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`。

### 78. `func field_status_parts() -> Array[String]`

- **功能与适用状态**：HUD 场地行的**分段**，按紧急程度排序后**只取前 `MAX_FIELD_SEGMENTS`（3）段**。
- **调用方 / 触发入口**：`field_status_text()`。
- **执行原理 / 关键分支**：分三组：`urgent`（涌潮预警 + 祭坛状态）、`actionable`（同伴指令 + 恢复预算）、`ambient`（护佑链 + 灯链 + 誓言钟 + 地图主题）；按 urgent → actionable → ambient 顺序累加，到 3 段就提前 return。
- **状态与副作用**：只读。**O(组件数)**。
- **调用例子 / 最短调用链**：`field_status_text → field_status_parts → ["灰潮将涌 0.8s", "祭坛 62% 受伤×1.5", "次灯 2/3 亮"]`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd` 断言「不超过 3 段且单行高度」。
- **设计点**：注释解释了为什么必须截断——「v0.6.0 一次加了祭坛、护佑、共鸣、涌潮、恢复预算五项」，全拼一行会塞不下。

### 79. `func surge_status_text() -> String`

- **功能与适用状态**：HUD 用：本帧的涌潮阶段。
- **调用方 / 触发入口**：`field_status_parts()`。
- **执行原理 / 关键分支**：`match director.surge.phase`：`warn → "灰潮将涌 %.1fs"`（读 `warn_left`）、`surge → "涌潮 +35%"`、`lull → "退潮"`、其它（`calm`）→ `""`。
- **状态与副作用**：只读 `director.surge` 字典。
- **调用例子 / 最短调用链**：`director.chronicle_tick → surge = curve.surge_state(...) → HUD 下一帧读 surge_status_text()`。
- **相关测试 / 调试办法**：`tests/difficulty.gd`。
- **备注**：`"涌潮 +35%"` 里的 35% 是**硬编码文案**，与 `data/difficulty.json` 的 `surge.budget: 1.35` 是两处独立的数字（改数据后文案不会跟着变）。

### 80. `func kit_text() -> String`

- **功能与适用状态**：HUD 用：角色资源（余温/弩势/灯愿）。
- **调用方 / 触发入口**：`hud_layer.gd`；`kit_resource_text()`。
- **执行原理 / 关键分支**：转发 `kit.text()`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`hud.refresh → world.kit_text() → "余温 62/100"`。
- **相关测试 / 调试办法**：`tests/v040.gd`。

### 81. `func kit_act_note() -> String`

- **功能与适用状态**：HUD 用：本幕的角色资源增益说明。
- **调用方 / 触发入口**：`hud_layer.gd`。
- **执行原理 / 关键分支**：转发 `kit.act_note_text()`（即 `act_note`，由 `set_act_modifier` 写入）。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`apply_act_environment → kit.set_act_modifier(act.kit) → kit_act_note() → "余温积攒更快：贴身点燃后撤开也算数"`。
- **相关测试 / 调试办法**：`tests/v040.gd`。

### 82. `func kit_resource_text() -> String`

- **功能与适用状态**：HUD 用：资源行的**别名**。
- **调用方 / 触发入口**：`hud_layer.gd`。
- **执行原理 / 关键分支**：又转发一次 `kit.text()`（与 `kit_text()` 完全同体）。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：同 `kit_text()`。
- **相关测试 / 调试办法**：`tests/v040.gd`。
- **备注**：注释「界面层按语义取名，避免两处叫法不同」——**两个函数是同一个实现**，属于历史别名。

### 83. `func mechanic_line() -> String`

- **功能与适用状态**：HUD 用：本章机制摘要（常驻一行，不依赖「第一次自动弹过」）。
- **调用方 / 触发入口**：`hud_layer.gd`。
- **执行原理 / 关键分支**：`state in ["menu", "settings", "codex", "credits"]` 时返回 `""`（这些状态不该显示战斗摘要）；否则 `briefing_card_hint()`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`hud.refresh → mechanic_line() → "守灯：先点亮次灯，灯区会迟缓灰潮"`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`（HUD 四行高度）。
- **备注**：白名单里有 `"credits"`，但它不是一个真实 state（见条目 30）。

### 84. `func chapter_facts() -> Dictionary`

- **功能与适用状态**：**章节结束时的事实快照**，供成就条件与 `on_clear` 分支判定。
- **调用方 / 触发入口**：`chapter_cleared()`（两次）、`achieve("chapter_cleared", ...)`。
- **执行原理 / 关键分支**：基础 11 个键（`chapter_id`/`route`/`objective`/`branch`/`beacon_intact`/`blackout_survived`/`ally_survived`/`ally_alive`/`had_ally`/`ally_guard_used`）+ 四组合并：`lamp_chain.facts()` / `oath_bell.facts()` / `altar.facts()` / `map_theme.facts()`（后两者无条件调用，前两者带 `is_instance_valid` 守卫）+ `character_id` + `kit.kit`。**注意 `lamp_chain.facts()` 在同一分支里被调用两次**（判断与取值）。
- **状态与副作用**：只读。**O(事实数)**。
- **调用例子 / 最短调用链**：`chapter_cleared → chapter_facts() → story.finish_chapter(id, context)`。
- **相关测试 / 调试办法**：`tests/acts.gd`（汇总断言，BAL-020 的回归）。
- **设计点**：`altar` 那一组注释是 BAL-020 的记录——「它算得对，但生产代码从不消费……一旦有人写 `altar_used` 的 `on_clear` 条件，它会**静默永不成立**。」

### 85. `func apply_rewards(rewards: Dictionary) -> void`

- **功能与适用状态**：应用一组「键值奖励」（剧情/抉择/结算用）。
- **调用方 / 触发入口**：`chapter_cleared()`、`choose_story_option()`、`begin_chapter()`（变体奖励）。
- **执行原理 / 关键分支**：空字典 return；`match` 6 个键：`hp → player.heal(value)`、`max_hp → max_hp += value; heal(value)`、`damage → player.damage += value`、`gold → inventory.gold += int(value)`、`speed → minf(340, ...)`、`armor → minf(8, ...)`。最后**无条件** `effects.text(player.position, "获得成长", ...)`。
- **状态与副作用**：改玩家/库存；飘字。**注意空字典也会 return 而不飘字**。
- **调用例子 / 最短调用链**：`chapter_cleared → apply_rewards({"gold": 20, "damage": 2}) → 灰色「获得成长」飘字`。
- **相关测试 / 调试办法**：`tests/story.gd`。
- **备注**：与 `rest_system.apply()` / `apply_boon()` 是**三套独立的键值应用实现**——同名的键在三处的行为不完全一致（例如这里没有 `heal_fraction`）。

### 86. `func achieve(event: String, extra: Dictionary = {}) -> Array[String]`

- **功能与适用状态**：统一成就事件上报。
- **调用方 / 触发入口**：约 15 处（`on_enemy_died`、`choose_story_option`、`chapter_cleared`、`show_ending`、`use_skill`、`item_system`、`altar`、`boss.enter_stage`…）。
- **执行原理 / 关键分支**：构造 `context = {"difficulty": director.difficulty, "mode": mode_id()}`，把 `extra` 合并进去；`achievements.record(event, context)`；`report_unlocks(gained)`；返回新解锁的 id 列表。
- **状态与副作用**：**经 `achievements.record` 写 `user://achievements.cfg`**（有变化时）；可能弹 toast 与飘字。
- **调用例子 / 最短调用链**：`on_enemy_died → achieve("enemy_killed", {"enemy_kind": "brute"}) → achievements.record → 可能解锁「灰潮图鉴」`。
- **相关测试 / 调试办法**：`tests/achievements.gd`。

### 87. `func drain_story_achievements() -> void`

- **功能与适用状态**：领取剧情数据声明的成就（`StoryGraph` 只在效果**真正应用时**才入队）。
- **调用方 / 触发入口**：`chapter_cleared()`、`choose_story_option()`、`show_ending()`。
- **执行原理 / 关键分支**：`story.take_achievements()`（**取出并清空队列**）→ 逐个 `achievements.grant(id)`，返回 true 的收进 `gained` → `report_unlocks(gained)`。
- **状态与副作用**：清 `story.pending_achievements`；写成就存档。
- **调用例子 / 最短调用链**：`choose_story_option → drain_story_achievements → achievements.grant("choice_ten")`。
- **相关测试 / 调试办法**：`tests/achievements.gd`、`tests/story.gd`。

### 88. `func report_unlocks(gained: Array) -> void`

- **功能与适用状态**：解锁反馈的统一出口。
- **调用方 / 触发入口**：`achieve()`、`drain_story_achievements()`。
- **执行原理 / 关键分支**：逐个取 `achievements.definition(id)`；`ui.toast("成就解锁：<名字>")`；**只在 `state == "playing"` 时**额外在世界坐标 `(520, 210)` 飘字。
- **状态与副作用**：弹提示（不改任何玩法状态）。
- **调用例子 / 最短调用链**：`achieve → report_unlocks → ui.toast`。
- **相关测试 / 调试办法**：`tests/achievements.gd`。
- **设计点**：注释「解锁反馈保持克制：战斗与章节过场里只给一行 HUD 提示，不做特效爆发、不推进模拟」。另外 `on_achievement_unlocked()` 是空实现，注释说明「避免同一解锁弹两次」。

---

# G. 旧三幕路径与 `resume()`

### 89. `func begin_stage(index: int) -> void`

- **功能与适用状态**：**旧三幕 / 猎场 / 无尽**的换幕入口。`state = "story"`。
- **调用方 / 触发入口**：`start_run()`（非纪事分支）、`choose_story()`、`stage_cleared()`（无尽循环）。
- **执行原理 / 关键分支**：`clear_combat()` → `actors.show()` → `director.reset_stage(index)` → `setup_map_theme(director.current())` → 玩家复位 → `state = "story"` → 音乐 → `archive.remember("<角色>:intro")` → 按 index 选角色台词（0 用 `intro + dialogue[0]`，1 用 `dialogue[1]`，否则固定台词）→ `speaker_lines()` 拆成结构化行 → 追加 `director.current().intro`（把「岚」替换成当前角色名）与 `"目标：" + goal` → `ui.dialogue(名字, lines, resume)`。
- **状态与副作用**：重置导演；写 `archive`；构建对话。
- **调用例子 / 最短调用链**：`start_run("campaign") → begin_stage(0) → ui.dialogue → resume() → state="playing"`。
- **相关测试 / 调试办法**：`tests/smoke.gd`、`tests/expansion.gd`；截图 `docs/campaign-preview.png`。
- **备注**：`director.current().intro.replace("岚", ...)` 是**字符串替换式的角色适配**（旧三幕的文案写的是岚）。

### 90. `func speaker_lines(block: String) -> Array`

- **功能与适用状态**：把「谁：台词」格式的多行文本拆成 `{who, text}` 数组。
- **调用方 / 触发入口**：`begin_stage()`。
- **执行原理 / 关键分支**：逐行 `strip_edges`（跳过空行）；找第一个 `：`；**只有 `cut > 0 and cut <= 6` 且前缀不含「，」「。」「！」时**才判定为说话人，否则整行当旁白。
- **状态与副作用**：无（纯函数，但是实例方法）。
- **调用例子 / 最短调用链**：`begin_stage → speaker_lines("弥：别管我了。\n岚：撤走的人不会知道真相。")`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`。
- **设计点**：注释「避免把'今晚只能选一个：'这类句子误判成说话人」——6 字上限与标点黑名单是两条具体的启发式。

### 91. `func resume() -> void`

- **功能与适用状态**：**从各种「等待玩家确认」的状态回到战斗**。全局唯一的 `playing` 入口之一。
- **调用方 / 触发入口**：`ui.dialogue` / `ui.card` / `ui.briefing` 的回调、暂停菜单「继续」、`show_build` 的「继续守夜」、`choose_upgrade()`、`choose_relic()`、`decline_relic()`。
- **执行原理 / 关键分支**：`if not state in ["story", "paused", "build", "upgrade", "relic"]: return`（**白名单守卫**）→ `if ui.map_open(): return` → `if ui.playing_dialogue(): ui.skip_dialogue(); return` → `if ui.briefing_open(): ui.skip_briefing(); return` → `state = "playing"` → 战斗音乐 → `ui.panel.hide()` → `if player.xp >= player.xp_needed(): level_up()`。
- **状态与副作用**：改 state；播音乐；隐藏面板；可能触发升级。
- **调用例子 / 最短调用链**：`ui.card 结束 → ui.dialogue 结束 → resume() → state = "playing"`。
- **相关测试 / 调试办法**：`tests/runtime.gd`、`tests/acts.gd`。
- **设计点**：三条「先处理遮罩」的分支是**为了「说明还没读完就按继续」不会跳过战斗准备**——注释明确写了这一点。

---

# H. 调试入口

### 92. `func open_debug_overlay() -> void`

- **功能与适用状态**：打开调试侧边栏（F12）。**暂停整棵场景树**。
- **调用方 / 触发入口**：`_unhandled_key_input` 的 `debug_menu` 动作、设置页的「调试侧边栏 · 仅测试」按钮。
- **执行原理 / 关键分支**：`state == "quitting" or debug_overlay` 返回；置 `debug_overlay = true`；`ui.show_debug()`；**`get_tree().paused = true`**（全项目唯一一处）。
- **状态与副作用**：写 `debug_overlay`；暂停场景树。
- **调用例子 / 最短调用链**：按 F12 → `open_debug_overlay → get_tree().paused = true → debug_sidebar 接管输入`。
- **相关测试 / 调试办法**：`tests/debug.gd`；截图 `docs/debug-sidebar-v0.3.1.png`。
- **设计点**：注释「关闭由侧边栏自己做（它是 `PROCESS_MODE_ALWAYS`，暂停时仍能接收 F12/Esc）」——**这是 `get_tree().paused` 可用的前提**。

### 93. `func leave_debug_overlay() -> void`

- **功能与适用状态**：关闭调试遮罩并恢复运行。
- **调用方 / 触发入口**：`debug_sidebar.gd`（侧栏自己调）。
- **执行原理 / 关键分支**：`not debug_overlay` 返回；置 false；`ui.hide_debug()`；`get_tree().paused = false`。**state 从未被改动**，因此关闭后回到打开前的状态。
- **状态与副作用**：恢复场景树运行。
- **调用例子 / 最短调用链**：F12 打开 → 再按 F12 → `leave_debug_overlay → paused = false`。
- **相关测试 / 调试办法**：`tests/debug.gd`。

### 94. `func force_play_state() -> void`

- **功能与适用状态**：调试用：把游戏强制归位到可战斗状态。
- **调用方 / 触发入口**：`debug_director` / `debug_sidebar` 的跳转动作。
- **执行原理 / 关键分支**：`state == "quitting"` 返回；`ui.cancel_transient()`；`state = "playing"`；播战斗音乐；可能触发升级。
- **状态与副作用**：改 state；清理瞬时界面。
- **调用例子 / 最短调用链**：调试侧栏点「进入战斗」→ `force_play_state`。
- **相关测试 / 调试办法**：`tests/debug.gd`。
- **警告**：注释「正常流程不会调用它，避免绕过剧情与结算的状态机」。

### 95. `func clear_combat_enemies() -> void`

- **功能与适用状态**：调试用：**只**清空敌人与弹丸，**保留**灯芯/次灯/同伴等场地对象。
- **调用方 / 触发入口**：调试侧栏。
- **执行原理 / 关键分支**：`enemies.duplicate()` 遍历 → `remove_child` + `queue_free` → `enemies.clear()` → `combat.projectiles.clear()` → `grid.rebuild(enemies)`。
- **状态与副作用**：清敌人容器与空间哈希。
- **调用例子 / 最短调用链**：调试侧栏点「清场」→ `clear_combat_enemies`。
- **相关测试 / 调试办法**：`tests/debug.gd`。
- **对比**：与 `clear_combat()` 的区别是**不动场地对象**——所以调试时不会把守灯章节的灯弄没。

---

# I. 输入与帧循环

### 96. `func _unhandled_key_input(event: InputEvent) -> void`

- **功能与适用状态**：**全部一次性按键的分发中心**。
- **调用方 / 触发入口**：Godot 引擎（未被 UI 消费的输入事件）。
- **执行原理 / 关键分支**：开头守卫 `Engine.is_editor_hint() or not event is InputEventKey or not event.pressed or event.echo` → `debug_menu`（F12/F10）→ **`help`（F1）：必须在「遮罩已打开就返回」之前** → 遮罩/对话守卫 → `briefing`（H，`state in ["playing","paused","intermission"]`）→ `pause`（Esc，切换 playing/paused）→ 数字键 1/2/3（按 state 分派给 upgrade / rest / choice）→ `chapter_map`（M）→ `build`（Tab）→ `state == "playing"` 时的 7 个战斗动作（`item_1`/`item_2`/`ally_order`/`pattern`/三个补给/`dash`/`skill`）。
- **状态与副作用**：取决于命中的分支（见各条目）。
- **调用例子 / 最短调用链**：按空格 → `_unhandled_key_input → is_action_pressed("dash") → player.dash() → 成功则 effects.burst + 音效 + 可能的 dash_burst 爆炸`。
- **相关测试 / 调试办法**：`tests/tutorial.gd`（F1 能开能关）、`tests/runtime.gd`。
- **顺序陷阱**：F1 那段注释记录了原因——「否则教程打开后就再也关不掉了（返回分支会先吃掉这个按键，玩家只能去点关闭按钮）」。

### 97. `func use_skill() -> bool`

- **功能与适用状态**：释放主动技能（E 键）。
- **调用方 / 触发入口**：`_unhandled_key_input` 的 `skill` 动作（`main.gd:1535`）。
- **执行原理 / 关键分支**：`state != "playing" or player.skill_cd > 0 or player.dead` → false（**三重守卫**）；播技能音（-5 dB，音高抖动 0.3，时长 0.8）；`player.skill_cd = player.skill_interval`；`player.attack_pose = 0.3`；`spent = kit.spend_all()`；`combat.cast_skill(self, spent)`；`spent > 0` 时上报 `achieve("kit_spent", {...})`。
- **状态与副作用**：**清空角色资源**；写技能冷却；可能发成就。
- **调用例子 / 最短调用链**：按 E → `use_skill → kit.spend_all() → combat.cast_skill(self, 62.0) → 岚的焚潮`。
- **相关测试 / 调试办法**：`tests/v040.gd`（角色资源循环）。
- **设计点**：`spent == 0` 也能放（只有最小效果）——注释「这让'积攒→消耗'的循环有手感差异」。

### 98. `func _physics_process(dt: float) -> void`

- **功能与适用状态**：**游戏的心跳**（15 行）。固定步长调用。
- **调用方 / 触发入口**：Godot 引擎。
- **执行原理 / 关键分支**：① `if Engine.is_editor_hint(): return`；② `if state == "playing": simulate(dt)`（**唯一的模拟入口**）；③ `animation_frozen = state != "playing"`，遍历 `actors` 子节点，**`if actor is ActorBase:` 类型判断**后调 `set_animation_frozen`；④ `ui.refresh()` / `vision.refresh(self)` / `view.queue_redraw()`。
- **状态与副作用**：见 `simulate()`；另写每个 `ActorBase` 的 `animation.speed_scale`。
- **调用例子 / 最短调用链**：引擎 → `_physics_process → simulate(dt) → player.tick / director.tick / combat.tick …`。
- **相关测试 / 调试办法**：`tests/runtime.gd`、`tests/runtime_freeze.gd`。
- **事故记录**：注释记录了 v0.3.0 的 `actor.animation` 属性探测在守灯章节每帧抛 SCRIPT ERROR，并让本函数提前返回（HUD/视野/重绘全部停摆）。修复走 `ActorBase` 的显式接口。

### 99. `func simulate(dt: float) -> void`

- **功能与适用状态**：**一帧的完整世界推进**（20 步）。只在 `state == "playing"` 时被调用。
- **调用方 / 触发入口**：`_physics_process`（`main.gd:1551`）。
- **执行原理 / 关键分支**：见第 01 章第 7.1 节的 20 步表。关键结构：每几步之后有 `if state != "playing": return` 护栏（死亡/灯芯碎/章节达成都会让状态跳出）。
- **状态与副作用**：几乎所有局内状态。
- **调用例子 / 最短调用链**：引擎 → `_physics_process → simulate(dt) → director.tick → chronicle_tick → spawn_timer <= 0 → return true → spawn_director_batch`。
- **相关测试 / 调试办法**：`tests/runtime.gd`、`tests/perf_probe.gd`。
- **性能备注**：一帧里最贵的两步是 `grid.rebuild(enemies)`（被调用两次）与 `spawner.apply_elite_aura(self)`（有精英时 O(n²) 距离计算）。

---

# J. 出怪与攻击调度

### 100. `func kit_near_controlled() -> void`

- **功能与适用状态**：朔的被动上半句——贴近被迟缓的敌人也积攒灯愿。
- **调用方 / 触发入口**：`simulate()` 第 7 步（`main.gd:1577`）。
- **执行原理 / 关键分支**：非 `vow` 或玩家无效/死亡则 return；用 `near_controlled_timer` 做 **2.5 秒节流**；遍历 `enemies`，找到「未死 + `slow_time > 0` + 距离 ≤ 130」的第一个就 `kit.near_controlled()` + 圆环 + return。
- **状态与副作用**：写 `near_controlled_timer`；经 `kit.near_controlled()` 增 `value`。
- **调用例子 / 最短调用链**：朔站在被冰缓的敌人旁边 2.5 秒 → `kit_near_controlled → kit._gain(1.0)`。
- **相关测试 / 调试办法**：`tests/v040.gd`。
- **备注**：函数用 `get_physics_process_delta_time()` 而不是参数 `dt`（`simulate` 手里就有）。两者相等，但这是可以统一的小瑕疵。注释记录了这段被动「从 v0.4.0 起没有被任何地方调用过」的历史。

### 101. `func damage_beacon(dt: float) -> void`

- **功能与适用状态**：守灯任务里，近战单位贴着灯芯持续造成伤害。
- **调用方 / 触发入口**：`simulate()` 第 16 步（`main.gd:1621`）。
- **执行原理 / 关键分支**：灯芯无效或已碎则 return；遍历 `enemies`，只处理 `kind in MELEE_KINDS`；距离 < `beacon.radius + enemy.radius` 时 `beacon.take_damage(enemy.contact_damage * dt * 0.55)`；首次致伤时 `tutorial_hint("beacon_hurt", ...)`；置 `beacon_damaged = true`；灯芯碎了就 return。
- **状态与副作用**：扣灯芯生命；写 `beacon_damaged`（进 `chapter_facts().beacon_intact`）；可能写 tutorial.cfg。
- **调用例子 / 最短调用链**：爬行者贴住灯芯 → `damage_beacon → beacon.take_damage(9*dt*0.55)`。
- **相关测试 / 调试办法**：`tests/field.gd`。
- **设计点**：`* 0.55` 是刻意的折扣（注释见第 09 章第 3.4 节）。**注意这里用的是 `contact_damage` 而不是 `hit_damage()`**，所以精英光环不作用于灯芯。

### 102. `func enemy_focus(enemy: Node2D) -> Vector2`

- **功能与适用状态**：敌人在守灯任务里的移动焦点。
- **调用方 / 触发入口**：`EnemyBase.tick()`（`enemy_base.gd:91`，作为 `move_to` 的目标）。
- **执行原理 / 关键分支**：纪事 + `kind == "defend"` + 灯芯有效且未碎 + `enemy.kind in MELEE_KINDS` → 返回 `beacon.position`；否则 `player.position`。
- **状态与副作用**：只读。**O(1)**。
- **调用例子 / 最短调用链**：`enemy.tick → move_to(world.enemy_focus(self), speed, dt)`。
- **相关测试 / 调试办法**：`tests/field.gd`。
- **设计点**：注释「远程与支援单位仍然盯着玩家」——所以守灯章节的战术是「近战自己会去找灯，远程必须你去处理」。

### 103. `func can_begin_attack(actor: Node2D) -> bool`

- **功能与适用状态**：**攻击令牌闸门**——限制同时蓄力的敌人数量。
- **调用方 / 触发入口**：全部 8 种敌人的 `tick()`（`charger`/`caster`/`brute`/`bomber`/`sentinel`/`summoner`/`boss`；`chaser` 不攻击）。
- **执行原理 / 关键分支**：① `actor.channel > 0` → 记一次 `ATTACK_BLOCKED_OTHER`（`attack_gate_waited` 去重）并返回 false；② 统计 `phase in ["windup","charge"]` 的其它敌人数量 `count`；③ `admitted = count < director.windup_cap()`；④ 通过时清 `attack_gate_waited`，**不记起手**；⑤ 被挡时按 `attack_gate_waited` 去重记 `ATTACK_BLOCKED_CONCURRENCY`。
- **状态与副作用**：写 `actor.attack_gate_waited`；写 `metrics` 计数。
- **调用例子 / 最短调用链**：`brute.tick → world.can_begin_attack(self) → true → begin_windup(world, 0.9)`。
- **相关测试 / 调试办法**：`tests/warnings.gd`、`tests/metrics.gd`。
- **设计点**：注释明确「这是**攻击调度**约束，不是出怪约束。它单独记在 `attack_*` 里，绝不出现在 `spawn_blocked_*` 中」。以及「**不计起手**：问许可 ≠ 真的起手」（`bomber.gd` 每帧都问一次）。

### 104. `func windup_seconds(base: float) -> float`

- **功能与适用状态**：预警时长的难度缩放 + 公平下限。
- **调用方 / 触发入口**：`EnemyBase.begin_windup()`（`enemy_base.gd:119`，经 `world.has_method("windup_seconds")` **运行时分发**）。
- **执行原理 / 关键分支**：一行——`curve.windup_seconds(base, director.difficulty)`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`enemy.begin_windup(world, 0.7) → world.windup_seconds(0.7) → maxf(0.62, 0.7 * 1.0) = 0.7`。
- **相关测试 / 调试办法**：`tests/difficulty.gd`、`tests/warnings.gd`。
- **备注**：这是一条**纯 grep 会漏掉**的调用链（中间隔了一层 `has_method`），写文档时要注意。

### 105. `func on_surge_warning(warn_left: float) -> void`

- **功能与适用状态**：涌潮预警的响应（v0.6.0）。
- **调用方 / 触发入口**：`director.surge_warning` 信号（`main.gd:206` 连接）。
- **执行原理 / 关键分支**：`state != "playing"` 返回；`ui.toast("灰潮涌上：%.1f 秒后场上压力上升")`；播警告音。
- **状态与副作用**：弹提示（不改玩法状态）。
- **调用例子 / 最短调用链**：`chronicle_tick → surge.phase == "warn" → surge_warning.emit(1.5) → on_surge_warning`。
- **相关测试 / 调试办法**：`tests/difficulty.gd`。
- **设计点**：**「没有预告就不许加压」**是设计红线，这个函数是它的落点。

### 106. `func spawn_enemy(kind: String, elite: bool = false, forced_position: Vector2 = Vector2.INF, hp_scale: float = 1.0, source: String = "director") -> Node2D`

- **功能与适用状态**：**生成一个敌人的唯一入口**。
- **调用方 / 触发入口**：`spawn_director_batch()`、`spawn_elite()`、`spawn_wave()`、`spawn_boss()`、`spawn_duel_target()`、`summoner.tick()`、`boss.tick()`、`altar._emit()`、`oath_bell._fail_toll()`、调试侧栏。
- **执行原理 / 关键分支**：① `enemies.size() >= hard_enemy_cap()` → `source != "debug"` 时记 `SPAWN_BLOCKED_HARD_CAP` 并返回 `null`；② `not ENEMY_SCRIPTS.has(kind)` → 返回 `null`（**静默**）；③ `ENEMY_SCRIPTS[kind].new()`；④ `data.enemies[kind].duplicate()` 并把 `damage` 乘 `director.damage_scale() * director.mission_damage_scale()`；⑤ 贴图两级回退（`asset` → `fallback`）；⑥ `enemy.setup(kind, stats, texture, current().scale * hp_scale() * mission_hp_scale() * hp_scale, elite)`（**HP 在这里乘倍率**）；⑦ 位置：`forced_position` 为 `Vector2.INF` 时用 `spawner.position_for(self, enemy.radius)`；⑧ 连 `died` 信号；⑨ `actors.add_child` + `enemies.append`。
- **状态与副作用**：创建节点并加入容器；写 metrics（硬上限时）。
- **调用例子 / 最短调用链**：`spawn_director_batch("crawler") → spawn_enemy("crawler") → enemy.setup(...) → actors.add_child`。
- **相关测试 / 调试办法**：`tests/field.gd`、`tests/metrics.gd`。
- **返回值为 null 的两种含义**：撞硬上限（**会记 metrics**）与 kind 不认识（**不记**）。调用方要能接受 `null`。

### 107. `func spawn_director_batch(kind: String) -> int`

- **功能与适用状态**：一次出怪机会实际放出几只（v0.6.0 成群入场）。
- **调用方 / 触发入口**：`simulate()` 的出怪分支（`main.gd:1598`）。
- **执行原理 / 关键分支**：`count = spawner.batch_size(self, kind)`；`count <= 1` 时退化成单只；否则取一个锚点 `position_for(self, 20.0)`，用 `spawner.squad_offsets(count, spread)` 得到沿边偏移，逐个 `_edge_offset(anchor, offset)` 生成；**任一只返回 null 就 break**。
- **状态与副作用**：创建多个节点；返回成功数。
- **调用例子 / 最短调用链**：`simulate → spawn_director_batch("crawler") → 4 只从同一条边压上来`。
- **相关测试 / 调试办法**：`tests/metrics.gd`、`tests/pacing.gd`。
- **设计点**：注释解释了为什么不是「多抽几次 `choose_kind`」——那样每只都重新挑边挑种类，「读起来是'同时刷了几只'而不是'一队压上来'」。

### 108. `func _edge_offset(anchor: Vector2, offset: float) -> Vector2`

- **功能与适用状态**：把小队锚点沿**它所在的那条边**平移（私有辅助）。
- **调用方 / 触发入口**：`spawn_director_batch()`（`main.gd:1780`）。
- **执行原理 / 关键分支**：算锚点到四条边的距离，取最小的那条；若是左右边则 `point.y += offset`，否则 `point.x += offset`；最后夹到竞技场内缩 24 像素。
- **状态与副作用**：无（纯函数）。
- **调用例子 / 最短调用链**：`spawn_director_batch → _edge_offset(anchor, -78.0)`。
- **相关测试 / 调试办法**：无专门测试（由 `spawn_director_batch` 间接覆盖）。
- **设计点**：注释「用'离哪条边最近'判定方向，而不是给 `position_for` 的四种构造再加一个返回值：后者要在两处各维护一套边编号，迟早漂移。」

### 109. `func spawn_elite() -> void`

- **功能与适用状态**：生成一名精英。
- **调用方 / 触发入口**：`director.elite_requested` 信号（`main.gd:209` 连接；`chronicle_tick` 里可能连发多次）。
- **执行原理 / 关键分支**：纪事时从 `["runner","brute","caster","sentinel"]` 随机取一种；否则按 `director.index`（0 → `runner`，其他 → `brute`）。`spawn_enemy(kind, true)`；飘字「精英灰影出现」。
- **状态与副作用**：生成节点；飘字。
- **调用例子 / 最短调用链**：`chronicle_tick → elite_spawned = true → for i in range(1+late+...): elite_requested.emit() → spawn_elite()`。
- **相关测试 / 调试办法**：`tests/field.gd`。
- **备注**：精英种类**不包含** `crawler`/`bomber`/`summoner`/`boss`——所以精英永远是「有明确攻击模式」的那四种。

### 110. `func spawn_wave(pool: Array, count: int, text: String) -> void`

- **功能与适用状态**：章节事件「一波指定敌群」。
- **调用方 / 触发入口**：`handle_event()` 的 `"wave"` 分支。
- **执行原理 / 关键分支**：`state != "playing"` 返回；循环 `count` 次，每次检查硬上限；`pool` 为空时回落 `"crawler"`；`spawn_enemy(kind)`（**默认 source = "director"**）；最后 toast + 世界里飘字。
- **状态与副作用**：批量生成。
- **调用例子 / 最短调用链**：`director.event_requested({"kind":"wave","pool":[...],"count":6}) → handle_event → spawn_wave(...)`。
- **相关测试 / 调试办法**：`tests/acts.gd`。
- **备注**：用 `rng.randi_range` 从池子里**有放回**抽取，所以一波里可能出现重复种类。

---

# K. 幕切换与幕间休整

### 111. `func on_act_started(index: int, name: String, brief: String) -> void`

- **功能与适用状态**：`director.act_started` 信号回调（**第一幕也会发**）。
- **调用方 / 触发入口**：`StageDirector._enter_act()`（`stage_director.gd:149`）。
- **执行原理 / 关键分支**：**先** `apply_act_environment()`（场地与预算必须在第一幕就装好）；`if state != "playing" or index == 0: return`（第一幕交给章节卡，不叠提示）；否则 toast + 飘字「第 N 幕 · 名字 —— brief」+ 警告音。
- **状态与副作用**：见 `apply_act_environment()`；弹提示。
- **调用例子 / 最短调用链**：`choose_rest → director.next_act → _enter_act → act_started.emit → on_act_started`。
- **相关测试 / 调试办法**：`tests/acts.gd`；截图 `docs/act-hud-v0.4.1.png`。
- **顺序要点**：`apply_act_environment()` 无条件执行（在第一幕也执行），提示才有 `index == 0` 的守卫。

### 112. `func apply_act_environment() -> void`

- **功能与适用状态**：**幕的场地机关切换**：地图主题、周期落焰、角色资源增益、恢复预算。
- **调用方 / 触发入口**：`on_act_started()`。
- **执行原理 / 关键分支**：取 `act = director.current_act()`；`setup_map_theme({"map": act.map 或 chapter_mission.map})`；`hazard_timer = HAZARD_FIRST`；`kit.set_act_modifier(act.get("kit", {}))`；`metrics.begin_act(director.act_index)`；`reset_act_field(act)`；`recovery.begin_act(curve.recovery_fraction(difficulty), player.max_hp, act_index)`。
- **状态与副作用**：写地图主题、`hazard_timer`、`kit` 幕增益、metrics 分段、`recovery` 容量。
- **调用例子 / 最短调用链**：`on_act_started → apply_act_environment → recovery.begin_act(...)`。
- **相关测试 / 调试办法**：`tests/acts.gd`、`tests/difficulty.gd`。
- **设计点**：注释解释恢复预算为什么放在这里而不是 `begin_chapter`——「`max_hp` 会在幕间休整/升级后变高，只在章节开头算一次会让后面几幕的预算按旧上限缩水」。另外说明「灯芯与次灯是章节级的场上对象，**不在幕间重建**」。

### 113. `func reset_act_field(act: Dictionary) -> void`

- **功能与适用状态**：幕切换时的现场复位。
- **调用方 / 触发入口**：`apply_act_environment()`。
- **执行原理 / 关键分支**：三件事：① `warden = null`（清上一幕的守卫引用）；② `act.kind == "duel"` 且当前决斗目标无效/已死 → `spawn_duel_target()`；③ 灯芯存在则 `beacon.hp = beacon.max_hp`。
- **状态与副作用**：写 `warden`；可能创建决斗目标；恢复灯芯。
- **调用例子 / 最短调用链**：`apply_act_environment → reset_act_field → spawn_duel_target()`。
- **相关测试 / 调试办法**：`tests/acts.gd`。
- **设计点**：注释列了「三件事必须做，否则后面几幕会卡住或变成'已经赢过一遍'」，尤其②——「目标可能在前面几幕就被打死了，决斗幕必须重新立一个，否则 `objective_met()` 永远等不到 `target_down`」。

### 114. `func spawn_duel_target() -> void`

- **功能与适用状态**：重新立一个决斗目标。
- **调用方 / 触发入口**：`setup_mission_actors()`、`reset_act_field()`。
- **执行原理 / 关键分支**：取 `chapter_mission.target`，空则 return；`duel_target = spawn_enemy(target.kind（默认 "brute"）, true, Vector2.INF, target.hp_scale（默认 2.0）)`；生成失败 return；若誓言钟有效则 `oath_bell.bind_target(duel_target)`；`duel_target.contact_damage *= 1.1`；飘字目标名。
- **状态与副作用**：写 `duel_target`；调 `oath_bell.bind_target`；改目标伤害。
- **调用例子 / 最短调用链**：`setup_mission_actors → spawn_duel_target → oath_bell.bind_target(target)`。
- **相关测试 / 调试办法**：`tests/acts.gd`、`tests/field.gd`。
- **备注**：目标**恒为精英**（第二个参数 `true`），HP 由 `target.hp_scale` 放大（数据里见过 17.04 这种大值）。

### 115. `func on_act_finished(index: int, name: String) -> void`

- **功能与适用状态**：**非终幕达成** → 插入幕间休整三选一。`state = "rest"`。
- **调用方 / 触发入口**：`director.act_finished` 信号（`stage_director.gd:170`）。
- **执行原理与关键分支**：`state != "playing"` 返回 → `state = "rest"` → 音乐与音效 → `rest_offers = rests.roll(data.rests, rng, data.rests.offers（默认 3）)` → `ui.display(...)` → 若有 `act.after` / `act.after_if` 则用 `ui.section` + `ui.speaker_line` 显示「这一幕改变了什么（可直接跳过）」→ `ui.section("选一项带进下一幕")` + 每个 offer 一个按钮（文本含 `rest_preview`）+ 「什么都不要」。
- **状态与副作用**：改 state；写 `rest_offers`；重建面板。
- **调用例子 / 最短调用链**：`finish_act → act_finished.emit → on_act_finished → state = "rest"`。
- **相关测试 / 调试办法**：`tests/acts.gd`；截图 `docs/rest-panel-v0.4.1.png`。
- **设计点**：`act_after_lines` / `act_after_variants` 是**只读**的（不写旗标、不改关系），所以不可能影响九种结局的可达性（`tests/acts.gd` 断言这一点）。

### 116. `func act_after_lines(index: int) -> Array`

- **功能与适用状态**：取某一幕「打完之后」的剧情节拍。
- **调用方 / 触发入口**：`on_act_finished()`、`chapter_cleared()`。
- **执行原理 / 关键分支**：取 `director.acts()`；index 越界返回 `[]`；收集 `acts[index].after` 里的字典项。
- **状态与副作用**：只读。**O(after 行数)**。
- **调用例子 / 最短调用链**：`on_act_finished → act_after_lines(index) → ui.speaker_line(...)`。
- **相关测试 / 调试办法**：`tests/acts.gd`。
- **设计点**：注释「只读数据，不写旗标、不改关系，因此不可能影响九种结局的可达性」。

### 117. `func act_after_variants(index: int) -> Array`

- **功能与适用状态**：幕间节拍的**条件变体**（只有做过对应抉择的玩家才读到）。
- **调用方 / 触发入口**：`on_act_finished()`、`chapter_cleared()`。
- **执行原理 / 关键分支**：遍历 `acts[index].after_if`，`story.test(variant.if)` 为真则把 `lines_add` 里的字典项加入结果。
- **状态与副作用**：只读（`story.test` 无副作用）。
- **调用例子 / 最短调用链**：`on_act_finished → act_after_variants(index) → 条件成立才追加台词`。
- **相关测试 / 调试办法**：`tests/acts.gd`。
- **注意**：它读的是**当前**旗标状态，而 `chapter_cleared()` 里也是在结算前调用——所以顺序会影响读到的旗标。

### 118. `func rest_preview(offer: Dictionary) -> String`

- **功能与适用状态**：休整选项的「当前 → 之后」预览。
- **调用方 / 触发入口**：`on_act_finished()`（按钮文本）。
- **执行原理 / 关键分支**：遍历 `offer.effects`，9 个分支：`heal_fraction`（**特殊**：先算 `min(max_hp*v, max_hp-hp)`，再夹到 `recovery.remaining()`）、`max_hp`、`damage`、`speed`（夹 340）、`armor`（夹 8）、`gold`、`resource_max`、`supply`、`ally_heal_fraction`。用「　」全角空格拼接。
- **状态与副作用**：只读（**注意它调用 `recovery.remaining()` 但不消耗**）。
- **调用例子 / 最短调用链**：`on_act_finished → rest_preview(offer) → "生命 40 → 52　伤害 18 → 24"`。
- **相关测试 / 调试办法**：`tests/acts.gd`。
- **设计点**：`heal_fraction` 的注释——「预览必须反映恢复预算：否则玩家会看到'生命 40 → 90'却只回了 12 点，那是**界面在骗人**，比不给预览更糟。」

### 119. `func choose_rest(index: int) -> void`

- **功能与适用状态**：选择休整（`index < 0` 表示放弃），然后进入下一幕或结算本章。
- **调用方 / 触发入口**：休整面板按钮 + `_unhandled_key_input` 的数字键分支。
- **执行原理 / 关键分支**：`state != "rest"` 返回；index 有效则 `rests.apply(self, offer, data.rests)` 得到说明，否则「放弃休整」；清 `rest_offers`；播音效 + toast；`state = "playing"`；**`ui.panel.hide()`**；`if not director.next_act(): if director.phase == "done": return; chronicle_failed("章节异常", ...)`。
- **状态与副作用**：应用效果；改 state；隐藏面板；推进幕。
- **调用例子 / 最短调用链**：点第 2 项 → `choose_rest(1) → rests.apply → state="playing" → director.next_act()`。
- **相关测试 / 调试办法**：`tests/acts.gd`（**第 2b 节专门测这条**）。
- **事故记录**：注释记录了 v0.5.0 的实机 bug——「面板还停在第 1 幕的幕间节拍上，而 HUD 已经在跑第 2 幕（15/285 秒）」，原因是离开休整态没收起面板，于是它变成「看得见、点不动、按键也没反应」的死界面。

---

# L. 章节事件、Boss、死亡

### 120. `func tick_mission_hazard(dt: float) -> void`

- **功能与适用状态**：章节场地事件 `hazard == "ashfall"` 的周期落焰。
- **调用方 / 触发入口**：`simulate()` 第 18 步（`main.gd:1655`）。
- **执行原理 / 关键分支**：`hazard != "ashfall"` 返回；`hazard_timer -= dt`；未到点或已有 6 个落焰则返回；重置 `HAZARD_INTERVAL = 8.0`；往 `encounters.hazards` 追加一个 `{p: 玩家位置 ± (150,120), radius: 72, delay: 1.5}`；播警告音。
- **状态与副作用**：写 `hazard_timer`；追加落焰（由 `encounters.tick` 结算）。
- **调用例子 / 最短调用链**：`simulate → tick_mission_hazard → encounters.hazards.append(...) → 1.5 秒后 explode`。
- **相关测试 / 调试办法**：`tests/field.gd`、`tests/acts.gd`。
- **设计点**：落点以**玩家当前位置**为中心随机散布，所以落焰是「跟着你走」的——不能原地不动。

### 121. `func handle_event(event: Dictionary) -> void`

- **功能与适用状态**：章节事件总入口：`wave` / `blackout` / `hazard` / `ember` / `shout`。
- **调用方 / 触发入口**：`director.event_requested` 信号（`stage_director.gd:281`）。
- **执行原理 / 关键分支**：`state != "playing"` 返回；`match kind`：`wave → spawn_wave(pool, count, text)`；`blackout → blackout = maxf(blackout, duration); blackout_used = true` + toast + 音效；`hazard →` 最多 6 个 `{p: 玩家位置 ± (140,110), radius: 72, delay: 1.3}`；`ember →` 最多 24 个补给拾取物；默认 `shout →` 只 toast。
- **状态与副作用**：取决于分支（生成敌人/落焰/补给、改 `blackout`）。
- **调用例子 / 最短调用链**：`chronicle_tick → event_requested.emit({"at":42,"kind":"shout","text":"..."}) → handle_event → ui.toast`。
- **相关测试 / 调试办法**：`tests/acts.gd`。
- **注意**：`blackout_used` 是一个**只增不减**的事实位，会进 `chapter_facts().blackout_survived`，影响成就与结局分支。

### 122. `func spawn_boss() -> void`

- **功能与适用状态**：生成守卫（旧三幕的 Boss / 纪事的幕守卫）。
- **调用方 / 触发入口**：`director.boss_requested` 信号。
- **执行原理 / 关键分支**：默认 `kind = "boss"`、`label = "守卫降临 · 清除全部威胁"`、`hp_scale` 按 `director.index` 取 0.75/1.0/1.25；纪事时 kind 改取 `current_act().warden_kind`（回落 `chapter_mission.warden_kind`），label 用 `warden_name`，`hp_scale = director.act_value("warden_hp", chapter_mission.warden_hp, 1.0)`；`warden = spawn_enemy(...)`；生成成功时：**仅旧三幕**再乘一次 `hp_scale`（避免纪事的 index 恒 0 导致守卫被静默削弱 25%）；播音效 + 圆环 + 飘字 + toast。
- **状态与副作用**：写 `warden`；改 `warden.max_hp`/`hp`（仅旧三幕）。
- **调用例子 / 最短调用链**：`objective_met 且 has_warden → boss_active = true → boss_requested.emit → spawn_boss`。
- **相关测试 / 调试办法**：`tests/acts.gd`、`tests/ttk.gd`（Boss TTK）。
- **设计点**：注释「旧三幕按幕序号给 boss 加减耐久；长夜纪事的 `index` 恒为 0，若沿用这条分支，**终章守卫会被静默削弱 25%**。」

### 123. `func apply_character_upgrade(effects: Dictionary) -> void`

- **功能与适用状态**：把角色专属升级的 `effects` 写回角色循环参数（**数据驱动**）。
- **调用方 / 触发入口**：`choose_upgrade()`（`main.gd:2159`）。
- **执行原理 / 关键分支**：空字典 return；`match` 7 个键：`resource_max`（`maxf(1.0, ...)`）、`kit_decay`（`maxf(1.0, decay + v)`）、`gain_interval`（`maxf(0.8, ...)`）、`long_range`（`maxf(120, ...)`）、`mark_bonus`（加法）、`skill_power`（加法）、`shield_per_vow`（`int()` 赋值）；未知键 `_: pass`（**静默忽略**）。
- **状态与副作用**：写 `kit.resource_max` / `kit.params` 的若干键 / `player.skill_power` / `player.shield_per_vow`。
- **调用例子 / 最短调用链**：选「炉心余温」→ `apply_character_upgrade({"resource_max": 25, "kit_decay": -1.0}) → kit.resource_max += 25，decay 从 4.0 降到 3.0`。
- **相关测试 / 调试办法**：`tests/v040.gd`（断言角色专属升级声明了结构化效果）。
- **对比**：普通升级走 `player.apply_upgrade(id)`（**id 驱动**），角色专属走这里（**数据驱动**）——见第 10 章第 5.3 节。

### 124. `func on_enemy_died(enemy: Node2D) -> void`

- **功能与适用状态**：敌人死亡的信号回调（**全项目最热的回调之一**）。
- **调用方 / 触发入口**：`ActorBase.died` 信号（`spawn_enemy` 里连接，`main.gd:1761`）。
- **执行原理 / 关键分支**：11 步：① `inventory.on_kill`（灰币 + 掉补给）；② `achieve("enemy_killed", {enemy_kind})`；③ 精英额外 `achieve("elite_killed", ...)`；④ 猎场模式经验 ×2；⑤ 击杀音；⑥ `effects.note_kill`（**只累加**，合并反馈由 EffectsSystem 按窗口播）；⑦ `kills += 1` + `director.kills += 1`；⑧ `kit.on_kill`；⑨ 死亡爆散粒子；⑩ 掉结晶（**上限 180**，满了就合并进 `gems[0]`）；⑪ 从 `enemies` 移除 + `queue_free`；⑫ 处理决斗目标/守卫/Boss 三种身份。
- **状态与副作用**：大量（见上）。
- **调用例子 / 最短调用链**：`combat.hurt_enemy → enemy.take_damage → died.emit → on_enemy_died → gems.append`。
- **相关测试 / 调试办法**：`tests/field.gd`、`tests/achievements.gd`、`tests/metrics.gd`。
- **性能备注**：注释记录了结晶上限的必要性——「上限时合并到现有结晶，保留经验总量」，防止后期怪潮把容器撑爆。另外 `note_kill` 的合并也是为性能（「后期一次涌潮能同时死十几只，逐个播完整死亡特效既糊又卡」）。

### 125. `func on_player_died(_actor: Node2D) -> void`

- **功能与适用状态**：玩家死亡的信号回调。
- **调用方 / 触发入口**：`Player.died` 信号（`create_player` 里连接，`main.gd:327`）。
- **执行原理 / 关键分支**：纪事 → `chronicle_failed("火种暂熄", "岚的断链、砚的名单、朔的灯，都停在这一章。")`；否则 `finish(false)`。
- **状态与副作用**：见两个被调用者。
- **调用例子 / 最短调用链**：`player.take_damage → hp <= 0 → died.emit → on_player_died → chronicle_failed`。
- **相关测试 / 调试办法**：`tests/runtime.gd`、`tests/acts.gd`。
- **备注**：失败文案里出现了「岚/砚/朔」三个名字，**没有做角色适配**（其他地方的 `outro` 会做 `replace("岚", 当前角色名)`）。这是一处文案不一致。

### 126. `func stage_cleared() -> void`

- **功能与适用状态**：**旧三幕的过幕**处理（Boss 被打死时调用）。
- **调用方 / 触发入口**：`on_enemy_died()`（`enemy.kind == "boss"` 时）。
- **执行原理 / 关键分支**：`achieve("stage_cleared")` → `archive.remember("<角色>:<幕 id>")` → **无尽模式且是最后一幕** → `director.cycle += 1` + `achieve("endless_cycle")` + `archive.record(false, cycle+1)` + `player.heal(45)` + `begin_stage(0)`（循环）→ **是最后一幕** → `finish(true)` → 否则 `state = "intermission"` + 收散落经验 + `ui.display("灯火重燃", ...)` + 三个按钮（守护故城 / 追索真相 / 拜访行商）。
- **状态与副作用**：改 state；写 `archive`；改 `director.cycle`；`player.heal`。
- **调用例子 / 最短调用链**：`最后一幕 Boss 死亡 → on_enemy_died → stage_cleared → finish(true)`。
- **相关测试 / 调试办法**：`tests/smoke.gd`、`tests/expansion.gd`。
- **备注**：`show_shop()` 的返回按钮**也绑定 `stage_cleared`**（`main.gd:2265`）——所以从商店返回会重新播一遍过幕界面（不重复结算，因为 `achieve`/`archive.remember` 是幂等的，但 `player.heal(45)` 会**再执行一次**）。

### 127. `func choose_story(choice: String) -> void`

- **功能与适用状态**：旧三幕的幕间抉择（守护故城 / 追索真相）。
- **调用方 / 触发入口**：`ui.button(..., choose_story.bind("protect"))` 与 `bind("seek")`。
- **执行原理 / 关键分支**：`state != "intermission"` 返回；`choices.append(choice)`；`protect → player.heal(45)`，否则 `player.damage += 8`；`begin_stage(director.index + 1)`。
- **状态与副作用**：写 `choices`；改玩家数值；进入下一幕。
- **调用例子 / 最短调用链**：点「追索真相」→ `choose_story("seek") → player.damage += 8 → begin_stage(1)`。
- **相关测试 / 调试办法**：`tests/smoke.gd`、`tests/expansion.gd`。
- **备注**：`choices` 数组在这里被写入，但**没有其他地方读它**（纪事用的是 `story.choices`）。属于历史遗留。

---

# M. 升级、结算页、退出

### 128. `func level_up() -> void`

- **功能与适用状态**：升级：抽三选一并打开面板。
- **调用方 / 触发入口**：`resume()`、`simulate()` 末尾、`force_play_state()`。
- **执行原理 / 关键分支**：`player.xp -= player.xp_needed()`；`player.level += 1`；升级音；`upgrades.roll(data.upgrades, player, rng, character_id())`；`reopen_upgrade()`。
- **状态与副作用**：改经验与等级；写 `upgrades.offers`；改 state（经 `reopen_upgrade`）。
- **调用例子 / 最短调用链**：`simulate 末尾 if player.xp >= player.xp_needed() → level_up → upgrades.roll → reopen_upgrade`。
- **相关测试 / 调试办法**：`tests/expansion.gd`、`tests/v040.gd`。
- **注意**：**一次只升一级**。多级同时满足时由下一帧/下次 `resume()` 继续处理。

### 129. `func reopen_upgrade() -> void`

- **功能与适用状态**：升级面板的（重）画。`state = "upgrade"`。
- **调用方 / 触发入口**：`level_up()`、`restore_overlay()` 的 `"upgrade"` 分支。
- **执行原理 / 关键分支**：`state = "upgrade"` → `ui.display("余烬觉醒 · Lv.N", ...)` → 遍历 `upgrades.offers`，每项用 `Sheet.upgrade_preview(self, offer)` 生成预览并 `ui.button(...)`。
- **状态与副作用**：改 state；重建面板。**不重新抽卡**。
- **调用例子 / 最短调用链**：升级 → `reopen_upgrade` → 玩家开章节图再返回 → `restore_overlay → reopen_upgrade()`（**同样是那三个选项**）。
- **相关测试 / 调试办法**：`tests/overlay.gd`；截图 `docs/upgrade-preview.png`。
- **设计点**：注释明确「重画不会重新抽卡，也不会改变玩家看到的三选一」。

### 130. `func choose_upgrade(index: int) -> void`

- **功能与适用状态**：选择一项升级。
- **调用方 / 触发入口**：升级面板按钮 + `_unhandled_key_input` 的数字键分支。
- **执行原理 / 关键分支**：`state != "upgrade" or index 越界` 返回；`player.apply_upgrade(offer.id)`（**真实效果**）；`apply_character_upgrade(offer.get("effects", {}))`（角色专属）；`resume()`。
- **状态与副作用**：改玩家/角色循环数值；改 state。
- **调用例子 / 最短调用链**：按 1 → `choose_upgrade(0) → player.apply_upgrade("damage") → resume()`。
- **相关测试 / 调试办法**：`tests/expansion.gd`、`tests/v040.gd`。
- **维护提醒**：数值改动要同时改 `data/upgrades.json` / `player.apply_upgrade` / `upgrade_system.eligible` / `character_sheet.upgrade_preview` **四处**（见第 10 章第 5.3 节）。

### 131. `func finish(won: bool) -> void`

- **功能与适用状态**：旧三幕的最终结算（胜利/失败）。
- **调用方 / 触发入口**：`on_player_died()`（非纪事）、`stage_cleared()`（最后一幕）。
- **执行原理 / 关键分支**：`state in ["won","lost","ending"]` 返回；赢了 `achieve("run_won")`；`archive.record(won, 无尽时 cycle+1 否则 0)`；音乐与音效；拼结算文本（赢时用 `current().outro` 并做角色名替换 + 角色 `ending`）；写 `last_result*`；`render_result()`。
- **状态与副作用**：**写 `user://story.cfg`**；发成就；改 state。
- **调用例子 / 最短调用链**：`stage_cleared → finish(true) → archive.record(true, 0) → render_result`。
- **相关测试 / 调试办法**：`tests/smoke.gd`、`tests/achievements.gd`。

### 132. `func render_result() -> void`

- **功能与适用状态**：结算/失败页重画：**只画界面，不再结算**。
- **调用方 / 触发入口**：`finish()`、`chronicle_failed()`、`restore_overlay()` 的 `"lost"/"won"` 分支。
- **执行原理 / 关键分支**：`state = "won" if last_result == "won" else "lost"` → `ui.display(last_result_title, last_result_text)` → `ui.label("战斗 %d 秒 · 等级 %d · 击败 %d")` → 按 `last_result` 组按钮：`chronicle_lost` 给三个（重燃本章 / 章节图 / 返回标题），否则两个（重新守夜 / 返回标题）→ `ui.action_row(actions, actions.size())`。
- **状态与副作用**：改 state；重建界面。
- **调用例子 / 最短调用链**：失败 → `chronicle_failed → render_result → ui.action_row`。
- **相关测试 / 调试办法**：`tests/overlay.gd`。
- **设计点**：注释「行动按钮固定在页脚，与结局页一致：正文长度不该决定按钮在不在第一屏」。

### 133. `func request_quit() -> void`

- **功能与适用状态**：退出游戏（**唯一**的退出路径）。
- **调用方 / 触发入口**：设置页「退出游戏」按钮、`_notification` 的窗口关闭请求。
- **执行原理 / 关键分支**：`state == "quitting"` 返回；`state = "quitting"`；`ui.panel.hide()`；`audio.shutdown()` + `queue_free()` + `audio = null`；**`await get_tree().create_timer(0.3).timeout`**；`get_tree().quit()`。
- **状态与副作用**：释放音频；0.3 秒后退出进程。
- **调用例子 / 最短调用链**：点「退出游戏」→ `request_quit → audio.shutdown → await 0.3s → get_tree().quit()`。
- **相关测试 / 调试办法**：`tests/quit_smoke.gd`（专门测这条 `await` 路径）。
- **设计点**：注释「音频混音线程释放播放资源后再退出，避免同步退出残留资源」。另外 `_ready` 里 `auto_accept_quit = false` 是这条路径能生效的前提。

### 134. `func _notification(what: int) -> void`

- **功能与适用状态**：引擎通知回调。
- **调用方 / 触发入口**：Godot 引擎。
- **执行原理 / 关键分支**：只处理 `NOTIFICATION_WM_CLOSE_REQUEST`（点窗口关闭按钮）且非编辑器提示时 → `request_quit()`。
- **状态与副作用**：见 `request_quit()`。
- **调用例子 / 最短调用链**：点窗口红叉 → `_notification(WM_CLOSE_REQUEST) → request_quit`。
- **相关测试 / 调试办法**：`tests/quit_smoke.gd`。

### 135. `func on_achievement_unlocked(_definition: Dictionary) -> void`

- **功能与适用状态**：`AchievementSystem.unlocked` 信号的**空实现**。
- **调用方 / 触发入口**：`achievements.unlocked` 信号（`_ready()` 里连接，`main.gd:192`）。
- **执行原理 / 关键分支**：函数体是 `pass`。
- **状态与副作用**：无。
- **调用例子 / 最短调用链**：无实际效果。
- **相关测试 / 调试办法**：无专门测试。
- **设计点**：注释「反馈统一由 `report_unlocks` 输出，**避免同一解锁弹两次**」——所以这个连接是刻意保留的空壳，而不是遗漏。

---

# N. 遗物、商店、查询接口、编辑器预览

### 136. `func show_relics() -> void`

- **功能与适用状态**：遗物三选一面板。`state = "relic"`。
- **调用方 / 触发入口**：`RunInventory.tick()` 里拾取宝箱时（`run_inventory.gd:93`）。
- **执行原理 / 关键分支**：`state = "relic"` → `inventory.roll(data.relics, rng, player)` → `ui.display("封存遗物", ...)` → 每个 offer 一个按钮（`choose_relic.bind(id)`）→ 「留下遗物 · 回复20生命」按钮（`decline_relic`）。
- **状态与副作用**：写 `inventory.offers`；改 state。
- **调用例子 / 最短调用链**：开宝箱 → `show_relics → ui.button → choose_relic(id)`。
- **相关测试 / 调试办法**：`tests/expansion.gd`；截图 `docs/relics-v0.2.png`。

### 137. `func choose_relic(id: String) -> void`

- **功能与适用状态**：选择一件遗物。
- **调用方 / 触发入口**：遗物面板按钮。
- **执行原理 / 关键分支**：`state != "relic"` 或 `id` 不在 `inventory.offers` 里则返回（用 `Array.any()` + lambda 判断）；`inventory.acquire(id, player)`；升级音；`resume()`。
- **状态与副作用**：改玩家数值（遗物效果）；写 `inventory.relics`。
- **调用例子 / 最短调用链**：选「归魂牙」→ `choose_relic("fang") → inventory.acquire → player.kill_heal += 2; player.max_hp -= 10`。
- **相关测试 / 调试办法**：`tests/expansion.gd`。
- **注意**：`acquire` 返回 false（已拥有）时**不会报错**，仍然会 `resume()`。

### 138. `func decline_relic() -> void`

- **功能与适用状态**：放弃遗物换 20 点生命。
- **调用方 / 触发入口**：遗物面板的「留下遗物 · 回复20生命」按钮。
- **执行原理 / 关键分支**：`state != "relic"` 返回；`player.heal(20)`；`resume()`。
- **状态与副作用**：**经恢复预算**回血。
- **调用例子 / 最短调用链**：点「留下遗物」→ `decline_relic → player.heal(20) → resume`。
- **相关测试 / 调试办法**：`tests/expansion.gd`。

### 139. `func show_build() -> void`

- **功能与适用状态**：角色状态 · 因果账本（Tab）。`state = "build"`。
- **调用方 / 触发入口**：`_unhandled_key_input` 的 `build` 动作、暂停菜单按钮。
- **执行原理 / 关键分支**：记住 `previous = state`；`state = "build"`；`Sheet.sheet_text(self)` 生成角色数值表；纪事时追加本章任务 / 本章变化 / 因果账本（旗标列表）/ 回响与结局计数；`ui.display(...)` 的说明行**全部键位来自 `Keymap.label_for`**；`ui.document(detail)`；「继续守夜」按钮；**仅当 `previous == "paused"`** 再加「返回标题」。
- **状态与副作用**：改 state；重建面板。
- **调用例子 / 最短调用链**：按 Tab → `show_build → Sheet.sheet_text → ui.document`。
- **相关测试 / 调试办法**：`tests/overlay.gd`；截图 `docs/battle-hud-v0.3.png`。
- **设计点**：`previous == "paused"` 的条件保证「从战斗直接按 Tab」不会出现「返回标题」按钮（避免误触）。

### 140. `func show_shop() -> void`

- **功能与适用状态**：行商 · 灰币补给。`state = "shop"`。
- **调用方 / 触发入口**：过幕界面的「拜访行商」按钮、`restore_overlay()` 的 `"shop"` 分支、`buy_item()` / `buy_supply()` 的重画。
- **执行原理 / 关键分支**：`state = "shop"`；`ui.display(..., "持有%d灰币；每类每幕限购一次，携带上限3")`；三类补给各一个按钮，**用 `"%d:%d:%s" % [cycle, index, id]` 作为限购键**，已买过就不显示；`items.purchasable()` 的道具各一个按钮；「返回幕间抉择」按钮（绑定 `stage_cleared`）。
- **状态与副作用**：读 `shop_stock`；改 state；重建面板。
- **调用例子 / 最短调用链**：过幕 → 点行商 → `show_shop → buy_supply("heal") → show_shop（重画）`。
- **相关测试 / 调试办法**：`tests/expansion.gd`。
- **注意**：`ui.button("返回幕间抉择", stage_cleared)` 会**重跑 `stage_cleared()`**（见条目 126 的备注）。

### 141. `func buy_item(id: String) -> void`

- **功能与适用状态**：购买主动道具。
- **调用方 / 触发入口**：商店的道具按钮。
- **执行原理 / 关键分支**：`state != "shop"` 返回；`items.definition(id)` 为空 / 已拥有 / 灰币不足 → 返回；扣钱；`items.grant(id)`；toast「获得道具：X（Y 使用）」；`show_shop()` 重画。
- **状态与副作用**：扣灰币；写 `items.owned` 与槽位。
- **调用例子 / 最短调用链**：买守夜灯标 → `buy_item("ward_flare") → gold -= 30 → items.grant → show_shop`。
- **相关测试 / 调试办法**：`tests/expansion.gd`。

### 142. `func buy_supply(id: String) -> void`

- **功能与适用状态**：购买一类补给（12 灰币）。
- **调用方 / 触发入口**：商店的补给按钮。
- **执行原理 / 关键分支**：`state != "shop" or gold < 12 or supplies[id] >= 3` 返回；限购键已存在则返回；扣 12；`supplies[id] += 1`；`shop_stock[key] = true`；`show_shop()`。
- **状态与副作用**：扣灰币；写补给与 `shop_stock`。
- **调用例子 / 最短调用链**：买回复药 → `buy_supply("heal") → gold -= 12 → supplies.heal += 1`。
- **相关测试 / 调试办法**：`tests/expansion.gd`。
- **设计点**：限购键含 `director.cycle` 与 `director.index`，所以**每一幕可以各买一次**（旧三幕）。

### 143. `func aim_position() -> Vector2`

- **功能与适用状态**：**制导目标的唯一读取点**（鼠标或测试注入）。
- **调用方 / 触发入口**：`CombatSystem.fire()`、`CombatSystem.guide()`、`ItemSystem` 的炸弹落点、`arena_view` 的光标绘制。
- **执行原理 / 关键分支**：`get_global_mouse_position().clamp(ARENA.position, ARENA.end)` —— **除非** `aim_override != Vector2.INF`，那就返回 `aim_override`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：复杂难度下移动鼠标 → `combat.fire → world.aim_position() → 光标位置`。
- **相关测试 / 调试办法**：`tests/v040.gd`、`tests/ttk.gd`（用 `aim_override` 做确定性射击）。
- **设计点**：注释「测试注入坐标与运行时鼠标读取**共用一条制导路径**」——这是本项目「不给测试开后门，而是给生产代码加可注入入口」的典范。

### 144. `func objective_line() -> String`

- **功能与适用状态**：HUD 用的一行目标描述（章节任务与旧三幕共用）。
- **调用方 / 触发入口**：`hud_layer.gd`。
- **执行原理 / 关键分支**：纪事 → `"%s · %s" % [director.objective_text(), director.progress_text()]`；旧三幕 → `boss_active` 时「击败本幕守卫」，否则「时间 X/Y 秒 · 击败 A/B」。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`hud.refresh → objective_line() → "守灯：守住灯芯 300 秒 · 167/300 秒 · 击杀 12"`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`（断言不出现「/0」）。
- **备注**：旧三幕那一支**没有走 `needs_kills()` 判断**（虽然 `director.progress_text()` 走了）——两处口径不完全一致。

### 145. `func objective_note() -> String`

- **功能与适用状态**：HUD 用：本章变化说明。
- **调用方 / 触发入口**：`hud_layer.gd`。
- **执行原理 / 关键分支**：非纪事返回 `""`；否则 `chapter_mission.objective_note`。
- **状态与副作用**：只读。
- **调用例子 / 最短调用链**：`hud.refresh → objective_note() → "砚的弩压住钟声 / 打断更省力"`。
- **相关测试 / 调试办法**：`tests/dialogue_ui.gd`。

### 146. `func _draw() -> void`

- **功能与适用状态**：**只在编辑器里画静态预览**。
- **调用方 / 触发入口**：Godot 引擎（需要重绘时）；`_ready()` 的编辑器分支里 `queue_redraw()` 触发。
- **执行原理 / 关键分支**：`if not Engine.is_editor_hint(): return`（**反向守卫**）→ 画底色 `0c141e` → 有 `floor.png` 则 `draw_texture_rect` 到 `ARENA`（透明度 0.7），否则纯色矩形 → 按固定的 5 个坐标画 player/crawler/runner/brute/boss（存在才画）→ 画竞技场边框 → `draw_string` 一行标题「余烬守夜人 / 长夜纪事章节图 / F5 开始」。
- **状态与副作用**：**无**——注释「独立静态预览，不运行系统，不修改资源，不创建战斗节点」。
- **调用例子 / 最短调用链**：编辑器打开 `scenes/main.tscn` → 顶部切 2D → `_draw()`。
- **相关测试 / 调试办法**：`AGENTS.md` 的产品约束「编辑器打开主场景必须有 2D 预览」；截图 `docs/menu-preview.png`。
- **设计点**：这是全项目唯一一处「运行时不画、编辑器里画」的代码，也是 `@tool` 的唯一用途。

---

## 未覆盖名单

**空。** 本卷覆盖 `scripts/main.gd` 的全部 146 个函数，
与 `rg -c '^\s*(static\s+)?func ' scripts/main.gd` 的实测值一致。

## 本卷核对的调用关系（抽样）

以下调用点均已用 `rg` 在源码中核对存在：

| 被调用者 | 核对到的调用点 |
| --- | --- |
| `hard_enemy_cap` | `main.gd:1749`、`run_metrics.gd:275` |
| `threat_count` | `main.gd:1585` |
| `heal_gate` | `player.gd:104`（经 `heal_gate.call`）、`main.gd:329`（注入） |
| `windup_seconds` | `enemy_base.gd:119`（经 `world.has_method` 运行时分发） |
| `aim_position` | `combat_system.gd:13,223`、`item_system.gd:134`、`arena_view.gd:497` |
| `chapter_facts` | `main.gd:1096`、`main.gd:1105` |
| `resonance_damage_multiplier` | `combat_system.gd:44` |
| `apply_boon` | `altar.gd:145` |
| `tutorial_hint` | `main.gd:1691`、`lamp_chain.gd:88,116` |
| `spawn_enemy` | `main.gd:1775,1780,1806,1815,1929,2029`、`summoner.gd:22`、`boss.gd:92`、`altar.gd:128`、`oath_bell.gd:166` |
| `speaker_info` | `dialogue_layer.gd`、`dialogue_portrait.gd` |
| `objective_line` / `objective_note` / `mechanic_line` | `hud_layer.gd` |

## 本卷发现的「零引用 / 仅测试引用」接口

| 函数 | 状态 |
| --- | --- |
| `mode_name()` | **生产代码零调用**（保留接口） |
| `close_achievements()` | **生产代码零调用**（真正的关闭走内联回调） |
| `enemy_speed_multiplier()` | **零调用**（连同 `map_theme.enemy_friction()`，见条目 58） |
| `on_mission_failed()` | 只有信号回调路径，**没有生产代码调用 `director.fail_mission()`** |
| `on_achievement_unlocked()` | 空实现（刻意，见条目 135） |

---

**导航**：[全函数索引总览](README.md) ｜ [学习路径总览](../README.md) ｜ [卷 2：actors](02-actors.md) ｜ [卷 3：战斗与关卡](03-systems-战斗与关卡.md) ｜ [卷 4：数据与流程](04-systems-数据与流程.md) ｜ [卷 5：UI](05-ui.md) ｜ [卷 6：测试](06-tests.md) ｜ [卷 7：工具](07-tools.md)
