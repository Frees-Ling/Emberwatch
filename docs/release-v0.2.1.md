# v0.2.1 构建、发布与验收记录

日期：2026-09-28。版本：v0.2.1 余光。Godot 4.7.2.stable.official.ed1daf0bf（macOS Apple M4，Compatibility 渲染器）。

本版已从干净提交 `97bf65c5da6c35790c59dabf53684eefd0876752` 构建，并作为 [GitHub v0.2.1 预发布](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.2.1)发布。标签指向该提交，`builds/manifest.json`记录`dirty=false`；四个附件的名称、大小与GitHub返回的SHA-256均已核对。

## 自动与静态验收

- `python3 tools/build.py` 连续通过：导入无解析错误；`tests/smoke.gd` 171项、`tests/quit_smoke.gd` 退出检查、`tests/expansion.gd` 102项（v0.2.0为74项，本版新增28项）。
- 新增检查覆盖：视野外方位提示的门槛（视野半径×0.85）、方向合并（0.22弧度）、数量上限6、标记落在视野边界且不出竞技场、简单/复杂与暂停状态下不显示、减少粒子时恒定亮度；低生命反馈的阈值（35%起、10%以下最强）、只加光的`blend_add`、层级低于HUD与面板、忽略鼠标、暂停与阵亡时不显示。
- 渲染检查：`docs/threat-hint-v0.2.1.png`与`docs/low-health-v0.2.1.png`由实际渲染采集并人工查看（见[测试与试玩](qa/测试与试玩.md)）。
- DMG：`hdiutil verify`结果为VALID；包内`余烬守夜人 · Emberwatch.app`通过`codesign --verify --deep --strict`；包内程序`--headless --quit`返回0（该强制退出会报告资源仍在使用，正常退出流程由独立退出检查覆盖）。
- DMG内应用已在本机窗口模式启动并截图核对：首次启动显示本版更新说明“余烬守望 · 余光”，中文与版本号`v0.2.1 · 余光`渲染正常。
- 打包内容抽查：macOS `.pck`与Windows内嵌包中均能检索到`threat_hint.gd`、`low_health_vignette.gd`与`low_health_vignette.gdshader`，新文件没有漏打包。
- Windows文件识别为`PE32+ executable (GUI) x86-64`。没有在Windows电脑上运行，因此不宣称实机启动、音频或中文渲染已验证。
- 素材哈希：本版未修改`assets/`下任何图片或音频，用户原图保持不变；`docs/*.png.import`按`.gitignore`约定不提交。

## 最终发布附件

| 文件 | 大小 | SHA-256（GitHub附件与本地一致） |
| --- | ---: | --- |
| `Emberwatch-v0.2.1-macos.dmg` | 100,924,188 B | `893b831d01688e8aca4c84a42a6090ca2d99d6197b6ca192a521c2ad9e909b1f` |
| `Emberwatch-v0.2.1-windows-x64.exe` | 142,505,688 B | `447f7ee08a59078306e7c3276b082d9369a8e4c238689bd91fda161eb1de793a` |
| `SHA256SUMS.txt` | 194 B | `57b81bed99e6c890df8cab3901ae0ada7c8176a0da16da7502abb9b7b94ab3e0` |
| `manifest.json` | 630 B | `bb4cfbdf64f242f5d8a0620b5b4445150a20bc14255c42eb5b4781397f41a640` |

正式发布前，未提交工作区的本地验证包曾记录`dirty=true`，仅用于测试；发布脚本重新构建并核对`dirty=false`、`manifest.commit`等于标签提交。最终DMG再次通过`hdiutil verify`，Windows EXE确认为x86-64 PE32+文件。

## 发布后仍需试玩的点

建议人工在DMG或编辑器里跑一局炼狱：观察视野外预警方位提示是否偏多或偏少、低生命边缘反馈在长期游戏里是否疲劳；自动检查只验证机制，不代表手感与公平性。

macOS为ad-hoc签名、未公证；Windows未签名。真人平衡、逐帧动画、三幕独立地形、音频听感与Windows/Intel Mac实机验证仍列为后续验收项。
