# v0.8.0 集中验收与发布记录

状态：v0.8.0开发预发布已发布；技术集中验收、安装包检查与六个云端附件SHA256核对通过。整体真人体验待验收。

## 范围

完整实现清单对应：21章剧情扩写和可见因果、126幕逐幕不同首领、七首领三阶段与场地锁印、固定章节战术耐久预算、背包拖放/材料/储备、校验备份续局、地图碰撞/A*和动态路闸、精英与炼狱规则、动作图集、分层音乐、知识成就、中文教程和逐函数手册。

## 已取得的开发证据

- 流程回归737项：21章126幕，从目标到首领、死亡、休整、行商返回、继续以及结局账本返回。
- 续局/容量/导航/规则回归54项；烟测189、扩展114。真实玩家user目录哈希未改变。
- 七首领真实高构筑攻击测量21项：103伤害、5弹、0.15秒基础间隔、无暴击与主动技能、单目标，20.5～29.6秒，经过全部三阶段；不代表真人难度评价。
- 17组原图实际尺寸、SHA256、真实透明通道核对；原PNG保持不变。五张720p/1080p界面实拍已检查，文字无明显相互覆盖；动作脚点与0.5秒辨识仍需真人验证。
- 新模式80敌人、起始240结晶的真实渲染+模拟探针：180采样帧，最终冻结采样p50约12.535ms、p95约14.318ms；仅本机Apple M4，非受控基准，不能当Windows或所有场面性能保证。


## 最终证据

冻结后35套件全部通过，均exit=0、SCRIPT ERROR=0、ERROR=0；真实user目录哈希未变。文档站33项通过，版本元数据回归通过，源工程导入零错误。原始输出与逐套件矩阵见[validation目录](development/validation/v0.8.0-matrix.json)。

最终新模式渲染、寻路、战斗一起运行的采样见原始测试输出；只作单机描述。安装包启动和云端附件核对结果见下方。

## 人工与平台边界

真人30～60分钟、再开一局意愿、短时状态辨识、Windows实机和macOS公证未取得证据。整体真人体验不能标记PASS。本轮发布是开发预发布，用于收集下一阶段反馈；没有添加支付或商业定价。

补充验收：全部升级类型的当前/之后预览已逐条断言；真实续局主档/备份/临时档纳入隔离前后哈希；相关UI、续局及30分钟逻辑模拟复验通过。v0.7压力记录原文保留，本轮输出使用v0.8独立文件。

## 已完成发布

[GitHub v0.8.0](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.8.0)，发布时间UTC：2026-09-30T18:38:50Z。开发预发布，仓库保持私人可见，有访问权限的账号可下载。

标签、安装包和源码ZIP固定提交：`6b73b65f641c3275a51c1e7020ed74cd27eaa25e`，构建时dirty=false。主分支随后追加本发布证据，不移动标签、不重写历史。打包采用--export-only，复用已冻结通过的35套件和补充验收，绝不把跳过测试写成重新运行通过。

macOS DMG校验和有效，只读挂载后实际启动应用（Apple M4 / Compatibility）；8秒后发送正常退出事件，应用exit=0且零SCRIPT ERROR/ERROR。系统日志有sandbox_extension警告，AppleScript返回-128，但应用经过自身退出流程正常关闭。日志原文见[macOS启动记录](development/validation/v0.8.0-native-macos.txt)。Windows已验证PE32+ x86-64结构，未做Windows实机运行。源码ZIP来自git archive固定提交、CRC完整性通过，没有缓存或构建包。

六个附件的GitHub API digest、文件大小与本地SHA256逐项一致；发布前后两次核对。见[发布证据](development/validation/v0.8.0-publication.json)和[构建清单](development/validation/v0.8.0-build-manifest.json)。

| 附件 | 字节数 | SHA256 |
|---|---:|---|
| Emberwatch-v0.8.0-macos.dmg | 148578303 | `d1b4e9b1868def23207ec37a4f1822982fcff7b8e5355628fb9ae76e8f1ce051` |
| Emberwatch-v0.8.0-windows-x64.exe | 193897640 | `5b40b0149cb406b3580fb391f600c81e0cdb08ad06216a034d3ac97617089d4f` |
| Emberwatch-v0.8.0-source.zip | 201401765 | `b60e536573552dbdaea473ffd73d6639075ab8a041303b930bb400bc152377d8` |
| Release-report-v0.8.0.md | 4227 | `f11d18eda948302df326bc38419c1e6cd7ca822338c75ef5308fe7b386e89340` |
| manifest.json | 1837 | `df10f7a72a93b887256e9047fc4a2cf9c32cd803358431e1d8b43fa85e184b94` |
| SHA256SUMS.txt | 460 | `27f58f3602c5a0b0d0771ea22a3b93561cec6576d5c1b82ceca43829fd679afa` |

真人体验、Windows实机、短时动画辨识及macOS公证继续待验证，不影响本次开发预发布状态的真实性。

发布后文档站再次检查33项通过、零失败；原始输出见[发布后文档站验收](development/validation/v0.8.0-docsite-published.txt)。遵循只保留开发文件的要求，云端哈希确认后卸载镜像并删除本轮三个大型本地发布副本，共543877708字节；保留源码、素材、文档和小型校验日志，见[清理记录](development/validation/v0.8.0-local-cleanup.json)。
