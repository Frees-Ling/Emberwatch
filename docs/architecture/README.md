# 系统架构总览

> 版本核对：本文从本地尚未提交的架构资料恢复，主体对应v0.6.0；历史行号可能漂移。v0.7.0差异：新增WeaponSystem/ReactionSystem/ExpeditionSystem/DiscoveryArchive与DepthView；设备页面由EquipmentPage构建。main只装配和串联。 逐函数参数与实际调用见[交织构筑函数手册](../code/交织构筑函数手册-v0.7.0.md)。

这套文档解释**每个系统负责什么、依赖谁、每帧怎么流动**。
与 [中文代码手册](../code/README.md) 的分工：手册回答"这个函数是什么"，
本套回答"这些系统怎么拼起来、为什么这么拼"。

每一节都以 **`文件:行号`** 为据。行号会随代码漂移，**函数名不会**——两者一起给。
判读任何一条时，请对着当前工作树核对。

> 本套文档是**手写**的，来源是逐行阅读当前代码。
> 与生成手册不同，它不会自动更新；代码改动后需要人工复核。

---

## 一、分层

```
scenes/main.tscn
└── Main (scripts/main.gd)              @tool，主协调器
    ├── view           arena_view.gd    场地陈设与机制预警（Node2D，自绘）
    ├── ground_light   ground_light.gd  动态受光层（Node2D，自绘）
    ├── actors         Node2D           混装容器，见下方警告
    │   ├── player     player.gd        ActorBase
    │   ├── enemy ×N   enemies/*.gd     ActorBase
    │   ├── ally       ally.gd          ActorBase
    │   ├── beacon     beacon.gd        ← 不是 ActorBase
    │   ├── lamp       lamp.gd          ← 不是 ActorBase
    │   ├── oath_bell  oath_bell.gd     ← 不是 ActorBase
    │   └── altar      altar.gd         ← 不是 ActorBase
    ├── effects        effects_system.gd
    ├── audio          audio_system.gd
    ├── vision         vision_system.gd
    └── ui             game_ui.gd       CanvasLayer(layer=2)
```

**纯逻辑系统**（不挂场景树，`extends RefCounted`，由主控制器创建并持有）：
`combat`、`director`、`spawner`、`curve`、`story`、`archive`、`achievements`、
`kit`、`items`、`inventory`、`upgrades`、`grid`、`recovery`、`metrics`、
`map_theme`、`ward`、`rests`、`encounters`、`tutorial`、`data`。

这个划分是有意的：**能在纯逻辑里算的，就不要放进节点**。
`RefCounted` 系统可以被测试直接构造和断言，不需要启动一整棵场景树。

### ⚠ `actors` 是混装容器

`actors` 的子节点里既有 `ActorBase`（玩家/敌人/同伴），也有**不是 ActorBase 的场地对象**
（灯芯/次灯/誓言钟/祭坛）。因此**任何遍历 `actors` 子节点的代码都必须先做类型判断，
禁止属性探测**。

这不是理论风险。v0.3.0 的 `actor.animation` 属性探测在守灯章节**每帧**抛
`SCRIPT ERROR`，并让 `_physics_process` 提前返回——HUD、视野、重绘全部停摆。
现在的写法见 `scripts/main.gd:1572-1575`，回归由 `tests/runtime.gd`（52 项）
与 `tests/runtime_freeze.gd`（58 项）双重把守。

---

## 二、装配顺序（`scripts/main.gd` 的 `_ready()`，第 184 行起）

顺序**不是随意的**，改顺序会坏：

| 阶段 | 行号 | 为什么是这个顺序 |
| --- | --- | --- |
| 数据 | 190 | `Data.new()` 一次读入全部 JSON，后面所有系统依赖它 |
| 纯逻辑系统 | 191-228 | 先于任何节点；`director.curve = curve` 必须在 `setup()` 之前 |
| 信号连接 | 194, 208-217 | `director.setup()` 之后才能接信号，否则拿不到初始状态 |
| 数据自检 | 202-203, 230-235 | 曲线校验与章节图校验在**启动时**报出，而不是等玩家发现 |
| 素材预载 | 236-246 | 缺图不加载，绘制层自动回退程序图形 |
| **`setup_inputs()`** | 247 | 注册 InputMap 动作 |
| **按键自检** | 251-252 | **必须排在 `setup_inputs()` 之后**，见下 |
| 场景节点 | 253-277 | 顺序即绘制层级 |
| 收尾 | 278-282 | 创建玩家、显示菜单 |

### 两个"顺序错了只看代码看不出来"的坑

**坑 1：按键自检的顺序**（`scripts/main.gd:248-252`）

InputMap 里的动作是**运行时注册**的。第一次写这段时把自检放在 `_ready` 开头，
结果它报出"InputMap 里没有动作 pause"——检查本身没错，是顺序错了。
源码注释把这件事写下来了，因为这正是这条自检存在的意义。

**坑 2：关卡导演的信号**（`scripts/main.gd:206-217`）

`director.setup(data.stages)` 必须在信号连接之前。顺序反了不会报错，
但初始幕的信息会丢。

### 受光层为什么夹在场地与角色之间

`scripts/main.gd:256-260`。顺序有语义：**光躺在地上，角色站在光里**。
这与美术规范 §1.5「动态受光不烘焙进 floor」对应——受光是一层独立的东西，
不是地板贴图的一部分。

---

## 三、一帧是怎么走的

### 入口：`_physics_process(dt)`（`scripts/main.gd:1564`）

```
1. 编辑器里直接返回（@tool 保护）
2. state == "playing" 才 simulate(dt)          ← 唯一玩法推进点
3. 遍历 actors：对 ActorBase 冻结/恢复动画      ← 必须类型判断
4. ui.refresh() / vision.refresh() / view.queue_redraw()
```

注意第 3 步：非模拟帧（菜单、暂停、升级、剧情、结算）里，
**ActorBase 的动画被冻结但节点仍在**；场地对象没有动画接口，不受影响。

**受光层刻意不在这里重绘**（`scripts/main.gd:1579-1580`）。
它自己走 `_process`。原因是截图脚本会 `set_physics_process(false)` 冻结场景，
挂在这里的话它**永远不画**——游戏里会画、验收物里看不见。这个坑踩过（见 D13）。

### 主体：`simulate(dt)`（`scripts/main.gd:1582`）

这是全项目唯一的玩法推进点，顺序如下：

| # | 行号 | 做什么 |
| --- | --- | --- |
| 1 | 1584-1587 | `elapsed += dt`；`metrics.sample()` 每 0.5 秒采样一次人口 |
| 2 | 1588-1589 | 黑场计时衰减；地图主题施加到玩家 |
| 3 | 1590-1592 | **玩家** `tick()` → 障碍物软推挤 |
| 4 | 1593-1597 | 角色资源循环 `kit.tick` → `items.tick` → `map_theme.tick` → 脚步声 |
| 5 | 1598-1618 | **出怪闸门**（见下） |
| 6 | 1620-1639 | 空间哈希重建 → 精英光环 → **逐个敌人 tick** → 分离 → 推挤 → 地图影响 |
| 7 | 1641-1649 | **场地对象**：灯芯/次灯/誓言钟/祭坛 |
| 8 | 1652-1655 | 护佑链重建 → 灯链共鸣 → 同伴 tick |
| 9 | 1656-1663 | **开火**：`grid.rebuild` → `combat.fire()` → 光环爆炸 |
| 10 | 1664-1665 | `combat.tick()` 弹丸推进与命中 |
| 11 | 1666-1671 | 经验结晶拾取（同帧只播一组反馈） |
| 12 | 1672-1677 | 库存 tick → 章节危害 → 遭遇事件 → 特效 tick |
| 13 | 1678 | 升级判定 |

### 为什么中途反复出现 `if state != "playing": return`

`scripts/main.gd:1619, 1640, 1650, 1663, 1665, 1673, 1676`。

因为**信号处理函数会在 tick 中途改状态**：敌人死亡可能触发关卡完成、
玩家死亡会切到 `lost`、章节事件可能打开剧情层。一旦状态变了，
本帧剩下的步骤**必须立刻停下**——否则会出现"结算完了还在刷怪"
"剧情打开了敌人还在攻击"这类错误。

这是本项目的一条硬规则，见 AGENTS.md：「Actor 只在主控制器允许模拟时 tick」。

### 两处 `grid.rebuild` 不是重复

`scripts/main.gd:1620` 与 `1656`。第一次在敌人 tick **之前**
（因为它们要用邻居做分离），第二次在开火**之前**
（因为敌人 tick 期间位置变了，旧网格会导致打偏）。

---

## 四、跨系统的硬约定

这几条散落在各处，但它们是全局性的，违反了会在别处出问题：

| 约定 | 出处 | 违反的后果 |
| --- | --- | --- |
| 容器都必须有上限与清理路径 | AGENTS.md | 内存与帧时无界增长 |
| 遍历中删除用倒序或统一回收 | AGENTS.md | 漏删或越界 |
| 死亡事件只发一次 | AGENTS.md | 重复结算、重复成就 |
| 随机数从本局 RNG 注入 | AGENTS.md | 固定种子测试失效 |
| 位置/速度用秒单位，移动乘 delta | AGENTS.md | 帧率影响玩法 |
| `move_and_slide` 不重复乘 delta | AGENTS.md | 同上 |
| 敌人攻击**先预警后结算** | AGENTS.md | 不可躲的伤害 |
| 场地机制对敌我**对称** | `main.gd:1628` 注释 | 单方面偏袒，破坏公平 |
| 没有 `StaticBody2D`、不做寻路 | `main.gd:1637-1638` 注释 | 这是"可绕过障碍"的**全部**实现 |
| 扣血/成就只在允许模拟时发生 | AGENTS.md | 菜单/剧情期间仍在战斗 |

### 障碍物"可绕行"是怎么实现的

`scripts/main.gd:1637-1639`：障碍物是**软推挤**，不是物理体。
敌人照旧朝目标直线走，只是每帧被推回来，于是自然沿边滑过。

这是本项目不做寻路、不加墙体的直接结果——**"绕过障碍"不是一个导航功能，
而是一个推挤的副作用**。理解这一点，才能理解为什么地图设计里反复强调
"不加墙体"。

---

## 五、系统文档索引

| 系统 | 文档 |
| --- | --- |
| 主循环与生命周期 | 本篇第二节、第三节 |
| 战斗链（弹丸/命中/伤害/预警） | [战斗系统](战斗系统.md) |
| 角色与敌人 | [角色与敌人](角色与敌人.md) |
| 关卡导演与刷怪 | [关卡与刷怪](关卡与刷怪.md) |
| 难度曲线 | [难度曲线](难度曲线.md) |
| 剧情、旗标与存档 | [剧情与存档](剧情与存档.md) |
| 场地对象（灯/钟/祭坛） | [场地对象](场地对象.md) |
| 地图主题与地形 | [地图与地形](地图与地形.md) |
| 道具、构筑与成长 | [道具与成长](道具与成长.md) |
| 界面层 | [界面层](界面层.md) |
| 音频 | [音频](音频.md) |
| 数据层 | 本篇第一节；详见 [代码手册](../code/README.md) |

---

## 相关

- [架构与算法](../engineering/架构与算法.md) — 更早的一版架构笔记
- [中文代码手册](../code/README.md) — 逐函数的机械索引
- [开发规则 AGENTS.md](../../AGENTS.md) — 本文多处引用的硬约束来源
- [文档维护规范](../engineering/文档维护规范.md) — 状态标签与证据格式
