# 难度观测报告（运行时实测）

> 由 `python3 tools/difficulty_report.py --observed` 生成。
> 数据来自 `tests/metrics_probe.gd` 在隔离沙盒里的实跑，**不是**解析式复算。

## Configuration

| 项 | 值 |
| --- | --- |
| Git HEAD | `a63fe3e` |
| 工作区 | DIRTY（结果不可复现） |
| 用例数 | 27 |
| 每例模拟 | 15 秒（30fps × 450 步）|

**方法学限制（不得省略）**：
- 输入是脚本化的保守行为（朝最近敌人开火、不做走位决策），
  它测的是**机制是否接通**，不是手感，也不能冒充真人胜率。
- 矩阵覆盖 3 难度 × 3 角色 × 3 个代表章节，**不覆盖全部 21 章**。
- 固定种子在每例内一致；跨例不可比绝对值，只能比趋势。

## Spawn Composition

| 项 | 值 |
| --- | --- |
| opportunities | 302 |
| attempts | 302 |
| success | 294 |
| blocked_soft_cap | 0 |
| blocked_hard_cap | 0 |
| blocked_budget | 8 |
| no_valid_kind | 0 |

成功率 = 294/302 = **97.4%**

| 失败原因 | 次数 | 占尝试 |
| --- | --- | --- |
| blocked_soft_cap | 0 | 0.0% |
| blocked_hard_cap | 0 | 0.0% |
| blocked_budget | 8 | 2.6% |
| no_valid_kind | 0 | 0.0% |

按来源：director=302

按种类：archer=12, bomber=5, brute=9, caster=12, crawler=156, runner=100

按组合：basic=153, pincer=26, ranged_line=22, siege=40, storm=13, support=33, tide=7

## Attack Gate（**不是出怪约束**）

| 项 | 值 |
| --- | --- |
| attempts | 3246 |
| started | 3242 |
| blocked_concurrency | 4 |
| blocked_other | 0 |

放行率 = 99.9%；并发上限挡住 = 0.1%；其它闸门 = 0.0%

> 若「并发上限挡住」占比很高，说明攻击令牌已经饱和——此时**继续加敌人**
> 很可能只增加肉墙，而不增加玩法压力。

## Constraint Classification

阈值为报告启发式（P95 ≥ 0.90），**不是游戏规则**；某一帧到过上限不算数。

| 用例 | Cap 占用 Mean/P95/Peak | ≥80% | ≥90% | =100% | Budget 占用 Mean/P95/Peak | ≥80% | ≥90% | 判定 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| early/story/C0 | 0.03/0.04/0.04 | 0% | 0% | 0% | 0.08/0.15/0.15 | 0% | 0% | neither-bound |
| early/story/C1 | 0.02/0.04/0.04 | 0% | 0% | 0% | 0.06/0.15/0.19 | 0% | 0% | neither-bound |
| early/story/C2 | 0.03/0.04/0.04 | 0% | 0% | 0% | 0.08/0.15/0.15 | 0% | 0% | neither-bound |
| early/normal/C0 | 0.15/0.23/0.23 | 0% | 0% | 0% | 0.43/0.68/0.69 | 0% | 0% | neither-bound |
| early/normal/C1 | 0.14/0.19/0.23 | 0% | 0% | 0% | 0.36/0.53/0.53 | 0% | 0% | neither-bound |
| early/normal/C2 | 0.14/0.19/0.23 | 0% | 0% | 0% | 0.37/0.50/0.59 | 0% | 0% | neither-bound |
| early/nightmare/C0 | 0.20/0.31/0.31 | 0% | 0% | 0% | 0.57/0.83/0.86 | 11% | 0% | neither-bound |
| early/nightmare/C1 | 0.18/0.27/0.27 | 0% | 0% | 0% | 0.50/0.71/0.72 | 0% | 0% | neither-bound |
| early/nightmare/C2 | 0.20/0.31/0.35 | 0% | 0% | 0% | 0.57/0.83/0.88 | 11% | 0% | neither-bound |
| mid/story/C0 | 0.03/0.04/0.08 | 0% | 0% | 0% | 0.12/0.20/0.26 | 0% | 0% | neither-bound |
| mid/story/C1 | 0.03/0.04/0.04 | 0% | 0% | 0% | 0.09/0.18/0.23 | 0% | 0% | neither-bound |
| mid/story/C2 | 0.04/0.04/0.08 | 0% | 0% | 0% | 0.12/0.20/0.26 | 0% | 0% | neither-bound |
| mid/normal/C0 | 0.18/0.31/0.31 | 0% | 0% | 0% | 0.52/0.97/0.97 | 29% | 18% | budget-bound |
| mid/normal/C1 | 0.19/0.31/0.35 | 0% | 0% | 0% | 0.45/0.72/0.78 | 0% | 0% | neither-bound |
| mid/normal/C2 | 0.20/0.31/0.35 | 0% | 0% | 0% | 0.43/0.69/0.73 | 0% | 0% | neither-bound |
| mid/nightmare/C0 | 0.21/0.35/0.35 | 0% | 0% | 0% | 0.61/0.91/0.91 | 36% | 12% | budget-bound |
| mid/nightmare/C1 | 0.19/0.35/0.35 | 0% | 0% | 0% | 0.54/0.96/0.97 | 29% | 24% | budget-bound |
| mid/nightmare/C2 | 0.23/0.38/0.38 | 0% | 0% | 0% | 0.61/0.95/0.95 | 33% | 19% | budget-bound |
| late/story/C0 | 0.07/0.15/0.15 | 0% | 0% | 0% | 0.24/0.60/0.60 | 0% | 0% | neither-bound |
| late/story/C1 | 0.03/0.08/0.08 | 0% | 0% | 0% | 0.11/0.28/0.29 | 0% | 0% | neither-bound |
| late/story/C2 | 0.08/0.12/0.12 | 0% | 0% | 0% | 0.18/0.30/0.30 | 0% | 0% | neither-bound |
| late/normal/C0 | 0.12/0.19/0.23 | 0% | 0% | 0% | 0.33/0.55/0.56 | 0% | 0% | neither-bound |
| late/normal/C1 | 0.16/0.27/0.31 | 0% | 0% | 0% | 0.35/0.65/0.71 | 0% | 0% | neither-bound |
| late/normal/C2 | 0.17/0.27/0.31 | 0% | 0% | 0% | 0.45/0.73/0.75 | 0% | 0% | neither-bound |
| late/nightmare/C0 | 0.19/0.31/0.35 | 0% | 0% | 0% | 0.42/0.66/0.83 | 6% | 0% | neither-bound |
| late/nightmare/C1 | 0.18/0.31/0.35 | 0% | 0% | 0% | 0.41/0.69/0.83 | 6% | 0% | neither-bound |
| late/nightmare/C2 | 0.27/0.42/0.42 | 0% | 0% | 0% | 0.61/0.99/1.00 | 36% | 29% | budget-bound |

分类汇总：budget-bound=5, neither-bound=22

## Raw Case Table

| 阶段 | 难度 | 角色 | 机会 | 尝试 | 成功 | 软上限挡 | 预算挡 | 硬上限挡 | 攻击尝试 | 并发挡 | 峰值敌数 | 峰值威胁 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| early | story | 0 | 9 | 9 | 9 | 0 | 0 | 0 | 4 | 0 | 1 | 1.7 |
| early | story | 1 | 9 | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 1 | 1.7 |
| early | story | 2 | 9 | 9 | 9 | 0 | 0 | 0 | 22 | 0 | 1 | 1.7 |
| early | normal | 0 | 11 | 11 | 11 | 0 | 0 | 0 | 89 | 2 | 6 | 8.1 |
| early | normal | 1 | 11 | 11 | 11 | 0 | 0 | 0 | 50 | 0 | 6 | 6.7 |
| early | normal | 2 | 11 | 11 | 11 | 0 | 0 | 0 | 72 | 0 | 6 | 7.4 |
| early | nightmare | 0 | 14 | 14 | 14 | 0 | 0 | 0 | 214 | 0 | 8 | 10.1 |
| early | nightmare | 1 | 13 | 13 | 13 | 0 | 0 | 0 | 69 | 0 | 7 | 7.7 |
| early | nightmare | 2 | 14 | 14 | 14 | 0 | 0 | 0 | 198 | 0 | 9 | 11.1 |
| mid | story | 0 | 10 | 10 | 10 | 0 | 0 | 0 | 83 | 0 | 2 | 4.0 |
| mid | story | 1 | 10 | 10 | 10 | 0 | 0 | 0 | 40 | 0 | 1 | 2.5 |
| mid | story | 2 | 10 | 10 | 10 | 0 | 0 | 0 | 101 | 0 | 2 | 4.0 |
| mid | normal | 0 | 12 | 12 | 11 | 0 | 1 | 0 | 326 | 0 | 8 | 14.4 |
| mid | normal | 1 | 12 | 12 | 12 | 0 | 0 | 0 | 160 | 0 | 9 | 11.9 |
| mid | normal | 2 | 12 | 12 | 12 | 0 | 0 | 0 | 82 | 0 | 9 | 11.2 |
| mid | nightmare | 0 | 14 | 14 | 12 | 0 | 2 | 0 | 256 | 0 | 9 | 13.4 |
| mid | nightmare | 1 | 11 | 11 | 11 | 0 | 0 | 0 | 80 | 0 | 9 | 13.9 |
| mid | nightmare | 2 | 15 | 15 | 12 | 0 | 3 | 0 | 211 | 0 | 10 | 14.2 |
| late | story | 0 | 11 | 11 | 11 | 0 | 0 | 0 | 309 | 0 | 4 | 10.5 |
| late | story | 1 | 11 | 11 | 11 | 0 | 0 | 0 | 46 | 0 | 2 | 5.0 |
| late | story | 2 | 11 | 11 | 11 | 0 | 0 | 0 | 88 | 0 | 3 | 5.2 |
| late | normal | 0 | 7 | 7 | 7 | 0 | 0 | 0 | 82 | 0 | 6 | 8.9 |
| late | normal | 1 | 9 | 9 | 9 | 0 | 0 | 0 | 78 | 0 | 8 | 11.9 |
| late | normal | 2 | 11 | 11 | 11 | 0 | 0 | 0 | 233 | 0 | 8 | 12.6 |
| late | nightmare | 0 | 10 | 10 | 10 | 0 | 0 | 0 | 91 | 0 | 9 | 13.7 |
| late | nightmare | 1 | 9 | 9 | 9 | 0 | 0 | 0 | 65 | 0 | 9 | 13.6 |
| late | nightmare | 2 | 16 | 16 | 14 | 0 | 2 | 0 | 197 | 2 | 11 | 16.9 |

## Conclusions

- **Observed**：见上表；均由实跑得到。
- **Inferred**：约束归类是启发式，阈值可讨论。
- **Unknown**：手感、真人难度曲线、30 分钟章节的实际疲劳——这些机器测不出来。
- **Human Playtest Required**：以上任何结论都**不能**替代真人试玩。

