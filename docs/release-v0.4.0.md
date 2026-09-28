# v0.4.0 本地验收记录

性质：**提交与合并之前的验收快照**（记录当时的隔离测试与修复复现过程；提交历史见 `git log`：
功能提交 `aed8301`、合并主线 hotfix 的 `604b231`）｜ 日期：2026-09-28 ｜ 引擎：Godot 4.7.2 Compatibility

## 一、隔离与安全（验收退回项的处理）

| 项目 | 结果 |
| --- | --- |
| 测试运行方式 | `python3 tools/test_isolated.py`：临时项目副本 + `user://` 指向 `EmberwatchSandbox-*`，跑完删除 |
| 非隔离保护 | `tests/isolate_guard.gd`：不在沙盒运行时直接 `quit(2)`，不做任何事 |
| 用户备份 | `tests/debug.gd` 只删除本次运行新建的 `user://debug-backup/*`，已有备份不动 |
| 真实存档校验 | 运行前后对 `story.cfg/achievements.cfg/audio.cfg/updates.cfg` 与 `debug-backup/` 计算 SHA256：一致（运行器每次打印） |
| 已知历史污染 | 2026-09-28 16:11 的旧运行曾把 v0.4.0 新成就的**默认字段**写入真实 `achievements.cfg`（无解锁进度变化），同次运行的 `debug-backup` 副本被删除；该文件当前内容与测试启动时载入的一致 |

## 二、自动检查

10 套件、1243 项，全部 0 SCRIPT ERROR、0 ERROR（详见 `docs/qa/测试与试玩.md`）。
其中与本次改动直接相关：`warnings`（幽灵红圈生命周期，先复现后修复）、`field`（灯链/誓言钟/同伴指令）、
`v040`（角色循环/道具/地图/组合刷怪/Boss 阶段/TTK/减速逃生/Tab 增量/新成就）、`runtime`（真实场景树冻结）。

## 三、修复复现证据

- 幽灵红圈：在沙盒副本里把 `charger.gd` 与 `arena_view.gd` 还原成旧写法后运行 `tests/warnings.gd`，
  3 项失败（“冲锋期间预警字段已全部归零”“冲锋结束后没有残留预警”“30 秒压力模拟里没有待机却带预警字段的敌人”）；
  使用修复后的代码 45 项全过。
- 运行期报错（v0.3.1 内）：`script error: invalid access to property 'animation' ... (beacon.gd)` 先复现 66 次，修复后 0 次。

## 四、未执行 / 未验证（截稿时的状态）

- 未做人工截图审阅（本机无视觉判断）；仅有 `tests/shots.gd` 的像素级检查（需 `--capture` 且需显示器）。
- Windows 实机、macOS 公证与签名、真人试玩与平衡实测均未进行（详见《测试与试玩》）。

## 五、最新本地导出事实（2026-09-28 补记）

- 提交：功能提交 `aed8301`、合并主线 hotfix 的合并提交 `604b231`（本文件其余部分记录的是**提交前**的验收过程）。
- 导出：在 `604b231` 上运行 `python3 tools/build.py --export-only`，产物落在 `builds/`，
  `builds/manifest.json` 记录 `commit=604b231`、`dirty=false`；该次使用 `--export-only`，
  **按设计跳过了复跑测试**（复用的是本文件第二节记录的隔离测试结果）。
- 产物状态：macOS DMG 与 Windows x64 EXE 已生成于本地 `builds/`；
  **尚未上传、尚未创建 Release、未打标签**；上传与发布由验收端执行。
- 本记录不声称公开成功，也不代替真人试玩与跨平台实机验证。
