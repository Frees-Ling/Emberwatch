# v1.0.0 Release Gate — 差距分析

依据：宪章 §50–§60。证据来源：Snapshot `b5a9885c`（HEAD `d6c7d304`）上的
快照全套测试、PHASE 1 审计（24 agent）、美术审计（15 agent）。
事实 ID 见 `EVIDENCE_REGISTRY.md`。

**判定只用四种**：`PASS`（有证据达成）/ `PARTIAL`（部分达成）/ `FAIL`（有证据未达成）/ `UNKNOWN`（无证据，**不作乐观或悲观假设**）。

---

## 总览

| Gate | 判定 | 阻断性缺口 |
|---|---|---|
| §50 Core Gameplay | `PARTIAL` | 三角色**玩法差异无证据**；遗物数值不在数据层（BAL-014） |
| §51 Content | `PARTIAL` | 21 章可达有测试（`acts` 2413 checks）；**九结局可达性无独立证据** |
| §52 Art | **`FAIL`** | 21 项 REDESIGN + 6 项 MISSING；**战场无视觉身份**；`archer` 实拍近黑剪影 |
| §53 Animation | **`FAIL`** | **零动画帧**。`assets/generated/animations/` = 12 个 0 字节 `.gitkeep` |
| §54 Audio | `UNKNOWN` | 仅 2 首 BGM；4 种敌人攻击共用**逐字相同**的预警参数；无环境音层。**必须人工试听** |
| §55 UX | `PARTIAL` | 帮助系统已建（371 行 + 337 行数据 + 279 checks）；1024×640 待逐页核 |
| §56 Engineering | `PARTIAL` | 测试全绿，但 **SEC-001 沙盒可伪造**未修；BAL-015 容器无上限；BAL-013 旧模式回归 |
| §57 Tests | `PASS`（带保留） | 18 套件零错误；但 BAL-016：3 套件固定种子是空操作 |
| §58 Balance | `PARTIAL` | 闸门计数与观测报告已就位（`--observed`）；实测显示 **cap 从未生效、22/27 用例无约束**。手感与真人难度曲线仍待验证 |
| §59 Performance | `UNKNOWN` | 无 profiling 数据；纹理显存估算 ~146MB 未实测 |
| §60 Release Eng. | `PARTIAL` | 有 DMG/EXE/manifest/SHA；但 6 个 Release **全是 prerelease**、v0.3.0 是 draft、`/releases/latest` **404**、**无 CI** |

---

## 阻断 1.0 的四项

### GAP-1 `FAIL` 战场缺乏视觉身份（§52）

**证据**：`arena_view.gd:17-25` 平铺同一张 `floor.png`；`:26-30` 顶边三枚 7px `ffcf86` 圆点；
`:29` 2px `5b797c` 边框。`home.png` 的水/塔/雾/旗帜/余烬**一个都没进入战场**。
美术审计的判定原话：「不看 Logo，我无法回答凭什么认出这是 Emberwatch」。

**DoD**：能指出至少 3 个**只属于 Emberwatch** 的战场视觉元素，且在 640 宽判读下仍可辨。

### GAP-2 `FAIL` 零动画帧（§53）

**证据**：`assets/generated/animations/` 下 12 个 `0 字节 .gitkeep` + 1 个 README；
全库 `*.tres` 数量 = 0。角色仅有 `actor_base.gd:85` 的 `flip_h` 与程序挤压。

**DoD**：核心角色具备经设计确认的最小动作集（Idle/Move/Attack/Hit/Death 或程序等价物），
且不得「明显像静态贴图滑动」。

### GAP-3 `UNKNOWN` 压力无法测量（§58）

**证据**：**BAL-008** —— 全仓库不存在 `RunMetrics` / `spawn_blocked_*`。
三个闸门（`spawn_director.gd:71`、`:119`、`main.gd:1498`）**静默无记录**。

**后果**：宪章 §17「所有重要参数修改必须有 Before/After/Evidence」目前**无法满足**。
任何对 `threat_budget` / `cap` 的调整都是盲调。

**DoD**：`RunMetrics` 落地并可 snapshot；报告能输出 `EnemyCount/SoftCap`、
`ThreatCost/ThreatBudget`、以及每次出怪 attempt 的 primary failure reason。

**进度（C5+C6）**：**已完成**。
`RunMetrics` 落地（34 checks）；报告工具新增 `--observed` 模式，在隔离沙盒里跑
`tests/metrics_probe.gd` 的 27 用例矩阵（3 难度 × 3 角色 × 3 章节阶段），
解析实测快照并输出观测报告到 `docs/generated/difficulty-report.md`。

### 首次实测结论（C6）：**cap 从未约束过出怪**

| 指标 | 实测（27 用例） |
|---|---|
| `cap` 占用率 P95 | **0.04 – 0.42**（最高仅到软上限的 42%） |
| `cap` 占用 ≥80% 的时长占比 | **全部 0%** |
| `blocked_soft_cap` / `blocked_hard_cap` | **0 / 0** |
| `budget` 占用率 P95 | 0.15 – 0.99（仅 5 例 ≥0.90） |
| 约束分类 | **neither-bound 22 · budget-bound 5 · cap-bound 0** |
| 出怪成功率 | 294/302 = **97.4%** |
| 攻击并发挡住 | 3246 次尝试中 **4 次（0.1%）** |

**这同时推翻了此前两个相反论断**：
- 「cap 截断预算」——错，`cap` 一次都没生效；
- 「预算才是约束、cap 不绑定」——基本错，22/27 用例**两个都不绑定**。

**真实情况**：出怪节流几乎完全来自 **spawn timer 本身**，三个闸门里两个形同虚设。
因此在当前参数下：

- **提高 `cap` 完全无效**——占用率离生效还差一倍以上；
- **提高 `budget` 基本无效**——只在噩梦档的中期/末期有意义；
- 若目标是「后期更密」，有效旋钮是 **`spawn_interval` 与 `budget` 的组合**，不是 `cap`。

**方法学限制（不得省略）**：输入是脚本化保守行为（朝最近敌人开火、不做走位），
测的是**机制是否接通**，不是手感，也不能冒充真人胜率；矩阵只覆盖 3 个代表章节。
这些结论**不能**替代真人试玩。

**§58 判定更新**：由 `UNKNOWN` 改为 **`PARTIAL`** —— 现在能回答「谁在约束」，
但「玩家实际感受到的难度是否递增」仍须真人验证。

### GAP-4 `OPEN` 测试隔离可伪造（§56/§33）

**证据**：**SEC-001** —— `tests/isolate_guard.gd:11` 的环境变量分支。
宪章 §33 明定此项按 P0 处理：**先修护栏，再继续开发**。

**DoD**：删除该分支；`_is_sandbox_path(dir)` 纯函数可测；回归测试为**纯断言**（不跑真实仓库）。

---

## 次级缺口

| # | 缺口 | 证据 | Gate |
|---|---|---|---|
| GAP-5 | 旧模式并发蓄力上限由 2/3/4 **静默降为恒定 2** | BAL-013 | §50 一致性 |
| GAP-6 | 遗物数值不在数据层，硬编码于 `run_inventory.gd:27-44` | BAL-014 | §50/§39 |
| GAP-7 | `MAX_PENDING := 8` 零引用 → `pending`/`actives` 无上限 | BAL-015 | §31 |
| GAP-8 | 新增 4 系统 3 处接线悬空（`altar.facts()` 未并入等） | BAL-020 | §56 |
| GAP-9 | 4 个幽灵 state 值；判据散落 6 文件无共享常量 | BAL-017 | §56 |
| GAP-10 | 死字段：`final_boss`/`boss_hp_scale`/`patience`/`slot_keys` | BAL-018 | §41 |
| GAP-11 | 3 套件固定种子为空操作 | BAL-016 | §57 |
| GAP-12 | 文档称旗标 71，实际 77 | BAL-019 | §41 |
| GAP-13 | `archer` 亮度全 roster 最低，实拍近乎黑剪影 | 美术审计 | §52 |
| GAP-14 | `bomber` 无 pre-explosion state（仅靠地面红圈） | 美术审计 | §52 |
| GAP-15 | 精英金环与「被光环加持」琥珀环同色同径（差 1px） | 美术审计 | §52 |
| GAP-16 | 预警圈语义不统一：`summoner`/`boss` 的圈不代表落点 | 美术审计 | §52 |
| GAP-17 | 音频事件复用：4 种敌人攻击共用逐字相同参数 | 美术审计 | §54 |
| GAP-18 | 无 CI，tag/Release/附件全手工；`/releases/latest` 404 | REPO-003 | §60 |

---

## 证据薄弱、不得下结论的部分

- **三角色玩法差异**（§14 硬 Gate）：无证据表明「相同关卡敌群中最优决策不同」。
  需可玩验证，非静态审计可判 → `HUMAN PLAYTEST REQUIRED`
- **九结局可达性**（§51）：`story.json` 声明 9 个结局，但**未发现独立的可达性证明**
- **Boss 三阶段视觉演进**（§52）：`boss.png` 单张，无阶段变体；低成本方案未验证
- **音频听感**（§54）：未试听，**不得**对混音/旋律/音色下任何判断
- **性能**（§59）：无 profiling 数据
- **`warden` HP 是否为常数 1145**（BAL-011）：仅有文档证据，未逐章核实

---

## 建议的推进顺序（按宪章 §51 证据优先级）

1. **GAP-4** 测试隔离护栏修复 —— §33 定为 P0，必须先于其它开发
2. **GAP-3** `RunMetrics` + 三闸门计数 —— 解锁 §58，使后续所有平衡改动有 Before/After
3. **GAP-5/6/7/8/9/10** 一致性修复 —— 低成本、可独立验证、不改变手感
4. **GAP-1/2/13/14/15/16** 美术身份与可读性 —— 影响 §52/§53 两个 FAIL
5. **§51 结局可达性**独立验证 —— 内容 Gate 的前提
6. **§60 发布工程** —— prerelease/draft/404/无 CI 的清理

以上均标 `PROPOSED`，未实施。实施归属权属实现会话。
