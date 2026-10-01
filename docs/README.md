**已发布v0.9.0：终幕觉醒**：[终幕与声画设计、函数用法及研究来源](design/章节终幕与声画设计-v0.9.0.md)。[版本日志与云端核验](releases/v0.9.0.md) · [安装包](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.9.0)。

# 项目文档入口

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
