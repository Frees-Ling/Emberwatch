# 全函数索引 · 卷三：战斗与关卡

> 本卷扫描时间：2026-09-29 15:37 CST ｜ 工作树 HEAD：97e44c0 ｜ 分支：feature/v0.6.0-difficulty-depth
> 未提交变动：scripts/systems/combat_system.gd、difficulty_curve.gd、effects_system.gd、run_metrics.gd、spawn_director.gd 与 data/difficulty.json、data/spawns.json 正被并发修改；本索引以最后扫描的工作树版本为准。
> v0.6.0 仍在开发中；动态数值与精确断言数请以代码或 tools/difficulty_report.py 的自动报告为准。

## 扫描时的真实工作树状态

`git status --porcelain` 在本卷范围内的输出（逐字）：

```
 M data/difficulty.json
 M data/spawns.json
 M scripts/systems/combat_system.gd
 M scripts/systems/difficulty_curve.gd
 M scripts/systems/effects_system.gd
 M scripts/systems/run_metrics.gd
 M scripts/systems/spawn_director.gd
?? scripts/systems/ground_light.gd.uid
?? scripts/systems/run_metrics.gd.uid
```

另外 `scripts/main.gd`、`tests/difficulty.gd`、`tests/metrics.gd`、`tools/test_isolated.py` 也在并发修改中（不在 scripts/systems/ 内，故未列入上表）。

**必须知道的一处口径差异**：任务书给出的「effects_system.gd (10)」是**过期数字**。该文件在 HEAD（97e44c0）上只有 6 个函数，并发会话在本工作树里新增了 5 个（`damage_number` / `_damage_text` / `note_kill` / `flush_combo` / `combo_pending`），使工作树版本变成 **11 个**。因此本卷的实际总条数是 **275**，不是 274（逐文件核对见下表）。本卷以**工作树版本**为准编写。

## 本卷覆盖

| # | 文件 | 函数数 | 说明 |
|---|---|---|---|
| 1 | `scripts/systems/combat_system.gd` | 13 | 伤害与弹丸统一管理 |
| 2 | `scripts/systems/stage_director.gd` | 41 | 关卡导演（旧三幕 + 长夜纪事章节/幕） |
| 3 | `scripts/systems/spawn_director.gd` | 18 | 受威胁预算约束的出怪选型与站位 |
| 4 | `scripts/systems/difficulty_curve.gd` | 21 | v0.6.0 三层难度曲线（纯函数） |
| 5 | `scripts/systems/map_theme.gd` | 15 | 场地主题（霜原/灰潮/风道） |
| 6 | `scripts/systems/arena_view.gd` | 22 | 战场渲染层（陈设 / 地标 / 预警 / 主菜单剪影） |
| 7 | `scripts/systems/effects_system.gd` | 11 | 粒子 / 环 / 浮字 / 连杀合并 |
| 8 | `scripts/systems/spatial_grid.gd` | 5 | 均匀空间哈希（邻域查询） |
| 9 | `scripts/systems/encounter_system.gd` | 2 | 炼狱与剧情落焰 |
| 10 | `scripts/systems/vision_system.gd` | 3 | 炼狱径向视野遮罩 |
| 11 | `scripts/systems/threat_hint.gd` | 7 | 视野外预警方位提示 |
| 12 | `scripts/systems/ground_light.gd` | 5 | 动态受光层（提灯 / 灯区 / 爆炸余晖） |
| 13 | `scripts/systems/character_kit.gd` | 14 | 角色专属资源循环（余温/弩势/灯愿） |
| 14 | `scripts/systems/recovery_budget.gd` | 8 | 每幕恢复共享预算 |
| 15 | `scripts/systems/item_system.gd` | 20 | 主动道具（两槽位、冷却、引信） |
| 16 | `scripts/systems/run_inventory.gd` | 7 | 本局遗物 / 补给 / 宝箱 / 轨道物 |
| 17 | `scripts/systems/altar.gd` | 10 | 余烬祭坛（风险换收益） |
| 18 | `scripts/systems/lamp.gd` | 8 | 次灯（充能 / 吹熄 / 打灭） |
| 19 | `scripts/systems/lamp_chain.gd` | 17 | 灯链管理（充能 / 迟缓 / 修补主灯） |
| 20 | `scripts/systems/oath_bell.gd` | 14 | 誓言钟（决斗打断窗口） |
| 21 | `scripts/systems/ward_link.gd` | 7 | 祭司护佑链（伤害转嫁） |
| 22 | `scripts/systems/beacon.gd` | 5 | 防守目标（灯芯 / 钟壁） |
| 23 | `scripts/systems/rest_system.gd` | 2 | 幕间休整三选一 |
| — | **合计** | **275** | 任务书标称 274，差额来自 effects_system.gd（见上） |

`rg -c '^\s*(static\s+)?func ' scripts/systems/<file>` 的逐文件核对结果与本表一致，合计 275。

## 阅读约定

- **签名**：括号里给源码原文的参数名与默认值；源码未标类型标注的写「源码未声明」。本卷不补全类型。
- **功能与适用状态**：`state` 指 `scripts/main.gd` 里的字符串状态机，取值包括 `menu / camp / map / settings / codex / achievements / briefing / help / story / dialogue / playing / paused / build / upgrade / relic / shop / rest / choice / intermission / won / lost / ending / quitting`。绝大多数战斗/场地系统只在 `playing` 下有意义，因为它们只由 `main.simulate()` 驱动，而 `simulate()` 的入口判断就是 `if state != "playing": return`（`scripts/main.gd:1567-1568`）；绘制类函数另走 `_draw`，条件写在各自条目里。
- **调用方 / 触发入口**：只写能 `rg` 到的真实调用点。私有回调（`_tick_mire`、`_snuff_lamp`、`_apply_spin` 之类）写触发路径而不是「可手动调用」。仅在本文件内部被调用的函数会明确写「仅内部调用」。
- **执行原理**：循环/扫描/排序一律标复杂度。
- **测试 / 调试**：指向真实存在的 `tests/*.gd`；F12 调试侧边栏 = `scripts/ui/debug_sidebar.gd` + `scripts/systems/debug_director.gd`（仅测试用途）。都没有的写「无专门测试」。

---

## 1. combat_system.gd

`extends RefCounted`。所有伤害结算与弹丸生命周期都收在这一个对象里；`world.combat` 是 `main.gd` 开局 `Combat.new()` 出来的单例引用。并发修改中，数值以代码为准。

### `fire(world: Node) -> void`
- **签名**：`func fire(world: Node) -> void`
- **功能与适用状态**：玩家一次开火。只在 `playing`（且 `player.shot_timer <= 0`）下由主控制器调用。
- **调用方**：`scripts/main.gd:1636`（`simulate()` 内，条件是 `player.shot_timer <= 0 and (not enemies.is_empty() or director.difficulty != "story")`）。
- **执行原理**：O(n) 扫描 `world.enemies` 找最近存活敌人作为自动瞄准目标（`distance_squared_to` 比较，免开方）。story 难度且无敌人时直接 `return`（不空放）。方向：story 用「最近敌人」，其它难度用 `world.aim_position()`（鼠标准星）；两者都为零向量时回落到 `player.facing`。然后按 `player.shots` 发数循环，每发独立掷暴击 `rng.randf() < player.crit_chance`，扩散角 `(i - (shots-1)/2) * 0.14`，速度 560，暴击伤害 ×1.75。
- **状态与副作用**：往 `projectiles` 追加（经 `add_projectile`，受 `MAX_PROJECTILES = 240` 上限约束）；`player.attack_pose = 0.12`；播 `shot` 音效；`effects.burst` 一次。
- **最短调用链**：`main.simulate → combat.fire → add_projectile`
- **测试 / 调试**：无专门测试（`tests/smoke.gd:229` 测的是 `enemy_shot`，不是本函数）。

### `add_projectile(p: Vector2, v: Vector2, damage: float, friendly: bool, pierce: int = 0, frost: bool = false, style: Dictionary = {}) -> void`
- **签名**：`func add_projectile(p: Vector2, v: Vector2, damage: float, friendly: bool, pierce: int = 0, frost: bool = false, style: Dictionary = {}) -> void`
- **功能与适用状态**：弹丸入池的唯一入口。任何 state 都能被调用（纯数据追加），但只有 `playing` 下的 `combat.tick()` 会推进它。
- **调用方**：`combat_system.gd:19`（`fire` 内）、`:33`（`enemy_shot` 内）、`:111`（`tick` 内 split 分裂）、`:194`（`cast_skill` 砚分支）；`scripts/actors/ally.gd:72`（同伴射击）；测试 `tests/v040.gd:118/237/242`、`tests/smoke.gd:64/72`、`tests/expansion.gd:66/78/82/108/109/202/220/231/235/240/244`。
- **执行原理**：O(1)。先判上限 `projectiles.size() < MAX_PROJECTILES`，满则**静默丢弃**（不报错、不排队）。字典字段从 `style` 里 `get` 出缺省：`life`（友方 1.8 s / 敌方 4.0 s）、`guidance`、`pattern`、`bounces`、`target_id`、`critical`。`remaining = pierce + 1` 表示还能穿几个；`hit_ids` 记录本发已命中的 instance_id；`life_total` 是为淡出而同时写入的副本。
- **状态与副作用**：`projectiles` 容器增长；**无信号**。
- **最短调用链**：`main.simulate → combat.fire → add_projectile → projectiles.append`
- **测试 / 调试**：`tests/expansion.gd`（分裂 / 弹道 / 反弹）、`tests/v040.gd`（寿命覆盖 `{"life": 0.5}`）。

### `enemy_shot(_world: Node, p: Vector2, direction: Vector2, speed: float, damage: float) -> void`
- **签名**：`func enemy_shot(_world: Node, p: Vector2, direction: Vector2, speed: float, damage: float) -> void`
- **功能与适用状态**：敌方直线弹。`playing` 下由敌人 `tick` 调用。
- **调用方**：`scripts/actors/enemies/archer.gd:5`、`caster.gd:32`、`boss.gd:73/77/85/102`；测试 `tests/smoke.gd:229`。第一个参数带下划线前缀 `_world`，但**函数体内仍在使用它**（`_world.audio.play_sfx`），这是命名与用法不一致的一处。
- **执行原理**：O(1)。播 `enemy_shot` 音效，然后 `add_projectile(p, direction * speed, damage, false)`。
- **状态与副作用**：`projectiles` 增长；无信号。
- **最短调用链**：`enemy.tick → combat.enemy_shot → add_projectile`
- **测试 / 调试**：`tests/smoke.gd:229`。

### `hurt_enemy(world: Node, enemy: Node2D, amount: float, critical: bool = false) -> void`
- **签名**：`func hurt_enemy(world: Node, enemy: Node2D, amount: float, critical: bool = false) -> void`
- **功能与适用状态**：**所有对敌伤害的唯一结算点**。`playing` 下由弹丸、爆炸、旋转斩、爆炸物调用。
- **调用方**：`combat_system.gd:93`（`explode` 友好分支）、`:138`（`tick` 弹丸命中）；`scripts/systems/item_system.gd:220`（旋转斩）；测试 `tests/difficulty.gd:420/430`、`tests/field.gd:302/304/309`、`tests/v040.gd:70/85/88`。
- **执行原理**：四段乘法依次发生，顺序有意义：
  1. 目标 `stagger > 0` 时 ×1.25（誓言钟震退的打断奖励）；
  2. ×`kit.damage_multiplier(enemy)`（砚对已标印目标 ×`mark_bonus`）；
  3. ×`world.resonance_damage_multiplier()`（灯链共鸣，v0.6.0）；
  4. 若 `world.ward.enabled()`，调 `ward.split()` 把 `to_guardian` 部分**先扣祭司**（祭司不回血），剩余 `to_target` 继续走。
  之后 `enemy.dead` 提前返回，`enemy.take_damage(amount)` 返回 true 才继续。命中在**主循环里读 `enemy.dead`**，因此是 O(目标数) 之外的常数开销。
- **状态与副作用**：改 `enemy.hp`（经 `take_damage`）；可能改祭司 hp；写 `kit` 的内部计数（`on_hit`）；`effects.damage_number` + `effects.burst`；播 `hit` 音效。
- **最短调用链**：`main.simulate → combat.tick → hurt_enemy → enemy.take_damage`
- **测试 / 调试**：`tests/difficulty.gd`（护佑转嫁）、`tests/field.gd`、`tests/v040.gd`。

### `hurt_player(world: Node, amount: float) -> void`
- **签名**：`func hurt_player(world: Node, amount: float) -> void`
- **功能与适用状态**：玩家受伤的唯一结算点。`playing` 下由弹丸、爆炸、光束、落焰、灯芯啃咬等调用。
- **调用方**：`combat_system.gd:97`（`explode` 敌方分支）、`:147`（`tick` 敌弹命中）、`:173`（`enemy_beam`）；测试 `tests/v040.gd:341/352/354`、`tests/smoke.gd:53/55`、`tests/expansion.gd:94/99`。
- **执行原理**：O(1)。先乘 `world.altar.damage_taken_multiplier()`（祭坛充能中 ×`risk_damage`）；**放大发生在护甲/无敌判定之前**，所以无敌帧依然能挡下这一下。`player.take_damage` 返回 true 才播反馈。
- **状态与副作用**：改 `player.hp`；`effects.text` + `effects.burst`；播 `hurt` 音效。
- **最短调用链**：`main.simulate → combat.tick → hurt_player → player.take_damage`
- **测试 / 调试**：`tests/v040.gd:341-354`（无敌帧）、`tests/expansion.gd:94-99`。

### `hurt_ally(world: Node, amount: float) -> void`
- **签名**：`func hurt_ally(world: Node, amount: float) -> void`
- **功能与适用状态**：同伴（`world.ally`）受伤。`playing` 且本局带同伴时才有意义。
- **调用方**：**仅本文件内部**——`combat_system.gd:99`（`explode` 敌方分支）、`:175`（`enemy_beam` 的 `elif`）。没有任何外部调用点。
- **执行原理**：O(1)。无同伴直接返回；`ally.take_damage` 成功才播反馈。与 `hurt_player` 不同，**不经过祭坛风险倍率**。
- **状态与副作用**：改 `ally.hp`；`effects.text`；播 `hurt` 音效。
- **最短调用链**：`combat.explode(..., friendly=false) → hurt_ally → ally.take_damage`
- **测试 / 调试**：无专门测试。

### `explode(world: Node, p: Vector2, radius: float, amount: float, friendly: bool) -> void`
- **签名**：`func explode(world: Node, p: Vector2, radius: float, amount: float, friendly: bool) -> void`
- **功能与适用状态**：圆形范围伤害。`playing` 下由道具、技能、落焰、轨道物、冲刺爆裂等调用。
- **调用方**：`combat_system.gd:203`（朔技能震波）、`:207`（岚技能火环）；`scripts/main.gd:1534`（冲刺爆裂）、`:1640`（火环）；`scripts/systems/item_system.gd:156`（冲击道具）、`:166`（提前/到时引爆）；`scripts/systems/encounter_system.gd:20`（落焰）；`scripts/systems/run_inventory.gd:60`（爆燃瓶）、`:82`（轨道物）；测试 `tests/field.gd:228`、`tests/expansion.gd:209`。
- **执行原理**：O(n)。先播视觉（ring + burst）。**敌方爆炸额外调 `lamp_chain.extinguish_in(p, radius)`** —— 这是「守灯必须管住重击位置」的实现点。友好分支 `duplicate()` 后遍历敌人，判定 `distance_to(p) < radius + enemy.radius`（Minkowski 和），每个都调 `hurt_enemy`，并且**每次迭代后检查 `world.state != "playing"` 就立刻 return**（玩家在这中间死了就停手）。敌方分支只看玩家与同伴两个目标。
- **状态与副作用**：可能改敌人/玩家/同伴生命；**可能打灭次灯**（`lamp_chain.snuffed_total` 增加）；`effects.ring` + `effects.burst`；敌方爆炸播 `skill` 音效。
- **最短调用链**：`玩家按空格冲刺 → main._input → combat.explode → hurt_enemy`
- **测试 / 调试**：`tests/field.gd:228`（打灭次灯）、`tests/expansion.gd:209`。

### `tick(dt: float, world: Node) -> void`
- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：弹丸推进、命中判定与回收。**只在 `playing`**（由 `simulate()` 调用）。
- **调用方**：`scripts/main.gd:1642`（`simulate()`）；测试 `tests/v040.gd:240/243`、`tests/smoke.gd:65/73`、`tests/expansion.gd:67/79/83/85/203/221/226/232/236/241/245`。
- **执行原理**：**倒序遍历** `range(projectiles.size()-1, -1, -1)`，删除用 `remove_at(i)` 因而安全。
  逐发：记录 `previous` → `age += dt` → `guide()` 转向 → `p += v * dt`。
  分支：
  - `pattern == "split"` 且 `age >= 0.45` 且未分裂 → 生成两枚 ±0.52 弧度、速度 ×0.9、伤害 ×0.55 的子弹（`split_done` 保证只分裂一次）；
  - `pattern == "wave"` → 沿正交方向 `cos(age*10)*240*dt` 正弦摆动；
  - `bounces > 0` 出界 → 逐分量翻转 `v` 并 `clamp` 回场内，每个角落可能同时翻两轴，只计一次反弹；
  - 友方：用 `grid.query_rect(Rect2(previous, ZERO).expand(p).grow(80))` 取候选（空间哈希，见 §8），对每个候选算 `swept_circle_time`，收集 `{enemy, t}` 后 **`sort_custom` 按 t 升序** 得最早接触优先；逐个结算，`hit_ids` 防同帧重复；穿完 `remaining <= 0` 就删除。
  - 敌方：只对玩家算一次 `swept_circle_time`。
  回收条件三选一：`hit` / `life <= 0` / 出 `ARENA.grow(40)`。
  复杂度：候选集 O(k)（k = 局部格内敌人），排序 O(k log k)；最坏 k = n。
- **状态与副作用**：修改每个弹丸字典；`projectiles` 缩短；经由 `hurt_enemy` / `hurt_player` 触发全部命中副作用；**每个循环尾部检查 `world.state != "playing"` 立即 return**。
- **最短调用链**：`main.simulate → combat.tick → grid.query_rect → swept_circle_time → hurt_enemy`
- **测试 / 调试**：`tests/expansion.gd`（分裂/波/回旋/反弹/穿透全覆盖）、`tests/smoke.gd`。

### `static func swept_circle_time(start: Vector2, end: Vector2, center: Vector2, radius: float) -> float`
- **签名**：`static func swept_circle_time(start: Vector2, end: Vector2, center: Vector2, radius: float) -> float`（**static**，可在无实例时调用）
- **功能与适用状态**：连续碰撞检测的数学内核。纯函数，与 state 无关。
- **调用方**：`combat_system.gd:129`（`tick` 友方命中）、`:146`（`tick` 敌方命中）、`:172`/`:174`（`enemy_beam`）；测试 `tests/smoke.gd:58/59/60`。
- **执行原理**：解二次方程求线段最早进入膨胀圆的时间。Minkowski 和把「线段 vs 圆」化为「点 vs 膨胀圆」。判别式 `c <= 0`（起点已在圆内）直接返回 `0.0`；线段退化为点（`a <= 1e-6`）返回 `-1.0`；判别式 `< 0` 返回 `-1.0`；取小根 `(-b - sqrt(D)) / (2a)`，落在 `[0,1]` 才返回，否则 `-1.0`。O(1)。
- **状态与副作用**：无（纯函数，不改任何成员）。
- **最短调用链**：`combat.tick → swept_circle_time`
- **测试 / 调试**：`tests/smoke.gd:58-60` 三条断言（起点在圆内 = 0、零长线段不命中、相切 = 0.5）。

### `enemy_beam(world: Node, start: Vector2, end: Vector2, radius: float, damage: float) -> void`
- **签名**：`func enemy_beam(world: Node, start: Vector2, end: Vector2, radius: float, damage: float) -> void`
- **功能与适用状态**：敌方光束（线段形范围判定）。`playing` 下由哨戒的蓄力完毕触发。
- **调用方**：`scripts/actors/enemies/sentinel.gd:12`；测试 `tests/field.gd:233`。
- **执行原理**：O(灯数)。先播音效 → **`lamp_chain.extinguish_on_beam(start, end, radius)` 打灭落在光束上的次灯** → 用 `swept_circle_time` 判玩家；玩家没中才 `elif` 判同伴（**一次光束只打一个目标**，玩家优先）。
- **状态与副作用**：改玩家或同伴生命；可能打灭次灯；播 `enemy_shot` 音效。
- **最短调用链**：`sentinel.phase→charge 结束 → combat.enemy_beam → lamp_chain.extinguish_on_beam`
- **测试 / 调试**：`tests/field.gd:233`（光束打灭次灯）。

### `cast_skill(world: Node, spent: float = 0.0) -> void`
- **签名**：`func cast_skill(world: Node, spent: float = 0.0) -> void`（`spent` 有默认值，**0 资源也能放，只是最小效果**）
- **功能与适用状态**：主动技能。只在 `playing`。
- **调用方**：`scripts/main.gd:1544`（`use_skill()` 内，`spent` 来自 `kit.spend_all()`）。
- **执行原理**：按 `player.character_id` 三分支：
  - `"yin"`：O(n) 找最近敌人定方向；弩矢数 `7 + int(spent)`；单发伤害 `(damage*2 + 20 + spent*3) * (1 + skill_power)`；扩散角随 `spent` 收紧（`0.14 - min(0.06, spent*0.012)`）；穿透 4。
  - `"suo"`：护盾 `1 + int(spent/2) * (1 + shield_per_vow)`；震波半径 `190 + spent*26`；O(n) 给范围内敌人叠 `slow_time`（`2.5 + spent*0.3`）；再调 `explode`。
  - `_`（含 `"lan"`）：半径 `160 + spent*1.1` 的 `explode`；`spent >= 20` 时点燃火环 `aura = min(5, max(aura, int(spent/25)))` 且 `aura_timer = 0`。
- **状态与副作用**：写 `player.shield_charges` / `enemy.slow_time` / `player.aura` / `player.aura_timer`；追加弹丸；`effects.ring`；经由 `explode` 造成伤害与打灭次灯。**不改 `kit.value`**（消耗由调用方的 `spend_all()` 完成）。
- **最短调用链**：`玩家按 E → main._input → main.use_skill → kit.spend_all → combat.cast_skill`
- **测试 / 调试**：`tests/v040.gd:68-105`（三角色技能各消耗全部资源）。

### `shot_style(world: Node, target: Node2D = null) -> Dictionary`
- **签名**：`func shot_style(world: Node, target: Node2D = null) -> Dictionary`
- **功能与适用状态**：把「当前该怎么飞」打包成 `style` 字典喂给 `add_projectile`。与 state 无关的纯读取。
- **调用方**：`combat_system.gd:17`（`fire`）、`:194`（`cast_skill` 砚分支）。**无外部调用点**。
- **执行原理**：O(1)。`guidance` = story 难度下 `"enemy"`（自动锁定），其余 `"mouse"`（跟准星）；`target_id` 取 `get_instance_id()`（`target` 为 null 时给 0）；`pattern` / `bounces` 直接抄 `player.shot_pattern` / `player.bounces`。
- **状态与副作用**：无副作用，返回新字典。
- **最短调用链**：`combat.fire → shot_style → add_projectile`
- **测试 / 调试**：无专门测试。

### `guide(bullet: Dictionary, dt: float, world: Node) -> void`
- **签名**：`func guide(bullet: Dictionary, dt: float, world: Node) -> void`
- **功能与适用状态**：单发弹丸的逐帧转向。由 `tick` 每帧每发调用，仅 `playing`。
- **调用方**：`combat_system.gd:106`（`tick` 内）。**无外部调用点**。
- **执行原理**：O(1)（重新找目标时退化为 O(n)）。敌方弹直接返回。目标点按优先级：`pattern == "return"` 且 `age >= 0.65` → 回追玩家（回旋镖）；`guidance == "mouse"` → `world.aim_position()`；`guidance == "enemy"` → `instance_from_id(target_id)`，**失效（无效/已死/已在 hit_ids 里）就重新 O(n) 找最近未命中敌人并刷新 `target_id`**。转向限速：回旋镖 `7.0*dt`，其它 `4.8*dt`（弧度/帧），用 `wrapf` 规范到 `[-PI, PI]` 再 `clampf`。
- **状态与副作用**：原地改 `bullet.v`、可能改 `bullet.target_id`。
- **最短调用链**：`combat.tick → guide`
- **测试 / 调试**：`tests/expansion.gd:220/231/240`（mouse / enemy / return 三种制导各一条断言）。

---

## 2. stage_director.gd

`extends RefCounted`。**v0.4.1 起「长夜纪事的一章 = 若干幕」**：每幕是独立目标段（约 4~6 分钟），有自己的目标类型、敌群、出怪节奏、场地机关与事件；幕间由主控制器插「休整抉择」。没有声明 `acts` 的章节退化成「整章一幕」，行为与 v0.4.0 一致。

信号：`boss_requested`、`elite_requested`、`wave_requested(pool,count,text)`、`event_requested(event)`、`act_started(index,name,brief)`、`act_finished(index,name)`、`mission_finished`、`mission_failed(reason)`、`surge_warning(warn_left)`。

`phase` 状态机：`active`（幕进行中）→ `act_clear`（本幕达成，等休整）→ `active` … → `done` / `failed`。并发修改中。

### `setup(stage_data: Array) -> void`
- **签名**：`func setup(stage_data: Array) -> void`
- **功能与适用状态**：注入旧三幕数据。开局装配，与 state 无关。
- **调用方**：`scripts/main.gd:207`。
- **执行原理**：O(1)，只赋值 `stages`，**不重置任何计数**（重置是 `reset_stage` 的职责）。
- **状态与副作用**：写 `stages`。
- **最短调用链**：`main._ready → director.setup(data.stages)`
- **测试 / 调试**：`tests/debug.gd:172`。

### `is_chronicle() -> bool`
- **签名**：`func is_chronicle() -> bool`
- **功能与适用状态**：本局是否在跑长夜纪事（有 mission）。全项目**最常被调用的分支判据**，见下一行。
- **调用方**：`stage_director.gd` 内 `:234/246/254/313/321/336/347/378/399/436/441/462/466/470/477/480`；`scripts/main.gd:70/344/1033/1084/1697/1805/2024/2033/2039/2091/2101/2240/2292/2300`；`scripts/systems/spawn_director.gd:128/171/198/225`；`scripts/ui/character_sheet.gd:136`；`scripts/systems/debug_director.gd:180/474`；`tests/debug.gd:172`。
- **执行原理**：O(1)，`not mission.is_empty()`。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → spawner.threat_budget → director.is_chronicle`
- **测试 / 调试**：`tests/debug.gd:172`（旧三幕第三幕下必须为 false）。

### `set_mission(source: Dictionary) -> void`
- **签名**：`func set_mission(source: Dictionary) -> void`
- **功能与适用状态**：装载章节任务并重置到第 0 幕。`begin_chapter` 阶段调用。
- **调用方**：`scripts/main.gd:687`（传 `{}` 退出纪事）、`scripts/main.gd:718`（传 `chapter_mission`）；`scripts/systems/debug_director.gd:163`。
- **执行原理**：O(1) 深拷贝 `duplicate(true)`（防止数据表被运行时改脏），然后调 `reset_stage(0)`。
- **状态与副作用**：写 `mission`；`reset_stage` 的整套重置；`is_chronicle()` 之后恒为 true。
- **最短调用链**：`main.begin_chapter → director.set_mission(chapter_mission) → reset_stage(0) → _enter_act(0,true)`
- **测试 / 调试**：`tests/acts.gd`、`tests/difficulty.gd`（大量依赖）。

### `acts() -> Array`
- **签名**：`func acts() -> Array`
- **功能与适用状态**：返回幕列表；无 `acts` 的章节返回 `[{}]`（整章一幕）。
- **调用方**：`stage_director.gd:92/99/123`；`scripts/main.gd:1899/1910`（`act_after_lines` / `act_after_variants`）。
- **执行原理**：O(1)。
- **状态与副作用**：无。
- **最短调用链**：`director.act_count → acts`
- **测试 / 调试**：`tests/acts.gd`。

### `act_count() -> int`
- **签名**：`func act_count() -> int`
- **功能与适用状态**：幕数。
- **调用方**：`stage_director.gd:96/174/176/194`；`scripts/main.gd:1880/1881`（休整面板文案）。
- **执行原理**：O(1)，`acts().size()`。
- **状态与副作用**：无。
- **最短调用链**：`main.enter_rest → director.act_count`
- **测试 / 调试**：`tests/acts.gd`。

### `is_final_act() -> bool`
- **签名**：`func is_final_act() -> bool`
- **功能与适用状态**：是否最后一幕。
- **调用方**：`stage_director.gd:155`（`next_act`）、`:166`（`finish_act`）。**无外部调用点**。
- **执行原理**：O(1)，`act_index >= act_count() - 1`。
- **状态与副作用**：无。
- **最短调用链**：`main.choose_rest → director.next_act → is_final_act`
- **测试 / 调试**：`tests/acts.gd`（间接）。

### `current_act() -> Dictionary`
- **签名**：`func current_act() -> Dictionary`
- **功能与适用状态**：当前幕的原始字典（未经合并）。
- **调用方**：`stage_director.gd:104`（`act_value`）、`:318`（`has_warden`）；`scripts/main.gd:1835`、`:2025`（守卫 kind）；`scripts/main.gd:1838`（`act.get("kit")` 处取的是 `director.current_act()`）。
- **执行原理**：O(1)，`list[clampi(act_index, 0, size-1)]`（越界夹住，不抛错）。
- **状态与副作用**：无（返回的是内部字典引用，**调用方不应原地改**）。
- **最短调用链**：`main.on_act_started → director.current_act`
- **测试 / 调试**：`tests/acts.gd`。

### `act_value(key: String, fallback: Variant) -> Variant`
- **签名**：`func act_value(key: String, fallback: Variant) -> Variant`
- **功能与适用状态**：三层取参的中间层。
- **调用方**：`stage_director.gd:110/115/187/198/199/200/201/202/203/204/325/327/331/371/388/395/396/409/413/420/421/477/480`；`scripts/main.gd:2028`（`warden_hp`）。**外部只有一个调用点**。
- **执行原理**：O(1)。**优先级：幕 → 章节 mission → 调用方给的 fallback**。幕里键存在且值非 null 才用幕的。
- **状态与副作用**：无。
- **最短调用链**：`director.objective_text → act_value("duration", 0.0)`
- **测试 / 调试**：`tests/acts.gd`。

### `current_events() -> Array`
- **签名**：`func current_events() -> Array`
- **功能与适用状态**：当前幕的事件表。
- **调用方**：`stage_director.gd:279`（`chronicle_tick`）。**无外部调用点**。
- **执行原理**：O(1)，走 `act_value("events", [])` 并做 Array 类型兜底（数据写错也不炸）。
- **状态与副作用**：无。
- **最短调用链**：`director.chronicle_tick → current_events → event_requested.emit`
- **测试 / 调试**：无专门测试。

### `act_kind() -> String`
- **签名**：`func act_kind() -> String`
- **功能与适用状态**：当前幕的目标类型（`purge` / `defend` / `duel` / 其它视为生存）。
- **调用方**：`stage_director.gd:323`（`objective_met`）、`:381`（`objective_text`）、`:407`（`progress_text`）；`scripts/systems/debug_director.gd:457`。
- **执行原理**：O(1)，`str(act_value("kind", mission.get("kind","survive")))`。
- **状态与副作用**：无。
- **最短调用链**：`director.objective_met → act_kind → match`
- **测试 / 调试**：`tests/acts.gd`。

### `_enter_act(next_index: int, _silent: bool = false) -> void`
- **签名**：`func _enter_act(next_index: int, _silent: bool = false) -> void`（第二个参数**源码未在函数体内使用**，只是保留位）
- **功能与适用状态**：进入第 N 幕的完整重置。开局与 `next_act` 调用；`playing / act_clear` 皆可。
- **调用方**：`stage_director.gd:158`（`next_act`）、`:247`（`reset_stage`）。**私有，无外部调用点**。
- **执行原理**：O(|pool_add| + |pool_remove|)。重置：`act_index`（夹住范围）、`act_elapsed=0`、`kills=0`、`spawn_timer=0.5`、`boss_active=false`、`elite_spawned=false`、`event_index=0`、`target_down=false`、清空 `act_adds`/`act_removes`、读 `spawn_interval/name/brief/elite`、`surge_warned=false`、涌潮状态复位。分支：`act_extra_elites > 0` 时才从 mission 补 `extra_elites`。**第一幕同样发 `act_started`** —— 场地主题与角色增益的装配挂在这个信号上。
- **状态与副作用**：见上共 20 余个成员；**发 `act_started(index, name, brief)`**。
- **最短调用链**：`main.begin_chapter → director.set_mission → reset_stage → _enter_act(0,true) → act_started.emit → main.on_act_started`
- **测试 / 调试**：`tests/acts.gd`。

### `next_act() -> bool`
- **签名**：`func next_act() -> bool`
- **功能与适用状态**：休整结束后推进一幕。**只在 `phase == "act_clear"` 且纪事下有效。**
- **调用方**：`scripts/main.gd:1972`（`choose_rest` 内）。`scripts/main.gd:1972`。注释提到的调用契约也写在 `rest_system.gd:9`。
- **执行原理**：O(1)。守卫：非纪事或 `phase != "act_clear"` 返回 false；最终幕则 `finish_mission()` 并返回 false（**表示"没有下一幕了"**）；否则 `_enter_act(act_index+1)` 并把 `phase` 设回 `"active"`，返回 true。
- **状态与副作用**：`phase`、`act_index` 与 `_enter_act` 的全部副作用；可能发 `mission_finished`。
- **最短调用链**：`玩家点休整三选一 → main.choose_rest → director.next_act → _enter_act`
- **测试 / 调试**：`tests/acts.gd`、`tests/difficulty.gd`、`tests/pacing.gd`（大量经 `game.choose_rest` 间接覆盖）。

### `finish_act() -> void`
- **签名**：`func finish_act() -> void`
- **功能与适用状态**：本幕达成。`phase == "active"` 时才有效。
- **调用方**：`stage_director.gd:296`（`chronicle_tick` 客观达成）、`:339`（`mark_target_down`）、`:348`（`mark_warden_down`）。**无外部调用点**。
- **执行原理**：O(1)。三重分支：`phase != "active"` 直接返回；最终幕 → `finish_mission()`；非最终幕 → `phase = "act_clear"` 并发 `act_finished`。
- **状态与副作用**：写 `phase`；**发 `act_finished(index, name)`**（主控制器据此插入休整）或发 `mission_finished`。
- **最短调用链**：`director.chronicle_tick → objective_met → finish_act → act_finished.emit → main.on_act_finished → 休整`
- **测试 / 调试**：`tests/acts.gd`。

### `act_text() -> String`
- **签名**：`func act_text() -> String`
- **功能与适用状态**：HUD 的「第 N/M 幕 · 名字」行。
- **调用方**：`scripts/ui/hud_layer.gd:150`。
- **执行原理**：O(1)。非纪事 / 只有一幕 / 幕名为空 → 返回空串（**旧三幕不显示幕行**）。
- **状态与副作用**：无。
- **最短调用链**：`main._physics_process → ui.refresh → hud_layer.act_text`
- **测试 / 调试**：无专门测试。

### `act_brief_text() -> String`
- **签名**：`func act_brief_text() -> String`
- **功能与适用状态**：当前幕的简报文字。
- **调用方**：`scripts/ui/hud_layer.gd:151`。
- **执行原理**：O(1)，直接返回 `act_brief`。
- **状态与副作用**：无。
- **最短调用链**：`main._physics_process → ui.refresh → hud_layer.act_brief_text`
- **测试 / 调试**：无专门测试。

### `current() -> Dictionary`
- **签名**：`func current() -> Dictionary`
- **功能与适用状态**：**本文件最热的取参函数**——返回一份「合并好幕修正」的运行时关卡描述。
- **调用方**：`stage_director.gd:257/260/267/322/379/402`；`scripts/main.gd:1401/1414/1415/1416/1585/1759/2108/2125/2168/2294`；`scripts/systems/spawn_director.gd:57`（`choose_kind` 的 `stage.pool`）、`scripts/systems/altar.gd:116`；`scripts/systems/arena_view.gd:376`（取 `tint`）；`scripts/ui/hud_layer.gd:141`；`scripts/actors/enemies/boss.gd:89`、`summoner.gd:14`（取 `cap`）；`tests/expansion.gd:189`。
- **执行原理**：旧三幕走 `legacy_stage()`。纪事：O(|pool|+|adds|+|removes|)。池 = 幕的 `pool` 复制后**逐项加 `act_adds`、逐项 `erase` `act_removes`**（幕内累积）；`name` 拼上幕名；`cycle > 0` 时再拼「第 N 轮」。字段表：`name/duration/kills/cap/spawn_interval/scale/elite_at/tint/pool/intro/outro/goal`。
- **状态与副作用**：无副作用（每次新建字典）。
- **最短调用链**：`main.simulate → spawner.choose_kind → director.current().pool`
- **测试 / 调试**：`tests/expansion.gd:189`（猎场目标改写成 30 秒 / 12 杀）。

### `legacy_stage() -> Dictionary`
- **签名**：`func legacy_stage() -> Dictionary`
- **功能与适用状态**：旧三幕 / 猎场 / 无尽的关卡描述。
- **调用方**：`stage_director.gd:185`（`current` 内）。**无外部调用点**。
- **执行原理**：O(1)。`stages` 空返回 `{}`；否则 `duplicate(true)` 取 `stages[clampi(index,...)]`。`run_mode == "hunt"` 时覆写 `duration=30 / kills=12 / elite_at=15` 与一句 goal。`cycle > 0` 追加轮次。
- **状态与副作用**：无。
- **最短调用链**：`director.current → legacy_stage`
- **测试 / 调试**：`tests/expansion.gd:189`。

### `reset_stage(next_index: int) -> void`
- **签名**：`func reset_stage(next_index: int) -> void`
- **功能与适用状态**：换关 / 重开时的整关卡重置。
- **调用方**：`stage_director.gd:81`（`set_mission`）、`scripts/main.gd:1400`（`begin_chapter`）。
- **执行原理**：O(1)（`_enter_act` 除外）。重置 `index`、`elapsed`、`spawn_timer`、`boss_active`、`elite_spawned`、`phase="active"`、`event_index`、`target_down`、`extra_elites`（纪事下取 `mission.extra_elite`，否则 0）、整套 `act_*` 与 `surge*`、`kills`。**纪事下才调 `_enter_act(0, true)`**。
- **状态与副作用**：见上；可能发 `act_started`。
- **最短调用链**：`main.begin_chapter → director.reset_stage(index) → _enter_act(0,true)`
- **测试 / 调试**：`tests/acts.gd`、`tests/difficulty.gd`。

### `tick(dt: float) -> bool`
- **签名**：`func tick(dt: float) -> bool`（**返回 true = 本帧要出一波怪**）
- **功能与适用状态**：节奏主循环。只在 `playing`（`simulate()` 内）。
- **调用方**：`scripts/main.gd:1581`（`if director.tick(dt):` 决定是否做出怪机会）；`scripts/systems/debug_director.gd:443`（`tick(0.01)` 推进调试状态）。
- **执行原理**：O(1)。`elapsed += dt`；`spawn_timer -= dt`；**纪事直接转交 `chronicle_tick()`**。旧三幕分支：
  - 未出精英且 `elapsed >= current().elite_at` → 发 `elite_requested`；
  - 未进 boss 且 `elapsed >= duration` 且 `kills >= kills 目标` → 发 `boss_requested`；
  - `boss_active` 时返回 false（**首领阶段不再常规出怪**）；
  - `spawn_timer <= 0` → 重设 `spawn_timer = spawn_interval * MODES[difficulty].spawn * max(0.65, 1 - elapsed*0.004)` 并返回 true。
- **状态与副作用**：写 `elapsed` / `spawn_timer` / `elite_spawned` / `boss_active`；发 `elite_requested` / `boss_requested`。
- **最短调用链**：`main.simulate → director.tick → elite_requested → main.on_elite_requested`
- **测试 / 调试**：`tests/pacing.gd`、`tests/v041_shots.gd:93`（走 chronicle_tick）。

### `chronicle_tick() -> bool`
- **签名**：`func chronicle_tick() -> bool`
- **功能与适用状态**：长夜纪事的幕内节奏（含涌潮、事件、精英、目标判定、出怪间隔）。
- **调用方**：`stage_director.gd:256`（`tick` 内）；`scripts/systems/debug_director.gd:463/468`；`tests/v041_shots.gd:93`。
- **执行原理**：
  1. `surge = curve.surge_state(act_elapsed, difficulty)`；`phase == "warn"` 且未警告过 → 发一次 `surge_warning(warn_left)`；非 warn 时把 `surge_warned` 复位（**这是"加压必须有预告"红线的实现点**）。
  2. 事件表：`while event_index < events.size() and act_elapsed >= events[event_index].at` → 发 `event_requested`。O(事件数)。
  3. 精英：`act_elapsed >= act_value("elite_at", 999)` 时一次性发 `1 + curve.extra_elites(...) + max(0,extra_elites) + max(0,act_extra_elites)` 次 `elite_requested`。
  4. `phase != "active"` → false。
  5. `objective_met()`：若**声明了守卫**则必须打到守卫倒下——未 boss 则开启 `boss_active` 并发 `boss_requested`，否则不完成（**这就是 v0.4.0 "守卫只闪一帧" 的修复**）；无守卫则直接 `finish_act()`。
  6. `spawn_timer` 重设 = `base * MODES[difficulty].spawn * ramp * growth * tide`，其中 `ramp = max(0.62, 1 - act_elapsed*0.0022)`、`growth = curve.spawn_multiplier(...)`、`tide = max(0.3, surge.spawn)`。这是 v0.6.0 的三层收紧。
- **状态与副作用**：写 `surge` / `surge_warned` / `event_index` / `elite_spawned` / `boss_active` / `spawn_timer`；发 `surge_warning` / `event_requested` / `elite_requested` / `boss_requested` / `act_finished`。
- **最短调用链**：`main.simulate → director.tick → chronicle_tick → surge_state → surge_warning → main.on_surge_warning`
- **测试 / 调试**：`tests/difficulty.gd:288`（蓄力上限一致性）、`tests/v041_shots.gd:93`、`tests/pacing.gd`。

### `has_warden() -> bool`
- **签名**：`func has_warden() -> bool`
- **功能与适用状态**：**当前幕**是否声明了守卫。
- **调用方**：`stage_director.gd:295`（`chronicle_tick`）、`:338`（`mark_target_down`）。**无外部调用点**。
- **执行原理**：O(1)。非纪事返回 false。**只看 `current_act().warden_kind`**——若回落到章级，每一幕都会被当成守卫幕，前面几幕永远打不完（注释里写明的事故）。
- **状态与副作用**：无。
- **最短调用链**：`director.chronicle_tick → objective_met → has_warden`
- **测试 / 调试**：`tests/acts.gd`。

### `objective_met() -> bool`
- **签名**：`func objective_met() -> bool`
- **功能与适用状态**：本幕/本关目标是否达成。`playing`。
- **调用方**：`stage_director.gd:291`（`chronicle_tick`）、`:336`（`mark_target_down`）。**无外部调用点**。
- **执行原理**：O(1)。旧三幕：`elapsed >= duration and kills >= kills`。纪事按 `act_kind()` 分支：`purge` → `kills >= act_value("kills")`；`defend` → `act_elapsed >= duration`；`duel` → `target_down`；其它 → 时长与击杀**同时**满足。
- **状态与副作用**：无。
- **最短调用链**：`director.chronicle_tick → objective_met`
- **测试 / 调试**：`tests/acts.gd`（六种幕类型逐幕断言）。

### `mark_target_down() -> void`
- **签名**：`func mark_target_down() -> void`
- **功能与适用状态**：决斗目标倒下。主控制器在敌人死亡时调用。
- **调用方**：`scripts/main.gd:2098`（`on_enemy_died`）；`scripts/systems/debug_director.gd:439/458`。
- **执行原理**：O(1)。置 `target_down = true`，然后仅在「纪事 且 `phase=="active"` 且 `objective_met()`」时推进：无守卫 → `finish_act()`；有守卫且未 boss → 开 `boss_active` 并发 `boss_requested`。
- **状态与副作用**：写 `target_down` / `boss_active`；可能发 `act_finished` 或 `boss_requested`。
- **最短调用链**：`enemy 死亡 → main.on_enemy_died → director.mark_target_down → finish_act`
- **测试 / 调试**：`tests/acts.gd`、`tests/field.gd`（决斗章）。

### `mark_warden_down() -> void`
- **签名**：`func mark_warden_down() -> void`
- **功能与适用状态**：守卫倒下。旧战役与长夜纪事共用。
- **调用方**：`scripts/main.gd:2092`（`on_enemy_died`）。
- **执行原理**：O(1)。`boss_active = false`；纪事下再调 `finish_act()`（非纪事的旧三幕由主控制器自理）。
- **状态与副作用**：写 `boss_active`；可能发 `act_finished` / `mission_finished`。
- **最短调用链**：`守卫死亡 → main.on_enemy_died → director.mark_warden_down → finish_act`
- **测试 / 调试**：`tests/acts.gd`。

### `finish_mission() -> void`
- **签名**：`func finish_mission() -> void`
- **功能与适用状态**：整章完成。
- **调用方**：`stage_director.gd:156`（`next_act`）、`:167`（`finish_act`）；`tests/runtime_freeze.gd:153`。
- **执行原理**：O(1)。**幂等**：`phase` 已是 `done` 或 `failed` 就直接返回（不重复发信号）。
- **状态与副作用**：`phase = "done"`；发 `mission_finished`。
- **最短调用链**：`director.finish_act → finish_mission → mission_finished.emit → main.on_mission_finished`
- **测试 / 调试**：`tests/runtime_freeze.gd:153`。

### `fail_mission(reason: String) -> void`
- **签名**：`func fail_mission(reason: String) -> void`
- **功能与适用状态**：整章失败（灯芯碎、目标死、玩家死等）。
- **调用方**：**无任何调用点**（`rg "fail_mission"` 只命中定义与 `mission_failed` 信号名）。主控制器走的是自己的 `chronicle_failed()` 路径（`scripts/main.gd:1069`）。
- **执行原理**：O(1)，同样是幂等守卫。
- **状态与副作用**：`phase = "failed"`；发 `mission_failed(reason)`。
- **最短调用链**：（当前无实际链路）；若要接上应是 `main.chronicle_failed → director.fail_mission`
- **测试 / 调试**：无专门测试。**这是一处「声明了但零引用」的接口，值得记一笔。**

### `kill_target() -> int`
- **签名**：`func kill_target() -> int`
- **功能与适用状态**：本幕击杀要求的**唯一读法**。**0 表示「本幕没有击杀要求」**，不是「要击败 0 只」。
- **调用方**：`stage_director.gd:375`（`needs_kills`）、`:386`、`:396`、`:413`、`:421`。
- **执行原理**：O(1)，`maxi(0, int(act_value("kills", 0)))`。口径由 `objective_met()` 自我印证：`kills >= 0` 恒真。
- **状态与副作用**：无。
- **最短调用链**：`director.objective_text → needs_kills → kill_target`
- **测试 / 调试**：`tests/acts.gd`（纯生存幕的文案口径）。

### `needs_kills() -> bool`
- **签名**：`func needs_kills() -> bool`
- **功能与适用状态**：本幕是否要求击杀，HUD 与文案统一走它。
- **调用方**：`stage_director.gd:384/394/411/419`。
- **执行原理**：O(1)，`kill_target() > 0`。
- **状态与副作用**：无。
- **最短调用链**：`director.progress_text → needs_kills`
- **测试 / 调试**：`tests/acts.gd`（2026-09-29 实机截图事故的回归：不得印出「击败 0 只」）。

### `objective_text() -> String`
- **签名**：`func objective_text() -> String`
- **功能与适用状态**：目标文案（HUD / 章节卡 / 角色页）。
- **调用方**：`stage_director.gd:208`（写进 `current().goal`）；`scripts/main.gd:733`、`:1128`（章节完成卡）、`:2241`（角色页）、`:2293`；`scripts/ui/character_sheet.gd:127`。
- **执行原理**：O(1)。旧三幕返回 `current().goal`。纪事按 `act_kind()`：`purge`（无击杀要求时写"清空场上敌人"而不是"击败 0 只"）、`defend`（"守住{beacon_name} N 秒"）、`duel`（"击败 {target.name}"）、默认生存（无击杀要求时**整条不写**击杀句）。
- **状态与副作用**：无。
- **最短调用链**：`main.begin_chapter → director.objective_text → 章节卡`
- **测试 / 调试**：`tests/acts.gd`。

### `progress_text() -> String`
- **签名**：`func progress_text() -> String`
- **功能与适用状态**：HUD 的进度行。
- **调用方**：`scripts/main.gd:2293`。
- **执行原理**：O(1)。旧三幕与纪事两套模板，**没有击杀要求时不给分母**（"167/300 秒 · 击杀 185"而不是"185/0 只"）；`duel` 幕报「目标已倒下 / 目标仍在」。
- **状态与副作用**：无。
- **最短调用链**：`main.objective_line → director.progress_text`
- **测试 / 调试**：`tests/acts.gd`。

### `warden_requested() -> bool`
- **签名**：`func warden_requested() -> bool`
- **功能与适用状态**：守卫请求是否已置位。
- **调用方**：`scripts/` 与 `scripts/systems/debug_director.gd` 内**零调用**；主控制器直接读 `director.boss_active`。消费方是**测试**：`tests/acts.gd:396`、`tests/pacing.gd:270`（两条都是同一句：「收尾幕目标达成后进入守卫阶段」）。属「只剩测试消费者」的接口。
- **执行原理**：O(1)，返回 `boss_active`。
- **状态与副作用**：无。
- **最短调用链**：（生产代码无）；等价读法是 `director.boss_active`；断言路径 `tests/pacing.gd:270 → director.warden_requested()`
- **测试 / 调试**：`tests/acts.gd:396`、`tests/pacing.gd:270`。

### `windup_cap() -> int`
- **签名**：`func windup_cap() -> int`
- **功能与适用状态**：**同时蓄力上限的唯一入口**。
- **调用方**：`scripts/main.gd:1721`（`spawn_enemy` 前的人数闸门 `count < director.windup_cap()`）；`tests/difficulty.gd:288`。
- **执行原理**：O(1)。**两种进度口径不共用 `route_position()`**：纪事走 `curve.windup_cap(route_position(), difficulty)`（基数按难度 + 每 3 章 +1，硬顶 4）；旧三幕/猎场/无尽走 `curve.legacy_windup_cap(index)`（`2 + 幕序号`，同一条硬顶）。分开的理由写在 `difficulty_curve.legacy_windup_cap()` 注释里（事故 BAL-013）。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.windup_cap → curve.windup_cap`
- **测试 / 调试**：`tests/difficulty.gd:112-138`（纪事与旧模式两套阶梯 + 硬顶 + 单调性）。

### `route_position() -> int`
- **签名**：`func route_position() -> int`
- **功能与适用状态**：章节在路线里的位置（1 起）。**难度曲线唯一认可的"进度"口径**。
- **调用方**：`stage_director.gd:286/306/437/447/468/473/484`；`scripts/systems/spawn_director.gd:134/171/205/225`。
- **执行原理**：O(1)。非纪事恒返回 **1**（曲线上位置 1 的所有倍率都是 1.0，等价于不生效——避免与旧模式的 `stage.scale` 阶梯重复计账）。纪事返回 `clampi(story_position, 1, curve.positions())`；`story_position` 由主控制器在 `begin_chapter` 时写入（StoryGraph 侧解析，导演不反向依赖剧情图）。
- **状态与副作用**：无（但读的是外部写入的 `story_position`）。
- **最短调用链**：`main.begin_chapter → director.story_position = N → spawner.threat_budget → route_position`
- **测试 / 调试**：`tests/difficulty.gd:288`（与 `curve.windup_cap` 的一致性）。

### `hp_scale() -> float`
- **签名**：`func hp_scale() -> float`
- **功能与适用状态**：敌人生命倍率。
- **调用方**：`scripts/main.gd:1759`（`spawn_enemy` 里乘进 `enemy.setup`）；`tests/expansion.gd:211`。
- **执行原理**：O(1)。`MODES[difficulty].hp * (1 + cycle*0.28) * curve_hp()`。三层：难度基线 × 无尽轮次 × 难度曲线。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.hp_scale → curve_hp`
- **测试 / 调试**：`tests/expansion.gd:211`（无尽下一轮必须更高）。

### `damage_scale() -> float`
- **签名**：`func damage_scale() -> float`
- **功能与适用状态**：敌人伤害倍率。
- **调用方**：`scripts/main.gd:1757`；`scripts/systems/encounter_system.gd:20`（落焰伤害）；`tests/expansion.gd:211`。
- **执行原理**：O(1)。`MODES[difficulty].damage * (1 + cycle*0.12) * curve_damage()`。v0.5.0 缺的正是曲线项 —— 于是第 7 章和第 1 章的敌人打人一样疼。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.damage_scale`
- **测试 / 调试**：`tests/expansion.gd:211`。

### `curve_active() -> bool`
- **签名**：`func curve_active() -> bool`
- **功能与适用状态**：曲线项是否生效。
- **调用方**：`stage_director.gd:466`（`curve_hp`）、`:471`（`curve_damage`）。**无外部调用点**。
- **执行原理**：O(1)，`is_chronicle()`。旧三幕/猎场/无尽有自己的 `stage.scale` 阶梯，再叠章节曲线是重复计账，也会改掉 v0.5.0 已验证的手感。
- **状态与副作用**：无。
- **最短调用链**：`director.hp_scale → curve_hp → curve_active`
- **测试 / 调试**：`tests/difficulty.gd`（间接）。

### `curve_hp() -> float`
- **签名**：`func curve_hp() -> float`
- **功能与适用状态**：曲线给出的生命倍率（跨章成长 × 幕内峰谷）。
- **调用方**：`stage_director.gd:454`（`hp_scale`）。**无外部调用点**。
- **执行原理**：O(1)。非纪事恒 1.0；否则 `curve.enemy_hp_multiplier(route_position(), act_index, difficulty)`。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.hp_scale → curve_hp`
- **测试 / 调试**：`tests/difficulty.gd`。

### `curve_damage() -> float`
- **签名**：`func curve_damage() -> float`
- **功能与适用状态**：曲线给出的伤害倍率。
- **调用方**：`stage_director.gd:458`（`damage_scale`）。**无外部调用点**。
- **执行原理**：O(1)，同上，走 `curve.enemy_damage_multiplier`。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.damage_scale → curve_damage`
- **测试 / 调试**：`tests/difficulty.gd`。

### `mission_hp_scale() -> float`
- **签名**：`func mission_hp_scale() -> float`
- **功能与适用状态**：章节数据里的生命修正。
- **调用方**：`scripts/main.gd:1759`。**无其它调用点**。
- **执行原理**：O(1)。纪事下 `act_value("enemy_hp", 1.0)`，旧战役恒 1.0。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.mission_hp_scale`
- **测试 / 调试**：无专门测试。

### `mission_damage_scale() -> float`
- **签名**：`func mission_damage_scale() -> float`
- **功能与适用状态**：章节数据里的伤害修正。
- **调用方**：`scripts/main.gd:1757`。**无其它调用点**。
- **执行原理**：O(1)，`act_value("enemy_damage", 1.0)` 或 1.0。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.mission_damage_scale`
- **测试 / 调试**：无专门测试。

### `pressure_value() -> float`
- **签名**：`func pressure_value() -> float`
- **功能与适用状态**：HUD 与报告用的综合压力（1.0 = 第一章第 1 幕的中性水平）。
- **调用方**：**无任何调用点**（`rg "pressure_value" scripts/ tests/ tools/` 只命中定义）。它的两个"应当的"消费者目前都还没接上：HUD 读的是各系统自己的 `status_text()`，`tools/difficulty_report.py` 走的是 `curve.validate()` 而不是本函数（该脚本里也搜不到 `pressure_value`）。这是一处「声明了但零引用」的接口。
- **执行原理**：O(1)，`curve.budget_multiplier(...) * max(0.3, surge.budget)`。
- **状态与副作用**：无。
- **最短调用链**：（无）；若要接上，最自然的位置是 `main.status_lines` 或 `tools/difficulty_report.py`
- **测试 / 调试**：无专门测试。

### 成员变量 `story_position`
- 定义在 `stage_director.gd:450`（**故意写在函数之间**，紧贴 `route_position()`）。由 `scripts/main.gd` 在 `begin_chapter` 时写入，初值 1。不是函数，不计入 275。

---

## 3. spawn_director.gd

`extends RefCounted`。受**威胁预算 + 角色配额 + 安全出生距离**三重约束的随机刷新。`world.spawner` 是 `main.gd` 开局 `Spawner.new()` 出来的实例。并发修改中。

成员：`COSTS`（种类成本表）、`last_block`（上一次空池原因 `""`/`"budget"`/`"no_pool"`）、`last_quota_block`、`last_combo`。

### `combos_available(world: Node) -> Array`
- **签名**：`func combos_available(world: Node) -> Array`
- **功能与适用状态**：按章节序号/轮次筛出已解锁的出怪组合模板。
- **调用方**：`spawn_director.gd:18`（`pick_combo` 内）；`tests/difficulty.gd:245/247`、`tests/v040.gd:295`。
- **执行原理**：O(组合数)。调 `world.pressure_index()` 取当前进度，保留 `from_index <= index` 的条目。`pressure_index()` 定义在 `scripts/main.gd:1032`。
- **状态与副作用**：无（返回新数组，元素是共享引用）。
- **最短调用链**：`spawner.pick_combo → combos_available → main.pressure_index`
- **测试 / 调试**：`tests/v040.gd:295`（后期组合数 ≥ 4）、`tests/difficulty.gd:245/247`。

### `pick_combo(world: Node) -> Dictionary`
- **签名**：`func pick_combo(world: Node) -> Dictionary`
- **功能与适用状态**：按权重随机挑一个组合模板。`playing` 下随出怪机会调用。
- **调用方**：`spawn_director.gd:60`（`choose_kind` 内）。**无外部调用点**。
- **执行原理**：O(组合数)。权重和 → `rng.randi_range(1, total)` → 顺序扣减（加权轮盘）。权重下限 1，空池返回 `{}`，兜底返回最后一个。
- **状态与副作用**：推进 `world.rng`；无其它写入。
- **最短调用链**：`main.simulate → spawner.choose_kind → pick_combo`
- **测试 / 调试**：间接由 `tests/difficulty.gd:245`、`tests/v040.gd:295` 覆盖。

### `apply_elite_aura(world: Node) -> void`
- **签名**：`func apply_elite_aura(world: Node) -> void`
- **功能与适用状态**：精英协同光环。每物理帧 `playing` 下重算。
- **调用方**：`scripts/main.gd:1604`（`simulate()`）；`tests/v040.gd:300/303`。
- **执行原理**：**O(n²)** 双层遍历（外层每个精英，内层全部敌人），因为要按距离判定。第一趟先把所有敌人的 `aura_speed/aura_damage/aura_source` 复位为 1.0/1.0/false；第二趟对每个精英，把半径内（默认 190）的敌人取 `maxf` 提升。`elite_aura` 数据缺失直接 return（无光环）。
- **状态与副作用**：写每个敌人的 `aura_speed` / `aura_damage` / `aura_source`。**消费点**：`EnemyBase.hit_contact()` 读 `aura_damage` 乘进接触伤害（v0.6.0 修正——此前 `aura_damage` 是死数据）。
- **最短调用链**：`main.simulate → spawner.apply_elite_aura → enemy.aura_damage`
- **测试 / 调试**：`tests/v040.gd:300/303`。

### `choose_kind(world: Node) -> String`
- **签名**：`func choose_kind(world: Node) -> String`（**返回 `""` = 本帧出不了怪**）
- **功能与适用状态**：选种类。**纪事与旧模式都用**，每帧出怪机会调用一次。
- **调用方**：`scripts/main.gd:1588`（`simulate()`）；`tests/v040.gd:291`。
- **执行原理**：O(池大小 + |enemies|×成本函数)。流水线依次收窄 `pool`：
  1. `director.current().pool` 复制 → 若有组合模板，用模板的 pool **再与幕池求交**（`filter(kind in stage.pool)`，保证模板不会绕过幕的敌群声明）；
  2. **幕首热身**：`director.act_elapsed < warmup_seconds(world)` 时只留成本 ≤ 2.0 的种类（无候选则回落到 `["crawler"]`）。**按幕而不是按章计时**——v0.5.0 按章计时会让每一章开局第一波完全一样；
  3. **配额闸门（先于预算）**：`quota_allows`，空池则记 `last_quota_block` / `last_block="no_pool"`；
  4. **预算闸门**：`can_afford`，空池则按 `before_budget > 0` 区分记 `"budget"` 还是 `"no_pool"`；
  5. 成功则 `last_block = ""`、`last_combo = combo.id`，`rng.randi_range(0, size-1)` 等概率取一个。
  **先记配额再记预算**是有意的：两者是不同修法（改配额 vs 改预算）。
- **状态与副作用**：写 `last_block` / `last_quota_block` / `last_combo`；推进 `world.rng`。**这三个变量由 `main.gd:1593-1599` 读进 `RunMetrics`**。
- **最短调用链**：`main.simulate → spawner.choose_kind → can_afford → metrics.note_spawn`
- **测试 / 调试**：`tests/v040.gd:291`、`tests/difficulty.gd`（间接）；F12 侧边栏的跳转与 `tests/metrics.gd` 会读这些记账。

### `position_for(world: Node, radius: float) -> Vector2`
- **签名**：`func position_for(world: Node, radius: float) -> Vector2`
- **功能与适用状态**：安全的出生点。`playing`。
- **调用方**：`scripts/main.gd:1760`、`:1776`（小队锚点）；`tests/smoke.gd:145`、`tests/v040.gd:312`。
- **执行原理**：O(1)（固定 16 次尝试）。每次 `rng.randi_range(0,3)` 选一条边（左/右/上/下），在边上随机取点（x 用 `ARENA` 端点 ± radius，另一轴取 80..1200 或 155..700）。距离玩家 ≥ 230 立即返回；否则记录最远的那次，16 次后返回最远的。**保证不会在玩家脸上刷怪**。
- **状态与副作用**：推进 `world.rng`。
- **最短调用链**：`main.spawn_enemy → spawner.position_for`
- **测试 / 调试**：`tests/smoke.gd:145`、`tests/v040.gd:312`（"安全出生距离 ≥ 230"）。

### `warmup_seconds(world: Node) -> float`
- **签名**：`func warmup_seconds(world: Node) -> float`
- **功能与适用状态**：幕首热身时长（秒）。
- **调用方**：`spawn_director.gd:72`（`choose_kind` 内）。**无外部调用点**。
- **执行原理**：O(1)，`maxf(0.0, world.data.spawns.get("warmup_seconds", 4.0))`。
- **状态与副作用**：无。
- **最短调用链**：`spawner.choose_kind → warmup_seconds`
- **测试 / 调试**：无专门测试（数据在 `data/spawns.json`）。

### `threat_budget(world: Node) -> float`
- **签名**：`func threat_budget(world: Node) -> float`
- **功能与适用状态**：威胁预算——"场上同时能有多少敌人"。**后期压力的主旋钮**。
- **调用方**：`spawn_director.gd:131`（旧模式回落）、`:145`（`can_afford`）、`:200`（`swarm_budget` 的旧模式回落）；`scripts/systems/run_metrics.gd:232`、`:273`；`tests/pacing.gd:309/312`。
- **执行原理**：O(1)。**两种模式两套公式**：
  - 旧三幕/猎场/无尽（v0.5.0 原样保留）：`12 + index*7 + min(elapsed*0.18, 16) + min(cycle*3, 12)`；
  - 纪事：`(12 + min(elapsed*0.18, 16)) * curve.budget_multiplier(route_position(), act_index, difficulty) * max(0.3, surge.budget)`。
  注意**纪事公式里没有 `director.index` 项**（恒 0，v0.4.0 的老问题），进度完全由曲线项承担。
- **状态与副作用**：无（纯读）。
- **最短调用链**：`main.simulate → spawner.choose_kind → can_afford → threat_budget`
- **测试 / 调试**：`tests/pacing.gd:309-312`（前后期预算比较）。

### `can_afford(world: Node, kind: String) -> bool`
- **签名**：`func can_afford(world: Node, kind: String) -> bool`
- **功能与适用状态**：这一帧还买不买得起某种类。`playing`。
- **调用方**：`spawn_director.gd:87`（`choose_kind` 的 filter）；`scripts/actors/enemies/summoner.gd:17`（唤灰祭司召唤前查预算）。
- **执行原理**：**O(n)**（遍历 `world.enemies` 累计已花）。两条通道分开：
  - `role_of(kind) == "swarm"` → 用 `swarm_spent + cost <= swarm_budget`（廉价小怪的**独立预算**）；
  - 其它 → 用 `spent + cost <= threat_budget`，精英按 1.5 倍成本计。
  分开的理由是一次实测结论（C7/C8：后期「加敌人无效」——威胁预算在末幕饱和，一个池子里昂贵单位会把廉价单位一起挤出去）。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → spawner.choose_kind → can_afford → swarm_budget/threat_budget`
- **测试 / 调试**：`tests/difficulty.gd:701`（按成本重算场上总花销做交叉验证）。

### `cost_of(kind: String) -> float`
- **签名**：`func cost_of(kind: String) -> float`
- **功能与适用状态**：种类威胁成本。
- **调用方**：`spawn_director.gd:141/144/145/216`。
- **执行原理**：O(1)，`COSTS.get(kind, 1.0)` —— **表里没有的 kind 回落到 1.0 而不是抛错**（`charger` 就是这种情况）。
- **状态与副作用**：无。
- **最短调用链**：`spawner.can_afford → cost_of`
- **测试 / 调试**：`tests/difficulty.gd:701`（读 `COSTS`）。

### `role_of(world: Node, kind: String) -> String`
- **签名**：`func role_of(world: Node, kind: String) -> String`
- **功能与适用状态**：角色分工（`swarm` / `heavy`，具体名字来自数据）。
- **调用方**：`spawn_director.gd:139/180/190/215/228`。**无外部调用点**。
- **执行原理**：O(1)。数据 `spawns.roles.assign` 有就直接用；否则回落到「按成本二分」——在 `curve.swarm_kinds()` 名单里算 `swarm`，否则 `heavy`，保证没有 `spawns.json` 时行为不变。
- **状态与副作用**：无。
- **最短调用链**：`spawner.can_afford → role_of`
- **测试 / 调试**：无专门测试。

### `role_quota(world: Node, role: String) -> int`
- **签名**：`func role_quota(world: Node, role: String) -> int`
- **功能与适用状态**：某角色的同屏配额。**返回 0 表示不设配额**。
- **调用方**：`spawn_director.gd:191`（`quota_allows`）。**无外部调用点**。
- **执行原理**：O(1)。数据 `spawns.roles.quotas[role]` 按章节位置索引（纪事用 `route_position()`，否则位置 1），`clampi` 夹住。
- **状态与副作用**：无。
- **最短调用链**：`spawner.quota_allows → role_quota`
- **测试 / 调试**：无专门测试。

### `role_counts(world: Node) -> Dictionary`
- **签名**：`func role_counts(world: Node) -> Dictionary`
- **功能与适用状态**：场上各角色存活数。
- **调用方**：`spawn_director.gd:194`（`quota_allows`）；`scripts/main.gd:81`（**`threat_count()`**）。
- **执行原理**：**O(n)** 一次遍历，跳过 `dead`，按 `role_of` 计数。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → threat_count → spawner.role_counts`
- **测试 / 调试**：`tests/pacing.gd`（间接）。

### `quota_allows(world: Node, kind: String) -> bool`
- **签名**：`func quota_allows(world: Node, kind: String) -> bool`
- **功能与适用状态**：配额闸门。**只约束威胁类角色**。
- **调用方**：`spawn_director.gd:79`（`choose_kind` 的 filter）。**无外部调用点**。
- **执行原理**：**O(n)**（内部调 `role_counts` 一次全遍历）。配额 ≤ 0 直接放行；否则 `role_counts()[role] < quota`。**swarm 不占配额**——它的规模由 swarm 预算决定，而预算已随章节曲线增长，再加固定配额等于用常数去卡曲线。
- **状态与副作用**：无。
- **最短调用链**：`spawner.choose_kind → quota_allows → role_counts`
- **测试 / 调试**：间接由 `tests/difficulty.gd`、`tests/pacing.gd` 覆盖。

### `swarm_budget(world: Node) -> float`
- **签名**：`func swarm_budget(world: Node) -> float`
- **功能与适用状态**：廉价小怪的独立预算。
- **调用方**：`spawn_director.gd:141`（`can_afford` 的 swarm 分支）。**无外部调用点**。
- **执行原理**：O(1)。旧模式回落 `threat_budget(world)`。纪事：`curve.swarm_budget_base() * curve.curve_at("swarm", route_position()) * curve.act_profile(act_index) * max(0.3, surge.budget)`。**走专用曲线 `chapter_curve.swarm`（0.2→1.6），不是 `budget`（1.0→1.4）**——用 budget 会让首章第 1 幕同屏从 6.3 翻到 12.6，而终章只多 40%，方向正好相反（实测过一次）。
- **状态与副作用**：无。
- **最短调用链**：`spawner.can_afford → swarm_budget → curve.curve_at("swarm", ...)`
- **测试 / 调试**：`tests/difficulty.gd:75-85`（swarm 曲线单调性与终章比）。

### `swarm_spent(world: Node) -> float`
- **签名**：`func swarm_spent(world: Node) -> float`
- **功能与适用状态**：场上 swarm 角色已占用的预算。
- **调用方**：`spawn_director.gd:141`（`can_afford`）。**无外部调用点**。
- **执行原理**：**O(n)** 遍历，跳过 dead，只累计 `role_of(...) == "swarm"` 的，精英按 1.5 倍成本。
- **状态与副作用**：无。
- **最短调用链**：`spawner.can_afford → swarm_spent`
- **测试 / 调试**：间接。

### `batch_size(world: Node, kind: String) -> int`
- **签名**：`func batch_size(world: Node, kind: String) -> int`
- **功能与适用状态**：**一次出怪机会应该放几只**。
- **调用方**：`scripts/main.gd:1773`（`spawn_director_batch`）。**无其它调用点**。
- **执行原理**：O(1)。`squads` 数据缺失返回 1；纪事位置 < `from_position`（默认 3）返回 1；`swarm_only`（默认 true）且非 swarm 角色返回 1；否则按位置索引 `squads.size[]` 取值、下限 1。**威胁单位恒为 1**（每条预警要能被单独读到）。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_director_batch → spawner.batch_size`
- **测试 / 调试**：无专门测试（数据在 `data/spawns.json`）。

### `squad_spread(world: Node) -> float`
- **签名**：`func squad_spread(world: Node) -> float`
- **功能与适用状态**：小队成员沿出生边的间距。
- **调用方**：`scripts/main.gd:1777`（`spawner.squad_offsets(count, spawner.squad_spread(self))`）。**无其它调用点**。
- **执行原理**：O(1)，`maxf(0.0, spawns.squads.spread)`。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_director_batch → squad_spread → squad_offsets`
- **测试 / 调试**：无专门测试。

### `squad_offsets(count: int, spread: float) -> Array`
- **签名**：`func squad_offsets(count: int, spread: float) -> Array`
- **功能与适用状态**：纯几何：把 count 个成员沿边均匀排列，**居中对称**。
- **调用方**：`scripts/main.gd:1777`。**无其它调用点**。
- **执行原理**：O(count)。`count <= 1` 返回 `[0.0]`；否则 `span = spread * (count-1)`，第 i 个偏移 `i*spread - span/2`，整体以锚点为中心。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_director_batch → spawner.squad_offsets`
- **测试 / 调试**：无专门测试。

---

## 4. difficulty_curve.gd

`extends RefCounted`。**纯函数，无副作用，不持有场景引用**——`tests/difficulty.gd` 可以直接对着它断言，不需要跑真实战斗。它只做「基线之上乘多少」，基线本身仍由 `StageDirector.MODES` 决定，因此旧三幕/猎场/无尽的既有手感不会被改动。**v0.6.0 的三层结构**：章节曲线（`chapter_curve`，成长层）× 幕内峰谷（`act_profile.shape`，形状层）× 幕内涌潮（`surge`，形状层）。并发修改中。

### `setup(source: Dictionary) -> void`
- **签名**：`func setup(source: Dictionary) -> void`
- **功能与适用状态**：注入曲线数据字典。
- **调用方**：`difficulty_curve.gd:34/39`（`load_from` 的三条路径）；`tests/difficulty.gd:55`。
- **执行原理**：O(1)。非 Dictionary 一律当空（`loaded = data.is_empty()` 的反）。
- **状态与副作用**：写 `data` / `loaded`。**`loaded == false` 时所有取值回落到 `FALLBACK`（全 1.0）**，即"什么都不改"。
- **最短调用链**：`main._ready → curve.load_from() → setup(parsed)`
- **测试 / 调试**：`tests/difficulty.gd:55`。

### `load_from(path: String = DEFAULT_PATH) -> bool`
- **签名**：`func load_from(path: String = DEFAULT_PATH) -> bool`（默认 `"res://data/difficulty.json"`）
- **功能与适用状态**：从磁盘读曲线数据。测试与主控制器共用这一条路径，避免两处各写一份解析。
- **调用方**：`scripts/main.gd`（开局装配）；`tests/difficulty.gd`。
- **执行原理**：O(文件大小)。三重分支：文件不存在 → `push_warning` + `setup({})` + false；`JSON.parse_string` 结果非 Dictionary → 同样回落；成功 → `setup(parsed)` + true。
- **状态与副作用**：写 `data` / `loaded`；**可能 `push_warning`**（`tests/warnings.gd` 会扫未预期警告）。
- **最短调用链**：`main._ready → curve.load_from("res://data/difficulty.json")`
- **测试 / 调试**：`tests/difficulty.gd`。

### `positions() -> int`
- **签名**：`func positions() -> int`
- **功能与适用状态**：路线位置数（章节数）。
- **调用方**：`difficulty_curve.gd:210`（`validate`）；`stage_director.gd:447`（`route_position` 的夹取上界）；`tests/difficulty.gd:62/67/75`。
- **执行原理**：O(1)，`maxi(1, chapter_curve.positions)`，缺省 7。
- **状态与副作用**：无。
- **最短调用链**：`director.route_position → curve.positions`
- **测试 / 调试**：`tests/difficulty.gd:62`（断言 == 6，说明当前 `data/difficulty.json` 写的是 6）。

### `curve_at(key: String, position: int) -> float`
- **签名**：`func curve_at(key: String, position: int) -> float`
- **功能与适用状态**：章节曲线的**唯一读数入口**。
- **调用方**：`difficulty_curve.gd:80/83/86/115/118/228/229/233`；`scripts/systems/spawn_director.gd:205`（`curve_at("swarm", ...)`）；`tests/difficulty.gd:68/76/82/83/84/85`。
- **执行原理**：O(1)。**位置超出范围时不回落，而是取最后一个值** —— 无尽跑到第 9 轮时压力停在终章水平，不会因数组越界静默变回第一章难度（那正是 v0.5.0 那类"后期变简单"的成因）。键不存在 / 非数组 / 空数组 → `FALLBACK[key]`。
- **状态与副作用**：无。
- **最短调用链**：`spawner.swarm_budget → curve.curve_at("swarm", route_position)`
- **测试 / 调试**：`tests/difficulty.gd:67-85`、`tools/difficulty_report.py`。

### `act_profile(act_index: int) -> float`
- **签名**：`func act_profile(act_index: int) -> float`
- **功能与适用状态**：幕内峰谷的形状因子（三层里的"形状层"）。**只改这一帧的压力，不改玩家对"这一章有多难"的认知。**
- **调用方**：`difficulty_curve.gd:80/83/86/114`；`scripts/systems/spawn_director.gd:206`；`tests/difficulty.gd:94`。
- **执行原理**：O(1)，`act_profile.shape[clampi(act_index, 0, size-1)]`；数据缺失返回 1.0。
- **状态与副作用**：无。
- **最短调用链**：`curve.enemy_hp_multiplier → act_profile`
- **测试 / 调试**：`tests/difficulty.gd:94`（开场幕压力低于第二幕）。

### `mode_value(difficulty: String, key: String) -> float`
- **签名**：`func mode_value(difficulty: String, key: String) -> float`
- **功能与适用状态**：按难度的标量（目前用于 `surge` 与 `warning` / `windup_cap`）。
- **调用方**：`difficulty_curve.gd:134`（涌潮缩放）、`:158`（预警时长缩放）、`:166`（蓄力上限基数）。
- **执行原理**：O(1)，`modes[difficulty][key]`；缺失回落 `FALLBACK[key]`。
- **状态与副作用**：无。
- **最短调用链**：`curve.surge_state → mode_value(difficulty, "surge")`
- **测试 / 调试**：`tests/difficulty.gd`（间接）。

### `enemy_hp_multiplier(position: int, act_index: int, difficulty: String) -> float`
- **签名**：`func enemy_hp_multiplier(position: int, act_index: int, difficulty: String) -> float`
- **功能与适用状态**：敌人生命倍率（曲线项）。
- **调用方**：`stage_director.gd:468`（`curve_hp`）。**无其它调用点**。`difficulty` 参数**在函数体内未使用**（源码如此）。
- **执行原理**：O(1)，`curve_at("hp", position) * act_profile(act_index)`。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.hp_scale → curve_hp → enemy_hp_multiplier`
- **测试 / 调试**：`tests/difficulty.gd:84`（终章高于首章）。

### `enemy_damage_multiplier(position: int, act_index: int, difficulty: String) -> float`
- **签名**：`func enemy_damage_multiplier(position: int, act_index: int, difficulty: String) -> float`
- **功能与适用状态**：敌人伤害倍率（曲线项）。
- **调用方**：`stage_director.gd:473`。**无其它调用点**。`difficulty` 同样未使用。
- **执行原理**：O(1)，`curve_at("damage", position) * act_profile(act_index)`。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.damage_scale → curve_damage → enemy_damage_multiplier`
- **测试 / 调试**：`tests/difficulty.gd:82/83`（终章 / 首章 ≥ 1.5 倍）。

### `budget_multiplier(position: int, act_index: int, difficulty: String) -> float`
- **签名**：`func budget_multiplier(position: int, act_index: int, difficulty: String) -> float`
- **功能与适用状态**：威胁预算倍率（曲线项）。
- **调用方**：`stage_director.gd:484`（`pressure_value`）；`scripts/systems/spawn_director.gd:133`（`threat_budget`）。`difficulty` 未使用。
- **执行原理**：O(1)，`curve_at("budget", position) * act_profile(act_index)`。
- **状态与副作用**：无。
- **最短调用链**：`spawner.threat_budget → curve.budget_multiplier`
- **测试 / 调试**：`tests/difficulty.gd:85`、`tests/pacing.gd:309-312`。

### `swarm_budget_base() -> float`
- **签名**：`func swarm_budget_base() -> float`
- **功能与适用状态**：廉价小怪预算的基数。
- **调用方**：`scripts/systems/spawn_director.gd:201`。**无其它调用点**。
- **执行原理**：O(1)，`maxf(0.0, swarm.base)`，缺省 9.0。
- **状态与副作用**：无。
- **最短调用链**：`spawner.swarm_budget → curve.swarm_budget_base`
- **测试 / 调试**：`tests/difficulty.gd`（间接）。

### `swarm_kinds() -> Array`
- **签名**：`func swarm_kinds() -> Array`
- **功能与适用状态**：swarm 角色名单。
- **调用方**：`scripts/systems/spawn_director.gd:160`（`role_of` 的回落判据）。**无其它调用点**。
- **执行原理**：O(1)。数据缺失回落到最廉价的两个种类 `["crawler", "runner"]`（缺数据也能跑）。
- **状态与副作用**：无（返回数据内部数组的引用）。
- **最短调用链**：`spawner.role_of → curve.swarm_kinds`
- **测试 / 调试**：无专门测试。

### `swarm_hard_cap_bonus() -> int`
- **签名**：`func swarm_hard_cap_bonus() -> int`
- **功能与适用状态**：swarm 的同屏**硬安全上限**加成。
- **调用方**：`scripts/main.gd:72`（`hard_enemy_cap()` 内）。**唯一调用点**。
- **执行原理**：O(1)，`maxi(0, swarm.hard_cap_bonus)`。
  **它加的是哪个上限必须分清**：`HARD_ENEMY_CAP = 64` 是**性能/稳定护栏**，与「每幕软上限」（`director.current().cap`，26~42）不是一回事。v0.6.0 给长夜纪事额外这笔加成，是因为廉价小怪的**独立预算**会把同屏数量推高到 64 之上。**加成不是无条件的**：它是曲线里的一个显式数字（`data/difficulty.json → swarm.hard_cap_bonus`），可以随时调回 0，而旧三幕 / 猎场 / 无尽完全不受影响。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → main.hard_enemy_cap → curve.swarm_hard_cap_bonus`
- **测试 / 调试**：无专门测试（数值以 `data/difficulty.json` 为准；`tools/difficulty_report.py` 会报告）。

### `spawn_multiplier(position: int, act_index: int, difficulty: String) -> float`
- **签名**：`func spawn_multiplier(position: int, act_index: int, difficulty: String) -> float`
- **功能与适用状态**：出怪间隔的**额外收紧系数**。
- **调用方**：`stage_director.gd:306`（`chronicle_tick` 的 `growth`）。**无其它调用点**。`difficulty` 未使用。
- **执行原理**：O(1)。**压力 ∝ 1/间隔**，所以 profile 与涌潮越大，间隔越小 —— 因此写成 `curve_at("spawn", position) / maxf(0.2, act_profile(act_index))`（**除**，不是乘）。
- **状态与副作用**：无。
- **最短调用链**：`director.chronicle_tick → curve.spawn_multiplier → spawn_timer`
- **测试 / 调试**：`tests/difficulty.gd:75/76`（spawn 曲线单调不增）。

### `extra_elites(position: int, act_index: int) -> int`
- **签名**：`func extra_elites(position: int, act_index: int) -> int`
- **功能与适用状态**：曲线给的额外精英数。
- **调用方**：`stage_director.gd:286`（`chronicle_tick` 的精英爆发）。**无其它调用点**。`act_index` 未使用。
- **执行原理**：O(1)，`clampi(round(curve_at("elite", position)), 0, 4)` —— **硬顶 4**。
- **状态与副作用**：无。
- **最短调用链**：`director.chronicle_tick → curve.extra_elites → elite_requested.emit`
- **测试 / 调试**：`tests/difficulty.gd`（间接）。

### `surge_state(act_elapsed: float, difficulty: String) -> Dictionary`
- **签名**：`func surge_state(act_elapsed: float, difficulty: String) -> Dictionary`
- **功能与适用状态**：**幕内涌潮**（三层里最内的一层，短周期波动）。返回 `{budget, spawn, phase, warn_left}`。
- **调用方**：`stage_director.gd:272`（`chronicle_tick` 每帧刷新 `surge`）；`tests/difficulty.gd:320/322/324`。
- **执行原理**：O(1)。四相：
  - `period`（缺省 26 s，下限 6）、`length`（涌潮时长，夹到 `[1, period*0.6]`）、`lull`（低谷，夹到 `[0, period*0.4]`）、`warn`（预警，夹到 `[0, length]`）。
  - `cycle_pos = fmod(t, period)`；`surge_start = period - length`。
  - `cycle_pos >= surge_start` → **surge**：`budget = 1 + (cfg.budget - 1) * scale`，`spawn = 1 - (1 - cfg.spawn) * scale`；
  - `warn > 0 且 cycle_pos >= surge_start - warn` → **warn**：`warn_left = surge_start - cycle_pos`，倍率都是 1.0；
  - `lull > 0 且 cycle_pos < lull` → **lull**：`budget = cfg.lull_budget`（低于 1），`spawn = cfg.lull_spawn`（高于 1，即间隔更长=更轻松）；
  - 否则 **calm**。
  `scale` 来自 `mode_value(difficulty, "surge")`，所以炼狱的涌潮更陡。数据缺失返回恒定的 calm。
- **状态与副作用**：无（每次新建字典）。
- **最短调用链**：`main.simulate → director.tick → chronicle_tick → curve.surge_state → surge_warning.emit`
- **测试 / 调试**：`tests/difficulty.gd:320-324`（surge / lull 相位与难度缩放）。

### `windup_seconds(base: float, difficulty: String) -> float`
- **签名**：`func windup_seconds(base: float, difficulty: String) -> float`
- **功能与适用状态**：预警时长的公平护栏。
- **调用方**：**生产代码经一层包装到达**：`scripts/main.gd:1736` 的 `main.windup_seconds(base)` 是它的唯一生产调用点（`main.gd:1737` 直接 `return curve.windup_seconds(base, director.difficulty)`）；而 `main.windup_seconds` 又由 `scripts/actors/enemies/enemy_base.gd:118-119` 通过 `world.has_method("windup_seconds")` 鸭子类型调用（`value = world.windup_seconds(seconds)`）。测试侧是 `tests/difficulty.gd:103/109`。
- **执行原理**：O(1)。`max(reaction_floor, base * mode_value(difficulty, "warning"))`，`reaction_floor` 缺省 0.62 s。**方向是单向的**：数据里把预警压到 0.62 秒以下也做不到 —— 「后期更难」永远不能通过「看不清预警」来实现。
- **状态与副作用**：无。
- **最短调用链**：`enemy_base.cast → world.windup_seconds(base) → main.windup_seconds → curve.windup_seconds`
- **测试 / 调试**：`tests/difficulty.gd:103/109`（含"极短 base 被夹到下限"）。

### `windup_cap(position: int, difficulty: String) -> int`
- **签名**：`func windup_cap(position: int, difficulty: String) -> int`
- **功能与适用状态**：**长夜纪事**的同时蓄力上限。
- **调用方**：`stage_director.gd:437`；`tests/difficulty.gd:112/113/117/118/288`。
- **执行原理**：O(1)。`clampi(base + (max(1,position) - 1) / per, 1, hard)`，`base` 按难度（`story/normal/nightmare`），`per` 缺省 3（每 3 章 +1），`hard` 缺省 4。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.windup_cap → curve.windup_cap`
- **测试 / 调试**：`tests/difficulty.gd:112-118`（第 1 章 vs 第 6 章、炼狱基数 3、硬顶 4）。

### `legacy_windup_cap(stage_index: int) -> int`
- **签名**：`func legacy_windup_cap(stage_index: int) -> int`
- **功能与适用状态**：**旧三幕 / 猎场 / 无尽**的同时蓄力上限。
- **调用方**：`stage_director.gd:438`；`tests/difficulty.gd:125-138`。
- **执行原理**：O(1)，`clampi(2 + maxi(0, stage_index), 1, hard)`。
  **为什么不能套用 `windup_cap()`**：两者的"进度"口径不同。旧模式没有章节曲线，`route_position()` 对它们恒返回 1（避免与 `stage.scale` 阶梯重复计账）——那个理由对 hp/damage/budget/spawn 都成立，但**对并发上限不成立**：它跟 `stage.scale` 没关系，是纯粹的公平护栏。事故 BAL-013：v0.5.0 是 `2 + director.index`（三幕 → 2/3/4），C5 换成曲线后被 `route_position()==1` 一起抹平成恒定值。基数是字面量 2 而非按难度取值，因为旧模式上限在 v0.5.0 本来就不随难度变（**恢复原样是修回归，不是调难度**）。
- **状态与副作用**：无。
- **最短调用链**：`main.spawn_enemy → director.windup_cap → curve.legacy_windup_cap(index)`
- **测试 / 调试**：`tests/difficulty.gd:125-138`（含"两者必须不同"的回归断言）。

### `recovery_fraction(difficulty: String) -> float`
- **签名**：`func recovery_fraction(difficulty: String) -> float`
- **功能与适用状态**：每幕允许的恢复总量（按最大生命的比例）。
- **调用方**：`scripts/systems/recovery_budget.gd:38`；`scripts/main.gd:1845`（`recovery.begin_act(...)` 的入参）；`tests/difficulty.gd:462/626`。
- **执行原理**：O(1)。`recovery.per_act_fraction[difficulty]`，缺失回落 `FALLBACK.recovery`（1.0 = 不限）。
- **状态与副作用**：无。
- **最短调用链**：`main.on_act_started → recovery.begin_act(curve.recovery_fraction(difficulty), player.max_hp, act_index)`
- **测试 / 调试**：`tests/difficulty.gd:462`、`scripts/systems/recovery_budget.gd:93`（`validate_table` 也可校验）。

### `recovery_sources() -> Array`
- **签名**：`func recovery_sources() -> Array`
- **功能与适用状态**：声明了"走恢复预算"的恢复源名单。
- **调用方**：**无任何调用点**（`rg "recovery_sources"` 只命中定义）。属「声明了但零引用」的接口——目前预算的接入是各调用点自己调 `world.request_heal()` 完成的。
- **执行原理**：O(n)，`recovery.sources` 的 `duplicate()`。
- **状态与副作用**：无。
- **最短调用链**：（无）
- **测试 / 调试**：无专门测试。

### `validate() -> Array[String]`
- **签名**：`func validate() -> Array[String]`（返回**问题列表，空 = 通过**）
- **功能与适用状态**：曲线自检。供 `tests/difficulty.gd` 与 `tools/difficulty_report.py` 共用。
- **调用方**：`tests/difficulty.gd:60`。
- **执行原理**：O(章节数 × 键数 + 幕数)。检查项：
  1. `data` 空则返回空列表（缺数据不算错）；
  2. `chapter_curve` 的 `hp/damage/budget/spawn/elite/swarm` 六个键必须是数组且长度 == `positions()`；
  3. **单调性**：`spawn` 必须**单调不增**（间隔只能变小），其余必须**单调不减**；
  4. `swarm` 的终章/首章比必须 ≥ `budget` 比的 **2 倍**（否则"后期大幅增加刷怪"会退化成"开局就堆满"——实测过一次）；
  5. `damage` 终章/首章 ≥ **1.5 倍**；
  6. `act_profile.shape`（长度 ≥ 3）必须**存在至少一个谷**（比前一幕低），且**峰值必须在收尾幕**；
  7. `fairness.reaction_floor` ≥ 0.5 秒。
- **状态与副作用**：无。
- **最短调用链**：`tools/difficulty_report.py → curve.validate()` / `tests/difficulty.gd:60 → curve.validate()`
- **测试 / 调试**：`tests/difficulty.gd:60`；`tools/difficulty_report.py`。

---

## 5. map_theme.gd

`extends RefCounted`。**只改走位方式与周期事件，不加墙体、不做寻路**。三主题（数据来自 `data/maps.json`）：`frostfield` 霜原滑地（惯性）、`mire` 灰潮浅沼（周期涨潮 + 圈内减速）、`wind` 钟楼风道（预警后全场推力）。所有机制都**先给预警再生效，并且都可躲** —— 这是「无预警即死」红线的实现层保证。

`phase` 状态机：`idle → warn → active`（冰面主题不参与）。

### `setup(entry: Dictionary) -> void`
- **签名**：`func setup(entry: Dictionary) -> void`
- **功能与适用状态**：装配主题。换幕 / 开局 / 调试切图时调用。
- **调用方**：`scripts/main.gd:664`（`start_run` 复位）、`:1004`/`:1012`（无 map 声明时的默认）、`:1008`（`setup_map_theme` 里 `entry`）；`tests/v040.gd:250` 等经 `game.setup_map_theme`；`tests/dialogue_ui.gd:333` 直接调。
- **执行原理**：O(1)。**空字典是"回到默认战场"**（`id="plain"` / `name="灰石广场"` / `mechanic="none"`），而不是把上一张图的机制留在场上——这一条是专门为换幕写的。非空：抄 `id/name/mechanic`，`params` 深拷贝，`timer = interval * 0.6`（**首次事件提前 40%**，让玩家很快看到一次机制），`warn_timer=0`、`phase="idle"`、清 `zones`、`push=ZERO`、`elapsed=0`。
- **状态与副作用**：写全部成员；无信号。
- **最短调用链**：`main.setup_map_theme → map_theme.setup(entry) → apply_map_to_player`
- **测试 / 调试**：`tests/v040.gd:250-283`、`tests/dialogue_ui.gd:333`。

### `tint() -> String`
- **签名**：`func tint() -> String`
- **功能与适用状态**：地图染色（hex 字符串）。
- **调用方**：**无任何调用点**（`rg "\.tint()"` 在项目内只命中定义；`arena_view.gd:376` 的 `tint` 取的是 `world.director.current().tint`，是关卡数据不是地图主题）。这是一处「声明了但零引用」的接口。
- **执行原理**：O(1)，`params.tint` 或空串。
- **状态与副作用**：无。
- **最短调用链**：（无）
- **测试 / 调试**：无专门测试。

### `active() -> bool`
- **签名**：`func active() -> bool`
- **功能与适用状态**：当前是否有主题机制在跑。
- **调用方**：`scripts/main.gd:1009`；`scripts/ui/character_sheet.gd:126`；`scripts/systems/arena_view.gd:524`（`draw_map_theme` 的早退）；`tests/v040.gd:281`。
- **执行原理**：O(1)，`mechanic != "none"`。
- **状态与副作用**：无。
- **最短调用链**：`main.view._draw → draw_map_theme → map_theme.active`
- **测试 / 调试**：`tests/v040.gd:281`。

### `uses_inertia() -> bool`
- **签名**：`func uses_inertia() -> bool`
- **功能与适用状态**：玩家移动是否由主题接管（霜原用惯性移动）。
- **调用方**：`scripts/main.gd:1018`（`player.inertia = map_theme.uses_inertia()`）；`tests/v040.gd:251`。
- **执行原理**：O(1)，`mechanic == "ice"`。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → apply_map_to_player → player.inertia = uses_inertia()`
- **测试 / 调试**：`tests/v040.gd:251`。

### `friction() -> float`
- **签名**：`func friction() -> float`
- **功能与适用状态**：霜原的玩家摩擦系数。
- **调用方**：`scripts/main.gd:1020`（`player.inertia_friction`）。
- **执行原理**：O(1)，`params.player_friction`，缺省 1.9。
- **状态与副作用**：无。
- **最短调用链**：`main.apply_map_to_player → map_theme.friction`
- **测试 / 调试**：无专门测试（`tests/v040.gd:251` 只测 `uses_inertia`）。

### `accel() -> float`
- **签名**：`func accel() -> float`
- **功能与适用状态**：霜原的玩家加速度。
- **调用方**：`scripts/main.gd:1019`（`player.inertia_accel`）。
- **执行原理**：O(1)，`params.player_accel`，缺省 5.2。
- **状态与副作用**：无。
- **最短调用链**：`main.apply_map_to_player → map_theme.accel`
- **测试 / 调试**：无专门测试。

### `enemy_friction() -> float`
- **签名**：`func enemy_friction() -> float`
- **功能与适用状态**：霜原的敌人摩擦系数。
- **调用方**：**无任何调用点**（`rg "enemy_friction"` 只命中定义与注释）。敌人侧的惯性目前由 `main.simulate` 里的 `speed_multiplier` 近似（见 `main.gd:1612`：「冰面用速度系数近似」）。这是一处「声明了但零引用」的接口。
- **执行原理**：O(1)，`params.enemy_friction`，缺省 2.4。
- **状态与副作用**：无。
- **最短调用链**：（无）
- **测试 / 调试**：无专门测试。

### `speed_multiplier(p: Vector2) -> float`
- **签名**：`func speed_multiplier(p: Vector2) -> float`
- **功能与适用状态**：**灰潮圈内变慢**。玩家与敌人共用。
- **调用方**：`scripts/main.gd:1016`（玩家）、`:1612`（敌人，且 < 1.0 时额外叠 `slow_time`）；`tests/v040.gd:271/272`。
- **执行原理**：O(zone 数)（≤ `MAX_ZONES = 4`）。非 mire 恒 1.0；否则线性扫 `zones`，命中第一个 `distance_to(zone.p) <= zone.radius` 就返回 `params.slow`（缺省 0.55）。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → map_theme.speed_multiplier(enemy.position) → enemy.slow_time`
- **测试 / 调试**：`tests/v040.gd:271/272`（圈内减速 / 圈外不受影响）。

### `push_vector() -> Vector2`
- **签名**：`func push_vector() -> Vector2`
- **功能与适用状态**：当前帧的推力（风道）。
- **调用方**：`scripts/main.gd:1017`（玩家 `external_push`）、`:1609`（敌人，×0.75）；`tests/v040.gd:277/279`。
- **执行原理**：O(1)，返回 `push`。`push` 只在 `_tick_wind` 的 `active` 段被写、段末被清零。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → map_theme.push_vector → player.external_push`
- **测试 / 调试**：`tests/v040.gd:277/279`（预警前不给力、预警后开始推）。

### `tick(dt: float, world: Node) -> void`
- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：主题机制推进。只在 `playing`（`simulate()` 内）。
- **调用方**：`scripts/main.gd:1579`（`simulate()`）。
- **执行原理**：O(1) 分发（mire / wind 各自是 O(zone) 或 O(1)）。`mechanic == "none"` 直接返回。`elapsed += dt` 后 `match mechanic` 转交 `_tick_mire` / `_tick_wind`；`ice` 落到 `_: pass`（冰面没有周期事件，只靠 `uses_inertia` 影响手感）。
- **状态与副作用**：写 `elapsed`，其余由被调函数产生。
- **最短调用链**：`main.simulate → map_theme.tick → _tick_mire / _tick_wind`
- **测试 / 调试**：`tests/v040.gd:262-280`（经 `game.simulate` 间接）。

### `_tick_mire(dt: float, world: Node) -> void`
- **签名**：`func _tick_mire(dt: float, world: Node) -> void`（私有回调）
- **功能与适用状态**：灰潮浅沼的三相推进。触发路径：`main.simulate → map_theme.tick → _tick_mire`（前提 `mechanic == "mire"`）。
- **调用方**：`map_theme.gd:82`。**无外部调用点**。
- **执行原理**：三相：
  - `idle` 且 `timer <= 0` → `phase = "warn"`，`warn_timer = grow`（缺省 2.4 s）；**开潮眼**：数量 = `mini(4, maxi(1, zones))`，第 0 个落在**玩家附近**（逼迫走位），其余落在场地中心附近，各带 ±260/±200 的随机偏移并 clamp 进场内（留 60px 边距）；初始半径 = 满半径 × 0.35。
  - `warn` → 每帧按 `progress` 把 `zone.radius` 从 0.35 线性涨到 1.0；`warn_timer <= 0` 转 `active` 并把 `timer` 设为 `interval * 0.7`。
  - `active` → `timer` 走完转 `idle`（`timer = interval`）、清 `zones`（**「潮水停在原地一段时间后回落（只用一个计时器，避免状态无限增长）」**）。
- **状态与副作用**：写 `phase` / `timer` / `warn_timer` / `zones`（最多 4 个）/ `last_event`；**调 `world.ui.toast()`** 两次；**调 `world.audio.play_sfx("warning", -6, 0.3)`**；推进 `world.rng`。
- **最短调用链**：`main.simulate → map_theme.tick → _tick_mire → ui.toast("灰潮浅沼：预警圈亮起…")`
- **测试 / 调试**：`tests/v040.gd:262-272`。

### `_tick_wind(dt: float, world: Node) -> void`
- **签名**：`func _tick_wind(dt: float, world: Node) -> void`（私有回调）
- **功能与适用状态**：钟楼风道的三相推进。触发路径：`main.simulate → map_theme.tick → _tick_wind`（前提 `mechanic == "wind"`）。
- **调用方**：`map_theme.gd:83`。**无外部调用点**。
- **执行原理**：三相：
  - `idle` 且 `timer <= 0` → `phase = "warn"`，`warn_timer = params.warn`（缺省 1.6 s），**随机定风向** `wind_dir = Vector2.RIGHT.rotated(rng.randf_range(0, TAU))`；
  - `warn` → 倒计时归零转 `active`，`timer = params.blow`（缺省 2.6 s），`push = wind_dir * params.strength`（缺省 120）；
  - `active` → **每一帧都重写 `push`**（「只在切换那一帧给力会让玩家以为没生效」），倒计时归零清 `push` 转 `idle`（`timer = params.interval`）。
- **状态与副作用**：写 `phase` / `timer` / `warn_timer` / `wind_dir` / `push` / `last_event`；**`ui.toast`** + **`audio.play_sfx("warning", ...)`**；推进 `world.rng`。
- **最短调用链**：`main.simulate → map_theme.tick → _tick_wind → push = wind_dir * strength`
- **测试 / 调试**：`tests/v040.gd:273-281`。

### `clear() -> void`
- **签名**：`func clear() -> void`
- **功能与适用状态**：清掉瞬时状态。换幕 / 重开时调用。
- **调用方**：`scripts/main.gd:380`（`clear_combat`）、`:664`（`start_run`）；`map_theme.gd:30`（`setup({})` 内）；`tests/v040.gd:283`。
- **执行原理**：O(1)。**只清 `zones` / `push` / `phase` / `warn_timer`，不动 `id` / `name` / `mechanic` / `params` / `timer` / `elapsed`** —— 主题身份保留，只把"正在发生的事件"归零。
- **状态与副作用**：见上。
- **最短调用链**：`main.clear_combat → map_theme.clear`
- **测试 / 调试**：`tests/v040.gd:283`。

### `status_text() -> String`
- **签名**：`func status_text() -> String`
- **功能与适用状态**：HUD 的一行中文状态。
- **调用方**：`scripts/main.gd:1278/1279`（HUD 的 ambient 行）；`scripts/ui/character_sheet.gd:126`；`tests/v040.gd:261`。
- **执行原理**：O(1)。`mechanic == "none"` 返回空串（**不占 HUD 位置**）。`mire` / `wind` 按 `phase` 三态给不同文案（预警报剩余秒数、生效报当前状态、idle 报下次倒计时）。`ice` 恒返回「霜原滑地」。
- **状态与副作用**：无。
- **最短调用链**：`main._physics_process → ui.refresh → main.status_lines → map_theme.status_text`
- **测试 / 调试**：`tests/v040.gd:261`。

### `facts() -> Dictionary`
- **签名**：`func facts() -> Dictionary`
- **功能与适用状态**：结算事实，用于地图相关成就的 `on_clear` 条件。
- **调用方**：`scripts/main.gd:1347/1348`（并入 `chapter_facts()`）。
- **执行原理**：O(1)，返回 `{"map_id": id, "map_mechanic": mechanic}`。
- **状态与副作用**：无。
- **最短调用链**：`main.on_mission_finished → chapter_facts → map_theme.facts → achievements.on_clear`
- **测试 / 调试**：`tests/difficulty.gd:382`（断言 `lan_1_gate` 声明了 `map_theme` 成员）。

---

## 6. arena_view.gd

`extends Node2D`。战场渲染层：**Theater 分层顺序**（自下而上）= 底色 → 地板 → 环境陈设（碎屑）→ 大型地标 → 机制预警 `draw_map_theme` → 场地边框 → 护佑链 → 敌人/预警 → 道具/拾取/弹丸/准星。`world.view` 是 `main.gd:251` 创建的实例，`view.world = self` 由 `main.gd:252` 注入。

`tests/art_ground.gd` 是本文件陈设/地标语汇纪律的**权威守卫**（零 `draw_circle` / `draw_arc` / `draw_line`、alpha 区间、凸多边形、折线至少 3 点、确定性种子、缓存早退）。

### `sprite(key: String, p: Vector2, size: float, color: Color) -> void`
- **签名**：`func sprite(key: String, p: Vector2, size: float, color: Color) -> void`
- **功能与适用状态**：贴图绘制的小封装，缺图时回落成圆点。只在 `_draw` 内被调用（即 `playing/paused/upgrade/relic/build` 的战场态）。
- **调用方**：`arena_view.gd:446`（延时炸弹）、`:463/465`（宝箱与道具拾取）、`:480`（余烬 gem）、`:575`/`:581`（主菜单/营地立绘）。**无外部调用点**。
- **执行原理**：O(1)。`world.textures.has(key)` 决定走 `draw_texture_rect` 还是 `draw_circle`。**颜色规则**：只有 key 以 `"player"` 开头时才用传入的 `color` 着色，其余一律 `Color.WHITE`（避免把敌人/道具染色成无法辨认）。
- **状态与副作用**：无（纯绘制）。
- **最短调用链**：`main.view._draw → sprite("gem", ...)`
- **测试 / 调试**：无专门测试。

### `_scatter(rng: RandomNumberGenerator, count: int, margin: float) -> Array`
- **签名**：`func _scatter(rng: RandomNumberGenerator, count: int, margin: float) -> Array`（私有）
- **功能与适用状态**：在场地内缩边距后均匀随机撒点。**只在主题切换时调用一次**（不是逐帧）。
- **调用方**：`arena_view.gd:69/71/73`（`_dress_plain`）、`:79/81/83`（`_dress_frost`）、`:90/92`（`_dress_mire`）、`:99/101`（`_dress_wind`）。**无外部调用点**。
- **执行原理**：O(count)。`world.ARENA.grow(-margin)` 后 `randf_range` 取 x/y。
- **状态与副作用**：推进传入的 `rng`（**确定性种子 `DRESSING_SEED = 20261006`**，绝不逐帧或逐次重算——逐帧随机会闪烁）。
- **最短调用链**：`main.view._draw → ensure_dressing → _dress_plain → _scatter`
- **测试 / 调试**：`tests/art_ground.gd:183`（禁止在 `ensure_dressing` 路径上出现全局随机调用）。

### `ensure_dressing() -> void`
- **签名**：`func ensure_dressing() -> void`
- **功能与适用状态**：**按主题缓存**地生成环境陈设。每帧 `_draw` 会调，但只有 `map_theme.id` 变化时才真正重建。
- **调用方**：`arena_view.gd:389`（`_draw` 内）。
- **执行原理**：O(1) 早退（`theme_id == _dressing_theme` 直接 return）；重建时 O(44)~O(50)。固定种子 `RandomNumberGenerator.new()` + `rng.seed = DRESSING_SEED`，然后按 id 分派到四个 `_dress_*`。**数量上限 `DRESSING_MAX = 64`、无逐帧分配**。
- **状态与副作用**：写 `_dressing_theme` 与 `_dressing`（清空后重建）。
- **最短调用链**：`main.view._draw → ensure_dressing → _dress_mire`
- **测试 / 调试**：`tests/art_ground.gd:183/189`（**必须在主题未变时提前返回**——不得每帧重建）。

### `_dress_plain(rng: RandomNumberGenerator) -> void`
- **签名**：`func _dress_plain(rng: RandomNumberGenerator) -> void`（私有）
- **功能与适用状态**：灰石广场的碎屑（视觉基准）。仅在默认主题下由 `ensure_dressing` 调用。
- **调用方**：`arena_view.gd:59`。**无外部调用点**。
- **执行原理**：O(40)。三类：26 个 `crack`（碎石板裂缝，alpha 0.16–0.26）、8 个 `lampbase`（熄灭的灯座，alpha 0.22–0.30）、14 个 `ashdrift`（余烬积灰，alpha 0.11–0.18）。每条一个 `{kind, p, r, rot, a}` 字典。
- **状态与副作用**：`_dressing` 增长（≤64）；推进 `rng`。
- **最短调用链**：`ensure_dressing → _dress_plain → _dressing.append`
- **测试 / 调试**：`tests/art_ground.gd` 的 alpha 区间断言。

### `_dress_frost(rng: RandomNumberGenerator) -> void`
- **签名**：`func _dress_frost(rng: RandomNumberGenerator) -> void`（私有）
- **功能与适用状态**：霜原主题的碎屑。
- **调用方**：`arena_view.gd:56`。**无外部调用点**。
- **执行原理**：O(44)。22 个 `frostcrack`（0.18–0.28）、10 个 `frozenember`（封在冰里的余烬，**冷色棱片，刻意不用暖金圆点**，0.24–0.32）、12 个 `icesheen`（薄冰反光，0.09–0.15）。
- **状态与副作用**：同 `_dress_plain`。
- **最短调用链**：`ensure_dressing → _dress_frost`
- **测试 / 调试**：`tests/art_ground.gd`、`tests/theme_shots.gd`（固定构图截图）。

### `_dress_mire(rng: RandomNumberGenerator) -> void`
- **签名**：`func _dress_mire(rng: RandomNumberGenerator) -> void`（私有）
- **功能与适用状态**：灰潮浅沼的碎屑。**刻意不画圆、不画弧**——那是机制圈（warn/active）的语汇。
- **调用方**：`arena_view.gd:57`。**无外部调用点**。
- **执行原理**：O(38)。18 个 `dampspot`（湿痕，0.12–0.20）、20 个 `reed`（芦苇，rot 限制在 ±0.5，0.22–0.30）。
- **状态与副作用**：同前。
- **最短调用链**：`ensure_dressing → _dress_mire`
- **测试 / 调试**：`tests/art_ground.gd`。

### `_dress_wind(rng: RandomNumberGenerator) -> void`
- **签名**：`func _dress_wind(rng: RandomNumberGenerator) -> void`（私有）
- **功能与适用状态**：钟楼风道的碎屑。长痕沿**固定**主风向（`rot = 0.0`），不是运行时的 `wind_dir` —— 静态陈设若跟着机制转向，就会和预警箭头抢读。
- **调用方**：`arena_view.gd:58`。**无外部调用点**。
- **执行原理**：O(32)。24 个 `duststreak`（0.10–0.16）、8 个 `cloth`（0.18–0.26）。
- **状态与副作用**：同前。
- **最短调用链**：`ensure_dressing → _dress_wind`
- **测试 / 调试**：`tests/art_ground.gd`、`tests/theme_shots.gd`。

### `draw_dressing() -> void`
- **签名**：`func draw_dressing() -> void`
- **功能与适用状态**：把缓存的碎屑画出来。每帧 `_draw` 调用；绘制顺序在**地板之上、机制预警与敌人之下**（「不遮挡」是三条硬约束之一）。
- **调用方**：`arena_view.gd:390`（`_draw`）。
- **执行原理**：O(64)（`_dressing` 上限）。`match item.kind` 十种分支，**全部只用 `draw_polyline`（折线）与 `draw_colored_polygon`（不规则多边形）**，其中 `lampbase` 是 6 点跨 257° 的**缺口角环**（留约 100° 缺口）而非闭合圆。
  **语汇纪律由 `tests/art_ground.gd` 静态守卫强制**：本函数内不得出现 `draw_circle` / `draw_arc` / `draw_line`。
- **状态与副作用**：无。
- **最短调用链**：`main.view._draw → draw_dressing`
- **测试 / 调试**：`tests/art_ground.gd:150-164`（禁圆/弧/直线 + 必须用折线与多边形）。

### `_pts(raw: Array, o: Vector2) -> PackedVector2Array`
- **签名**：`func _pts(raw: Array, o: Vector2) -> PackedVector2Array`（私有）
- **功能与适用状态**：把相对坐标点列平移到绝对坐标。仅供地标构造器使用。
- **调用方**：`arena_view.gd:234`（`_poly`）、`:238`（`_path`）。**无外部调用点**。
- **执行原理**：O(点数)，`o + v` 逐点相加。
- **状态与副作用**：无。
- **最短调用链**：`_landmark_pier → _poly → _pts`
- **测试 / 调试**：间接由 `tests/art_ground.gd:301-318` 覆盖（顶点必须落在 `ARENA` 内）。

### `_poly(raw: Array, o: Vector2, c: String, a: float) -> void`
- **签名**：`func _poly(raw: Array, o: Vector2, c: String, a: float) -> void`（私有）
- **功能与适用状态**：登记一块填充多边形。
- **调用方**：`arena_view.gd:257`（`_contact_shadow`）、`:266/268/273/274/279`（钟楼基座）、`:288/292/294/297/299`（冰封灯柱）、`:312/319/322/323/327`（栈桥）、`:337/339/342/343/345/346/347/348`（桅杆）。**无外部调用点**。
- **执行原理**：O(点数)，`_landmarks.append({"kind":"poly", "pts":…, "c":…, "a":…})`。
  **所有多边形必须凸** —— `draw_colored_polygon` 按扇形三角化，凹多边形会画错（因此断口、旗面都拆成若干凸块）。这条由 `tests/art_ground.gd` 用 `_is_convex()` 逐点校验。
- **状态与副作用**：`_landmarks` 增长（每次主题切换清空）。
- **最短调用链**：`ensure_landmarks → _landmark_bell_footing → _poly`
- **测试 / 调试**：`tests/art_ground.gd:293-318`（凸性 + 顶点在内 + alpha 区间）。

### `_path(raw: Array, o: Vector2, c: String, a: float, w: float) -> void`
- **签名**：`func _path(raw: Array, o: Vector2, c: String, a: float, w: float) -> void`（私有）
- **功能与适用状态**：登记一条折线（受光边 / 残索 / 断桩连线）。
- **调用方**：`arena_view.gd:271/276/281`、`:291/295`、`:325`、`:341`。**无外部调用点**。
- **执行原理**：O(点数)。`{"kind":"path", "pts":…, "c":…, "a":…, "w":…}`。
  **至少 3 个点** —— 2 点的 `draw_polyline` 画出来就是一条直线段，只禁 `draw_line` 而放过它等于给直线留后门。`tests/art_ground.gd:311-314` 就是这条的执行处。
- **状态与副作用**：`_landmarks` 增长。
- **最短调用链**：`ensure_landmarks → _landmark_mast → _path`
- **测试 / 调试**：`tests/art_ground.gd:311`（2 点折线直接判失败）。

### `ensure_landmarks() -> void`
- **签名**：`func ensure_landmarks() -> void`
- **功能与适用状态**：**按主题缓存**地生成大型地标（150–400px 级建筑剪影）。每帧 `_draw` 调用，主题未变则早退。
- **调用方**：`arena_view.gd:392`（`_draw`）。
- **执行原理**：O(1) 早退；重建时按 id 分派到四个 `_landmark_*`。位置全部**硬编码**（不用随机数）——「地标是构图，构图必须可复核」。
- **状态与副作用**：写 `_landmark_theme` 与 `_landmarks`。
- **最短调用链**：`main.view._draw → ensure_landmarks → _landmark_pier`
- **测试 / 调试**：`tests/art_ground.gd:274-318`（实例化 view 后逐个调用四个构造器断言）。

### `_contact_shadow(b: Vector2, half: float) -> void`
- **签名**：`func _contact_shadow(b: Vector2, half: float) -> void`（私有）
- **功能与适用状态**：接地阴影（小块近黑）。
- **调用方**：`arena_view.gd:265`、`:287`。**无外部调用点**。
- **执行原理**：O(1)，一个 6 点六边形 `_poly`，色 `0d1116`、alpha **0.34**。面积刻意压小：**只负责"落地"，不承担体量** —— 上界 0.62 拦的正是它（一旦画重就变成"洞"，会把站在上面的暗色敌人读没，`archer` 就是全 roster 亮度最低的敌人）。
- **状态与副作用**：`_landmarks` 增长。
- **最短调用链**：`_landmark_bell_footing → _contact_shadow`
- **测试 / 调试**：`tests/art_ground.gd`（`LANDMARK_ALPHA_MAX = 0.62` 断言）。

### `_landmark_bell_footing() -> void`
- **签名**：`func _landmark_bell_footing() -> void`（私有）
- **功能与适用状态**：`plain` 主题的地标——断灯的钟楼基座。**注意：它同时登记了两处构图**，一处是出生点左下 `(206, 706)` 的钟楼基座，另一处是 `(432, 262)` 的「上半场塔基面」。
- **调用方**：`arena_view.gd:251`（`ensure_landmarks` 的默认分支）；`tests/art_ground.gd:291`（`view.call("_landmark_bell_footing")`）。
- **执行原理**：O(1)（固定 12 次登记）。构成：接地阴影 → 基座八边形 → 塔身（5 点，**不用闭合轮廓**）→ 受光边 `_path` → 两块错落的断口残石 → 残索折线 → 上半场塔基面 + 受光边。
- **状态与副作用**：`_landmarks` 增长。
- **最短调用链**：`main.view._draw → ensure_landmarks → _landmark_bell_footing`
- **测试 / 调试**：`tests/art_ground.gd:291`（凸性 / 点数 / 在 `ARENA` 内 / 同时含 poly 与 path）。

### `_landmark_ice_pillar() -> void`
- **签名**：`func _landmark_ice_pillar() -> void`（私有）
- **功能与适用状态**：`frostfield` 主题的地标——**一盏没有被点亮的灯，整体被冰包住并且已经倾倒**。
- **调用方**：`arena_view.gd:248`；`tests/art_ground.gd:291`。
- **执行原理**：O(1)（固定 9 次登记）。受光边 `_path` **刻意带一处极小的偏折**（`-29.5, -96`），因为「2 点的折线就是直线段」，折线必须真的折——这条由 `art_ground` 守卫量。另外两处：`(452, 258)` 的上半场地标。
- **状态与副作用**：`_landmarks` 增长。
- **最短调用链**：`ensure_landmarks → _landmark_ice_pillar`
- **测试 / 调试**：`tests/art_ground.gd:291`、`tests/theme_shots.gd`。

### `_landmark_pier() -> void`
- **签名**：`func _landmark_pier() -> void`（私有）
- **功能与适用状态**：`mire` 主题的地标——灰潮退去后露出的一段栈桥，越远越沉进水里。
- **调用方**：`arena_view.gd:249`；`tests/art_ground.gd:291`。
- **执行原理**：O(1)（固定 5 段 + 7 次登记）。**五段由近及远的 alpha 写成字面量数组 `PIER_FADE = [0.46, 0.41, 0.36, 0.31, 0.26]`** —— 字面量能被静态守卫逐项校验取值范围，算式 `0.46 - i*0.05` 不能（守卫看不见它的取值范围）。
- **状态与副作用**：`_landmarks` 增长。
- **最短调用链**：`ensure_landmarks → _landmark_pier`
- **测试 / 调试**：`tests/art_ground.gd:291`（逐项校验 `PIER_FADE` 在 `[LANDMARK_ALPHA_MIN, LANDMARK_ALPHA_MAX]` 内）。

### `_landmark_mast() -> void`
- **签名**：`func _landmark_mast() -> void`（私有）
- **功能与适用状态**：`wind` 主题的地标——倒下的风旗桅杆。
- **调用方**：`arena_view.gd:250`；`tests/art_ground.gd:291`。
- **执行原理**：O(1)（固定 11 次登记）。**不做收尖、不做箭镞** —— `draw_map_theme` 的 wind 分支画的正是"直线 + 箭镞"，地标一旦也收尖就会和机制预警同形；断口用错落的残片代替。桅杆是躺着的，因此影子沿杆身铺开而不是缩在脚下。旗面拆成三块凸多边形。
- **状态与副作用**：`_landmarks` 增长。
- **最短调用链**：`ensure_landmarks → _landmark_mast`
- **测试 / 调试**：`tests/art_ground.gd:291`、`tests/theme_shots.gd`。

### `draw_landmarks() -> void`
- **签名**：`func draw_landmarks() -> void`
- **功能与适用状态**：把缓存的地标画出来。**压在碎屑之上（建筑不透明），但仍在地机制预警与敌人之下。**
- **调用方**：`arena_view.gd:393`（`_draw`）。
- **执行原理**：O(地标元素数)。`kind == "poly"` → `draw_colored_polygon`；否则 `draw_polyline(pts, col, w, true)`。alpha 由 `item["a"]` 覆写进 `Color`。
  **本函数内不得出现 `draw_circle` / `draw_arc` / `draw_line`**（`tests/art_ground.gd:221-225` 强制）。
- **状态与副作用**：无。
- **最短调用链**：`main.view._draw → draw_landmarks`
- **测试 / 调试**：`tests/art_ground.gd:221-225`。

### `_draw() -> void`
- **签名**：`func _draw() -> void`（**引擎回调**）
- **功能与适用状态**：整个战场/主菜单的绘制入口。由 `main.gd:1563` 的 `view.queue_redraw()` 每物理帧请求；实际执行在 Godot 的绘制阶段。
- **调用方**：引擎回调；`scripts/main.gd:1563`（`view.queue_redraw()`）；测试 `tests/repro.gd:21`、`tests/capture.gd:15`、`tests/v060_shots.gd:23`、`tests/repro_rest.gd:83`、`tests/expansion.gd:407`、`tests/v041_shots.gd:16`、`tests/theme_shots.gd:31`、`tests/smoke.gd:234/240`。
- **执行原理**：O(敌人 + 弹丸 + 拾取 + 道具 + 地标 + 碎屑)。
  1. `is_instance_valid(world)` 守卫；铺底色 `0c141e`；
  2. **状态早退**：`world.state in ["menu","camp","dialogue","codex","settings"]` → `draw_home()` 后 **return**（菜单态不画战场）；
  3. 地板：`textures.floor` 按 256×256 分块铺（`range(48,1232,256) × range(126,730,256)`），乘 `director.current().tint * 0.7`；缺图回落 `draw_rect(world.ARENA, "17252b")`；
  4. `ensure_dressing()` → `draw_dressing()` → `ensure_landmarks()` → `draw_landmarks()` → `draw_map_theme()` → 场地边框 → `draw_ward_links()`；
  5. 三盏固定装饰灯；然后按敌人的 `has_line_warning` / `has_area_warning` / `has_ring_warning` / `has_summon_warning` **四选一**画预警（`archer` 额外两条侧线、`sentinel` 光束闪、`slow_time` 冰环）；
  6. 落焰（`world.encounters.hazards`）、延时炸弹（引信收紧圈 + 秒数）、道具生效（spin 进度弧 / flare 光池）、拾取物、轨道物、护盾、余烬 gem、弹丸（友/敌两套配色，**剩余寿命越短越淡**）；
  7. 非 story 难度画准星。
- **状态与副作用**：**会写入陈设/地标缓存**（经 `ensure_*`）；其余是纯绘制。**`queue_redraw` 不在本函数内**。
- **最短调用链**：`main._physics_process → view.queue_redraw → arena_view._draw → draw_map_theme`
- **测试 / 调试**：`tests/art_ground.gd`（层级顺序断言：`draw_dressing()` 与 `draw_landmarks()` 都必须在 `draw_map_theme()` **之前**）、`tests/capture.gd`、`tests/theme_shots.gd`、`tests/v060_shots.gd`。

### `draw_ward_links() -> void`
- **签名**：`func draw_ward_links() -> void`
- **功能与适用状态**：祭司护佑链的渲染。画在**地面之上、敌人之下**，避免盖住任何预警。
- **调用方**：`arena_view.gd:396`（`_draw`）。
- **执行原理**：O(链数)。早退条件：`world.ward` 无效或 `not enabled()`。对 `ward.link_positions(world)` 的每一对 `[from, to]` 画：外层粗线（alpha 0.30、宽 5）+ 内层细线（alpha 0.75、宽 1.5）+ 终点圆弧；**中点光点只在 `not world.effects.reduced_motion` 时画**（减少粒子时只画线不画光点，保持"能看懂"但不闪）。
- **状态与副作用**：无（`link_positions` 是只读的）。
- **最短调用链**：`main.view._draw → draw_ward_links → ward.link_positions`
- **测试 / 调试**：`tests/difficulty.gd:428`（链清空后 `link_positions` 为空，间接覆盖渲染输入）。

### `draw_map_theme() -> void`
- **签名**：`func draw_map_theme() -> void`（**本文件内会画 `draw_circle` / `draw_line` 的两个函数之一**）
- **功能与适用状态**：机制**预警**层。只在 `map_theme.active()` 时画。
- **调用方**：`arena_view.gd:394`（`_draw`）；`tests/art_ground.gd:209-213`（源码扫描，断言它在 `_draw` 中被调用且顺序在陈设/地标之后）。
- **执行原理**：O(zone 数) 或 O(1)。早退：`not theme.active()`。
  - `ice`：14 条冰面反光线 + 一层全场地淡蓝矩形；
  - `mire`：每个 zone 一个 `draw_circle` + `draw_arc` 闭合环，**`warn` 态用黄、`active` 态用绿**，`warn` 时叠「灰潮将涨」文字；
  - `wind`：`warn`/`active` 时画 5 组「直线 + 三角箭镞」，强度按相位 0.5 / 1.0，并画提示文字。
  **正因为这里用了直线与闭合圆，陈设与地标才必须避开这些形状**（见文件头三条硬约束）。
- **状态与副作用**：无。
- **最短调用链**：`main.view._draw → draw_map_theme → world.map_theme.zones`
- **测试 / 调试**：`tests/art_ground.gd:209-213`、`tests/v040.gd:262-280`（间接）。

### `draw_home() -> void`
- **签名**：`func draw_home() -> void`（私有性质的绘制入口）
- **功能与适用状态**：主菜单 / 营地背景。**仅在 `state in ["menu","camp","dialogue","codex","settings"]` 时由 `_draw` 调用**。
- **调用方**：`arena_view.gd:374`（`_draw` 的状态早退分支）。
- **执行原理**：O(1)。`art_key = "home"`（menu）或 `"camp"`（其它）有贴图就直接铺；**缺图时用代码绘制原创灯塔剪影**（20 条渐变天空带 + 3 座灯塔 + 30 点余烬）。`state == "menu"` 时额外画标题「余烬守夜人」/ `E M B E R W A T C H`、按 `world.selected_character` 取立绘与光环；营地态画较小的立绘与「灯火不熄 · 故事仍在继续」。最后统一画 `world.version`。
- **状态与副作用**：无（读 `world.selected_character` / `world.data.characters`）。
- **最短调用链**：`main.view._draw（state=="menu"） → draw_home`
- **测试 / 调试**：`tests/shots.gd` / `tests/capture.gd` 的菜单截图（间接）。

---

## 7. effects_system.gd

`extends Node2D`。粒子 / 环 / 浮字 / **连杀合并**。`world.effects` 由 `main.gd:262` 创建并 `add_child`；`main.gd:269` 接上音效出口 `effects.combo_sfx`。**并发修改中**——HEAD 上只有 6 个函数，工作树有 11 个。

成员：`particles`（上限 320）、`rings`（上限 32）、`labels`（上限 `MAX_LABELS = 60`）、`rng`、`reduced_motion`、连杀四件套（`combo_count` / `combo_center` / `combo_timer` / `combo_crit`）、`combo_sfx`。

### `burst(p: Vector2, color: Color, count: int = 8) -> void`
- **签名**：`func burst(p: Vector2, color: Color, count: int = 8) -> void`
- **功能与适用状态**：在一点炸开 n 个粒子。任何 `playing` 下的命中/爆炸/拾取都会调。
- **调用方**：`combat_system.gd:22/65/75/86/112`；`lamp_chain.gd:118`；`main.gd:1532/1651/2076`；`ally.gd:74`；测试 `tests/smoke.gd:231`、`tests/capture.gd:52`。
- **执行原理**：O(count)。**每次 append 前判 `particles.size()`，用 `mini(count, 320 - particles.size())` 限流**——不是先加后删。速度 = `Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(45, 150)`，寿命固定 0.45 s。
- **状态与副作用**：`particles` 增长（硬上限 320）；推进 `rng`。**不发 `queue_redraw`**（由 `tick` 统一做）。
- **最短调用链**：`combat.hurt_enemy → effects.burst`
- **测试 / 调试**：无专门测试（`tests/perf_probe.gd` 会大量调用以测帧时）。

### `ring(p: Vector2, radius: float, color: Color) -> void`
- **签名**：`func ring(p: Vector2, radius: float, color: Color) -> void`
- **功能与适用状态**：扩张环，半径从 `radius` 收到 0。
- **调用方**：`combat_system.gd:85/195/211`；`item_system.gd:151/160/167`；`run_inventory.gd:64`；`lamp_chain.gd:92`；`oath_bell.gd:122/143`；`altar.gd:133/142`；`main.gd:984/1226`；测试 `tests/smoke.gd:230`、`tests/capture.gd:53/72`、`tests/theme_shots.gd:66`、`tests/perf_probe.gd:79`。
- **执行原理**：O(1)。**`rings.size() < 32` 才追加**（满则静默丢弃）；寿命 0.45 s。绘制时的实际半径是 `r * (1 - life/0.6)`，alpha 是 `life/0.45`。
- **状态与副作用**：`rings` 增长（上限 32）。
- **最短调用链**：`combat.explode → effects.ring`
- **测试 / 调试**：`tests/perf_probe.gd:79`（压测）。

### `text(p: Vector2, value: String, color: Color, size: int = 17) -> void`
- **签名**：`func text(p: Vector2, value: String, color: Color, size: int = 17) -> void`
- **功能与适用状态**：普通浮字（**不可合并**）。
- **调用方**：`combat_system.gd:54/74/81`；`character_kit.gd:70`；`oath_bell.gd:144/160`；`altar.gd:134/143`；`run_inventory.gd:87/98`；`main.gd:879/894/1051/1056/1227/1366/1807/1817/1828/1870/2038/2072/2088`；测试若干。
- **执行原理**：O(1)。`labels.size() < MAX_LABELS` 才追加。**寿命由字号决定**：`size > 17` → 0.8 s，否则 0.7 s。**不写 `age` / `merge_key`** —— 因此 `tick` 里 `get("age", 99.0)` 会给它 99，`damage_number` 的合并循环第一关就把它跳过。
- **状态与副作用**：`labels` 增长（上限 60）。
- **最短调用链**：`combat.hurt_player → effects.text("-%d")`
- **测试 / 调试**：无专门测试。

### `damage_number(p: Vector2, amount: float, critical: bool = false) -> void`
- **签名**：`func damage_number(p: Vector2, amount: float, critical: bool = false) -> void`（**v0.6.0 新增**）
- **功能与适用状态**：**可合并**的伤害数字。`playing` 下每次对敌命中调用。
- **调用方**：`combat_system.gd:64`（`hurt_enemy` 内）。**唯一调用点**。
- **执行原理**：O(labels)（≤60）。**先尝试合并**：扫 `labels`，找第一个满足全部四条的条目 —— `merge_key == "damage"`、`critical` **相同**、`age <= MERGE_WINDOW (0.22)`、`distance_to(p) <= MERGE_RADIUS (52)`。命中就 `amount += `、`count += 1`、`age = 0`、寿命取 `maxf(life, 0.55)`、**位置取两者中点**（读数跟着战斗走）、重建 `value = _damage_text(item)`，然后 return。
  合并不到且未达 `MAX_LABELS` 才新建条目：暴击用金色 `ffdb73` / 字号 23 / 寿命 0.8，普通用 `f4ead6` / 17 / 0.7。
  **理由**：高 DPS 下每帧都有命中，逐次新增会在几帧内填满 60 条上限，把暴击这类真正要读的信息淹掉。**上限仍是 60：合并不提高占用，只提高同样的上限能承载的命中数。**
- **状态与副作用**：改已有 `label` 字典或 `labels` 增长。
- **最短调用链**：`main.simulate → combat.tick → hurt_enemy → effects.damage_number`
- **测试 / 调试**：无专门测试（合并语义见 `flush_combo` 与 `_damage_text` 的说明）。

### `_damage_text(item: Dictionary) -> String`
- **签名**：`func _damage_text(item: Dictionary) -> String`（私有）
- **功能与适用状态**：把 `{amount, count, critical}` 格式化成显示串。
- **调用方**：`effects_system.gd:64`（合并路径）、`:72`（新建路径）。**无外部调用点**。
- **执行原理**：O(1)。前缀 `"暴击 "`（critical 时），主体 `roundi(amount)`，`count <= 1` 不加后缀，否则 `" ×N"`。
- **状态与副作用**：无。
- **最短调用链**：`effects.damage_number → _damage_text`
- **测试 / 调试**：无专门测试。

### `note_kill(p: Vector2, critical: bool = false) -> void`
- **签名**：`func note_kill(p: Vector2, critical: bool = false) -> void`（**v0.6.0 新增**）
- **功能与适用状态**：**只累加，不播反馈**的击杀计数。`playing` 下敌人死亡时调用。
- **调用方**：`scripts/main.gd:2072`（`on_enemy_died`）。**唯一调用点**。
- **执行原理**：O(1)。首次（`combo_count == 0`）把 `combo_center` 设为 `p`，否则 `lerp(p, 0.35)` 平滑跟随；`combo_count = mini(MAX_COMBO=32, +1)`；`combo_timer = COMBO_WINDOW=0.35`；`combo_crit = combo_crit or critical`。
  **为什么只累加**：后期一次涌潮能同时死十几只，逐个播完整死亡特效 + 浮字 + 音效会既糊又卡。
- **状态与副作用**：写四个 combo 成员。
- **最短调用链**：`enemy 死亡 → main.on_enemy_died → effects.note_kill`
- **测试 / 调试**：无专门测试。

### `flush_combo(sfx: Callable = Callable()) -> int`
- **签名**：`func flush_combo(sfx: Callable = Callable()) -> int`（**返回本次合并播出的击杀数，0 = 没播**）
- **功能与适用状态**：连杀窗口到期时的合并播出。
- **调用方**：`effects_system.gd:139`（`tick` 内，传 `combo_sfx`）。`tests` 与 HUD **没有**直接调用点；`rg "flush_combo"` 在 `scripts/` 只有这两处。
- **执行原理**：O(1)。先把四个 combo 成员**取快照并清零**（防止重入），`count < COMBO_MIN (3)` 直接返回 0 —— **零星的击杀本来就有各自的命中反馈，不需要再来一条**。够 3 才：`text("清场 ×N")` + `ring(46 + 3N)` + 若 `sfx.is_valid()` 则 `sfx.call(count)`。
- **状态与副作用**：清零 combo 四件套；可能 `labels` / `rings` 增长；**回调 `sfx`**（`main.gd:269` 接的是 `audio.play_sfx("kill", -7, 0.12)`）。
- **最短调用链**：`main.simulate → effects.tick → flush_combo → combo_sfx.call → audio.play_sfx`
- **测试 / 调试**：无专门测试（返回值的注释明写是「供测试断言'合并不是把反馈吞掉'」，但当前 `tests/` 里没有对应断言）。

### `combo_pending() -> int`
- **签名**：`func combo_pending() -> int`（**v0.6.0 新增**）
- **功能与适用状态**：读当前连杀窗口里累计了几只。
- **调用方**：**无任何调用点**（`rg "combo_pending"` 只命中定义）。注释写的是「供测试与 HUD 读」，但两侧都还没接。
- **执行原理**：O(1)，返回 `combo_count`。
- **状态与副作用**：无。
- **最短调用链**：（无）
- **测试 / 调试**：无专门测试。

### `tick(dt: float) -> void`
- **签名**：`func tick(dt: float) -> void`
- **功能与适用状态**：推进所有特效并请求重绘。只在 `playing`（`simulate()` 内）。
- **调用方**：`scripts/main.gd:1658`（`simulate()`）。
- **执行原理**：三段**倒序**遍历（删除安全）：
  - `particles`：`p += v*dt`、`v *= exp(-4*dt)`（指数阻尼）、`life -= dt`，≤0 删除；
  - `rings`：只减寿命；
  - `labels`：`p.y -= 30*dt`（上浮）、`life -= dt`、**`age += dt`**（只对可合并的伤害数字有意义），≤0 删除；
  最后连杀：`combo_count > 0` 时 `combo_timer -= dt`，到期调 `flush_combo(combo_sfx)`。
  **末尾一定 `queue_redraw()`**。
  复杂度 O(粒子 + 环 + 浮字)，都有硬上限（320 / 32 / 60）。
- **状态与副作用**：修改并收缩三个容器；可能触发 `flush_combo`；`queue_redraw()`。
- **最短调用链**：`main.simulate → effects.tick → flush_combo → queue_redraw`
- **测试 / 调试**：`tests/perf_probe.gd`（帧时压测）。

### `clear() -> void`
- **签名**：`func clear() -> void`
- **功能与适用状态**：全部清空。换幕 / 重开 / 失败时调用。
- **调用方**：`scripts/main.gd:388`（`clear_combat`）。
- **执行原理**：O(1)。清三个容器 + 连杀四件套，然后 `queue_redraw()`。**不动 `reduced_motion` 与 `combo_sfx`**（那是设置项与接线，不是瞬时状态）。
- **状态与副作用**：见上。
- **最短调用链**：`main.clear_combat → effects.clear`
- **测试 / 调试**：无专门测试。

### `_draw() -> void`
- **签名**：`func _draw() -> void`（**引擎回调**）
- **功能与适用状态**：绘制粒子 / 环 / 浮字。
- **调用方**：引擎回调（由 `tick` / `clear` 里的 `queue_redraw()` 触发）。
- **执行原理**：O(粒子 + 环 + 浮字)。**`not reduced_motion` 时才画粒子**（减少动效时整段跳过）；环是 `draw_arc(p, r*(1 - life/0.6), 0, TAU, 48, c, 3, true)`；浮字用**一次描边（偏移 `(1.5, 2)`、近黑 `0.02/0.03/0.06`）+ 一次本体**两趟 `draw_string`，alpha 用 `minf(1, life*2)` 快速淡出。
- **状态与副作用**：无。
- **最短调用链**：`effects.tick → queue_redraw → effects._draw`
- **测试 / 调试**：无专门测试（视觉验收走 `tests/capture.gd`、`tests/shots.gd`）。

---

## 8. spatial_grid.gd

`extends RefCounted`。**均匀空间哈希**：查询局部碰撞/分离邻居，避免逐弹丸扫描整个敌群。每格只收录**中心**，因此查询必须扩张以包含目标最大碰撞半径。`world.grid` 由 `main.gd:217` 创建。

### `cell(p: Vector2) -> Vector2i`
- **签名**：`func cell(p: Vector2) -> Vector2i`
- **功能与适用状态**：坐标 → 格键。纯计算。
- **调用方**：`spatial_grid.gd:12`（`rebuild`）、`:17/18`（`query_rect`）。**无外部调用点**。
- **执行原理**：O(1)，`Vector2i(floori(p.x / cell_size), floori(p.y / cell_size))`，`cell_size = 96.0`。
- **状态与副作用**：无。
- **最短调用链**：`grid.rebuild → cell`
- **测试 / 调试**：无专门测试。

### `rebuild(actors: Array) -> void`
- **签名**：`func rebuild(actors: Array) -> void`
- **功能与适用状态**：**每帧重建**整张哈希表（不做增量）。
- **调用方**：`scripts/main.gd:387`（`clear_combat`）、`:1484`（进入战斗）、`:1603`（敌人轮之前）、`:1634`（弹丸之前）；测试 `tests/smoke.gd:63/71/137`、`tests/expansion.gd:77/201`。
- **执行原理**：**O(n)**，一次遍历 + 每格 `append`（均摊 O(1)）；空表先 `clear()`。跳过 `actor.dead`。
- **状态与副作用**：`cells` 被整体替换（字典内容变化，**容器本身不重建**）。
- **最短调用链**：`main.simulate → grid.rebuild(enemies) → combat.tick → grid.query_rect`
- **测试 / 调试**：`tests/smoke.gd:63/71/137`（重建后查询一致性）。

### `query_rect(bounds: Rect2) -> Array`
- **签名**：`func query_rect(bounds: Rect2) -> Array`
- **功能与适用状态**：矩形范围取候选。碰撞查询的主力。
- **调用方**：`scripts/systems/combat_system.gd:127`（**每发友方弹丸每帧一次**）；`spatial_grid.gd:26`（`query_circle`）。**外部只有一个调用点**。
- **执行原理**：`minimum = cell(bounds.position)`、`maximum = cell(bounds.end)`，然后**双重循环** `range(min.x, max.x+1) × range(min.y, max.y+1)`。复杂度 O(覆盖格数 + 命中数)；格数 = `(Δx/cell_size + 1) × (Δy/cell_size + 1)`。**对每个候选再查一次 `actor.dead`**（重建到查询之间可能有人死了）。
- **状态与副作用**：无（返回新数组，元素是引用）。
- **最短调用链**：`combat.tick → grid.query_rect → swept_circle_time`
- **测试 / 调试**：`tests/smoke.gd:142`（`query_circle` 的正确性）。

### `query_circle(p: Vector2, radius: float) -> Array`
- **签名**：`func query_circle(p: Vector2, radius: float) -> Array`
- **功能与适用状态**：圆形范围取候选。
- **调用方**：`spatial_grid.gd:30`（`separation`）；`tests/smoke.gd:142`。**`scripts/` 内只有 `separation` 一个调用点**。
- **执行原理**：O(格数 + 候选数)。先用 `query_rect(Rect2(p - ONE*radius, ONE*radius*2))` 拿矩形候选（**外接正方形**），再 `filter` 用 `distance_squared_to <= radius*radius` 精筛（免开方）。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → grid.separation → query_circle`
- **测试 / 调试**：`tests/smoke.gd:142`。

### `separation(actor: Node2D) -> Vector2`
- **签名**：`func separation(actor: Node2D) -> Vector2`
- **功能与适用状态**：局部排斥力（防止敌人重叠成一坨）。`playing` 下对每个 `phase == "approach"` 的敌人调用。
- **调用方**：`scripts/main.gd:1616`（`enemy.position += grid.separation(enemy) * 45 * dt`）。**唯一调用点**。
- **执行原理**：O(局部候选数)。查半径 = `actor.radius + 72`；对每个邻居算 `offset` 与距离，期望距离 `desired = actor.radius + other.radius + 8`，若 `distance < desired` 则累加 `direction * (1 - distance/desired)`（**线性衰减**）。**重合时的退化处理**：`distance <= 0.01` 时用 `get_instance_id()` 大小比较给一个**固定对称方向**（避免随机抖动）。最后 `limit_length(1.5)` 夹住合力。
- **状态与副作用**：无（纯读位置）。
- **最短调用链**：`main.simulate → enemy.tick → grid.separation → enemy.position +=`
- **测试 / 调试**：无专门测试。

---

## 9. encounter_system.gd

`extends RefCounted`。噩梦场地打击：**锁定坐标 → 预警 → 结算**。非模拟状态不推进计时。`world.encounters` 由 `main.gd:195` 创建。

### `reset() -> void`
- **签名**：`func reset() -> void`
- **功能与适用状态**：清空落焰并复位计时器。换幕 / 重开。
- **调用方**：`scripts/main.gd:386`（`clear_combat`）。
- **执行原理**：O(1)。`hazards.clear()`、`timer = 9`。
- **状态与副作用**：两个成员复位。
- **最短调用链**：`main.clear_combat → encounters.reset`
- **测试 / 调试**：`tests/expansion.gd:178`、`tests/story.gd:266`（都是从干净状态起算）。

### `tick(dt: float, world: Node) -> void`
- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：落焰的生成与结算。**只在 `playing`**，且在 `simulate()` 靠后位置（`main.gd:1656`）。
- **调用方**：`scripts/main.gd:1656`；测试 `tests/story.gd:268`、`tests/expansion.gd:180/185/434`。
- **执行原理**：分两段，**职责不同**：
  - **生成段只有在 `director.difficulty == "nightmare"` 才跑**：`timer -= dt`，到 0 且 `hazards.size() < 6` 时把**玩家当前位置**锁为落点、`radius = 72`、`delay = 1.4`，并重置 `timer = 9`、播 `warning` 音效。**锁定坐标 → 玩家可以走开**，这由 `tests/expansion.gd:186` 断言。
  - **结算段无条件跑**（剧情事件在任意难度都能投放落焰，见 `main.tick_mission_hazard`）。
    倒序遍历 `hazards`，`delay -= dt`，≤0 就 `pop_at(i)` 并调 `world.combat.explode(world, p, radius, 24 * director.damage_scale(), false)`。**每次结算后查 `world.state != "playing"` 立刻 return**。
- **状态与副作用**：`hazards` 增删、`timer`；写 `world.player.hp`（经 explode）；音效。
- **最短调用链**：`main.simulate → encounters.tick → combat.explode → hurt_player`
- **测试 / 调试**：`tests/story.gd:266-269`（剧情落焰任意难度可投放 + 结算后回收）、`tests/expansion.gd:178-186`（噩梦锁定坐标且可躲）、`tests/debug.gd:198`（F12 调试动作投放 3 处落焰）。

---

## 10. vision_system.gd

`extends CanvasLayer`。战场径向视野，**不遮 HUD、不模拟墙体视线**；画面缩放使用同一 1280×800 基准。`world.vision` 由 `main.gd:270` 创建并 `add_child`。

### `_ready() -> void`
- **签名**：`func _ready() -> void`（**引擎回调**）
- **功能与适用状态**：装配遮罩与提示层。节点入树时执行一次。
- **调用方**：引擎回调（`main.gd:271` 的 `add_child(vision)` 触发）。
- **执行原理**：O(1)。`layer = 1`；建 1280×800 的 `ColorRect`（`MOUSE_FILTER_IGNORE`、`z_index = 0`）挂上 `limited_vision.gdshader`；再建 `ThreatHint` 子节点并 `hint.setup(radius)`（`radius = 240.0`）。
- **状态与副作用**：写 `mask` / `material` / `hint`，并 `add_child` 两个子节点。
- **最短调用链**：`main._ready → add_child(vision) → vision._ready → hint.setup(240)`
- **测试 / 调试**：间接（所有 `vision.refresh` 的测试都依赖它已就绪）。

### `effective_radius(world: Node) -> float`
- **签名**：`func effective_radius(world: Node) -> float`
- **功能与适用状态**：当前视野半径。
- **调用方**：`vision_system.gd:30`（`refresh`）；`scripts/systems/ground_light.gd:88`（**受光层与暗幕同源**）；`tests/story.gd:257`。
- **执行原理**：O(1)，`radius * (BLACKOUT_RATIO (0.55) if world.blackout > 0 else 1.0)`。章节事件「灰雾收紧」临时缩小视野，事件结束后恢复，**不作永久惩罚**。
- **状态与副作用**：无。
- **最短调用链**：`main._physics_process → vision.refresh → effective_radius`
- **测试 / 调试**：`tests/story.gd:257`（黑场事件期间缩小）。

### `refresh(world: Node) -> void`
- **签名**：`func refresh(world: Node) -> void`
- **功能与适用状态**：每物理帧刷新可见性与 shader 参数。**菜单/结算等状态下会把遮罩隐藏**。
- **调用方**：`scripts/main.gd:1562`（`_physics_process`，**不经过 `simulate()`**，因此暂停时也在刷新）；测试 `tests/field.gd:468-499`、`tests/expansion.gd:260-287`、`tests/story.gd:259`、`tests/capture.gd:14`、`tests/theme_shots.gd:30`。
- **执行原理**：O(1)（除内部 `hint.refresh` 的扫描）。`visible = director.difficulty == "nightmare" and state in ["playing","paused","upgrade","relic","build"]` —— **只有炼狱 + 战场类状态**才显示遮罩。然后无条件写两个 shader 参数（`light_position` = 玩家位置，`vision_radius` = `effective_radius`），并转交 `hint.refresh(world, effective_radius(world))`。
- **状态与副作用**：写 `visible`、shader 参数；**转嫁给 `hint.refresh`**（那会改 `hint.marks` / `hint.field_marks`）。
- **最短调用链**：`main._physics_process → vision.refresh → threat_hint.refresh`
- **测试 / 调试**：`tests/field.gd:468-499`（炼狱 + 各状态组合）、`tests/expansion.gd:260-287`、`tests/story.gd:257-259`。

---

## 11. threat_hint.gd

`extends Control`。炼狱窄视野的**视野外预警方位提示**。只标记正在预警（`windup`/`charge`）且超出可见范围的攻击，**不显示普通敌人，也不给精确位置**；方位标记贴在视野边界上，因此不能当透视。减少粒子时保留提示但停止脉动。由 `vision_system._ready()` 创建为子节点。

常量：`MERGE_ANGLE = 0.22`、`MAX_MARKS = 6`、`VISIBLE_RATIO = 0.85`、`RING_INSET = 18.0`、`WINDUP_REFERENCE = 1.3`。

### `setup(vision_radius: float) -> void`
- **签名**：`func setup(vision_radius: float) -> void`
- **功能与适用状态**：装配尺寸与鼠标穿透。只在 `vision_system._ready()` 里调一次。
- **调用方**：`scripts/systems/vision_system.gd:21`。**唯一调用点**。
- **执行原理**：O(1)。写 `radius`、`position = ZERO`、`size = Vector2(1280, 800)`、`mouse_filter = MOUSE_FILTER_IGNORE`、`z_index = 1`、**初始 `visible = false`**。
- **状态与副作用**：见上。
- **最短调用链**：`vision_system._ready → hint.setup(240)`
- **测试 / 调试**：间接。

### `refresh(world: Node, radius_override: float = 0.0) -> void`
- **签名**：`func refresh(world: Node, radius_override: float = 0.0) -> void`
- **功能与适用状态**：每物理帧重算提示标记。**只在炼狱 + `playing` + 玩家未死时可见**。
- **调用方**：`scripts/systems/vision_system.gd:31`。**唯一调用点**。
- **执行原理**：O(n log n)（排序在 `collect` 里）。
  1. `radius_override > 0` 时更新 `radius`（**与暗幕同源**）；
  2. 抄 `reduced_motion` 与 `world.elapsed`（供 `_draw` 的脉动相位）；
  3. `visible = director.difficulty == "nightmare" and state == "playing" and not player.dead`；
  4. **不可见就清空两组标记 + `queue_redraw()` 并 return**（不残留幽灵标记）；
  5. 可见则 `visible_radius = radius * 0.85`，`marks = collect(player.position, enemies, visible_radius, ARENA, radius - 18, 6)`，`field_marks = collect_field(world, visible_radius, radius - 18, ARENA)`，`queue_redraw()`。
- **状态与副作用**：写 `radius` / `reduced_motion` / `elapsed` / `visible` / `marks` / `field_marks`；`queue_redraw()`。
- **最短调用链**：`main._physics_process → vision.refresh → hint.refresh → collect`
- **测试 / 调试**：`tests/field.gd`、`tests/expansion.gd`（经 `vision.refresh` 间接）；`tests/warnings.gd:168/174` 直接调 `collect`。

### `static func collect(origin: Vector2, enemies: Array, visible_radius: float, arena: Rect2, ring_radius: float, limit: int) -> Array[Dictionary]`
- **签名**：`static func collect(origin: Vector2, enemies: Array, visible_radius: float, arena: Rect2, ring_radius: float, limit: int) -> Array[Dictionary]`（**static**）
- **功能与适用状态**：**威胁标记的核心算法**，纯函数，无 state 依赖。
- **调用方**：`threat_hint.gd:40`（`refresh`）；`tests/warnings.gd:168/174`（直接对一个 `_ghost` 与一个 `archer` 调用）。
- **执行原理**：
  1. **O(n)** 筛选：跳过 `dead` 或 `phase not in ["windup","charge"]`；**标记源点用 `warning_position`（有区域预警时）否则用自己的 `position`**（落焰这类要标真实落点）；`distance <= visible_radius` 的**跳过**（视野内不用提示）。
  2. **`sort_custom` 按距离升序** → O(n log n)：同时预警数有上限，优先保留最近的威胁。
  3. **角合并**：O(n·limit)（limit ≤ 6）。若与已收下的某个标记夹角 `absf(angle_difference(...)) < MERGE_ANGLE (0.22)` 就丢弃，否则收下。
  4. 收下时算 `direction = Vector2.RIGHT.rotated(angle)`、`point = (origin + direction * ring_radius).clamp(arena ± 16)` —— **贴在视野边界上，不能当透视**。
- **状态与副作用**：无（纯函数，返回新数组）。
- **最短调用链**：`vision.refresh → hint.refresh → collect → sort_custom`
- **测试 / 调试**：`tests/warnings.gd:168/174`。

### `static func collect_field(world: Node, visible_radius: float, ring_radius: float, arena: Rect2) -> Array[Dictionary]`
- **签名**：`static func collect_field(world: Node, visible_radius: float, ring_radius: float, arena: Rect2) -> Array[Dictionary]`（**static**）
- **功能与适用状态**：**场地物件**提示（v0.6.0）：视野外的次灯与誓言钟。
- **调用方**：`threat_hint.gd:41`（`refresh`）。**唯一调用点**。
- **执行原理**：O(灯数 + 1) 加一次 O(k log k) 排序，硬上限 4 条。
  - 次灯：遍历 `world.lamp_chain.nodes()`，**跳过"亮着且 `snuff <= 0.05`"的**（不需要注意的灯不提示）；距离 ≤ `visible_radius` 的跳过；`kind = "lamp"`，`urgency = 1.0 if snuff > 0.05 else 0.6`（正在被吹熄的最紧急）。
  - 誓言钟：`alert = bell.tolling() or bell.timer <= 3.0`，且 `active_oaths() > 0` 才提示；`kind = "bell"`，`urgency = 1.0 if tolling() else 0.7`。
  - `sort_custom` 按距离；**结果上限 4**；同样贴边 clamp。
  - **与红色三角预警同圈绘制，但用不同形状：次灯是菱形，钟是圆环——不靠颜色区分。**
- **状态与副作用**：无（纯函数；`world` 只读）。
- **最短调用链**：`vision.refresh → hint.refresh → collect_field → lamp.is_lit`
- **测试 / 调试**：间接经 `tests/field.gd`、`tests/difficulty.gd:438-453`（灯链）。

### `static func urgency_for(enemy: Node2D) -> float`
- **签名**：`static func urgency_for(enemy: Node2D) -> float`（**static**）
- **功能与适用状态**：威胁紧急度（用于标记亮度）。
- **调用方**：`threat_hint.gd:54`（`collect` 内）。**无外部调用点**。
- **执行原理**：O(1)。`phase == "charge"` → 恒 **1.0**（冲锋阶段固定最亮，**避免每帧抖动**）；否则 `clampf(1.0 - windup / 1.3, 0.45, 1.0)` —— **剩余预警越短越亮**，下界 0.45。
- **状态与副作用**：无。
- **最短调用链**：`hint.collect → urgency_for`
- **测试 / 调试**：无专门测试。

### `static func pulse_scale(time: float, reduced_motion: bool) -> float`
- **签名**：`static func pulse_scale(time: float, reduced_motion: bool) -> float`（**static**）
- **功能与适用状态**：脉动系数。
- **调用方**：`threat_hint.gd:112`（`_draw` 内）。**无外部调用点**。
- **执行原理**：O(1)。`reduced_motion` 时**恒返回 1.0**（不做呼吸式闪烁）；否则 `0.84 + 0.16 * sin(time * TAU / 1.15)`（约 1.15 秒一个周期）。
- **状态与副作用**：无。
- **最短调用链**：`hint._draw → pulse_scale`
- **测试 / 调试**：无专门测试。

### `_draw() -> void`
- **签名**：`func _draw() -> void`（**引擎回调**）
- **功能与适用状态**：绘制两组标记。由 `refresh` 的 `queue_redraw()` 触发。
- **调用方**：引擎回调。
- **执行原理**：O(标记数)（≤ 4 + 6）。先算 `pulse = pulse_scale(elapsed, reduced_motion)`。
  - `field_marks`：alpha `(0.45 + 0.45*urgency) * pulse`。`kind == "lamp"` 画**琥珀菱形**（11px，带近黑描边 + 中心暗点）；否则画**青蓝圆环**（双环 + 中心小环）。
  - `marks`：alpha `(0.5 + 0.42*urgency) * pulse`，画一个沿 `direction` 指向的**三角箭镞**（tip 前伸 14、back 后撤 9、两侧 ±10），带近黑描边。
- **状态与副作用**：无。
- **最短调用链**：`hint.refresh → queue_redraw → hint._draw`
- **测试 / 调试**：无专门测试。

---

## 12. ground_light.gd

`extends Node2D`。**动态受光层（VF-01）**。§1.5 的归属：Floor 只负责 *Material Identity*；动态受光由 VFX / Shader / Overlay / Decal 承担，**不得烘焙进固定 floor**。这一层就是那个 Decal：画在场地（含陈设与地标）之上、**角色之下** —— 光是**躺在地上**的。`world.ground_light` 由 `main.gd:256-258` 创建。

**§1.6 的陷阱**：地面不得包含会被误读为「危险圈」的亮形状。所以这里**不画圆、不画弧、不画任何有边缘的形状** —— 光池是一张径向渐变贴图，亮度到边缘渐隐为 0。**危险圈的判别特征是清晰的边缘；光池没有边缘。** `tests/art_ground.gd` 会断言本文件的 `_draw` **与 `pool()` 的并集**里不出现 `draw_circle` / `draw_arc` / `draw_line`，且渐变必须是径向。

### `_ready() -> void`
- **签名**：`func _ready() -> void`（**引擎回调**）
- **功能与适用状态**：预生成光池贴图。节点入树时一次。
- **调用方**：引擎回调（`main.gd:258` 的 `add_child(ground_light)`）。
- **执行原理**：O(POOL_TEX²) 的贴图生成（128×128，一次性）。`_pool = make_pool()`。
- **状态与副作用**：写 `_pool`。
- **最短调用链**：`main._ready → add_child(ground_light) → ground_light._ready → make_pool`
- **测试 / 调试**：`tests/art_ground.gd:350-352`（直接调 `make_pool` 而不是走 `_ready`）。

### `_process(_dt: float) -> void`
- **签名**：`func _process(_dt: float) -> void`（**引擎回调**）
- **功能与适用状态**：**每帧请求重绘**。
- **调用方**：引擎回调。
- **执行原理**：O(1)，只调 `queue_redraw()`。
  **为什么必须自持而不挂在主控制器的 `_physics_process` 上**：第一版把它写在主控制器的物理帧里——游戏里能画，但**截图里永远不出现**：`capture.gd` 与 `theme_shots.gd` 都会调 `game.set_physics_process(false)` 冻结场景，那一行于是从不执行。而截图正是这一层唯一的验收物，所以「在游戏里能跑」不够——**它必须在被冻结的场景里也画得出来**。
- **状态与副作用**：`queue_redraw()`。
- **最短调用链**：`引擎帧 → ground_light._process → queue_redraw`
- **测试 / 调试**：`tests/perf_probe.gd:170`（`game.ground_light.visible = arm` 切换压测）。

### `static func make_pool() -> GradientTexture2D`
- **签名**：`static func make_pool() -> GradientTexture2D`（**static**）
- **功能与适用状态**：构造径向渐变光池贴图。纯构造，无 state 依赖。
- **调用方**：`ground_light.gd:38`（`_ready`）；`tests/art_ground.gd:351`。
- **执行原理**：O(1) 构造。`Gradient` 四段：offset `[0.0, 0.35, 0.72, 1.0]`，alpha `[1.0, 0.62, 0.20, 0.0]`。
  **最后一段一定要落到 0** —— 若在边缘留一个非零值，就会切出一条清晰的圆边，那正是危险圈的语汇，也正是这一层最容易犯的错。
  `fill = FILL_RADIAL`、`fill_from = (0.5,0.5)`、`fill_to = (1.0,0.5)`、尺寸 128×128。
- **状态与副作用**：无（返回新贴图）。
- **最短调用链**：`ground_light._ready → make_pool`
- **测试 / 调试**：`tests/art_ground.gd:350-360`（**真的量渐变**：`FILL_RADIAL`、offset/color 数量一致且 ≥ 2、alpha 单调不增 —— 若渐变往外反而更亮，画出来就是一圈**亮环**）。

### `pool(p: Vector2, radius: float, tint: Color, strength: float) -> void`
- **签名**：`func pool(p: Vector2, radius: float, tint: Color, strength: float) -> void`
- **功能与适用状态**：在 p 处铺一团半径 radius 的光。只在 `_draw` 内被调用。
- **调用方**：`ground_light.gd:89/94/98/106`（`_draw` 的四个光源分支）。**无外部调用点**。
- **执行原理**：O(1)。**早退**：`strength <= 0.002 or radius <= 1.0`（避免无意义的绘制调用）。`tint` **只取色相**，强度由 `strength` 决定（`clampf` 到 `[0,1]`），然后一次 `draw_texture_rect(_pool, Rect2(p - ONE*radius, ONE*radius*2), false, c)`。
  **本函数内同样禁止 `draw_circle` / `draw_arc` / `draw_line`** —— 把禁用形状放进辅助函数和放进 `_draw` 一样糟，`tests/art_ground.gd` 扫的是两者并集。
- **状态与副作用**：无。
- **最短调用链**：`ground_light._draw → pool → draw_texture_rect`
- **测试 / 调试**：`tests/art_ground.gd:333-345`（扫描 `_draw + pool` 并集）。

### `_draw() -> void`
- **签名**：`func _draw() -> void`（**引擎回调**）
- **功能与适用状态**：绘制四类光源。**只在战场态**：`world.state in ["playing","paused","upgrade","relic","build"]`；菜单/章节卡/对话层下直接 return（那时地面根本不在画面里）。
- **调用方**：引擎回调（由 `_process` 的 `queue_redraw` 触发）。
- **执行原理**：O(灯数 + 环数)，**零 new**（位置全部读实时状态，不缓存、不逐帧分配）。四个分支：
  ① **玩家提灯**：半径 `world.vision.effective_radius(world) * 0.80`（**与视野同源**），色 `(1.0, 0.84, 0.55)`，强度 `PLAYER_ALPHA = 0.22`；
  ② **亮着的次灯**：遍历 `world.actors.get_children()` 里 **`child is Lamp` 且 `is_lit()`** 的，半径 `halo * 0.85`，强度 `LAMP_ALPHA = 0.20`；
  ③ **灯芯**：`world.beacon`，半径固定 150，强度 `LAMP_ALPHA`；
  ④ **爆炸与技能余晖**：`not reduced_motion` 时遍历 `world.effects.rings`，半径 `maxf(40, r * 1.5)`，强度 `FLASH_ALPHA (0.30) * k²`（**平方衰减**：一闪即收，读起来是"炸了一下"，不是"地上多了个圈"）。
  **刻意压低强度**：它要**染**地面，不是**盖**地面 —— 一旦压过场地预警的对比度，就会把玩法信息读没。
- **状态与副作用**：无。
- **最短调用链**：`ground_light._process → queue_redraw → ground_light._draw → pool`
- **测试 / 调试**：`tests/art_ground.gd:333-348`（禁形状 + 必须用 `draw_texture_rect` + **必须出现 `effective_radius`**）、`tests/perf_probe.gd:170`。

---

## 13. character_kit.gd

`extends RefCounted`。**角色专属资源循环**（岚=余温 `heat` / 砚=弩势 `mark` / 朔=灯愿 `vow`）。设计目标：让三位主角的"打法循环"不同，而不是只有参数不同。**只读玩家状态、只写自己的资源**；资源归零与上限都有测试覆盖，不做跨局持久化。`world.kit` 由 `main.gd:219` 创建、`main.gd:325` 调 `setup(profile)`。

成员：`kit`（none/heat/mark/vow）、`resource_name`、`resource_max`、`value`、`params`、`idle_time`、`since_gain`、`marks`（敌人 instance_id → 剩余秒数）、`hits_since_mark`、`last_event`、`act_gain_multiplier`、`act_note`。

### `setup(profile: Dictionary) -> void`
- **签名**：`func setup(profile: Dictionary) -> void`
- **功能与适用状态**：装配角色资源循环。开局 / 换角色时调用。
- **调用方**：`scripts/main.gd:325`（`start_run`）。**唯一调用点**。
- **执行原理**：O(1)。`params = profile.duplicate(true)`（深拷贝，防止角色表被运行时改脏——注意 `main.gd:2050-2056` 的升级确实会**原地改 `kit.params`**）；`resource_max` 下限 1.0；`value` / `idle_time` / `since_gain` / `hits_since_mark` 归零、`marks` 清空。
- **状态与副作用**：写 10 个成员。
- **最短调用链**：`main.start_run → kit.setup(profile) → kit.kit == "heat"`
- **测试 / 调试**：`tests/v040.gd:65-66`（三角色各装配自己的循环且开局资源为 0）。

### `reset() -> void`
- **签名**：`func reset() -> void`
- **功能与适用状态**：清资源与标记，**不动 `kit` / `resource_name` / `resource_max` / `params`**。换关 / 重开用。
- **调用方**：**无任何调用点**（`rg "kit.reset"` 只命中定义；`main.gd:386` 附近的 `.reset()` 是 `encounters.reset()` 与 `metrics.reset()`）。这是一处「声明了但零引用」的接口——当前换关靠重建整局而不是复用实例。
- **执行原理**：O(1)（`marks.clear()` 是 O(标记数)）。`value` / `idle_time` / `since_gain` / `hits_since_mark` 归零、`marks` 清空。
- **状态与副作用**：见上。
- **最短调用链**：（无）
- **测试 / 调试**：无专门测试。

### `ratio() -> float`
- **签名**：`func ratio() -> float`
- **功能与适用状态**：资源百分比（0..1）。
- **调用方**：**无任何调用点**（`rg "kit.ratio"` 只命中定义；`rg "\.ratio\(\)"` 在 scripts/ 命中的是 `recovery_budget.gd` 内部自调与 `achievement_system` 的字典键）。这是一处「声明了但零引用」的接口——HUD 目前显示的是 `text()` 的数值，不是比例条。
- **执行原理**：O(1)，`clampf(value / resource_max, 0.0, 1.0)`。
- **状态与副作用**：无。
- **最短调用链**：（无）
- **测试 / 调试**：无专门测试。

### `text() -> String`
- **签名**：`func text() -> String`
- **功能与适用状态**：HUD 资源行，**只有数值与上限**。
- **调用方**：`scripts/main.gd:1302`（`kit_text()`）、`:1310`（`kit_resource_text()`）；`scripts/ui/hud_layer.gd:175`（经 `world.kit_resource_text()`）；`tests/acts.gd:440`。
- **执行原理**：O(1)。`kit == "none"` 返回空串（不占 HUD）；否则 `"%s %d/%d"`。
  **本幕增益说明被刻意排除在这一行之外**（见 `act_note_text`）——合在一起会把资源行撑出屏幕（2026-09-29 实机截图：金色文字越过右栏边界）。
- **状态与副作用**：无。
- **最短调用链**：`main._physics_process → ui.refresh → hud_layer.kit_label.text = kit.text()`
- **测试 / 调试**：`tests/acts.gd:440`（**资源行不得含 `·`** —— 那是长句被塞进来的标志）。

### `act_note_text() -> String`
- **签名**：`func act_note_text() -> String`
- **功能与适用状态**：本幕的角色资源增益说明。**入口独立于 `text()`**。
- **调用方**：`scripts/main.gd:1306`（`kit_act_note()`）；`scripts/ui/character_sheet.gd:133`；测试 `tests/acts.gd:441/442/443`、`tests/dialogue_ui.gd:465`（都经 `game.kit_act_note()`）。
- **执行原理**：O(1)，返回 `act_note`。
- **状态与副作用**：无。
- **最短调用链**：`main.kit_act_note → kit.act_note_text → 状态页「场地与章节」`
- **测试 / 调试**：`tests/acts.gd:441-443`（说明与幕数据的 `kit.note` 一致、且可从状态页读到）。

### `on_hit(world: Node, enemy: Node2D, distance: float) -> void`
- **签名**：`func on_hit(world: Node, enemy: Node2D, distance: float) -> void`
- **功能与适用状态**：造成伤害时的积攒钩子。`playing`。
- **调用方**：`scripts/systems/combat_system.gd:60`（`hurt_enemy` 内，且仅在 `enemy.take_damage` 返回 true 后）。**唯一调用点**。
- **执行原理**：O(1)。
  - `heat`：`_gain(gain_hit)`（缺省 6.0）。
  - `mark`：`hits_since_mark += 1`；**`distance >= long_range`（缺省 320）才给弩势**（远距命中才积攒）；累计到 `mark_every`（缺省 5）且目标存活 → 清零计数、把目标 instance_id 写进 `marks`（时长 `mark_time`，缺省 3.0）、`last_event = "标印"`、`effects.text("标印")`。
  - `vow` / `none`：什么都不做。
- **状态与副作用**：`value` / `since_gain` / `hits_since_mark` / `marks` / `last_event`；`effects.text`。
- **最短调用链**：`main.simulate → combat.tick → hurt_enemy → kit.on_hit`
- **测试 / 调试**：`tests/v040.gd:71/86/89`（岚积攒、砚远距积攒、砚每 5 次给标印）。

### `on_kill(world: Node) -> void`
- **签名**：`func on_kill(world: Node) -> void`
- **功能与适用状态**：击杀时的积攒钩子。`playing`。
- **调用方**：`scripts/main.gd:2075`（`on_enemy_died`）。**唯一调用点**。
- **执行原理**：O(1)。`heat` → `_gain(gain_kill)`（缺省 12.0）；`vow` → `_gain(gain_kill)`（缺省 1.0）；`mark` **不因击杀积攒**。
- **状态与副作用**：`value` / `since_gain`。
- **最短调用链**：`enemy 死亡 → main.on_enemy_died → kit.on_kill`
- **测试 / 调试**：`tests/v040.gd:68-105`（间接）。

### `set_act_modifier(modifier: Dictionary) -> void`
- **签名**：`func set_act_modifier(modifier: Dictionary) -> void`
- **功能与适用状态**：幕级的「角色能力协同」——某些幕专门让某个循环转得更快（例如余温积攒 +50%）。
- **调用方**：`scripts/main.gd:1838`（`on_act_started` 里 `kit.set_act_modifier(act.get("kit", {}))`）。**唯一调用点**。
- **执行原理**：O(1)。`act_gain_multiplier = maxf(0.2, modifier.gain)`（**下限 0.2**，防止数据写 0 或负数把积攒彻底掐死）；`act_note = modifier.note`。
- **状态与副作用**：写两个成员。
- **最短调用链**：`director.act_started → main.on_act_started → kit.set_act_modifier → act_gain_multiplier`
- **测试 / 调试**：`tests/acts.gd:416-437`（每幕 `gain >= 1.0`、切幕后倍率真的生效）、`tests/dialogue_ui.gd:465`。

### `_gain(amount: float) -> void`
- **签名**：`func _gain(amount: float) -> void`（私有）
- **功能与适用状态**：所有积攒的唯一出口。**乘幕倍率**。
- **调用方**：`character_kit.gd:61/65/74/76/102/132`（`on_hit` / `on_kill` / `tick` 的 vow 分支 / `near_controlled`）。**无外部调用点**。
- **执行原理**：O(1)，`value = minf(resource_max, value + amount * act_gain_multiplier)`；并把 `since_gain = 0.0`（重置衰减延迟）。
- **状态与副作用**：`value` / `since_gain`。
- **最短调用链**：`kit.on_kill → _gain(12.0 * act_gain_multiplier)`
- **测试 / 调试**：`tests/acts.gd:436`（经 `act_gain_multiplier` 断言）。

### `tick(dt: float, world: Node) -> void`
- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：每帧推进。只在 `playing`（`simulate()` 内，且在 `player.tick` 之后）。
- **调用方**：`scripts/main.gd:1576`（`simulate()`）；`tests/v040.gd:73/98`。
- **执行原理**：按 kit 三分支：
  - `heat`：`since_gain += dt`，超过 `decay_delay`（缺省 1.5 s）后按 `decay`（缺省 4.0/秒）线性衰减，**下限 0**。
  - `vow`：`player.velocity.length() <= still_speed`（缺省 12.0）时 `idle_time += dt`，否则 `idle_time = 0`；累计到 `gain_interval`（缺省 2.5 s）就 `_gain(1.0)` 并清零。**鼓励守位而不是一直跑。**
  - `mark`：O(标记数) 遍历 `marks` 递减剩余秒数，收集到期 id 后 `erase`（**两趟写法，避免在遍历中删字典**）。
- **状态与副作用**：`value` / `since_gain` / `idle_time` / `marks`。
- **最短调用链**：`main.simulate → kit.tick → _gain`
- **测试 / 调试**：`tests/v040.gd:73`（岚脱战后衰减）、`:98`（朔原地站稳积攒）、`tests/v040.gd:400-403`（**暂停时资源不推进**）。

### `damage_multiplier(enemy: Node2D) -> float`
- **签名**：`func damage_multiplier(enemy: Node2D) -> float`
- **功能与适用状态**：标记判定——砚对被标印的目标造成额外伤害。
- **调用方**：`scripts/systems/combat_system.gd:41`（`hurt_enemy` 内）。**唯一调用点**。
- **执行原理**：O(1)（字典 `has`）。非 `mark` 或目标无效返回 1.0；`marks.has(instance_id)` 返回 `mark_bonus`（缺省 1.15），否则 1.0。
- **状态与副作用**：无（**不消费标记**，标记只按时间过期）。
- **最短调用链**：`combat.hurt_enemy → kit.damage_multiplier → amount *= 1.15`
- **测试 / 调试**：`tests/v040.gd:86-95`（间接）。

### `spend_all() -> float`
- **签名**：`func spend_all() -> float`
- **功能与适用状态**：消耗全部资源并返回消耗量。技能释放入口。
- **调用方**：`scripts/main.gd:1543`（`use_skill`）。**唯一调用点**。
- **执行原理**：O(1)。**先取快照再清零**，返回的是清零前的值——因此 0 资源也能放技能（`combat.cast_skill(world, 0.0)` 是最小效果）。
- **状态与副作用**：`value = 0.0`。
- **最短调用链**：`玩家按 E → main._input → main.use_skill → kit.spend_all → combat.cast_skill`
- **测试 / 调试**：`tests/v040.gd:77-82/91-95/101-105`（三角色技能后资源归零）。

### `mark_count() -> int`
- **签名**：`func mark_count() -> int`
- **功能与适用状态**：当前标印数。
- **调用方**：`tests/v040.gd:89`。**`scripts/` 内无调用点**。
- **执行原理**：O(1)，`marks.size()`。
- **状态与副作用**：无。
- **最短调用链**：（仅测试）
- **测试 / 调试**：`tests/v040.gd:89`（砚每 5 次命中至少 1 个标印）。

### `near_controlled() -> void`
- **签名**：`func near_controlled() -> void`
- **功能与适用状态**：朔的被动下半句——贴住被迟缓的敌人也能积攒。
- **调用方**：`scripts/main.gd:1679`（`kit_near_controlled()` 内，按 **2.5 秒一次**的口径喂）。
  **注意这行注释的历史**：上半句从 v0.4.0 起**没有被任何地方调用过**（只有定义、没有调用点，等于那位角色的被动少了一半），v0.6.0 才接上。
- **执行原理**：O(1)。非 `vow` 直接返回；否则 `_gain(gain_near_slow)`（缺省 1.0）。
- **状态与副作用**：`value` / `since_gain`。
- **最短调用链**：`main.simulate → kit_near_controlled → kit.near_controlled → _gain`
- **测试 / 调试**：无专门测试（`tests/v040.gd:98` 测的是原地站稳那条路径）。

---

## 14. recovery_budget.gd

`extends RefCounted`。**每幕恢复共享预算（v0.6.0）**：给所有"回玩家生命"的通道加一个共享上限。v0.5.0 的查因是各恢复源**彼此之间没有任何共享预算**，而敌人伤害又是常数，于是"每幕开始把血补满，然后站着打"成为最优解。`world.recovery` 由 `main.gd:202` 创建、`main.gd:672` 调 `setup(curve, difficulty)`。

不计入预算的（有意为之，写进 `data/difficulty.json` 的 rationale）：生命上限提升带来的那部分（那是构筑，不是恢复）、灯芯修补（那是任务目标）、剧情奖励的固定回血（叙事奖励不该被配给）。

### `setup(curve, mode: String) -> void`
- **签名**：`func setup(curve, mode: String) -> void`（**第一个参数 `curve` 源码未声明类型**）
- **功能与适用状态**：开局装配。**曲线缺失时 `enabled = false`，所有恢复不限量**（保持 v0.5.0 行为，缺数据也能跑）。
- **调用方**：`scripts/main.gd:672`。**唯一调用点**。
- **执行原理**：O(1)。`enabled = curve != null and not curve.data.is_empty()`；`fraction = curve.recovery_fraction(mode) if enabled else 0.0`。**直接读 `curve.data`**，这是本文件对 `difficulty_curve` 的一处紧耦合。
- **状态与副作用**：写 `difficulty` / `enabled` / `fraction` / `capacity` / `spent` / `act_index`。
- **最短调用链**：`main.start_run → recovery.setup(curve, director.difficulty)`
- **测试 / 调试**：`tests/difficulty.gd:460-462`（纪事下启用且容量 = `recovery_fraction("normal") * max_hp`）。

### `begin_act(ratio_in: float, max_hp: float, index: int) -> void`
- **签名**：`func begin_act(ratio_in: float, max_hp: float, index: int) -> void`
- **功能与适用状态**：进入新的一幕：预算按当前最大生命**重新计算并回满**。
- **调用方**：`scripts/main.gd:1845`（`on_act_started`）；`tests/difficulty.gd:626`。
- **执行原理**：O(1)。`fraction = maxf(0.0, ratio_in)`、`act_index = index`、`spent = 0`、`last_clipped = 0`、`capacity = fraction * maxf(1.0, max_hp)`。
  **max_hp 在幕间可能因休整/升级变高，所以每幕都要重算，不能只在开局算一次。** 而 `fraction` 按**比例**而不是固定值，则让回血价值随章节自动缩水 —— 这正是反滚雪球要的效果。
- **状态与副作用**：写 5 个成员。
- **最短调用链**：`director.act_started → main.on_act_started → recovery.begin_act`
- **测试 / 调试**：`tests/difficulty.gd:495-497`（换幕后 `act_index` 跟上、`spent` 归零、不再耗尽）。

### `remaining() -> float`
- **签名**：`func remaining() -> float`
- **功能与适用状态**：本幕剩余预算。
- **调用方**：`scripts/main.gd:1932`（升级面板的**预览**：`minf(wanted, recovery.remaining())`）；`recovery_budget.gd:59/65/75/89`（内部自调）。
- **执行原理**：O(1)，`maxf(0.0, capacity - spent)`。
- **状态与副作用**：无。
- **最短调用链**：`main.show_upgrade → rest_preview → recovery.remaining`
- **测试 / 调试**：`tests/difficulty.gd:471`（间接）。

### `exhausted() -> bool`
- **签名**：`func exhausted() -> bool`
- **功能与适用状态**：预算是否已耗尽。
- **调用方**：`recovery_budget.gd:86`（`status_text` 内）；`tests/difficulty.gd:473/476/480/497`。**`scripts/` 内无外部调用点**（`main.gd` 走的是 `remaining()`）。
- **执行原理**：O(1)。`not enabled` 恒 false；否则 `remaining() <= 0.001`（浮点容差）。
- **状态与副作用**：无。
- **最短调用链**：（仅测试与 HUD 文案）
- **测试 / 调试**：`tests/difficulty.gd:473/476/480`（一次回血吃不光、反复回血最终用尽、总量不超预算）。

### `ratio() -> float`
- **签名**：`func ratio() -> float`
- **功能与适用状态**：预算剩余比例。
- **调用方**：`recovery_budget.gd:88`（`status_text` 内）。**`scripts/` 与 `tests/` 里没有任何外部调用点**。
- **执行原理**：O(1)。**未启用或 `capacity <= 0` 时返回 1.0**（而非 0）—— 缺预算语义上等于"不限"，返回 0 会读成"一点都没有"。否则 `clampf(remaining()/capacity, 0, 1)`。
- **状态与副作用**：无。
- **最短调用链**：`recovery.status_text → ratio`
- **测试 / 调试**：无专门测试。

### `request(amount: float) -> float`
- **签名**：`func request(amount: float) -> float`（**返回实际允许的量**）
- **功能与适用状态**：申请恢复。**所有回玩家生命的通道都必须走它并消费返回值。**
- **调用方**：`scripts/main.gd:340`（`heal_gate`）。`heal_gate` 由 `main.gd:329` 作为 `Callable` 装到 `player.heal_gate`，`player.gd:103-104` 在 `heal()` 里 `clampf(gate.call(needed), 0.0, needed)` —— **这就是全部恢复源的统一入口**。
- **执行原理**：O(1)。`amount <= 0` 返回 0；`not enabled` 原样返回（v0.5.0 行为）；否则 `allowed = minf(amount, remaining())`、`spent += allowed`、`last_clipped = maxf(0.0, amount - allowed)`，返回 `allowed`。
  **预算耗尽后恢复量为 0，但不阻止玩家继续捡补给**（补给留在背包里，下一幕预算回满时仍可用）—— 所以这不是"删掉恢复"，而是"把它变成资源抉择"。
- **状态与副作用**：`spent` / `last_clipped` 增长。
- **最短调用链**：`run_inventory.use_supply("heal") → player.heal(45) → heal_gate → recovery.request → 可能返回 0`
- **测试 / 调试**：`tests/difficulty.gd:486-488`（预算用尽时回复药不消耗、留在背包）。

### `status_text() -> String`
- **签名**：`func status_text() -> String`
- **功能与适用状态**：HUD 的一行状态，**只在预算吃紧时才显示**，避免常驻噪音。
- **调用方**：`scripts/main.gd:1270/1271`（actionable 行）。**唯一调用点**。
- **执行原理**：O(1)。**三重早退**：`not enabled` / `capacity <= 0` / `act_index < 0` 都返回空串。`act_index < 0` 那条尤其重要——那表示还没进入任何一幕（章节卡/菜单阶段），此时若不拦住就会显示成"本幕恢复已用尽"，一个玩家还没开始就被判死刑的假状态。耗尽时返回「本幕恢复已用尽（N/N）」；`ratio() <= 0.34` 时返回「本幕恢复 N/M」；其余返回空串。
- **状态与副作用**：无。
- **最短调用链**：`main.status_lines → recovery.status_text`
- **测试 / 调试**：无专门测试（阈值 0.34 无断言）。

### `static func validate_table(table: Dictionary) -> Array[String]`
- **签名**：`static func validate_table(table: Dictionary) -> Array[String]`（**static**，返回问题列表）
- **功能与适用状态**：自检——预算必须随难度单调不增，否则"炼狱更简单"。
- **调用方**：**无任何调用点**（`rg "validate_table"` 全项目只命中定义）。它是对 `difficulty_curve.validate()` 的对称设计，但还没接进那条自检链。
- **执行原理**：O(3)。按 `["story","normal","nightmare"]` 顺序两两比较，`current > previous + 0.0001` 就记一条问题（容差 1e-4 防浮点误报）。
- **状态与副作用**：无。
- **最短调用链**：（无）；若要接上，目标位置是 `tests/difficulty.gd` 或 `tools/difficulty_report.py`
- **测试 / 调试**：无专门测试。

---

## 15. item_system.gd

`extends RefCounted`。**主动道具系统（v0.4.0 C34/C40）**：两个槽位、冷却制、全部参数来自 `data/items.json`。`world.items` 由 `main.gd:220` 创建、`main.gd:221` 调 `setup(data.items)`。

生命周期与清理（必须成立）：只在 `state == "playing"` 时 tick/使用；暂停、剧情、升级、结算完全不推进；换幕/重开/失败一律 `clear()`。

### `setup(items_data: Variant, slot_count: int = 2) -> void`
- **签名**：`func setup(items_data: Variant, slot_count: int = 2) -> void`
- **功能与适用状态**：装配道具表与初始槽位。开局。
- **调用方**：`scripts/main.gd:221`。**唯一调用点**。
- **执行原理**：O(道具数 × 2)。`items_data` 可以是 Dictionary（取 `items` 键）或 Array（直接当表）。填 `slot_actions`（来自 `slot_keys` 数据）、`owned`（`start_owned` 的道具）、`cooldowns`（有 `cooldown` 字段的初始化为 0）。**槽位填充只取 `start_owned` 的**，`slots.size() >= slot_count` 就 `break`。**绝不在这里写键名**（那是文本，不是动作）。
- **状态与副作用**：写 `catalog` / `slot_actions` / `owned` / `cooldowns` / `slots`。
- **最短调用链**：`main._ready → items.setup(data.items)`
- **测试 / 调试**：`tests/v040.gd:115-116`（开局拥有寒冰剑、两槽位）。

### `definition(id: String) -> Dictionary`
- **签名**：`func definition(id: String) -> Dictionary`
- **功能与适用状态**：按 id 查道具定义。
- **调用方**：`item_system.gd:80`（`grant`）、`:108`（`use`）、`:252`（`status_text`）；`scripts/main.gd:2270`（商店购买校验）。
- **执行原理**：**O(道具数) 线性扫描**（无索引字典）。查不到返回 `{}`。
- **状态与副作用**：无（返回内部字典引用）。
- **最短调用链**：`main.buy_item → items.definition(id)`
- **测试 / 调试**：无专门测试（间接）。

### `count_owned() -> int`
- **签名**：`func count_owned() -> int`
- **功能与适用状态**：已拥有道具数。
- **调用方**：`tests/v040.gd:158`。**`scripts/` 内无调用点**（`scripts/main.gd:2263` 用的是 `items.purchasable()`）。
- **执行原理**：O(1)，`owned.size()`。
- **状态与副作用**：无。
- **最短调用链**：（仅测试）
- **测试 / 调试**：`tests/v040.gd:158`（换幕清理后已拥有道具保留）。

### `owns(id: String) -> bool`
- **签名**：`func owns(id: String) -> bool`
- **功能与适用状态**：是否拥有。
- **调用方**：`item_system.gd:80/95`、`:266`（`purchasable`）；`scripts/main.gd:2271`；`tests/v040.gd:115/131`。
- **执行原理**：O(1)，`bool(owned.get(id, false))`。
- **状态与副作用**：无。
- **最短调用链**：`main.buy_item → items.owns(id)`
- **测试 / 调试**：`tests/v040.gd:115/131`。

### `grant(id: String) -> bool`
- **签名**：`func grant(id: String) -> bool`
- **功能与适用状态**：商店/奖励获得道具。
- **调用方**：`scripts/main.gd:2273`（`buy_item`）。**唯一调用点**。
- **执行原理**：O(道具数)（调 `definition`）。**定义不存在或已拥有 → 返回 false**。否则 `owned[id] = true`；**槽位策略：优先填空槽（`slots.size() < 2`），否则替换第二个槽**（保留第一个槽的直觉）；`cooldowns` 里没有就初始化为 0。
- **状态与副作用**：`owned` / `slots` / `cooldowns`；返回 true 表示真的拿到了。
- **最短调用链**：`main.buy_item → items.grant(id) → slots[1] = id`
- **测试 / 调试**：`tests/v040.gd:158`（间接）；商店路径在 `tests/expansion.gd` 里间接覆盖。

### `cooldown_left(id: String) -> float`
- **签名**：`func cooldown_left(id: String) -> float`
- **功能与适用状态**：剩余冷却秒数。
- **调用方**：`item_system.gd:95`（`ready`）；`:253`（`status_text`）。**无外部调用点**。
- **执行原理**：O(1)，`maxf(0.0, cooldowns.get(id, 0.0))`（缺省 0 = 就绪）。
- **状态与副作用**：无。
- **最短调用链**：`items.use → items.ready → cooldown_left`
- **测试 / 调试**：间接。

### `ready(id: String) -> bool`
- **签名**：`func ready(id: String) -> bool`
- **功能与适用状态**：是否可用。
- **调用方**：`item_system.gd:105`（`use` 的守卫）。**无外部调用点**；`tests/v040.gd:115/128` 直接断言。
- **执行原理**：O(1)，`owns(id) and cooldown_left(id) <= 0.0`。
- **状态与副作用**：无。
- **最短调用链**：`玩家按 Z → main._input → items.use_slot → items.use → ready`
- **测试 / 调试**：`tests/v040.gd:115/128`。

### `use_slot(world: Node, index: int) -> bool`
- **签名**：`func use_slot(world: Node, index: int) -> bool`
- **功能与适用状态**：按槽位使用。**只在 `playing`**（守卫在 `use` 里）。
- **调用方**：`scripts/main.gd:1525/1526`（`item_1` / `item_2` 按键）。**唯一调用点**；`tests/v040.gd:121/134/145/151/155`。
- **执行原理**：O(1)。`index` 越界返回 false；否则取 `slots[index]` 转交 `use`。**返回值用于按键盘口**。
- **状态与副作用**：见 `use`。
- **最短调用链**：`玩家按 Z → main._input → items.use_slot(self, 0) → items.use`
- **测试 / 调试**：`tests/v040.gd:121/134/145/151/155`。

### `use(world: Node, id: String) -> bool`
- **签名**：`func use(world: Node, id: String) -> bool`
- **功能与适用状态**：**道具使用的核心**。
- **调用方**：`item_system.gd:102`（`use_slot`）；`tests/v040.gd:142/172`。
- **执行原理**：O(道具数 + pending 数)。分支顺序**是刻意的**：
  1. `world.state != "playing" or not ready(id)` → false；
  2. `kind == "bomb"` 且场上有自己投出的炸弹 → **提前引爆**（`pending.duplicate()` 遍历，引爆最早那枚）、写冷却、记 `history`、`world.achieve("item_used", {..., "early": true, ...})`、**立即 return true**（**引爆后本次按键就结束，不叠加新炸弹**）；
  3. **上限护栏**：`pending_count() >= MAX_ACTIVE_ITEMS (8)` → `cap_blocked += 1`，首次还 `ui.toast` 一次，**返回 false 且不写冷却、不记 history、不播音效**（否则玩家会为一次没有发生的效果付出代价）。护栏**放在提前引爆之后**（引爆是减少占用，任何时候都该允许）、**放在写冷却之前**（被拒时不能扣冷却）；
  4. 写冷却，按 `kind` 分派：`spin` → `_use_spin`；`bomb` → 追加到 `pending`（带 `from`/`to`/`flight`/`fuse`/`radius`/`damage` 全套）；`flare` → 追加到 `actives`；`shock` → `_use_shock`；`_` → 返回 false；
  5. 非 bomb 再写一次冷却（bomb 在第 4 步已写）；`history.append(id)`；播 `skill` 音效；返回 true。
- **状态与副作用**：`cooldowns` / `pending` / `actives` / `history` / `cap_blocked` / `_cap_warned`；`ui.toast`；`audio.play_sfx`；`world.achieve(...)`；`effects.ring`（经 `_use_*`）。
- **最短调用链**：`玩家按 X → main._input → items.use_slot(1) → items.use → _use_spin`
- **测试 / 调试**：`tests/v040.gd:121-177`（全套：投掷、提前引爆、自然引爆、上限拒绝三次、清理）、`tests/expansion.gd`。

### `_use_spin(world: Node, id: String, entry: Dictionary) -> void`
- **签名**：`func _use_spin(world: Node, id: String, entry: Dictionary) -> void`（私有）
- **功能与适用状态**：旋转斩的装配阶段。触发路径：`items.use → match kind == "spin" → _use_spin`。
- **调用方**：`item_system.gd:132`。**无外部调用点**。
- **执行原理**：O(1)。往 `actives` 追加 `{item, kind:"spin", p, radius, left, total, damage, slow}`；`effects.ring`；`ui.toast`。**实际伤害由 `tick` 里逐帧的 `_apply_spin` 结算**。
- **状态与副作用**：`actives` 增长；`effects.ring`；`ui.toast`。
- **最短调用链**：`items.use → _use_spin → actives.append`
- **测试 / 调试**：`tests/v040.gd:121-128`。

### `_use_shock(world: Node, id: String, entry: Dictionary) -> void`
- **签名**：`func _use_shock(world: Node, id: String, entry: Dictionary) -> void`（私有）
- **功能与适用状态**：冲击道具——**即时结算**（不是持续效果）。触发路径：`items.use → match kind == "shock" → _use_shock`。
- **调用方**：`item_system.gd:140`。**无外部调用点**。
- **执行原理**：**O(n)**。调 `combat.explode(...)`（伤害与爆炸视觉都在那里），再遍历 `world.enemies` 给范围内敌人叠 `slow_time`（**这一步 explode 不做**），最后 `effects.ring`。`id` 参数未使用。
- **状态与副作用**：经 explode 改敌人生命 / 玩家生命 / 可能打灭次灯；改 `enemy.slow_time`；`effects.ring`。
- **最短调用链**：`items.use → _use_shock → combat.explode → hurt_enemy`
- **测试 / 调试**：无专门测试（`data/items.json` 里当前无 `kind == "shock"` 的条目也未可知，以数据为准）。

### `detonate(world: Node, bomb: Dictionary) -> void`
- **签名**：`func detonate(world: Node, bomb: Dictionary) -> void`
- **功能与适用状态**：**提前引爆与到时引爆共用的回收路径**，保证两条路径都能回收。
- **调用方**：`item_system.gd:115`（`use` 的提前引爆）、`:183`（`tick` 的引信到期）。**无外部调用点**。
- **执行原理**：O(pending 数)（`erase` 是线性查值）。**先 `pending.erase(bomb)` 再结算**（保证即使 explode 里出错也不会留悬挂条目）；落点取 `bomb.get("p", bomb.to)`（**飞行中引爆按当前位置，落地后按落点**）；`combat.explode(...)` + `effects.ring(bomb.to, ...)` + 播 `boss` 音效。
- **状态与副作用**：`pending` 缩短；经 explode 的全部副作用。
- **最短调用链**：`items.tick（引信到 0） → detonate → combat.explode`
- **测试 / 调试**：`tests/v040.gd:145-153`（提前引爆与自然引爆两条路径都回收）。

### `tick(dt: float, world: Node) -> void`
- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：**所有计时都走这里**。只在 `playing`（`simulate()` 内）。
- **调用方**：`scripts/main.gd:1578`（`simulate()`）；`tests/v040.gd:138`（间接）。
- **执行原理**：O(冷却数 + pending 数 + actives 数 + 敌人数)。
  1. 全部冷却递减（`maxf(0, _ - dt)`）；
  2. **倒序**遍历 `pending`：`age += dt`、`flight`/`fuse` 递减、位置按 `progress = clampf(1 - flight/flight_total, 0, 1)` 在 `from → to` 之间 `lerp`（**飞行段插值，落地后停在落点等引信**）；`fuse <= 0` 就 `detonate` + `world.achieve("item_used", {..., "early": false, ...})`，**每次结算后查 `state != "playing"` 立刻 return**；
  3. **倒序**遍历 `actives`：`left -= dt`；`spin` → `_apply_spin`（逐帧）；`flare` → O(n) 遍历敌人叠 `slow_time = maxf(_, 0.3)`；`left <= 0` 时如果是 `spin` 就记成就（**清弹数量在旋转结束时统计**——那才是"一圈寒光"真正清掉的弹药数），然后 `remove_at(i)`。
- **状态与副作用**：`cooldowns` / `pending` / `actives`（含每个 active 的 `p` / `flight` / `fuse` / `left` / `cleared` / `hit_ids`）；可能触发 `detonate`；`world.achieve`。
- **最短调用链**：`main.simulate → items.tick → detonate → combat.explode`
- **测试 / 调试**：`tests/v040.gd:136-157`（引信推进、两种引爆、换幕清理）、`tests/v040.gd:400-403`（**暂停时道具不推进**）。

### `_apply_spin(world: Node, active: Dictionary) -> void`
- **签名**：`func _apply_spin(world: Node, active: Dictionary) -> void`（私有）
- **功能与适用状态**：旋转斩的逐帧结算：**清弹 + 伤害 + 冰缓**。触发路径：`items.tick → _apply_spin`。
- **调用方**：`item_system.gd:192`。**无外部调用点**。
- **执行原理**：**O(弹丸数 + 敌人数)**。
  - **清弹**：倒序遍历 `world.combat.projectiles`，**跳过友方**（`if bullet.friendly: continue`），范围内就 `remove_at` 并把 `active["cleared"] += 1`；
  - **伤害**：`duplicate()` 后遍历敌人，**用 `active["hit_ids"]` 保证每个敌人只吃一次**，范围内就 `combat.hurt_enemy` 再叠 `slow_time`；**每次结算后查 `state != "playing"` 立刻 return**。
  - **`cleared` 用 `active.get("cleared", 0)` 惰性初始化**（因为 `_use_spin` 装配时不写这个键）。
- **状态与副作用**：`world.combat.projectiles` 缩短；敌人生命与 `slow_time`；`active["cleared"]` / `active["hit_ids"]`。
- **最短调用链**：`main.simulate → items.tick → _apply_spin → combat.hurt_enemy`
- **测试 / 调试**：`tests/v040.gd:121-128`。

### `clear() -> void`
- **签名**：`func clear() -> void`
- **功能与适用状态**：换幕 / 重开 / 失败：全部清空（含投掷中的炸弹与正在生效的效果）。
- **调用方**：`scripts/main.gd:379`（`clear_combat`）；`tests/v040.gd:165`。
- **执行原理**：O(1)。`pending.clear()` + `actives.clear()` + **`_cap_warned = false`**（换幕/重开后重新允许提示：上一次的警告不该压住这一局的）。
  **刻意不清 `cooldowns` / `owned` / `slots` / `history` / `cap_blocked`** —— 那是跨幕保留的状态（冷却在换幕后继续走完，是本作的有意设计）。
- **状态与副作用**：见上。
- **最短调用链**：`main.clear_combat → items.clear`
- **测试 / 调试**：`tests/v040.gd:157/165-177`（换幕清投掷物与持续效果、已拥有道具保留）。

### `action_for_slot(index: int) -> String`
- **签名**：`func action_for_slot(index: int) -> String`
- **功能与适用状态**：第 index 个槽位绑定的**动作 id**。
- **调用方**：`item_system.gd:241`（`key_label_for`）、`:255`（`status_text`）。**无外部调用点**。
- **执行原理**：O(1)。`slot_actions` 有就取；否则回落 `["item_1","item_2"][index]`；越界返回 `""`。
  **存在的唯一理由**：HUD 与角色页要显示真实的当前键位。事故 BAL-018：`slot_keys` 这个数据字段此前**从未被读取**，而三处（本文件的 `status_text`、`character_sheet`、拾取提示）各自把 `"Z"/"X"` 写死——玩家一旦改键，三处同时说谎。项目自己早就立了规则（`keymap_text.gd` 与 `help_layer.gd`）：**键位文本只能运行时从 InputMap 读**。这里就是那个漏网的地方。
- **状态与副作用**：无。
- **最短调用链**：`main._physics_process → ui.refresh → items.status_text → action_for_slot`
- **测试 / 调试**：无专门测试。

### `key_label_for(id: String) -> String`
- **签名**：`func key_label_for(id: String) -> String`
- **功能与适用状态**：某个道具当前占用槽位的**键位文本**。不在槽里时返回空串。
- **调用方**：`scripts/main.gd:2274`（拿道具时的 toast「获得道具：X（Y 使用）」）。**唯一调用点**。
- **执行原理**：O(槽数)，`Keymap.label_for(action_for_slot(slots.find(id)))`。**`slots.find(id)` 找不到返回 -1，`action_for_slot(-1)` 走越界分支返回 `""`**，`Keymap.label_for("")` 再回落。一次转手可读性略差，但功能正确。
- **状态与副作用**：无。
- **最短调用链**：`main.buy_item → items.key_label_for(id) → Keymap.label_for → InputMap`
- **测试 / 调试**：无专门测试。

### `pending_count() -> int`
- **签名**：`func pending_count() -> int`
- **功能与适用状态**：场上同时存在的道具效果数（**投掷中的炸弹 + 正在生效的效果的合并集**）。
- **调用方**：`item_system.gd:123`（`use` 的上限护栏）；`tests/v040.gd:175`。
- **执行原理**：O(1)，`pending.size() + actives.size()`。
  **BAL-015 的背景**：这个常量此前叫 `MAX_PENDING` 且**零引用**，于是两个容器事实上无上限——一个写下来却没生效的护栏，和没有护栏是一样的，但它会让人以为已经有护栏。上界取**合并集**而不是只取 `pending`：只限 `pending` 会留下"用持续效果绕过上限"的路。
- **状态与副作用**：无。
- **最短调用链**：`items.use → pending_count() >= MAX_ACTIVE_ITEMS → cap_blocked += 1`
- **测试 / 调试**：`tests/v040.gd:175`（停在上限）。

### `status_text() -> String`
- **签名**：`func status_text() -> String`
- **功能与适用状态**：HUD 的一行状态：两个槽位的名称与冷却。
- **调用方**：`scripts/main.gd`（HUD 的动作行，经 `world.ui` 链路）。`rg` 在 `scripts/` 命中 `item_system.gd` 内部与 `main.gd` 的 HUD 装配。
- **执行原理**：O(槽数)。逐槽拼 `"%s %s%s"`（键位 / 名称 / 冷却秒数）；**键位文本运行时读 InputMap，不写死**（写死会在玩家改键后说谎）；`key == ""` 时显示 `"?"`。有 `pending` 时末尾追加「引信 N.Ns」。用**全角空格 `　`** 连接（HUD 排版）。
- **状态与副作用**：无。
- **最短调用链**：`main._physics_process → ui.refresh → items.status_text`
- **测试 / 调试**：`tests/v040.gd:139`（HUD 显示引信剩余时间）。

### `purchasable() -> Array`
- **签名**：`func purchasable() -> Array`
- **功能与适用状态**：商店用：可购买但尚未拥有的道具。
- **调用方**：`scripts/main.gd:2263`（商店面板）。**唯一调用点**。
- **执行原理**：O(道具数)。筛 `not owns(id) and price > 0`（**价格为 0 的道具不上架**）。
- **状态与副作用**：无（返回新数组，元素是内部字典引用）。
- **最短调用链**：`main.show_shop → items.purchasable → ui.button(...)`
- **测试 / 调试**：无专门测试。

---

## 16. run_inventory.gd

`extends RefCounted`。**本局独立库存**：遗物不重复，补给有限，宝箱在每幕只触发一次。`world.inventory` 由 `main.gd:189` 创建。

### `reset_stage() -> void`
- **签名**：`func reset_stage() -> void`
- **功能与适用状态**：换关时的轻量重置。
- **调用方**：`scripts/main.gd:385`（`clear_combat`）；`tests/field.gd:531`。
- **执行原理**：O(拾取物数)。**只清 `pickups` 与 `chest_spawned`**；**刻意不动** `relics` / `supplies` / `offers` / `gold` / `orbit_clock` / `shield_clock` —— 那些是本局跨关保留的。
- **状态与副作用**：两个成员。
- **最短调用链**：`main.clear_combat → inventory.reset_stage`
- **测试 / 调试**：`tests/field.gd:531`（换幕后重燃本章）。

### `roll(pool: Array, rng: RandomNumberGenerator, player: Node2D = null) -> Array`
- **签名**：`func roll(pool: Array, rng: RandomNumberGenerator, player: Node2D = null) -> Array`（返回三选一）
- **功能与适用状态**：掷出遗物三选一。`relic` 状态下调用。
- **调用方**：`scripts/main.gd:2218`（`show_relics`）；`tests/expansion.gd:119/121`。
- **执行原理**：O(池大小)。先两次 `filter`：剔已拥有的；`player` 非 null 时**再剔"已经没意义的"**——`prism` 在 `pierce >= 4` 时、`dashfire` 在 `dash_burst 且 dash_interval <= 1` 时。然后**无放回抽样**：`rng.randi_range(0, size-1)` → `pop_at(index)`，最多 3 个。**`offers` 先 `clear()` 再填**（防止上一次的残留混进来）。
- **状态与副作用**：写 `offers`；推进 `rng`。
- **最短调用链**：`main.show_relics → inventory.roll(data.relics, rng, player) → ui.button(...)`
- **测试 / 调试**：`tests/expansion.gd:119/121`（带/不带 player 的两种过滤）。

### `acquire(id: String, player: Node2D) -> bool`
- **签名**：`func acquire(id: String, player: Node2D) -> bool`
- **功能与适用状态**：获得遗物并**立即施加效果**。`relic` 状态。
- **调用方**：`scripts/main.gd:2226`（`choose_relic`）；`tests/expansion.gd:97/114/116/431`。
- **执行原理**：O(1)。**重复获得返回 false**（防止效果叠加）。六种 id 各有硬编码效果：
  - `prism`：`pierce = mini(4, +2)` 同时 `damage *= 0.9`（**有代价的**）；
  - `fang`：`kill_heal += 2` 但 `max_hp = maxf(1, -10)` 并夹住当前 hp；
  - `frost`：`player.frost = true`；
  - `orbit`：`player.orbitals = 2`；
  - `aegis`：`shield_charges = mini(1, +1)`（**上限 1**）；
  - `dashfire`：`dash_burst = true` 且 `dash_interval = maxf(1, -0.5)`。
- **状态与副作用**：`relics` 增长；直接改 `player` 的 6 组属性。
- **最短调用链**：`玩家选遗物 → main.choose_relic → inventory.acquire(id, player)`
- **测试 / 调试**：`tests/expansion.gd:116`（同一遗物不重复生效）、`:97/431`。

### `use_supply(id: String, world: Node) -> bool`
- **签名**：`func use_supply(id: String, world: Node) -> bool`
- **功能与适用状态**：使用回复药 / 护盾符 / 爆燃瓶。**只在 `playing`**。
- **调用方**：`scripts/main.gd:1530`（`for id in ["heal","barrier","bomb"]: if event.is_action_pressed(id): inventory.use_supply(id, self)`）；`tests/expansion.gd:104/106/107/110/112`、`tests/difficulty.gd:487`。
- **执行原理**：`heal` 是 O(1)，`bomb` 是 O(弹丸数 + 敌人数)。三重守卫：`state != "playing"` 返回 false（**暂停时补给冻结**）、数量 ≤ 0 返回 false、`heal` 且满血返回 false。
  - `heal`：`player.heal(45) <= 0.0` 时**不消耗补给**——「恢复预算用尽时不消耗：东西留在背包里，下一幕预算回满还能用」，并 `ui.toast` 说明。这让"什么时候嗑药"变成一个真实的资源抉择。
  - `barrier`：`invulnerable = maxf(_, 2.5)`。
  - `bomb`：**先把敌方弹丸滤掉**（`projectiles.filter(func(b): return b.friendly)`，**不删友弹**），再 `combat.explode(240, 85 + player.damage, true)`。
  - 成功路径：`supplies[id] -= 1` + 播 `skill` 音效 + `effects.ring`。
- **状态与副作用**：`supplies`；`player.hp` / `invulnerable`；`combat.projectiles` 被替换；`ui.toast`；音效与环。
- **最短调用链**：`玩家按 Q → main._input → inventory.use_supply("heal") → player.heal → heal_gate → recovery.request`
- **测试 / 调试**：`tests/expansion.gd:104-112`（满血不浪费、用尽拦阻、**暂停冻结**、炸弹只清敌弹）、`tests/difficulty.gd:487-488`。

### `orbital_positions(player: Node2D) -> Array[Vector2]`
- **签名**：`func orbital_positions(player: Node2D) -> Array[Vector2]`
- **功能与适用状态**：轨道物的当前位置（纯计算）。
- **调用方**：`run_inventory.gd:81`（`tick` 内）；`scripts/systems/arena_view.gd:474`（渲染）。**外部只有一个调用点**。
- **执行原理**：O(orbitals)（≤2）。角度 = `orbit_clock * 2.2 + TAU * i / orbitals`，半径固定 82，圆心 = `player.position`。
- **状态与副作用**：无（读 `orbit_clock`）。
- **最短调用链**：`run_inventory.tick → orbital_positions → combat.explode`
- **测试 / 调试**：`tests/expansion.gd:431`（间接，`acquire("orbit")` 之后）。

### `tick(dt: float, world: Node) -> void`
- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：轨道物、护盾充能、宝箱生成、拾取判定。只在 `playing`（`simulate()` 内）。
- **调用方**：`scripts/main.gd:1653`（`simulate()`）；`tests/expansion.gd:101`。
- **执行原理**：
  1. `orbit_clock += dt`；`shield_clock -= dt`；有 `aegis` 且 `shield_clock <= 0` → `shield_charges = 1`、`shield_clock = 12`（**每 12 秒自动回一层**）。
  2. `player.orbitals > 0 and player.orbit_timer <= 0` → `orbit_timer = 0.6`，对每个轨道位置调 `combat.explode(p, 22, damage * 0.7, true)`；**每次之后查 `state != "playing"` 立刻 return**。
  3. **宝箱**：`not chest_spawned and director.elapsed >= 20` → 标记已生成、在场地中心 `+(220, 80)` 放一个 `chest`、`effects.text("遗物宝箱出现 · 靠近打开")`。
  4. **拾取**：倒序遍历 `pickups`，距离 ≤ 28 就 `remove_at`；`chest` → `world.show_relics()` 并 **return**（**切状态，本帧到此为止**）；补给 → `supplies[kind] = mini(3, +1)` + `pickup` 音效 + `effects.text("获得补给")`。
- **状态与副作用**：`orbit_clock` / `shield_clock` / `chest_spawned` / `pickups` / `supplies` / `player.shield_charges` / `player.orbit_timer`；可能 `world.show_relics()`；音效与环。
- **最短调用链**：`main.simulate → inventory.tick → world.show_relics → state = "relic"`
- **测试 / 调试**：`tests/expansion.gd:101`（aegis 12 秒充能）、`tests/ttk.gd:264-280`（拾取计数）。

### `on_kill(world: Node, enemy: Node2D) -> void`
- **签名**：`func on_kill(world: Node, enemy: Node2D) -> void`
- **功能与适用状态**：击杀奖励与掉落。`playing`。
- **调用方**：`scripts/main.gd:2064`（`on_enemy_died`）。**唯一调用点**。
- **执行原理**：O(1)。`gold += 5 if elite else 1`；`kill_heal > 0` 且玩家未死 → `player.heal(kill_heal)`（**走 `heal_gate` 因此受恢复预算约束**）；**掉落**：`pickups.size() < 24 and kind != "boss" and rng.randf() < 0.12` 时随机一种补给落在敌人死亡位置。
- **状态与副作用**：`gold` / `pickups`；`player.hp`（经 budget 门）；推进 `rng`。
- **最短调用链**：`enemy 死亡 → main.on_enemy_died → inventory.on_kill`
- **测试 / 调试**：`tests/expansion.gd`（间接）、`tests/ttk.gd:264-280`。

---

## 17. altar.gd

`extends Node2D`。**余烬祭坛（v0.6.0）**：把"风险换收益"做成一个看得见、可拒绝、可中断的场地抉择。v0.5.0 的资源全是**单向获得**（打怪掉补给、幕间白拿三选一、站进次灯圈就回血），玩家没有任何一刻需要"拿什么去换"。`altar` 由 `main.gd:910`（`chapter_mission.altar` 非空时）经 `spawn_altar` 创建，`main.gd:923` 调 `setup(source, self)`，`main.gd:924` `add_child` 到 `actors`。

规则要点：站进圈内即开始充能（**离开就缓慢回落**，不是一次性判定）；充能期间玩家受到的伤害 ×`risk_damage`（缺省 1.5）且每 `wave_every` 秒引一波敌人；风险**在开始充能前**就写在提示里（靠近时的 toast + HUD 行），不做突然袭击；充满即结算 `boon`，祭坛熄灭（一次性）；玩家倒下/换幕/重开/章节结束由主控制器统一回收（`main.gd:365` `altar = null`、`main.gd:917` `altar.queue_free()`）。

### `setup(data: Dictionary, controller: Node) -> void`
- **签名**：`func setup(data: Dictionary, controller: Node) -> void`
- **功能与适用状态**：装配祭坛（位置、半径、时长、风险、波次、奖励）。章节开局。
- **调用方**：`scripts/main.gd:923`。**唯一调用点**。
- **执行原理**：O(1)。**每个数值都夹了安全范围**：`radius >= 24`、`charge_time >= 1.0`、`risk_damage >= 1.0`（**下限 1.0 而不是 0** —— 祭坛绝不能变成"白拿"）、`wave_every >= 2.0`、`wave_count` 夹到 `[0,6]`、`pool` / `boon` 深拷贝。`position` 由数据给（缺省 `Vector2(640, 300)`），`z_index = -1`（**画在地面之上、其它场地对象之下**）。
- **状态与副作用**：写 14 个成员；`queue_redraw()`。
- **最短调用链**：`main.begin_chapter → spawn_altar(data) → altar.setup(data, self) → actors.add_child(altar)`
- **测试 / 调试**：`tests/difficulty.gd:335-341`（初始未使用、风险倍率 1.0；站进去后开始充能且倍率 > 1）。

### `active() -> bool`
- **签名**：`func active() -> bool`
- **功能与适用状态**：祭坛是否还没被用完。
- **调用方**：**无任何调用点**（`rg "altar.active"` 只命中定义）。这是一处「声明了但零引用」的接口；主控制器用的是 `is_instance_valid(altar)`（回收即置 null）。
- **执行原理**：O(1)，`not spent`。
- **状态与副作用**：无。
- **最短调用链**：（无）
- **测试 / 调试**：无专门测试（`tests/difficulty.gd:335` 读的是 `altar.spent`）。

### `player_inside() -> bool`
- **签名**：`func player_inside() -> bool`
- **功能与适用状态**：玩家是否站在充能圈内。
- **调用方**：`altar.gd:90`（`tick`）、`:80`（`status_text`）。**无外部调用点**。
- **执行原理**：O(1)。**三重守卫**：`world` 无效 / `player` 无效 → false；`player.dead` → false；否则 `position.distance_to(player.position) <= radius`。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → altar.tick → player_inside`
- **测试 / 调试**：`tests/difficulty.gd:338-340`（把玩家瞬移到祭坛上再 tick）。

### `damage_taken_multiplier() -> float`
- **签名**：`func damage_taken_multiplier() -> float`
- **功能与适用状态**：**风险倍率**。充能期间玩家的受伤放大。
- **调用方**：`scripts/systems/combat_system.gd:71`（`hurt_player` 内）。**唯一调用点**。
- **执行原理**：O(1)，`risk_damage if (charging and not spent) else 1.0`。**两个条件缺一不可**：`spent` 后即使残留 `charging` 也不再放大。
  **放大发生在护甲/无敌判定之前**（`combat_system.gd:67-72` 的顺序），因此它不会绕过无敌帧——玩家仍然可以靠冲刺取消掉这一下。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → combat.hurt_player → altar.damage_taken_multiplier → amount *= 1.5`
- **测试 / 调试**：`tests/difficulty.gd:336`（未充能 = 1.0）、`:341`（充能中 > 1.0）、`:361`（用过的祭坛不再提供）。

### `status_text() -> String`
- **签名**：`func status_text() -> String`
- **功能与适用状态**：HUD 的一行状态。**已熄灭返回空串，不占位置。**
- **调用方**：`scripts/main.gd:1265/1266`（**urgent 行**，优先级高于其它场地对象）。**唯一调用点**。
- **执行原理**：O(1)。四态：`spent` → `""`；`charging` → 「祭坛 N% 受伤×R」；`player_inside()` → 「祭坛 站立充能 受伤×R」；否则 → 「祭坛 <奖励名 或 未充能>」。
  注意 **`player_inside()` 分支只在"站在圈里但 `charging` 还没置位"的那一帧**成立（`charging` 由 `tick` 同步，`status_text` 可能先被 HUD 调用）。
- **状态与副作用**：无。
- **最短调用链**：`main._physics_process → main.status_lines → altar.status_text`
- **测试 / 调试**：`tests/difficulty.gd:363`（已熄灭不占 HUD 位置）。

### `facts() -> Dictionary`
- **签名**：`func facts() -> Dictionary`
- **功能与适用状态**：结算事实。
- **调用方**：`scripts/main.gd:1345/1346`（`chapter_facts()` 汇总）；`tests/difficulty.gd:364`、`:377-394`。
- **执行原理**：O(1)，返回 `{"altar_used": spent, "altar_emitted": emitted}`。
  **BAL-020 的历史**：祭坛的 facts **此前没被并进 `chapter_facts()`**——它算得对（tests 直接断言过），但没有任何生产代码消费它；一旦有人写 `altar_used` 的 `on_clear` 条件或结局分支，它会**静默永不成立**。`tests/difficulty.gd:377-394` 现在断言的是**键的集合关系**（`{"chapter","member","label"}` 表里四个系统的每个 `facts()` 键都必须在汇总里），将来新增系统会自动被它管住。
- **状态与副作用**：无。
- **最短调用链**：`main.on_mission_finished → chapter_facts → altar.facts → achievements.on_clear`
- **测试 / 调试**：`tests/difficulty.gd:364`（`altar_used` 为 true）、`:377-394`（事实汇总接线）。

### `tick(dt: float, world_ref: Node) -> void`
- **签名**：`func tick(dt: float, world_ref: Node) -> void`
- **功能与适用状态**：祭坛的充能状态机。只在 `playing`（`simulate()` 内）。
- **调用方**：`scripts/main.gd:1627`（`simulate()`）；测试 `tests/difficulty.gd:339/346/352/359`、`tests/v060_shots.gd:112/115/121`。
- **执行原理**：O(1)（`_emit` 与 `_complete` 除外）。
  1. `spent` 直接 return（**一次性的，用过就不再 tick**）；
  2. **进出圈沿触发**：`inside != charging` 时才更新 `charging` 并给**一次** toast（进入时说明「站稳 N 秒 + 受伤倍率」，离开时说明「进度会缓慢回落」）+ 音效；
  3. 充能中：`progress = minf(1.0, progress + dt / charge_time)`；`emit_timer -= dt`，到 0 且 `emit_count > 0` 就重置计时并 `_emit`；`progress >= 1.0` 就 `_complete`；
  4. 未充能：`progress = maxf(0.0, progress - dt * DECAY_RATE)`（`DECAY_RATE = 0.45`/秒，**缓慢回落而不是清空** —— 允许"点一半先撤"）；
  5. `queue_redraw()`。
- **状态与副作用**：`charging` / `progress` / `emit_timer` / `last_event`；可能触发 `_emit` / `_complete`；`ui.toast`；`audio.play_sfx`；`queue_redraw()`。
- **最短调用链**：`main.simulate → altar.tick → _emit / _complete`
- **测试 / 调试**：`tests/difficulty.gd:338-363`（全流程：进入充能、引出敌人、离开回落、走满结算、已用状态）。

### `_emit(world_ref: Node) -> void`
- **签名**：`func _emit(world_ref: Node) -> void`（私有）
- **功能与适用状态**：**充能的代价** —— 引一波敌人。触发路径：`altar.tick → _emit`。
- **调用方**：`altar.gd:105`。**无外部调用点**。
- **执行原理**：O(emit_count)（≤6）。波次池为空时回落到 `director.current().pool`。逐只：`enemies.size() >= 64` 就 break（**受既有的容器上限约束**）；随机取一种；**出生点在祭坛边缘** `position + RIGHT.rotated(rng.randf_range(0, TAU)) * (radius + 40)` 并 clamp 进场内（留 30px）——「压力有明确的来源，玩家能看懂是谁招来的」；调 `world_ref.spawn_enemy(kind, false, at, 1.0, "altar")`（**source 参数为 `"altar"`**，便于 RunMetrics 归因），返回非 null 才算成功。
  实际引出 > 0 时才：`emitted += spawned`、`effects.ring` + `effects.text("祭坛引来 N 只")`、播 `warning` 音效。
- **状态与副作用**：`emitted` / `last_event`；新增敌人节点；音效与特效；推进 `rng`。
- **最短调用链**：`altar.tick → _emit → main.spawn_enemy(kind, ..., "altar")`
- **测试 / 调试**：`tests/difficulty.gd:345-348`（把 `emit_timer` 置 0 后 tick，断言 `emitted > 0`）。

### `_complete(world_ref: Node) -> void`
- **签名**：`func _complete(world_ref: Node) -> void`（私有）
- **功能与适用状态**：充能走满的结算。触发路径：`altar.tick → _complete`。
- **调用方**：`altar.gd:107`。**无外部调用点**。
- **执行原理**：O(1)。置 `spent = true`、`charging = false`、`progress = 1.0`；播环 + 文字 + `upgrade` 音效；调 `world_ref.apply_boon(boon, title)`（`main.gd:929`）拿返回的一句说明，`ui.toast` 出来；`queue_redraw()`。
- **状态与副作用**：`spent` / `charging` / `progress` / `last_event`；**经 `apply_boon` 施加玩家增益**（`main.gd:929-969`，同时会 `achieve("altar_used", ...)` 与写 `inventory.gold` / `kit.resource_max` / `inventory.supplies` 等）；`ui.toast`；音效与特效。
- **最短调用链**：`altar.tick → _complete → main.apply_boon(boon, title) → achieve("altar_used")`
- **测试 / 调试**：`tests/difficulty.gd:357-364`（`progress = 0.999` 后 tick → `spent`、倍率回落 1.0、`status_text` 空、`facts().altar_used`）。

### `_draw() -> void`
- **签名**：`func _draw() -> void`（**引擎回调**）
- **功能与适用状态**：绘制符文圈、充能弧与文字。
- **调用方**：引擎回调（由 `setup` / `tick` / `_complete` 里的 `queue_redraw()` 触发）。
- **执行原理**：O(1)。
  - **`spent` 分支**：只留一圈灰痕 `(0.35, 0.32, 0.3, 0.35)` + 「已熄灭」文字 —— 「玩家一眼看得出这里用过了，不必再回来」；
  - 否则：辉光 `0.10 + 0.18*progress + (0.06 if charging)`；外圈弧；**六道短刻线符文**（`lit = progress > i/6.0`，按进度逐道点亮，**不依赖任何素材**）；中心圆点（充能中偏橙）；`progress > 0.001` 时画从 12 点方向顺时针长出的**进度弧**；标题；**`hint` 只在未充能时显示**。
  注意：本文件**不受 `tests/art_ground.gd` 的禁圆/禁弧约束**（那是 `arena_view.gd` 与 `ground_light.gd` 的纪律），祭坛是**可交互辉光**，用闭合圆是刻意的语汇。
- **状态与副作用**：无。
- **最短调用链**：`altar.tick → queue_redraw → altar._draw`
- **测试 / 调试**：`tests/v060_shots.gd:124`（`altar-spent-v0.6.0.png` 截图验收）。

---

## 18. lamp.gd

`extends Node2D`。**次灯**：守灯章节的第二种场地对象。可被点亮、被灰潮吹熄、被预警攻击打灭。**与灯芯一样不是 `ActorBase`**，只在主控制器允许模拟时 tick（`tests/field.gd:134` 专门断言了这一点）。由 `lamp_chain.setup` 创建并 `setup(data)`。

`enum State { DARK, CHARGING, LIT }`。

### `setup(data: Dictionary) -> void`
- **签名**：`func setup(data: Dictionary) -> void`
- **功能与适用状态**：装配单盏次灯。由 `lamp_chain.setup` 逐盏调用。
- **调用方**：`scripts/systems/lamp_chain.gd:43`。**唯一调用点**。
- **执行原理**：O(1)。`radius`（充能半径，缺省 96）、`halo = maxf(radius*1.6, radius+40)`（**灯区半径至少比充能半径大 40**）、`charge_time >= 0.4`（**`lamp_chain.setup` 已经把 `charge_mult` 乘进去了**）、`position`。`queue_redraw()`。
- **状态与副作用**：写 4 个成员。
- **最短调用链**：`lamp_chain.setup → lamp.setup(data)`
- **测试 / 调试**：`tests/field.gd:133-136`（两盏次灯生成、不是 `ActorBase`）。

### `is_lit() -> bool`
- **签名**：`func is_lit() -> bool`
- **功能与适用状态**：是否点亮。
- **调用方**：`lamp_chain.gd:56/87/98/123/145/157`；`scripts/systems/ground_light.gd:93`（**受光层只给亮着的灯铺光**）；`scripts/systems/threat_hint.gd:78`；`tests/field.gd:219/251`。
- **执行原理**：O(1)，`state == State.LIT`。
- **状态与副作用**：无。
- **最短调用链**：`lamp_chain.lit_count → lamp.is_lit`
- **测试 / 调试**：`tests/field.gd:135/171/219/251`。

### `ratio() -> float`
- **签名**：`func ratio() -> float`
- **功能与适用状态**：进度比例（点亮时恒 1.0，否则充能进度）。
- **调用方**：**无任何调用点**（`rg "\.ratio\(\)"` 全项目不命中本函数）。这是一处「声明了但零引用」的接口——`_draw` 直接用 `charge` 而不是 `ratio()`。
- **执行原理**：O(1)，`1.0 if lit else clampf(charge, 0, 1)`。
- **状态与副作用**：无。
- **最短调用链**：（无）
- **测试 / 调试**：无专门测试。

### `charge_tick(dt: float, in_range: bool) -> bool`
- **签名**：`func charge_tick(dt: float, in_range: bool) -> bool`（**返回本帧是否完成点亮**）
- **功能与适用状态**：玩家在灯旁充能。只在 `playing`（由 `lamp_chain.tick` 驱动）。
- **调用方**：`scripts/systems/lamp_chain.gd:89`（`_charge_lamp`）；测试 `tests/field.gd:170`（直接 `charge_tick(9.0, true)` 秒点）。
- **执行原理**：O(1)。已点亮 → false。
  - `in_range`：`charge += dt / charge_time`、`state = CHARGING`；`charge >= 1.0` 时夹住、置 `LIT`、`lit_ever = true`、`queue_redraw()`、**返回 true**。
  - 不在范围：`charge = maxf(0.0, charge - dt * 0.35 / charge_time)`（**回落速率只有充能的 35%**，既允许"点一半先撤"，也不会让进度无限保留）；`charge <= 0` 时回 `DARK`。
  - 末尾 `queue_redraw()`。
- **状态与副作用**：`charge` / `state` / `lit_ever`；`queue_redraw()`。
- **最短调用链**：`main.simulate → lamp_chain.tick → _charge_lamp → lamp.charge_tick → relit_total += 1`
- **测试 / 调试**：`tests/field.gd:170`、`tests/tutorial.gd:260-269`（站进次灯圈的教程提示）。

### `snuff_tick(dt: float, pressure: float) -> bool`
- **签名**：`func snuff_tick(dt: float, pressure: float) -> bool`（**返回本帧是否被吹熄**）
- **功能与适用状态**：灰潮吹熄。
- **调用方**：`scripts/systems/lamp_chain.gd:114`（`_snuff_lamp`）。**唯一调用点**。
- **执行原理**：O(1)。**只有 `LIT` 才受吹熄影响**（`CHARGING` / `DARK` 免疫）。`pressure > 0` 时 `snuff = minf(1.0, snuff + dt * pressure)` 并置 `snuff_started = true`；`snuff >= 1.0` 调 `extinguish()` 并返回 true。`pressure <= 0`（灯下敌人被杀光）时 `snuff = maxf(0.0, snuff - dt * 0.5)` —— **回落速率是固定 0.5/秒**（与压力无关）。末尾 `queue_redraw()`。
- **状态与副作用**：`snuff` / `snuff_started` / `state` / `charge` / `hit_flash`（经 `extinguish`）；`queue_redraw()`。
- **最短调用链**：`main.simulate → lamp_chain.tick → _snuff_lamp → lamp.snuff_tick → extinguish`
- **测试 / 调试**：`tests/field.gd:219`（吹熄进度走满后 `snuffed_total >= 1`）。

### `extinguish() -> void`
- **签名**：`func extinguish() -> void`
- **功能与适用状态**：**预警攻击**（范围爆炸 / 光束）命中灯区时**立刻熄灭**。
- **调用方**：`lamp.gd:63`（`snuff_tick` 内）、`lamp_chain.gd:148`（`extinguish_in`）、`lamp_chain.gd:160`（`extinguish_on_beam`）；`tests/difficulty.gd:449`、`tests/field.gd:177`。
- **执行原理**：O(1)。`state` 既不是 `LIT` 也不是 `CHARGING` 时直接返回（**DARK 的灯不会被"再灭一次"刷出闪光**）。否则清 `state = DARK` / `charge = 0` / `snuff = 0` / `snuff_started = false`，并置 `hit_flash = 0.35`（供 `_draw` 画一次红环）。`queue_redraw()`。
- **状态与副作用**：5 个成员；`queue_redraw()`。
- **最短调用链**：`combat.explode（敌方）→ lamp_chain.extinguish_in → lamp.extinguish`
- **测试 / 调试**：`tests/field.gd:177/220/228/233`、`tests/difficulty.gd:449-453`（共鸣中断）。

### `tick(dt: float) -> void`
- **签名**：`func tick(dt: float) -> void`
- **功能与适用状态**：动画计时（`elapsed` 供 `_draw` 的呼吸、`hit_flash` 衰减）。
- **调用方**：`scripts/systems/lamp_chain.gd:78`（`lamp_chain.tick` 内逐盏调用）。**唯一调用点**。
- **执行原理**：O(1)。`elapsed += dt`；`hit_flash = maxf(0, -dt)`；`queue_redraw()`。**注意：`_draw` 里并没有用 `elapsed`** —— 次灯没有呼吸动画，这个成员目前是空转的（绘制用的是 `charge` / `snuff` / `hit_flash`）。
- **状态与副作用**：`elapsed` / `hit_flash`；`queue_redraw()`。
- **最短调用链**：`main.simulate → lamp_chain.tick → lamp.tick`
- **测试 / 调试**：`tests/tutorial.gd:263/269`（经 `lamp_chain.tick` 间接）。

### `_draw() -> void`
- **签名**：`func _draw() -> void`（**引擎回调**）
- **功能与适用状态**：绘制灯体、灯区、充能环、吹熄环、命中闪。
- **调用方**：引擎回调。
- **执行原理**：O(1)。
  - 灯区：**只有 `lit` 时才画**（柔和光圈 + alpha 0.22 的弧）；`snuff > 0` 时再叠一道**从满圈收到熄灭的警示弧**（`1.0 - snuff`，像倒计时一样可读）；
  - 充能圈：任何状态都画（alpha 都很低）；
  - 灯体：暗底 + 芯（`LIT` 暖金 / `CHARGING` 暗金 / `DARK` 灰褐），点亮时加一个白点；
  - **`CHARGING` 时画充能进度环**（`-PI/2` 起顺时针）——「和血条一样直接读数值，不靠颜色区分」；
  - `hit_flash > 0` 时画红环；
  - 底部文字：`"<名字> 亮 / NN% / 灭"`。
- **状态与副作用**：无。
- **最短调用链**：`lamp.tick → queue_redraw → lamp._draw`
- **测试 / 调试**：`tests/field.gd:498`（**缺图时次灯仍然能充能点亮**）、`tests/v060_shots.gd`（截图）。

---

## 19. lamp_chain.gd

`extends RefCounted`。**灯链**：守灯章节的场地机制管理（次灯充能 / 灯区迟缓 / 主灯修复 / 吹熄与打灭）。只在声明了 `lamps` 的章节生成。`world.lamp_chain` 由 `main.gd:892-894` 创建（`LampChain.new()` + `setup(chapter_mission)` + 逐盏 `actors.add_child`）。

规则：玩家站进次灯半径内充能，充满即点亮；离开则进度缓慢回落；点亮后灯区内近战敌人迟缓、主灯缓慢回血（**这是本章唯一的恢复手段**）；近战敌人停在灯旁会累积"吹熄"；预警攻击落在灯区会立刻打灭次灯。

失败/恢复语义：**次灯熄灭不是任务失败**，只是失去迟缓和修复；可以重新点亮。

常量：`MELEE = ["crawler","runner","brute","bomber","boss"]`、`REPAIR_PER_LAMP = 1.2`、`SNUFF_RADIUS_RATIO = 1.0`、`SNUFF_PER_ENEMY = 1.0`、`SNUFF_CAP = 2.6`、`MAX_LAMPS = 4`。

### `setup(mission: Dictionary) -> void`
- **签名**：`func setup(mission: Dictionary) -> void`
- **功能与适用状态**：创建本章的次灯。章节开局 / `reset_stage` 时调用。
- **调用方**：`scripts/main.gd:893`。**唯一调用点**。
- **执行原理**：O(灯数)。`lamps.clear()`；`charge_mult = maxf(0.3, mission.lamp_charge)`（**下限 0.3，防止数据把充能时间调到无限长**）；`snuff_time = maxf(1.0, mission.snuff_time) * 3.2`；逐条创建 `Lamp.new()`，**深拷贝 `entry`** 后覆写 `charge`（**乘上 `charge_mult`**）与 `name`（缺省 `"次灯N"`），然后 `lamp.setup(data)`。**`lamps.size() >= MAX_LAMPS (4)` 就 break**（数量有上限）。
  **注意：这里只创建节点、不 `add_child`** —— 入树由主控制器做（`main.gd:894` 的循环）。
- **状态与副作用**：写 `lamps` / `charge_mult` / `snuff_time`。
- **最短调用链**：`main.begin_chapter → lamp_chain.setup(chapter_mission) → for lamp in nodes(): actors.add_child(lamp)`
- **测试 / 调试**：`tests/field.gd:133`（两盏）、`tests/difficulty.gd:438`（≥2）、`tests/pacing.gd:382`（守灯章必须有次灯）。

### `nodes() -> Array`
- **签名**：`func nodes() -> Array`
- **功能与适用状态**：返回灯的副本数组（**防外部改内部容器**）。
- **调用方**：`scripts/main.gd:357`（`clear_combat` 收集场地节点）、`:894`（入树循环）；`scripts/systems/threat_hint.gd:77`；`tests/field.gd:134/136/170/177/247/249`、`tests/difficulty.gd:442/449`、`tests/tutorial.gd:260`。
- **执行原理**：O(灯数)，`lamps.duplicate()`（**浅复制** —— 元素仍是同一批 `Node2D` 引用）。
- **状态与副作用**：无。
- **最短调用链**：`main.clear_combat → lamp_chain.nodes() → actors.remove_child`
- **测试 / 调试**：`tests/field.gd:134`（次灯不是 `ActorBase`）。

### `count() -> int`
- **签名**：`func count() -> int`
- **功能与适用状态**：灯数。
- **调用方**：`scripts/main.gd:976`（共鸣判定）、`:1109`（章节奖励）、`:1217`（同伴守卫点）；测试 `tests/field.gd:133/275`、`tests/difficulty.gd:438`、`tests/pacing.gd:382`。
- **执行原理**：O(1)，`lamps.size()`。
- **状态与副作用**：无。
- **最短调用链**：`main._update_resonance → lamp_chain.count`
- **测试 / 调试**：`tests/field.gd:133`。

### `lit_count() -> int`
- **签名**：`func lit_count() -> int`
- **功能与适用状态**：当前亮着的灯数。
- **调用方**：`lamp_chain.gd:61`（`all_lit`）、`:63`（`any_lit`）、`:134`（`_repair_beacon`）、`:181`（`status_text`）；`scripts/main.gd:994`（**共鸣伤害倍率** `1.0 + 0.04 * lit_count`）、`:1110`（章节奖励灰币 `6 * lit_count`）；测试 `tests/field.gd:135/171/220/275/498/542`。
- **执行原理**：**O(灯数)**，线性扫。
- **状态与副作用**：无。
- **最短调用链**：`combat.hurt_enemy → main.resonance_damage_multiplier → lamp_chain.lit_count`
- **测试 / 调试**：`tests/field.gd:135/171/220`。

### `all_lit() -> bool`
- **签名**：`func all_lit() -> bool`
- **功能与适用状态**：是否全部点亮 → **触发灯链共鸣**。
- **调用方**：`lamp_chain.gd:188`（`facts`）；`scripts/main.gd:976`（`_update_resonance` 的唯一判据）、`:1113`（章节奖励文案）；`tests/field.gd:251`。
- **执行原理**：O(灯数)。**`not lamps.is_empty() and lit_count() == lamps.size()`** —— 空数组必须返回 **false**（一盏灯都没有的章节不该被判成"全亮"从而白送共鸣）。
- **状态与副作用**：无。
- **最短调用链**：`main.simulate → _update_resonance → lamp_chain.all_lit → resonance_active = true`
- **测试 / 调试**：`tests/field.gd:251`、`tests/difficulty.gd:447-453`（共鸣扩大灯区、中断后回落）。

### `any_lit() -> bool`
- **签名**：`func any_lit() -> bool`
- **功能与适用状态**：是否至少亮一盏（决定主灯是否被修补）。
- **调用方**：`lamp_chain.gd:188`（`facts`）；`tests/field.gd:135`。**`scripts/` 里只有 `facts()` 一处间接消费**。
- **执行原理**：O(灯数)，`lit_count() > 0`。
- **状态与副作用**：无。
- **最短调用链**：`main.chapter_facts → lamp_chain.facts → any_lit`
- **测试 / 调试**：`tests/field.gd:135`。

### `nearest_lamp(from: Vector2) -> Node2D`
- **签名**：`func nearest_lamp(from: Vector2) -> Node2D`
- **功能与适用状态**：最近的次灯（用于同伴的守卫点）。
- **调用方**：`scripts/main.gd:1218`（`ally_guard_point`）。**唯一调用点**。
- **执行原理**：**O(灯数)**，用 `distance_squared_to` 找最小（免开方）。**空数组返回 null**（调用方必须判空）。
- **状态与副作用**：无。
- **最短调用链**：`main.ally_guard → lamp_chain.nearest_lamp(player.position)`
- **测试 / 调试**：无专门测试。

### `tick(dt: float, world: Node) -> void`
- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：灯链的每帧推进。只在 `playing`（`simulate()` 内，且在敌人轮之后）。
- **调用方**：`scripts/main.gd:1623`；测试 `tests/tutorial.gd:263/269`。
- **执行原理**：O(灯数 × 敌人数)（`_snuff_lamp` 与 `_apply_halo` 都是 O(n)）。**空灯链直接 return**（O(1) 早退）。`elapsed += dt` 后对每盏灯依次 `tick` → `_charge_lamp` → `_snuff_lamp` → `_apply_halo`，最后 `_repair_beacon(dt, world)`。
- **状态与副作用**：`elapsed` 与四个私有函数的副作用。
- **最短调用链**：`main.simulate → lamp_chain.tick → _charge_lamp / _snuff_lamp / _apply_halo / _repair_beacon`
- **测试 / 调试**：`tests/tutorial.gd:260-269`（站进次灯圈的提示）、`tests/field.gd`（经 `game.simulate` 间接）。

### `_charge_lamp(lamp: Node2D, dt: float, world: Node) -> void`
- **签名**：`func _charge_lamp(lamp: Node2D, dt: float, world: Node) -> void`（私有）
- **功能与适用状态**：单盏灯的充能判定与点亮反馈。触发路径：`main.simulate → lamp_chain.tick → _charge_lamp`。
- **调用方**：`lamp_chain.gd:79`。**无外部调用点**。
- **执行原理**：O(1)。`in_range = player 有效 and not player.dead and lamp.position.distance_to(player.position) <= lamp.radius`。
  **首次站进未点亮的灯圈时给一次语境提示** `world.tutorial_hint("lamp_enter", ...)` —— 这是"守灯要怎么玩"最关键的一步（`tutorial_hint` 自带去重）。
  `lamp.charge_tick(dt, in_range)` 返回 true 时：`relit_total += 1`、`last_event`、`effects.ring`、`pickup` 音效、`ui.toast("…亮起：灯区迟缓灰潮，并缓慢修补主灯")`。
- **状态与副作用**：`relit_total` / `last_event`；经 `charge_tick` 改灯的状态；`tutorial_hint` / `ui.toast` / 音效 / 特效。
- **最短调用链**：`lamp_chain.tick → _charge_lamp → lamp.charge_tick → relit_total += 1`
- **测试 / 调试**：`tests/field.gd:170`（直接 `charge_tick` 秒点，绕过本函数）、`tests/tutorial.gd:260-269`。

### `_snuff_lamp(lamp: Node2D, dt: float, world: Node) -> void`
- **签名**：`func _snuff_lamp(lamp: Node2D, dt: float, world: Node) -> void`（私有）
- **功能与适用状态**：灰潮吹熄。触发路径：`main.simulate → lamp_chain.tick → _snuff_lamp`。
- **调用方**：`lamp_chain.gd:80`。**无外部调用点**。
- **执行原理**：**O(n)**。早退：灯没亮 或 `world.beacon` 无效（**没有灯芯要守的章节不吹灯**）。
  遍历 `world.enemies` 数出灯半径内（`lamp.radius * 1.0`）的**近战**敌人（`kind in MELEE`）。`inside > 0` 时 `pressure = minf(SNUFF_CAP=2.6, 1.0 * inside) / snuff_time`（**同时最多 2.6 只的当量——人再多也不加速**）；**首次**吹熄时给一次 `ui.toast` + `warning` 音效（用 `lamp.snuff_warned` 去重）。
  说明：**只有近战会吹灯**（远程与支援仍然盯着玩家）；吹熄发生在整盏灯的半径内，配合灯区迟缓，玩家有足够时间在灯下把它们清掉。
  `lamp.snuff_tick(dt, pressure)` 返回 true 时：`snuffed_total += 1`、`world.tutorial_hint("lamp_snuffed", ...)`、`last_event`、`effects.burst(..., 14)`、`defeat` 音效。
- **状态与副作用**：`snuffed_total` / `last_event`；`lamp.snuff_warned` / `snuff` / `state`；`tutorial_hint` / `ui.toast` / 音效 / 特效。
- **最短调用链**：`lamp_chain.tick → _snuff_lamp → lamp.snuff_tick → extinguish`
- **测试 / 调试**：`tests/field.gd:219`（吹熄后 `snuffed_total >= 1`）。

### `_apply_halo(lamp: Node2D, world: Node) -> void`
- **签名**：`func _apply_halo(lamp: Node2D, world: Node) -> void`（私有）
- **功能与适用状态**：灯区迟缓。触发路径：`main.simulate → lamp_chain.tick → _apply_halo`。
- **调用方**：`lamp_chain.gd:81`。**无外部调用点**。
- **执行原理**：**O(n)**。未点亮直接返回。`halo = lamp.halo * halo_multiplier`（**`halo_multiplier` 就是共鸣扩大的入口**，由 `main.gd:981` 写入）；对灯区内的近战敌人 `enemy.slow_time = maxf(enemy.slow_time, 0.2)` —— **复用已有的减速字段，不新增敌人状态**。每帧刷新 0.2 秒，因此灯一灭迟缓立刻消失。
  **灯链本身不判断共鸣**，避免场地对象反向依赖主控制器的状态。
- **状态与副作用**：`enemy.slow_time`。
- **最短调用链**：`lamp_chain.tick → _apply_halo → enemy.slow_time = 0.2`
- **测试 / 调试**：`tests/difficulty.gd:447-453`（`halo_multiplier` 与 `main.resonance_halo_multiplier()` 一致、中断后回 1.0）。

### `_repair_beacon(dt: float, world: Node) -> void`
- **签名**：`func _repair_beacon(dt: float, world: Node) -> void`（私有）
- **功能与适用状态**：主灯缓慢修复。触发路径：`main.simulate → lamp_chain.tick → _repair_beacon`。
- **调用方**：`lamp_chain.gd:82`。**无外部调用点**。
- **执行原理**：O(灯数)（`lit_count`）。三重早退：一盏都没亮 / `beacon` 无效 / `beacon.hp <= 0`（**碎了的灯芯不会被修回来**）；再加一条：已经满血则返回。速率 `REPAIR_PER_LAMP (1.2) * lit * dt`，夹住上限。
  **这是守灯章里唯一的恢复手段，代价是要花时间点灯**——因此它**不计入恢复预算**（`recovery_budget.gd` 的文件头明写"灯芯修补（那是守灯章节的任务目标，不是玩家生命）"）。
- **状态与副作用**：`world.beacon.hp`。
- **最短调用链**：`lamp_chain.tick → _repair_beacon → beacon.hp += 1.2 * lit * dt`
- **测试 / 调试**：`tests/field.gd:170-178`（点亮后 `beacon.hp` 上升）。

### `extinguish_in(p: Vector2, radius: float) -> int`
- **签名**：`func extinguish_in(p: Vector2, radius: float) -> int`（返回打灭了几盏）
- **功能与适用状态**：**范围爆炸**命中灯区。由 `CombatSystem` 在爆炸结算时调用。
- **调用方**：`scripts/systems/combat_system.gd:89`（`explode` 的 `not friendly` 分支）。**唯一调用点**；`tests/field.gd:228` 直接调。
- **执行原理**：**O(灯数)**。只处理亮着的灯；判定 `lamp.position.distance_to(p) <= radius + lamp.radius`（Minkowski 和）；命中就 `extinguish()`、`snuffed_total += 1`、`last_event`、计数。
- **状态与副作用**：`snuffed_total` / `last_event`；灯的 `state` 等。
- **最短调用链**：`combat.explode（敌方）→ lamp_chain.extinguish_in → lamp.extinguish`
- **测试 / 调试**：`tests/field.gd:228`（敌爆炸打灭次灯）。

### `extinguish_on_beam(start: Vector2, end: Vector2, radius: float) -> int`
- **签名**：`func extinguish_on_beam(start: Vector2, end: Vector2, radius: float) -> int`（返回打灭了几盏）
- **功能与适用状态**：**光束**命中灯区。由 `CombatSystem` 在光束结算时调用。
- **调用方**：`scripts/systems/combat_system.gd:171`（`enemy_beam` 内）。**唯一调用点**；`tests/field.gd:233` 直接调。
- **执行原理**：**O(灯数)**。只处理亮着的灯；用 `_point_segment_distance` 算灯心到光束线段的距离，`<= radius + lamp.radius` 就 `extinguish()` + 计数。
- **状态与副作用**：同 `extinguish_in`。
- **最短调用链**：`sentinel 蓄力完毕 → combat.enemy_beam → lamp_chain.extinguish_on_beam`
- **测试 / 调试**：`tests/field.gd:233`。

### `static func _point_segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float`
- **签名**：`static func _point_segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float`（**static**，私有）
- **功能与适用状态**：点到线段的距离。纯几何。
- **调用方**：`lamp_chain.gd:159`（`extinguish_on_beam`）。**无外部调用点**。
- **执行原理**：O(1)。**退化处理**：线段长度平方 `<= 1e-4` 时返回 `p.distance_to(a)`（**否则会除以零**）。否则把投影参数 `t` 夹到 `[0,1]` 再求距离（**夹取是"线段"与"直线"的区别**）。
- **状态与副作用**：无。
- **最短调用链**：`combat.enemy_beam → lamp_chain.extinguish_on_beam → _point_segment_distance`
- **测试 / 调试**：`tests/field.gd:233`（间接）。

### `status_text() -> String`
- **签名**：`func status_text() -> String`
- **功能与适用状态**：HUD 的一行状态：亮灯数 + **最危急的吹熄进度**。
- **调用方**：`scripts/main.gd:1274/1275`（ambient 行）。**唯一调用点**。
- **执行原理**：O(灯数)。空灯链返回空串。**取所有灯 `snuff` 的最大值**（"最危急"而不是平均——平均值会把一盏快灭的灯稀释掉）；`worst > 0.01` 时才追加「熄N%」。
- **状态与副作用**：无。
- **最短调用链**：`main.status_lines → lamp_chain.status_text`
- **测试 / 调试**：无专门测试。

### `facts() -> Dictionary`
- **签名**：`func facts() -> Dictionary`
- **功能与适用状态**：章节结算事实，供 `on_clear` 的条件旗标使用。
- **调用方**：`scripts/main.gd:1335/1336`；`tests/difficulty.gd:377-394`（键集合接线断言）。
- **执行原理**：O(灯数)，返回 `{"lamps_all_lit": all_lit(), "lamps_any_lit": any_lit(), "lamps_snuffed": snuffed_total}`。
- **状态与副作用**：无。
- **最短调用链**：`main.on_mission_finished → chapter_facts → lamp_chain.facts → achievements.on_clear`
- **测试 / 调试**：`tests/difficulty.gd:377-394`（`lan_2_tower` 的每个键都必须出现在 `chapter_facts()` 里）。

---

## 20. oath_bell.gd

`extends Node2D`。**誓言钟**：决斗章节的场地机制。只在声明了 `bell` 的决斗章节生成。`world.oath_bell` 由 `main.gd:903-905` 创建（`OathBell.new()` + `setup(bell_data)` + `add_child`）。

规则：每 `interval` 秒敲一次钟，敲钟前有 `windup` 秒的蓄力窗口；窗口内对目标造成的伤害计入"打断"，达到 `break_fraction` 比例即打断成功（目标誓言 -1、被震退、可被追击）；窗口内没打断：目标回复一小段生命并召唤回声；只要还有誓言未破，目标会缓慢回复生命（**不是伤害减免**），因此硬拼可行但更慢；破掉全部誓言后回复停止。**决斗 = 等钟声、集火、撤开**，与守灯的"分头点灯、清落单敌人"显著不同。

常量：`STAGGER_TIME = 2.6`、`REGEN_FRACTION = 0.009`、`HEAL_ON_FAIL = 0.06`。

`phase` 状态机：`wait → tolling`。

### `setup(data: Dictionary) -> void`
- **签名**：`func setup(data: Dictionary) -> void`
- **功能与适用状态**：装配誓言钟。章节开局。
- **调用方**：`scripts/main.gd:904`。**唯一调用点**。
- **执行原理**：O(1)。**每个数值都夹了安全范围**：`interval >= 3.0`、`first_delay >= 1.0`、`windup >= 0.8`（**蓄力窗口不能短到读不出来**）、`break_fraction` 夹到 `[0.02, 0.9]`（**下限 0.02 保证打得断，上限 0.9 保证不是白送**）、`oaths` 夹到 `[1, 6]`、`adds` 深拷贝。`timer = first_delay`（**首钟提前**，让玩家很快看到一次机制）。`queue_redraw()`。
- **状态与副作用**：写 9 个成员。
- **最短调用链**：`main.begin_chapter → oath_bell.setup(bell_data) → actors.add_child(oath_bell)`
- **测试 / 调试**：`tests/field.gd:286-290`（决斗章生成誓言钟、初始誓言层数与数据一致）。

### `sync_hp() -> void`
- **签名**：`func sync_hp() -> void`
- **功能与适用状态**：外部直接改了目标生命（调试动作、剧情脚本）时**同步打断计分基线**。
- **调用方**：`tests/field.gd:319`。**`scripts/` 内目前无调用点**（F12 调试侧边栏与剧情脚本若要改目标血量，应当调它）。
- **执行原理**：O(1)。`last_target_hp = target.hp`、`break_progress = 0.0`。
  **为什么必须有**：`_account_damage` 用「上一帧血量 - 这一帧血量」当作玩家伤害，外部一次性改血会被这段差值**当成"玩家打断"记账**。
- **状态与副作用**：`last_target_hp` / `break_progress`。
- **最短调用链**：（仅测试）；调试路径应为 `debug_director → oath_bell.sync_hp`
- **测试 / 调试**：`tests/field.gd:319`。

### `bind_target(target: Node2D) -> void`
- **签名**：`func bind_target(target: Node2D) -> void`
- **功能与适用状态**：绑定当前决斗目标（由主控制器在生成后写入）。
- **调用方**：`scripts/main.gd:1868`（`on_act_started` 里对 `duel_target` 绑定）；`tests/field.gd:347`。
- **执行原理**：O(1)。写 `_target_ref`，并把 `last_target_hp = -1.0`、`break_progress = 0.0` 复位（**-1.0 是"还没初始化"的哨兵值**，`tick` 见它才去算 `break_needed`）。
- **状态与副作用**：写 `_target_ref` / `last_target_hp` / `break_progress`。
- **最短调用链**：`director.act_started → main.on_act_started → oath_bell.bind_target(duel_target)`
- **测试 / 调试**：`tests/field.gd:347`。

### `active_oaths() -> int`
- **签名**：`func active_oaths() -> int`
- **功能与适用状态**：剩余未破的誓言数。
- **调用方**：`oath_bell.gd:81`（`facts`）、`:147`（`_break_oath`）、`:173`（`_apply_oath_regen`）、`:191/192`（`_draw`）；`scripts/systems/threat_hint.gd:87`（**钟的提示只在还有誓言时给**）；测试 `tests/field.gd:290/306/504`。
- **执行原理**：O(1)，`maxi(0, oaths - oaths_broken)`。
- **状态与副作用**：无。
- **最短调用链**：`hint.collect_field → oath_bell.active_oaths`
- **测试 / 调试**：`tests/field.gd:290/306`。

### `tolling() -> bool`
- **签名**：`func tolling() -> bool`
- **功能与适用状态**：是否正在敲钟窗口内。
- **调用方**：`oath_bell.gd:76`（`status_text`）、`:180`（`_draw`）；`scripts/systems/threat_hint.gd:86`；测试 `tests/field.gd:296/323/328`。
- **执行原理**：O(1)，`phase == "tolling"`。
- **状态与副作用**：无。
- **最短调用链**：`hint.collect_field → oath_bell.tolling → urgency = 1.0`
- **测试 / 调试**：`tests/field.gd:296/323`。

### `status_text() -> String`
- **签名**：`func status_text() -> String`
- **功能与适用状态**：HUD 的一行状态：剩余誓言 + 下一次钟声 / 打断进度。
- **调用方**：`scripts/main.gd:1276/1277`（ambient 行）。**唯一调用点**。
- **执行原理**：O(1)。`finished` → 空串；`tolling()` → 「打断 N%」（`clampf` 夹住，因为 `break_progress` 可能超过 `break_needed`）；否则 → 「誓言 N/M 钟K秒」（`ceili` 向上取整，避免显示 0 秒还在等）。
- **状态与副作用**：无。
- **最短调用链**：`main.status_lines → oath_bell.status_text`
- **测试 / 调试**：无专门测试。

### `facts() -> Dictionary`
- **签名**：`func facts() -> Dictionary`
- **功能与适用状态**：章节结算事实。
- **调用方**：`scripts/main.gd:1338/1339`；`tests/difficulty.gd:377-394`（接线断言）。
- **执行原理**：O(1)，返回 `{"oaths_all_broken": active_oaths() == 0, "toll_failed": tolls_failed > 0}`。
- **状态与副作用**：无。
- **最短调用链**：`main.on_mission_finished → chapter_facts → oath_bell.facts → achievements.on_clear`
- **测试 / 调试**：`tests/difficulty.gd:377-394`（`lan_3_yin`）。

### `tick(dt: float, world: Node) -> void`
- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：誓言钟状态机。只在 `playing`（`simulate()` 内）。
- **调用方**：`scripts/main.gd:1625`；测试 `tests/field.gd:295`（`tick(first_delay, game)` 直接跳到首钟）。
- **执行原理**：O(1)（`_fail_toll` 的召唤除外）。
  1. `finished` 直接 return；`elapsed += dt`；`queue_redraw()`；
  2. **目标缺失或已死直接 return**（不推进任何计时）；
  3. **惰性初始化**：`last_target_hp < 0.0` 时写入并算 `break_needed = maxf(1.0, target.max_hp * break_fraction)`（**下限 1.0 点伤害**，防止残血 Boss 的打断门槛低到一碰就破）；
  4. **channel / stagger 的倒计时由这里统一管理** —— 「敌人自己不会减，忘记减就会永久僵直」。`channel_left` 递减后**写回 `target.channel`**；`target.stagger > 0` 时也递减（**这里改的是目标身上的值**，同时 `oath_bell.stagger` 自己也有一份独立的计时）；
  5. `_apply_oath_regen`；`stagger = maxf(0, -dt)`；
  6. `match phase`：`wait` → `timer -= dt`，到 0 就 `_begin_toll`；`tolling` → `_account_damage`、`timer -= dt`，`break_progress >= break_needed` 就 `_break_oath`，否则 `timer <= 0` 就 `_fail_toll`。
- **状态与副作用**：`elapsed` / `channel_left` / `stagger` / `phase` / `timer` / `break_progress` / `break_needed` / `last_target_hp`；**写 `target.channel` / `target.stagger` / `target.hp`**；可能召唤敌人。
- **最短调用链**：`main.simulate → oath_bell.tick → _begin_toll → ui.toast("…响起：在钟声结束前打断它")`
- **测试 / 调试**：`tests/field.gd:286-352`（完整的打断 / 未打断 / 誓言破尽三段流程）。

### `_begin_toll(world: Node, target: Node2D) -> void`
- **签名**：`func _begin_toll(world: Node, target: Node2D) -> void`（私有）
- **功能与适用状态**：开启敲钟窗口。触发路径：`oath_bell.tick → _begin_toll`。
- **调用方**：`oath_bell.gd:105`。**无外部调用点**。
- **执行原理**：O(1)。`phase = "tolling"`、`timer = windup`、`break_progress = 0`、**重算 `break_needed`**；`channel_left = windup + 0.05` 并写进 `target.channel`（**目标进入"唱钟"：不能移动也不能起手**，`move_to` 与 `can_begin_attack` 都看 `channel`）；`effects.ring(120)`；`warning` 音效；`ui.toast`。
- **状态与副作用**：5 个成员 + `target.channel`；音效 / 特效 / toast。
- **最短调用链**：`oath_bell.tick → _begin_toll → target.channel = windup + 0.05`
- **测试 / 调试**：`tests/field.gd:295-296`。

### `_account_damage(target: Node2D) -> void`
- **签名**：`func _account_damage(target: Node2D) -> void`（私有）
- **功能与适用状态**：统计窗口内的**净伤害**。触发路径：`oath_bell.tick` 的 `tolling` 分支。
- **调用方**：`oath_bell.gd:107`。**无外部调用点**。
- **执行原理**：O(1)。`delta = last_target_hp - target.hp`，**`delta > 0` 才累加** ——「回复造成的血量上升不计入」；最后无条件更新 `last_target_hp = target.hp`。**这是 `sync_hp()` 存在的理由**。
- **状态与副作用**：`break_progress` / `last_target_hp`。
- **最短调用链**：`oath_bell.tick → _account_damage → break_progress += delta`
- **测试 / 调试**：`tests/field.gd:302-309`（打满 / 超量 / 未达三种）。

### `_break_oath(world: Node, target: Node2D) -> void`
- **签名**：`func _break_oath(world: Node, target: Node2D) -> void`（私有）
- **功能与适用状态**：打断成功。触发路径：`oath_bell.tick` 的 `tolling` 分支满足 `break_progress >= break_needed`。
- **调用方**：`oath_bell.gd:110`。**无外部调用点**。
- **执行原理**：O(1)。`oaths_broken += 1`；转 `wait` 且 `timer = interval`；**同时把 `stagger` / `channel_left` / `target.channel` 都置为 `STAGGER_TIME (2.6)`**，并额外写 `target.stagger = STAGGER_TIME`（**stagger 同时是"受伤 +25%"的标记，写在目标身上，`combat.hurt_enemy` 读取**）、`target.slow_time = maxf(_, 2.6)`；环 + 「誓言断裂 N/M」文字 + `kill` 音效；`last_event`；Toast 分两种（破尽 / 未破尽）。
- **状态与副作用**：`oaths_broken` / `phase` / `timer` / `stagger` / `channel_left` / `last_event`；`target.channel` / `target.stagger` / `target.slow_time`；音效 / 特效 / toast。
- **最短调用链**：`combat.hurt_enemy → oath_bell._account_damage → _break_oath → target.stagger = 2.6`
- **测试 / 调试**：`tests/field.gd:306-307`（打断一层 + 目标被震退）。

### `_fail_toll(world: Node, target: Node2D) -> void`
- **签名**：`func _fail_toll(world: Node, target: Node2D) -> void`（私有）
- **功能与适用状态**：窗口内没打断，钟声落定。触发路径：`oath_bell.tick` 的 `tolling` 分支超时。
- **调用方**：`oath_bell.gd:112`。**无外部调用点**。
- **执行原理**：O(|adds|)（≤ 数据给定）。`tolls_failed += 1`；转 `wait`、`timer = interval`、**把 `channel_left` 与 `target.channel` 清零**（目标恢复行动）；目标回复 `max_hp * HEAL_ON_FAIL (0.06)` 并**同步 `last_target_hp`**（防止这口血被下次 `_account_damage` 记成负伤害）；「钟声未断」文字 + `boss` 音效；**召唤回声**：逐条 `adds` 调 `world.spawn_enemy(kind, false, Vector2.INF, 1.0, "bell")`，`enemies.size() >= 64` 就 break（**受容器上限约束**）；`ui.toast` 报出实际召唤数。
- **状态与副作用**：`tolls_failed` / `phase` / `timer` / `channel_left` / `last_event`；`target.channel` / `target.hp` / `last_target_hp`；新增敌人；音效 / 特效 / toast。
- **最短调用链**：`oath_bell.tick → _fail_toll → spawn_enemy(kind, ..., "bell")`
- **测试 / 调试**：`tests/field.gd:325-330`（`tolls_failed == 1`）。

### `_apply_oath_regen(dt: float, target: Node2D) -> void`
- **签名**：`func _apply_oath_regen(dt: float, target: Node2D) -> void`（私有）
- **功能与适用状态**：誓言未破时的目标回血。触发路径：每帧 `oath_bell.tick`。
- **调用方**：`oath_bell.gd:99`。**无外部调用点**。
- **执行原理**：O(1)。`active_oaths() <= 0` 直接返回（**破尽后回血停止**）；血量未满时按 `max_hp * REGEN_FRACTION (0.009) * dt`（≈ 每秒 0.9% 最大生命）回血并夹住上限 —— 「硬拼可行但更慢，**不靠"伤害减免"惩罚玩家**」。
  **关键细节**：末尾 `last_target_hp = maxf(last_target_hp, target.hp)`（**只升不降**）—— 否则这口自动回血会让 `_account_damage` 算出一个负的 delta，把回血量从玩家的打断进度里**倒扣掉**。
- **状态与副作用**：`target.hp` / `last_target_hp`。
- **最短调用链**：`oath_bell.tick → _apply_oath_regen → target.hp += ...`
- **测试 / 调试**：`tests/field.gd:335-352`（用 `oaths_broken = oaths` 关掉回血来测别的分支）。

### `_draw() -> void`
- **签名**：`func _draw() -> void`（**引擎回调**）
- **功能与适用状态**：绘制钟体、外圈与提示。
- **调用方**：引擎回调（由 `setup` 与 `tick` 的 `queue_redraw()` 触发）。
- **执行原理**：O(1)。外圈颜色随 `tolling()` 变（`89cbed` 静默 / `ffdf9f` 敲钟中）；**钟体全部程序绘制，不依赖任何素材**（梯形钟身 + 底座矩形 + 钟摆圆点，`tolling` 时变亮）；`tolling` 时画倒计时弧 + 脉动光晕；标题「名字 · 誓言 N/M」；还有誓言时在下方写「窗口内打断，否则钟声落定」。
- **状态与副作用**：无。
- **最短调用链**：`oath_bell.tick → queue_redraw → oath_bell._draw`
- **测试 / 调试**：`tests/field.gd:504`（**缺图时誓言钟仍然生成并工作**）。

---

## 21. ward_link.gd

`extends RefCounted`。**祭司护佑（v0.6.0）**：把"优先处理支援单位"从一句提示变成一条看得见的规则。v0.5.0 的支援单位（唤灰祭司、断光哨戒）和普通敌人之间**没有任何关系**，`data/briefings.json` 写着"优先击杀祭司"，但游戏里没有任何机制支持这句话。`world.ward` 由 `main.gd:222-223` 创建（`WardLink.new()` + `setup(data.spawns.get("ward", {}))`）。

**容器语义**：链是**每帧从存活敌人派生的**，不持有引用、不进任何持久容器，因此换幕/重开/死亡不需要额外清理路径，也不会出现悬空引用。

**公平性**：护佑只改"先打谁"，不改伤害数值上限；转移比例 ≤ 0.5，且祭司自己不会因此回血（**不是治疗，是转嫁**）。

`const DEFAULT := {"radius": 230.0, "max_links": 4, "transfer": 0.3, "sources": ["summoner", "sentinel"]}`。

### `setup(config: Dictionary) -> void`
- **签名**：`func setup(config: Dictionary) -> void`
- **功能与适用状态**：装配护佑参数。开局一次性（**不在换幕时重调**）。
- **调用方**：`scripts/main.gd:223`。**唯一调用点**。
- **执行原理**：O(|config|)。`DEFAULT` 先深拷贝再逐键覆盖（**因此数据只需要写想改的那几项**）；`radius >= 60`、`max_links` 夹到 `[0,6]`、`transfer` 夹到 `[0.0, 0.5]`（**≤ 0.5 是公平性上限**）、`sources` 深拷贝；`links.clear()`。
- **状态与副作用**：写 5 个成员。
- **最短调用链**：`main._ready → ward.setup(data.spawns.get("ward", {}))`
- **测试 / 调试**：`tests/difficulty.gd:406`（数据声明后 `enabled()` 为 true）。

### `enabled() -> bool`
- **签名**：`func enabled() -> bool`
- **功能与适用状态**：护佑是否启用。
- **调用方**：`scripts/systems/combat_system.gd:48`（`hurt_enemy` 的转嫁分支）、`:102`（`split` 的守卫）、`ward_link.gd:49`（`rebuild` 的守卫）；`scripts/systems/arena_view.gd:509`（**没链就不画**）；`tests/difficulty.gd:406`。
- **执行原理**：O(1)，`max_links > 0 and transfer > 0.0 and not sources.is_empty()` —— **三个条件任一为 0/空就整体失效**（数据写残也不会让伤害凭空消失）。
- **状态与副作用**：无。
- **最短调用链**：`combat.hurt_enemy → ward.enabled → ward.split`
- **测试 / 调试**：`tests/difficulty.gd:406`。

### `rebuild(world: Node) -> void`
- **签名**：`func rebuild(world: Node) -> void`
- **功能与适用状态**：**每帧从存活敌人重建链条**。只在 `playing`（`simulate()` 内，爆炸物/弹丸轮之前）。
- **调用方**：`scripts/main.gd:1630`（`simulate()`）；测试 `tests/difficulty.gd:410/415/426`、`tests/v060_shots.gd:135`。
- **执行原理**：O(n + g·w)（g = 祭司数，w = 非支援敌人数），最坏 O(n²)。
  1. `links.clear()`；未启用直接返回；
  2. **O(n) 一趟**：**先把所有敌人的 `ward_source` 清零**，再按 `kind in sources` 分成 `guardians` / `wards`。**这一步不能省**：不这样做的话，祭司被打倒的那一帧，被护佑者身上还留着指向已死祭司的 id，直到它下一次挨打才会被清掉（渲染层也会多画一帧幽灵链）；
  3. 任一列表为空直接返回（**没有祭司就没有链，没有小怪也没有链**）；
  4. 对每个祭司：`filter` 出半径内的（O(w)）；**只在 `near.size() > max_links` 时才 `sort_custom`** —— 「比较器是脚本调用，每帧对每个祭司排一次在敌人多的时候是白花的开销」，且用 `distance_squared_to`（免开方）；
  5. 逐个结链，**`linked.size() >= max_links` 就 break**；**`int(ward.ward_source) != 0` 就 `continue`** —— 一个目标只跟一个祭司结链，避免多个祭司叠乘转移比例，让伤害计算不可解释；
  6. `_previous_total` 累计本次链数；**与上一帧不同**才更新 `last_event`；**增加**时 `link_events += 1`。
- **状态与副作用**：`links`（整体重建）、`_previous_total` / `last_event` / `link_events`；**写每个敌人的 `ward_source`**。
- **最短调用链**：`main.simulate → ward.rebuild → enemy.ward_source = guardian.get_instance_id()`
- **测试 / 调试**：`tests/difficulty.gd:410-416`（近处结链、远处不结、半径生效）、`:426-428`（祭司倒下后链立刻解除）。

### `clear_marks(world: Node) -> void`
- **签名**：`func clear_marks(world: Node) -> void`
- **功能与适用状态**：换幕前把还活着的敌人的 `ward_source` 清干净。
- **调用方**：`scripts/main.gd:373`（`clear_combat` 内，`if ward != null: ward.clear_marks(self)`）。**唯一调用点**。
- **执行原理**：O(n)。遍历敌人清零 + `links.clear()` + `_previous_total = 0`。
  注释里说明了为什么通常**不需要**它：`EnemyBase.ward_source` 随节点一起销毁，所以只有"换幕时敌人还没死"这一种情况会留下标记。
- **状态与副作用**：`enemy.ward_source` / `links` / `_previous_total`。
- **最短调用链**：`main.clear_combat → ward.clear_marks(self)`
- **测试 / 调试**：`tests/difficulty.gd:426-428`（间接）。

### `split(world: Node, enemy: Node2D, amount: float) -> Dictionary`
- **签名**：`func split(world: Node, enemy: Node2D, amount: float) -> Dictionary`（返回 `{to_target, to_guardian, guardian}`）
- **功能与适用状态**：**伤害结算入口** —— amount 打在被护佑的敌人身上时把它拆成两份。
- **调用方**：`scripts/systems/combat_system.gd:49`（`hurt_enemy` 内）。**唯一调用点**；`tests/difficulty.gd:420/430` 经 `hurt_enemy` 间接。
- **执行原理**：O(1)。三重守卫都返回**全额给目标**（**不会凭空吃掉伤害**）：未启用 或 `ward_source == 0`；`instance_from_id` 得到的 guardian **无效 / 已死 / kind 不在 `sources` 里**（**这条顺手把 `enemy.ward_source` 清成 0，属于惰性清理**）。通过则 `moved = amount * transfer`，返回 `{to_target: amount - moved, to_guardian: moved, guardian}`。
  **调用方 `hurt_enemy` 会先扣祭司再扣自己**（`combat_system.gd:50-55`），于是"无脑打小怪会先把祭司打醒"，而不是白打。
- **状态与副作用**：**可能写 `enemy.ward_source = 0`**；其余只读。
- **最短调用链**：`combat.hurt_enemy → ward.split → guardian.take_damage(to_guardian)`
- **测试 / 调试**：`tests/difficulty.gd:420/430`（转嫁比例与祭司承伤）。

### `status_text() -> String`
- **签名**：`func status_text() -> String`
- **功能与适用状态**：HUD 用：**只在场上有链时才显示**。
- **调用方**：`scripts/main.gd:1272/1273`（ambient 行）。**唯一调用点**。
- **执行原理**：O(1)。`_previous_total <= 0` 返回空串；否则「护佑 N 链」。**读的是 `_previous_total` 而不是 `links`** —— 后者是 { guardian_id: [target_ids] } 的嵌套结构，逐层求和更贵。
- **状态与副作用**：无。
- **最短调用链**：`main.status_lines → ward.status_text`
- **测试 / 调试**：`tests/difficulty.gd:413`（HUD 会显示护佑链行）。

### `link_positions(world: Node) -> Array`
- **签名**：`func link_positions(world: Node) -> Array`（返回 `[[祭司位置, 被护佑者位置], ...]`）
- **功能与适用状态**：渲染用。**渲染层只读，不改状态。**
- **调用方**：`scripts/systems/arena_view.gd:511`（`draw_ward_links`）；`tests/difficulty.gd:428`。`world` 参数**在函数体内未使用**（两端实体都从 `links` 里的 id 反查）。
- **执行原理**：O(链数)。对 `links` 的每个祭司 id：`instance_from_id` + 有效性/存活检查（无效就跳过整条）；再对每个目标 id 同样检查，都有效才 `append([guardian.position, target.position])`。
- **状态与副作用**：无。
- **最短调用链**：`main.view._draw → draw_ward_links → ward.link_positions`
- **测试 / 调试**：`tests/difficulty.gd:428`（祭司倒下后渲染层的链也清空）。

---

## 22. beacon.gd

`extends Node2D`。**防守目标的灯芯/钟壁**：只有主控制器在战斗允许时才 tick，被摧毁时发一次信号。`signal destroyed(beacon: Node2D)`。`world.beacon` 由 `main.gd:885-889` 创建（`Beacon.new()` + `setup(name, hp)` + 接 `destroyed` 到 `on_beacon_destroyed` + `actors.add_child`）。

### `setup(beacon_name: String, beacon_hp: float) -> void`
- **签名**：`func setup(beacon_name: String, beacon_hp: float) -> void`
- **功能与适用状态**：装配灯芯。章节开局 / 换幕（`main.gd:1857` 只重置 hp，不重调本函数）。
- **调用方**：`scripts/main.gd:886`。**唯一调用点**。
- **执行原理**：O(1)。`max_hp = maxf(1.0, beacon_hp)`（**下限 1.0，防止数据写 0 让灯芯一碰就碎**）、`hp = max_hp`（**满血出场**）。`queue_redraw()`。
- **状态与副作用**：写 `title` / `max_hp` / `hp`。
- **最短调用链**：`main.begin_chapter → beacon.setup("灯芯", 150.0) → beacon.destroyed.connect(on_beacon_destroyed)`
- **测试 / 调试**：`tests/story.gd:162`（守灯章生成灯芯，`max_hp == 150`）。

### `take_damage(amount: float) -> bool`
- **签名**：`func take_damage(amount: float) -> bool`（**返回是否真的承受了这次伤害**）
- **功能与适用状态**：灯芯受伤。由敌人的贴灯啃咬（`main.damage_beacon`，每帧 `contact_damage * dt * 0.55`）与测试调用。
- **调用方**：`scripts/main.gd:1689`（`damage_beacon`）；`scripts/systems/debug_director.gd:472`（F12 调试：一击打碎）；测试 `tests/runtime.gd:150`、`tests/acts.gd:343`、`tests/story.gd:172`、`tests/field.gd:271`、`tests/capture.gd:70`。
- **执行原理**：O(1)。**三重守卫**：`hp <= 0`（已碎）、`amount <= 0` 都返回 false（**碎掉的灯芯留在场上作为画面，但不再结算** —— `tests/runtime.gd:152` 专门断言了这一条）。否则扣血（夹住下限 0）、置 `hit_flash = 0.2`、`damaged = true`；**`hp <= 0` 时 `destroyed.emit(self)`**（只在这一帧发一次）；`queue_redraw()`；返回 true。
- **状态与副作用**：`hp` / `hit_flash` / `damaged`；**发 `destroyed` 信号**（连到 `main.on_beacon_destroyed` → `chronicle_failed(...)`）；`queue_redraw()`。
- **最短调用链**：`main.simulate → damage_beacon → beacon.take_damage → destroyed.emit → main.on_beacon_destroyed → chronicle_failed`
- **测试 / 调试**：`tests/runtime.gd:150-152`（打碎后留在场上但不结算）、`tests/story.gd:172`、`tests/field.gd:271`、`tests/acts.gd:343`（幕间休整把灯芯修满）。

### `tick(dt: float) -> void`
- **签名**：`func tick(dt: float) -> void`
- **功能与适用状态**：动画计时。只在 `playing`（`simulate()` 内，**在 `damage_beacon` 之前**）。
- **调用方**：`scripts/main.gd:1620`；`tests/capture.gd:71`。**`scripts/` 内唯一调用点**。
- **执行原理**：O(1)。`elapsed += dt`（供 `_draw` 的呼吸 `sin(elapsed * 2.4)`）；`hit_flash = maxf(0, -dt)`；`queue_redraw()`。**注意：即使 `hp <= 0` 也照常 tick**（碎掉的灯芯还要继续画）。
- **状态与副作用**：`elapsed` / `hit_flash`；`queue_redraw()`。
- **最短调用链**：`main.simulate → beacon.tick → queue_redraw`
- **测试 / 调试**：`tests/capture.gd:70-72`（伤害 + tick + 环，用于截图）。

### `ratio() -> float`
- **签名**：`func ratio() -> float`
- **功能与适用状态**：剩余血量比例。
- **调用方**：**无任何调用点**（`rg "\.ratio\(\)"` 全项目不命中本函数）。这是一处「声明了但零引用」的接口 —— `_draw` 里的血条直接用 `ratio()`… **等等，`_draw` 里的第 46 行确实调用了 `ratio()`**（`draw_rect(..., 2 * ratio(), ...)` 与 `if ratio() > 0.35`），因此它是**被内部调用的**，只是没有任何外部消费者。
- **执行原理**：O(1)，`clampf(hp / max_hp, 0.0, 1.0)`。`max_hp` 下限 1.0 保证了不会除零。
- **状态与副作用**：无。
- **最短调用链**：`beacon._draw → beacon.ratio`
- **测试 / 调试**：无专门测试。

### `_draw() -> void`
- **签名**：`func _draw() -> void`（**引擎回调**）
- **功能与适用状态**：绘制灯芯本体、光晕、血条与文字。
- **调用方**：引擎回调。
- **执行原理**：O(1)。**脉动**：`pulse = 1.0 + sin(elapsed * 2.4) * 0.04`（幅度很小，只求"活着"的观感）。层次：外光晕（alpha 0.06）+ 中环（0.35）+ 暗底 + **灯芯本体**（`hp > 35%` 时暖金 `ffcf86`，否则转红 `ff8b6b`）+ 内白点。**顶部血条**：底槽 `412c39` + 填充（`ratio() > 0.35` 时暖金，否则红）。底部文字 `"名字 HP/MAX"`。
- **状态与副作用**：无。
- **最短调用链**：`beacon.tick → queue_redraw → beacon._draw`
- **测试 / 调试**：`tests/capture.gd:65-72`（截图构图：两只敌人 + 灯芯受伤）；`tests/field.gd:498`（缺图时仍能工作）。

---

## 23. rest_system.gd

`extends RefCounted`。**幕间休整**：一章之内每完成一幕给一次三选一。理由：一章拉到 25~35 分钟之后，如果中途没有任何资源与构筑变化，后半段只会变成"同样的打法再打二十分钟"。休整把资源节奏铺进一章内部：**每次都是有限的三选一，不能全拿，也不能无限回血**。

与幕的关系：`StageDirector` 只负责"当前幕的目标与节奏"，休整由主控制器在 `act_finished` 之后插入，**选完再调用 `director.next_act()`**。`world.rests` 由 `main.gd:194` 创建。

### `roll(source: Dictionary, rng: RandomNumberGenerator, count: int) -> Array`
- **签名**：`func roll(source: Dictionary, rng: RandomNumberGenerator, count: int) -> Array`
- **功能与适用状态**：从候选里**无放回**抽 count 个。`rest` 状态下由 `enter_rest` 调用。
- **调用方**：`scripts/main.gd:1879`（`rest_offers = rests.roll(data.rests, rng, int(data.rests.get("offers", 3)))`）。**唯一调用点**。
- **执行原理**：O(池大小)（`remove_at` 是线性搬移，`count` ≤ 池大小）。先把 `source.entries` 抄进 `pool`；空池返回 `[]`；`wanted = clampi(count, 1, pool.size())`；循环 `rng.randi_range(0, size-1)` → `append` → `remove_at(index)`。
  注释里的"已经用过的条目不会因为重复抽取而失效（每次都能选）"是说**本函数不做历史过滤** —— 过滤（如果有）发生在数据层或主控制器。
- **状态与副作用**：推进 `rng`；无成员写入（`offers` 由主控制器的 `rest_offers` 保存，不是本对象）。
- **最短调用链**：`director.act_finished → main.enter_rest → rests.roll(data.rests, rng, 3) → ui.button(...)`
- **测试 / 调试**：`tests/acts.gd:120/266`、`tests/pacing.gd:248`、`tests/repro_rest.gd`、`tests/runtime.gd:45`（都经 `game.choose_rest` 间接）。

### `apply(world: Node, entry: Dictionary, source: Dictionary) -> String`
- **签名**：`func apply(world: Node, entry: Dictionary, source: Dictionary) -> String`（**返回一句给玩家看的结果说明**）
- **功能与适用状态**：应用一项休整。`rest` 状态，玩家点选后。
- **调用方**：`scripts/main.gd:1958`（`choose_rest`）。**唯一调用点**。
- **执行原理**：O(|effects|)。遍历 `entry.effects` 的每个键，`match` 九种效果，每种都往 `notes` 追加一句中文：
  - `heal_fraction`：`player.heal(max_hp * value)`，**走 `heal_gate` 因此受恢复预算约束**；返回值 > 0 时报实际回复量，否则报「生命已满（或本幕恢复用尽）」（**不谎报**）；
  - `max_hp` / `damage`：直接加；
  - `speed`：`minf(340.0, ...)`（**上限 340**）；`armor`：`minf(8.0, ...)`（**上限 8**）；`gold`：`inventory.gold += int(value)`；
  - `resource_max`：`kit.resource_max *= (1 + value/100)`；
  - `supply`：三类补给各 `mini(max_supply=3, +value)`；
  - `ally_heal_fraction`：**仅在 `world.has_ally()` 时**回复同伴；
  - 未知键 → 「未知效果：X」（**不静默吞掉**）。
  最后 `world.achievements.record("rest_taken", {"rest_id": entry.id, "act": director.act_index + 1})`，返回 `"、".join(notes)`。
  **「所有效果都有上限」是这个文件的显式契约**（补给 3、护甲 8、速度 340），避免长章节里数值无限膨胀。
- **状态与副作用**：改 `player` 的 `hp` / `max_hp` / `damage` / `speed` / `armor`；`inventory.gold` / `inventory.supplies`；`kit.resource_max`；`ally.hp`；**`achievements.record("rest_taken", ...)`**。
- **最短调用链**：`玩家点休整选项 → main.choose_rest → rests.apply(self, offer, data.rests) → achievements.record`
- **测试 / 调试**：`tests/acts.gd:266-276`（`choose_rest(0)` 直接调用 + **界面上点得动**那条）；`tests/pacing.gd:248`、`tests/difficulty.gd:311/494/648/775/815`（都靠它推进流程）。

---

## 未覆盖名单

**空。** 本卷按 `rg -n "^\s*(static\s+)?func " scripts/systems/<每个文件>` 的逐文件枚举与源码逐条比对，23 个文件的 275 个函数全部有独立条目。

需要额外记一笔的**「声明了但零引用」接口**（它们仍然在 275 之内，条目里已分别标注）：

本表在定稿前**逐条用 `rg` 复核过**，其中两条初稿判断在复核时被推翻（`swarm_hard_cap_bonus` 与 `windup_seconds` 其实都有生产调用），已按复核结果改正 —— 这也是「写了'被 X 调用'就必须能搜到」这条要求的实际执行痕迹。

| 文件 | 函数 | 状态 |
|---|---|---|
| `stage_director.gd` | `fail_mission` | **全项目零引用**；主控制器走自己的 `chronicle_failed()`（`main.gd:1069`） |
| `stage_director.gd` | `pressure_value` | **全项目零引用**（`scripts/`、`tests/`、`tools/` 都搜不到） |
| `stage_director.gd` | `warden_requested` | 生产代码零引用（主控制器直接读 `director.boss_active`）；只剩 `tests/acts.gd:396`、`tests/pacing.gd:270` 两条断言 |
| `difficulty_curve.gd` | `recovery_sources` | 全项目零引用（接入由各调用点自己走 `heal_gate` 完成） |
| `map_theme.gd` | `tint` | 零引用（`arena_view.gd:376` 用的是 `director.current().tint`） |
| `map_theme.gd` | `enemy_friction` | 零引用（冰面用 `speed_multiplier` 近似，而不是真的给敌人惯性） |
| `character_kit.gd` | `reset` | 零引用（换关靠重建整局而不是复用实例） |
| `character_kit.gd` | `ratio` | 零引用（HUD 显示的是 `text()` 的数值） |
| `effects_system.gd` | `combo_pending` | 零引用（注释说供测试与 HUD 读，两侧都还没接） |
| `item_system.gd` | `count_owned` | `scripts/` 零引用；只有 `tests/v040.gd:158` 用 |
| `altar.gd` | `active` | 零引用；主控制器用 `is_instance_valid(altar)` |
| `lamp.gd` | `ratio` | 零引用（`_draw` 直接用 `charge`） |
| `recovery_budget.gd` | `ratio` | 无外部消费者；仅 `status_text`（同文件 `:88`）内部调用 |
| `recovery_budget.gd` | `validate_table` | 零引用；尚未接进 `difficulty_curve.validate()` 那条自检链 |
| `beacon.gd` | `ratio` | 仅 `_draw`（`beacon.gd:46` 两处）内部调用，无外部消费者 |

**明确不是零引用的两个**（初稿曾误判，此处留档以免再犯）：

- `difficulty_curve.gd → swarm_hard_cap_bonus`：被 `scripts/main.gd:72` 的 `hard_enemy_cap()` 调用（enemy 硬上限 64 + 加成）。
- `difficulty_curve.gd → windup_seconds`：被 `scripts/main.gd:1737` 的同名包装函数调用，而后者由 `scripts/actors/enemies/enemy_base.gd:119` 经 `world.has_method("windup_seconds")` 鸭子类型调用 —— **这条链路里有一层运行时分发，纯按函数名 grep 很容易漏掉**。

另有两处**已发现的实现与命名不一致**（不影响功能，仅供读者注意）：

1. `combat_system.gd` 的 `enemy_shot(_world, ...)` 参数带下划线前缀，但函数体内仍在用它（`_world.audio.play_sfx`）。
2. `stage_director.gd` 的 `_enter_act(next_index, _silent = false)` 第二个参数在函数体内**完全没有被使用**。

最后重申卷首的口径提醒：本索引写于 v0.6.0 开发中，`combat_system.gd`、`difficulty_curve.gd`、`effects_system.gd`、`spawn_director.gd`、`run_metrics.gd`、`scripts/main.gd` 与 `data/difficulty.json`、`data/spawns.json` 正被并发修改。**动态数值与精确断言数请以代码或 `tools/difficulty_report.py` 的自动报告为准。**
