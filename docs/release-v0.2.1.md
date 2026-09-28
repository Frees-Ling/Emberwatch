# v0.2.1 本地构建与验收记录（发布待复核）

日期：2026-09-28。版本：v0.2.1 余光。Godot 4.7.2.stable.official.ed1daf0bf（macOS Apple M4，Compatibility 渲染器）。

本记录只描述**本机、未提交工作区**上完成的构建与检查。GitHub 预发布（标签、附件、校验）尚未创建；该步骤由复核者提交后运行 `python3 tools/release.py` 完成。因此下表的 SHA-256 是本地验证产物，不是最终发布附件的哈希。

## 自动与静态验收

- `python3 tools/build.py` 连续通过：导入无解析错误；`tests/smoke.gd` 171项、`tests/quit_smoke.gd` 退出检查、`tests/expansion.gd` 102项（v0.2.0为74项，本版新增28项）。
- 新增检查覆盖：视野外方位提示的门槛（视野半径×0.85）、方向合并（0.22弧度）、数量上限6、标记落在视野边界且不出竞技场、简单/复杂与暂停状态下不显示、减少粒子时恒定亮度；低生命反馈的阈值（35%起、10%以下最强）、只加光的`blend_add`、层级低于HUD与面板、忽略鼠标、暂停与阵亡时不显示。
- 渲染检查：`docs/threat-hint-v0.2.1.png`与`docs/low-health-v0.2.1.png`由实际渲染采集并人工查看（见[测试与试玩](qa/测试与试玩.md)）。
- DMG：`hdiutil verify`结果为VALID；包内`余烬守夜人 · Emberwatch.app`通过`codesign --verify --deep --strict`；包内程序`--headless --quit`返回0（该强制退出会报告资源仍在使用，正常退出流程由独立退出检查覆盖）。
- DMG内应用已在本机窗口模式启动并截图核对：首次启动显示本版更新说明“余烬守望 · 余光”，中文与版本号`v0.2.1 · 余光`渲染正常。
- 打包内容抽查：macOS `.pck`与Windows内嵌包中均能检索到`threat_hint.gd`、`low_health_vignette.gd`与`low_health_vignette.gdshader`，新文件没有漏打包。
- Windows文件识别为`PE32+ executable (GUI) x86-64`。没有在Windows电脑上运行，因此不宣称实机启动、音频或中文渲染已验证。
- 素材哈希：本版未修改`assets/`下任何图片或音频，用户原图保持不变；`docs/*.png.import`按`.gitignore`约定不提交。

## 本地验证产物

| 文件 | 大小 | SHA-256（未提交工作区构建） |
| --- | ---: | --- |
| `Emberwatch-v0.2.1-macos.dmg` | 100,923,783 B | `ee3578b371f9d06f27815c83676c1fc8b19c4642012447724e80523674bf323e` |
| `Emberwatch-v0.2.1-windows-x64.exe` | 142,504,984 B | `0bd5cfdc1a910e7dd66c81c55d850eaa6aea852c4a869741864254c98b45d7ba` |

构建清单`builds/manifest.json`在本轮记录`dirty=true`（工作区含未提交改动），提交后必须重新构建，改用干净提交产出的`manifest.json`与`SHA256SUMS.txt`。`tools/release.py`会强制核对`dirty=false`且`manifest.commit`等于HEAD，因此不会把带脏标记的产物发出去。

## 复核者需要确认的点

1. 提交本版改动（源码、数据、测试、文档、新增PNG与其`.gd.uid`/`.shader.uid`）；`docs/*.png.import`按忽略规则不要强行加入。
2. 从干净提交运行`python3 tools/release.py`：脚本会重跑导入与三套检查、重新导出两个平台、创建标签`v0.2.1`并上传4个附件；旧标签`v0.1.0`、`v0.2.0`不移动。
3. 上传后用`gh release view v0.2.1`核对附件名称、大小与digest，并确认标签指向本次提交；本文件应追加“已发布”结论与最终哈希。
4. 建议人工在DMG或编辑器里跑一局炼狱：观察视野外预警方位提示是否偏多或偏少、低生命边缘反馈在长期游戏里是否疲劳；自动检查只验证机制，不代表手感与公平性。

macOS为ad-hoc签名、未公证；Windows未签名。真人平衡、逐帧动画、三幕独立地形、音频听感与Windows/Intel Mac实机验证仍列为后续验收项。
