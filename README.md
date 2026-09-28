# 余烬守夜人 · Emberwatch

原创 Godot 4.7.2 二维俯视角肉鸽。**v0.3.0 长夜纪事**把固定三幕换成三条人物长线：岚、砚、朔各有 6-7 个章节，
局内抉择会写下旗标、改变人物关系、改写下一章的战场目标与敌群，并推导出圆满 / 平淡 / 悲剧共九种结局。
本版为**本地完成、待人工复核**的状态：自动检查与本地构建通过，尚未提交或发布；上一版 v0.2.1 [余光](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.2.1) 仍是当前线上版本。

## 运行

用 Godot 导入 `project.godot`，双击 `scenes/main.tscn`。点击顶部“2D”查看静态素材预览；点击右上角 ▶ 或 F5 运行。
macOS 键盘可能需要 Fn+F5。生成素材已接入，无插件依赖。

首次启动会先显示本版更新说明，点“了解更新 · 进入游戏”后进入标题页（记录写在本机 `user://updates.cfg`）。

首页：左侧选角色与路线（卡片上显示本机进度），中间选玩法，页脚固定难度与开始按钮；右侧可在滚动区查看玩法说明。
WASD/方向键移动，空格冲刺，E角色技能；Q回复药、R护盾符、F爆燃瓶，C切换解锁弹型，Tab查看构筑与因果账本，M打开章节图，Esc暂停。
简单自动追踪敌人，复杂持续鼠标制导，炼狱额外限制视野。

炼狱下，视野外正在预警的敌人会在视野边界出现指向标记（不显示普通敌人）；生命低于35%时屏幕边缘出现克制的红色微光。
两项反馈以及逐字对话、章节卡动画都会在“设置与手记 → 减少粒子与动态”开启时减弱。

## 玩法

**长夜纪事（默认）**：三条独立又互相留痕的长线。每章有明确目标——生存（时间+击杀+守卫）、肃清（纯击杀）、
守灯（保护灯芯并坚持时间，近战敌人会扑向灯芯）、决斗（击败指定精英）；章节事件包括波次、黑场（炼狱视野临时收紧）、
落焰、补给；同伴（弥/岚/砚/朔中的另一位）会随行射击，也会被敌方攻击击倒。战斗后进入抉择：每条选项都写明后果，
并会改变下一章的敌群、强度、目标数量、精英数量、场地、守卫或灯芯。死亡可以只“重燃本章”，保留旗标与构筑。

**旧模式保留**：三幕战役、守卫猎场、无尽长夜与三档难度行为不变。遗物、补给、灰币行商、成就、人物手记与三套音效库照旧。

**因果可查**：章节图列出本局已点亮的旗标、人物关系与已见结局；结局页给出本局因果清单与后记；手记里能看到跨线回响。

**成就**：54 项分类成就（战斗 / 探索 / 剧情 / 抉择 / 回响 / 结局 / 收集），旧 v0.2.1 的五项成就原样保留；
剧情成就由章节图与结局的真实事件触发，同一结局反复抵达不会重复计数，死亡重开与跳过过场也不会白拿；
未解锁的剧透成就只显示“？？？”与不剧透提示。首页与暂停菜单可打开独立成就页（分类筛选、滚动、键鼠操作）。

已实现程序动作、受击闪白、死亡爆散、预警、技能圆环、飘字与粒子；48个CC0音效分三套难度音效库，2首循环音乐。
尚无逐帧美术动画、半局存档、局外成长、手柄与独立章节地形。

## 代码与检查

`actors` 通过 ActorBase/EnemyBase 继承复用；战斗、关卡导演、章节图、成就、空间索引、升级、特效与界面分层。
剧情与成就都是数据：`data/story.json` / `data/story_<route>.json` 描述章节、条件、效果与跳转，
`data/achievements.json` 描述分类、解锁条件与总成就，主脚本只做编排。

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/smoke.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/expansion.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/story.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/achievements.gd
/Applications/Godot.app/Contents/MacOS/Godot --path . --script tests/capture.gd   # 生成 docs/*-v0.3.png
```

合计 709 项自动检查（176 基础 + 111 扩展 + 136 长夜纪事 + 286 成就）：章节图校验与穷举可达性、九条路径抵达九种结局、
抉择的战场后果、守灯/决斗/肃清判定、灯芯与同伴的生死旗标、死亡重开不继承错误、状态上限、旧模式回归、
空间查询对照与 240 秒连续模拟。**测试通过不代表平衡完成**；真人试玩与 Windows 实机仍待进行。

## 文档

- [创意与迭代工作台](创意与迭代.md)：每轮先读，记录设想、取舍与验证结果。
- [剧情设计](docs/design/剧情设计.md)：三条路线的章节表、旗标、关系、九种结局条件与数据格式。
- [成就系统](docs/design/成就系统.md)：54 项分类成就、解锁条件、剧透规则、总成就门槛与防刷约定。
- [UI与过场](docs/design/UI与过场.md)：层级、配色字号、对话与转场规范、人工查看结果。
- [关卡设计](docs/design/关卡设计.md)：四种目标、章节事件、抉择如何改变战场。
- [完整文档索引](docs/README.md)、[Godot制作与导出教程](Godot游戏制作教程.md)、[素材提示词](图片素材提示词.md)。
- [叙事与界面研究](docs/research/叙事与界面研究.md)、[资料与证据](docs/research/资料与证据.md)、[版本记录](CHANGELOG.md)、[v0.3.0 验收记录](docs/release-v0.3.0.md)。

玩法结构参考 [Vampire Survivors](https://store.steampowered.com/app/1794680/Vampire_Survivors/) 与 [Brotato](https://store.steampowered.com/app/1942280/Brotato/)；角色、剧情与数值为本项目原创，不使用它们的素材。

一键构建：`python3 tools/build.py`（导入 → 五套检查 → macOS DMG + Windows EXE，日志与校验值在 `builds/`）。
本地阅读文档：`python3 tools/serve_docs.py` 后打开 `http://127.0.0.1:8765/`；需安装 pandoc。

![首页](docs/home-v0.3.png)
