# 03 · GDScript 语法与本项目代码入口

这一章分两半：**前半是「读这个仓库需要的最小 GDScript 语法」**，
**后半是「`main.gd` 到底负责什么、不负责什么」**。
读完你应该能独立读懂 `scripts/systems/` 下任何一个小文件。

---

## 1. 它解决什么

GDScript 长得很像 Python，这让有 Python 经验的人**过度自信**——
它们有若干关键差异会让你把代码读反：

| 你以为（Python） | 实际（GDScript） |
| --- | --- |
| `a or b` 返回其中一个操作数 | **返回 `bool`**。`for x in value or []` 会抛 `Unable to iterate on object of type 'bool'` |
| `dict.key` 报错就用 `dict["key"]` | 两种都可；但**用不存在的键名当属性访问会直接报错**，必须 `dict.get(key, 默认值)` |
| 缩进随意 | 缩进是语法。**混用 Tab 和空格会报错**（本项目用 Tab） |
| `int / int` 得 float | GDScript 的 `/` 在两侧都是 int 时**是整数除法**，`5/2 == 2` |
| 类型是建议 | `-> void`、`: float` 这些标注**会真的检查**，写错类型是错误不是警告 |

`story_graph.gd:194` 有一条专门为第一条写的注释：

```gdscript
## 注意：不要写 `value or []`——GDScript 的 or 返回 bool（不是 Python 那样返回操作数），
## `for line in value or []` 会变成遍历 true 并抛 "Unable to iterate on object of type 'bool'"。
## 所有取值都必须显式做类型判断。
```

---

## 2. 读这个仓库需要的语法清单

下面每一条都配本仓库的真实代码。

### 2.1 `extends`：继承的两种写法

```gdscript
extends Node2D                                     # 继承引擎内置类
extends RefCounted                                 # 不占场景树的纯数据/系统类
extends "res://scripts/actors/actor_base.gd"       # 继承同项目的脚本（按路径）
```

**本项目里 `RefCounted` 是一个重要信号**：`CombatSystem`、`StageDirector`、
`SpawnDirector`、`StoryGraph`、`AchievementSystem`、`ItemSystem` 全都是 `RefCounted`。
它们**不是节点**，不进场景树，因此可以被单独 `new()` 出来测试：

```gdscript
var combat = Combat.new()      # 不需要 add_child，不需要场景树
```

这是整个项目可测试性的基础：`tests/difficulty.gd` 可以直接对着
`DifficultyCurve` 断言，不需要跑一场真实战斗。

### 2.2 成员变量与常量

```gdscript
const ARENA := Rect2(48, 126, 1184, 604)   # const + := 推导类型
const MODES := { "story": {...} }          # 常量可以是字典
var hp := 100.0                            # := 从右值推导为 float
var kind := "actor"                        # 推导为 String
var player: Node2D                         # 显式标注（还没赋值）
var gems: Array[Dictionary] = []           # 类型化数组
var curve: CurveData = CurveData.new()     # 显式标注 + 初始化
```

**两个坑：**

1. **从字典里取出来的值推导不出类型。** `var x := stats.hp` 会失败或推成
   `Variant`。项目里到处是显式转换：
   ```gdscript
   max_hp = float(stats.get("hp", 100))
   radius = float(stats.get("radius", 16))
   ```
2. **常量名不能和引擎内置类重名。** `difficulty_curve.gd` 的类型在 `main.gd` 里
   被命名为 `CurveData` 而不是 `Curve`——注释解释了原因（`main.gd:49`）：
   > 常量名不能叫 Curve：Godot 有同名原生类（shadows a native class）。
   > 而且报错点在赋值语句上，很难一眼看出。

### 2.3 `get()` 的默认值：这个项目的防御式写法

```gdscript
var stats: Dictionary = data.enemies[kind].duplicate()
stats.damage = float(stats.damage) * director.damage_scale()          # 确定存在，直接点
var texture = textures.get(str(stats.asset), textures.get(str(stats.get("fallback", ""))))
```

最后一行是**两级回退**：先用 `asset` 字段找贴图，找不到就用 `fallback` 字段指定的图，
再找不到返回 `null`（绘制层再回退到程序图形）。

**「每一层都有回退」是这个项目的默认写法**，不是个别地方的保险。
理由在 `AGENTS.md`：「缺图必须可运行」。

### 2.4 类型判断 vs 属性探测

```gdscript
# ✅ 正确：类型判断
for actor in actors.get_children():
	if actor is ActorBase:
		actor.set_animation_frozen(animation_frozen)

# ❌ 禁止：属性探测
for actor in actors.get_children():
	if actor.animation:            # 场地对象没有 animation → 每帧 SCRIPT ERROR
		actor.animation.speed_scale = 0
```

`AGENTS.md` 把这条写成硬规则，并记录了 v0.3.0 的真实事故。
**判断一个改动是否安全的方法是**：问「这个容器里可能出现哪些类型？」

### 2.5 `match`：GDScript 的 switch

```gdscript
match str(key):
	"damage":  player.damage += value
	"max_hp":  player.max_hp += value
	"heal_fraction":
		var got: float = player.heal(player.max_hp * value)
	_:
		notes.append("未知效果：" + str(key))   # _ 是默认分支
```

注意两点：

- **`match` 不是 `switch`，它没有 fallthrough**，每个分支自动 break。
- 项目里习惯在 `_:` 里**记录未知键**而不是静默忽略
  （`main.apply_boon()`、`rest_system.apply()` 都这么做）。
  这是为了防止「数据里写了一个没人实现的效果键，然后静默不生效」。

### 2.6 内联函数（Lambda）与 `Callable`

```gdscript
# 按最早接触排序
contacts.sort_custom(func(a, b): return a.t < b.t)

# 过滤
pool = pool.filter(func(kind): return can_afford(world, str(kind)))

# 存起来稍后调用
var heal_gate := Callable()
if heal_gate.is_valid():
	allowed = clampf(float(heal_gate.call(needed)), 0.0, needed)
```

`player.gd:92` 的 `heal_gate` 是一个**注入式回调**：
玩家自己不知道「每幕恢复预算」这回事，它只知道「回血前先问一下这个回调」。
主控制器在 `create_player()` 里把它挂上（`main.gd:329`）：

```gdscript
player.heal_gate = heal_gate
```

而 `main.heal_gate()`（`main.gd:337`）里再做一次守卫：

```gdscript
func heal_gate(amount: float) -> float:
	if not health_gate_active():
		return amount
	return recovery.request(amount)
```

**这是本项目解耦的主要手法**：
`CombatSystem` 不认识 `Player` 以外的系统 → 用 `world.xxx` 反过来访问；
`Player` 不认识恢复预算 → 用 `Callable` 注入；
`EffectsSystem` 不认识音频 → 用 `effects.combo_sfx = func(count): ...` 注入。

### 2.7 信号

```gdscript
signal died(actor: Node2D)          # 声明
died.emit(self)                     # 发射（actor_base.gd:60）
player.died.connect(on_player_died) # 连接（main.gd:327）
```

**本项目的信号分工**：

| 用信号 | 用直接调用 |
| --- | --- |
| 死亡（`died`）、关卡变化（`mission_finished`）、幕切换（`act_started`） | 系统之间的同步查询与写入 |

`AGENTS.md`：**「用信号通知死亡/关卡变化；优先组合系统，只对明确的 is-a 关系使用继承。」**

一个重要的语义保证：**死亡事件只发一次**。`actor_base.take_damage()` 里有：

```gdscript
if dead or amount <= 0:
	return false                 # ← 已经死了就不重复走流程
...
if hp <= 0:
	dead = true
	died.emit(self)
```

### 2.8 `@tool`

```gdscript
@tool
extends Node2D
```

只有 `scripts/main.gd` 用了 `@tool`——为了让编辑器里能看到 2D 静态预览。
配套的三处守卫：

```gdscript
func _ready() -> void:
	if Engine.is_editor_hint(): queue_redraw(); return
func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint(): return
func _unhandled_key_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not event is InputEventKey or not event.pressed or event.echo: return
func _draw() -> void:
	if not Engine.is_editor_hint(): return      # ← 反过来：_draw 只在编辑器里画预览
```

注意 `_draw()` 是**反向**的：运行时它什么都不画（画面由 `arena_view` 等负责）。

### 2.9 `await`

```gdscript
await get_tree().create_timer(0.3).timeout
get_tree().quit()
```

`main.request_quit()`（`main.gd:2196`）用 `await` 等 0.3 秒再退出，
让音频混音线程先释放播放资源。**这是全项目唯一一处 `await` 在关键路径上的用法**，
它也是 `quit_smoke` 套件存在的原因。

### 2.10 `static func`

```gdscript
static func swept_circle_time(start: Vector2, end: Vector2, center: Vector2, radius: float) -> float:
```

`static` 表示不需要实例。项目里的 `static func` 集中在**纯函数**上：

- `combat_system.swept_circle_time()` —— 扫掠碰撞求交
- `lamp_chain._point_segment_distance()` —— 点到线段距离
- `keymap_text.label_for()` / `event_text()` / `entries()` / `hint_line()` / `validate()` —— 全部纯函数
- `scene_script.normalize()` / `joined()` —— 纯数据工具
- `story_graph.matches()` —— 条件求值
- `recovery_budget.validate_table()` —— 表格自检

**判断标准**：能不碰成员变量、不读场景，就写成 `static`。
好处是测试可以直接 `CombatSystem.swept_circle_time(...)` 断言，不用构造 `world`。

### 2.11 单位约定（容易写错）

`AGENTS.md` 编码约定：

> 位置、速度用秒单位，移动乘 delta；`move_and_slide` 内部计算时间，不重复乘 delta。

本项目**没有用 `CharacterBody2D` 和 `move_and_slide`**，全部手写圆形碰撞与位置更新。所以：

```gdscript
velocity = (target - position).normalized() * move_speed
position += velocity * dt        # ← 必须自己乘 dt
```

`enemy_base.move_to()`（`enemy_base.gd:94`）和 `player.tick()`（`player.gd:75`）
是仅有的两处「所有移动都从这里走」的收口点。

---

## 4. `main.gd` 的真实职责

### 4.1 它负责什么（五件事）

`main.gd:3` 的注释就是它的职责声明：

> 主协调器：生命周期、状态流转、系统连接。**不实现具体敌人攻击或绘图。**

展开成五件事：

| 职责 | 代表函数 |
| --- | --- |
| **生命周期** | `_ready()` / `_physics_process()` / `_notification()` |
| **状态流转** | `state` 变量 + 20 个 `show_*` / `resume` / `begin_*` 函数 |
| **系统连接** | `_ready()` 里 `new()` 出 20+ 个系统并互相接线 |
| **输入分发** | `_unhandled_key_input()` → 按键到具体功能 |
| **Simulation 编排** | `simulate(dt)` 里那 20 步（见第 01 章） |

### 4.2 它**不**负责什么（同样重要）

`AGENTS.md` 有一条硬约束：

> `scripts/main.gd` 只协调系统和流程，**不集中实现敌人行为/绘图/UI**。

所以下面这些在 `main.gd` 里**找不到**（它们在别的地方）：

| 你可能会找的东西 | 实际在哪 |
| --- | --- |
| 敌人怎么攻击 | `scripts/actors/enemies/*.gd` 的 `tick()` |
| 伤害怎么算 | `scripts/systems/combat_system.gd` |
| 敌人怎么画 / 预警怎么画 | `scripts/systems/arena_view.gd` |
| 面板怎么排版 | `scripts/ui/game_ui.gd` |
| 章节怎么跳转 | `scripts/systems/story_graph.gd` |
| 每幕什么时候出怪 | `scripts/systems/stage_director.gd` + `spawn_director.gd` |

**验证这条边界的方法**：在 `main.gd` 里搜 `draw_`。
你只会找到 `_draw()` 里的编辑器预览（`main.gd:2303`），不会有任何游戏内绘制。

### 4.3 `main.gd` 里唯一「越界」但合理的东西

`main.gd` 确实包含了一些**数值改动逻辑**，例如 `apply_rewards()`、`apply_boon()`、
`apply_character_upgrade()`。它们之所以留在这里，是因为它们**跨多个系统**
（同时改 `player.max_hp`、`inventory.gold`、`kit.resource_max`），
放在任何一个子系统里都会造成反向依赖。

判断标准：**改一个系统内部的 → 放那个系统；同时改两个以上系统的 → 放 main。**

---

## 5. 一局中的「谁调用谁」：三条最短追踪

这三条链路请务必记住，后面所有章节都会引用。

### 追踪 A：玩家按 E 放技能

```
玩家按 E
 → main._unhandled_key_input()                    main.gd:1535   event.is_action_pressed("skill")
 → main.use_skill()                               main.gd:1537
    ├─ if state != "playing" or player.skill_cd > 0 or player.dead: return false   ← 三重守卫
    ├─ audio.play_sfx("skill", -5, 0.3, 0.8)
    ├─ player.skill_cd = player.skill_interval
    ├─ var spent := kit.spend_all()               character_kit.gd:121  消耗全部资源
    ├─ combat.cast_skill(self, spent)             combat_system.gd:179  按 character_id 分三种形态
    │    ├─ "yin"  → 7 + int(spent) 支穿透弩矢
    │    ├─ "suo"  → 护盾 + 震波 + 冰缓
    │    └─ _      → 岚·余温：半径 160 + spent*1.1 的爆炸 + 火环
    └─ achieve("kit_spent", {...})                main.gd:1546  只有真的花了资源才上报
```

**注意 `spent == 0` 也能放技能**（只有最小效果）——这是刻意的设计：
「积攒 → 消耗」的循环要有手感差异，不是「没资源就不能放」。

### 追踪 B：一个敌人被击杀

```
combat_system.hurt_enemy() 里 enemy.take_damage(amount) 返回 true
 → actor_base.take_damage() 把 hp 扣到 0，dead = true，died.emit(self)   actor_base.gd:53
 → main.on_enemy_died(enemy)                            main.gd:2063
    ├─ inventory.on_kill(self, enemy)                   灰币 + 可能掉补给
    ├─ achieve("enemy_killed", {"enemy_kind": ...})     成就事件
    ├─ effects.note_kill(enemy.position, elite)         连杀合并（只累加）
    ├─ kills += 1; director.kills += 1                  关卡计数
    ├─ kit.on_kill(self)                                岚 +12 余温 / 朔 +1 灯愿
    ├─ gems.append({"p": ..., "value": enemy.xp_value}) 掉经验结晶（上限 180）
    ├─ enemies.erase(enemy); enemy.queue_free()         从容器移除
    ├─ if was_duel: director.mark_target_down()         决斗目标
    ├─ if was_warden: director.mark_warden_down()       守卫倒下
    └─ if enemy.kind == "boss": stage_cleared()         旧三幕 Boss
```

**为什么 `died.emit()` 在 `take_damage()` 里而不是在 `hurt_enemy()` 里？**
因为伤害来源不止一个：弹丸（`hurt_enemy`）、爆炸（`explode`）、技能、道具。
把「死亡」定义在生命值变化的唯一收口点，才能保证**死亡只发生一次**。

### 追踪 C：一幕达成到下一幕开始

```
director.chronicle_tick() 里 objective_met() 返回 true   stage_director.gd:291
 → director.finish_act()                                 stage_director.gd:163
    ├─ 非终幕：phase = "act_clear"; act_finished.emit(index, name)
    └─ 终幕：finish_mission() → mission_finished.emit()
 → main.on_act_finished(index, name)                     main.gd:1873
    ├─ if state != "playing": return                    ← 只有战斗中才插入休整
    ├─ state = "rest"
    ├─ rest_offers = rests.roll(data.rests, rng, 3)      无放回抽 3 个
    ├─ ui.display(...) + act_after_lines(index)          这一幕改变了什么（只读）
    └─ ui.button(...) × N + 「什么都不要」
 → 玩家点选项 → main.choose_rest(i)                      main.gd:1953
    ├─ rests.apply(self, offer, data.rests)              应用效果并返回说明
    ├─ state = "playing"
    ├─ ui.panel.hide()                                   ← 关键：不留死面板
    └─ director.next_act() → _enter_act(act_index+1)
         └─ act_started.emit → main.on_act_started → apply_act_environment()
```

**`ui.panel.hide()` 那一行有血泪史**（`main.gd:1963` 的注释）：

> 不收起的话面板会**留在屏幕上而状态已经是 playing**：面板上的按钮与数字键
> 都只认 `state == "rest"`，于是它变成一个"看得见、点不动、按键也没反应"的死界面，
> 而幕其实已经在后台跑起来了——玩家看到的就是界面卡死。

这是「状态与界面必须同时切换」这个原则的具体案例。

---

## 6. 可复制的阅读练习

### 练习 1：给一个系统加一个静态断言

1. 打开 `scripts/systems/difficulty_curve.gd`，读 `positions()` 与 `curve_at()`。
2. 在编辑器里新建一个临时脚本（**不要提交**），写：
   ```gdscript
   extends RefCounted
   func _init():
       var c = preload("res://scripts/systems/difficulty_curve.gd").new()
       c.load_from()
       print("positions = ", c.positions())
       print("hp 曲线 = ", c.data.get("chapter_curve", {}).get("hp"))
   ```
3. 用 `python3 tools/test_isolated.py` 的机制很难临时跑单文件——
   更简单的是把它加到 `tests/difficulty.gd` 里（但这属于改测试，做完记得撤销）。

**验证方法**：`difficulty_curve.validate()` 返回的问题列表在启动时会
`push_warning`，运行项目时看输出面板就能看到。

### 练习 2：故意写一个类型错误，看 GDScript 怎么报

1. 在 `player.gd` 里把 `func dash() -> bool:` 改成 `func dash() -> int:`。
2. 保存，看编辑器「输出」面板。

**验证方法**：你会看到类似 `Cannot return value of type "bool" from a function
whose return type is "int"` 的解析错误。**解析错误会让整份脚本失效**——
这就是为什么 `AGENTS.md` 要求「导入无解析错误」。

### 练习 3：用 rg 找边界违反

```sh
# main.gd 里有没有游戏内绘图？（应该只在 _draw 预览里有）
rg -n "draw_" scripts/main.gd

# 有没有人绕过 enemy_base.move_to 直接改 position？
rg -n "enemy.position \+=" scripts/

# 有没有人做属性探测（访问 .animation）？
rg -n "\.animation\b" scripts/
```

**验证方法**：第三条应该只命中 `actor_base.gd` 内部与 `main.gd:1558` 附近的类型判断版本。

---

## 7. 常见错误

| 错误 | 表现 | 修法 |
| --- | --- | --- |
| `value or []` 写法 | `Unable to iterate on object of type 'bool'` | 显式类型判断（`story_graph.gd:197` 有注释） |
| 混用 Tab / 空格 | `Used space character for indentation instead of tab` | 编辑器设「使用 Tab 缩进」 |
| 属性探测 | 运行期 SCRIPT ERROR，且**该帧后续全部停摆** | 改 `is 类型` 判断 |
| 常量名撞引擎类 | `The member X shadows a native class`，报错位置在赋值语句 | 改名（如 `CurveData`） |
| 忘记乘 `dt` | 帧率越高跑得越快 | 位置更新一律 `position += velocity * dt` |
| 字典取值不写默认值 | 缺字段时直接崩 | 一律 `dict.get("key", 默认)` |
| 信号重复连接 | 一个事件触发两次 | 连接放在 `_ready` 或一次性初始化里，不要放在每帧函数里 |

---

**导航**：[← 02 目录与主场景节点树](02-目录与主场景节点树.md) ｜ [学习路径总览](README.md) ｜ [04 输入与帧循环 →](04-输入与帧循环.md)
