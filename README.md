> 唯一工程：`/Users/freesling/Develop/GameTest/Emberwatch`；当前已发布v0.11.0。[完整实施验收表](docs/plans/v0.11.0-工程收敛与UI重构实时任务表.md)。

开发目标为 **v0.12.0 稳定性诊断与持续音乐**，全量实现后集中验收中，尚未公开发布；当前可下载版本与下方发布链接保持v0.11.0。[v3实时任务表](docs/plans/v0.12.0-v3实施与实时验收表.md)。

# 余烬守夜人 · Emberwatch

**已发布v0.11.0 · 工程收敛与统一HUD。** [下载macOS DMG、Windows EXE及完整源码](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.11.0)。本轮全部任务的状态、检查与发布结果在[实施验收表](docs/plans/v0.11.0-工程收敛与UI重构实时任务表.md)中登记。

原创 Godot 4.7.2、2D俯视角肉鸽：三位守夜人、21章126幕、人物因果和九种结局。默认推荐完整篇章；其它玩法在集中选择页说明目标与节奏，供玩家自行选择。

## 玩家先读

[完整图文玩法指南](docs/learning/游戏玩法完整指南-v0.11.0.md) · [本期版本日志](docs/releases/v0.11.0.md) · [意见与修复证据](docs/development/玩家意见与修正记录.md)。每次新局前有五步图文速读，游戏内 F1 查看教程，H 查看本章规则，Tab 查看角色状态。

移动 WASD/方向键；V切换双武器；鼠标左键按住蓄力、松开释放；右键交互；空格冲刺；E角色技能；Z/X主动道具；Q/R/F消耗品；I安全点拖拽换装。提示从实际 InputMap 读取，改键后跟随更新。

本版新增统一十格Hotbar、三栏短HUD、状态倒计时、精绘资源图标、唯一工程门禁与四证据发布预检。保留上一版灯具照明、首领连招、护送修补、章幕数值与动态音乐。**新的发布世代会清除全部旧版游戏进度**；同世代内再次启动保留新进度。

## 开发与文档

直接用 Godot 导入本目录 `project.godot`。目录名字不是游戏版本号；唯一版本源为 `data/version.json`。

```sh
python3 tools/serve_docs.py --port 8767
```

浏览器打开 http://127.0.0.1:8767/ ，支持分类、源码与函数索引、全文搜索、逐段评论、新设想与待决策。网页交互数据在本地 `var/docsite/`，不进入游戏包。

[文档总目录](docs/README.md) · [Godot制作与导出教程](Godot游戏制作教程.md) · [全工程逐函数索引](docs/code/README.md) · [本期系统原理与调用手册](docs/design/战场可读性与开发工具-v0.10.0.md)。

## 检查与打包

```sh
python3 tools/test_isolated.py
python3 tools/test_isolated.py --suites readability_perf_v010,features_v010_shots
python3 tools/test_isolated.py --suites music_live_v010
python3 tools/rebuild_docs_index.py
python3 tools/check_docsite.py --base http://127.0.0.1:8767
python3 tools/build.py --export-only
```

测试使用独立临时副本和数据目录，不能直接在真实工程启动测试脚本。音乐检查需要实际30分钟，使用CoreAudio；性能探针使用真实渲染器。DMG/EXE导出需要官方同版本模板。发行包关闭开发面板；编辑器开发版F12进入标红的独立调试会话。

## 证据与边界

[本期统一验收及发布报告](docs/releases/v0.10.0.md)记录实际结果，不以模拟时间冒充真人体验。macOS为临时签名、未经公证；Windows包未商业签名。自动化机制与原生启动检查不等于真人平衡完成。

[全部版本记录](CHANGELOG.md) · [历史v0.9.0](docs/releases/v0.9.0.md) · [历史v0.8.0](docs/releases/v0.8.0.md) · [历史v0.6.0](docs/releases/v0.6.0.md)。历史文档保留当时的版本和验收状态。
