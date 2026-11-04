"""文档分类与导航。

任务书要求十二个分类：快速入门、游戏设计、剧情与关卡、角色与敌人、数值与难度、
系统架构、代码学习、素材与音频、测试、构建发布、版本记录、未来计划。

这里把每个分类的**顺序、分组、条目、一句话说明、文档种类与状态**都显式写死，
而不是从目录结构猜——目录结构解释不了"验收记录 vs 发布说明"这种同版本两份的分工。

两条安全网：
  · 任何存在于仓库但没有在这里登记过的 .md，会落进"未登记"分组并显著标出，
    因此重组导航不会悄悄让某篇文档消失。
  · 指向不存在文件的条目会被 app 启动时的自检剔除并告警，不产生死链。
"""

from __future__ import annotations

from dataclasses import dataclass, field


@dataclass
class Entry:
    """导航中的一个文档条目。"""
    title: str
    path: str
    desc: str = ""
    kind: str = "guide"          # guide/design/record/reference/generated/plan/research
    status: str = ""             # 四态标签之一；留空表示这是记录类文档，不适用
    version: str = ""            # 版本标识，如 v0.6.0
    note: str = ""               # 需要提醒的话（过时、待复核等）


@dataclass
class Section:
    title: str
    entries: list[Entry] = field(default_factory=list)


@dataclass
class Category:
    key: str
    title: str
    icon: str
    desc: str
    sections: list[Section] = field(default_factory=list)

    def all_entries(self) -> list[Entry]:
        return [entry for section in self.sections for entry in section.entries]


# 文档种类的中文名与配色键。
KIND_LABELS: dict[str, str] = {
    "guide": "指南",
    "design": "设计",
    "record": "记录",
    "reference": "参考",
    "generated": "自动生成",
    "plan": "计划",
    "research": "研究",
}


def _e(title: str, path: str, desc: str = "", kind: str = "guide",
       status: str = "", version: str = "", note: str = "") -> Entry:
    return Entry(title, path, desc, kind, status, version, note)


CATEGORIES: list[Category] = [
    Category("start", "快速入门", "🚀", "第一次打开项目、跑起来、看懂它是怎么组织的。", [
        Section("从这里开始", [
            _e("玩家完整玩法指南 · v0.10.0", "docs/learning/游戏玩法完整指南-v0.10.0.md", "从选角色到目标、双武器、灯具、冷却、首领与剧情的完整中文教程。", "guide", version="v0.10.0", note="本轮发布状态与验证边界见版本日志"),
            _e("项目说明（README）", "README.md", "项目定位、当前版本、如何运行与构建。", "guide"),
            _e("文档总入口（Markdown）", "docs/README.md", "全部分类的手写索引，与本站导航一一对应。", "guide"),
            _e("创意与迭代工作台", "创意与迭代.md", "唯一的创意入口：每一轮的目标、取舍、证据与验证状态。", "record"),
            _e("Godot 制作教程", "Godot游戏制作教程.md", "面向零基础的 Godot 4 操作教程。", "guide"),
            _e("打开工程与第一局", "docs/learning/01-打开工程与第一局.md", "导入工程、看到画面、打完第一局。", "guide"),
            _e("目录与主场景节点树", "docs/learning/02-目录与主场景节点树.md", "找到场景、脚本和数据的归属。", "guide"),
        ]),
        Section("当前版本", [
            _e("工程身份与唯一开发根", "PROJECT_IDENTITY.md", "编辑器、终端、AI、Git统一工程。", "reference"),
            _e("当前发布与开发版本", "docs/CURRENT_VERSION.md", "已发布v0.11.0；开发目标v0.12.0，唯一开发根Emberwatch。", "record"),
            _e("v0.11.0 专项实时任务表", "docs/plans/v0.11.0-工程收敛与UI重构实时任务表.md", "逐项实现后集中验收；进度持续更新。", "plan", version="v0.11.0"),
            _e("v0.11.0 专项完整原始需求", "docs/plans/v0.11.0-专项原始需求.md", "工程收敛、Release预检、HUD重构与完整验收指标。", "reference", version="v0.11.0"),
            _e("v0.10.0 版本日志与统一验收", "docs/releases/v0.10.0.md", "本期功能、数据清零、原生包及云端发布结果。", "record", version="v0.10.0"),
            _e("v0.10.0 系统原理与调用手册", "docs/design/战场可读性与开发工具-v0.10.0.md", "数据基线、连招、调试、音乐、输入与性能的实际实现。", "reference", version="v0.10.0"),
            _e("v0.10.0 真实反馈实施清单", "docs/plans/v0.10.0-真实游玩反馈实现清单.md", "用户原始指标、实现状态与最终验收。", "record", version="v0.10.0"),
            _e("v0.10.0 最终集中验收", "docs/development/validation/v0.10.0-final-acceptance.md", "35套件、真实渲染、1800秒音乐、原生包与发布证据。", "record", version="v0.10.0"),
        ]),
        Section("历史版本与既有手册", [
            _e("v0.9.0 终幕觉醒", "docs/releases/v0.9.0.md", "章节三阶段首领、音乐、风险奖励与验收范围。", "record", version="v0.9.0"),
            _e("v0.9.0 章节终幕与声画设计", "docs/design/章节终幕与声画设计-v0.9.0.md", "三阶段生命池、音乐授权、玩法取舍与逐函数说明。", "design", version="v0.9.0"),
            _e("v0.8.1 游玩指引与体验修正", "docs/releases/v0.8.1.md", "历史补丁：玩法指引、拖拽行囊、场景分层、小怪血量与发布验收。", "record", version="v0.8.1"),
            _e("v0.8.0 完整篇章更新日志", "docs/releases/v0.8.0.md", "历史功能、操作及下载。", "record", version="v0.8.0"),
            _e("v0.8.0 发布与验收", "docs/release-v0.8.0.md", "安装包、源码、附件哈希与验证范围。", "record", version="v0.8.0"),
            _e("完整篇章逐函数手册", "docs/code/完整篇章函数手册-v0.8.0.md", "v0.8新增函数、调用链、参数和原理。", "reference", version="v0.8.0"),
            _e("全工程逐函数索引", "docs/code/README.md", "全部源码、函数索引与调用方式。", "reference"),
            _e("完整篇章开发实践", "docs/learning/12-完整篇章系统与开发实践.md", "既有地图、首领、存档、物品和导出教程。", "guide", version="v0.8.0"),
            _e("完整篇章系统设计", "docs/design/完整篇章-v0.8.0.md", "v0.8机制、算法与数据规则。", "design", version="v0.8.0"),
        ]),
        Section("历史版本", [
            _e("v0.7.0 交织构筑", "docs/releases/v0.7.0.md", "开发预发布：双武器与剧情后果。", "record", version="v0.7.0"),
            _e("v0.7.0 技术验收", "docs/release-v0.7.0.md", "运行证据与真人验证边界。", "record", version="v0.7.0"),
            _e("讨论包执行映射", "docs/development/讨论包执行映射-v0.7.0.md", "22篇讨论原稿的本期成果与后续项。", "plan", version="v0.7.0"),
            _e("交织构筑玩法与数值", "docs/design/交织构筑-v0.7.0.md", "实际规则、参数、边界。", "design", version="v0.7.0"),
            _e("交织构筑逐函数手册", "docs/code/交织构筑函数手册-v0.7.0.md", "每个新函数的参数、原理、入口、状态与副作用。", "reference", version="v0.7.0"),
            _e("v0.6.0 发布说明", "docs/releases/v0.6.0.md", "难度曲线、纵深玩法、教程体系与逐章关卡特色。", "record", version="v0.6.0"),
            _e("v0.6.0 本地验收记录", "docs/release-v0.6.0.md", "隔离套件、截图清单与未验证边界。", "record", version="v0.6.0"),
            _e("更新日志", "CHANGELOG.md", "逐版本变更流水。", "record"),
        ]),
    ]),

    Category("design", "游戏设计", "🎮", "体验目标、玩法循环、界面与过场的规则。", [
        Section("总览", [
            _e("总体设计", "docs/design/总体设计.md", "最初的体验目标、边界与迭代路线。", "design",
               note="内容停留在 v0.1（当时只有岚可玩），作为历史基线保留，现状请看玩法设计。"),
            _e("玩法设计", "docs/design/玩法设计.md", "长夜纪事与旧模式的入口、循环、重开语义。", "design",
               status="verified"),
            _e("关卡设计", "docs/design/关卡设计.md", "四种目标（生存/肃清/守灯/决斗）、章节事件、抉择如何改变战场。", "design"),
            _e("纵深玩法", "docs/design/纵深玩法.md", "恢复预算、余烬祭坛、祭司护佑、灯链共鸣、灰潮涌潮的规则、例子与失败原因。", "design",
               status="verified", version="v0.6.0"),
        ]),
        Section("界面与表达", [
            _e("UI 与过场", "docs/design/UI与过场.md", "界面层级、配色字号、对话/章节卡/章节图/成就页规范。", "design",
               status="verified"),
            _e("对话与新手说明", "docs/design/对话与新手说明.md", "对话槽位版式与新手说明的图文机制。", "design", version="v0.5.0"),
            _e("动画与特效", "docs/design/动画与特效.md", "动作层、逐帧接入、特效层级、低生命与视野外反馈。", "design"),
            _e("成就系统", "docs/design/成就系统.md", "54 项分类成就、事件上下文、剧透规则、防刷约定。", "design",
               status="verified"),
            _e("地图设计", "docs/design/地图设计.md", "三幕差异、机关、种子布局与连通性提案。", "design",
               note="提案性质；已实现的部分见纵深玩法与地图与地形。"),
        ]),
        Section("相关研究", [
            _e("专业资料与证据", "docs/research/资料与证据.md", "原始资料链接、阅读范围与采纳方式。", "research"),
            _e("叙事与界面研究", "docs/research/叙事与界面研究.md", "storylet、分支模式、对比度、动效可关闭。", "research", version="v0.3"),
            _e("DeepSeek 综合研究", "docs/research/DeepSeek综合研究.md", "模型给出的数值、玩法、成就、资产与总审核草案。", "research",
               note="由模型生成且未读仓库，属提案性质，不能当作现状。"),
        ]),
    ]),

    Category("story", "剧情与关卡", "📖", "三条路线、21 章、旗标与九种结局，以及每章的场地理由。", [
        Section("剧情", [
            _e("剧情设计", "docs/design/剧情设计.md", "主题人物、数据结构、旗标/关系/效果、九种结局条件与校验。", "design",
               status="verified"),
            _e("剧情章节与结局（教程）", "docs/learning/11-剧情章节与结局.md", "从代码追旗标、选项与结局。", "guide"),
        ]),
        Section("关卡与节奏", [
            _e("剧情与关卡", "docs/design/剧情与关卡.md", "21 章的签名场地、落焰递增与逐章「为什么是这张图」。", "design",
               status="verified", version="v0.6.0"),
            _e("章节幕结构", "docs/design/章节幕结构.md", "一章 = 6 幕的结构与查因。", "design", version="v0.5.0"),
            _e("章节节奏表", "docs/design/章节节奏表.md", "21 章时长预测表，由节奏报告工具生成。", "generated", version="v0.5.0"),
            _e("关卡导演与刷怪（教程）", "docs/learning/07-关卡导演与刷怪.md", "读懂阶段、预算与出生条件。", "guide"),
        ]),
        Section("相关研究", [
            _e("剧情与关卡研究", "docs/research/剧情与关卡研究.md", "分支叙事、章节节奏、关卡与叙事对齐的公开来源。", "research", version="v0.6.0"),
        ]),
    ]),

    Category("actors", "角色与敌人", "⚔️", "三位守夜人的资源循环，九种敌人与攻击状态机。", [
        Section("角色", [
            _e("人物玩法与道具", "docs/design/人物玩法与道具.md", "三角色、三玩法、遗物、补给、行商。", "design", status="verified"),
            _e("角色与敌人（教程）", "docs/learning/05-角色与敌人.md", "分清公共 Actor 与具体行为。", "guide"),
            _e("技能道具与升级（教程）", "docs/learning/10-技能道具与升级.md", "追踪构筑变化及其边界。", "guide"),
        ]),
        Section("敌人", [
            _e("怪物与攻击", "docs/design/怪物与攻击.md", "敌人角色定位、状态机、反制与攻击调度。", "design"),
            _e("战斗系统（教程）", "docs/learning/06-战斗系统.md", "追踪开火、命中、伤害与死亡。", "guide"),
            _e("弹道与难度", "docs/design/弹道与难度.md", "自动追踪、鼠标制导、波形回旋反弹与视野。", "design",
               note="v0.2 时代口径；难度部分已被难度曲线取代。"),
        ]),
    ]),

    Category("balance", "数值与难度", "📊", "伤害、经验、TTK 与三档难度的可复算口径。", [
        Section("难度", [
            _e("难度曲线", "docs/design/难度曲线.md", "v0.5 为何没有难度增长的查因、三层曲线模型与公平护栏。", "design",
               status="verified", version="v0.6.0"),
            _e("难度曲线数据表", "docs/design/难度曲线数据表.md", "由 difficulty_report.py 复算，与测试同数据同公式。", "generated",
               version="v0.6.0"),
            _e("难度观测报告", "docs/generated/difficulty-report.md", "机器人跑测的实测输出。", "generated", version="v0.6.0"),
            _e("难度设计", "docs/design/难度设计.md", "三档倍率、压力预算、公平性与试玩方案。", "design",
               note="v0.2 时代口径，倍率表已并入难度曲线数据表。"),
            _e("难度与曲线（教程）", "docs/learning/08-难度与曲线.md", "修改 JSON 并核对曲线。", "guide"),
        ]),
        Section("伤害与成长", [
            _e("伤害与等级升级", "docs/design/伤害与等级升级.md", "DPS、TTK、经验曲线、祝福与构筑。", "design"),
            _e("高伤害构筑与敌人存活时间", "docs/design/高伤害构筑与敌人存活时间.md", "Lv71 压力复测与后期平衡阻断。", "design",
               status="implemented", version="v0.6.0"),
            _e("伤害系统", "docs/design/伤害系统.md", "DeepSeek 伤害管线提案与现版公式冲突。", "design",
               note="提案，尚未实现；不能当作当前游戏行为。"),
            _e("等级设计", "docs/design/等级设计.md", "经验曲线、词条候选、局内外分离提案。", "design",
               note="前半是早期草案，部分公式并非当前实现。"),
            _e("数值测算表", "docs/design/数值测算表.md", "各幕 HP、命中数与理想 TTK 的静态测算。", "generated"),
        ]),
        Section("相关研究", [
            _e("难度与节奏研究", "docs/research/难度与节奏研究.md", "难度曲线形状、DDA 争议、反应时间与恢复经济。", "research", version="v0.6.0"),
            _e("肉鸽爽感与后期怪潮研究", "docs/research/肉鸽爽感与后期怪潮研究.md", "后期刷怪爽感的来源与假设。", "research", version="v0.6.0"),
        ]),
    ]),

    Category("architecture", "系统架构", "🏗️", "继承、系统边界、算法与协作流程。", [
        Section("系统架构文档", [
            _e("架构总览", "docs/architecture/README.md",
               "分层、装配顺序、一帧数据流与跨系统硬约定。", "design"),
            _e("战斗系统", "docs/architecture/战斗系统.md",
               "弹丸生命周期、命中判定、伤害结算与预警三类语法。", "design"),
            _e("角色与敌人", "docs/architecture/角色与敌人.md",
               "ActorBase 继承链、各敌人行为与角色资源循环。", "design"),
            _e("关卡与刷怪", "docs/architecture/关卡与刷怪.md",
               "六幕推进、三道出怪闸门与度量口径。", "design"),
            _e("难度曲线", "docs/architecture/难度曲线.md",
               "三层乘法模型、五个旋钮与公平护栏。", "design"),
            _e("剧情与存档", "docs/architecture/剧情与存档.md",
               "旗标、关系、九结局判定与存档迁移。", "design"),
            _e("场地对象", "docs/architecture/场地对象.md",
               "灯芯/次灯/誓言钟/祭坛/护佑链为何不是 ActorBase。", "design"),
            _e("地图与地形", "docs/architecture/地图与地形.md",
               "三种主题、软推挤与场地实体。", "design"),
            _e("道具与成长", "docs/architecture/道具与成长.md",
               "主动道具、遗物、经验结晶与恢复预算。", "design"),
            _e("界面层", "docs/architecture/界面层.md",
               "层级顺序、遮罩恢复路径与对话四槽位。", "design"),
            _e("音频", "docs/architecture/音频.md",
               "音效池、限流、总线与难度音效库。", "design"),
        ]),
        Section("早期笔记", [
            _e("架构与算法", "docs/engineering/架构与算法.md",
               "更早的一版架构笔记，部分内容已被系统架构文档取代。", "design",
               note="保留作历史；现状请看上面的系统架构文档。"),
            _e("开发流程", "docs/engineering/开发流程.md", "单批工作范围、目录规则、提交与集成。", "design"),
            _e("开发规则（AGENTS.md）", "AGENTS.md", "本项目的硬性约束：架构边界、编码规范与验收红线。", "reference"),
        ]),
        Section("维护规范", [
            _e("文档维护规范", "docs/engineering/文档维护规范.md", "改什么要同步更新哪些文档、状态标签与证据格式。", "design"),
        ]),
    ]),

    Category("code", "代码学习", "🔍", "从零读懂代码的教程，以及从当前源码生成的代码手册与函数索引。", [
        Section("循序渐进教程", [
            _e("教程总览", "docs/learning/README.md", "11 篇教程的顺序与学完能做什么。", "guide"),
            _e("GDScript 语法与工程入口", "docs/learning/03-GDScript语法与工程入口.md", "看懂类型、信号与生命周期。", "guide"),
            _e("输入与帧循环", "docs/learning/04-输入与帧循环.md", "从按键追到模拟和画面。", "guide"),
            _e("地图与场地", "docs/learning/09-地图与场地.md", "看懂地图主题与互动对象。", "guide"),
        ]),
        Section("代码手册（从当前源码生成）", [
            _e("代码手册总览", "docs/code/README.md", "按文件与系统解释职责、依赖与数据流；每条都带 文件:行号。", "generated"),
            _e("主控制器 main.gd", "docs/code/scripts-main.md", "生命周期、状态流转与系统连接。", "generated"),
            _e("系统层 systems/", "docs/code/scripts-systems.md", "战斗、关卡、剧情、数据与流程。", "generated"),
            _e("界面层 ui/", "docs/code/scripts-ui.md", "HUD、对话、章节图、成就页与教程层。", "generated"),
            _e("角色与敌人 actors/", "docs/code/scripts-actors.md", "ActorBase 继承链与各敌人行为。", "generated"),
            _e("测试与工具", "docs/code/tests-and-tools.md", "测试套件与工具脚本的清单与函数表。", "generated"),
        ]),
        Section("函数索引（从当前源码生成）", [
            _e("函数索引总览", "docs/code/函数索引/README.md", "按文件列出全部函数及其参数、返回值、静态调用方。", "generated"),
        ]),
        Section("历史索引（v0.6.0 期间手写，保留备查）", [
            _e("历史索引说明", "docs/learning/全函数索引/README.md",
               "这套手写索引的定位、已知漂移与与生成版的分工。", "reference"),
            _e("卷 1 · main.gd", "docs/learning/全函数索引/01-main.md", "手写索引，扫描自旧工作树，可能已与代码漂移。", "reference",
               note="保留作为历史记录；请以「代码手册」中的生成版为准。"),
            _e("卷 2 · 角色与敌人", "docs/learning/全函数索引/02-actors.md", "同上。", "reference",
               note="可能已漂移，以生成版为准。"),
            _e("卷 3 · 战斗与关卡", "docs/learning/全函数索引/03-systems-战斗与关卡.md", "同上。", "reference",
               note="可能已漂移，以生成版为准。"),
            _e("卷 4 · 数据与流程", "docs/learning/全函数索引/04-systems-数据与流程.md", "同上。", "reference",
               note="可能已漂移，以生成版为准。"),
            _e("卷 5 · 界面", "docs/learning/全函数索引/05-ui.md", "同上。", "reference",
               note="可能已漂移，以生成版为准。"),
            _e("卷 6 · 测试", "docs/learning/全函数索引/06-tests.md", "同上。", "reference",
               note="可能已漂移，以生成版为准。"),
            _e("卷 7 · 工具", "docs/learning/全函数索引/07-tools.md", "同上。", "reference",
               note="可能已漂移，以生成版为准。"),
            _e("卷 8 · 增量函数", "docs/learning/全函数索引/08-增量函数.md", "v0.6.0 期间新增入口。", "reference",
               note="可能已漂移，以生成版为准。"),
        ]),
    ]),

    Category("assets", "素材与音频", "🎨", "图片、动画与音效的来源、规格与许可。", [
        Section("图片与动画", [
            _e("图片素材提示词", "图片素材提示词.md", "每张图的用途、提示词、规格与路径，含哈希。", "reference"),
            _e("美术 Backlog", "docs/art/ART_BACKLOG.md", "持续维护的美术与表现力待办，含分层色语义规范。", "plan"),
            _e("素材放置入口", "assets/generated/README.md", "生成素材的放置规则与清单入口。", "reference"),
            _e("立绘目录说明", "assets/generated/portraits/README.md", "立绘的固定文件名与缺图回退规则。", "reference"),
            _e("动画帧图说明", "assets/generated/animations/README.md", "逐帧动画的命名、尺寸与切片方式。", "reference"),
        ]),
        Section("音频", [
            _e("音效与音乐", "docs/design/音效与音乐.md", "事件覆盖、混音、许可与听感验收。", "design"),
        ]),
        Section("许可", [
            _e("第三方声明", "THIRD_PARTY_NOTICES.md", "第三方素材与代码的许可与出处。", "reference"),
        ]),
    ]),

    Category("qa", "测试", "🧪", "自动套件、隔离护栏、截图证据与未完成项。", [
        Section("测试", [
            _e("测试与试玩记录", "docs/qa/测试与试玩.md", "自动检查、视觉检查、平衡验证与未完成事项。", "record"),
            _e("测试与试玩（教程视角）", "docs/learning/README.md", "教程入口，含如何跑隔离测试。", "guide"),
        ]),
        Section("验收证据", [
            _e("文档整理验收记录", "docs/development/2026-09-29-文档整理验收记录.md",
               "本轮文档与文档站的实测结果、未完成项与限制。", "record"),
            _e("发布门槛差距分析", "docs/development/RELEASE_GATE_GAPS.md", "v1.0.0 各门槛的差距判定与证据强度。", "record"),
        ]),
    ]),

    Category("release", "构建发布", "📦", "导出、打包、分发限制与逐版本本地验收记录。", [
        Section("流程", [
            _e("导出与分发", "docs/engineering/导出与分发.md", "macOS / Windows 打包、验证与分发限制。", "design"),
        ]),
        Section("逐版本本地验收记录", [
            _e("v0.6.0", "docs/release-v0.6.0.md", "隔离套件、截图清单与未验证边界。", "record", version="v0.6.0"),
            _e("v0.5.0", "docs/release-v0.5.0.md", "隔离测试、截图证据与平台边界。", "record", version="v0.5.0"),
            _e("v0.4.0", "docs/release-v0.4.0.md", "本地验收与修复复现证据。", "record", version="v0.4.0"),
            _e("v0.3.0", "docs/release-v0.3.0.md", "415 项检查与包内容抽查。", "record", version="v0.3.0"),
            _e("v0.2.1", "docs/release-v0.2.1.md", "本地构建、附件哈希与未实测平台边界。", "record", version="v0.2.1"),
            _e("v0.2.0", "docs/release-v0.2.0.md", "预发布、附件哈希与自动验收。", "record", version="v0.2.0"),
            _e("v0.1.0", "docs/release-v0.1.0.md", "首个桌面 Demo 的下载与验证边界。", "record", version="v0.1.0"),
        ]),
    ]),

    Category("changelog", "版本记录", "🗂️", "面向玩家的版本说明，与本地验收记录配对。", [
        Section("逐版本发布说明", [
            _e("v0.6.0 · 长夜加压", "docs/releases/v0.6.0.md", "难度曲线、纵深玩法、教程体系与逐章关卡特色。", "record", version="v0.6.0"),
            _e("v0.5.0 · 长夜分段", "docs/releases/v0.5.0.md", "六幕章节、剧情对话、守灯教程与结局返回修复。", "record", version="v0.5.0"),
            _e("v0.4.0 · 灯下同行", "docs/releases/v0.4.0.md", "角色资源循环、主动道具、地图主题与守卫阶段。", "record", version="v0.4.0"),
            _e("v0.3.0 · 长夜纪事", "docs/releases/v0.3.0.md", "长夜纪事、界面重做与保留项。", "record", version="v0.3.0"),
            _e("v0.2.1 · 余光", "docs/releases/v0.2.1.md", "视野外方位提示与低生命反馈。", "record", version="v0.2.1"),
            _e("v0.2.0 · 长夜与归人", "docs/releases/v0.2.0.md", "三角色、三玩法与幕间行商。", "record", version="v0.2.0"),
            _e("完整更新日志", "CHANGELOG.md", "全部版本的变更流水。", "record"),
        ]),
    ]),

    Category("plans", "未来计划", "🧭", "已登记但尚未实现的方向、待办与优先级。", [
        Section("v0.6.0 之后", [
            _e("v0.6.0 发布后待办与已知限制", "docs/development/v0.6.0-发布后待办.md", "P0/P1 待办与明确的未验证边界。", "plan", version="v0.6.0"),
            _e("v0.6.0 后续开发计划", "docs/plans/v0.6.0-后续开发计划.md", "难度递进、玩法深度、剧情关卡与教程目标。", "plan", version="v0.6.0"),
        ]),
        Section("登记中的设想", [
            _e("创意与迭代工作台", "创意与迭代.md", "C01–C76 的想法登记、决策留痕与验证状态。", "record"),
            _e("自治开发实时状态", "docs/development/AUTONOMOUS_STATUS.md", "本轮开发的实时循环日志。", "record"),
        ]),
    ]),
]


# 当前资料显式登记；讨论原稿集中在历史来源，不混入未登记区。
for category in CATEGORIES:
    if category.key == "assets":
        category.sections.insert(0, Section("当前素材清单", [
            _e("v0.8.0 原图、动画与音频清单", "docs/development/ART_BACKLOG-v0.8.0.md", "17组原图、尺寸、哈希、接入状态和原创音频。", "reference", version="v0.8.0"),
            _e("v0.7.0 历史素材清单", "docs/development/ART_BACKLOG-v0.7.0.md", "上期来源与接入记录。", "record", version="v0.7.0"),
        ]))
    elif category.key in {"release", "changelog"}:
        category.sections.insert(0, Section("历史版本参考", [
            _e("v0.8.0 完整篇章更新说明", "docs/releases/v0.8.0.md", "历史发布版本的功能与验证边界。", "record", version="v0.8.0"),
            _e("v0.8.0 发布验收", "docs/release-v0.8.0.md", "下载、源码、附件摘要与测试。", "record", version="v0.8.0"),
            _e("v0.7.0 历史更新说明", "docs/releases/v0.7.0.md", "上一功能版本。", "record", version="v0.7.0"),
        ]))
    elif category.key == "plans":
        category.sections.insert(0, Section("当前开发与维护", [
            _e("玩家意见与修正记录", "docs/development/玩家意见与修正记录.md", "全部当前及后续反馈、方案、状态、验证和版本。", "record"),
            _e("v0.8.0 完整实现清单", "docs/plans/v0.8.0-完整实现清单.md", "需求、完成状态、验证范围与后续人工安排。", "record", version="v0.8.0"),
            _e("v0.8.0 续作与完成记录", "docs/development/v0.8.0-续作交接.md", "工作区、提交、发布与剩余人工验证。", "record", version="v0.8.0"),
            _e("版本编号规则", "docs/development/版本编号规则.md", "巨大更新、功能更新、Bug修复的编号。", "reference"),
        ]))
    elif category.key == "qa":
        category.sections.insert(0, Section("当前与历史验收", [
            _e("v0.8.0 发布验收记录", "docs/release-v0.8.0.md", "源码、安装包、云端SHA256与真实验证边界。", "record", version="v0.8.0"),
            _e("v0.7.0 实施与验收", "docs/development/v0.7.0-实施与验收.md", "历史工作与证据。", "record", version="v0.7.0"),
        ]))
    elif category.key == "design":
        category.sections.insert(0, Section("当前完整篇章", [
            _e("v0.8.0 完整篇章设计", "docs/design/完整篇章-v0.8.0.md", "章节因果、首领、地图、背包、续局及音频规则。", "design", version="v0.8.0"),
        ]))
        # 已归档的22篇用户原稿逐篇可读，仍保持原文，不冒充现行设计。
        source = "docs/design/source/阶段性总包-20260930/"
        originals = [
            _e('00 README', 'docs/design/source/阶段性总包-20260930/00_README.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('01 阶段性总诊断', 'docs/design/source/阶段性总包-20260930/01_阶段性总诊断.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('02 核心玩法与战斗循环', 'docs/design/source/阶段性总包-20260930/02_核心玩法与战斗循环.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('03 爽感 留存 用户粘性设计', 'docs/design/source/阶段性总包-20260930/03_爽感_留存_用户粘性设计.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('04 背包 装备 道具 构筑体系', 'docs/design/source/阶段性总包-20260930/04_背包_装备_道具_构筑体系.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('05 章节 地图 任务 特殊关卡', 'docs/design/source/阶段性总包-20260930/05_章节_地图_任务_特殊关卡.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('06 剧情 世界观 因果系统', 'docs/design/source/阶段性总包-20260930/06_剧情_世界观_因果系统.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('07 敌人 Boss 遭遇 难度系统', 'docs/design/source/阶段性总包-20260930/07_敌人_Boss_遭遇_难度系统.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('08 HUD UI 信息架构', 'docs/design/source/阶段性总包-20260930/08_HUD_UI_信息架构.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('09 美术资产系统与视觉验收', 'docs/design/source/阶段性总包-20260930/09_美术资产系统与视觉验收.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('10 音频 音乐 战斗反馈', 'docs/design/source/阶段性总包-20260930/10_音频_音乐_战斗反馈.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('11 新手引导 解锁节奏 图鉴', 'docs/design/source/阶段性总包-20260930/11_新手引导_解锁节奏_图鉴.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('12 内测与朋友反馈整合', 'docs/design/source/阶段性总包-20260930/12_内测与朋友反馈整合.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('13 竞品机制启发与边界', 'docs/design/source/阶段性总包-20260930/13_竞品机制启发与边界.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('14 阶段性深度验证方案', 'docs/design/source/阶段性总包-20260930/14_阶段性深度验证方案.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('15 完整Claude 自动开发提示词系统', 'docs/design/source/阶段性总包-20260930/15_完整Claude_自动开发提示词系统.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('16 开发工作标准 自主循环 报告制度', 'docs/design/source/阶段性总包-20260930/16_开发工作标准_自主循环_报告制度.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('17 系统级验收标准', 'docs/design/source/阶段性总包-20260930/17_系统级验收标准.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('18 最终集中验收标准', 'docs/design/source/阶段性总包-20260930/18_最终集中验收标准.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('19 阶段报告与最终验收报告模板', 'docs/design/source/阶段性总包-20260930/19_阶段报告与最终验收报告模板.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('20 美术提示词与资产生产规范', 'docs/design/source/阶段性总包-20260930/20_美术提示词与资产生产规范.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
            _e('21 历史商业化讨论补充', 'docs/design/source/阶段性总包-20260930/21_历史商业化讨论补充.md', "用户讨论原稿；当前实现以v0.8.0设计和验收为准。", "record"),
        ]
        category.sections.append(Section("阶段性讨论原稿（历史来源）", originals))
    elif category.key == "code":
        category.sections.insert(0, Section("当前系统手册", [
            _e("v0.8.0 完整篇章函数手册", "docs/code/完整篇章函数手册-v0.8.0.md", "参数、原理、调用入口、状态与副作用。", "reference", version="v0.8.0"),
        ]))
    elif category.key == "learning":
        category.sections.insert(0, Section("当前开发实践", [
            _e("v0.8.0 完整篇章开发实践", "docs/learning/12-完整篇章系统与开发实践.md", "当前机制、扩展方法、测试及导出操作。", "guide", version="v0.8.0"),
        ]))



# 当前专项正式入库，历史工程原稿只在迁移资料入口列出。
for category in CATEGORIES:
    if category.key == "design":
        category.sections.insert(0, Section("当前HUD与工程设计", [_e("v0.11.0 工程与HUD函数手册", "docs/design/工程收敛与统一HUD-v0.11.0.md", "组件设计、调用流程与发布诊断。", "reference", version="v0.11.0")]))
    elif category.key == "start":
        category.sections.insert(0, Section("当前界面指南", [_e("v0.11.0 玩家界面指南", "docs/learning/游戏玩法完整指南-v0.11.0.md", "十格战斗栏、状态与规则、物资计数。", "guide", version="v0.11.0")]))
    elif category.key == "release":
        category.sections.insert(0, Section("当前专项", [_e("v0.11.0 更新说明", "docs/releases/v0.11.0.md", "已发布；完整双平台、资产与数据世代证据。", "record", version="v0.11.0"), _e("工程收敛历史资料", "docs/archive/README.md", "旧目录独有字节与可追溯路径。", "record")]))
    elif category.key == "qa":
        category.sections.insert(0, Section("当前集中验收", [_e("v0.11.0 最终验收", "docs/development/validation/v0.11.0-final-acceptance.md", "集中验收真实证据与边界。", "record", version="v0.11.0")]))

for category in CATEGORIES:
    if category.key == "qa":
        category.sections.insert(0, Section("v3稳定性专项", [_e("v0.12.0 最终集中验收", "docs/development/validation/v0.12.0-final-acceptance.md", "逐章映射、真实长时与原生发布证据。", "record", version="v0.12.0"), _e("v0.12.0 v3实时表", "docs/plans/v0.12.0-v3实施与实时验收表.md", "全量实现后集中长时验收。", "plan", version="v0.12.0"), _e("v3完整原始清单", "docs/plans/v0.12.0-v3原始需求.md", "保留用户原始任务，不修改证据要求。", "reference", version="v0.12.0")]))

for category in CATEGORIES:
    if category.key == "design": category.sections.insert(0,Section("v3稳定性与函数设计",[_e("稳定性与持续音乐v0.12.0","docs/design/稳定性与持续音乐-v0.12.0.md","诊断、算法、调用、数据流与验收口径。","reference",version="v0.12.0")]))
    elif category.key == "start": category.sections.insert(0,Section("v3玩家与调试指南",[_e("v0.12.0 玩法指南","docs/learning/游戏玩法完整指南-v0.12.0.md","标记/音乐/诊断与原有教程。","guide",version="v0.12.0")]))
    elif category.key == "release": category.sections.insert(0,Section("v3功能开发",[_e("v0.12.0 更新说明","docs/releases/v0.12.0.md","开发中，未发布。","record",version="v0.12.0")]))

def all_paths() -> list[str]:
    """导航里登记的全部仓库相对路径，供启动自检使用。"""
    return [entry.path for category in CATEGORIES for entry in category.all_entries()]


# 扫描时要跳过的目录：本机产物、缓存与版本控制内部。
_SKIP_PARTS = {".godot", "var", "builds", ".git", "node_modules", "__pycache__",
               ".claude", "audit-workspace"}


def unregistered_docs() -> list[str]:
    """仓库里存在、但**没有登记进导航**的 Markdown。

    这是导航的安全网。没有它，一篇新写的文档会静静地不出现在任何入口里——
    只有知道路径的人才能直接打开，别人以为它不存在。
    首页与侧栏都会把这类文档列出来，所以不存在"看不见的文档"。
    """
    from . import config

    registered = set(all_paths())
    found: list[str] = []
    for path in sorted(config.ROOT.rglob("*.md")):
        relative = path.relative_to(config.ROOT)
        if any(part in _SKIP_PARTS for part in relative.parts):
            continue
        as_posix = relative.as_posix()
        if as_posix not in registered:
            found.append(as_posix)
    return found


def find_entry(path: str) -> tuple[Category, Section, Entry] | None:
    for category in CATEGORIES:
        for section in category.sections:
            for entry in section.entries:
                if entry.path == path:
                    return category, section, entry
    return None
