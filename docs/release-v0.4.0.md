# v0.4.0 本地验收记录

日期：2026-09-28 ｜ 工作树：`feature/v0.3.1`（沿用同一分支，未提交、未打标签）｜ 引擎：Godot 4.7.2 Compatibility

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

## 四、未执行 / 未验证

- 未运行导出（DMG/EXE 由验收端执行）；`export_presets.cfg` 已指向 `Emberwatch-v0.4.0-*`。
- 未做人工截图审阅（本机无视觉判断）；仅有 `tests/shots.gd` 的像素级检查（需 `--capture` 且需显示器）。
- 未提交、未推送、未打标签、未创建 Release。
