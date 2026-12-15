# 代码手册 · 卷 5：测试与工具

> **自动生成，请勿手改。** 由 `python3 -m tools.docsite.codemanual` 从当前源码提取。
> 生成时间：2026-12-15T13:41:18+08:00 ｜ 基线提交：`d5c979f`（**有未提交改动**，本手册反映的是工作树内容。）
>
> 重新生成：`python3 tools/serve_docs.py --build`

测试与工具不是玩法代码，但决定了「改动是否被验证」。这一卷只给清单与函数表，不逐个展开——它们的用途由文件名与断言对象即可判断。

## 怎么读这一卷

每个函数固定给出十项：位置、用途、参数、返回值、调用时机、静态调用方、
关键算法与控制流、状态变化、边界条件、相关测试。其中：

- **用途**取自源码中紧邻函数定义的注释块。**源码没写注释的，这里如实写"源码未写注释"**，
  不代为编造。
- **静态调用方**来自全仓库文本匹配，**无法区分同名不同接收者的函数**。
  这是已知的度量缺陷（项目自己的 D-18 记录过同类错误），因此调用关系**必须点进源码确认**。
- **状态变化**只列出"写入了哪些本文件成员变量"，不声称写入了什么值。

---

## 测试套件 `tests/`

共 60 个文件、317 个函数。

运行方式（隔离沙盒，绝不写真实存档）：

```bash
python3 tools/test_isolated.py                     # 全部默认套件
python3 tools/test_isolated.py --suites smoke,field  # 指定套件
```

| 文件 | 行数 | 函数 | 继承 | 系统 |
| --- | ---: | ---: | --- | --- |
| `tests/achievements.gd` | 483 | 9 | `SceneTree` | 其他 |
| `tests/acts.gd` | 467 | 11 | `SceneTree` | 其他 |
| `tests/art_ground.gd` | 375 | 8 | `SceneTree` | 其他 |
| `tests/campaign_flow_v08.gd` | 50 | 3 | `SceneTree` | 其他 |
| `tests/campaign_perf_v08.gd` | 33 | 2 | `SceneTree` | 其他 |
| `tests/campaign_ttk_v08.gd` | 43 | 3 | `SceneTree` | 其他 |
| `tests/campaign_v08.gd` | 109 | 4 | `SceneTree` | 其他 |
| `tests/campaign_v08_shots.gd` | 35 | 3 | `SceneTree` | 其他 |
| `tests/capture.gd` | 219 | 5 | `SceneTree` | 其他 |
| `tests/completion_v010.gd` | 84 | 3 | `SceneTree` | 其他 |
| `tests/debug.gd` | 328 | 5 | `SceneTree` | 其他 |
| `tests/dialogue_ui.gd` | 594 | 9 | `SceneTree` | 其他 |
| `tests/difficulty.gd` | 833 | 12 | `SceneTree` | 其他 |
| `tests/drop_perf.gd` | 84 | 3 | `SceneTree` | 其他 |
| `tests/expansion.gd` | 470 | 5 | `SceneTree` | 其他 |
| `tests/features_v010.gd` | 99 | 3 | `SceneTree` | 其他 |
| `tests/features_v010_shots.gd` | 38 | 3 | `SceneTree` | 其他 |
| `tests/features_v012.gd` | 91 | 3 | `SceneTree` | 其他 |
| `tests/features_v09.gd` | 88 | 4 | `SceneTree` | 其他 |
| `tests/features_v09_shots.gd` | 25 | 3 | `SceneTree` | 其他 |
| `tests/field.gd` | 576 | 9 | `SceneTree` | 其他 |
| `tests/gems.gd` | 39 | 3 | `SceneTree` | 其他 |
| `tests/hotpath_profile_v012.gd` | 28 | 2 | `SceneTree` | 其他 |
| `tests/hud_regression.gd` | 71 | 4 | `SceneTree` | 其他 |
| `tests/hud_v011.gd` | 78 | 3 | `SceneTree` | 其他 |
| `tests/interwoven.gd` | 160 | 5 | `SceneTree` | 其他 |
| `tests/interwoven_shots.gd` | 30 | 3 | `SceneTree` | 其他 |
| `tests/interwoven_soak.gd` | 47 | 2 | `SceneTree` | 其他 |
| `tests/isolate_guard.gd` | 61 | 3 | `RefCounted` | 其他 |
| `tests/markers_v012.gd` | 66 | 3 | `SceneTree` | 其他 |
| `tests/metrics.gd` | 212 | 5 | `SceneTree` | 其他 |
| `tests/metrics_probe.gd` | 279 | 9 | `SceneTree` | 其他 |
| `tests/music_live_v010.gd` | 36 | 3 | `SceneTree` | 其他 |
| `tests/overlay.gd` | 304 | 12 | `SceneTree` | 其他 |
| `tests/pacing.gd` | 419 | 14 | `SceneTree` | 其他 |
| `tests/perf_probe.gd` | 222 | 6 | `SceneTree` | 其他 |
| `tests/player_feedback.gd` | 55 | 4 | `SceneTree` | 其他 |
| `tests/progression.gd` | 66 | 3 | `SceneTree` | 其他 |
| `tests/quit_smoke.gd` | 20 | 2 | `SceneTree` | 其他 |
| `tests/readability_perf_v010.gd` | 50 | 3 | `SceneTree` | 其他 |
| `tests/readability_perf_v011.gd` | 50 | 3 | `SceneTree` | 其他 |
| `tests/repro.gd` | 156 | 7 | `SceneTree` | 其他 |
| `tests/repro_rest.gd` | 165 | 10 | `SceneTree` | 其他 |
| `tests/runtime.gd` | 264 | 7 | `SceneTree` | 其他 |
| `tests/runtime_freeze.gd` | 224 | 7 | `SceneTree` | 其他 |
| `tests/sandbox_guard.gd` | 107 | 4 | `SceneTree` | 其他 |
| `tests/shots.gd` | 111 | 7 | `SceneTree` | 其他 |
| `tests/smoke.gd` | 255 | 4 | `SceneTree` | 其他 |
| `tests/stability_v012.gd` | 114 | 4 | `SceneTree` | 其他 |
| `tests/state_vocab.gd` | 149 | 5 | `SceneTree` | 其他 |
| `tests/story.gd` | 419 | 10 | `SceneTree` | 其他 |
| `tests/terrain.gd` | 76 | 3 | `SceneTree` | 其他 |
| `tests/theme_shots.gd` | 82 | 3 | `SceneTree` | 其他 |
| `tests/ttk.gd` | 559 | 14 | `SceneTree` | 其他 |
| `tests/tutorial.gd` | 414 | 10 | `SceneTree` | 其他 |
| `tests/v040.gd` | 416 | 4 | `SceneTree` | 其他 |
| `tests/v041_shots.gd` | 129 | 5 | `SceneTree` | 其他 |
| `tests/v060_shots.gd` | 171 | 4 | `SceneTree` | 其他 |
| `tests/warnings.gd` | 205 | 3 | `SceneTree` | 其他 |
| `tests/weapon_input_v010.gd` | 65 | 4 | `SceneTree` | 其他 |

## 工具 `tools/`

共 1 个文件、1 个函数。（`tools/docsite/` 是本地文档站自身，`tools/serve_docs.py` 是启动器。）

| 文件 | 行数 | 函数 | 继承 | 系统 |
| --- | ---: | ---: | --- | --- |
| `tools/build_animations.gd` | 31 | 1 | `SceneTree` | 其他 |
