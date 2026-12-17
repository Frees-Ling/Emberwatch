# 断灯城门 · 交接与资源索引

**状态：A 批在审阅分支，B 批停工；完成的资源在审阅分支隔离保管。** 未合并、未发布、未打包、未启动游戏。是否恢复开发由项目所有者决定。

## A 批：可审阅

- 审阅分支 [polish/watchfolio-20261217](https://github.com/Frees-Ling/Emberwatch/tree/polish/watchfolio-20261217)，提交 [7d0f2e0](https://github.com/Frees-Ling/Emberwatch/commit/7d0f2e00aff261e7259c04296f09f83755615823)，main 仍为 e3e6541。基准、流程、引用及验收边界见[首章切片设计](../plans/first-watch-vertical-slice.md)。先前独立蓄力修复为 bf2a7da。
- 切片在新开岚线完整篇章启用：默认无档首战两次确认，折叠设置，HUD 收拢，六幕和原路线结局抉择保留。原续档不改任务。素材缺失会回退已存在的旧资源。
- 本机 Godot **4.8.stable.official.6b1d9928d** 仅解析 165 份脚本及最终 8 个目标；离线检查覆盖 6 幕、4 项场地门槛、3 个可选事件和 4 张素材。未运行任何场景或夹具；平衡、手感、实际时长和实机画面仍未验证。

以下源文件均在 `assets/generated/first-watch/`。四个本地 `.import` 均指向实际观察到的非空 `.godot/imported/*.ctex`；大小如下。**本轮独立终端全项目导入没有成功完成并留下完整日志**，不能记为全项目导入通过。没打开或运行游戏，未出新包。

| 源文件 | 作用 | 规格 | 本机纹理产物 |
|---|---|---|---:|
| `gate-cover.webp` | 标题首选封面 | 1280×800 | 800,950 B |
| `gate-floor.png` | 首章低对比可平铺地面 | 512×512 | 238,366 B |
| `lan.png` | 岚的首章静态动作底图 | 256×256 RGBA | 33,310 B |
| `crawler.png` | 灰烬爬行者的首章静态动作底图 | 256×256 RGBA | 41,788 B |

A 的原图、尺寸及 SHA-256 可对照 `builds/first-watch-static-review/art-sha256.txt`。四个 A 导入边车各核对来源 MD5 和实际纹理，另提交本轮新脚本 `scripts/systems/first_watch.gd.uid`；纹理缓存二进制本身不进 Git。既有 93 份不相关的 4.8 迁移文件（91 个历史图集边车与 `project.godot`、`scenes/main.tscn`）按内容哈希复核未改，也未暂存；旧的七个 UID 保留本机。当前本地与远端工程元数据并不相同，正式迁移仍须单独审查。

## B 批：敌人图集隔离存档，未接入

| 内容 | 保留位置 | 已有证据和限制 |
|---|---|---|
| 灰烬爬行者动作图集 | `assets/generated/first-watch/animation/crawler-actions.png`；预览 `builds/preview/crawler-actions-contact-sheet.png` | 512×768 RGBA，19 个非空动作格、5 个透明空位；源和归档逐字节一致；SHA-256 `e2882accf0b2e86d300c0722d8495fa9c4534e27e8458d3ee5b6cc06fea2aef5`。 |
| 疾行者动作图集 | `assets/generated/first-watch/animation/runner-actions.png`；预览 `builds/preview/runner-actions-contact-sheet.png` | 相同尺寸和格数；SHA-256 `34d1cc8b8d05b342816c349dc531935da87ff1d5335fba743c8a5db0e4fa06a9`。 |
| 岚的动作源稿 | `builds/first-watch-handoff/lan-source-draft/` | 上半原图 18/18 分片无损复原为 `lan-upper-source.png`，1254×1254，已校验 PNG CRC；下半保留原有 16/19 分片，缺 011、014、015，不拼接。转换器仅作为 `prepare-draft.py.txt` 保存，未运行；未形成岚的动作图集。由本轮美术分工原创，延续 A 批原画。 |
| 代码草案与校验 | 本机 `builds/first-watch-handoff/local-code-draft/{actor-base.gd,actor-base.patch}`；校验器 `tools/check_character_atlases.py` | B 草案源与差异均留存，活跃脚本已复原至 A；无动作加载器和游戏接线。敌人图集目录以 `.gdignore` 明确隔离，不进入资源导入。游戏仍只接 A 批原画。 |

离线复核命令：`python3 -B tools/check_character_atlases.py crawler runner`。检查 PNG/透明格、动作格占用与边缘，不表示动作已经在引擎里播放。若以后恢复工作，先补齐岚源稿和缓存/脚底锚点接线，再依风险从无场景资源检查起步；没有另行许可仍不运行实机、不发布。

**停工、交接、可重新打开编辑器。** 本文、离线校验器与两个完整敌人图集保存到审阅分支，不合并至 main。岚的未完成图片分片和 B 代码草案仅在本机归档，未上传，不写入游戏包。
