# Emberwatch — 自治开发实时状态

> **本文件每轮循环结束前必须更新。** 它是「现在到哪了」的唯一实时入口。
> 历史进 git，细节进各自专题文档（见文末文档地图）。
>
> 更新时机：每轮 Cycle 完成后，与提交同一批动作，不得滞后。

---

## 当前

| 项 | 值 |
|---|---|
| 分支 | `feature/v0.6.0-difficulty-depth`（已推送，与远端同步） |
| 最新提交 | `8bb9eec` feat(report): 观测模式——首次能回答约束归属 |
| 工作区 | porcelain = 0 |
| 公开基线 | v0.5.0 |
| 开发中版本 | v0.6.0（**未发布**） |
| 测试 | **19 套件**全绿（以 `tools/test_isolated.py` 的 `DEFAULT_SUITES` 为准），零 SCRIPT ERROR，真实 `user://` 未被触碰 |

## 循环日志

| Cycle | 内容 | 提交 |
|---|---|---|
| 1 | 接管工作树；86 项 dirty state 形成 checkpoint 并推送 | `5a9948f` `2f842d9` `3a9e773` |
| 2 | **GAP-4** 隔离护栏：删除可伪造的沙盒自证口子 + 15 条断言守卫 | `07cf87d` |
| 3 | 建立 `docs/art/ART_BACKLOG.md`；修正六处规范错误；**UI-03** 精英环/光环环区分 | `01c4f9d` `69d8254` |
| 4 | **VF-04** Telegraph 词汇：召唤/环射不再伪装成落点圈；Boss 预警与结算共用判据 | `56d828b` `0bef046` |
| 5 | **GAP-3** `RunMetrics` 与三闸门计数；`tests/metrics.gd` 34 checks | `2983195` |
| 6 | **C6** 报告工具 `--observed` + 27 用例探针；**实测推翻两个论断** | `8bb9eec` |
| 7 | **C7** 探针扩到全幕；**更正 C6 一半结论**——预算与并发在后期硬约束 | `0baaec0` `9d03eab` |
| 8 | **C8** 修两处攻击口径缺陷；吞吐修正为 4.5 次/秒（卡在并发上限） | 本轮 |

### 难度约束的完整图景（C6 → C7 → C8 三轮收敛）

| 闸门 | 结论 | 证据 |
|---|---|---|
| 软上限 `cap` | **从不约束** | `软上限挡` 在**所有格子里恒为 0** |
| 威胁预算 | **后期硬约束** | `late/nightmare` 幕 6：**101/104** 被挡；Budget P95 **2.58** |
| 并发上限 | **吞吐天花板** | 排队深度 ~213；吞吐**饱和在 4.5 次/秒 = 上限** |

攻击吞吐（起手/秒）：`late/nightmare` 1.2 → 3.2 → 4.4 → 4.5 → 4.5 → **4.5**；
跨章同一幕 6：early 2.1 → late 4.5（**2.1 倍**）。

**行动含义**：
- **提高 `cap` 无效** →「cap +25%」提案保持关闭
- **继续加敌人无效** → budget 已饱和，敌人上了场也只能排队等令牌
- 要提升后期压力，只能**松开 budget 或并发上限**——但「4.5 次/秒够不够」
  是**手感问题，机器答不了**，需真人试玩

**三轮各自错在哪（同一条纪律的三个侧面）**：
- C6 → **采样窗口偏差**：只看一章开头就下全章结论
- C7 → **计数位置错误**：「起手」计在「问许可」处，被无冷却守卫的调用方按帧放大
- C8 → **度量本身不自洽**：报出 33.5 次/秒，而该位置上限 3、windup 1 秒——不可能
- **纪律**：改数值之前，先检查度量是否物理自洽

报告：`docs/generated/difficulty-report.md`（生成物，勿手改）。
缺口：`mid` 章档含 2 个 `defend` 幕，被动机器人不守灯 → 只采到 1–2 幕（报告中有 `PROBE-NOTE` 登记）。

## 下一步

1. **把探针的采集窗口扩到整幕**（当前 40 秒，幕长 240–315 秒）。
   现结论建立在「幕首 40 秒」上，仍有窗口偏差——只是比 C6 的那个小得多。
2. **补 `defend` 幕的采样**：`mid` 章档因被动机器人不守灯而丢幕。
   需要探针在 `defend` 幕里保护信标，或在备注里给出失败原因。
3. **BAL-013** 旧模式并发蓄力上限由 2/3/4 静默降为恒定 2 —— 需确认是否有意。
   注意：C7 实测显示**纪事下并发上限在后期已 98% 饱和**，这条护栏的实际影响比预想大。
4. **VF-01** 动态受光层（Floor 是纯装饰，灯/爆炸不留痕）
5. **BAL-007/016** 三个套件的固定种子被 `start_run()` 的 `randomize()` 冲掉
6. **BAL-015 / BAL-020** 容器无上限、新增系统接线悬空

## 已关闭

- ~~「cap +25%」提案~~ —— C6/C7 两次实测均显示 cap 不约束（`软上限挡` 恒为 0）
- ~~「提高预算或加敌人可提升后期压力」~~ —— C7 实测：budget 与并发在后期双双饱和
- ~~GAP-4 测试隔离可伪造~~ —— C2 修复并 A/B 实证
- ~~86 项未提交无 checkpoint~~ —— C1 提交并推送

## Release Gate 现状

| Gate | 判定 | 主要缺口 |
|---|---|---|
| §50 Core Gameplay | PARTIAL | 三角色玩法差异无证据 |
| §51 Content | PARTIAL | 九结局可达性无独立证据 |
| §52 Art | **FAIL** | 战场缺视觉身份；21 REDESIGN + 6 MISSING |
| §53 Animation | **FAIL** | **零动画帧**（`animations/` 全是 0 字节 `.gitkeep`） |
| §54 Audio | UNKNOWN | 须人工试听，不得对音质下判断 |
| §55 UX | PARTIAL | HUD 溢出/浮字重叠待修 |
| §56 Engineering | PARTIAL | BAL-015 容器无上限；BAL-020 接线悬空 |
| §57 Tests | PASS | 19 套件；但 3 套件固定种子是空操作（BAL-016） |
| §58 Balance | UNKNOWN | **无运行时计数 → 测不了** |
| §59 Performance | UNKNOWN | 无 profiling |
| §60 Release Eng. | PARTIAL | 6 个 Release 全是 prerelease；v0.3.0 是 draft；无 CI |

完整逐条见 `docs/development/RELEASE_GATE_GAPS.md`。

## 已知风险（未关闭）

| ID | 风险 | 证据 |
|---|---|---|
| BAL-007/016 | `difficulty.gd` / `pacing.gd` / `v060_shots.gd` 固定种子被 `start_run()` 的 `randomize()` 冲掉 | `tests/*.gd` + `main.gd:609` |
| BAL-008 | 全仓库无 `RunMetrics` / `spawn_blocked_*`；三个闸门静默无记录 → **调参即盲调** | grep |
| BAL-013 | 旧三幕/猎场/无尽并发蓄力上限由 2/3/4 静默降为恒定 2 | `main.gd` + `stage_director.gd:398-403` |
| BAL-014 | `relics.json` 无数值字段，硬编码在 `run_inventory.gd:27-44` | 数据+代码 |
| BAL-015 | `item_system.gd:9 MAX_PENDING` 零引用 → `pending`/`actives` 无上限 | 代码 |
| BAL-020 | 新增 4 系统 3 处接线悬空（`altar.facts()` 未并入等） | 代码 |

## 外部阻塞

无。Apple 公证凭据 / Windows 签名证书 / 商店账号状态**未评估**——需要时登记为
`EXTERNAL BLOCKER`，不阻塞其余工作。

## 文档地图（谁是唯一真相源）

| 关注点 | 文档 |
|---|---|
| 实时状态 | **本文件** |
| 设计约束权威入口 | `AGENTS.md` |
| 创意与决策留痕 | `创意与迭代.md` |
| 版本记录 | `CHANGELOG.md` |
| 难度曲线设计与查因 | `docs/design/难度曲线.md` + `data/difficulty.json` |
| 难度曲线数据表（脚本生成，勿手改） | `docs/design/难度曲线数据表.md` |
| 美术与演出 Backlog | `docs/art/ART_BACKLOG.md` |
| v1.0 逐 Gate 差距 | `docs/development/RELEASE_GATE_GAPS.md` |
| 专题设计 | `docs/design/` |
| 工程说明 | `docs/engineering/` |
| 测试与试玩 | `docs/qa/测试与试玩.md` |

## 每轮维护步骤（不得跳过）

1. 实现 → 跑隔离测试 → 提交（必要时推送）
2. **更新本文件的「当前 / 循环日志 / 下一步」**
3. **在 `CHANGELOG.md` 追加本轮改动**
4. **在 `创意与迭代.md` 追加决策留痕**（Problem / Evidence / Alternatives / Decision / Reason）
5. 若涉及美术：同步 `docs/art/ART_BACKLOG.md` 的条目状态
6. 汇报只给压缩摘要，细节留在上述文档
