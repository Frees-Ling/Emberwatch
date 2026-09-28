# 余烬守夜人 · Emberwatch

原创 Godot 4.7.2 二维俯视角肉鸽。**v0.2.1 余光**已作为 [GitHub预发布](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.2.1)上线，附件核验见[发布与验收记录](docs/release-v0.2.1.md)；上一版v0.2.0 [长夜与归人](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.2.0)与v0.1.0首个桌面Demo均保留在Releases。

## 运行

用 Godot 导入 `project.godot`，双击 `scenes/main.tscn`。点击顶部“2D”查看静态素材预览；点击右上角 ▶ 或 F5 运行。macOS 键盘可能需要 Fn+F5。生成素材已接入，无插件依赖。

首次启动会先显示本版更新说明，点“了解更新 · 进入游戏”后进入标题页（记录写在本机 `user://updates.cfg`，删除该文件可再看一次）。

首页选择角色/玩法/难度，直接开始；故事随关卡推进。WASD/方向键移动，空格冲刺，E角色技能；Q回复药、R护盾符、F爆燃瓶，C切换解锁弹型，Tab构筑，Esc暂停。简单自动追踪敌人，复杂持续鼠标制导，炼狱额外限制视野。

炼狱下，处于视野外但正在预警的敌人会在视野边界出现指向标记（只标预警中的攻击，不显示普通敌人）；生命低于35%时屏幕边缘出现克制的红色微光。两项反馈都在“设置与手记 → 减少粒子”开启时停止脉动。

## 玩法

三幕：断灯城门、失声钟楼、余烬炉心。每幕完成生存时间和击杀目标后出现守卫，击败后选择回复或伤害奖励，带着构筑进入下一幕。第三幕守卫死亡即获胜。普通追踪、锁线冲锋、范围重击、远程弹和低血狂暴Boss形成不同挑战。新增守卫猎场与无尽长夜，三位角色、15类祝福、6件遗物、3类补给与幕间行商；新增散射、自爆、召唤、光束四类敌人，共9类敌人。

已实现程序动作、受击闪白、死亡爆散、预警、技能圆环、飘字和粒子。已接入三套共48个CC0音效与2首共享循环音乐，支持音量控制/静音与淡入淡出。人物手记/胜利/无尽纪录可保存；尚无逐帧美术动画、半局存档、局外属性成长、手柄和独立三幕地图。

## 代码与检查

`actors` 通过 ActorBase/EnemyBase继承复用；关卡、刷怪、战斗、空间索引、升级、特效和UI分模块；数值在 `data/*.json`。开发规则见 [AGENTS.md](AGENTS.md)。

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/smoke.gd
```

171项基础检查＋102项扩展检查，含空间查询对照、首个扫掠命中、攻击状态机、成长、三幕推进、240秒连续模拟，以及v0.2.1的方位提示阈值/合并/上限与低生命反馈层级。无敌模拟不代表真实难度平衡。

## 参考

玩法结构参考 [Vampire Survivors](https://store.steampowered.com/app/1794680/Vampire_Survivors/) 与 [Brotato](https://store.steampowered.com/app/1942280/Brotato/)，角色、剧情和数值为本项目原创，不使用它们的素材。

开发与发布：[GitHub 仓库](https://github.com/Frees-Ling/Emberwatch)、[Releases](https://github.com/Frees-Ling/Emberwatch/releases)。每个预发布都提供macOS DMG、Windows EXE、SHA256SUMS.txt与manifest.json；v0.2.1沿用同一流程。Windows运行待目标设备测试，macOS为ad-hoc签名且未Apple公证。


## 文档与导出

- [创意与迭代工作台](创意与迭代.md)：每轮先读，记录用户设想、实现状态和试验结果。
- [人物玩法与道具](docs/design/人物玩法与道具.md)、[弹道与难度](docs/design/弹道与难度.md)。

- [完整开发文档](docs/README.md)：关卡、伤害等级、难度、怪物、动画、音频、剧情与算法。
- [Godot制作与导出教程](Godot游戏制作教程.md)：编辑器到DMG/EXE和GitHub。
- [全部素材提示词与路径](图片素材提示词.md)：基础图、追加角色/敌人/首页与可选动画需求。
- [素材许可](THIRD_PARTY_NOTICES.md)、[版本记录](CHANGELOG.md)。

一键构建：`python3 tools/build.py`。产物、日志和校验在builds，不进源码历史。验证提交后可运行`python3 tools/release.py`自动构建并发布版本；每次小版本应更新`data/release_notes.json`与`docs/releases/vX.Y.Z.md`。

本地阅读完整文档：`python3 tools/serve_docs.py`，浏览器打开`http://127.0.0.1:8765/`；需安装pandoc。

![首页预览](docs/home-v0.2.png)
