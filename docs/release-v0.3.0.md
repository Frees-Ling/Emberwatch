# v0.3.0 构建、测试与验收记录（本地，未发布）

日期：2026-09-28。版本：v0.3.0 长夜纪事。
Godot 4.7.2.stable.official.ed1daf0bf（macOS Apple M4，Compatibility 渲染器）。

**状态说明：本记录只描述本地验证结果。本轮没有提交、没有打标签、没有创建 GitHub Release；
发布需要由具备提交与发布权限的一方在人工复核之后执行。** 工作区有未提交改动，因此
`builds/manifest.json` 里 `dirty=true`、`commit` 指向本轮的基提交 `671170f1`，这是预期行为。

## 自动检查

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 导入（含解析错误） | `godot --headless --path . --editor --import --quit` | 通过，日志 `builds/import.log` |
| 基础检查 | `tests/smoke.gd` | **PASS 176 项** |
| 退出检查 | `tests/quit_smoke.gd` | **PASS**（音频停止、重复关闭幂等） |
| 扩展检查 | `tests/expansion.gd` | **PASS 111 项** |
| 长夜纪事检查 | `tests/story.gd` | **PASS 136 项** |
| 成就检查 | `tests/achievements.gd` | **PASS 286 项** |
| 完整流水线 | `python3 tools/build.py` | 导入 → 五套检查 → macOS/Windows 导出 全部 OK |

`tests/story.gd` 覆盖：章节图结构校验（21 个章节、9 个结局）、穷举可达性、条件语义（flags/flags_any/not_flags/relations/options/facts）、
未声明旗标被拒绝、抉择改变下一章的战场修正、条件选项的门控、四种目标的判定、灯芯受伤与摧毁、
近战/远程移动焦点差异、额外精英叠加召唤、事件（波次/黑场/落焰/补给）效果、同行者跟随与射击与阵亡、九条路径抵达九种结局、
结局不重复触发、状态上限、回响跨局还原、界面层级与章节图开合、缺素材回退（清空贴图表后仍可开局）、旧三幕回归。

## 渲染检查（人工查看）

`tests/capture.gd` 以固定构真实渲染并保存 8 张截图，逐张人工查看后修正了 3 处问题
（HUD 目标行被裁切、世界层按键提示与HUD重叠、章节图编号偏移与账本溢出）：

| 截图 | 内容 |
| --- | --- |
| `docs/home-v0.3.png` | 标题页卡片式选角/玩法与固定页脚难度 |
| `docs/chapter-card-v0.3.png` | 章节标题卡（可跳过） |
| `docs/dialogue-v0.3.png` | 对话层：立绘、说话人、逐字正文、跳过按钮 |
| `docs/battle-hud-v0.3.png` | 战斗HUD：目标、进度、补给、冷却与事件提示 |
| `docs/defend-v0.3.png` | 守灯目标：灯芯、扑向灯芯的近战单位、扇形预警 |
| `docs/choice-v0.3.png` | 抉择页：选项、说明与“后果”行 |
| `docs/chapter-map-v0.3.png` | 章节图与因果账本（旗标、关系、结局收集） |
| `docs/ending-v0.3.png` | 结局页：结局文本、本局旗标清单与后记 |
| `docs/achievements-v0.3.png` | 成就页“全部”分类：总进度、分类筛选、行卡片、进度条与达成日期 |
| `docs/achievements-ending-v0.3.png` | 结局分类：类型成就与集合型进度 |
| `docs/achievements-spoiler-v0.3.png` | 剧透项显示“？？？”与不剧透提示，分类与数量仍可见 |

截图来自固定构图（测试驱动），**不能当作真人试玩证据**。

## 打包内容抽查

- 成就数据 `achievements.json`（v2 结构）与成就系统脚本随包导出，页面在无图片资源时可运行；
  成就页三张截图由固定构图渲染并人工查看（含剧透隐藏态）。
- 挂载 DMG 后用二进制检索包内 `.pck`，确认包含 `story_graph.gd`、`story.json`、`story_lan.json`、`story_yin.json`、
  `story_suo.json`、`hud_layer.gd`、`dialogue_layer.gd`、`chapter_map.gd`、`beacon.gd`、`ally.gd`、`characters.json`。
- DMG `hdiutil verify` 返回 **VALID**；Windows 产物被识别为 `PE32+ executable (GUI) x86-64`。
- 本轮**没有**在 Windows 上运行该 EXE，也没有做 Apple 公证；不宣称这两项已验证。

## 本地构建产物（未上传）

| 文件 | 大小 | SHA-256 |
| --- | ---: | --- |
| `Emberwatch-v0.3.0-macos.dmg` | 101,044,216 B | `7b0147df9c172f0d0c34f63938f239818461e64fe3593072ca3fceb90fd8549c` |
| `Emberwatch-v0.3.0-windows-x64.exe` | 142,713,112 B | `7f2379d0dad44e2f9dda8ce2a89ae70a3e2564da3cc25a237a1d510d29a612b1` |

## 本轮修复的第一轮缺陷

- `StoryGraph.reachability()` 的深度预算原本每个章节消耗两级（`_clear_branches` 与 `_advance` 各加一次），
  章节链较长时会在**不报错**的情况下提前停止探索——这正是“悄悄掩盖不可达结局”的风险。
  现在深度只在章节推进时增加一次，路径上限从 4000 提到 20000，并且“路径触顶（truncated）”与
  “深度触顶（depth_limited）”都会写成校验问题上报；真实数据 21 章节 / 9 结局 / 793 条路径（约上限的 4%），
  测试另外构造了会触顶的爆炸图，确认它会被显式报告而不是静默通过。
- 成就页首版存在筛选行与列表重叠，已下移列表并加入布局自动检查。

## 发布前建议人工复核

1. 在编辑器里手动跑一条岚线到底，检查章节卡、对话、抉择、结局四段手感与阅读节奏。
2. 在炼狱难度跑一次守灯章节，确认窄视野下灯芯与扑向灯芯的敌人是否可读。
3. 检查数学上的“圆满”路径在真人手里是否过难（需要公开真相或开闸门等前置）。
4. 复核对比度（面板底色与正文/次要文字）与中文长句换行。
5. Windows 实机启动、音频与中文渲染；macOS 公证与签名策略。
6. 成就页面的键盘操作与筛选手感；长期计数成就（1000 击杀 / 20 精英）的耗时是否合理。
