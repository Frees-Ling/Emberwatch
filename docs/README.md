**已发布v0.11.0 · 工程收敛与统一HUD。** [当前版本日志](releases/v0.11.0.md) · [完整实施验收表](plans/v0.11.0-工程收敛与UI重构实时任务表.md) · [详细玩家指南](learning/游戏玩法完整指南-v0.11.0.md) · [系统原理与调用](design/工程收敛与统一HUD-v0.11.0.md)。[本期安装包](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.11.0)；下方旧版资料为历史参考。

**历史版本v0.9.0：终幕觉醒**：[终幕与声画设计、函数用法及研究来源](design/章节终幕与声画设计-v0.9.0.md)。[版本日志与云端核验](releases/v0.9.0.md) · [安装包](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.9.0)。

# 项目文档入口

## 先选你要找的内容

- **断灯城门停工交接**：[首章 A 审阅、实际资源缓存与 B 动作草稿索引](development/first-watch-handoff.md)。

- **当前开发**：v0.12.0 是候选版。看[实时实施表](plans/v0.12.0-v3实施与实时验收表.md)和[候选版说明](releases/v0.12.0.md)；不要把历史截图当成本轮验证。
- **当前发布**：v0.11.0 的安装包、玩法与发布证据从[当前版本](CURRENT_VERSION.md)进入。
- **截图证据**：先看历史[战场 1080p](readability-1920-v0.11.0.png)或[候选版诊断面板](debug-diagnostics-v0.12.0.png)，更多截图按对应版本的验收记录查找。旧链接和文件路径保持不变。
- **工程结构**：`scripts/`、`data/`、`scenes/`、`shaders/` 和已采用的 `assets/` 是游戏源码；`tests/`、`tools/` 是开发工具。文档证据和未采用的候选原图只供查阅，不需要 Godot 导入，也不进入游戏包。


**历史补丁v0.8.1**：[版本日志](releases/v0.8.1.md)。v0.8.0完整篇章设计与手册继续适用于本补丁，网页已正式分类全部文档，未登记为0篇。

**历史基线：v0.8.1 游玩指引与体验修正**。优先阅读[完整篇章函数手册](code/完整篇章函数手册-v0.8.0.md)、[开发实践](learning/12-完整篇章系统与开发实践.md)和[已发布验收记录](releases/v0.8.1.md)；[安装包下载](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.8.1)。下方v0.7/v0.6为历史参考。

**历史基线：v0.7.0 交织构筑开发预发布**。原讨论包完整归档；本期执行范围与未完成项见[执行映射](development/讨论包执行映射-v0.7.0.md)。
[玩法说明](design/交织构筑-v0.7.0.md) · [逐函数手册](code/交织构筑函数手册-v0.7.0.md) · [实施与验收](development/v0.7.0-实施与验收.md) · [素材追踪](development/ART_BACKLOG-v0.7.0.md) · [技术验收记录](release-v0.7.0.md)。


**历史基线：v0.6.0 长夜加压** ｜ [版本说明](releases/v0.6.0.md)
｜ [本地验收记录](release-v0.6.0.md) ｜ [发布后待办与已知限制](development/v0.6.0-发布后待办.md)

**历史基线：v0.8.0 完整篇章开发预发布。** [完整实现清单](plans/v0.8.0-完整实现清单.md) · [完整篇章设计](design/完整篇章-v0.8.0.md) · [开发专题教程](learning/12-完整篇章系统与开发实践.md) · [续作记录](development/v0.8.0-续作交接.md)。版本说明、历史资料与开发中源码不能混为一谈。

## 先看这里：本地网页端

```bash
python3 tools/serve_docs.py
```

然后打开 <http://127.0.0.1:8765/>。只监听本机，不会暴露到网络。

网页端提供分类导航、全文搜索、面包屑、代码索引、函数索引、状态与版本标识，
以及**提交新设想 / 逐段评论 / 待办反馈 / 待决策**的入口。
交互数据落在 `var/docsite/`，刷新不丢，可导出备份。

**下面的 Markdown 目录仍与网页端一一对应**，两种方式都可以。

---

## 状态标签口径

本项目只用四个标签描述功能状态，定义见 [文档维护规范](engineering/文档维护规范.md)：

| 标签 | 含义 |
| --- | --- |
| **已实现并验证** | 代码在，且有断言或人工证据 |
| **已实现但未验证** | 代码在，但没有可复算的验证 |
| **设计中** | 有方案与取舍，代码里还没有 |
| **待决定** | 需要拍板，尚无人决定 |

测试绿灯只证明**机制通过**，不等于平衡完成或可发布。
资料与模型输出**不能**直接证明本项目好玩或平衡。

---

## 十二个分类

### 🚀 快速入门

- [项目说明（README）](../README.md) ｜ [创意与迭代工作台](../创意与迭代.md)
- [Godot 制作教程](../Godot游戏制作教程.md)
- [01 打开工程与第一局](learning/01-打开工程与第一局.md) ｜ [02 目录与主场景节点树](learning/02-目录与主场景节点树.md)

### 🎮 游戏设计

- [玩法设计](design/玩法设计.md) ｜ [关卡设计](design/关卡设计.md) ｜ [纵深玩法](design/纵深玩法.md)
- [UI 与过场](design/UI与过场.md) ｜ [对话与新手说明](design/对话与新手说明.md)
- [动画与特效](design/动画与特效.md) ｜ [成就系统](design/成就系统.md)
- [总体设计](design/总体设计.md)（内容停留在 v0.1，作历史基线保留）

### 📖 剧情与关卡

- [剧情设计](design/剧情设计.md) ｜ [剧情与关卡](design/剧情与关卡.md)
- [章节幕结构](design/章节幕结构.md) ｜ [章节节奏表](design/章节节奏表.md)（自动生成）
- [剧情与关卡研究](research/剧情与关卡研究.md)

### ⚔️ 角色与敌人

- [人物玩法与道具](design/人物玩法与道具.md) ｜ [怪物与攻击](design/怪物与攻击.md)
- [弹道与难度](design/弹道与难度.md)
- 教程：[05 角色与敌人](learning/05-角色与敌人.md) ｜ [06 战斗系统](learning/06-战斗系统.md) ｜ [10 技能道具与升级](learning/10-技能道具与升级.md)

### 📊 数值与难度

- [难度曲线](design/难度曲线.md) ｜ [难度曲线数据表](design/难度曲线数据表.md)（自动生成）
- [难度观测报告](generated/difficulty-report.md)（自动生成） ｜ [难度设计](design/难度设计.md)
- [伤害与等级升级](design/伤害与等级升级.md) ｜ [高伤害构筑与敌人存活时间](design/高伤害构筑与敌人存活时间.md)
- [伤害系统](design/伤害系统.md)（提案，尚未实现） ｜ [等级设计](design/等级设计.md) ｜ [数值测算表](design/数值测算表.md)（自动生成）
- [难度与节奏研究](research/难度与节奏研究.md) ｜ [肉鸽爽感与后期怪潮研究](research/肉鸽爽感与后期怪潮研究.md)

### 🏗️ 系统架构

- [架构与算法](engineering/架构与算法.md) ｜ [开发流程](engineering/开发流程.md)
- [文档维护规范](engineering/文档维护规范.md) ｜ [开发规则 AGENTS.md](../AGENTS.md)

### 🔍 代码学习

- **[中文代码手册](code/README.md)**（从当前源码生成，权威）
  ｜ [总览](code/README.md) ｜ [main.gd](code/scripts-main.md) ｜ [系统层](code/scripts-systems.md)
  ｜ [界面层](code/scripts-ui.md) ｜ [角色与敌人](code/scripts-actors.md) ｜ [测试与工具](code/tests-and-tools.md)
  ｜ [函数索引](code/函数索引/README.md)
- 循序渐进教程：[总览](learning/README.md) ｜ [03 GDScript 语法](learning/03-GDScript语法与工程入口.md)
  ｜ [04 输入与帧循环](learning/04-输入与帧循环.md) ｜ [07 关卡导演与刷怪](learning/07-关卡导演与刷怪.md)
  ｜ [08 难度与曲线](learning/08-难度与曲线.md) ｜ [09 地图与场地](learning/09-地图与场地.md)
  ｜ [11 剧情章节与结局](learning/11-剧情章节与结局.md)
- [全函数索引](learning/全函数索引/README.md)（v0.6.0 期间手写，**已确认漂移**，仅作历史）

### 🎨 素材与音频

- [图片素材提示词](../图片素材提示词.md) ｜ [美术 Backlog](art/ART_BACKLOG.md)
- [音效与音乐](design/音效与音乐.md) ｜ [第三方声明](../THIRD_PARTY_NOTICES.md)

### 🧪 测试

- [测试与试玩记录](qa/测试与试玩.md) ｜ [发布门槛差距分析](development/RELEASE_GATE_GAPS.md)

### 📦 构建发布

- [导出与分发](engineering/导出与分发.md)
- 各版本本地验收记录：[v0.6.0](release-v0.6.0.md) ｜ [v0.5.0](release-v0.5.0.md)
  ｜ [v0.4.0](release-v0.4.0.md) ｜ [v0.3.0](release-v0.3.0.md)
  ｜ [v0.2.1](release-v0.2.1.md) ｜ [v0.2.0](release-v0.2.0.md) ｜ [v0.1.0](release-v0.1.0.md)

### 🗂️ 版本记录

- [完整更新日志](../CHANGELOG.md)
- 逐版本发布说明：[v0.6.0](releases/v0.6.0.md) ｜ [v0.5.0](releases/v0.5.0.md)
  ｜ [v0.4.0](releases/v0.4.0.md) ｜ [v0.3.0](releases/v0.3.0.md)
  ｜ [v0.2.1](releases/v0.2.1.md) ｜ [v0.2.0](releases/v0.2.0.md)

### 🧭 未来计划

- [v0.6.0 发布后待办与已知限制](development/v0.6.0-发布后待办.md)
- [v0.6.0 后续开发计划](plans/v0.6.0-后续开发计划.md)
- [创意与迭代工作台](../创意与迭代.md) ｜ [自治开发实时状态](development/AUTONOMOUS_STATUS.md)

### 📚 其他研究

- [专业资料与证据](research/资料与证据.md) ｜ [叙事与界面研究](research/叙事与界面研究.md)
  ｜ [DeepSeek 综合研究](research/DeepSeek综合研究.md)

---

## 文档分层说明

| 目录 | 放什么 |
| --- | --- |
| `design/` | 规则与取舍：**最终规则**写在这里 |
| `research/` | 外部资料与来源分级，区分"来源理念"与"原创判断" |
| `learning/` | 从零读代码的教程 |
| `code/` | **自动生成**的中文代码手册（不要手改） |
| `engineering/` | 架构、开发流程、文档维护规范 |
| `development/` | 实时状态、发布门槛、发布后待办 |
| `qa/` | 测试与试玩的记录 |
| `art/` | 持续维护的美术 Backlog |
| `generated/` | 自动生成的报告（不要手改） |
| `releases/` | 面向玩家的版本说明 |
| 根级 `release-v*.md` | 面向开发的本地验收台账 |

- [版本编号规则：巨大更新 / 功能更新 / Bug修复](development/版本编号规则.md)

<!-- generated by tools/rebuild_docs_index.py -->
## 自动分类索引（v0.12.0开发中）

### 快速入门

- [v0.12.0 玩法指南](learning/游戏玩法完整指南-v0.12.0.md)
- [v0.11.0 玩家界面指南](learning/游戏玩法完整指南-v0.11.0.md)
- [玩家完整玩法指南 · v0.10.0](learning/游戏玩法完整指南-v0.10.0.md)
- [项目说明（README）](../README.md)
- [文档总入口（Markdown）](README.md)
- [创意与迭代工作台](../创意与迭代.md)
- [Godot 制作教程](../Godot游戏制作教程.md)
- [打开工程与第一局](learning/01-打开工程与第一局.md)
- [目录与主场景节点树](learning/02-目录与主场景节点树.md)
- [工程身份与唯一开发根](../PROJECT_IDENTITY.md)
- [当前发布与开发版本](CURRENT_VERSION.md)
- [v0.11.0 专项实时任务表](plans/v0.11.0-工程收敛与UI重构实时任务表.md)
- [v0.11.0 专项完整原始需求](plans/v0.11.0-专项原始需求.md)
- [v0.10.0 版本日志与统一验收](releases/v0.10.0.md)
- [v0.10.0 系统原理与调用手册](design/战场可读性与开发工具-v0.10.0.md)
- [v0.10.0 真实反馈实施清单](plans/v0.10.0-真实游玩反馈实现清单.md)
- [v0.10.0 最终集中验收](development/validation/v0.10.0-final-acceptance.md)
- [v0.9.0 终幕觉醒](releases/v0.9.0.md)
- [v0.9.0 章节终幕与声画设计](design/章节终幕与声画设计-v0.9.0.md)
- [v0.8.1 游玩指引与体验修正](releases/v0.8.1.md)
- [v0.8.0 完整篇章更新日志](releases/v0.8.0.md)
- [v0.8.0 发布与验收](release-v0.8.0.md)
- [完整篇章逐函数手册](code/完整篇章函数手册-v0.8.0.md)
- [全工程逐函数索引](code/README.md)
- [完整篇章开发实践](learning/12-完整篇章系统与开发实践.md)
- [完整篇章系统设计](design/完整篇章-v0.8.0.md)
- [v0.7.0 交织构筑](releases/v0.7.0.md)
- [v0.7.0 技术验收](release-v0.7.0.md)
- [讨论包执行映射](development/讨论包执行映射-v0.7.0.md)
- [交织构筑玩法与数值](design/交织构筑-v0.7.0.md)
- [交织构筑逐函数手册](code/交织构筑函数手册-v0.7.0.md)
- [v0.6.0 发布说明](releases/v0.6.0.md)
- [v0.6.0 本地验收记录](release-v0.6.0.md)
- [更新日志](../CHANGELOG.md)

### 游戏设计

- [稳定性与持续音乐v0.12.0](design/稳定性与持续音乐-v0.12.0.md)
- [v0.11.0 工程与HUD函数手册](design/工程收敛与统一HUD-v0.11.0.md)
- [v0.8.0 完整篇章设计](design/完整篇章-v0.8.0.md)
- [总体设计](design/总体设计.md)
- [玩法设计](design/玩法设计.md)
- [关卡设计](design/关卡设计.md)
- [纵深玩法](design/纵深玩法.md)
- [UI 与过场](design/UI与过场.md)
- [对话与新手说明](design/对话与新手说明.md)
- [动画与特效](design/动画与特效.md)
- [成就系统](design/成就系统.md)
- [地图设计](design/地图设计.md)
- [专业资料与证据](research/资料与证据.md)
- [叙事与界面研究](research/叙事与界面研究.md)
- [DeepSeek 综合研究](research/DeepSeek综合研究.md)
- [00 README](design/source/阶段性总包-20260930/00_README.md)
- [01 阶段性总诊断](design/source/阶段性总包-20260930/01_阶段性总诊断.md)
- [02 核心玩法与战斗循环](design/source/阶段性总包-20260930/02_核心玩法与战斗循环.md)
- [03 爽感 留存 用户粘性设计](design/source/阶段性总包-20260930/03_爽感_留存_用户粘性设计.md)
- [04 背包 装备 道具 构筑体系](design/source/阶段性总包-20260930/04_背包_装备_道具_构筑体系.md)
- [05 章节 地图 任务 特殊关卡](design/source/阶段性总包-20260930/05_章节_地图_任务_特殊关卡.md)
- [06 剧情 世界观 因果系统](design/source/阶段性总包-20260930/06_剧情_世界观_因果系统.md)
- [07 敌人 Boss 遭遇 难度系统](design/source/阶段性总包-20260930/07_敌人_Boss_遭遇_难度系统.md)
- [08 HUD UI 信息架构](design/source/阶段性总包-20260930/08_HUD_UI_信息架构.md)
- [09 美术资产系统与视觉验收](design/source/阶段性总包-20260930/09_美术资产系统与视觉验收.md)
- [10 音频 音乐 战斗反馈](design/source/阶段性总包-20260930/10_音频_音乐_战斗反馈.md)
- [11 新手引导 解锁节奏 图鉴](design/source/阶段性总包-20260930/11_新手引导_解锁节奏_图鉴.md)
- [12 内测与朋友反馈整合](design/source/阶段性总包-20260930/12_内测与朋友反馈整合.md)
- [13 竞品机制启发与边界](design/source/阶段性总包-20260930/13_竞品机制启发与边界.md)
- [14 阶段性深度验证方案](design/source/阶段性总包-20260930/14_阶段性深度验证方案.md)
- [15 完整Claude 自动开发提示词系统](design/source/阶段性总包-20260930/15_完整Claude_自动开发提示词系统.md)
- [16 开发工作标准 自主循环 报告制度](design/source/阶段性总包-20260930/16_开发工作标准_自主循环_报告制度.md)
- [17 系统级验收标准](design/source/阶段性总包-20260930/17_系统级验收标准.md)
- [18 最终集中验收标准](design/source/阶段性总包-20260930/18_最终集中验收标准.md)
- [19 阶段报告与最终验收报告模板](design/source/阶段性总包-20260930/19_阶段报告与最终验收报告模板.md)
- [20 美术提示词与资产生产规范](design/source/阶段性总包-20260930/20_美术提示词与资产生产规范.md)
- [21 历史商业化讨论补充](design/source/阶段性总包-20260930/21_历史商业化讨论补充.md)

### 剧情与关卡

- [剧情设计](design/剧情设计.md)
- [剧情章节与结局（教程）](learning/11-剧情章节与结局.md)
- [剧情与关卡](design/剧情与关卡.md)
- [章节幕结构](design/章节幕结构.md)
- [章节节奏表](design/章节节奏表.md)
- [关卡导演与刷怪（教程）](learning/07-关卡导演与刷怪.md)
- [剧情与关卡研究](research/剧情与关卡研究.md)

### 角色与敌人

- [人物玩法与道具](design/人物玩法与道具.md)
- [角色与敌人（教程）](learning/05-角色与敌人.md)
- [技能道具与升级（教程）](learning/10-技能道具与升级.md)
- [怪物与攻击](design/怪物与攻击.md)
- [战斗系统（教程）](learning/06-战斗系统.md)
- [弹道与难度](design/弹道与难度.md)

### 数值与难度

- [难度曲线](design/难度曲线.md)
- [难度曲线数据表](design/难度曲线数据表.md)
- [难度观测报告](generated/difficulty-report.md)
- [难度设计](design/难度设计.md)
- [难度与曲线（教程）](learning/08-难度与曲线.md)
- [伤害与等级升级](design/伤害与等级升级.md)
- [高伤害构筑与敌人存活时间](design/高伤害构筑与敌人存活时间.md)
- [伤害系统](design/伤害系统.md)
- [等级设计](design/等级设计.md)
- [数值测算表](design/数值测算表.md)
- [难度与节奏研究](research/难度与节奏研究.md)
- [肉鸽爽感与后期怪潮研究](research/肉鸽爽感与后期怪潮研究.md)

### 系统架构

- [架构总览](architecture/README.md)
- [战斗系统](architecture/战斗系统.md)
- [角色与敌人](architecture/角色与敌人.md)
- [关卡与刷怪](architecture/关卡与刷怪.md)
- [难度曲线](architecture/难度曲线.md)
- [剧情与存档](architecture/剧情与存档.md)
- [场地对象](architecture/场地对象.md)
- [地图与地形](architecture/地图与地形.md)
- [道具与成长](architecture/道具与成长.md)
- [界面层](architecture/界面层.md)
- [音频](architecture/音频.md)
- [架构与算法](engineering/架构与算法.md)
- [开发流程](engineering/开发流程.md)
- [开发规则（AGENTS.md）](../AGENTS.md)
- [文档维护规范](engineering/文档维护规范.md)

### 代码学习

- [v0.8.0 完整篇章函数手册](code/完整篇章函数手册-v0.8.0.md)
- [教程总览](learning/README.md)
- [GDScript 语法与工程入口](learning/03-GDScript语法与工程入口.md)
- [输入与帧循环](learning/04-输入与帧循环.md)
- [地图与场地](learning/09-地图与场地.md)
- [代码手册总览](code/README.md)
- [主控制器 main.gd](code/scripts-main.md)
- [系统层 systems/](code/scripts-systems.md)
- [界面层 ui/](code/scripts-ui.md)
- [角色与敌人 actors/](code/scripts-actors.md)
- [测试与工具](code/tests-and-tools.md)
- [函数索引总览](code/函数索引/README.md)
- [历史索引说明](learning/全函数索引/README.md)
- [卷 1 · main.gd](learning/全函数索引/01-main.md)
- [卷 2 · 角色与敌人](learning/全函数索引/02-actors.md)
- [卷 3 · 战斗与关卡](learning/全函数索引/03-systems-战斗与关卡.md)
- [卷 4 · 数据与流程](learning/全函数索引/04-systems-数据与流程.md)
- [卷 5 · 界面](learning/全函数索引/05-ui.md)
- [卷 6 · 测试](learning/全函数索引/06-tests.md)
- [卷 7 · 工具](learning/全函数索引/07-tools.md)
- [卷 8 · 增量函数](learning/全函数索引/08-增量函数.md)

### 素材与音频

- [v0.8.0 原图、动画与音频清单](development/ART_BACKLOG-v0.8.0.md)
- [v0.7.0 历史素材清单](development/ART_BACKLOG-v0.7.0.md)
- [图片素材提示词](../图片素材提示词.md)
- [美术 Backlog](art/ART_BACKLOG.md)
- [素材放置入口](../assets/generated/README.md)
- [立绘目录说明](../assets/generated/portraits/README.md)
- [动画帧图说明](../assets/generated/animations/README.md)
- [音效与音乐](design/音效与音乐.md)
- [第三方声明](../THIRD_PARTY_NOTICES.md)

### 测试

- [v0.12.0 最终集中验收](development/validation/v0.12.0-final-acceptance.md)
- [v0.12.0 v3实时表](plans/v0.12.0-v3实施与实时验收表.md)
- [v3完整原始清单](plans/v0.12.0-v3原始需求.md)
- [v0.11.0 最终验收](development/validation/v0.11.0-final-acceptance.md)
- [v0.8.0 发布验收记录](release-v0.8.0.md)
- [v0.7.0 实施与验收](development/v0.7.0-实施与验收.md)
- [测试与试玩记录](qa/测试与试玩.md)
- [测试与试玩（教程视角）](learning/README.md)
- [文档整理验收记录](development/2026-09-29-文档整理验收记录.md)
- [发布门槛差距分析](development/RELEASE_GATE_GAPS.md)

### 构建发布

- [v0.12.0 更新说明](releases/v0.12.0.md)
- [v0.11.0 更新说明](releases/v0.11.0.md)
- [工程收敛历史资料](archive/README.md)
- [v0.8.0 完整篇章更新说明](releases/v0.8.0.md)
- [v0.8.0 发布验收](release-v0.8.0.md)
- [v0.7.0 历史更新说明](releases/v0.7.0.md)
- [导出与分发](engineering/导出与分发.md)
- [v0.6.0](release-v0.6.0.md)
- [v0.5.0](release-v0.5.0.md)
- [v0.4.0](release-v0.4.0.md)
- [v0.3.0](release-v0.3.0.md)
- [v0.2.1](release-v0.2.1.md)
- [v0.2.0](release-v0.2.0.md)
- [v0.1.0](release-v0.1.0.md)

### 版本记录

- [v0.8.0 完整篇章更新说明](releases/v0.8.0.md)
- [v0.8.0 发布验收](release-v0.8.0.md)
- [v0.7.0 历史更新说明](releases/v0.7.0.md)
- [v0.6.0 · 长夜加压](releases/v0.6.0.md)
- [v0.5.0 · 长夜分段](releases/v0.5.0.md)
- [v0.4.0 · 灯下同行](releases/v0.4.0.md)
- [v0.3.0 · 长夜纪事](releases/v0.3.0.md)
- [v0.2.1 · 余光](releases/v0.2.1.md)
- [v0.2.0 · 长夜与归人](releases/v0.2.0.md)
- [完整更新日志](../CHANGELOG.md)

### 未来计划

- [玩家意见与修正记录](development/玩家意见与修正记录.md)
- [v0.8.0 完整实现清单](plans/v0.8.0-完整实现清单.md)
- [v0.8.0 续作与完成记录](development/v0.8.0-续作交接.md)
- [版本编号规则](development/版本编号规则.md)
- [v0.6.0 发布后待办与已知限制](development/v0.6.0-发布后待办.md)
- [v0.6.0 后续开发计划](plans/v0.6.0-后续开发计划.md)
- [创意与迭代工作台](../创意与迭代.md)
- [自治开发实时状态](development/AUTONOMOUS_STATUS.md)
