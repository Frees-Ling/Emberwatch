# 全函数索引 · 02 actors

> 本卷扫描时间：2026-09-29 15:37 CST ｜ 工作树 HEAD：97e44c0 ｜ 分支：feature/v0.6.0-difficulty-depth
> 未提交变动（本卷涉及的文件中）：scripts/main.gd（并发修改中，不在本卷）；本卷涉及的 actors/ 目录**无未提交变动**。
> 说明：v0.6.0 仍在开发中，函数签名以本工作树的最后扫描版本为准。

核实命令（本次实际执行过）：

```
$ /opt/homebrew/bin/git status --porcelain -- scripts/actors
（无输出）
$ /opt/homebrew/bin/git rev-parse --short HEAD
97e44c0
$ /opt/homebrew/bin/git branch --show-current
feature/v0.6.0-difficulty-depth
$ rg -n "^\s*(static\s+)?func " scripts/actors | wc -l
46
```

注：`/usr/bin/git` 在本机因 Xcode 许可未接受而不可用，故改用 `/opt/homebrew/bin/git`（2.55.0）。

---

## 本卷覆盖

| 文件 | 函数数 | 函数清单 |
| --- | --- | --- |
| `scripts/actors/actor_base.gd` | 5 | configure / take_damage / set_animation_frozen / animate_tick / _draw |
| `scripts/actors/player.gd` | 8 | setup / tick / dash / heal / take_damage / xp_needed / apply_upgrade / apply_character |
| `scripts/actors/ally.gd` | 8 | setup / fallback_tint / set_order / goal_point / tick / fire / take_damage / _draw |
| `scripts/actors/enemies/enemy_base.gd` | 12 | clear_warning / has_line_warning / has_area_warning / has_ring_warning / has_summon_warning / setup / tick / move_to / hit_damage / contact / begin_windup / _draw |
| `scripts/actors/enemies/archer.gd` | 1 | fire_volley |
| `scripts/actors/enemies/bomber.gd` | 1 | tick |
| `scripts/actors/enemies/boss.gd` | 4 | stage_for_ratio / next_attack_kind / enter_stage / tick |
| `scripts/actors/enemies/brute.gd` | 1 | tick |
| `scripts/actors/enemies/caster.gd` | 2 | tick / fire_volley |
| `scripts/actors/enemies/charger.gd` | 1 | tick |
| `scripts/actors/enemies/chaser.gd` | 1 | tick |
| `scripts/actors/enemies/sentinel.gd` | 1 | tick |
| `scripts/actors/enemies/summoner.gd` | 1 | tick |
| **合计** | **46** | — |

`rg` 结果与任务给定的 46 完全一致，无差异。

### 关于 state

主控制器的 `state` 取值（`scripts/main.gd` 中实际出现过的字符串）：
`menu` / `map` / `briefing` / `playing` / `paused` / `story` / `help` / `settings` / `achievements` / `codex` / `intermission` / `choice` / `upgrade` / `relic` / `build` / `shop` / `rest` / `ending` / `won` / `quitting`。

只有 `playing` 会走 `main.simulate(dt)`；其余 state 下**没有任何 actor 的 `tick` 被调用**（`main.gd:1551` 的 `if state == "playing": simulate(dt)`）。因此下文凡写「仅 playing」，指的是「只有在 `simulate` 里才被调到」。

### 关于 enemy kind 与脚本的对应（`scripts/main.gd:27`）

```
crawler → chaser.gd      runner → charger.gd    brute → brute.gd
caster  → caster.gd      archer → archer.gd     bomber → bomber.gd
summoner→ summoner.gd    sentinel → sentinel.gd boss → boss.gd
```

---

# 一、`scripts/actors/actor_base.gd`（5）

所有实体的公共基类（`extends Node2D`）。提供生命、`died` 信号、碰撞半径与「静态图 + 程序动画」两套动作表现。玩家、同行者、全部敌人、以及场地对象都可能挂在这棵树下的 `actors` 容器里——这正是 `set_animation_frozen` 必须做成显式接口的原因。

## 1.1 `configure(stats: Dictionary, texture: Texture2D, color: Color) -> void`

- **签名**：`func configure(stats: Dictionary, texture: Texture2D, color: Color) -> void`
- **功能与适用状态**：一次性构建实体外观与基础数值。不属于任何 gameplay state 的逐帧逻辑；只在「建角色 / 出怪」的装配阶段被调用一次。
- **调用方 / 触发入口**：三个子类的 `setup()` 各一处——`player.gd:49`、`ally.gd:23`、`enemies/enemy_base.gd:81`。**没有**任何其它调用点（`rg "\bconfigure\b" scripts/` 只回这 4 行）。
- **执行原理 / 关键分支**：
  - 从 `stats` 取 `hp`/`radius`/`speed`，`float(stats.get(...))` 带默认值 100/16/60。
  - 建 `Node2D visual` → `Sprite2D sprite`；有贴图时 `sprite.scale = Vector2.ONE * radius * 3.4 / maxf(宽, 高)`（把贴图归一化到约 3.4 倍半径）。
  - 建 `ShaderMaterial`，`preload("res://shaders/hit_flash.gdshader")`，挂到 `sprite.material`。
  - 分支：`ResourceLoader.exists("res://assets/animations/%s.tres" % kind)` 为真则额外建 `AnimatedSprite2D`（`speed_scale = 0`、play `idle`、隐藏 sprite、按第一帧尺寸重算 scale）；为假则退回 `animate_tick` 的程序动画。
  - 末尾 `queue_redraw()`。无循环，O(1)。
- **状态与副作用**：写 `max_hp` / `hp` / `radius` / `speed` / `fallback_color` / `visual` / `sprite` / `hit_material` / `animation`；向 self `add_child(visual)`。**注意**：每次调用都新建一个 `visual` 子节点，没有对应的清理路径，重复调用会累积子节点（实际用法是新建实例后调一次，所以不构成当前 bug）。
- **调用例子 / 最短调用链**：`main.spawn_enemy → enemy.setup → configure`
- **相关测试 / 调试办法**：无专门测试。间接覆盖在 `tests/smoke.gd`、`tests/warnings.gd`（都通过 `game.spawn_enemy` 走到这里）。F12 调试侧边栏（`scripts/ui/debug_sidebar.gd`）的「出怪」入口也走同一条路径。

## 1.2 `take_damage(amount: float) -> bool`

- **签名**：`func take_damage(amount: float) -> bool`（参数无默认值）
- **功能与适用状态**：通用扣血 + 死亡信号。仅 playing 中由战斗系统调用；测试脚本也会直接调（不依赖 state）。
- **调用方 / 触发入口**：
  - `scripts/systems/combat_system.gd:58` `if enemy.take_damage(amount):`（`hurt_enemy` 内）——敌人脚本本身**不覆盖** `take_damage`，所以走的就是这里。
  - `player.gd:118` `var accepted := super.take_damage(...)`、`ally.gd:77` `var accepted := super.take_damage(amount)`。
  - `enemies/bomber.gd:10` `take_damage(max_hp + 1)`（自爆自杀）。
  - 测试：`tests/smoke.gd:76,155,163,168`、`tests/acts.gd:343`、`tests/story.gd:172,195,217,280`、`tests/field.gd:271,357,439`、`tests/achievements.gd:199,277`、`tests/capture.gd:70`、`tests/runtime.gd:150`、`tests/runtime_freeze.gd:179`、`tests/difficulty.gd:425`。
  - 调试：`scripts/systems/debug_director.gd:193`（秒杀同伴）、`:472`（秒杀灯芯）、`:477`（秒杀玩家）。
- **执行原理 / 关键分支**：早退守卫 `if dead or amount <= 0: return false`（已经死了不重复发信号——`ally.take_damage` 的「只发一次 downed」依赖这一点）；`hp = maxf(0, hp - amount)`；`hit_flash = 0.15`（驱动受击闪白）；`if hp <= 0` → `dead = true` + `died.emit(self)`。O(1)。
- **状态与副作用**：`hp` / `hit_flash` / `dead`；发出 `died(actor)` 信号。连接点：`main.gd:327`（玩家）、`main.gd:1761`（敌人）。
- **调用例子 / 最短调用链**：`combat.hurt_enemy → enemy.take_damage → died.emit → main.on_enemy_died`
- **相关测试 / 调试办法**：`tests/smoke.gd:76`、`:163`；`tests/runtime_freeze.gd` 与 `tests/runtime.gd` 都依赖死亡后的状态切换。

## 1.3 `set_animation_frozen(frozen: bool) -> void`

- **签名**：`func set_animation_frozen(frozen: bool) -> void`
- **功能与适用状态**：非 playing 的每一帧把动画速度置 0，恢复 playing 时置 1。适用于**所有** `state != "playing"`（paused / story / upgrade / rest / menu / …）。
- **调用方 / 触发入口**：唯一调用点 `scripts/main.gd:1560`，位于 `_physics_process`：

  ```gdscript
  var animation_frozen := state != "playing"
  for actor in actors.get_children():
      if actor is ActorBase:
          actor.set_animation_frozen(animation_frozen)
  ```

- **执行原理 / 关键分支**：`if animation == null: return`（没有 SpriteFrames 资源的实体安全跳过，例如守灯灯芯这类普通 `Node2D`）；否则 `animation.speed_scale = 0.0 if frozen else 1.0`。O(1)。
- **状态与副作用**：只改 `animation.speed_scale`。**不**改 `state`、不发信号。
- **调用例子 / 最短调用链**：`main._physics_process（每物理帧）→ if actor is ActorBase → set_animation_frozen(state != "playing")`
- **相关测试 / 调试办法**：`tests/runtime_freeze.gd:91` `check(game.player.has_method("set_animation_frozen"), ...)`；`:92` 断言灯芯**没有**这个方法（冻结循环必须靠类型判断跳过）。文件头注释记的 v0.3.0 事故（属性探测每帧抛 SCRIPT ERROR 并让 `_physics_process` 提前返回）就以这个套件为准。

## 1.4 `animate_tick(dt: float) -> void`

- **签名**：`func animate_tick(dt: float) -> void`
- **功能与适用状态**：程序动画 + 静态图动作选择，每模拟帧一次。仅 playing 有意义（暂停时由 `set_animation_frozen` 冻住）。
- **调用方 / 触发入口**：全部可达实体类的 `tick` 末尾——`player.gd:77`、`ally.gd:57`、`enemies/enemy_base.gd:92`、`enemies/boss.gd:133`、`enemies/brute.gd:22`、`enemies/bomber.gd:20`、`enemies/caster.gd:29`、`enemies/charger.gd:33`、`enemies/sentinel.gd:27`、`enemies/summoner.gd:44`。这些 `tick` 都由 `main.gd:1575`（玩家）、`main.gd:1614`（敌人）、`main.gd:1633`（同伴）在 `simulate` 内驱动。
- **执行原理 / 关键分支**：
  - `anim_time += dt`；`hit_flash` 与 `attack_pose` 线性衰减到 0。
  - 分支 `moving := velocity.length() > 5` 决定呼吸频率与幅度：移动时 `sin(anim_time * 12)`、`±2.2px` 起伏、`±0.045rad` 摇摆；静止时 `sin(anim_time * 3)`、`±0.8px`。
  - `visual.scale` 做挤压拉伸；`attack_pose > 0` 时强制 `Vector2(1.12, 0.88)`（出手前倾）。
  - 写 shader 参数 `flash = hit_flash / 0.15`；`velocity.x != 0` 时定 `sprite.flip_h`。
  - 有 AnimatedSprite2D 时按优先级选动画：`hurt`（受击）> `attack`（出手）> `walk`（移动）> `idle`，且只在 `animation.animation != name` 时 `play`。
  - 末尾 `queue_redraw()`。无循环，O(1)。
- **状态与副作用**：`anim_time` / `hit_flash` / `attack_pose` / `visual.position` / `visual.rotation` / `visual.scale` / `hit_material` 的 shader 参数 / `sprite.flip_h` / `animation.speed_scale`、`animation.flip_h`、当前动画名；触发一次重绘。
- **调用例子 / 最短调用链**：`main.simulate → enemy.tick → animate_tick`
- **相关测试 / 调试办法**：无专门测试（动画表现由截图套件 `tests/v041_shots.gd`、`tests/v060_shots.gd`、`tests/theme_shots.gd` 观察）。

## 1.5 `_draw() -> void`

- **签名**：`func _draw() -> void`
- **功能与适用状态**：Godot `CanvasItem` 回调，引擎在 `queue_redraw()` 之后的渲染帧自动调用，**不是**手工 API。
- **调用方 / 触发入口**：引擎渲染管线（`CanvasItem._draw`）。子类里 `ally.gd:83` 与 `enemies/enemy_base.gd:128` 会先 `super._draw()`。
- **执行原理 / 关键分支**：
  - `draw_set_transform(Vector2(0, 7), 0, Vector2(1, 0.35))` 把圆压成椭圆当脚下阴影，再还原变换。
  - 分支 `if sprite and not sprite.texture and not animation`：无贴图无动画时画 `fallback_color` 实心圆 + 两个高光点当眼睛（占位脸）。
  - 分支 `if hp < max_hp and not dead`：画血条（底槽 + `hp / max_hp` 比例的填充）。
  - 全部是常量次数的绘制调用，O(1)。
- **状态与副作用**：只绘制，不改任何成员。
- **调用例子 / 最短调用链**：`animate_tick → queue_redraw → 引擎下一帧 _draw`
- **相关测试 / 调试办法**：无专门测试；视觉回归靠截图套件（`tests/art_ground.gd`、`tests/v041_shots.gd`、`tests/v060_shots.gd`）。

---

# 二、`scripts/actors/player.gd`（8）

`extends "res://scripts/actors/actor_base.gd"`。玩家同时是构筑容器：所有升级都写在这一个类上的成员变量里，`main` 只负责挑升级项。

## 2.1 `setup(texture: Texture2D, profile: Dictionary = {}) -> void`

- **签名**：`func setup(texture: Texture2D, profile: Dictionary = {}) -> void`
- **功能与适用状态**：设 `kind` 并建基础外观。装配阶段一次调用，与 state 无关。
- **调用方 / 触发入口**：`scripts/main.gd:323` `player.setup(textures.get("player"), profile)`，位于 main 里「解体旧 player → `Player.new()` → 装配」那一段（`main.gd:318-330`）。
- **执行原理 / 关键分支**：`kind = "player" if profile.get("id", "lan") == "lan" else "player_" + str(profile.id)` —— 默认角色 lan 用 `res://assets/animations/player.tres`，其它角色用 `player_<id>.tres`（`configure` 里按 `kind` 拼路径）。随后 `configure({"hp": 110, "speed": 220, "radius": 17}, texture, Color("efcf92"))`。O(1)。
- **状态与副作用**：`kind` + `configure` 的全部副作用。
- **调用例子 / 最短调用链**：`main（选角色 / 重开）→ Player.new() → player.setup → configure`
- **相关测试 / 调试办法**：无专门测试（所有测试都用 `game.player`，走的是 main 的建角色路径，例如 `tests/smoke.gd:48`、`tests/runtime.gd`）。

## 2.2 `tick(dt: float, arena: Rect2, direction: Vector2) -> void`

- **签名**：`func tick(dt: float, arena: Rect2, direction: Vector2) -> void`
- **功能与适用状态**：仅 playing。推进全部计时器、算移动、夹在竞技场内、做动画与无敌闪烁。
- **调用方 / 触发入口**：
  - `scripts/main.gd:1575`（`simulate` 内）：`player.tick(dt, ARENA, Input.get_vector("move_left", "move_right", "move_up", "move_down"))` —— 方向直接来自输入，玩家**没有** AI。
  - 测试直接调：`tests/v040.gd:255,259`、`tests/smoke.gd:50`。
- **执行原理 / 关键分支**：
  - 先递减：`slow_time` / `invulnerable` / `dash_cd` / `orbit_timer`（无下限钳制）/ `skill_cd` / `dash_time` / `shot_timer`（无下限钳制）/ `aura_timer`（无下限钳制）。
  - `direction != Vector2.ZERO` 时更新 `facing`。
  - `move_speed = speed * speed_multiplier * (slow_factor if slow_time > 0.0 else 1.0)` —— 受伤减速与地图主题（灰潮圈）叠乘。
  - **三分支移动**：`dash_time > 0` → `move_velocity = facing * 760`（冲刺瞬发，不受惯性影响）；`inertia` 为真 → 用 `lerp` 做加速（`inertia_accel`）/ 摩擦（`inertia_friction`）的滑地手感（霜原）；否则 `move_velocity = desired`。
  - `velocity = move_velocity + external_push`（风道推力单独叠加，不被减速乘到）；`position += velocity * dt`；`position.clamp(arena.position + ONE*20, arena.end - ONE*20)`。
  - `animate_tick(dt)`；`visual.visible = invulnerable <= 0 or int(invulnerable * 20) % 2 == 0` —— 无敌期 20Hz 闪烁（注意：这行会把 AnimatedSprite2D 一起藏掉，因为两者都在 `visual` 下）。
  - 无循环，O(1)。
- **状态与副作用**：上列全部计时器、`facing` / `move_velocity` / `velocity` / `position` / `visual.visible`，以及 `animate_tick` 的全部副作用。
- **调用例子 / 最短调用链**：`main.simulate → player.tick → position += velocity * dt`
- **相关测试 / 调试办法**：`tests/smoke.gd:48-50`（冲刺就绪 / 冷却）；`tests/v040.gd:255,259`（灰潮减速与滑地手感）；`tests/runtime.gd`。F12 侧边栏的「玩家」分组可实时看数值。

## 2.3 `dash() -> bool`

- **签名**：`func dash() -> bool`
- **功能与适用状态**：仅 playing（由按键回调触发）。冲刺本身是一个 0.18 秒的状态，由 `tick` 消费。
- **调用方 / 触发入口**：`scripts/main.gd:1531`，位于 `_unhandled_key_input`：

  ```gdscript
  if event.is_action_pressed("dash") and player.dash():
      effects.burst(...); audio.play_sfx("dash", ...)
      if player.dash_burst: combat.explode(self, player.position, 95, player.damage * 0.9, true)
  ```

- **调用事件路径**：玩家按空格（`main.gd:309` 的 `"dash":[KEY_SPACE]`）→ `main._unhandled_key_input` → `player.dash` → 返回 `true` 时连播特效与（有 `dash_burst` 时）范围爆炸。测试：`tests/smoke.gd:48`（`check(game.player.dash(), "dash ready")`）、`:49`（`check(not game.player.dash(), "dash cooldown")`）。
- **执行原理 / 关键分支**：`if dead or dash_cd > 0: return false`；否则 `dash_time = 0.18`、`dash_cd = dash_interval`、`invulnerable = maxf(invulnerable, 0.3)`，返回 `true`。O(1)。返回值即「这一次按键是否真的生效」，调用方不能只看按键。
- **状态与副作用**：`dash_time` / `dash_cd` / `invulnerable`；不发信号。
- **调用例子 / 最短调用链**：玩家按空格 → `main._unhandled_key_input` → `player.dash()` → 下一次 `player.tick` 走 `dash_time > 0` 分支以 760px/s 位移
- **相关测试 / 调试办法**：`tests/smoke.gd:48-49`。

## 2.4 `heal(amount: float) -> float`

- **签名**：`func heal(amount: float) -> float`（返回**实际**回复量，成员 `heal_gate := Callable()` 定义在本函数上方）
- **功能与适用状态**：全项目唯一的玩家回血入口。任何 state 都可以调（升级/休整/结算的 UI 回调里都会调），但「回复预算」只在 `main.health_gate_active()` 为真（长夜纪事模式）时才起作用。
- **调用方 / 触发入口**（`rg "\.heal\(" scripts/ tests/` 的实际结果）：
  - `scripts/main.gd:329` `player.heal_gate = heal_gate`（装配，不是调用）。
  - `scripts/main.gd:941` / `:944`（掉落/拾取的回复值）、`:1114`、`:1358` / `:1361`、`:2113`（`protect` 选项）、`:2133`、`:2232`。
  - `scripts/systems/run_inventory.gd:53`（遗物回血，`<= 0.0` 时特意区分「没回上」）、`:102`（`kill_heal` 击杀回血）。
  - `scripts/systems/rest_system.gd:36` / `:40`（幕间休整）。
  - `scripts/actors/player.gd:146`（自己的 `apply_upgrade` 的 `"health"` 分支）。
  - 测试：`tests/difficulty.gd:470,479,484`。
- **执行原理 / 关键分支**：
  - `if amount <= 0.0 or dead: return 0.0`。
  - `needed = minf(amount, max_hp - hp)` —— **只申请真正缺的那部分**，满血时 `needed <= 0.0` 直接返回 0，不会白吃预算。
  - `heal_gate.is_valid()` 时 `allowed = clampf(float(heal_gate.call(needed)), 0.0, needed)`（`main.heal_gate` → `main.gd:337` → `recovery.request` → `scripts/systems/recovery_budget.gd:69`）；`allowed <= 0.0` 直接返回 0。
  - `hp = minf(max_hp, hp + allowed)`，返回 `hp - before`。O(1) + 一次 `Callable` 调用。
  - 没有挂 gate 时（旧三幕/猎场/无尽、纯单测）行为与过去一致：直接回血。
- **状态与副作用**：`hp`；经 gate 间接消耗恢复预算（这是 v0.5.0「每幕补满、站着打」的修复点）。
- **调用例子 / 最短调用链**：`rest_system → player.heal → main.heal_gate → recovery.request → 返回实际回复量`
- **相关测试 / 调试办法**：`tests/difficulty.gd:470-484`（预算上限、连调两次后耗尽为 0）。`tests/repro_rest.gd` 是这条预算的复现脚本。

## 2.5 `take_damage(amount: float) -> bool`

- **签名**：`func take_damage(amount: float) -> bool`
- **功能与适用状态**：覆盖父类，在通用扣血前插入无敌帧、护盾层、护甲减免，扣血成功后加受伤减速。仅 playing。
- **调用方 / 触发入口**：`scripts/systems/combat_system.gd:72` `if world.player.take_damage(amount):`（`hurt_player` 内；`hurt_player` 之前会先按祭坛风险 `amount *= world.altar.damage_taken_multiplier()`）。直接调用者还有 `scripts/systems/debug_director.gd:477`、`tests/smoke.gd:168`、`tests/story.gd:195`、`tests/runtime_freeze.gd:179`、`tests/difficulty.gd:425`（那是 guardian）、`tests/achievements.gd:277`。
- **执行原理 / 关键分支**：
  - `if invulnerable > 0: return false` —— 无敌帧内完全免伤（也是 `contact` 没有冷却却不至于秒杀玩家的原因）。
  - `if shield_charges > 0:` → `shield_charges -= 1`、`invulnerable = 0.5`、`return false` —— **破盾不掉血**。
  - `var accepted := super.take_damage(maxf(1, amount - armor))` —— 护甲减免但保底 1 点伤害。
  - 成功时 `invulnerable = 0.9`、`slow_time = slow_duration`（受伤短时减速，幅度与时长保证还能走出下一次预警，见 `tests/v040.gd`）。
  - O(1)。
- **状态与副作用**：`shield_charges` / `invulnerable` / `slow_time`，以及父类的 `hp` / `hit_flash` / `dead` / `died` 信号。
- **调用例子 / 最短调用链**：`combat.hurt_player（祭坛放大）→ player.take_damage → 无敌/护盾判定 → super.take_damage`
- **相关测试 / 调试办法**：`tests/smoke.gd:168`、`tests/runtime_freeze.gd:179`；`tests/v040.gd` 覆盖受伤减速。

## 2.6 `xp_needed() -> int`

- **签名**：`func xp_needed() -> int`
- **功能与适用状态**：当前等级升到下一级所需经验。纯读函数，任何 state 都能调；UI 在 `paused` / `upgrade` / HUD 每帧读。
- **调用方 / 触发入口**：
  - `scripts/main.gd:1449` / `:1475` / `:1659` —— `if player.xp >= player.xp_needed(): level_up()`（`:1449` 在 `on_enemy_died`，`:1659` 在 `simulate` 的击杀结算）。
  - `scripts/main.gd:2138` `player.xp -= player.xp_needed()`（升级时扣费）。
  - `scripts/ui/hud_layer.gd:169`（`"Lv.%d · 经验 %d/%d · 击败 %d"`）、`:170`（进度条宽度）。
  - `scripts/ui/character_sheet.gd:102`。
  - 测试：`tests/runtime.gd:134`、`tests/smoke.gd:81`、`tests/runtime_freeze.gd:136` 都写 `game.player.xp = game.player.xp_needed()` 来主动触发升级。
- **执行原理 / 关键分支**：`xp_curve` 为空时返回旧公式 `5 + level * 3`；长夜纪事开局由 `main.create_player()` 注入 `data/progression.json` 中的 `chronicle_xp`，返回 `base + linear * level + ceil(quadratic * max(0, level-knee)^2)`。字段有非负边界，O(1)，无副作用；`knee=20` 前两式一致。
- **状态与副作用**：无。
- **调用例子 / 最短调用链**：`main.simulate → 击杀 → xp 增加 → xp >= xp_needed() → level_up() → state = "upgrade"`
- **相关测试 / 调试办法**：`tests/progression.gd` 检查数据曲线、真实开局注入、旧三幕隔离；`tests/runtime.gd:134`、`tests/smoke.gd:81`、`tests/runtime_freeze.gd:136` 检查升级入口。

## 2.7 `apply_upgrade(id: String) -> void`

- **签名**：`func apply_upgrade(id: String) -> void`
- **功能与适用状态**：把升级面板选中项的 id 落到玩家数值上。适用 state 为 `upgrade`（`main.gd:2147` 进 `upgrade`，选择回调里应用）。
- **调用方 / 触发入口**：
  - `scripts/main.gd:2157` `player.apply_upgrade(str(offer.id))`，位于 `choose_upgrade(index)`（`main.gd:2153`），由 `main.gd:2154` 的按钮 `choose_upgrade.bind(i)` 或数字键 1/2/3 触发。
  - 测试：`tests/expansion.gd:64,247,248`、`tests/ttk.gd:107,109,111,113,114`。
  - 提示：`main.gd:2159` 紧随其后还调 `apply_character_upgrade(offer.get("effects", {}))`，那是**另一条**通道（角色专属效果，不在这里）。
- **执行原理 / 关键分支**：一条 `match id`，每条分支都带上限钳制：
  - `"wave" / "return" / "split"`：`if not id in unlocked_patterns: append`（去重）后设 `shot_pattern`。
  - `"ricochet"` `bounces` 上限 2；`"crit"` `crit_chance` 上限 0.6；`"pierce"` 上限 4；`"barrier"` `armor` 上限 8；`"dash"` `dash_interval` 下限 1.0；`"damage"` `+6`（无上限）；`"rate"` `interval` 下限 0.15（乘 0.85）；`"speed"` 上限 340；`"shots"` 上限 5；`"magnet"` 上限 300；`"aura"` 上限 5；`"skill"` `skill_interval` 下限 4。
  - `"health"`：`max_hp += 20` **然后** `heal(35)` —— 上限提升是构筑、不受预算限制；回复的那 35 点算恢复、走预算。
  - **没有 `_` 兜底分支**：未知 id 静默无操作，不报错。
  - O(1)（一次字典/字符串匹配）。
- **状态与副作用**：上列成员；`unlocked_patterns` 单调增长（有去重）；`"health"` 分支会经 `heal` 消耗恢复预算。
- **调用例子 / 最短调用链**：玩家在升级面板按 `1` → `main.choose_upgrade(0)` → `player.apply_upgrade("rate")` → `interval *= 0.85`
- **相关测试 / 调试办法**：`tests/ttk.gd:107-114`（速率/伤害/弹丸/穿透/生命逐项）；`tests/expansion.gd:64,247,248`（弹道模式 `split` / `wave` / `return`）。

## 2.8 `apply_character(profile: Dictionary, texture: Texture2D = null) -> void`

- **签名**：`func apply_character(profile: Dictionary, texture: Texture2D = null) -> void`
- **功能与适用状态**：用角色 profile **覆盖**玩家全部初始数值与贴图。装配阶段一次调用，与 state 无关。
- **调用方 / 触发入口**：唯一调用点 `scripts/main.gd:324`，紧随 `player.setup(...)` 之后。
- **执行原理 / 关键分支**：逐字段赋值 `character_id` / `max_hp` / `hp`（直接补满）/ `speed` / `damage` / `interval` / `shots` / `aura` / `crit_chance` / `pierce` / `dash_burst` / `fallback_color`；`if texture:` 才换 `sprite.texture`；`sprite.modulate = fallback_color`；有贴图时按 `radius * 4.5 / maxf(宽, 高)` 重算 `sprite.scale`——注意这个系数 **4.5 比 `configure` 的 3.4 大**，是刻意的（玩家的贴图更大更好认）。O(1)。
- **状态与副作用**：上列全部成员 + `sprite.texture` / `sprite.modulate` / `sprite.scale`。会**覆盖** `set_order` 之外的、`setup` 刚设好的数值（例如 hp 110 → profile.hp）。
- **调用例子 / 最短调用链**：`main（选角色）→ player.setup → player.apply_character(profile, 贴图)`（顺序不能反，见 `main.gd:323-324`）
- **相关测试 / 调试办法**：无专门测试（测试都走 main 的建角色路径）。

---

# 三、`scripts/actors/ally.gd`（8）

`extends actor_base`。同行者：跟随玩家、自动射击最近的敌人、可被击倒。生死只写成「同行者是否活着」的一条事实（`downed` 信号），不影响玩家数值。

## 3.1 `setup(id: String, display_name: String, texture: Texture2D, hp_value: float, shot_damage: float) -> void`

- **签名**：`func setup(id: String, display_name: String, texture: Texture2D, hp_value: float, shot_damage: float) -> void`
- **功能与适用状态**：同伴装配。进入有同伴的章节时一次，与 state 无关。
- **调用方 / 触发入口**：唯一调用点 `scripts/main.gd:1047`：

  ```gdscript
  ally.setup(ally_id, story.ally_label(ally_id), textures.get("player_" + ally_id, textures.get("player")),
      float(ALLY_HP.get(director.difficulty, 100.0)), player.damage * 0.45 + 4.0)
  ```

  紧随其后 `main.gd:1049` `ally.downed.connect(on_ally_downed)`。
- **执行原理 / 关键分支**：设 `ally_id` / `title` / `kind = "ally_" + id`；`configure({"hp": hp_value, "speed": 210, "radius": 15}, texture, fallback_tint(id))`（速度固定 210，与 `player.speed` 无关；`kind` 决定动画资源 `res://assets/animations/ally_<id>.tres`）；`damage = shot_damage`；有贴图时 `sprite.modulate = fallback_tint(id)` 染色。O(1)。
- **状态与副作用**：`ally_id` / `title` / `kind` / `damage` / `hp` / `max_hp` / `radius` / `speed` + `configure` 的子节点 + `sprite.modulate`。
- **调用例子 / 最短调用链**：`main（进入带同伴的章节）→ ally.setup → configure`
- **相关测试 / 调试办法**：无专门测试；`tests/story.gd:280` 与 `tests/field.gd:439` 用 `game.ally.take_damage(999999)` 间接覆盖。

## 3.2 `static func fallback_tint(id: String) -> Color`

- **签名**：`static func fallback_tint(id: String) -> Color`
- **功能与适用状态**：同伴 id → 主题色查表，纯静态，任何 state、任何实例之外都能调。
- **调用方 / 触发入口**：`ally.gd:23`（`setup` 内，传给 `configure`）、`ally.gd:26`（`sprite.modulate`）、`ally.gd:74`（`fire` 的枪口粒子颜色）、`ally.gd:89`（`_draw` 的姓名颜色）。
- **执行原理 / 关键分支**：`{"mi": f0d6a8, "lan": efcf92, "yin": 89cbed, "suo": cc9de5}.get(id, Color("f0d6a8"))` —— 未知 id 回退到 mi 的米色。一次字典查找，O(1)，无副作用。
- **状态与副作用**：无。
- **调用例子 / 最短调用链**：`ally._draw → fallback_tint(ally_id) → 姓名文字颜色`
- **相关测试 / 调试办法**：无专门测试。

## 3.3 `set_order(new_order: String, point: Vector2) -> void`

- **签名**：`func set_order(new_order: String, point: Vector2) -> void`
- **功能与适用状态**：下达跟随 / 守护指令。在 playing 中由玩家按键触发；换幕清理时也会走到（但没有专门的 silent 参数，见下）。
- **调用方 / 触发入口**：
  - `scripts/main.gd:1224` `ally.set_order("guard", ally_guard_point)`，在 `toggle_ally_order()` 的 guard 分支里；守卫点优先级为主灯 → 最近的次灯 → 玩家当前位置。
  - `scripts/main.gd:1231` `ally.set_order("follow", Vector2.ZERO)`，同一函数的 else 分支。
  - 触发路径：玩家按 `G`（`main.gd:309` 的 `"ally_order":[KEY_G]`）→ `main.gd:1527` `if event.is_action_pressed("ally_order"): toggle_ally_order()` → `ally.set_order(...)`。
- **执行原理 / 关键分支**：
  - `order = "guard" if new_order == "guard" else "follow"` —— 白名单式，其它字符串一律当跟随。
  - `guard_point = point if order == "guard" else Vector2.ZERO` —— 切回跟随时顺手清掉落点。
  - 末尾 `queue_redraw()`（外圈画法因此立刻变）。O(1)。
  - **注释与签名不一致**：本函数上方的注释写「silent 为真时不弹提示（换幕/清理用）」，但函数**没有 `silent` 参数**，调用方也都只传两个参数——这条注释是陈旧残留，不是可用的 API。
- **状态与副作用**：`order` / `guard_point` / 触发一次重绘。
- **调用例子 / 最短调用链**：玩家按 `G` → `main._unhandled_key_input` → `main.toggle_ally_order` → `ally.set_order("guard", 主灯位置)` → 下一次 `ally.tick` 的 `goal_point` 改走守护点
- **相关测试 / 调试办法**：无直接测试；`tests/field.gd:389` 检查 `goal_point` 落在主灯旁（走的是 `main` 里已经设好 order 的 `game.ally`）。

## 3.4 `goal_point(world: Node) -> Vector2`

- **签名**：`func goal_point(world: Node) -> Vector2`
- **功能与适用状态**：算本帧该去的世界坐标。playing（每帧由 `tick` 调）。
- **调用方 / 触发入口**：`ally.gd:45`（自己的 `tick` 内）；测试 `tests/field.gd:389` `game.ally.goal_point(game)`。
- **执行原理 / 关键分支**：
  - `want = guard_point if order == "guard" else world.player.position + follow` —— `follow` 偏移常量是 `Vector2(-58, 34)`（玩家左后方）。
  - `return want.clamp(world.ARENA.position + Vector2.ONE * (radius + 6.0), world.ARENA.end - Vector2.ONE * (radius + 6.0))` —— 守护点必须落在竞技场内，避免任何情况下把同伴推向边界外卡住。
  - O(1)，读 `world.player.position` 与 `world.ARENA`。
- **状态与副作用**：无（不改任何成员），是纯计算。
- **调用例子 / 最短调用链**：`ally.tick → goal_point(world) → distance = position.distance_to(goal) → 决定要不要走`
- **相关测试 / 调试办法**：`tests/field.gd:389` `check(game.ally.goal_point(game).distance_to(game.beacon.position) < 80.0, "守护点落在主灯旁")`。

## 3.5 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：仅 playing。每模拟帧走位 + 到点开枪 + 动画。
- **调用方 / 触发入口**：`scripts/main.gd:1633` `ally.tick(dt, self)`，位于 `simulate` 内，外面有 `has_ally()` 之类的有效性守卫（同一段落在 `main.gd:1628-1633`）。
- **执行原理 / 关键分支**：
  - `elapsed += dt`；`shot_timer -= dt`。
  - `goal = goal_point(world)`；`distance = position.distance_to(goal)`。
  - `if distance > 6.0`：`speed_now = speed * (2.6 if distance > 220 else 1.0)`（离远了 2.6 倍追赶），`velocity = (goal - position).normalized() * speed_now`，`position += velocity * dt`，再 `clamp` 进 ARENA（内缩一个 radius）。**否则** `velocity = Vector2.ZERO`，位置不动。
  - `if shot_timer <= 0.0 and world.state == "playing"`：`shot_timer = interval` 后 `fire(world)` —— 这道 `world.state` 判断让暂停/剧情期间不会继续射击。
  - 末尾 `animate_tick(dt)`。O(1)（不含 `fire` 内的 O(n)）。
- **状态与副作用**：`elapsed` / `shot_timer` / `velocity` / `position`，加 `fire` 与 `animate_tick` 的全部副作用。
- **调用例子 / 最短调用链**：`main.simulate → ally.tick → fire → world.combat.add_projectile`
- **相关测试 / 调试办法**：无专门测试 `tick` 本身；`tests/field.gd:389` 覆盖它的核心 `goal_point`。

## 3.6 `fire(world: Node) -> void`

- **签名**：`func fire(world: Node) -> void`
- **功能与适用状态**：朝 `range`（340px）内**最近**的敌人发一颗己方弹丸。仅 playing（只被 `tick` 在 `state == "playing"` 时调用）。
- **调用方 / 触发入口**：唯一调用点 `ally.gd:56`（自己的 `tick` 内）。**没有**任何外部调用者。
- **执行原理 / 关键分支**：
  - 单趟扫描 `world.enemies`：跳过 `enemy.dead`、跳过 `distance > range`，用 `target == null or distance < position.distance_to(target.position)` 维护最近者 → **O(n)**，n = 当前敌人数量。（同一帧内会重复算 `position.distance_to(target.position)`，但仍是 O(n) 不是 O(n²)。）
  - `if target == null: return` —— 范围内没敌人就不开火，也不消耗 `shot_timer` 之外的任何东西（`shot_timer` 已在 `tick` 里重置过了）。
  - `direction = (target.position - position).normalized()`；`world.combat.add_projectile(position + direction * fire_offset, direction * 460, damage, true, 0, false, {"guidance": "none"})` —— 第 4 个参数 `true` 即 friendly。
  - `attack_pose = 0.15`（出手姿态）；`world.effects.burst(position + direction * fire_offset, fallback_tint(ally_id), 2)`。
- **状态与副作用**：`attack_pose`；向 `world.combat.projectiles` **追加**一条弹丸（容器增长；清理由 `combat_system.tick` 的倒序遍历负责，那是别的卷）；产生粒子。
- **调用例子 / 最短调用链**：`ally.tick（shot_timer <= 0 且 state == "playing"）→ ally.fire → 扫描 enemies 取最近 → combat.add_projectile`
- **相关测试 / 调试办法**：无专门测试。

## 3.7 `take_damage(amount: float) -> bool`

- **签名**：`func take_damage(amount: float) -> bool`
- **功能与适用状态**：覆盖父类，只在「这一次真的死了」时额外发 `downed`。playing 中由战斗系统调用。
- **调用方 / 触发入口**：
  - `scripts/systems/combat_system.gd:79` `if world.ally.take_damage(amount):`（`hurt_ally` 内，前面有 `if not world.has_ally(): return`）。`hurt_ally` 由 `combat_system.gd:99`（范围技）与 `:175`（敌方弹丸）触发。
  - `scripts/systems/debug_director.gd:193`（调试侧边栏一键击倒同伴）。
  - 测试：`tests/story.gd:280`、`tests/field.gd:439`。
- **执行原理 / 关键分支**：`var accepted := super.take_damage(amount)`；`if accepted and dead: downed.emit(self)`。因为父类在 `dead` 之后会返回 `false`，所以 `downed` 每局只发一次。O(1)。
- **状态与副作用**：父类的 `hp` / `hit_flash` / `dead` / `died`，加发出 `downed(ally)`。连接点 `main.gd:1049` `ally.downed.connect(on_ally_downed)` → 处理函数 `main.gd:1053 on_ally_downed(_node)`。
- **调用例子 / 最短调用链**：`combat.hurt_ally → ally.take_damage → downed.emit → main.on_ally_downed`
- **相关测试 / 调试办法**：`tests/story.gd:280`、`tests/field.gd:439`（都是直接秒杀同伴看剧情旗标走向）。

## 3.8 `_draw() -> void`

- **签名**：`func _draw() -> void`
- **功能与适用状态**：引擎渲染回调。先画父类的阴影/血条，再叠同伴专属的识别记号。
- **调用方 / 触发入口**：引擎 `CanvasItem._draw`（由 `animate_tick` 的 `queue_redraw()` 排程）；本函数首行 `super._draw()` 调 `actor_base._draw`。
- **执行原理 / 关键分支**：
  - 无条件画 `draw_arc(ZERO, radius + 6, 0, TAU, 28, 金色, 1.5, true)`（同伴身份环）。
  - `if order == "guard"`：再加 `radius + 11` 的亮环 + 一个方框 —— 与「跟随」在形状上就能区分（源码注释说明这是有意的可读性设计）。
  - `draw_string(preload("res://assets/fonts/NotoSansSC-VF.ttf"), Vector2(0, -radius - 20), title + ("（守）" if order == "guard" else ""), ...)` —— `preload` 是编译期常量，不在每帧做 IO。
  - O(1)，常量次绘制调用。
- **状态与副作用**：只绘制。
- **调用例子 / 最短调用链**：`ally.tick → animate_tick → queue_redraw → 引擎 _draw（含 super._draw）`
- **相关测试 / 调试办法**：无专门测试；视觉靠 `tests/v041_shots.gd` / `tests/v060_shots.gd` 截图。

---

# 四、`scripts/actors/enemies/enemy_base.gd`（12）

`extends actor_base`。全部敌人的基类：只管「伤害、弹丸、特效交给 `world.combat`」，子类只决定攻击模式。本卷里最核心的一节——预警语法（Telegraph Vocabulary）就定义在这里。

## 4.1 `clear_warning() -> void`

- **签名**：`func clear_warning() -> void`
- **功能与适用状态**：预警字段生命周期的**唯一**清理口。每次攻击解析或取消后必须调用。仅 playing（各敌人的 `tick` 内）。
- **调用方 / 触发入口**（`rg "\bclear_warning\b"` 的实际结果，全在 enemies/ 内）：
  - `enemies/charger.gd:23`（锁线结束、进入 charge 前）
  - `enemies/summoner.gd:25`（召唤结算后）
  - `enemies/brute.gd:11`（砸地结算后）
  - `enemies/boss.gd:54`（`enter_stage` 内）与 `boss.gd:105`（招式结算后）
  - `enemies/caster.gd:12`（开火后）
  - `enemies/sentinel.gd:15`（光束结算后）
  - `bomber.gd` **没有**调用它——它自爆后直接 `take_damage(max_hp + 1)` 死掉，实体被移除，所以不需要清（这是一个「不调也对」的特例）。
- **执行原理 / 关键分支**：四个赋值 —— `warning_line = false`、`warning_radius = 0.0`、`warning_position = Vector2.ZERO`、`warning_kind = KIND_AREA`。把 `kind` 复位成 `KIND_AREA` 是关键：配合「落点 `(0,0)` 不算预警」的谓词，形成双重保险。O(1)。
- **状态与副作用**：`warning_line` / `warning_radius` / `warning_position` / `warning_kind`；不发信号、不主动重绘（渲染层下一帧自然读到新值）。
- **调用例子 / 最短调用链**：`charger.tick（锁线结束，phase → "charge"）→ clear_warning() → arena_view 下一帧不再画那条线`
- **相关测试 / 调试办法**：`tests/warnings.gd` —— `:62-63`（冲锋期间无预警且字段归零）、`:79`（咒师开火后归零）、`:87`（哨戒结算后归零）、`:97`（重卫结算后清空）、`:108`（祭司召唤后清空）、`:128`（守卫解析后不留区域预警）。

## 4.2 `has_line_warning() -> bool`

- **签名**：`func has_line_warning() -> bool`
- **功能与适用状态**：判定当前是否有线状预警（冲锋 / 扇形 / 光束的锁线）。纯读谓词，任何 state 都能调；实际在 playing 的渲染帧被读。
- **调用方 / 触发入口**：`scripts/systems/arena_view.gd:403`（渲染分支，画 `enemy.aim * enemy.warning_radius` 的射线）；测试 `tests/warnings.gd:50,58,62,69,76,79,84,87,119,167`。
- **执行原理 / 关键分支**：`return warning_line and warning_radius > 0.0` —— 两个条件缺一不可（只有 `warning_line` 而半径为 0 不算）。O(1)。
- **状态与副作用**：无（纯读）。
- **调用例子 / 最短调用链**：`arena_view._draw → enemy.has_line_warning() → draw_line(position, position + aim * warning_radius)`
- **相关测试 / 调试办法**：`tests/warnings.gd:167` 专门断言「没有锁线的残留半径不算线状预警」。

## 4.3 `has_area_warning() -> bool`

- **签名**：`func has_area_warning() -> bool`
- **功能与适用状态**：判定当前是否有**真实落点**型预警（圆内会被结算）。仅在 playing 的渲染/提示帧被读。
- **调用方 / 触发入口**：`scripts/systems/arena_view.gd:409`（画实心圆 + 描边）；`scripts/systems/threat_hint.gd:49` `var source: Vector2 = enemy.warning_position if enemy.has_area_warning() else enemy.position`（决定「危险来自哪里」的方位提示指向）；测试 `tests/warnings.gd:50,62,79,87,94,97,103,106,108,112,119,128,155,166,196`。
- **执行原理 / 关键分支**：`return ((not warning_line) and warning_kind == KIND_AREA and warning_radius > 0.0 and warning_position != Vector2.ZERO)` —— 四个条件。最后那条「落点不是 `(0,0)`」正是左上角幽灵红圈事故的兜底。O(1)。
- **状态与副作用**：无。
- **调用例子 / 最短调用链**：`arena_view._draw → enemy.has_area_warning() → draw_circle(warning_position, warning_radius)`
- **相关测试 / 调试办法**：`tests/warnings.gd:196` 断言「任何区域预警的落点都在竞技场内」；`:166` 断言 `(0,0)` 的残留半径不算预警。

## 4.4 `has_ring_warning() -> bool`

- **签名**：`func has_ring_warning() -> bool`
- **功能与适用状态**：判定当前是否是环射预警（自自身向四周发散，**不承诺**受击区域）。仅 playing 渲染帧。
- **调用方 / 触发入口**：`scripts/systems/arena_view.gd:413`（画扩张环 + 12 条放射刻度，刻意**不画实心圆**）；测试 `tests/warnings.gd:154`。
- **执行原理 / 关键分支**：`return (not warning_line) and warning_kind == KIND_RING and warning_radius > 0.0`。O(1)。
- **状态与副作用**：无。
- **调用例子 / 最短调用链**：`boss 进入第 3 阶段起手 → warning_kind = KIND_RING → arena_view._draw → enemy.has_ring_warning() → 画环+刻度`
- **相关测试 / 调试办法**：`tests/warnings.gd:154`（「第 3 阶段起手给出环射预警」）。

## 4.5 `has_summon_warning() -> bool`

- **签名**：`func has_summon_warning() -> bool`
- **功能与适用状态**：判定当前是否是召唤预警（自身施法、产物出现在**别处**，不承诺任何受击区域）。仅 playing 渲染帧。
- **调用方 / 触发入口**：`scripts/systems/arena_view.gd:422`（画施法者自身的三圈上升刻度）；测试 `tests/warnings.gd:105,108`。
- **执行原理 / 关键分支**：`return (not warning_line) and warning_kind == KIND_SUMMON and warning_radius > 0.0`。O(1)。
- **状态与副作用**：无。
- **调用例子 / 最短调用链**：`summoner.tick 起手 → warning_kind = KIND_SUMMON → arena_view._draw → enemy.has_summon_warning() → 画上升刻度`
- **相关测试 / 调试办法**：`tests/warnings.gd:105`（「祭司的召唤是召唤预警」）、`:106`（「召唤不得伪装成落点圈」）。

## 4.6 `setup(enemy_kind: String, stats: Dictionary, texture: Texture2D, scale_factor: float, is_elite: bool = false) -> void`

- **签名**：`func setup(enemy_kind: String, stats: Dictionary, texture: Texture2D, scale_factor: float, is_elite: bool = false) -> void`
- **功能与适用状态**：出怪时的一次性初始化（装配阶段，与 state 无关）。
- **调用方 / 触发入口**：唯一调用点 `scripts/main.gd:1759`，在 `spawn_enemy(kind, elite, forced_position, hp_scale, source)` 内：

  ```gdscript
  enemy.setup(kind, stats, texture,
      float(director.current().scale) * director.hp_scale() * director.mission_hp_scale() * hp_scale, elite)
  ```

  `spawn_enemy` 的上游包括 `main` 的导演循环、`boss`/`summoner` 的召唤、祭坛、誓言钟、剧情与调试侧边栏。
- **执行原理 / 关键分支**：
  - `kind = enemy_kind`。
  - `var values := stats.duplicate()` 后覆盖 —— **不改原字典**（`data.enemies` 是全局只读数据）：`values.hp = float(stats.hp) * scale_factor * (2.5 if is_elite else 1.0)`；`values.radius = float(stats.radius) * (1.2 if is_elite else 1.0)`。
  - `configure(values, texture, 按 kind 查表颜色)`：`crawler → b46278`、`runner → e7a266`、`brute → 8774bd`、`caster → 86cfce`、`boss → d04f63`，其它回退 `stats.color` 或 `ad91bf`。
  - `contact_damage = float(stats.damage) * (1.25 if is_elite else 1.0)`。
  - `xp_value = int(stats.xp) * (3 if is_elite else 1)`。
  - 分支：`if kind != "crawler" and kind != "runner" and kind != "brute" and kind != "boss": sprite.modulate = fallback_color` —— 前四者的贴图保留原色，其余（caster/archer/bomber/summoner/sentinel）染成主题色。
  - O(1)。
- **状态与副作用**：`kind` / `hp` / `max_hp` / `radius` / `speed`（经 `configure`）/ `contact_damage` / `xp_value` / `elite`，加 `sprite.modulate` 与 `configure` 的子节点创建。
- **调用例子 / 最短调用链**：`main.spawn_enemy（导演 → 出怪）→ enemy.setup → configure`
- **相关测试 / 调试办法**：`tests/warnings.gd:47` 循环 spawn 8 种 kind 并断言出生时无预警；`tests/metrics.gd` 覆盖出怪计数；F12 调试侧边栏可一键出怪 / 出精英。

## 4.7 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：默认敌人行为（不停追玩家）。仅 playing；**被 8 个子类中的 7 个覆盖**（`chaser.gd` 用 `super.tick`）。
- **调用方 / 触发入口**：`scripts/main.gd:1614`，位于 `simulate` 内的敌人循环（`for enemy in enemies.duplicate():`，`main.gd:1605` 起）。`enemies/chaser.gd:3` 也调 `super.tick(dt, world)`。另有多处测试直接调（`tests/warnings.gd:57,60,64,68,75,77,83,85,93,96,101,150`、`tests/smoke.gd`、`tests/v040.gd`）。
- **执行原理 / 关键分支**：
  - `attack_timer -= dt`。
  - `move_to(world.enemy_focus(self), speed, dt)` —— **移动焦点由主控制器决定**：`main.gd:1696 enemy_focus()` 在「长夜纪事的守灯任务」里会把 `MELEE_KINDS`（`["crawler", "runner", "brute", "bomber", "boss"]`）的敌人指向灯芯，其余指向玩家。
  - `animate_tick(dt)`。
  - 无循环，O(1)。子类覆盖它来插入攻击状态机；本函数本身**不做任何攻击**，也不调 `contact`（接触伤害由子类在各处补调）。
- **状态与副作用**：`attack_timer` / `velocity` / `position`（经 `move_to`）+ `animate_tick` 的全部。
- **调用例子 / 最短调用链**：`main.simulate → enemy.tick → world.enemy_focus(self) → move_to（守灯时扑向灯芯）`
- **相关测试 / 调试办法**：`tests/warnings.gd`（各 kind 直接 `tick`）、`tests/smoke.gd`、`tests/v040.gd`。

## 4.8 `move_to(target: Vector2, move_speed: float, dt: float) -> void`

- **签名**：`func move_to(target: Vector2, move_speed: float, dt: float) -> void`
- **功能与适用状态**：通用直线移动。仅 playing。
- **调用方 / 触发入口**：
  - 内部：`enemy_base.gd:91`（自己的 `tick`）。
  - 子类：`charger.gd:7`、`boss.gd:109`、`summoner.gd:29,30`、`bomber.gd:13`、`sentinel.gd:18`、`brute.gd:14`、`caster.gd:17,19`。
  - 测试：`tests/expansion.gd:88` `mid.move_to(start + Vector2(100, 0), 60, 1)`；`tests/field.gd:298` `target.move_to(target.position + Vector2(50, 0), 60, 0.5)`。
- **执行原理 / 关键分支**：
  - `if channel > 0.0:` → `velocity = Vector2.ZERO` 并 **`return`** —— 唱钟 / 被震退期间不能移动（由誓言钟 `oath_bell.gd:119` 负责倒计时；`channel` 是场地机制「誓言钟」用的通用字段）。
  - `velocity = (target - position).normalized() * move_speed * aura_speed * (0.5 if slow_time > 0 else 1.0)` —— 精英协同加速（`aura_speed`，由 SpawnDirector 每帧写）与减速各乘一次。
  - `position += velocity * dt`。**没有归一化长度保护**，但 `target == position` 时 `normalized()` 返回 `Vector2.ZERO`，结果为 0 向量、不会 NaN。
  - O(1)。
- **状态与副作用**：`velocity` / `position`。不发信号、不夹边界（边界由调用方自己 `clamp`）。
- **调用例子 / 最短调用链**：`oath_bell 写 channel > 0 → enemy.tick → move_to 直接 return（敌人被定住）`
- **相关测试 / 调试办法**：`tests/field.gd:191-192,298`（把 `channel` 拉满以验证 `move_to` 不产生位移）；`tests/expansion.gd:88`。

## 4.9 `hit_damage() -> float`

- **签名**：`func hit_damage() -> float`
- **功能与适用状态**：返回这一次近身接触的实际伤害。仅 playing（`contact` 内）。
- **调用方 / 触发入口**：**唯一**调用点 `enemy_base.gd:109`（`contact` 内）。`rg "\bhit_damage\b" scripts/ tests/` 只回这两行，所以没有其它调用者。
- **执行原理 / 关键分支**：`return contact_damage * aura_damage`。O(1)。
  - `aura_damage` 由 `scripts/systems/spawn_director.gd:53` 写入（`maxf(enemy.aura_damage, float(aura.get("damage", 1.08)))`），无精英时被 `spawn_director.gd:43` 复位为 1.0。本函数是 v0.6.0 新增的**唯一读取点**——此前 `data/spawns.json` 声明的 +8% 增伤是死数据。
  - **远程弹丸不走这里**：它们用的是 spawn 时算好的 `contact_damage`（见文件注释），所以光环对近战更明显，这被当作「贴着精英的怪更危险」的空间信息来设计。
- **状态与副作用**：无（纯读）。
- **调用例子 / 最短调用链**：`chaser.tick → contact → hit_damage() → combat.hurt_player`
- **相关测试 / 调试办法**：无专门断言光环增伤的测试。`tests/metrics.gd` 覆盖出怪与起手，不含这一项。

## 4.10 `contact(world: Node) -> void`

- **签名**：`func contact(world: Node) -> void`
- **功能与适用状态**：近身接触伤害结算。仅 playing，每帧在子类 `tick` 末尾调用。
- **调用方 / 触发入口**（`rg "\bcontact\("`，全在 enemies/ 内）：
  - `charger.gd:32`、`sentinel.gd:26`、`boss.gd:132`、`chaser.gd:4`、`brute.gd:21`、`caster.gd:28`、`summoner.gd:43`。
  - **`bomber.gd` 不调** —— 它靠自爆的 `explode` 造成伤害，不走接触。
  - `enemy_base.tick` 自己也不调（默认敌人由子类负责）。
  - 注意 `combat_system.gd:133` 的 `for contact in contacts:` 是**同名局部变量**，与本函数无关。
- **执行原理 / 关键分支**：`if position.distance_to(world.player.position) < radius + world.player.radius:` → `world.combat.hurt_player(world, hit_damage())`。圆-圆重叠判定，O(1)。**没有冷却**——防连击完全靠玩家自己的 `invulnerable`（0.9 秒，见 `player.take_damage`）。
- **状态与副作用**：经 `hurt_player` 改 `player.hp` / `invulnerable` / `slow_time`，并播 sfx、生成伤害浮字与粒子；可能触发 `player.died` 进而切换 state。
- **调用例子 / 最短调用链**：`main.simulate → chaser.tick → super.tick（move_to）→ contact → hurt_player → player.take_damage`
- **相关测试 / 调试办法**：无专门断言接触伤害数值的测试；间接由 `tests/smoke.gd`、`tests/v040.gd` 的伤害流程覆盖。

## 4.11 `begin_windup(world: Node, seconds: float) -> float`

- **签名**：`func begin_windup(world: Node, seconds: float) -> float`（返回**实际**生效的预警秒数）
- **功能与适用状态**：进入蓄力预警的**唯一**入口。仅 playing。
- **调用方 / 触发入口**（7 个子类各一处）：`charger.gd:11`（0.7）、`boss.gd:114`（`(0.85 + 0.06*stage)` 或 `(1.15 + 0.08*stage)`）、`brute.gd:18`（0.9）、`caster.gd:23`（0.8）、`summoner.gd:34`（1.3）、`bomber.gd:16`（1.1）、`sentinel.gd:21`（1.25）。`archer`/`chaser` 不直接调（archer 继承 caster 的 tick，chaser 没有攻击）。
- **执行原理 / 关键分支**：
  - `var value := seconds`；`if world != null and world.has_method("windup_seconds"): value = world.windup_seconds(seconds)` —— 公平护栏在这一层统一生效：`main.gd:1736 windup_seconds` → `curve.windup_seconds(base, director.difficulty)`（`scripts/systems/difficulty_curve.gd`）按难度缩放后**夹到 `data/difficulty.json → fairness.reaction_floor`（0.62 秒）之上**，所以「后期更难」永远不能通过「看不清预警」实现。
  - `windup = value`。
  - `if world != null and world.metrics != null: world.metrics.note_attack_started()` —— `scripts/systems/run_metrics.gd:180`，`attack_started += 1`。源码注释点明：这里是**全部蓄力型攻击的唯一咽喉**，也是「起手次数」唯一可信的计数点；如果计在 `can_begin_attack()` 会被无冷却守卫的 `bomber` 按帧放大。
  - `return value`。O(1)（含一次 `has_method` 查找）。
  - 取不到 `world` 时退回原始值、跳过计数 —— 缺环境也能跑，这是刻意的。
- **状态与副作用**：`windup`；`RunMetrics.attack_started` 计数（只增）。不发信号。
- **调用例子 / 最短调用链**：`enemy.tick（attack_timer <= 0 且 can_begin_attack 通过）→ begin_windup → world.windup_seconds（夹到 0.62s 以上）→ metrics.note_attack_started`
- **相关测试 / 调试办法**：`tests/metrics.gd:80`（「起手在 `begin_windup()` 计；被挡在 `can_begin_attack()` 计（去重后）」）、`:192`（「问许可不计入起手」）；`tests/difficulty.gd:98-109` 覆盖反应下限（`is_equal_approx(curve.windup_seconds(0.05, "nightmare"), floor_seconds)`）。

## 4.12 `_draw() -> void`

- **签名**：`func _draw() -> void`
- **功能与适用状态**：引擎渲染回调。先 `super._draw()`，再按精英/光环状态叠一圈识别环。
- **调用方 / 触发入口**：引擎 `CanvasItem._draw`（由 `animate_tick` 的 `queue_redraw()` 排程）。**没有子类覆盖它**（只有 `ally.gd` 与 `enemy_base.gd` 覆盖了 `_draw`）。
- **执行原理 / 关键分支**：
  - `if elite:` → `draw_arc(ZERO, radius + 5, 0, TAU, 32, Color("ffcc77"), 2, true)` —— 完整实心环、暖金，读作「这一只是特殊的，先处理它」。
  - `elif aura_source:` → 半径 `+9` 的 **4 段虚线弧**（`for i in range(segments)`，每段只画 `step * 0.55` 的弧长），颜色 `Color(0.79, 0.54, 0.29, 0.8)` 陈旧琥珀，读作「这只是被加强的」。
  - 源码注释记的可读性缺陷：两环原先都画在 `+4/+5`、色相只差约 1°（`ffcc77` vs `ffcc73`），玩家分不清「精英」与「被精英加持」——而这两者的应对（先杀精英 vs 先散开）完全不同。现在按**形状（实心环 vs 虚线弧）+ 色相（暖金 V100 vs 陈旧琥珀 V79）**双重区分。
  - 分支二选一，`segments = 4` 是局部常量 → O(4) 常量。
- **状态与副作用**：只绘制。
- **调用例子 / 最短调用链**：`enemy.tick → animate_tick → queue_redraw → 引擎 _draw → super._draw（阴影/血条）→ 精英环`
- **相关测试 / 调试办法**：无专门测试；视觉靠 `tests/v060_shots.gd` 与 `tests/v041_shots.gd` 截图套件。

---

# 五、`scripts/actors/enemies/archer.gd`（1）

`extends "res://scripts/actors/enemies/caster.gd"`（= `ENEMY_SCRIPTS["archer"]`）。**只**覆盖弹型，站位与锁线蓄力全部复用 `caster.tick`。

## 5.1 `fire_volley(world: Node) -> void`

- **签名**：`func fire_volley(world: Node) -> void`
- **功能与适用状态**：一次朝 `aim` 方向散出 **5 发**、每发偏转 `(i - 2) * 0.22` 弧度（即 −0.44 … +0.44）、速度 185、伤害 `contact_damage` 的扇形弹幕。扇形给玩家留出走位窗口是本脚本存在的理由。仅 playing。
- **调用方 / 触发入口**：**不在本文件内**。父类 `caster.gd:10` 在 `windup` 到点时调 `fire_volley(world)`，GDScript 虚分派到本函数（archer 实例）。所以调用链是「`main.simulate → archer.tick（继承自 caster）→ fire_volley（分派到 archer）`」。
- **执行原理 / 关键分支**：`for i in range(5): world.combat.enemy_shot(world, position, aim.rotated((i - 2) * 0.22), 185, contact_damage)`。定长 5 次循环 → O(5) 常量（每次 `enemy_shot` 内部还会计一次 `metrics.note_attack_started` / 弹丸记账，那是别的卷）。
  - `aim` 在 `caster.tick` 起手时锁死（`aim = (world.player.position - position).normalized()`），所以预警期间的锁线方向就是真实弹幕方向——**预警不说谎**。
- **状态与副作用**：向 `world.combat.projectiles` **追加 5 条**（容器增长，清理由 `combat_system.tick` 的倒序遍历负责）。不改本实体的成员（`attack_pose` / `phase` 由 `caster.tick` 管）。
- **调用例子 / 最短调用链**：`main.simulate → archer.tick →（windup 到点）→ archer.fire_volley → combat.enemy_shot ×5`
- **相关测试 / 调试办法**：`tests/warnings.gd:47` 只断言 archer 出生时无预警，**扇形弹幕本身无专门测试**。渲染层 `scripts/systems/arena_view.gd:405-407` 为 `enemy.kind == "archer"` 额外画两条 ±0.44 的提示线，与实际的偏转角完全一致——这是渲染侧的特例分支，改本函数时必须同步改它。

---

# 六、`scripts/actors/enemies/bomber.gd`（1）

`extends enemy_base`（= `ENEMY_SCRIPTS["bomber"]`）。**只有 `tick` 一个函数**——它不需要任何辅助函数，因为攻击就是「炸掉自己」。

## 6.1 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：自爆兽行为：近身后锁位、1.1 秒红圈蓄力、原地爆炸并自杀（因此**可以提前击杀来取消爆炸**）。仅 playing。
- **调用方 / 触发入口**：`scripts/main.gd:1614`（`simulate` 的敌人循环）。
- **执行原理 / 关键分支**：
  - `phase == "windup"` 分支：`velocity = Vector2.ZERO`；`windup -= dt`；`attack_pose = 0.1`；`if windup <= 0:` → `world.combat.explode(world, warning_position, warning_radius, contact_damage, false)` 后 `take_damage(max_hp + 1)` 自杀并 **`return`**（注意：这个 `return` 跳过了末尾的 `animate_tick`，所以爆炸那一帧没有动画推进——实体随后就被移除）。
  - `else` 分支：`move_to(world.player.position, speed, dt)`；`if position.distance_to(world.player.position) < 110 and world.can_begin_attack(self):` → 置 `phase`、`begin_windup(world, 1.1)`、`warning_position = position`、`warning_radius = 105`、`play_sfx("warning", -9, 0.2)`。
  - **这里没有 `attack_timer` 守卫**（对比 brute/boss/caster 都有），所以只要玩家在 110px 内就**每帧**问一次 `can_begin_attack()`。这正是 `main.gd:1727` 的注释专门点名的场景，也是 `attack_gate_waited` 去重标志存在的直接原因：计在 `can_begin_attack()` 会把吞吐放大到物理上不可能的值。
  - `explode(friendly = false)` 的连锁：`combat_system.gd:83` 起会打灭落点范围内的次灯（`lamp_chain.extinguish_in(p, radius)`）、伤玩家与同伴。
  - O(1)。
- **状态与副作用**：`phase` / `windup` / `warning_position` / `warning_radius` / `attack_pose` / `velocity` / `position`；经 `begin_windup` 计 `metrics.attack_started`；自爆写 `dead = true` 并发 `died` 信号（→ `main.on_enemy_died`）；`combat.projectiles` 不变但 `combat` 的爆炸路径会伤玩家/同伴/次灯。
  - **`clear_warning()` 从不被调用** —— 这是有意的例外：实体在爆炸同帧自杀，不存在「残留预警」的窗口。
- **调用例子 / 最短调用链**：`main.simulate → bomber.tick → can_begin_attack → begin_windup(1.1) → windup 归零 → combat.explode → take_damage(max_hp+1) → died`
- **相关测试 / 调试办法**：`tests/warnings.gd:112` `check(bomber.has_area_warning(), "自爆兽锁定自爆圈")`（`:91-97` 附近的重卫段落用同一套谓词）。`tests/warnings.gd:47` 的 kind 循环包含 `"bomber"`。

---

# 七、`scripts/actors/enemies/boss.gd`（4）

`extends enemy_base`（= `ENEMY_SCRIPTS["boss"]`）。四段结构里 `tick` 是最大的一坨，另外三个函数都是为它服务的。

## 7.1 `stage_for_ratio(ratio: float) -> int`

- **签名**：`func stage_for_ratio(ratio: float) -> int`
- **功能与适用状态**：血量比例 → 阶段号的纯映射。只在 playing（`tick` 内）被调。
- **调用方 / 触发入口**：**唯一**调用点 `boss.gd:59` `var want_stage: int = stage_for_ratio(hp / maxf(1.0, max_hp))`。没有测试直接调它（`tests/v040.gd:319-328` 断言的是切换**结果** `boss.stage`）。
- **执行原理 / 关键分支**：`if ratio <= 0.33: return 3`；`if ratio <= 0.66: return 2`；`return 1`。阈值来自常量 `STAGE_THRESHOLD_3 := 0.33` / `STAGE_THRESHOLD_2 := 0.66`（`boss.gd:9-10`）。两级 if，O(1)，无副作用。
- **状态与副作用**：无（纯函数）。
- **调用例子 / 最短调用链**：`boss.tick → stage_for_ratio(hp / max_hp) → 与当前 stage 不同则 enter_stage`
- **相关测试 / 调试办法**：`tests/v040.gd:319,324,328`（满血第 1 阶段 → 阈值切第 2 → 低血第 3）、`tests/smoke.gd:120`、`tests/warnings.gd:150-151`。

## 7.2 `next_attack_kind() -> String`

- **签名**：`func next_attack_kind() -> String`
- **功能与适用状态**：返回本次 windup 结束后**实际**会执行的那一招生效的预警类型（`KIND_RING` / `KIND_AREA` / `KIND_SUMMON`）。只在 playing（起手写预警字段时）被调。
- **调用方 / 触发入口**：`boss.gd:116` `match next_attack_kind():`（在 `tick` 的起手分支里，写完 `begin_windup` 之后）；测试 `tests/warnings.gd:143` `var got: String = boss.next_attack_kind()`（在循环里枚举 stage × pattern 逐组校验）。
- **执行原理 / 关键分支**：
  - `stage == 3` → 恒返回 `KIND_RING`（16 发环射 / 3 向扫射都自自身发散）。
  - `stage == 2` → 按 `pattern % 3`：`0 → KIND_AREA`（`explode(warning_position, warning_radius)`）、`1 → KIND_RING`（12 发环射）、`_ → KIND_SUMMON`（生成 runner + crawler）。
  - 默认（stage 1）→ `KIND_AREA if pattern % 2 == 0 else KIND_RING`。
  - 存在的理由（源码注释里的事故）：此前预警固定按 `pattern % 2` 判定，而结算是按 `stage` 再分 `pattern % 2` 或 `% 3`，两套判据不一致 → 第 3 阶段的环射被画成落点圈、第 2 阶段的召唤拿到一个与召唤无关的圈 —— **预警在说谎，比没有预警更糟**。现在预警与结算共用这一个谓词，不可能再漂移。
  - O(1)（一次 `match` + 一次取模）。
- **状态与副作用**：无（纯函数，不写成员）。
- **调用例子 / 最短调用链**：`boss.tick 起手 → next_attack_kind() → match 分支设置 warning_kind / warning_position / warning_radius`
- **相关测试 / 调试办法**：`tests/warnings.gd:141-155` —— 逐组 stage/pattern 校验预警类型与招式一致，含 `:155`「第 3 阶段没有砸地技，不得给出落点圈」。

## 7.3 `enter_stage(world: Node, next_stage: int) -> void`

- **签名**：`func enter_stage(world: Node, next_stage: int) -> void`
- **功能与适用状态**：阶段切换的全部副作用：改阶段、放清场式环波、给文字与音效反馈、记成就、留出反应时间。仅 playing。
- **调用方 / 触发入口**：`boss.gd:61`（`if want_stage != stage: enter_stage(world, want_stage)`）；测试 `tests/warnings.gd:150` 通过 `boss3.tick(0.01, game)` 间接触发（注释里写明了「触发 enter_stage(3)，它会把 attack_timer 重置成 1.0」）。
- **执行原理 / 关键分支**：依次
  1. `stage = next_stage`、`stage_flash = 0.8`、`pattern = 0`（招式序列从头开始）。
  2. `world.effects.ring(position, 140 + stage * 40, Color("ff9b8d"))`。
  3. `world.effects.text(position - Vector2(0, radius + 26), "第 %d 阶段" % stage, Color("ffdf9f"), 20)`。
  4. `world.audio.play_sfx("boss", -4, 0.4, 0.7)`。
  5. `world.ui.toast("守卫进入第 %d 阶段：招式组合变化，注意新的预警" % stage)`。
  6. `world.achieve("boss_stage", {"stage": stage, "enemy_kind": kind})`（成就持久化）。
  7. `attack_timer = 1.0`（短暂停顿给玩家反应时间）。**刻意用 `attack_timer` 而不是 `channel`** —— 源码注释：`channel` 归誓言钟管理，谁都能写就会互相打架，「这里曾经把 Boss 永久冻住」。
  8. `phase = "approach"`、`clear_warning()`。
  - 无循环，O(1)。
- **状态与副作用**：`stage` / `stage_flash` / `pattern` / `attack_timer` / `phase` / `warning_*`；副作用外溢到 effects / audio / ui / 成就系统。
- **调用例子 / 最短调用链**：`boss.tick（血量跌破 66%）→ enter_stage → ui.toast + achieve("boss_stage") + attack_timer = 1.0`
- **相关测试 / 调试办法**：`tests/smoke.gd:120`（「boss switches to stage 2 without instant damage」——正是这条 `attack_timer = 1.0` 的护栏）、`tests/v040.gd:319-328`、`tests/warnings.gd:150-151`。

## 7.4 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：Boss 主状态机（`approach` ↔ `windup`），三套招式表。仅 playing。
- **调用方 / 触发入口**：`scripts/main.gd:1614`（`simulate` 的敌人循环）；测试 `tests/warnings.gd:150`、`tests/smoke.gd`、`tests/v040.gd`。
- **执行原理 / 关键分支**：
  - 每帧：`attack_timer -= dt`、`stage_flash` 衰减；`enraged = hp < max_hp * 0.5`；按 `stage_for_ratio` 判断升阶（不同则 `enter_stage`）。
  - `phase == "windup"`：`velocity = Vector2.ZERO`、`windup -= dt`、`attack_pose = 0.1`；`windup <= 0` 时按 `stage` 结算：
    - **stage 3**：`pattern % 2 == 0` → 16 发环射（速度 205、伤害 `contact_damage * 0.6`，相位随 `pattern * 0.2` 旋转）；否则 3 向扫射（朝玩家 `(i-1) * 0.34` 弧度、速度 235、伤害 `* 0.7`）。
    - **stage 2**：`pattern % 3 == 0` → `combat.explode(warning_position, warning_radius, contact_damage, false)`；`== 1` → 12 发环射（速度 185）；否则召唤 `["runner", "crawler"]` —— 每一步都先查软上限 `world.enemies.size() >= int(world.director.current().cap)`（超了记 `SPAWN_BLOCKED_SOFT_CAP` 并 `break`），再靠 `world.spawn_enemy(...) == null` 兜硬上限（那条记录由 `spawn_enemy` 内部写），成功则记 `SPAWN_SUCCESS`。
    - **默认（stage 1）**：`pattern % 2 == 0` → `explode`；否则 `12 if enraged else 8` 发环射（速度 `190 if enraged else 155`）。
    - 收尾：`pattern += 1`、`clear_warning()`、`phase = "approach"`、`attack_timer = 1.7 if enraged else 2.8`。
  - `else`（approach）：`move_to(world.player.position, speed * (1.0 + 0.12 * (stage - 1) + (0.2 if enraged else 0.0)), dt)`（阶段越高移动越快，狂暴再加 0.2）；`attack_timer <= 0 and world.can_begin_attack(self)` 时播 `play_sfx("warning", -10, 0.25, 0.85)`、`phase = "windup"`、`begin_windup(world, (0.85 + 0.06*stage) if enraged else (1.15 + 0.08*stage))`（**阶段越高预警越长**：更凶但更可读，绝不做无预警即死），再按 `next_attack_kind()` 写三种预警字段 —— `KIND_RING` → `warning_kind = KIND_RING`、`warning_position = position`、`warning_radius = 150`；`KIND_SUMMON` → `radius = 90`；否则 `KIND_AREA` → `warning_position = world.player.position if pattern % 2 == 0 else position`、`warning_radius = 125 if pattern % 2 == 0 else 85`。
  - 末尾 `contact(world)` + `animate_tick(dt)`。
  - **复杂度**：结算分支里最多 16 发弹丸（常量上界）、最多 2 次 `spawn_enemy`；无嵌套扫描、无排序。
- **状态与副作用**：`attack_timer` / `stage_flash` / `enraged` / `stage`（经 `enter_stage`）/ `velocity` / `windup` / `attack_pose` / `pattern` / `phase` / `warning_*` / `position`（经 `move_to`）；`combat.projectiles` 增长；`metrics` 的起手/出怪记账；成就进度。
- **调用例子 / 最短调用链**：`main.simulate → boss.tick → can_begin_attack → begin_windup → next_attack_kind →（windup 归零）→ combat.enemy_shot ×16 / explode / spawn_enemy → clear_warning`
- **相关测试 / 调试办法**：`tests/warnings.gd:119,128,141-155`、`tests/smoke.gd:120-127`（第 2 阶段狂暴时恰好 12 发弹丸）、`tests/v040.gd:319-328`。F12 调试侧边栏可一键出 Boss。

---

# 八、`scripts/actors/enemies/brute.gd`（1）

`extends enemy_base`（= `ENEMY_SCRIPTS["brute"]`）。结构上与 `boss` 的默认阶段同构：锁位 → 落点圈 → 砸地。

## 8.1 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：重卫：近身 125px 内锁位 0.9 秒后原地 `explode`（**真实落点**，圆内会被结算）。仅 playing。
- **调用方 / 触发入口**：`scripts/main.gd:1614`。
- **执行原理 / 关键分支**：
  - `attack_timer -= dt`（先减，所以有冷却守卫）。
  - `phase == "windup"`：`velocity = ZERO`、`windup -= dt`、`attack_pose = 0.1`；到点 `world.combat.explode(world, warning_position, warning_radius, contact_damage, false)` 后 `phase = "approach"`、`clear_warning()`、`attack_timer = 2.5`。
  - `else`：`move_to(world.player.position, speed, dt)`；`attack_timer <= 0 and world.can_begin_attack(self) and position.distance_to(world.player.position) < 125` 时播 warning 音效、`begin_windup(world, 0.9)`、`warning_position = position`、`warning_radius = 90`。
  - 末尾 `contact(world)` + `animate_tick(dt)`。O(1)。
  - `explode(friendly = false)` 的连锁：`combat_system.gd:83` 起会打灭落点范围内的次灯——守灯任务里必须管住重卫的落点。
- **状态与副作用**：`attack_timer` / `phase` / `windup` / `velocity` / `attack_pose` / `warning_position` / `warning_radius` / `position`（经 `move_to`）；经 `begin_windup` 计起手；爆炸经 `combat.hurt_player`/`hurt_ally` 与 `lamp_chain.extinguish_in` 外溢。
- **调用例子 / 最短调用链**：`main.simulate → brute.tick → begin_windup(0.9) → windup 归零 → combat.explode → lamp_chain.extinguish_in`
- **相关测试 / 调试办法**：`tests/warnings.gd:91-97`（`brute.has_area_warning()`、落点在竞技场内、结算后 `phase == "approach"` 且半径归零）。`:47` 的 kind 循环包含 `"brute"`。

---

# 九、`scripts/actors/enemies/caster.gd`（2）

`extends enemy_base`（= `ENEMY_SCRIPTS["caster"]`）。**也是 `archer.gd` 的父类**——远程站位与锁线蓄力逻辑只在这里写一份。

## 9.1 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：咒师：远程保持 160–270px 距离，锁线 0.8 秒后开火。仅 playing。
- **调用方 / 触发入口**：`scripts/main.gd:1614`；测试 `tests/warnings.gd:75,77`。**被 `archer.gd` 继承**（archer 不覆盖 `tick`，只覆盖 `fire_volley`）。
- **执行原理 / 关键分支**：
  - `attack_timer -= dt`；`distance = position.distance_to(world.player.position)`。
  - `phase == "windup"`：`velocity = ZERO`、`windup -= dt`、`attack_pose = 0.1`；到点 → `fire_volley(world)`（**虚分派**：caster 实例走自己的直射，archer 实例走扇形）、`phase = "approach"`、`clear_warning()`、`attack_timer = 2.7`。
  - `else`：`velocity = Vector2.ZERO` 后再 `if distance > 270: move_to(玩家, speed, dt)` / `elif distance < 160: move_to(玩家, -speed, dt)` —— **用负速度实现后退**（`move_to` 内部乘 `move_speed`，所以负数即反向），160–270 之间完全不动（站着输出）。
  - 起手条件：`attack_timer <= 0 and world.can_begin_attack(self) and distance < 450` → 播 warning 音效、`phase = "windup"`、`begin_windup(world, 0.8)`、**`aim = (world.player.position - position).normalized()` 在此刻锁死**（开火前不再跟随玩家，这就是「留出走位窗口」的实现）、`warning_line = true`、`warning_radius = 300`。
  - 末尾 `position.clamp(ARENA 内缩 radius)`、`contact(world)`、`animate_tick(dt)`。O(1)。
- **状态与副作用**：`attack_timer` / `phase` / `windup` / `velocity` / `attack_pose` / `aim` / `warning_line` / `warning_radius` / `position`；经 `begin_windup` 计起手；经 `contact` 伤玩家。
- **调用例子 / 最短调用链**：`main.simulate → caster.tick → can_begin_attack → begin_windup(0.8) + 锁 aim → windup 归零 → fire_volley → combat.enemy_shot`
- **相关测试 / 调试办法**：`tests/warnings.gd:73-79`（`caster.has_line_warning()` → 开火后 `warning_radius == 0.0`）。`:47` 的 kind 循环包含 `"caster"`。

## 9.2 `fire_volley(world: Node) -> void`

- **签名**：`func fire_volley(world: Node) -> void`
- **功能与适用状态**：朝锁死的 `aim` 直射 1 发，速度 210，伤害 `contact_damage`。仅 playing。
- **调用方 / 触发入口**：`caster.gd:10`（自己的 `tick` 内，windup 到点）。**被 `archer.gd:3` 覆盖**——同一调用点在不同实例上跑不同实现。
- **执行原理 / 关键分支**：`world.combat.enemy_shot(world, position, aim, 210, contact_damage)`。单次调用，O(1)。
- **状态与副作用**：`world.combat.projectiles` 追加 **1 条**。
- **调用例子 / 最短调用链**：`caster.tick（windup 到点）→ fire_volley → combat.enemy_shot`
- **相关测试 / 调试办法**：`tests/warnings.gd:78` `check(caster.phase == "approach" and game.combat.projectiles.size() == 1, "咒师开火")`。

---

# 十、`scripts/actors/enemies/charger.gd`（1）

`extends enemy_base`（= `ENEMY_SCRIPTS["runner"]`，即「冲锋兵」）。唯一一个用 `match phase` 三段式写状态机的敌人（其余用 `if/else`）。

## 10.1 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：冲锋兵：360px 内锁线 0.7 秒 → 沿锁线以 385px/s 突进 0.65 秒 → 冷却 2.8 秒。仅 playing。
- **调用方 / 触发入口**：`scripts/main.gd:1614`；测试 `tests/warnings.gd:57,60,64,68`。
- **执行原理 / 关键分支**（`match phase:` 三分支）：
  - `"approach"`：`move_to(world.player.position, speed, dt)`；`attack_timer <= 0 and world.can_begin_attack(self) and position.distance_to(world.player.position) < 360` → 播 warning 音效、`phase = "windup"`、`begin_windup(world, 0.7)`、**`aim` 在此刻锁死**、`warning_line = true`、`warning_radius = 250`。
  - `"windup"`：`velocity = ZERO`、`windup -= dt`、`attack_pose = 0.1`；到点 → `phase = "charge"`、`windup = 0.65`、**`clear_warning()`**。注释与测试都强调这一步必须在进入真实位移前把预警字段整体清空，否则残留的 250 半径会被渲染层当成圆形预警画在左上角（幽灵红圈）。
  - `"charge"`：`velocity = aim * 385`；`position += velocity * dt`；`windup -= dt`；归零 → `phase = "approach"`、`attack_timer = 2.8`。
  - 末尾：`position.clamp(ARENA 内缩 radius)`、`contact(world)`、`animate_tick(dt)`。O(1)。
  - **值得注意的一处不一致**：`charge` 分支直接手算 `position`，**没有走 `move_to`**，因此 `move_to` 的 `channel > 0` 守卫在这里不生效——冲刺中的冲锋兵不会被誓言钟定住；而 `"approach"` 分支走 `move_to`，会被定住。这是代码里可查的事实，不是猜测。
  - 同样地，`charge` 期间 `contact(world)` 仍在每帧结算，所以冲锋本体就是伤害来源（配合玩家的 0.9 秒无敌帧）。
- **状态与副作用**：`attack_timer` / `phase` / `windup` / `aim` / `warning_line` / `warning_radius` / `velocity` / `position` / `attack_pose`；经 `begin_windup` 计起手；经 `contact` 伤玩家。
- **调用例子 / 最短调用链**：`main.simulate → charger.tick（approach）→ begin_windup(0.7) + 锁 aim →（windup 到点）→ clear_warning + phase "charge" → position += aim * 385 * dt`
- **相关测试 / 调试办法**：`tests/warnings.gd:55-69` —— 出生无预警、锁线长度 250、进入 charge、冲锋期间无残留预警（`:63` 明确断言 `warning_radius == 0.0 and warning_position == Vector2.ZERO`，注释写着「左上角红圈的根因」）、冲锋结束后仍无残留、第二次蓄力仍正常。`:47` 的 kind 循环用 `"runner"` 代表本脚本。

---

# 十一、`scripts/actors/enemies/chaser.gd`（1）

`extends enemy_base`（= `ENEMY_SCRIPTS["crawler"]`）。**全项目最短的敌人脚本**：只有三行函数体。

## 11.1 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：最基础的追击单位：完全复用父类 AI（追 `enemy_focus`），只额外补一次接触伤害。仅 playing。
- **调用方 / 触发入口**：`scripts/main.gd:1614`。测试通过 `game.spawn_enemy("crawler", ...)` 间接驱动：`tests/smoke.gd:61,62,70,129,136,216,217`、`tests/warnings.gd:161`、`tests/runtime.gd:176`、`tests/runtime_freeze.gd:113`、`tests/v040.gd:70,84`、`tests/capture.gd` 多处、`tests/v060_shots.gd:133`。
- **执行原理 / 关键分支**：

  ```gdscript
  super.tick(dt, world)
  contact(world)
  ```

  - `super.tick` → `enemy_base.tick`：`attack_timer -= dt`、`move_to(world.enemy_focus(self), speed, dt)`、`animate_tick(dt)`。
  - **顺序要点**：`contact` 在 `animate_tick` **之后**，也就是接触判定发生在位置更新之后；父类已经调过 `animate_tick`，本类**不重复调**。
  - **没有攻击状态机**：不调 `begin_windup`，因此 crawler 永远不计入 `metrics.attack_started`，也不写任何预警字段（所以本类不需要 `clear_warning`）。
  - O(1)（不含 `move_to` 内部的向量运算）。
- **状态与副作用**：父类的 `attack_timer` / `velocity` / `position` / 动画字段，加 `contact` 对玩家的伤害（`player.hp` / `invulnerable` / `slow_time`、sfx、浮字、粒子）。
- **调用例子 / 最短调用链**：`main.simulate → chaser.tick → super.tick（move_to enemy_focus）→ contact → hurt_player → player.take_damage`
- **相关测试 / 调试办法**：**没有**专门针对 `chaser.gd` 的断言（`tests/warnings.gd:47` 的 kind 循环里不含 `"crawler"`，因为 crawler 没有预警可查）。它作为最常用的出怪种类出现在大量测试与截图脚本里（见上列清单），是「AI 基线」。F12 调试侧边栏可一键出 crawler。

---

# 十二、`scripts/actors/enemies/sentinel.gd`（1）

`extends enemy_base`（= `ENEMY_SCRIPTS["sentinel"]`，即「哨戒 / 断光束」）。唯一使用 `combat.enemy_beam` 的敌人，也是唯一带 `beam_flash` 渲染字段的敌人。

## 12.1 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：哨戒：锁方向蓄力 1.25 秒后放一条长 500px 的断光束，冷却 3.6 秒。仅 playing。
- **调用方 / 触发入口**：`scripts/main.gd:1614`；测试 `tests/warnings.gd:83,85`。
- **执行原理 / 关键分支**：
  - 每帧 `attack_timer -= dt`、`beam_flash = maxf(0, beam_flash - dt)`（受击/开火闪光的衰减，`beam_flash` 声明在本文件第 3 行）。
  - `phase == "windup"`：`velocity = ZERO`、`windup -= dt`、`attack_pose = 0.1`；到点 → `world.combat.enemy_beam(world, position, position + aim * 500, 10, contact_damage)`（第 4 个参数 10 是光束宽度），随后 `beam_flash = 0.25`（渲染层据此画粗横线）、`phase = "approach"`、`clear_warning()`、`attack_timer = 3.6`。
  - `else`：`move_to(world.player.position, speed, dt)`；`attack_timer <= 0 and world.can_begin_attack(self)`（**无距离限制**，与 caster 的 450px 不同）→ `phase = "windup"`、`begin_windup(world, 1.25)`、**`aim` 在预警开始时锁死**（玩家可以横向闪避——这是初始 1.25 秒预警存在的原因）、`warning_line = true`、`warning_radius = 500`、`play_sfx("warning", -8, 0.3)`。
  - 末尾 `contact(world)` + `animate_tick(dt)`。O(1)。
  - **结算只发生一次**：`enemy_beam` 是线段/膨胀圆的交点判定（源码注释在文件头第 2 行），不是持续伤害区。
  - 渲染联动：`scripts/systems/arena_view.gd:429` `if enemy.kind == "sentinel" and enemy.beam_flash > 0:` → 画 18px 宽的 `fff3b8` 线。改 `beam_flash` 的时长/含义必须同步改那一处。
- **状态与副作用**：`attack_timer` / `beam_flash` / `phase` / `windup` / `aim` / `warning_line` / `warning_radius` / `attack_pose` / `velocity` / `position`；经 `begin_windup` 计起手；经 `contact` 伤玩家。
- **调用例子 / 最短调用链**：`main.simulate → sentinel.tick → can_begin_attack → begin_windup(1.25) + 锁 aim →（windup 归零）→ combat.enemy_beam → beam_flash = 0.25 → arena_view 画 18px 光束`
- **相关测试 / 调试办法**：`tests/warnings.gd:81-87`（锁线长度 500、结算后 `beam_flash > 0.0`、预警字段归零）。`:47` 的 kind 循环包含 `"sentinel"`。

---

# 十三、`scripts/actors/enemies/summoner.gd`（1）

`extends enemy_base`（= `ENEMY_SCRIPTS["summoner"]`，即「祭司」）。唯一一个会自己造怪的敌人，也是唯一一个起手用 `KIND_SUMMON` 的敌人（Boss 第 2 阶段也走同一分支）。

## 13.1 `tick(dt: float, world: Node) -> void`

- **签名**：`func tick(dt: float, world: Node) -> void`
- **功能与适用状态**：祭司：保持 200–290px 距离，蓄力 1.3 秒后尝试召唤**最多 3 只** crawler，冷却 6 秒。仅 playing。
- **调用方 / 触发入口**：`scripts/main.gd:1614`；测试 `tests/warnings.gd:101`。
- **执行原理 / 关键分支**：
  - `phase == "windup"`：`velocity = ZERO`、`windup -= dt`、`attack_pose = 0.1`；到点进入召唤循环 `for i in range(3):` —— **三道闸，每道都带具体原因的记账**：
    1. `if world.enemies.size() >= int(world.director.current().cap):` → `world.metrics.note_spawn("summoner", Metrics.SPAWN_BLOCKED_SOFT_CAP)` 后 `break`（软上限）。
    2. `if not world.spawner.can_afford(world, "crawler"):` → `note_spawn(..., SPAWN_BLOCKED_BUDGET)` 后 `break`（预算）。
    3. `if world.spawn_enemy("crawler", false, Vector2.INF, 1.0, "summoner") == null: break`（硬上限，那条记录由 `spawn_enemy` 内部写）；成功则 `note_spawn("summoner", Metrics.SPAWN_SUCCESS, "crawler")`。
    - 循环结束后 `world.effects.ring(position, 55, Color("73d4af"))`、`phase = "approach"`、`clear_warning()`、`attack_timer = 6`。
  - `else`：`distance` 三分支站位 —— `> 290` 靠近、`< 200` 后退（`move_to(玩家, -speed, dt)`）、中间 `velocity = Vector2.ZERO`；`attack_timer <= 0 and world.can_begin_attack(self)` → `phase = "windup"`、`begin_windup(world, 1.3)`、**`warning_kind = KIND_SUMMON`**（`warning_position = position`、`warning_radius = 55`）、`play_sfx("warning", -10, 0.3)`。
    - 为什么是 `KIND_SUMMON` 而不是落点圈：产物走 `spawn_enemy` 的**安全出生距离**（竞技场边缘），不会出现在自己脚下。画落点圈会承诺一个并不存在的受击区，玩家站到圈外以为安全而小怪从别处来——源码注释写明了这一点。
  - 末尾 `position.clamp(ARENA 内缩 radius)`、`contact(world)`、`animate_tick(dt)`。
  - **复杂度**：循环上界 3（`break` 保证不超额），每次迭代含一次 `spawn_enemy`（其内部有 A*式避让/位置求解，属 `spawner` 的开销）。
- **状态与副作用**：`attack_timer` / `phase` / `windup` / `velocity` / `position` / `attack_pose` / `warning_kind` / `warning_position` / `warning_radius`；`world.enemies` 增长（≤3，且受软/硬上限与预算三重约束）；`metrics.note_spawn` 三种结果；`effects.ring`；经 `begin_windup` 计起手；经 `contact` 伤玩家。
- **调用例子 / 最短调用链**：`main.simulate → summoner.tick → begin_windup(1.3) + warning_kind = KIND_SUMMON →（windup 归零）→ spawn_enemy("crawler", false, Vector2.INF, 1.0, "summoner") ×≤3 → metrics.note_spawn`
- **相关测试 / 调试办法**：`tests/warnings.gd:99-108` —— `:105` `check(summoner.has_summon_warning(), "祭司的召唤是召唤预警")`、`:106` `check(not summoner.has_area_warning(), "召唤不得伪装成落点圈——圈内不会受伤")`（注释说明旧断言用的是 `has_area_warning()`）、`:108` 召唤后字段清空。`:47` 的 kind 循环包含 `"summoner"`。

---

# 十四、未覆盖名单

**空。** `rg -n "^\s*(static\s+)?func " scripts/actors` 返回 46 行，本卷逐条收录 46 条，与任务给定的 46 完全一致，无遗漏、无多余。

---

# 附录 A：写作过程中发现的不一致与值得注意之处

这些是**用 `rg` 核对出来的事实**，不是推断，列出来供后续维护参考。

1. **`ally.gd:31` 的注释与签名不符**。注释写「下达指令：silent 为真时不弹提示（换幕/清理用）」，但 `set_order(new_order: String, point: Vector2)` **没有 `silent` 参数**，两个真实调用点（`main.gd:1224`、`main.gd:1231`）都只传两个参数。这是陈旧注释残留。

2. **`charger.gd` 的 `charge` 分支绕过了 `move_to` 的 `channel` 守卫**。`"approach"` 分支走 `move_to`（`channel > 0` 时被定住），但 `"charge"` 分支直接 `position += velocity * dt` —— 冲刺中的冲锋兵不会被誓言钟的唱钟窗口定住。这是代码里可查的不对称，未在其他注释里被说明。

3. **`bomber.gd` 从不调用 `clear_warning()`**。它是唯一一个不完场清理预警字段的敌人。原因是它自爆同帧自杀，实体随即被移除，不存在残留窗口——属「不调也对」的有意例外，但值得在改动时留意。

4. **`archer` 的扇形角度在渲染层被硬编码复制**。`archer.gd:5` 的偏转是 `(i - 2) * 0.22`（范围 ±0.44），`arena_view.gd:405-407` 为 `kind == "archer"` 单独画了两条 ±0.44 的提示线。改任一侧都必须同步改另一侧，两处没有共享常量。

5. **`player.tick` 里有三个计时器没有下限钳制**（`orbit_timer` / `shot_timer` / `aura_timer` 直接 `-= dt`），与同函数内用 `maxf(0, ...)` 的另外五个不同。当前不构成 bug（它们不与 0 比较、只做递减触发），但风格不一致。

6. **`boss.next_attack_kind()` 与 `boss.tick` 的结算分支是两处独立的 `match`**。函数注释已说明这是刻意共用同一个谓词的修复；但两处的分支**表**仍分别维护（`stage 3` / `stage 2` / 默认），未来加招式时有再次漂移的风险。

7. **本卷未曾在 `tests/` 里找到 `archer` 扇形弹幕、`chaser`/crawler 的专门断言**。`archer` 仅在 `tests/warnings.gd:47` 的「出生无预警」循环里被覆盖；`chaser` 没有任何专门测试，只作为出怪基类被大量间接使用。

8. **`player.apply_upgrade` 没有 `_` 兜底分支**，未知 id 静默无操作。这是当前的设计（升级项由数据驱动），但拼错 id 不会报错也不会记日志。

---

# 附录 B：本卷用到的核对命令

```bash
# 函数条数（本卷覆盖依据）
rg -n "^\s*(static\s+)?func " scripts/actors          # → 46 行

# actors/ 目录的未提交变动
/opt/homebrew/bin/git status --porcelain -- scripts/actors   # → 无输出

# 调用方抽查（本卷每条「被 X 调用」都与这些结果一致）
rg -n "\bconfigure\b" scripts/ tests/                     # → 仅 3 个 setup + 定义处
rg -n "\bset_animation_frozen\b" scripts/ tests/          # → 仅 main.gd:1560 + 测试断言
rg -n "\bbegin_windup\b" scripts/ tests/                  # → 7 个子类各一处 + 定义处
rg -n "\bclear_warning\b" scripts/                        # → 7 处，无 bomber
rg -n "\bhit_damage\b" scripts/ tests/                    # → 仅 enemy_base.gd:104/109（无外部调用者）
rg -n "fire_volley" scripts/ tests/                       # → archer 定义 + caster 定义/调用
rg -n "stage_for_ratio|next_attack_kind|enter_stage" scripts/ tests/
rg -n "\.heal\(" scripts/ tests/                          # → 15 行（main 8 / rest_system 2 / run_inventory 2 / tests 3）
rg -n "\bheal\(" scripts/actors/player.gd                # → 再加 player.gd:146 的类内自调，共 16 个调用点
rg -n "goal_point\(|set_order\(" scripts/ tests/
rg -n "has_line_warning|has_area_warning|has_ring_warning|has_summon_warning" scripts/ tests/
rg -n "ally\.(setup|set_order|tick|downed)|player\.(setup|tick|dash|xp_needed|apply_upgrade|apply_character)" scripts/ tests/
```
