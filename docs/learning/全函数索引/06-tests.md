# 全函数索引 · 06 — `tests/`

> 本卷扫描时间：2026-09-29 15:37 CST（**首次**）／2026-09-29 15:46 CST（**复扫，本卷以此为准**）｜ 工作树 HEAD：97e44c0 ｜ 分支：feature/v0.6.0-difficulty-depth
> 未提交变动：tests/ttk.gd、tests/difficulty.gd、tests/metrics.gd 与 tools/test_isolated.py 正被并发修改；本索引以**最后一次扫描**的工作树版本为准。
> v0.6.0 仍在开发中；**断言条数会随开发变化**，请以实际运行输出为准，本卷不写死断言总数。

**关于 `git status --porcelain -- tests tools` 的说明**：本机 git CLI 因 Xcode 许可协议未同意而无法执行
（`You have not agreed to the Xcode license agreements`，退出码 69），因此 porcelain 核实**未能跑成**。
HEAD 改为直接读 worktree 的 gitdir 元数据取得：

- `/Users/freesling/Develop/GameTest/Emberwatch-v0.6.0/.git` → `gitdir: …/worktrees/Emberwatch-v0.6.0`
- worktree `HEAD` → `ref: refs/heads/feature/v0.6.0-difficulty-depth`
- commondir `refs/heads/feature/v0.6.0-difficulty-depth` → `97e44c06ec3446bdd2c8a6427b9c99769a3a3488`

与卷首模板给出的 `97e44c0` 一致。**「并发修改」一栏沿用了任务书的口径**，未由 git 二次证实。

---

## 一、本卷覆盖

`rg -n "^\s*(static\s+)?func " tests` 实测合计 **224** 个函数（任务书给定 223，差 1，见下节「不一致登记」）。

| # | 文件 | 函数数 | 所属套件 |
|---|------|-------:|---------|
| 1 | `tests/achievements.gd` | 9 | DEFAULT |
| 2 | `tests/acts.gd` | 11 | DEFAULT |
| 3 | `tests/art_ground.gd` | 8 | DEFAULT |
| 4 | `tests/capture.gd` | 5 | CAPTURE |
| 5 | `tests/debug.gd` | 5 | DEFAULT |
| 6 | `tests/dialogue_ui.gd` | 9 | DEFAULT |
| 7 | `tests/difficulty.gd` | 12 | DEFAULT（**并发修改中**） |
| 8 | `tests/expansion.gd` | 5 | DEFAULT |
| 9 | `tests/field.gd` | 8 | DEFAULT |
| 10 | `tests/isolate_guard.gd` | 3 | **不单独成套件**（被全部 31 个测试 preload） |
| 11 | `tests/metrics.gd` | 5 | DEFAULT（**并发修改中**） |
| 12 | `tests/metrics_probe.gd` | 9 | **不在 test_isolated 套件表里**（由 `tools/difficulty_report.py` 驱动） |
| 13 | `tests/overlay.gd` | 12 | DEFAULT |
| 14 | `tests/pacing.gd` | 14 | DEFAULT |
| 15 | `tests/perf_probe.gd` | 6 | RENDER |
| 16 | `tests/quit_smoke.gd` | 2 | DEFAULT |
| 17 | `tests/repro.gd` | 7 | RENDER + DIAGNOSTIC |
| 18 | `tests/repro_rest.gd` | 10 | RENDER + DIAGNOSTIC |
| 19 | `tests/runtime.gd` | 7 | DEFAULT |
| 20 | `tests/runtime_freeze.gd` | 6 | DEFAULT |
| 21 | `tests/sandbox_guard.gd` | 4 | DEFAULT（列表首位） |
| 22 | `tests/shots.gd` | 7 | CAPTURE |
| 23 | `tests/smoke.gd` | 4 | DEFAULT |
| 24 | `tests/state_vocab.gd` | 5 | DEFAULT |
| 25 | `tests/story.gd` | 10 | DEFAULT |
| 26 | `tests/theme_shots.gd` | 3 | CAPTURE + RENDER |
| 27 | `tests/ttk.gd` | 14 | DEFAULT（**并发修改中**） |
| 28 | `tests/tutorial.gd` | 10 | DEFAULT |
| 29 | `tests/v040.gd` | 4 | DEFAULT |
| 30 | `tests/v041_shots.gd` | 5 | RENDER |
| 31 | `tests/v060_shots.gd` | 4 | RENDER |
| 32 | `tests/warnings.gd` | 3 | DEFAULT |
| | **合计** | **226** | |

> 本卷条数 = 重新扫描（2026-09-29 15:46 CST，工作树 HEAD 97e44c0）的函数总数；
> `tests/ttk.gd`、`tests/difficulty.gd`、`tests/metrics.gd` 当时仍被并发修改，之后可能继续增长。
> 重新核对的命令：`rg -c '^\s*(static\s+)?func ' tests/*.gd`。

**不在本卷**：`tools/build_animations.gd`（属于 tools/，另有分卷）。

### 不一致登记

任务书给出的清单是 223。本卷先后扫过两次，两次都不等于 223：

| 扫描轮次 | `rg` 实测总计 | `tests/ttk.gd` | 说明 |
|---------|-------------:|---------------:|------|
| 第一次（15:37） | 224 | 12 | 任务书写 11，实测 12，差额 1 由 `ttk.gd` 造成；其余 31 个文件逐一吻合。 |
| 第二次（15:46） | **226** | **14** | `ttk.gd` 新增 `settle_transient()` 与 `baseline_build()` 两条，其余 31 个文件**无增减**。 |

**两轮之间唯一发生变化的文件是 `tests/ttk.gd`**（第一次扫描时它还是未跟踪的新文件，正在被并发编写）。
逐文件键值差分（`file::func` 粒度）结果为：新增 2 条、删除 0 条，全部落在 `tests/ttk.gd`。

`tests/difficulty.gd` 与 `tests/metrics.gd` 虽在并发修改名单中，但**本卷两次读取的内容一致**
（`difficulty.gd` 两次都是 833 行、12 个函数，`TERMINAL_STATES` 都含 `"help"`）。任务书提到的
「`difficulty.gd` 新增 `settle_transient()`」发生在**本卷第一次扫描之前**，因此第一版就已经收录，
不算漏项。

---

## 二、套件名 → 测试文件 → 函数数 对照表

`tools/test_isolated.py` 里，套件名与文件名是**一对一**的：套件 `X` 跑的就是 `tests/X.gd`
（见 `run_suite()`：`script = f"tests/{suite}.gd"`）。所以「套件名 → 测试文件」没有映射表，只有**分组**。

### 2.1 `DEFAULT_SUITES`（22 个，无参数运行时全跑；除 `perf_probe` 外一律 `--headless`）

| 套件名 | 测试文件 | 函数数 |
|--------|---------|-------:|
| `sandbox_guard` | `tests/sandbox_guard.gd` | 4 |
| `art_ground` | `tests/art_ground.gd` | 8 |
| `state_vocab` | `tests/state_vocab.gd` | 5 |
| `smoke` | `tests/smoke.gd` | 4 |
| `expansion` | `tests/expansion.gd` | 5 |
| `story` | `tests/story.gd` | 10 |
| `achievements` | `tests/achievements.gd` | 9 |
| `runtime` | `tests/runtime.gd` | 7 |
| `runtime_freeze` | `tests/runtime_freeze.gd` | 6 |
| `debug` | `tests/debug.gd` | 5 |
| `field` | `tests/field.gd` | 8 |
| `warnings` | `tests/warnings.gd` | 3 |
| `v040` | `tests/v040.gd` | 4 |
| `pacing` | `tests/pacing.gd` | 14 |
| `acts` | `tests/acts.gd` | 11 |
| `dialogue_ui` | `tests/dialogue_ui.gd` | 9 |
| `overlay` | `tests/overlay.gd` | 12 |
| `tutorial` | `tests/tutorial.gd` | 10 |
| `difficulty` | `tests/difficulty.gd` | 12 |
| `ttk` | `tests/ttk.gd` | 14 |
| `metrics` | `tests/metrics.gd` | 5 |
| `quit_smoke` | `tests/quit_smoke.gd` | 2 |
| | **小计** | **163** |

`sandbox_guard` 被刻意放在**最前面**，源码注释写明理由：它断言的是「隔离判定本身」是否仍然成立，
其余套件全部跑在它保护的前提下，且它纯断言、不启动游戏、开销可忽略。

### 2.2 `CAPTURE_SUITES`（3 个，仅 `--capture` 时追加）

| 套件名 | 测试文件 | 函数数 |
|--------|---------|-------:|
| `capture` | `tests/capture.gd` | 5 |
| `theme_shots` | `tests/theme_shots.gd` | 3 |
| `shots` | `tests/shots.gd` | 7 |
| | **小计** | **15** |

`shots` 本身不截图，它**读** `capture` 产出的 PNG 做像素级自动检查，因此必须排在 `capture` 之后。

### 2.3 `RENDER_SUITES`（6 个，用真实渲染器跑、且产出的 PNG 会被回写仓库）

| 套件名 | 测试文件 | 函数数 | 备注 |
|--------|---------|-------:|------|
| `repro` | `tests/repro.gd` | 7 | 同时是 DIAGNOSTIC |
| `repro_rest` | `tests/repro_rest.gd` | 10 | 同时是 DIAGNOSTIC |
| `v041_shots` | `tests/v041_shots.gd` | 5 | |
| `v060_shots` | `tests/v060_shots.gd` | 4 | |
| `theme_shots` | `tests/theme_shots.gd` | 3 | 与 CAPTURE 两处都出现（见下） |
| `perf_probe` | `tests/perf_probe.gd` | 6 | 性能探针**必须**真实渲染 |
| | **小计** | **35** | |

- `theme_shots` 必须在 `CAPTURE_SUITES` 与 `RENDER_SUITES` **两处都出现**：在 CAPTURE 里才会被
  `--capture` 带上，在 RENDER 里才会用真实渲染器跑、并把四张主题图回写。
- `perf_probe` 进 RENDER 的理由写在源码里：`--headless` 的 dummy 驱动下绘制调用与显存全是 0。
- 渲染类套件产出的 PNG 按 **mtime 差分**回写仓库（`run_suite()` 的 `pngs_before` 快照），
  只回写本套件新产出或改写过的那些——早先"沙盒里全部 PNG"的写法会把同轮先前套件的图一并倒回，
  而截图不是逐字节可复现的，结果是每跑一次 `--capture` 就脏 16 张已提交的图。

### 2.4 `DIAGNOSTIC_SUITES`（2 个）

| 套件名 | 测试文件 | 函数数 | 判定口径 |
|--------|---------|-------:|---------|
| `repro` | `tests/repro.gd` | 7 | 不产 PASS 行，**不参与 PASS 判定**，但仍按错误判定（崩溃或 ERROR 一样算失败） |
| `repro_rest` | `tests/repro_rest.gd` | 10 | 同上 |

这两个脚本自己声明"不代表修复结论"，只做观察与记录。

### 2.5 不在任何套件列表里的两个文件

| 文件 | 函数数 | 真实驱动方式 |
|------|-------:|-------------|
| `tests/isolate_guard.gd` | 3 | 被其余 **31 个** `tests/*.gd` 以 `preload("res://tests/isolate_guard.gd")` 引用，不单独作为套件运行。 |
| `tests/metrics_probe.gd` | 9 | 由 `tools/difficulty_report.py --observed` 驱动：该脚本 `import test_isolated`（复用隔离流程，不复制一份）、`PROBE_SUITE = "metrics_probe"`、调 `iso.prepare_project(...)` 后自行跑，解析它打印的 `METRICS-JSON` / `METRICS-ACT-JSON` 行。**不能**用 `tools/test_isolated.py --suites metrics_probe` 之外的方式直接 `--script` 启动（会被护栏拒绝，见下节）。 |

### 2.6 校验命令

```bash
# 全量（22 个 DEFAULT 套件）
python3 tools/test_isolated.py

# 单套件或多套件
python3 tools/test_isolated.py --suites story
python3 tools/test_isolated.py --suites smoke,field

# 额外跑截图并回写 docs/*.png
python3 tools/test_isolated.py --capture

# 保留临时目录便于排查
python3 tools/test_isolated.py --suites repro --keep

# 打开完整输出 / 放大失败回显（环境变量开关）
EMBERWATCH_RAW=1 python3 tools/test_isolated.py --suites ttk
EMBERWATCH_TAIL=400 python3 tools/test_isolated.py --suites difficulty
EMBERWATCH_METRICS=1 python3 tools/test_isolated.py --suites metrics
EMBERWATCH_PROBE_RAW=1 python3 tools/test_isolated.py
```

`tools/build.py` 的 `isolated-tests` 步骤就是 `sys.executable tools/test_isolated.py`，所以发布流程默认跑全量。

---

## 三、`tests/isolate_guard.gd` 与 `tests/sandbox_guard.gd` 的作用

### 3.1 为什么直接跑 `Godot --script tests/xxx.gd` 会被拒绝

这是**故意设计**的，且背后有真实事故记录（见 `tests/isolate_guard.gd` 与 `tools/test_isolated.py` 的文档注释）：

1. **事故背景**：两个工作树共用同一个 `user://`
   （`~/Library/Application Support/Godot/app_userdata/余烬守夜人 · Emberwatch`）。
   测试脚本一旦写真实档案（`story.cfg` / `achievements.cfg` / `debug-backup/`），
   就会污染开发者的真实进度。仅靠"测试开始时 `persist = false`"不够——
   `main._ready()` 在测试代码**之前**就运行过，且测试可能忘记设置。

2. **两道防线**：
   - `tests/isolate_guard.gd` 的 `require_sandbox()` 在**每个**套件入口第一行被调用。
     它只回答一个问题：**`user://` 是不是沙盒路径**（目录名是否以 `EmberwatchSandbox-` 开头）。
     不是 → `push_error("FAIL: … 未在隔离环境运行，已中止")`、打印指引、
     `Engine.get_main_loop().quit(2)`，并返回 `false`，调用方必须直接 `return`。
   - `.claude/hooks/guard-isolation.py`：另一道仓库级钩子。

3. **为什么判定只看路径、不看环境变量**：`isolate_guard.gd` 此前有一条**纯环境变量自证**分支——
   `EMBERWATCH_TEST_SANDBOX` 非空即返回 `true`。于是

   ```
   EMBERWATCH_TEST_SANDBOX=1 godot --path <真实仓库> --script tests/smoke.gd
   ```

   能同时穿透护栏与钩子两道防线，把测试写进开发者真实 `user://`（AGENTS.md 红线，**已真实发生过一次**）。
   该分支已被删除，且 `OS.get_environment` 在 `isolate_guard.gd` 的代码里被彻底禁用（有静态守卫钉住）。

4. **沙盒是怎么建立的**：`tools/test_isolated.py` 的 `build_sandbox()` 把整个项目复制到私有临时目录
   （清掉 `*.uid` / `.godot` / `__pycache__`），把副本 `project.godot` 里的
   `config/name` 改成 `EmberwatchTestSandbox`，并加上
   `config/use_custom_user_dir=true` + `config/custom_user_dir_name="EmberwatchSandbox-<时间戳>-<pid>"`。
   于是副本里 `OS.get_user_data_dir()` 就指向沙盒目录，`require_sandbox()` 通过。
   跑完 `shutil.rmtree` 删掉临时项目与沙盒目录。

5. **因此**：`require_sandbox()` 的前缀常量 `SANDBOX_PREFIX := "EmberwatchSandbox-"` 必须与
   `build_sandbox()` 的 `sandbox_name` 保持一致；两者若漂移，**所有**套件都会在 `require_sandbox`
   处立刻失败（响亮的失败，不是静默放行）。

### 3.2 分工

| 文件 | 角色 | 是否跑真实场景 | 是否碰 `user://` |
|------|------|---------------|-----------------|
| `tests/isolate_guard.gd` | 被 preload 的**库**：提供 `_is_sandbox_path()` / `is_sandbox()` / `require_sandbox()`。3 个 `static func`，无 `run()`，不 `extends SceneTree`（`extends RefCounted`）。 | 否 | 只读 `OS.get_user_data_dir()` |
| `tests/sandbox_guard.gd` | **套件**（`DEFAULT_SUITES` 首位）：断言"隔离判定本身"是否仍然成立。 | 否（纯断言，不实例化主场景、不启动模拟） | 完全不碰 |

`tests/sandbox_guard.gd` 存在的**首要理由**是那条静态守卫：运行时断言覆盖不到
「有人又写了一个只看环境变量的分支」这种情况——所以它**真的去读 `isolate_guard.gd` 的源码**，
逐行剔除整行注释后断言代码里不再出现 `EMBERWATCH_TEST_SANDBOX`、不出现 `OS.get_environment`、
且仍保留显式的 `SANDBOX_PREFIX` 常量。

> 两个文件共同的设计原则（写在注释里）：**验证安全机制的测试，不能自己成为风险。**

---

## 四、逐文件逐函数索引

约定：

- **签名**一栏照抄源码标注；源码未标注类型/返回值时写「源码未声明」（GDScript 允许省略，本仓库多数测试脚本省略）。
- **被测试源码**指该测试真正断言的生产代码位置。
- 除非特别说明，所有套件的**主流程函数**都是 `run()`，由同文件 `_initialize()` 通过
  `call_deferred("run")` 启动（`call_deferred` 是为了让 `SceneTree` 初始化完毕、`root` 可用）。
- 所有套件的退出方式一致：`quit(0 if failures == 0 else 1)`，并打印一行
  `("<PASS"|"FAIL") + ": N <suite> checks"`，多数还打印 `XXX-CLEAN: checks=N failures=M` 供验收端扫描。

---

### 1. `tests/achievements.gd` — 9 个函数

成就系统专项检查：数据完整性、旧档迁移、幂等与防刷、剧透隐藏、总成就门槛、
由 `StoryGraph` 真实事件触发、独立页面与键鼠筛选。全部离线运行。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`（`extends SceneTree` 的入口回调）
- **功能与适用状态**：套件入口。先 `Isolate.require_sandbox("achievements")`，不通过就直接返回（退出码由护栏给 2）；通过则 `call_deferred("run")`。
- **调用方 / 触发入口**：由 Godot 引擎在 `SceneTree` 建立时自动调用。触发命令：`python3 tools/test_isolated.py --suites achievements`。
- **执行原理 / 关键分支**：唯一分支是沙盒判定。复杂度 O(1)。
- **状态与副作用**：不写 `user://`（写盘发生在 `run()` 里，且写的是 `user://test-achievements-*.cfg`）。无 PNG。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites achievements` → `_initialize` → `run`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/achievement_system.gd`、`scripts/systems/story_graph.gd`；套件 `achievements`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`（源码未声明返回类型外的其它标注；此处返回类型显式写了 `-> void`）
- **功能与适用状态**：本套件统一的**断言原语**（一个检查项）。`checks += 1`；失败则 `failures += 1` 并 `push_error("FAIL: " + message)`。
- **调用方 / 触发入口**：只被同文件的 `run()` 与 `walk_path_to_ending()` 调用，共约 90 处。
- **执行原理 / 关键分支**：数值/结构断言，不做真实帧断言。失败不中断执行（**继续跑完**，把所有失败一次报全）。复杂度 O(1)。
- **状态与副作用**：不写盘、无 PNG。失败时只 `push_error`，最终由 `run()` 末尾的 `quit(1)` 体现退出码。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites achievements` → `_initialize` → `run` → 约 90 次 `check`。
- **相关测试 / 调试办法**：断言文本本身就是失败定位依据；`EMBERWATCH_RAW=1` 可见完整输出。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。9 个小节，依次为：① 目录完整性；② 旧档迁移与不撤回；③ 幂等与防刷；④ 剧透隐藏；⑤ 总成就门槛；⑥ 章节图可达性不再静默截断；⑦ 游戏内真实事件触发（最重，走完整岚线）；⑧ 独立成就页面；⑨ 持久化往返。
- **调用方 / 触发入口**：`_initialize()` 通过 `call_deferred("run")` 调用。
- **执行原理 / 关键分支**：
  - 第 1–6 节是**数据/纯单元断言**：读 `res://data/achievements.json`、`res://data/story.json`，直接 `System.new(catalog, path)` 构造成就系统。
  - 第 7 节起 `load("res://scenes/main.tscn").instantiate()` 并 `root.add_child(game)`，跑**真实 SceneTree**；
    `await process_frame` 后 `game.set_physics_process(false)` 关掉引擎驱动，改由测试手工调用。
  - 有固定路径走查：`route_paths` 字典给出 3 条路线 × 3 种结局的完整选项链，逐条 `walk_path_to_ending`。
  - 第 6 节故意构造一个 13 节点 × 3 选项的"路径爆炸"图，断言 `reachability()` 会**显式报告截断**
    （`big_reach.truncated == true`）且 `validate()` 把它当问题上报。
  - 复杂度：整轮需生成 9 个结局、走数十章战斗结算，是本仓库最重的套件之一（源码无超时看门狗，靠 `test_isolated.py` 的 900 秒 `timeout`）。
- **状态与副作用**：
  - 写 `user://` 下的**测试专用**文件，全部在 `run()` 内删除：
    `user://test-achievements-migration.cfg`、`user://test-achievements-revoked.cfg`、
    `user://test-achievements-flush.cfg`、`user://test-achievements-meta.cfg`、
    `user://test-achievements-roundtrip.cfg`、`user://test-achievements-not-written.cfg`。
  - 全程 `game.archive.persist = false`、`game.achievements.persist = false`。**不写真实 `story.cfg` / `achievements.cfg`**。
  - 无 PNG 产出。
  - 失败：`push_error` 逐条报，末尾 `quit(1)`；成功 `quit(0)`。退出前显式 `game.audio.shutdown()` + `queue_free()`（避免 Ogg 资源在退出时残留并报 ERROR）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites achievements` → `_initialize` → `run` → `settle` / `finish_chapter` / `drain_choices` / `walk_path_to_ending` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/achievement_system.gd`（`record` / `grant` / `count` / `is_unlocked` / `is_spoiler_locked` / `display_name` / `display_description` / `in_category` / `totals` / `unlocked_date` / `progress_text` / `_context_matches`）、`scripts/systems/story_graph.gd`（`declared_achievements` / `reachability` / `validate`）、`res://data/achievements.json`。套件 `achievements`。

#### `func key_event(code: int) -> InputEventKey:`
- **签名**：`func key_event(code: int) -> InputEventKey:`（源码未写 `-> InputEventKey`，用尾冒号声明返回类型）
- **功能与适用状态**：**工具函数**。构造一个"按下"的 `InputEventKey`，供成就页键盘滚动 / Esc 返回的检查使用。
- **调用方 / 触发入口**：只被 `run()` 第 8 节调用 2 次（`page._unhandled_input(key_event(KEY_DOWN))`、`page._unhandled_input(key_event(KEY_ESCAPE))`）。
- **执行原理 / 关键分支**：纯构造，无分支。注意它**直接调用** `_unhandled_input`，绕过真实事件分发（对比 `tests/acts.gd` 的 `press_key` 走 `root.push_input`）。复杂度 O(1)。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites achievements` → `run()` 第 8 节 → `key_event(KEY_DOWN)`。
- **相关测试 / 调试办法**：断言对象是 `scripts/ui/achievement_page.gd` 的 `_unhandled_input`。套件 `achievements`。

#### `func settle() -> void`
- **签名**：`func settle() -> void`
- **功能与适用状态**：**流程推进工具函数**。推进章节卡、过场与剧情页，直到进入可操作状态（`choosing` / `playing` / `ending` / `lost`）。循环上限 24 次。
- **调用方 / 触发入口**：`run()` 的 `start` lambda 里、以及 `drain_choices()` / `fast_forward()` / `finish_chapter()` / `walk_path_to_ending()` 内部调用。
- **执行原理 / 关键分支**：按状态分流——`transition_pending()` → `skip_transition()`；`playing_dialogue()` → `skip_dialogue()`；`upgrade` → `choose_upgrade(0)`；`relic` → `decline_relic()`；`story` → `resume()`；其余直接 `return`。命中终态（`choice` / `ending` / `lost` / `won` / `menu` / `achievements`）立即返回。复杂度 O(24)。
- **状态与副作用**：改变 `game.state`（推进流程），不写盘。**不 `await`**，因此是同步的。
- **调用例子或最短调用链**：`… --suites achievements` → `run()` → `settle()`。
- **相关测试 / 调试办法**：对应 `scripts/main.gd` 的状态机与 `scripts/ui/game_ui.gd` 的 `intro_pending()` / `transition_pending()` / `playing_dialogue()`。套件 `achievements`。

#### `func drain_choices() -> void`
- **签名**：`func drain_choices() -> void`
- **功能与适用状态**：**工具函数**，`settle()` 的同义包装，语义是"把抉择页之后的一切面板推完"。
- **调用方 / 触发入口**：只被 `run()` 第 7 节调用 4 次（`drain_choices()`）。
- **执行原理 / 关键分支**：直接 `settle()`，无额外逻辑。复杂度同 `settle`。
- **状态与副作用**：同 `settle`。
- **调用例子或最短调用链**：`… --suites achievements` → `run()` → `drain_choices()` → `settle()`。
- **相关测试 / 调试办法**：同 `settle`。套件 `achievements`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**，同样只是 `settle()` 的别名。此处**没有任何调用点**（源码里定义后未被使用，属冗余包装）。
- **调用方 / 触发入口**：在 `tests/achievements.gd` 内**无调用方**。
- **执行原理 / 关键分支**：`settle()`。复杂度 O(24)。
- **状态与副作用**：同 `settle`。
- **调用例子或最短调用链**：无（未被调用）。
- **相关测试 / 调试办法**：如需清理，可直接删除而不影响本套件；但删除前请确认 `rg -n "fast_forward" tests/achievements.gd` 仍只有定义处。套件 `achievements`。

#### `func finish_chapter() -> void`
- **签名**：`func finish_chapter() -> void`
- **功能与适用状态**：**流程推进工具函数**，直接达成当前章节目标。v0.5 起一章有 6 幕（含休整与守卫），必须逐幕推完，循环上限 32 次。
- **调用方 / 触发入口**：被 `run()` 第 7 节直接调用 3 次，并被 `walk_path_to_ending()` 每章调用一次。
- **执行原理 / 关键分支**：
  - 先 `settle()` 进入 `playing`（`chapter_cleared` 只在真实战斗状态结算）。
  - 循环内：`rest` → `choose_rest(-1)`；`upgrade` → `choose_upgrade(0)`；非 `playing` 则再 `settle()` 一次并检查。
  - 决斗幕用 `game.director.mark_target_down()`；其它幕直接写 `act_elapsed = 99999.0`、`kills = 999`、`spawn_timer = 99.0` 再 `chronicle_tick()`。
  - 守卫幕：内层循环 6 次调 `game.on_enemy_died(game.warden)` + `chronicle_tick()`（守卫不倒章节不结算）。
  - 复杂度 O(32 × 6)。
- **状态与副作用**：大幅推进 `game` 内部状态（幕号、章节、成就、档案），不写盘。
- **调用例子或最短调用链**：`… --suites achievements` → `run()` → `finish_chapter()` → `settle()` / `choose_rest` / `choose_upgrade` / `chronicle_tick` / `on_enemy_died`。
- **相关测试 / 调试办法**：对应 `scripts/systems/stage_director.gd` 的 `chronicle_tick` / `act_kind` / `mark_target_down` / `next_act`。套件 `achievements`（`tests/field.gd`、`tests/runtime.gd`、`tests/story.gd` 有同名同构的 `clear_chapter_now`）。

#### `func walk_path_to_ending(route: String, option_path: Array, ending_id: String) -> void`
- **签名**：`func walk_path_to_ending(route: String, option_path: Array, ending_id: String) -> void`
- **功能与适用状态**：**工具函数 + 场景走查**。用剧情图走一条路径，并通过游戏事件结算每一章与最终结局。是该套件第 7 节"九种结局全覆盖"的执行体。
- **调用方 / 触发入口**：被 `run()` 第 7 节的 `route_paths` 双重循环调用 9 次（3 路线 × 3 结局）。
- **执行原理 / 关键分支**：
  - 每次 `game.start_run("story")` 重开，`guard` 上限 20 步。
  - 每步：`finish_chapter()` → `settle()`；`lost` 直接 `check(false, ...)` 并返回；`choice` 时从 `game.story.options_for(chapter)` 取选项，`matched` 为假就退回第一个选项；`ending` 时断言 `ending_<id>` 已解锁并返回。
  - 走完 20 步仍未到结局 → `check(false, "%s 没有走到结局")`。
  - 复杂度 O(20 章 × 32 幕)。
- **状态与副作用**：改 `game.story`（在 `run()` 里已重新 `Graph.new`）、`game.selected_character`；不写盘。
- **调用例子或最短调用链**：`… --suites achievements` → `run()` → 9 次 `walk_path_to_ending(route, option_path, ending_id)` → `finish_chapter()` → `settle()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/story_graph.gd`（`start_route` / `options_for` / `choose` / `advance`）、`scripts/main.gd`（`choose_story_option` / `selected_character`）。套件 `achievements`；同一套九路径走查在 `tests/story.gd` 的 `check_path_ending()` 里以纯图方式（不起场景）重跑一遍，两者互为对照。

---

### 2. `tests/acts.gd` — 11 个函数

多幕结构与幕间休整检查（v0.5）。核心是：**结构真的在跑，而不是只存在于 JSON 里**。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("acts")` → `call_deferred("run")`；并挂一个 **240 秒**看门狗定时器，超时 `push_error("FAIL: acts 测试超时")` 后 `quit(1)`。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites acts`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。看门狗存在的原因是：**脚本错误会中断 `run()` 而不抛异常**，没有它测试进程会挂住直到 `test_isolated.py` 的 900 秒 timeout。
- **状态与副作用**：无写盘、无 PNG。超时走 `quit(1)`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites acts` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `acts`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语（一个检查项）。同 achievements 的实现。
- **调用方 / 触发入口**：被 `run()`（约 70 处）与 `advance_act_by_input()` 调用。
- **执行原理 / 关键分支**：数值/结构断言。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites acts` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `acts`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**，跳过开场序列（章节卡 → 对话 → 首次机制说明），直达战斗。最多 8 步 `skip_intro()` 后 `resume()`。
- **调用方 / 触发入口**：`run()` 内被调用 8 次，用于每次 `begin_chapter` 之后。
- **执行原理 / 关键分支**：`game.ui.intro_pending()` 为假即 `break`；否则 `game.ui.skip_intro()`。最后 `game.resume()`。无真实帧等待。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。无写盘。
- **调用例子或最短调用链**：`… --suites acts` → `run` → `begin_chapter("lan_1_gate")` → `fast_forward()`。
- **相关测试 / 调试办法**：对应 `scripts/ui/game_ui.gd` 的 `intro_pending()` / `skip_intro()`、`scripts/main.gd` 的 `resume()`。套件 `acts`（多数套件有同名同构函数）。

#### `func rest_buttons() -> Array[Button]`
- **签名**：`func rest_buttons() -> Array[Button]`
- **功能与适用状态**：**工具函数**。收集休整面板里的按钮（"选一项带进下一幕"与"什么都不要 · 直接继续"）。
- **调用方 / 触发入口**：被 `advance_act_by_input()` 调用一次。
- **执行原理 / 关键分支**：遍历 `game.ui.box.get_children()`，`child is Button` 才收；**不递归**（按钮直接挂在 box 下）。复杂度 O(n)。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites acts` → `run` → `advance_act_by_input("mouse_offer")` → `rest_buttons()`。
- **相关测试 / 调试办法**：对应 `scripts/ui/game_ui.gd` 的 `box` 与 `scripts/main.gd` 的 `rest_offers`。套件 `acts`。

#### `func click(control: Control) -> void`
- **签名**：`func click(control: Control) -> void`
- **功能与适用状态**：**工具函数**，注入**真实鼠标点击**：走 `Viewport` 的命中判定 → `Button` → `pressed` 信号 → 回调。
- **调用方 / 触发入口**：被 `advance_act_by_input()` 在 `mouse_offer` / `mouse_skip` 两条分支各调用一次，共 4 次。
- **执行原理 / 关键分支**：取 `control.get_global_rect().get_center()` 作为点，对 `[true, false]`（按下 + 抬起）各构造一个 `InputEventMouseButton`，填好 `position` 与 `global_position`，`root.push_input(event, true)`。
  - **刻意不用 `button.pressed.emit()`**：合成信号会绕过命中判定，于是"按钮被别的层盖住"与"按钮其实已经不在屏幕上"这两件事都测不出来。用户报告的正是"面板看得见但点不动"。
  - 复杂度 O(1)。
- **状态与副作用**：可能触发点击音效（真实路径的一部分），可能改变 `game.state`。无写盘。
- **调用例子或最短调用链**：`… --suites acts` → `run` → `advance_act_by_input("mouse_offer")` → `click(buttons[0])`。
- **相关测试 / 调试办法**：对应 `scripts/ui/game_ui.gd` 的休整面板回调。套件 `acts`；同一手法在 `tests/repro_rest.gd` 的 `click()` 里复现。

#### `func press_key(code: int) -> void`
- **签名**：`func press_key(code: int) -> void`
- **功能与适用状态**：**工具函数**，注入**真实按键**：`Window` → `Viewport` → `main.gd` 的 `_unhandled_key_input` 数字键分支。
- **调用方 / 触发入口**：被 `advance_act_by_input()` 在 `key_1` / `key_2` / `key_3` 三条分支各调用一次，共 3 次。
- **执行原理 / 关键分支**：构造 `InputEventKey`，同时填 `keycode` 与 `physical_keycode`，`pressed = true`，`root.push_input(event, true)`。
  - **不直接调 `game._unhandled_key_input(...)`**：那会跳过"事件到底有没有被上层遮罩吃掉"，而 F1 教程层遮罩恰好就在那条链上。
  - 复杂度 O(1)。
- **状态与副作用**：可能改变 `game.state`。无写盘。
- **调用例子或最短调用链**：`… --suites acts` → `run` → `advance_act_by_input("key_1")` → `press_key(KEY_1)`。
- **相关测试 / 调试办法**：对应 `scripts/main.gd` 的 `_unhandled_key_input`。套件 `acts`；同手法见 `tests/repro_rest.gd`。

#### `func rest_panel_showing() -> bool`
- **签名**：`func rest_panel_showing() -> bool`
- **功能与适用状态**：**谓词工具函数**。返回 `game.ui.panel.is_visible_in_tree()`——幕间休整面板是否留在屏幕上。
- **调用方 / 触发入口**：被 `advance_act_by_input()` 调用 3 次（进入休整时 1 次、退出后 1 次），另在 `run()` 第 2b 节末尾调用 1 次。
- **执行原理 / 关键分支**：无分支。**断言的是"面板可见"而不是"幕有没有推进"**——面板不关的时候幕照样推进（正是线上那一版），所以只看 `act_index` 的断言会完全通过。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites acts` → `run` → `advance_act_by_input("mouse_offer")` → `rest_panel_showing()`。
- **相关测试 / 调试办法**：对应 `scripts/ui/game_ui.gd` 的 `panel`。套件 `acts`（对应复现脚本 `tests/repro_rest.gd`）。

#### `func advance_act_by_input(how: String) -> void`
- **签名**：`func advance_act_by_input(how: String) -> void`
- **功能与适用状态**：**场景工具函数**。推进一幕：达成 → 休整 → 用指定的**真实输入**选完 → 进下一幕。`how` 取 `mouse_offer` / `mouse_skip` / `key_1` / `key_2` / `key_3`。
- **调用方 / 触发入口**：被 `run()` 第 2b 节连续调用 5 次（把 6 幕走到收尾幕）。
- **执行原理 / 关键分支**：
  - `force_meet_act()` → 断言 `state == "rest"`、面板可见、按钮数 == `rest_offers.size() + 1`。
  - `match how` 分派到 `click(buttons[0])` / `click(buttons[末位])` / `press_key(KEY_1..3)`。
  - 断言 `act_index` 真的推进、回到 `playing`、**且休整面板不再显示**（这条是实机缺陷的回归：面板上的按钮与数字键都只认 `state == "rest"`，留在屏幕上就是一个"看得见、点不动、按键也没反应"的死界面，用户截图是第一章第 2/6 幕卡死）。
  - 复杂度 O(1)。
- **状态与副作用**：改变 `game.state` / `director.act_index`。无写盘。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites acts` → `run` → 5 次 `advance_act_by_input` → `force_meet_act` / `rest_buttons` / `click` / `press_key` / `rest_panel_showing`。
- **相关测试 / 调试办法**：被测试源码 `scripts/main.gd`（`choose_rest`、数字键分支）、`scripts/ui/game_ui.gd`。套件 `acts`；复现脚本 `tests/repro_rest.gd`。

#### `func force_meet_act() -> void`
- **签名**：`func force_meet_act() -> void`
- **功能与适用状态**：**场景工具函数**。把当前幕直接推到达成而不改变幕的其它状态：写 `act_elapsed = 99999.0`、`kills = 999`、`spawn_timer = 99.0`，然后 `chronicle_tick()`。
- **调用方 / 触发入口**：被 `advance_act_by_input()`、`advance_act()` 调用，并在 `run()` 里直接调用 3 次（第 2、2b、5 节）。
- **执行原理 / 关键分支**：无分支。**不改变幕的其它状态**（这是它相对 `finish_chapter` 的设计取舍：只推一幕）。
- **状态与副作用**：推进 `director.phase`、可能把 `game.state` 切成 `rest`。无写盘。
- **调用例子或最短调用链**：`… --suites acts` → `run` → `force_meet_act()` → `chronicle_tick()`。
- **相关测试 / 调试办法**：对应 `scripts/systems/stage_director.gd` 的 `chronicle_tick`。套件 `acts`；`tests/repro_rest.gd` 有同名同构版本。

#### `func advance_act(choice: int = -1) -> bool`
- **签名**：`func advance_act(choice: int = -1) -> bool`
- **功能与适用状态**：**场景工具函数**。推进一幕：达成 → 休整 → 进下一幕，返回是否成功推进。这是**直接调用**路径（不经界面），用于需要快速推进的检查项，与 `advance_act_by_input` 的真实输入路径互为对照。
- **调用方 / 触发入口**：在 `run()` 第 3、5、6 节共调用约 8 次（含 `while` 循环内）。
- **执行原理 / 关键分支**：记录 `before = act_index`；`force_meet_act()`；若 `state == "rest"` 则 `game.choose_rest(choice)`；返回 `act_index > before`。默认参数 `-1` 表示"什么都不要 · 直接继续"。复杂度 O(1)。
- **状态与副作用**：改变 `act_index` / `state`。无写盘。
- **调用例子或最短调用链**：`… --suites acts` → `run` → `advance_act(-1)` → `force_meet_act` / `choose_rest`。
- **相关测试 / 调试办法**：同上。套件 `acts`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。6 个小节：① 幕结构（21 章 × ≥6 幕、目标类型与地图主题随幕改变、收尾幕有守卫、幕级能力协同说的是本路线资源）；①b 幕间故事节拍（逐章专属、只读、可跳过、全局唯一、≥315 条、≥6 条抉择回响变体）；② 幕间休整是有限资源；②b 休整面板必须随状态一起收起（真实鼠标 / 数字键 / 跳过）；③ 幕切换的现场复位；④ 固定种子可复现；⑤ 只有打完守卫才结算；⑥ 角色能力协同随幕改变。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 数据侧：`JSON.parse_string` 读 `res://data/story_lan.json` / `story_yin.json` / `story_suo.json`，断言 21 章。
  - 运行侧：`load("res://scenes/main.tscn").instantiate()` + `root.add_child`，`await process_frame`，`archive.persist = false`、`mark_briefings_seen()`、`achievements.persist = false`。
  - 固定种子检查用 `game.rng.seed = 20260928` 后调 `game.rests.roll(...)` 两轮比对候选 id 列表。
  - 断言方式混合：数据断言、结构断言、以及走 `root.push_input` 的**真实输入断言**。
  - 复杂度：全量运行约数十秒（有 240 秒看门狗）。
- **状态与副作用**：
  - **不写 `user://`**（`archive.persist = false`、`achievements.persist = false`）。
  - **无 PNG**（即使带 `--capture` 也不产图）。
  - 失败：`push_error` 逐条 + 末尾 `quit(1)`；并额外打印 `ACTS-CLEAN: checks=N failures=M`。
  - 退出前 `game.ui.dialogue_layer.cancel()` → `game.queue_free()` → `await process_frame` → `await create_timer(0.4).timeout`（等面板淡入 Tween 走完，否则 Godot 会报 "N resources still in use at exit"）→ `quit(0/1)`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites acts` → `_initialize` → `run` → `advance_act_by_input` / `advance_act` / `force_meet_act` / `rest_buttons` / `click` / `press_key` / `rest_panel_showing` / `fast_forward` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/stage_director.gd`（`acts` / `act_count` / `act_index` / `act_kind` / `act_text` / `warden_requested` / `has_warden` / `next_act`）、`scripts/systems/rest_system.gd`（`roll` / `apply`，对应 `game.rests`）、`scripts/main.gd`（`act_after_lines` / `act_after_variants` / `choose_rest` / `kit_act_note` / `on_enemy_died`）、`res://data/story_*.json`、`res://data/rests.json`。套件 `acts`。

### 3. `tests/art_ground.gd` — 8 个函数

地面陈设的**语汇纪律**静态守卫（§1.6 / GAP-1 / VF-02）。

要守两条边界：**形状不得进入 Telegraph 语汇**（不得画圆 / 弧 / 直线段），**亮度不得低于可辨阈值**。
与 `sandbox_guard.gd` 同一理由——本套件只做**纯断言**：不实例化主场景、不启动模拟、不碰 `user://`。
（唯一例外是第 7 节：它真的 `load(VIEW_PATH).new()` 造出 `arena_view` 实例并调用四个地标构造器来量凸性与越界。）

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。此处的 `Isolate` 是**函数内局部变量**（`var Isolate = preload(...)`），不是 `const`。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites art_ground`。
- **执行原理 / 关键分支**：`require_sandbox("art_ground")` 不通过即返回；通过则 `call_deferred("run")`。无看门狗。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites art_ground` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `art_ground`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。实现同其它套件。
- **调用方 / 触发入口**：被 `run()` 调用约 60 处（含循环展开后可达数百次）。
- **执行原理 / 关键分支**：数值/结构断言，失败不中断。因第 2 节的 alpha 循环与第 6 节的地标循环，实际 `checks` 计数会随 `arena_view.gd` 里的字面量条数变化。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites art_ground` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `art_ground`。

#### `func _code_only(text: String) -> String`
- **签名**：`func _code_only(text: String) -> String`
- **功能与适用状态**：**工具函数**。逐行剔除**整行注释**后再返回，供静态守卫扫描。
- **调用方 / 触发入口**：被 `run()` 调用 2 次（扫 `arena_view.gd`、扫 `main.gd` 提 `ARENA`）。
- **执行原理 / 关键分支**：跳过 `line.strip_edges().begins_with("#")` 的行，其余原样保留。
  - **为什么必须剔**：本文件与 `arena_view.gd` 的说明里**必须写出**被禁止的标识符名字（如 `draw_circle`），否则下一个人不知道为何不能用。若连注释一起扫，解释本身会被判成违规，作者只能删掉解释——下一个人就更可能把那个形状加回来。**守卫管代码，不管文档。**
  - 复杂度 O(行数)。
- **状态与副作用**：纯函数，无副作用。
- **调用例子或最短调用链**：`… --suites art_ground` → `run` → `_code_only(FileAccess.get_file_as_string(VIEW_PATH))`。
- **相关测试 / 调试办法**：同类函数见 `tests/sandbox_guard.gd::_code_only`、`tests/state_vocab.gd::_code_only`。套件 `art_ground`。

#### `func _func_body(text: String, name: String) -> String`
- **签名**：`func _func_body(text: String, name: String) -> String`
- **功能与适用状态**：**工具函数**。取某个函数的函数体：从 `func <name>(` 起到下一个行首 `func ` 为止。
- **调用方 / 触发入口**：被 `run()` 调用约 20 次（`draw_dressing`、`draw_landmarks`、`ensure_dressing`、`_dress_plain` / `_dress_frost` / `_dress_mire` / `_dress_wind`、`_draw`、`_contact_shadow`、`_landmark_bell_footing` / `_landmark_ice_pillar` / `_landmark_pier` / `_landmark_mast`、以及 `ground_light.gd` 的 `_draw` / `pool`）。
- **执行原理 / 关键分支**：线性扫描行；`start < 0` 时找 `line.begins_with("func " + name + "(")`；找到后遇到下一个 `line.begins_with("func ")` 即 `break`。找不到 → 返回空串（调用方用 `check(not body.strip_edges().is_empty(), ...)` 兜底）。
  - **依赖缩进无关的行首匹配**：因此只对**顶层函数**有效，取不到嵌套 lambda 内的函数体。
  - 复杂度 O(行数)。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites art_ground` → `run` → `_func_body(code, "draw_dressing")`。
- **相关测试 / 调试办法**：被扫描源码 `scripts/systems/arena_view.gd`、`scripts/systems/ground_light.gd`。套件 `art_ground`。

#### `func _is_convex(pts: PackedVector2Array) -> bool`
- **签名**：`func _is_convex(pts: PackedVector2Array) -> bool`
- **功能与适用状态**：**几何工具函数**。凸性判定：相邻边叉积必须同号（允许共线的零）。
- **调用方 / 触发入口**：被 `run()` 第 7 节的 `builders` 循环调用（对每个 `kind == "poly"` 的地标项）。
- **执行原理 / 关键分支**：对 i 从 0..n-1 取三点 a、b、c（循环取模），算 `cross`；`|cr| < 0.0001` 视为共线跳过；首次遇到非零记 `s = signf(cr)`，之后 `signf(cr) != s` 即返回 `false`。全通过返回 `true`。
  - **为什么值得自动化**：凹多边形在 `draw_colored_polygon` 的扇形三角化下会画出错误的填充——而代码读起来毫无异常，**只有实机才看得出来**。
  - 复杂度 O(n)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：`… --suites art_ground` → `run` → `view.call("_landmark_pier")` → `_is_convex(pts)`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/arena_view.gd` 的四个地标构造器。套件 `art_ground`。

#### `func _count(haystack: String, needle: String) -> int`
- **签名**：`func _count(haystack: String, needle: String) -> int`
- **功能与适用状态**：**工具函数**。纯字符串计数（避免正则转义的坑）。
- **调用方 / 触发入口**：被 `run()` 调用约 25 次（数 `draw_circle` / `draw_arc` / `draw_line` / `draw_polyline` / `draw_colored_polygon` / `_scatter(rng,` / `rng.seed = DRESSING_SEED`）。
- **执行原理 / 关键分支**：`while true` 循环 `haystack.find(needle, from)`，命中则 `n += 1; from = at + needle.length()`，未命中返回 `n`。复杂度 O(出现次数 × 查找)。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites art_ground` → `run` → `_count(dressing, "draw_circle")`。
- **相关测试 / 调试办法**：套件 `art_ground`。

#### `func _global_random_calls(code: String) -> Array[String]`
- **签名**：`func _global_random_calls(code: String) -> Array[String]`
- **功能与适用状态**：**静态分析工具函数**。找出所有**非 `rng.` 前缀**的全局随机调用——它们会绕过固定种子，使陈设逐次运行就变位置（违反确定性约束）。
- **调用方 / 触发入口**：被 `run()` 第 3 节调用 1 次，入参是 `ensure_dressing` + `_dress_plain` + `_dress_frost` + `_dress_mire` + `_dress_wind` 五个函数体的拼接。
- **执行原理 / 关键分支**：对 4 个函数名 `["randf_range(", "randi_range(", "randf(", "randi("]` 逐个 `find` 扫描；每次命中取**前 4 个字符**判断是否为 `"rng."`，不是则记入 `bad`。
  - 已知局限（源码未声明，但在阅读中可见）：`prefix` 取 `code.substr(maxi(0, at - 4), mini(4, at))`，对行首附近的调用可能取到不完整前缀而误报——实际数据里陈设生成全用 `rng.`，故未触发。
  - 复杂度 O(4 × 命中数)。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites art_ground` → `run` → `_global_random_calls(...)` → `check(bad.is_empty(), ...)`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/arena_view.gd` 的 `ensure_dressing` / `_dress_*`。套件 `art_ground`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。8 个小节：① 陈设不得占用 Telegraph 语汇；② 亮度必须落在可辨区间；③ 确定性；④ 数量上限；⑤ 绘制顺序（不得遮挡）；⑥ 大型地标（VF-05）；⑦ 真的造出来再量：凸性与越界；⑧ 动态受光层（VF-01）。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 前 6 节：**纯静态扫描**。`FileAccess.get_file_as_string(VIEW_PATH)` 读 `res://scripts/systems/arena_view.gd`；源码不可读时直接 `print("FAIL: 0 art-ground checks (源码不可读)")` + `quit(1)` + `return`。
  - 用 `RegEx` 抽 `"a": rng.randf_range(lo, hi)` 形态的 alpha 规格（断言 ≥10 条），逐条夹进 `[ALPHA_MIN=0.06, ALPHA_MAX=0.32]`。
  - 第 7 节**真的造对象**：`load(VIEW_PATH).new()` 后对 `builders` 四个函数各 `view.call(fn)`，量 `_landmarks` 里的 `pts` 凸性、点数 ≥3（含"2 点折线就是直线段，`draw_polyline` 不能成为 `draw_line` 的后门"这条）、以及是否越出从 `main.gd` 正则解析出的 `ARENA`。最后 `view.free()`。
  - 第 8 节读 `res://scripts/systems/ground_light.gd`，扫 `_draw` 与 `pool()` 的**并集**（只扫 `_draw` 会漏掉把 `draw_circle` 放进辅助函数的写法），并 `gl_script.make_pool()` 真造出 `GradientTexture2D` 量：`fill == FILL_RADIAL`、offset 覆盖 0..1、最外圈 alpha 为 0、**alpha 单调不增**（往外更亮就会画出一圈亮环，即危险圈）。
  - 复杂度 O(源码行数 + 地标点数)。
- **状态与副作用**：
  - **不写 `user://`**、**不生成 PNG**。
  - 失败：逐条 `push_error`；末尾打印 `("<PASS"|"FAIL") + ": N art-ground checks"` 与 `ART-GROUND-CLEAN: checks=N failures=M specs=S`；`quit(0/1)`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites art_ground` → `_initialize` → `run` → `_code_only` / `_func_body` / `_count` / `_global_random_calls` / `_is_convex` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/arena_view.gd`（`draw_dressing` / `draw_landmarks` / `ensure_dressing` / `_dress_*` / `_draw` / `_landmark_*` / `_contact_shadow` / `const PIER_FADE` / `const LANDMARK_ALPHA_MIN` / `LANDMARK_ALPHA_MAX` / `const DRESSING_SEED`）、`scripts/systems/ground_light.gd`（`_draw` / `pool` / `make_pool`）、`scripts/main.gd`（`const ARENA`）。套件 `art_ground`。
  - **注意**：本套件常量注释明说「**本套件是这对值的权威**」——`arena_view.gd` 的同名常量若与之不符，地标字面量就会落在区间外被判 FAIL。

---

### 4. `tests/capture.gd` — 5 个函数

v0.3 界面截图：真实渲染后保存到 `docs/`，用于人工查看视觉层次与中文可读性。
只驱动公开接口，不修改数据；固定构图，**不作为随机试玩证据**。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("capture")` → `call_deferred("run")`。无看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --capture`（`capture` 在 `CAPTURE_SUITES` 里，只有带 `--capture` 才跑）。
- **执行原理 / 关键分支**：沙盒判定。**注意**：`capture` 不在 `RENDER_SUITES` 里，但 `run_suite()` 里有一条 `if suite not in RENDER_SUITES and suite != "capture": command.insert(1, "--headless")`——`capture` 被**特判**为需要真实渲染，所以不加 `--headless`。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --capture` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `capture`（CAPTURE）。

#### `func snapshot(path: String) -> void`
- **签名**：`func snapshot(path: String) -> void`（协程：内部有 `await`）
- **功能与适用状态**：**截图工具函数**（协程）。刷新 UI / 视野 / 重绘，等两帧再等 `RenderingServer.frame_post_draw`，然后把根视口纹理存成 PNG。
- **调用方 / 触发入口**：被 `run()` 调用 12 次、被 `capture_v031()` 调用 5 次。
- **执行原理 / 关键分支**：`game.ui.refresh()` → `game.vision.refresh(game)` → `game.view.queue_redraw()` → `await process_frame` ×2 → `await RenderingServer.frame_post_draw` → `root.get_texture().get_image().save_png(path)`。
  - 见 `tools/test_isolated.py` 的注释：`--headless` 的 dummy 渲染器**不会发出 `frame_post_draw`**，截图脚本会永久等待。这就是 `capture` 被特判、以及 `RENDER_SUITES` 存在的原因。
  - 复杂度 O(1) 帧。
- **状态与副作用**：**生成 PNG**。写到 `res://docs/`（在**沙盒副本**里是 `<临时项目>/docs/`），由 `run_suite()` 按 mtime 差分回写到真实仓库 `docs/`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --capture` → `run` → `snapshot("res://docs/home-v0.3.png")`。
- **相关测试 / 调试办法**：产物由 `tests/shots.gd` 做像素级检查。套件 `capture`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。7 个小节，产出 16 张 v0.3.x 截图：标题页、章节卡、对话层、战斗 HUD、守灯任务、抉择页、成就页（3 张）、章节图、结局页，然后调 `capture_v031()`。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `load("res://scenes/main.tscn").instantiate()` + `root.add_child`，`await process_frame`，`set_physics_process(false)`，`archive.persist = false`，`mark_briefings_seen()`，`achievements.persist = false`。
  - **固定构图**：手工摆放敌群、特效、托 toast 文本，不用随机。
  - 成就页截图前先 `game.achievements.timestamp_override = "2026-09-28"` 并灌入 9 条 `record`，再 `grant("choice_keep_memory")` / `grant("echo_first")`。
  - 结局页用固定抉择路径 `["carry_mi","speak_truth","trust_yin","keep_memory","open_gate","share_ember"]` 直接走剧情图（不经战斗）得到 `final_ending`。
  - 复杂度：12 张图 × 若干帧等待。
- **状态与副作用**：
  - **生成 PNG**（16 张 v0.3.x，路径全部为 `res://docs/<name>.png`，见源码；回写由 `test_isolated.py` 负责）。名单同时登记在 `tools/test_isolated.py` 的 `--capture` 末尾那块白名单里。
  - **不写 `user://`**。
  - 退出：无条件 `quit(0)`——**它不做断言**，只打印 `PASS: captured v0.3 interface screenshots`。失败只可能表现为脚本错误或崩溃（仍会被 `run_suite()` 按 `SCRIPT ERROR` / `ERROR` 判定失败）。
  - 退出前 `game.queue_free()` → `await process_frame` → `await create_timer(0.2).timeout`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --capture` → `_initialize` → `run` → `snapshot` ×12 → `capture_v031` → `snapshot` ×5。
- **相关测试 / 调试办法**：被驱动源码 `scripts/main.gd`、`scripts/ui/game_ui.gd`、`scripts/systems/story_graph.gd`。产物校验在 `tests/shots.gd`。套件 `capture`。

#### `func capture_v031() -> void`
- **签名**：`func capture_v031() -> void`（协程）
- **功能与适用状态**：**截图子流程**。v0.3.1 新增画面：灯链、誓言钟、同伴守护、调试侧边栏、预警生命周期，共 5 张。
- **调用方 / 触发入口**：只被 `run()` 末尾 `await capture_v031()` 调用一次。
- **执行原理 / 关键分支**：每张图前调 `return_to_chronicle(chapter_id)` 切到指定章节并直接进入战斗，然后手工摆敌群 / 灯链状态 / 誓钟相位 / 预警字段，最后 `snapshot`。
  - 第 12 张 `warning-lifecycle-v0.3.1.png` 刻意构造"解析后不该留幽灵红圈"的画面：`runner` 设 `phase = "charge"`、`caster` / `sentinel` 设 `phase = "approach"`、`brute` 设 `phase = "windup"` 并给 `warning_position` / `warning_radius`。
  - 复杂度：5 张图。
- **状态与副作用**：生成 5 张 PNG（`res://docs/lamp-chain-v0.3.1.png`、`oath-bell-v0.3.1.png`、`ally-guard-v0.3.1.png`、`debug-sidebar-v0.3.1.png`、`debug-reset-v0.3.1.png`；`warning-lifecycle-v0.3.1.png` 由 `run()` 本体产出）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --capture` → `run` → `capture_v031` → `return_to_chronicle` → `snapshot`。
- **相关测试 / 调试办法**：`lamp-chain` / `oath-bell` / `ally-guard` / `warning-lifecycle` 四张由 `tests/shots.gd` 做像素断言。套件 `capture`。

#### `func return_to_chronicle(chapter_id: String) -> void`
- **签名**：`func return_to_chronicle(chapter_id: String) -> void`
- **功能与适用状态**：**截图专用工具函数**。切到长夜纪事的指定章节并直接进入战斗。
- **调用方 / 触发入口**：被 `capture_v031()` 调用 4 次（`lan_2_tower` / `lan_3_yin` / `lan_4_together`）。
- **执行原理 / 关键分支**：`selected_mode = chronicle`；按 `chapter_id` 前缀决定 `selected_character`（`lan` → 0，`yin` → 1，其余 → 2）；`start_run("normal")` → `skip_transition` → `skip_dialogue` → `resume` → `begin_chapter` → 再 `skip_transition` → `skip_dialogue` → `resume`。复杂度 O(1)。
- **状态与副作用**：`start_run` 会**重置本局**（覆盖之前的战斗状态），这是它作为截图工具的可接受代价。
- **调用例子或最短调用链**：`… --capture` → `run` → `capture_v031` → `return_to_chronicle("lan_2_tower")`。
- **相关测试 / 调试办法**：对应 `scripts/main.gd` 的 `start_run` / `begin_chapter` / `selected_character`。套件 `capture`。

---

### 5. `tests/debug.gd` — 5 个函数

v0.3.1 调试侧边栏专项检查：开关与冻结、搜索与筛选、跳转（含前置回放）、
沙盒隔离（不写真实档案 / 成就）、三级重置与危险确认、面板不遮 HUD。

**安全约定**：本测试**永不触碰** `user://story.cfg` 与 `user://achievements.cfg`——
真实系统的文件路径在测试里被换到 `user://test-debug-*` 临时文件，测试结束前删除。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("debug")` → `call_deferred("run")`；挂 **180 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites debug`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites debug` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `debug`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 调用约 75 处。
- **执行原理 / 关键分支**：失败不中断。含若干**真实引擎帧断言**（如"侧边栏打开时战斗不推进"用 `await physics_frame` ×12 验证）。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites debug` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `debug`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。14 个小节：① 输入映射与默认关闭；② 从战斗中打开：冻结、层级、不遮 HUD；③ 覆盖范围；④ 搜索与筛选；⑤ 关闭后回到原状态；⑥ 跳转章节；⑦ 全部 21 章节与 9 结局都可跳转；⑧ 旧模式与难度跳转；⑨ 关键战斗状态动作；⑩ 沙盒隔离；⑪ 结束会话；⑫ 重置：本局 / 沙盒 / 真实（危险确认）；⑬ 正常模式不受调试功能影响；⑭ 清理测试用文件。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 先 `Archive.new(temp_story)` / `Achievements.new(..., temp_ach)` 造两个**临时**真实系统，并把 `game.archive` / `game.achievements` / `game.debug.real_archive` / `game.debug.real_achievements` **整体换成**它们——因为 `DebugDirector.enter_session()` 会以 world 当前的系统作为"真实系统"。
  - 第 2 节用 `await physics_frame` ×12 做**真实引擎帧**冻结验证（`SceneTree` 暂停时 `main._physics_process` 根本不会被调用）。
  - 第 9 节逐个跑 16 个调试动作（`low_health` / `heal_full` / `supplies` / `elite` / `wave` / `hazard` / `blackout` / `kill_all` / `boss` / `level_up_panel` / `cooldowns` / `relic_offer` / `shop` / `fail_chapter` / `time_skip` / `clear_chapter`），每个都配数值断言。
  - 第 12 节危险操作走"先武装再确认"：`arm_danger()` → 断言 `pending_danger == "clear_real"` → `confirm_danger()` → 断言自动备份 + `restore_backup()` 恢复。
  - 复杂度：最重的套件之一（有 180 秒看门狗）。
- **状态与副作用**：
  - 写 `user://` 下**测试专用**文件，第 14 节删除：`user://test-debug-real-story.cfg`、`user://test-debug-real-achievements.cfg`。
  - 只删除**本次运行新建**的备份（与 `backups_baseline` 比对），用户 / 其它会话留下的备份一律不动。
  - 末尾断言 `FileAccess.file_exists("user://story.cfg") == real_story_before` 与 `achievements.cfg` 同理——**测试没有改动真实文件的存在状态**。
  - 无 PNG。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `DEBUG-CLEAN: checks=N failures=M`。
  - 退出前 `game.audio.shutdown()` + `game.audio.queue_free()` + `game.queue_free()`（注释记录：不这么做会在隔离运行里实测到 16 个 `AudioStreamOggVorbis` / `OggPacketSequencePlayback` 泄漏）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites debug` → `_initialize` → `run` → `snapshot_real` / `fast_forward` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/debug_director.gd`（`list_backups` / `find_path` / `find_ending_path` / `session_active` / `sandbox_archive` / `sandbox_achievements` / `injected_flags` / `sandbox_progress_summary` / `exit_session` / `real_archive` / `real_achievements`）、`scripts/ui/debug_layer.gd`（`PANEL_RECT` / `rows` / `visible_rows` / `apply_filter` / `select_category` / `close_sidebar` / `jump_chapter` / `jump_ending` / `jump_legacy` / `set_difficulty` / `run_action` / `arm_danger` / `pending_danger` / `danger_row` / `confirm_danger` / `restore_backup` / `reset_run` / `reset_sandbox` / `invoke`）、`scripts/systems/story_archive.gd`、`scripts/systems/achievement_system.gd`。套件 `debug`。

#### `func snapshot_real() -> Dictionary`
- **签名**：`func snapshot_real() -> Dictionary`
- **功能与适用状态**：**工具函数**。真实进度与文件的快照，用于验证沙盒隔离——调试过程中"真实档案与成就"必须逐字节不变。
- **调用方 / 触发入口**：被 `run()` 调用 3 次（第 6 节开始前、第 10 节结尾、以及第 10 节内一次用于比对）。
- **执行原理 / 关键分支**：返回 7 个键：`memories` / `endings` / `echoes` / `victories`（来自 `game.debug.real_archive`）、`achievements`（`progress` 副本）/ `unlocked`（`unlocked_ids` 副本）、以及 `temp_story`（`FileAccess.get_file_as_string(str(archive.save_path))`，文件不存在则为空串）。
  - 断言方式是 `str(now_snapshot) == str(real_snapshot)`——**整字典字符串比较**，比逐个键比较更严。
  - 复杂度 O(1)。
- **状态与副作用**：只读（`.duplicate()` 出副本）。无。
- **调用例子或最短调用链**：`… --suites debug` → `run` → `snapshot_real()` → `str(a) == str(b)`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/story_archive.gd`、`scripts/systems/achievement_system.gd`。套件 `debug`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。开场序列：章节卡 → 对话 →（首次）机制说明，一次推到底。
- **调用方 / 触发入口**：`run()` 内调用 10 次。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`game.resume()`。同 `tests/acts.gd` 的同名函数。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites debug` → `run` → `begin_chapter` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `debug`。

---

### 6. `tests/dialogue_ui.gd` — 9 个函数

对话层专项检查（v0.5.0）：说话人信息层、旁白独立状态、控件不交叠、长文本可回看、缺图回退。

按"先能复现、再能回归"的顺序组织。只驱动公开接口，不改数据文件。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("dialogue_ui")` → `call_deferred("run")`；挂 **120 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites dialogue_ui`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。注释写明看门狗的必要性：「脚本错误会中断 `run()`，没有它测试进程会挂住」。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites dialogue_ui` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `dialogue_ui`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 90 处、`check_layout()` 约 60 处（每次调用展开成两两不重叠 + 每控件横纵越界共 4+3 条断言）调用。
- **执行原理 / 关键分支**：含**几何断言**（`Rect2.intersection` 面积 ≤0.5）、**真实字体度量断言**（`Font.get_string_size`）、**真实帧断言**（`await process_frame` 后读控件矩形）。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites dialogue_ui` → `run` → `check_layout` → `check`。
- **相关测试 / 调试办法**：套件 `dialogue_ui`。

#### `func canvas_rect(control: Control) -> Rect2`
- **签名**：`func canvas_rect(control: Control) -> Rect2`
- **功能与适用状态**：**几何工具函数**。控件在画布坐标系里的矩形：沿父链累加 `position`。
- **调用方 / 触发入口**：被 `count` 之外的多数检查间接调用；直接调用点遍布 `run()` 与 `check_layout()`。
- **执行原理 / 关键分支**：`while node is Control`：`origin += (node as Control).position`；`node = node.get_parent()`。返回 `Rect2(origin, control.size)`。
  - **不用 `get_global_rect()`**：容器在隐藏状态下不排序子节点，会返回未布局的最小尺寸，那样"看起来没重叠"只是假象。
  - 复杂度 O(父链长度)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites dialogue_ui` → `run` → `check_layout("短文本 1280×800")` → `canvas_rect(layer.body)`。
- **相关测试 / 调试办法**：同函数见 `tests/overlay.gd::canvas_rect`、`tests/repro.gd::canvas_rect`。套件 `dialogue_ui`。

#### `func play(title: String, lines: Array, to_last: bool = false) -> void`
- **签名**：`func play(title: String, lines: Array, to_last: bool = false) -> void`（协程）
- **功能与适用状态**：**场景工具函数**。播放一组对话并把**打字机推到底**——溢出与重叠都必须在这个最坏情况下测。
- **调用方 / 触发入口**：被 `run()` 调用约 14 次。
- **执行原理 / 关键分支**：
  - `game.state = "story"`；`game.ui.panel.hide()`；`layer.play(title, lines, func(): pass)`。
  - 循环（`guard < 64`）：`layer.shown < layer.full_text.length()` 就 `layer.advance()`；`to_last` 且 `layer.index < layer.lines.size() - 1` 也 `advance()`；否则 `break`。
  - `await create_timer(0.3).timeout` → `await process_frame` ×2（打字机推到底之后排版还要两帧才稳定）。
  - 注释强调：**不能无脑连按 `advance`**——多按一次会翻到下一行、最后把整段结束掉。
  - 复杂度 O(64)。
- **状态与副作用**：改 `game.state` 与对话层状态。无写盘 / PNG。
- **调用例子或最短调用链**：`… --suites dialogue_ui` → `run` → `play("第一章 · 断灯城门", [...], true)`。
- **相关测试 / 调试办法**：被测试源码 `scripts/ui/dialogue_layer.gd`（`play` / `advance` / `shown` / `full_text` / `index` / `lines` / `playing`）。套件 `dialogue_ui`；复现脚本 `tests/repro.gd::play_lines`。

#### `func set_canvas(width: int, height: int) -> void`
- **签名**：`func set_canvas(width: int, height: int) -> void`（协程）
- **功能与适用状态**：**环境工具函数**。把逻辑分辨率与窗口尺寸一起改掉，等三帧让布局稳定。
- **调用方 / 触发入口**：被 `run()` 调用 6 次（初值 1280×800、窄画布 1152×720 / 1024×640 / 960×600、恢复 1280×800）。
- **执行原理 / 关键分支**：`root.content_scale_size = Vector2i(w, h)` + `DisplayServer.window_set_size(...)`，然后 `await process_frame` ×3。复杂度 O(1)。
- **状态与副作用**：改变全局窗口尺寸（沙盒内，无持久影响）。
- **调用例子或最短调用链**：`… --suites dialogue_ui` → `run` → `set_canvas(1024, 640)` → `play(...)` → `check_layout(...)`。
- **相关测试 / 调试办法**：项目用 `canvas_items` 拉伸，窗口变窄时逻辑画布仍是 1280×800 并整体缩放。套件 `dialogue_ui`。

#### `func count_visible_text(needle: String) -> int`
- **签名**：`func count_visible_text(needle: String) -> int`
- **功能与适用状态**：**工具函数**。统计对话层里可见 `Label` 上出现目标字符串的次数——用来证明"旁白"只写了一次。
- **调用方 / 触发入口**：被 `run()` 第 1 节调用 2 次（`count_visible_text("旁白") == 1`）。
- **执行原理 / 关键分支**：以 `layer` 为根做**显式栈**的深度优先遍历（避免递归深度问题），对每个 `child is Label and child.is_visible_in_tree()` 累加 `child.text.count(needle)`。复杂度 O(节点数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites dialogue_ui` → `run` → `count_visible_text("旁白")`。
- **相关测试 / 调试办法**：被测试源码 `scripts/ui/dialogue_layer.gd` 与 `scripts/ui/portrait.gd`。套件 `dialogue_ui`。

#### `func widget_rects() -> Dictionary`
- **签名**：`func widget_rects() -> Dictionary`
- **功能与适用状态**：**工具函数**。对话层里可见控件的矩形，键名即控件角色，便于失败信息直接指出是谁。
- **调用方 / 触发入口**：只被 `check_layout()` 调用。
- **执行原理 / 关键分支**：返回 8 个键（`portrait` / `title` / `speaker_name` / `speaker_role` / `body` / `progress` / `hint` / `skip`）。
  - 正文一项特殊：`canvas_rect(layer.scroll).intersection(canvas_rect(layer.body))`——**正文被 `ScrollContainer` 裁切**，滚动后 `Label` 的矩形会伸到阅读区之外，玩家的可见区域是"Label 矩形 ∩ 滚动容器矩形"，重叠判定必须用后者。
  - `portrait` 不可见时 `result.erase("portrait")`（否则会与其它控件产生假重叠）。
  - 复杂度 O(父链长度 × 8)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites dialogue_ui` → `run` → `check_layout(...)` → `widget_rects()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/ui/dialogue_layer.gd`。套件 `dialogue_ui`。

#### `func check_layout(label: String) -> void`
- **签名**：`func check_layout(label: String) -> void`
- **功能与适用状态**：**断言工具函数**。一个标签下跑一整套几何断言：两两不重叠 + 每控件横纵都在画布内 + 三条纵向次序（标题条在说话人信息层之上 / 信息层在正文之上 / 正文在页脚之上）。
- **调用方 / 触发入口**：被 `run()` 调用 7 次（短文本、长标题、多行混排、缺图回退、极端长文本、3 种窄画布各一次）。
- **执行原理 / 关键分支**：取 `canvas = Vector2(root.content_scale_size)`，对 `keys` 两两组合算 `intersection`，`inter.size.x <= 0.5 or inter.size.y <= 0.5` 视为不重叠；对每个键断 `position.x >= -0.5 and end.x <= canvas.x + 0.5`（纵向同理）。复杂度 O(k²)，k ≤ 8。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites dialogue_ui` → `run` → `play(...)` → `check_layout("窄画布 1024×640")`。
- **相关测试 / 调试办法**：这是"用户反馈立绘底部『旁白』与正文 / UI 重叠"的回归断言。套件 `dialogue_ui`；复现脚本 `tests/repro.gd::dump`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。7 个小节：① 说话人信息层与旁白；② 立绘载入与缺图回退；③ 布局几何；④ 长文本与滚动；⑤ 窄画布；⑤b 战斗 HUD 底部行；⑤c 战斗 HUD 顶部行；⑤d 零击杀目标与三栏长文本；⑥ 对话数据校验；⑦ 旧三幕台词拆分。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `layer = game.ui.dialogue_layer`；`await set_canvas(1280, 800)` 起手。
  - 第 4 节样例**真的超出阅读区**：24 段 × 40 字的超长文本（v0.5 把阅读区抬到 312 之后 9 段已装得下，所以刻意写到数据预算 `story_graph.MAX_LINE_CHARS = 150` 的三倍多，测的是**异常数据的兜底**）。
  - 第 5c 节把顶部四行纳入几何断言，并用**真实字体** `load("res://assets/fonts/NotoSansSC-VF.ttf").get_string_size(...)` 量"实际要显示的文字装得进本栏的盒子"——注释明确：只断言"配了省略号"**证明不了装得下**，省略号会把装不下的部分变成静默截断。
  - 第 5d 节从**全量数据**（`DirAccess.open("res://data")` 下所有 `story*.json`）扫最坏的幕说明行宽度，不是只测当前这一幕；并断言零击杀目标不出现"0 只" / "/0" 这类零分母。
  - 第 6 节用 `Sheet.sheet_text(game)`（`scripts/ui/character_sheet.gd`）核对状态页保留本幕资源说明。
  - 复杂度：最重的套件之一（有 120 秒看门狗）。**已知坑**（源码注释）：`chapter.get("objective") or {}` 这种写法在 GDScript 里 `or` 返回 bool，赋给 `Dictionary` 会直接 SCRIPT ERROR 并中断整个 `run()`。
- **状态与副作用**：
  - **不写 `user://`**（`archive.persist` / `achievements.persist` 均置 false）。
  - **无 PNG**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `DIALOGUE-UI-CLEAN: checks=N failures=M`。
  - 退出前 `game.ui.dialogue_layer.cancel()` → `game.queue_free()` → `await process_frame` → `await create_timer(0.5).timeout`（等 Tween 走完，否则退出时报 "N resources still in use at exit"，会被验收脚本当成 ERROR）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites dialogue_ui` → `_initialize` → `run` → `set_canvas` / `play` / `check_layout` / `widget_rects` / `canvas_rect` / `count_visible_text` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/ui/dialogue_layer.gd`、`scripts/ui/portrait.gd`、`scripts/ui/hud_layer.gd`、`scripts/ui/character_sheet.gd`（`sheet_text`、`upgrade_preview`）、`scripts/systems/story_graph.gd`（`validate` / `chapter_lines` / `declared_speakers` / `speaker_info`）、`scripts/main.gd`（`field_status_parts` / `field_status_text` / `objective_line` / `kit_act_note` / `speaker_lines` / `map_theme`）、`res://data/story.json`。套件 `dialogue_ui`；对应复现脚本 `tests/repro.gd`。

### 7. `tests/difficulty.gd` — 12 个函数

难度曲线与新玩法检查（v0.6.0）。**本文件正被并发修改；以下以最后扫描的工作树版本为准。**

要回答四个问题：① 曲线真的单调吗（数据断言）；② 反应时间还公平吗（按每个敌人的真实 `windup` 逐个夹一遍）；
③ 反滚雪球真的成立吗（恢复预算语义 + 同一构筑下越往后受伤越多）；④ 峰谷与新玩法真的接通了吗（多幕跑测 + 祭坛 / 护佑 / 共鸣的完整生命周期）。

明确不做的事（源码首段注释）：**不伪造真人试玩**。第 4 节的"多幕统计"是一个只会"朝最近敌人开火 + 躲预警中心"
的机器人跑出来的，它测的是机制是否接通、压力是否随章节上升，**不是手感好坏**。所有数字在打印时都标注为机器人下限。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("difficulty")` → `call_deferred("run")`；挂 **900 秒**看门狗（与 `test_isolated.py` 的 900 秒 `timeout` 等值）。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites difficulty`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。900 秒是因为本套件要跑 4 + 多幕 × 40 秒的模拟。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites difficulty` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `difficulty`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 70 处调用（含循环展开后更多）。
- **执行原理 / 关键分支**：混合数值断言、结构断言与接线断言。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites difficulty` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `difficulty`。

#### `func load_json(path: String) -> Variant`
- **签名**：`func load_json(path: String) -> Variant`
- **功能与适用状态**：**工具函数**。一行读 JSON 并 `parse_string`。
- **调用方 / 触发入口**：被 `run()` 调用 3 次（`res://data/difficulty.json` ×1、`res://data/levels.json` ×2）。
- **执行原理 / 关键分支**：`JSON.parse_string(FileAccess.get_file_as_string(path))`。**不检查 null**——读失败会由调用点的 `check(not curve_data.is_empty(), ...)` 兜底。复杂度 O(文件大小)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites difficulty` → `run` → `load_json("res://data/difficulty.json")`。
- **相关测试 / 调试办法**：数据文件 `res://data/difficulty.json`、`res://data/levels.json`。套件 `difficulty`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。13 个小节：① 曲线单调性与自检；② 公平反应时间（预警下限）；③ 恢复预算语义；④ 关卡个性（逐章场地差异）；⑤ 运行期：曲线接通；⑥ 幕内涌潮；⑦ 余烬祭坛；⑦b 事实汇总的接线；⑧ 祭司护佑；⑨ 灯链共鸣；⑩ 每幕恢复预算；⑪ 多幕跑测（机器人下限）；⑫ 确定性；⑬ 崩溃与清理。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 第 1–4 节：**纯数据 / 纯函数断言**，`curve = CurveData.new(); curve.setup(curve_data)`。
  - 第 5 节起 `load("res://scenes/main.tscn").instantiate()` + `root.add_child`，`await process_frame`；`archive.persist` / `achievements.persist` / `tutorial.persist` 全部置 false；`mark_briefings_seen()`。
  - 固定种子 `FIXED_SEED := 20261006` **必须作为 `start_run(mode, seed)` 的参数传入**：写在它之前会被内部 `rng.randomize()` 冲掉（事故 BAL-016），写在它之后则覆盖不到首次消耗且与 `seed_value` 对不上。
  - 第 5 节尾部有 **BAL-013 回归**：`route_position()` 对旧模式恒返回 1，导致 v0.5.0 的 `2 + director.index` 阶梯被抹平。这里用"接线断言"钉住 `windup_cap()` 的阶梯存在、逐幕递增、仍受硬顶约束。
  - 第 7b 节是 **BAL-020 防整类缺陷**：断言的是**键的集合关系**——每个系统的 `facts()` 的每个键都必须被并入 `chapter_facts()`，而不是某个具体键。这样将来新增系统时这条会自动把它一起管住。
  - 第 11 节用 `seed_signature()` 保证可复现，并有一条**结构性守卫**：`check(int(game.rng.seed) == FIXED_SEED, "第 11 节的探针跑在固定种子上")`。
  - 第 6 节演示了一个 GDScript 陷阱：**lambda 按值捕获局部变量**，`warned += 1` 不会写回外层，必须用单元素数组 `[0]` 这种引用类型来计数。
  - 复杂度：最高（900 秒量级）。
- **状态与副作用**：
  - **不写 `user://`**（三个 persist 全关）。**无 PNG**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `DIFFICULTY-CLEAN: checks=N failures=M`。
  - 退出前 `game.ui.dialogue_layer.cancel()` → `game.queue_free()` → `await process_frame` → `await create_timer(0.4).timeout`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites difficulty` → `_initialize` → `run` → `load_json` / `reset_bot_build` / `settle_transient` / `measure_chapter` / `measure_acts` / `measure_window` / `bot_target` / `seed_signature` / `fast_forward` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/difficulty_curve.gd`（`setup` / `validate` / `positions` / `curve_at` / `act_profile` / `windup_seconds` / `windup_cap` / `legacy_windup_cap` / `surge_state` / `recovery_fraction`）、`scripts/main.gd`（`recovery` / `altar` / `lamp_chain` / `oath_bell` / `map_theme` / `ward` / `kit` / `chapter_facts` / `pressure_index` / `resonance_*` / `_update_resonance`）、`scripts/systems/stage_director.gd`、`scripts/systems/spawn_director.gd`（`combos_available` / `COSTS`）、`scripts/systems/combat_system.gd`（`hurt_enemy`）、`res://data/difficulty.json`、`res://data/levels.json`。套件 `difficulty`。
- **配套报告**：`tools/difficulty_report.py`（`--observed` 模式复用 `tools/test_isolated.py` 的隔离流程，跑 `tests/metrics_probe.gd`）；文档 `docs/generated/difficulty-report.md`。

#### `func reset_bot_build() -> void`
- **签名**：`func reset_bot_build() -> void`
- **功能与适用状态**：**测量工具函数**。把机器人放在固定构筑上：清空经验（不升级）、补满生命、重置恢复预算。
- **调用方 / 触发入口**：被 `measure_chapter()` 与 `measure_acts()` 在每次测窗口前调用。
- **执行原理 / 关键分支**：`game.player.xp = 0`；`game.player.hp = game.player.max_hp`；`game.recovery.spent = 0.0`；`game.recovery.begin_act(game.curve.recovery_fraction(game.director.difficulty), game.player.max_hp, game.director.act_index)`。
  - 目的（注释原文）：这样两次测量之间**唯一的差别就是难度曲线**，不是运气或成长。
  - 复杂度 O(1)。
- **状态与副作用**：改 `player` 与 `recovery` 状态。无写盘。
- **调用例子或最短调用链**：`… --suites difficulty` → `run()` 第 11 节 → `measure_acts("lan_6_heart")` → `reset_bot_build()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/recovery_budget.gd`、`scripts/systems/difficulty_curve.gd`。套件 `difficulty`。

#### `func settle_transient() -> String`
- **签名**：`func settle_transient() -> String`
- **功能与适用状态**：**测量工具函数 + 回归核心**。探针遇到"等待玩家确认"的状态时必须自己解掉，否则窗口会被**静默截断**。返回终止原因（`""` = 正常跑完）。
- **调用方 / 触发入口**：只被 `measure_window()` 的每步循环顶部调用。
- **执行原理 / 关键分支**：`match game.state`——`playing` → 返回 `""`；`rest` → `choose_rest(-1)`；`upgrade` → `choose_upgrade(0)`；`relic` → `game.resume()`（**不领取遗物**：探针要的是同一构筑，发遗物会让两次测量不是同一件事）；`paused` / `build` → `game.resume()`；`_`（终态与未预期状态）→ 返回 `game.state`。最后返回 `"" if game.state == "playing" else str(game.state)`。
  - **真实事故（TEST-001 真因之一）**：遗物宝箱在 `director.elapsed >= 20` 时落地，机器人走过去就触发 `show_relics()` 把 `state` 切成 `"relic"`；而旧版 `measure_window` 只认识 `rest` / `upgrade`，遇到 `"relic"` 直接 `break`——那一幕窗口只剩几秒、受伤恒为 0。断言「收尾幕每秒受伤不低于开场幕」于是在第 6 幕被截断时失败、在第 1 幕被截断时假过，表现为约 **9% 的间歇失败**。
  - 教训与 C9/C10 同一条：**静默的降级比报错更难发现**。
  - 复杂度 O(1)。
- **状态与副作用**：改变 `game.state` / `rest_offers` / `upgrades`。无写盘。
- **调用例子或最短调用链**：`… --suites difficulty` → `run()` 第 11 节 → `measure_window(40.0)` → `settle_transient()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/main.gd` 的 `state` / `choose_rest` / `choose_upgrade` / `resume` / `decline_relic`。常量 `TERMINAL_STATES := ["lost", "won", "ending", "menu", "quitting", "help"]` 是本文件的**唯一真源**。套件 `difficulty`。

#### `func measure_window(seconds: float) -> Dictionary`
- **签名**：`func measure_window(seconds: float) -> Dictionary`
- **功能与适用状态**：**测量工具函数**。跑一个固定时长的窗口，返回这段时间的统计（模拟秒数、受伤、受伤/秒、平均同屏、峰值同屏、生成数、威胁成本、击杀、续命次数、死亡次数、截断原因）。
- **调用方 / 触发入口**：被 `measure_chapter()`（40 秒）与 `measure_acts()`（逐幕 40 秒）调用，共 2 + 6 = 8 次。
- **执行原理 / 关键分支**：
  - 步长 `1.0 / 30.0`，步数 `int(seconds / step)`。
  - 每步：`settle_transient()` → 非空即 `break` 并记 `truncated`；`game.player.xp = 0`；用 `bot_target()` 拿最近敌人设 `game.aim_override`；记录 `alive_before` 与 `peak_alive`；`game.simulate(step)`。
  - **威胁成本**：累计 `game.spawner.COSTS[kind] × (1.5 if elite else 1.0)`，只对**首次见到的** `instance_id` 计一次。理由（注释）：压力不能只看"生成了几只"——后期预算更高，同样的预算会换成更少但更贵的敌人。
  - **只有终态才终止窗口**：`if game.state != "playing" and game.state in TERMINAL_STATES` 才 `break`；等待玩家确认的状态交给下一轮顶部的 `settle_transient()` 解掉，窗口继续跑满。
  - **续命**：`player.dead` → 记一次 `deaths`、复活、`hp = max_hp`、`invulnerable = 0`；`hp < max_hp * 0.5` → 记一次 `resets` 并补满。阈值取 50%（单次最重的攻击"重卫砸圈"在复杂档约占最大生命 20%）。
  - 复杂度 O(步数)。
- **状态与副作用**：改 `player` / `recovery` / `aim_override` / `kills`。无写盘。返回值里的 `truncated` 空串表示跑满整个窗口。
- **调用例子或最短调用链**：`… --suites difficulty` → `run()` 第 11 节 → `measure_chapter("lan_6_heart")` → `measure_window(40.0)`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/stage_director.gd`、`scripts/systems/spawn_director.gd`（`COSTS`）、`scripts/main.gd`（`simulate` / `enemies` / `kills` / `player`）。套件 `difficulty`。

#### `func measure_chapter(chapter_id: String) -> Dictionary`
- **签名**：`func measure_chapter(chapter_id: String) -> Dictionary`
- **功能与适用状态**：**测量工具函数**。同一构筑下测某一章的**第一幕**。
- **调用方 / 触发入口**：被 `run()` 第 11 节对 `["lan_1_gate", "lan_6_heart"]` 各调用一次。
- **执行原理 / 关键分支**：`game.state = "playing"` → `begin_chapter` → `fast_forward()` → `clear_combat_enemies()` → `state = "playing"` → `reset_bot_build()` → `player.invulnerable = 0.0` → `director.spawn_timer = 0.0` → `measure_window(40.0)`。复杂度 O(40 秒 × 30)。
- **状态与副作用**：同 `measure_window`。
- **调用例子或最短调用链**：`… --suites difficulty` → `run()` 第 11 节 → `measure_chapter("lan_1_gate")` → `measure_window(40.0)`。
- **相关测试 / 调试办法**：章节对照的意义（注释）：同一构筑、同一幕、只换章节 → 差异只可能来自难度曲线。套件 `difficulty`。

#### `func measure_acts(chapter_id: String) -> Array`
- **签名**：`func measure_acts(chapter_id: String) -> Array`
- **功能与适用状态**：**测量工具函数**。同一构筑、同一章，**逐幕**测固定 40 秒窗口，返回 6 个统计字典。
- **调用方 / 触发入口**：被 `run()` 第 11 节对 `"lan_6_heart"` 调用一次。
- **执行原理 / 关键分支**：对 `act_index` 从 0 到 `act_count() - 1`：幕号对不上就 `break`（保护）；清场 → `state = "playing"` → `reset_bot_build()` → `measure_window(40.0)` → 记录。
  - 推进到下一幕的方式（注释强调不用"再 tick 一次看状态"那种写法，因为幕已达成时会静默不动）：显式写 `act_elapsed = 99999.0` / `kills = 999` → `chronicle_tick()` → `rest` 则 `choose_rest(-1)`；否则 `phase == "act_clear"` 时 `director.next_act()`。
  - 复杂度 O(6 × 40 秒 × 30)。
- **状态与副作用**：同 `measure_window`，另加幕推进。返回数组长度应为 6。
- **调用例子或最短调用链**：`… --suites difficulty` → `run()` 第 11 节 → `measure_acts("lan_6_heart")`。
- **相关测试 / 调试办法**：`run()` 用它算 `truncated_acts` 并断言为空（"多幕窗口没有被提前截断"是独立断言，因为**静默截断**正是 TEST-001 的真因）。套件 `difficulty`。

#### `func bot_target()`
- **签名**：`func bot_target()`（源码未声明返回类型与参数）
- **功能与适用状态**：**机器人策略函数**。返回距玩家最近的**未死亡**敌人（`null` 表示没有）。
- **调用方 / 触发入口**：被 `measure_window()` 每步调用一次（40 秒 × 30 帧 = 1200 次/窗口）。
- **执行原理 / 关键分支**：线性扫 `game.enemies`，跳过 `enemy.dead`，比 `distance_to(game.player.position)`，保留最小者。`best` 初值 `null`，`best_distance` 初值 `INF`。复杂度 O(敌人数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites difficulty` → `measure_window(40.0)` → `bot_target()`。
- **相关测试 / 调试办法**：同函数在 `tests/pacing.gd::bot_target` 里多一条"守卫在场时优先打守卫"。套件 `difficulty`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。开场序列一次推到底（最多 8 次 `skip_intro()` 后 `resume()`）。
- **调用方 / 触发入口**：`run()` 内调用约 14 次。
- **执行原理 / 关键分支**：见上；无额外逻辑。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites difficulty` → `run` → `begin_chapter(...)` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `difficulty`。

#### `func seed_signature(seed_value: int) -> String`
- **签名**：`func seed_signature(seed_value: int) -> String`
- **功能与适用状态**：**确定性探针**。用指定种子开一局、推进固定步数，返回**敌人分布签名**。
- **调用方 / 触发入口**：被 `run()` 第 12 节调用 3 次（`FIXED_SEED` ×2 用于同种子比对，`FIXED_SEED + 1` ×1 用于不同种子比对）。
- **执行原理 / 关键分支**：
  - `start_run("normal", seed_value)` → `begin_chapter("lan_1_gate")` → `fast_forward()` → 循环 300 步（30fps 下 10 秒），途中自动解掉 `upgrade` / `relic` / `rest` / `resume`，并设 `player.invulnerable = 999.0`。
  - 签名 = 排序后的 `"%s@%d,%d" % [kind, roundi(x), roundi(y)]` 列表，**再加** `kills=<n>`、`attempts=<game.metrics.spawn_attempts>`、`t=%.2f`。
  - **为什么不能只有敌人位置**（注释）：v0.6.0 给廉价小怪加了独立预算之后，首章第 1 幕本来就只有几只小怪，10 秒窗口完全可能采到"场上恰好没有敌人"的一刻——那时签名是空串，「同种子两遍相同」会因为两边都空而**假过**。
  - **为什么用敌人位置当签名**：出怪位置直接由 `rng` 决定，是随机源最直接的产物；若换成计数类（击杀数、出怪次数），短窗口下常常两次都一样，「同种子两遍相同」会因为**结果本来就不敏感**而假过。
  - 复杂度 O(300 步 + 敌人数 log 敌人数)。
- **状态与副作用**：**重置本局**（`start_run`），推进 10 秒模拟。无写盘。`run()` 在调用它之前会重新 `game.start_run("normal", FIXED_SEED)` 并把种子断言写成一条独立 `check`。
- **调用例子或最短调用链**：`… --suites difficulty` → `run()` 第 12 节 → `seed_signature(20261006)` → `check(sig_a == sig_b, ...)`。
- **相关测试 / 调试办法**：对应事故 **BAL-016**（三个套件把 `game.rng.seed = X` 写在 `start_run()` **之前**，被内部 `randomize()` 冲掉，固定种子是空操作）。判据正是"**同种子两遍必须逐字相同**"——"不同种子得到不同分布"单独不足以证明种子接上了，因为 `randomize()` 之下两遍本来就不同，那一句会假过。套件 `difficulty`。

---

### 8. `tests/expansion.gd` — 5 个函数

v0.2/v0.3 内容扩展的**全模式组合压力检查**：成就筛选、角色技能与弹型、护甲 / 护盾 / 补给、
遗物去重与上限、商店限购、4 种新敌人完整蓄力周期、无尽循环的转场安全、制导与弹型、
三档音频库互斥、炼狱视野与方位提示、低生命边缘、档案往返、以及一个 6000 步的
**所有模式 × 全内容生命周期**的压力跑测。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("expansion")` → `call_deferred("run")`。无看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites expansion`。
- **执行原理 / 关键分支**：沙盒判定。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites expansion` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `expansion`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 100 处调用（含 `for` 循环内）。
- **执行原理 / 关键分支**：混合数值 / 结构 / 容器上限断言。失败不中断。**注意**：本文件的失败消息是**英文**（如 `"first kill achievement unlocks once"`），是全仓库唯一不写中文断言文本的套件。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites expansion` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `expansion`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。无显式小节标题，按顺序覆盖：成就筛选、主菜单冻结、角色序章、三角色属性与技能、分裂弹、穿透排序与跨帧去重、冰霜减速、护甲伤害下限、护盾吸收与充能、补给各种拒绝路径、遗物去重 / 上限过滤 / 展示冻结 / 无效选择、商店限购、4 种新敌人完整周期、炼狱落焰锁定与可躲、猎场 / 无尽目标、无尽循环转场安全（弹丸 / AoE 两条路径）、重开重置、制导（鼠标 / 敌人）与弹型（`wave` / `return` / `bounces`）、升级去重、三档音频库、炼狱视野与方位提示全套、低生命边缘、档案往返、**全模式 6000 步压力**。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `load("res://scenes/main.tscn").instantiate()` + `root.add_child`，`await process_frame`，`set_physics_process(false)`，`archive.persist = false`，`mark_briefings_seen()`，`achievements.persist = false`。
  - 用独立的 `Achievements.new(..., "user://test-achievements-not-written.cfg")` 并 `persist = false` 做成就筛选断言。
  - 最后一段是全模式压力：`for mode in range(game.data.modes.size())`，每模式 `start_run("nightmare")`、`game.rng.seed = 567 + mode`、跑 **6000 步**、途中自动处理 `relic` / `upgrade` / `intermission` / `choice` / `story`。
  - 复杂度：**极高**（6000 步 × 模式数，无看门狗，靠 `test_isolated.py` 的 900 秒）。
- **状态与副作用**：
  - 写 `user://test-achievements-not-written.cfg`（`persist = false`，实际不落盘）与 `user://story-expansion-test.cfg`（`Archive.new(test_path)`，**测试末尾 `DirAccess.remove_absolute` 删除**）。
  - **无 PNG**，但若命令行带 `--capture`（`"--capture" in OS.get_cmdline_user_args()`）且 `failures == 0`，会 `await capture()` 产出 7 张 **v0.2.x** 老截图（`home-v0.2.png` / `dialogue-v0.2.png` / `combat-v0.2.png` / `relics-v0.2.png` / `threat-hint-v0.2.1.png` / `low-health-v0.2.1.png` 等）。这些**不在 `tools/test_isolated.py` 的回写白名单**里。
  - 失败：`quit(1)`；成功 `quit(0)`。退出前 `game.audio.shutdown()` + `queue_free()`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites expansion` → `_initialize` → `run` → `check`；带 `--capture` 时追加 → `capture` → `snapshot`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/achievement_system.gd`、`scripts/systems/combat_system.gd`（`add_projectile` / `tick` / `explode` / `enemy_beam` / `hurt_player`）、`scripts/systems/inventory_system.gd`（`acquire` / `use_supply` / `roll` / `tick`）、`scripts/systems/upgrade_system.gd`、`scripts/systems/audio_system.gd`、`scripts/systems/vision_system.gd`、`scripts/systems/threat_hint.gd`（`pulse_scale`）、`scripts/ui/low_health_vignette.gd`（`pulse_for` / `level_for`）、`scripts/systems/story_archive.gd`、`scripts/actors/enemies/*.gd`、`scripts/main.gd`。套件 `expansion`。

#### `func snapshot(path: String) -> void`
- **签名**：`func snapshot(path: String) -> void`（协程）
- **功能与适用状态**：**截图工具函数**（协程）。与 `tests/capture.gd::snapshot` 同构：`ui.refresh` → `vision.refresh` → `queue_redraw` → 等两帧 → 等 `frame_post_draw` → `save_png`。
- **调用方 / 触发入口**：只被 `capture()` 调用 6 次。
- **执行原理 / 关键分支**：同上；headless 下 `frame_post_draw` 不发出，所以只有带 `--capture` 的真实渲染路径才会走到。
- **状态与副作用**：生成 PNG 到 `res://docs/`（沙盒内）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites expansion --capture` 不会带上它（`expansion` 不在 `CAPTURE_SUITES` 里，也不会被 `--capture` 追加）；本函数只在**直接带 `--capture` 用户参数**跑 `expansion` 时可达。
- **相关测试 / 调试办法**：套件 `expansion`。

#### `func capture() -> void`
- **签名**：`func capture() -> void`（协程）
- **功能与适用状态**：**可选截图子流程**。产出 v0.2 / v0.2.1 老截图：菜单、对话、战斗、遗物、炼狱方位提示与低生命边缘对照。
- **调用方 / 触发入口**：只被 `run()` 末尾在 `failures == 0 and "--capture" in OS.get_cmdline_user_args()` 时调用。
- **执行原理 / 关键分支**：手工摆敌群（`archer` / `sentinel` / `bomber` / `summoner`）、`inventory.acquire("orbit")`、塞一个 `chest` 拾取物、触发 `encounters.tick`；改键（`game.elapsed = 0.3` / `0.65`）拍"脉冲 / 非脉冲"两张对照。复杂度 O(6 张图)。
- **状态与副作用**：生成 `res://docs/home-v0.2.png`、`dialogue-v0.2.png`、`combat-v0.2.png`、`relics-v0.2.png`、`threat-hint-v0.2.1.png`、`low-health-v0.2.1.png`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites expansion`（不带 `--capture` 时不会走到）。
- **相关测试 / 调试办法**：套件 `expansion`。

---

### 9. `tests/field.gd` — 8 个函数

v0.3.1 场地机制与同伴指令专项：灯链、誓言钟、同伴守护指令、炼狱窄视野下的场地提示、数据校验与缺图回退。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("field")` → `call_deferred("run")`；挂 **240 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites field`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites field` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `field`（DEFAULT）。

#### `func advance(seconds: float) -> void`
- **签名**：`func advance(seconds: float) -> void`
- **功能与适用状态**：**模拟工具函数**。按 30Hz 推进真实模拟，同时自动处理升级 / 遗物面板；卡在其它面板上时直接返回。
- **调用方 / 触发入口**：被 `run()` 第 6、7 节调用约 8 次（每次 0.5 / 3.0 秒）。
- **执行原理 / 关键分支**：循环 `int(seconds * 30.0)` 次；每次先处理 `upgrade` → `choose_upgrade(0)`、`relic` → `decline_relic()`；`state != "playing"` 即 `return`（**不推进**）；否则 `game.simulate(1.0 / 30.0)`。**注意**：本函数不处理 v0.5 新增的 `rest` 状态，所以调用点必须自己 `ensure_playing()`。复杂度 O(秒数 × 30)。
- **状态与副作用**：推进模拟与面板状态。无写盘。
- **调用例子或最短调用链**：`… --suites field` → `run` → `advance(3.0)`。
- **相关测试 / 调试办法**：同类函数见 `tests/v040.gd::advance`。套件 `field`。

#### `func ensure_playing() -> void`
- **签名**：`func ensure_playing() -> void`
- **功能与适用状态**：**状态工具函数**。保证当前处于战斗状态：升级 / 遗物 / 休整面板会冻结模拟，直接结算会被状态机拒绝。
- **调用方 / 触发入口**：被 `run()` 第 7、9 节调用 5 次。
- **执行原理 / 关键分支**：`upgrade` → `choose_upgrade(0)`；`relic` → `decline_relic()`；`rest` → `choose_rest(-1)`（注释标明这是 v0.5 新增的一支）；`state in ["story", "intermission", "choice"]` → `fast_forward()`。复杂度 O(1)。
- **状态与副作用**：改变 `game.state`。无写盘。
- **调用例子或最短调用链**：`… --suites field` → `run` → `ensure_playing()` → `clear_chapter_now()`。
- **相关测试 / 调试办法**：套件 `field`。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 90 处调用。
- **执行原理 / 关键分支**：混合数值断言（修复速率 2.4/秒 ±、吹熄进度、震退伤害 ×1.25、同伴 3 秒 1~3 发）、结构断言、以及**暂停冻结**的真实帧断言（`game._physics_process(1.0 / 60.0)`）。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites field` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `field`。

#### `func clear_chapter_now() -> void`
- **签名**：`func clear_chapter_now() -> void`
- **功能与适用状态**：**流程推进工具函数**。v0.5 起一章 6 幕，逐幕推进（含休整、升级与守卫），直到章节真正结算。循环上限 32。
- **调用方 / 触发入口**：被 `run()` 第 7、9 节调用 2 次。
- **执行原理 / 关键分支**：与 `tests/achievements.gd::finish_chapter` 几乎同构，但多了一段收尾：主循环之后另有一个 6 次的小循环，用 `game.director.tick(0.01)`（而非 `chronicle_tick`）收掉残留守卫。复杂度 O(32 × 6)。
- **状态与副作用**：大幅推进章节状态。无写盘。
- **调用例子或最短调用链**：`… --suites field` → `run` → `ensure_playing()` → `clear_chapter_now()`。
- **相关测试 / 调试办法**：同构函数见 `tests/runtime.gd::clear_chapter_now`、`tests/story.gd::clear_chapter_now`（这两个与本文件**逐字相同**，属有意复制的三份）。套件 `field`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。13 个小节：① 契约与数据校验；② 守灯：生成与冻结；③ 充能 / 点亮 / 离开回落；④ 灯区迟缓 + 主灯修复；⑤ 吹熄与恢复；⑥ 预警攻击打灭次灯；⑦ 章节奖励与事实旗标；⑧ 失败重开：灯链要干净重建；⑨ 誓约钟；⑩ 同伴守护指令；⑪ 炼狱视野下的场地提示；⑫ 缺图回退；⑬ 固定种子可重复。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `set_physics_process(false)` + `await process_frame`；`archive` / `achievements` persist 关闭；`mark_briefings_seen()`。
  - 第 1 节先做**数据破坏测试**：`broken.chapters["lan_2_tower"]["objective"]["lamps"][0]["position"] = [10, 10]` 与 `bell.interval = 0.5`，断言 `validate()` 真的把它们报出来（"人为破坏数据必须被报出来，而不是静默接受"）。
  - 第 5 节有一段重要的**隔离手法**（源码长注释）：吹熄断言里那几只 `crawler` 必须一直待在灯的半径里，否则断言就是在赌运气——简单难度下自动瞄准一记暴击就能秒掉 21 血的爬行者；而守灯章节里近战的移动焦点是**主灯**而不是玩家，约 1.2 秒就走出灯的半径，正好卡在吹熄 1.2~1.6 秒的边界上（v0.6.0 调难度曲线让 RNG 序列移动之后，这条断言开始**间歇失败**）。这里同时把生命拉高（不被秒）并把 `channel` 拉满（`move_to` 在 `channel > 0` 时速度归零），两者都只隔离"被测机制"。
  - 第 10 节有同类修正：同伴射击相位要先 `game.ally.shot_timer = 0.0` 对齐到窗口起点（v0.6.0 改地图主题后 RNG 序列变化，这条翻过一次）。
  - 复杂度：**高**（240 秒看门狗）。
- **状态与副作用**：
  - 写 `user://test-field-achievements.cfg`（`sandbox.persist = false`，实际不落盘）。
  - **无 PNG**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `FIELD-CLEAN: checks=N failures=M`。
  - 退出前 `game.audio.shutdown()` + `queue_free()`（避免 Ogg 残留）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites field` → `_initialize` → `run` → `advance` / `ensure_playing` / `clear_chapter_now` / `pressure_run` / `fast_forward` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/lamp.gd`、`scripts/systems/lamp_chain.gd`、`scripts/systems/oath_bell.gd`、`scripts/systems/beacon.gd`、`scripts/systems/story_graph.gd`、`scripts/systems/threat_hint.gd`、`scripts/systems/achievement_system.gd`、`scripts/systems/story_archive.gd`、`scripts/systems/combat_system.gd`（`explode` / `enemy_beam` / `hurt_enemy`）、`scripts/actors/ally.gd`（`goal_point` / `guard_point`）、`scripts/main.gd`（`ally_order` / `toggle_ally_order` / `ally_order_text` / `ally_guard_kind` / `ally_guard_point` / `chapter_facts` / `field_status_text` / `spawn_duel_target` / `setup_mission_actors` / `quit_flow`）。套件 `field`。

#### `func pressure_run(seed_value: int) -> Dictionary`
- **签名**：`func pressure_run(seed_value: int) -> Dictionary`
- **功能与适用状态**：**可重复性探针**。固定种子的压力片段：同一条件下重复执行，比较灯链状态。
- **调用方 / 触发入口**：被 `run()` 第 13 节调用 3 次（`4242` ×2 比对，`99` ×1 作反例）。
- **执行原理 / 关键分支**：
  - `game.rng.seed = seed_value`；`player.level = 1`；`player.xp = 0`；`inventory.reset_stage()`——**两次跑测必须从同一状态开始**（等级 / 经验会影响伤害与 rng 消耗，上一轮留下的等级会让第二次消耗不同的随机数）。
  - `begin_chapter("lan_2_tower")` → `fast_forward()` → `player.invulnerable = 100` → 放 6 只 `crawler`（位置取 `nodes()[i % 2].position + Vector2(i * 8, 0)`）→ 跑 240 步。
  - 返回 `{lit, snuffed, lamp0, lamp1}`（后两个是 `roundi(charge * 100)`）。
  - 复杂度 O(240 步)。
- **状态与副作用**：重置玩家等级 / 经验与关卡状态。无写盘。
- **调用例子或最短调用链**：`… --suites field` → `run()` 第 13 节 → `pressure_run(4242)` → `check(str(run_a) == str(run_b), ...)`。
- **相关测试 / 调试办法**：注意第三条断言写的是 `check(str(run_a) != str(run_c) or true, ...)`——**恒真**（`or true`），只用于说明随机来源，不构成有效断言。套件 `field`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。跳过章节卡与对话，直达战斗 / 抉择状态（与玩家按 Esc 跳过是同一路径）。
- **调用方 / 触发入口**：`run()` 内调用约 14 次，另被 `ensure_playing()` 与 `pressure_run()` 调用。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites field` → `run` → `begin_chapter(...)` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `field`。

---

### 10. `tests/isolate_guard.gd` — 3 个函数

测试隔离护栏。**这不是一个套件**（没有 `run()`，`extends RefCounted`），而是被其余 **31 个** `tests/*.gd`
以 `preload("res://tests/isolate_guard.gd")` 引用的**库**。完整背景见本卷第三节。

#### `static func _is_sandbox_path(user_dir: String) -> bool`
- **签名**：`static func _is_sandbox_path(user_dir: String) -> bool`（**static**）
- **功能与适用状态**：**纯函数**——判断给定路径是否指向沙盒。不读环境、不碰文件系统，因此可以被 `tests/sandbox_guard.gd` 零副作用地断言（即使判定逻辑写错，测试也不会污染真实存档）。
- **调用方 / 触发入口**：`is_sandbox()` 调用它；`tests/sandbox_guard.gd::run()` 直接调它 9 次做边界断言。
- **执行原理 / 关键分支**：
  1. `var trimmed := user_dir.rstrip("/\\")` —— **去掉结尾分隔符**，因为带尾斜杠时 `get_file()` 会返回空串。
  2. `trimmed == ""` → `false`。
  3. 返回 `trimmed.get_file().begins_with(SANDBOX_PREFIX)`，前缀常量 `SANDBOX_PREFIX := "EmberwatchSandbox-"`。
  - **关键**：只匹配**最后一段目录名**，不做整条路径的子串匹配——旧实现用子串匹配，只要用户名或上层目录含 `Sandbox` 就会误判为隔离环境。
  - 复杂度 O(路径长度)。
- **状态与副作用**：纯函数，零副作用。**不写 `user://`**。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites sandbox_guard` → `sandbox_guard.run()` → `Isolate._is_sandbox_path("/Users/dev/Library/Application Support/EmberwatchSandbox-20260929-013519-39796")`。
- **相关测试 / 调试办法**：断言在 `tests/sandbox_guard.gd`；套件 `sandbox_guard`。

#### `static func is_sandbox() -> bool`
- **签名**：`static func is_sandbox() -> bool`（**static**）
- **功能与适用状态**：**谓词**。当前 `user://` 是否指向沙盒。
- **调用方 / 触发入口**：被 `require_sandbox()` 调用；被 `tests/sandbox_guard.gd::run()` 直接断言 1 次。
- **执行原理 / 关键分支**：`return _is_sandbox_path(OS.get_user_data_dir())`。复杂度 O(1)。
- **状态与副作用**：只读 `OS.get_user_data_dir()`。
- **调用例子或最短调用链**：`… --suites sandbox_guard` → `sandbox_guard.run()` → `Isolate.is_sandbox()`。
- **相关测试 / 调试办法**：套件 `sandbox_guard`。

#### `static func require_sandbox(suite: String) -> bool`
- **签名**：`static func require_sandbox(suite: String) -> bool`（**static**）
- **功能与适用状态**：**每个套件入口的第一条语句**。返回 `true` 表示可以继续；`false` 表示已请求退出（**调用方必须直接 `return`**）。
- **调用方 / 触发入口**：被全部 31 个 `tests/*.gd` 的 `_initialize()` 调用，入参是套件名字符串（如 `"achievements"`、`"difficulty"`）。
- **执行原理 / 关键分支**：
  - `is_sandbox()` 为真 → `print("[isolate] %s 运行在沙盒 user://：%s")` 并返回 `true`。
  - 为假 → `push_error("FAIL: %s 未在隔离环境运行，已中止（user://=%s）")` → `print("FAIL: %s 未在隔离环境运行。请使用 python3 tools/test_isolated.py 运行测试。")` → `Engine.get_main_loop().quit(2)` → 返回 `false`。
  - 复杂度 O(1)。
- **状态与副作用**：
  - **退出码 2**（区别于断言失败的 1）。
  - 两条失败文本：`push_error` 版进 stderr / Godot 错误流，`print` 版进 stdout——**两者都会被 `test_isolated.py` 的 `ERROR` / `SCRIPT ERROR` 正则捕获**，因此护栏被触发时该套件必判 FAIL。
  - **不写 `user://`**。
- **调用例子或最短调用链**：
  - 合法：`python3 tools/test_isolated.py --suites story` → `story._initialize()` → `Isolate.require_sandbox("story")` → `true` → `call_deferred("run")`。
  - 被拒：`godot --path <真实仓库> --script tests/story.gd` → `require_sandbox("story")` → `false` → 打印指引 + `quit(2)`，**测试体一行都不执行**。
- **相关测试 / 调试办法**：`tests/sandbox_guard.gd` 用**静态源码扫描**钉住它不能重新引入环境变量自证分支（断言代码里不含 `EMBERWATCH_TEST_SANDBOX`、不含 `OS.get_environment`、且保留 `SANDBOX_PREFIX`）。套件 `sandbox_guard`。

---

### 11. `tests/metrics.gd` — 5 个函数

`RunMetrics` 不变量（v0.6.0）。**本文件正被并发修改；以下以最后扫描的工作树版本为准。**

这些断言保护的是**口径**，不是平衡结果：
- 一次出怪机会只产生一条终止记录（互斥），失败原因之和 == 尝试数；
- 软上限（每幕声明）与硬上限（全局 64）分开记；
- **同时蓄力上限属于攻击调度，不是出怪约束**；
- `debug` 来源不进入平衡统计；
- 重燃本章不重置 run 级累计，只推进尝试序号；
- 默认不写盘、不碰 `user://`。

源码注释明确：「本套件**不断言**『后章应该更难』这类尚未验证的平衡结论。**测试保护规则；报告验证趋势；真人验证体验。**」

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("metrics")` → `call_deferred("run")`；挂 **120 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites metrics`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites metrics` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `metrics`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 50 处调用。
- **执行原理 / 关键分支**：纯单元断言 + 集成断言混合。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites metrics` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `metrics`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。开场序列一次推到底。注释强调：不推完就永远进不了 `"playing"`，`simulate()` 一步都不会走。
- **调用方 / 触发入口**：被 `run()` 第 4 节调用 1 次。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites metrics` → `run` → `begin_chapter("lan_1_gate")` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `metrics`。

#### `func terminal_sum(m) -> int`
- **签名**：`func terminal_sum(m) -> int`（参数 `m` 源码未标注类型）
- **功能与适用状态**：**工具函数**。终止记录之和——这是"互斥"的可执行定义。
- **调用方 / 触发入口**：被 `run()` 第 1、4 节调用 3 次（纯单元一次、真实运行一次，另一次用于第 1 节的初始零值断言）。
- **执行原理 / 关键分支**：返回 `m.spawn_success + m.spawn_blocked_soft_cap + m.spawn_blocked_hard_cap + m.spawn_blocked_budget + m.spawn_no_valid_kind`。
  - 与之配套的断言是 `terminal_sum(m) == m.spawn_attempts`——**每一条终止记录都属于且只属于一次尝试**。
  - 复杂度 O(1)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites metrics` → `run` → `terminal_sum(mm)` → `check(terminal_sum(mm) == mm.spawn_attempts, ...)`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/run_metrics.gd` 的五个 `SPAWN_*` 常量与 `spawn_attempts`。套件 `metrics`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。6 个小节：① 纯单元：口径互斥与计数；② 攻击闸门独立于出怪闸门；③ 分段与重燃语义；④ 集成：真实运行里驱动出怪与攻击闸门；⑤ `debug` 来源不污染平衡统计；⑤b 攻击队列去重；⑥ 采样有界、不写盘。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 第 1–3 节是**纯单元**：`Metrics.new()` 后手工喂事件。注意注释「`RefCounted` 由引用计数回收，**不能 `free()`**」——这是本项目的一个常见坑。
  - 第 4 节起实例化主场景，跑 600 步（约 20 秒），期间自动解掉 `upgrade` / `relic` / `rest`。
  - 第 4 节有一条**分层语义断言**：v0.6.0 起硬上限分层——长夜纪事在 64 之上叠加 swarm 加成，旧三幕 / 猎场 / 无尽仍严格等于 64。因此断言不能写死常数，而是断言 `snap["population"]["hard_cap"] == game.hard_enemy_cap()`。为观察"非纪事"的一侧，临时 `game.director.mission = {}` 再**原样放回**（`saved_mission`），并额外断言"放回 mission 后重新吃加成（状态已还原）"。
  - 第 5b 节是**真实事故的回归**：被并发上限挡住的敌人 `attack_timer` 仍 ≤ 0，下一帧会再调一次，一直空转到成功。按调用次数统计会得到「98% 被挡」这种被放大成假象的数字（实测某格 12184 次调用 / 1200 帧 ≈ 10 次/帧，而全屏才 27 只敌人）。因此每个等待中的敌人**只允许上报一次**，拿到令牌时清零。这一节断言"连续 10 次调用中只上报 1 次"。
  - 第 5b 节还断言「**问许可不计入起手**」——起手只在 `begin_windup()` 里计，否则无冷却守卫的调用方会按帧放大。
  - 复杂度：中等（120 秒看门狗）。
- **状态与副作用**：
  - **不写 `user://`**（`archive.persist` / `achievements.persist` / `tutorial.persist` 全 false）。第 6 节还断言 `user_dir.begins_with("/") or user_dir.contains(":")`（路径可解析）。
  - **无 PNG**。
  - 第 6 节断言 `mm.detailed == (OS.get_environment("EMBERWATCH_METRICS") == "1")`——高粒度采样仅由环境变量开启，**默认关闭**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `METRICS-CLEAN: checks=N failures=M`。
  - 退出前 `game.audio.shutdown()` + `queue_free()`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites metrics` → `_initialize` → `run` → `terminal_sum` / `fast_forward` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/run_metrics.gd`（`note_spawn_opportunity` / `note_spawn` / `note_attack_started` / `note_attack_blocked` / `attack_attempts_total` / `begin_chapter` / `begin_attempt` / `begin_act` / `reset` / `snapshot` / `samples` / `SAMPLE_CAP` / `HARD_CAP` / `detailed` / `spawn_by_kind` / `spawn_by_combo` / `spawn_by_source`）、`scripts/main.gd`（`metrics` / `hard_enemy_cap` / `can_begin_attack` / `spawn_enemy`）。套件 `metrics`。
- **配套报告**：`tools/balance_report.py`；环境变量 `EMBERWATCH_METRICS=1` 打开高粒度采样。

### 12. `tests/metrics_probe.gd` — 9 个函数

观测探针（v0.6.0）：让难度报告读**实测值**，而不是只做解析式复算。
**本文件不在 `tools/test_isolated.py` 的任何套件列表里**——它由 `tools/difficulty_report.py --observed`
驱动，但**共用同一套隔离流程**（`import test_isolated`，不复制一份）。

两段扫描，回答两个不同的问题：
- **A. 用例扫描**（打印 `METRICS-JSON`）：3 难度 × 3 角色 × 3 章节阶段 × 15 秒。
- **B. 幕扫描**（打印 `METRICS-ACT-JSON`）：3 难度 × 3 章节阶段 × 全部 6 幕 × **整幕**。
  窗口由**幕的自然边界**切，不由步数切（C14 改）。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：入口。`require_sandbox("metrics_probe")` → `call_deferred("run")`；挂 **900 秒**看门狗。
- **调用方 / 触发入口**：由 `tools/difficulty_report.py` 在隔离沙盒里启动；也可用 `python3 tools/test_isolated.py --suites metrics_probe` 手工跑（套件名不在列表里，但 `—suites` 是显式指定的，`run_suite()` 只检查 `tests/metrics_probe.gd` 是否存在）。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。900 秒是因为 B 段每幕最长 315 秒。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites metrics_probe`，或 `python3 tools/difficulty_report.py --observed`（后者会自行建沙盒）。
- **相关测试 / 调试办法**：报告文档 `docs/generated/difficulty-report.md`。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 8 处调用（含循环外）——**这是本套件最"轻断言、重输出"的特点**：它主要产出 JSON 供报告消费，断言只用于保证数据本身有效。
- **执行原理 / 关键分支**：失败不中断；`emitted` 变量单独统计产出的格数。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites metrics_probe` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `metrics_probe`（非标准）。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。开场序列一次推到底。
- **调用方 / 触发入口**：`run()` 内 A 段调用 9 次、B 段调用 9 次，共 18 次。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites metrics_probe` → `run` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `metrics_probe`。

#### `func pin_beacon() -> void`
- **签名**：`func pin_beacon() -> void`
- **功能与适用状态**：**探针取舍函数**。钉住灯芯血量（`game.beacon.hp = maxf(game.beacon.hp, 100000.0)`），与"玩家无敌"同类。
- **调用方 / 触发入口**：被 `drive()` 与 `drive_act()` 的每步调用。
- **执行原理 / 关键分支**：
  - **事故（C15 查因）**：`mid` 章档（`lan_4_together`）只采到 1 幕，长期登记为"defend 幕不守灯"。实际是**登记的位置错了**——那一章的**章节级** `kind` 是 `defend`，于是 `setup_mission_actors()` 在**章节开局**就放下了灯芯（`弩位灯`，hp 130），**与当前第几幕无关**（第 1、2 幕明明是 `purge` / `survive`，灯芯却一直在场上）。被动机器人不守灯，灯芯被打掉 → 任务失败 → `lost`，采样在第 2 幕前就断了。
  - **为什么钉 hp 而不是删灯芯**：保留它的**索敌作用**——近战敌人的目标判定是 `beacon.hp > 0` 时打灯芯，所以敌人的走位与真实游玩一致，只是不会把任务打输。
  - **代价明确**：防御幕的"能不能守住"本探针**测不了**，与"测不了死亡率"同一条边界。
  - 复杂度 O(1)。
- **状态与副作用**：改 `beacon.hp`。无写盘。
- **调用例子或最短调用链**：`… --suites metrics_probe` → `run()` B 段 → `drive_act(12000)` → `pin_beacon()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/beacon.gd`、`scripts/main.gd::setup_mission_actors`。套件 `metrics_probe`。

#### `func drive(steps: int) -> void`
- **签名**：`func drive(steps: int) -> void`
- **功能与适用状态**：**A 段驱动器**。跑一段固定步数并处理途中弹出的面板。
- **调用方 / 触发入口**：被 `run()` A 段调用 9 次（`CASE_STEPS = 450`，30fps 下 15 秒）。
- **执行原理 / 关键分支**：每步分流——`upgrade` / `relic` / `rest` 各自解掉；`state not in ["playing","lost","won","ending","menu"]` 时 `game.resume()` 兜底拉回战斗；然后 `player.invulnerable = 999.0` + `pin_beacon()` + `simulate(1.0/30.0)`。
  - **探针让玩家无敌**（沿用 `tests/warnings.gd` 的做法）：机器人不会走位，噩梦档后期会在采样窗口内死亡（`state` 变 `lost`），扫描中断。本探针测的是**人口与闸门约束**，玩家承伤是干扰项。
  - **代价明确**：本扫描**不能**回答死亡率、承伤、续航相关问题。
  - 复杂度 O(steps)。
- **状态与副作用**：改 `player.invulnerable` / `beacon.hp`。无写盘。
- **调用例子或最短调用链**：`… --suites metrics_probe` → `run()` A 段 → `drive(450)`。
- **相关测试 / 调试办法**：套件 `metrics_probe`。

#### `func drive_act(cap: int) -> int`
- **签名**：`func drive_act(cap: int) -> int`
- **功能与适用状态**：**B 段驱动器**。把**当前这一幕跑完**，返回实际步数。
- **调用方 / 触发入口**：被 `run()` B 段每幕调用一次（最多 18 次）。
- **执行原理 / 关键分支**：
  - **为什么不再采固定 40 秒**（源码注释）：幕长 240–315 秒（且第 1 幕是 0 秒的击杀幕），40 秒窗口只覆盖幕首的爬升段，会把开头那一段的斜率当成整幕的水平——C6 的结论有一半就是这么错掉的，C7 把窗口从 15 秒扩到 40 秒只是把偏差改小，没有消除。
  - **现在窗口由玩法事件定义，不由步数定义**：停条件是幕结束（`phase != "active"`）、幕号变化（`act_index != start_act`）、或离开可玩状态。
  - 返回实际步数供报告做**速率归一**——原先一律除 40 秒，对提前结束的幕（防御幕信标被打掉、清剿幕提前达标）是错的。
  - `cap` 由调用方给 `ACT_STEP_CAP = 12000`（最长的一幕 315 秒 = 9450 步，留余量）。**撞到上限意味着这一幕不会自然收束**，会记一条 `PROBE-NOTE`。
  - 复杂度 O(cap)。
- **状态与副作用**：同 `drive`。无写盘。
- **调用例子或最短调用链**：`… --suites metrics_probe` → `run()` B 段 → `drive_act(12000)` → `complete_act()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/stage_director.gd`（`act_index` / `phase` / `act_kind`）。套件 `metrics_probe`。

#### `func complete_act() -> void`
- **签名**：`func complete_act() -> void`
- **功能与适用状态**：**B 段推进函数**。完成当前幕，让下一幕**自然**开始。
- **调用方 / 触发入口**：被 `run()` B 段每幕跑完后调用一次。
- **执行原理 / 关键分支**：
  - **不强行 `_enter_act` 跳幕**（注释）：幕完成时 `on_act_finished` 会把 `state` 切成 `"rest"`，而休整里的 `next_act()` 才会推进幕；强行跳幕会与它冲突，把游戏卡在非 `playing`——**这正是第一版探针幕 2~6 全为 0 的原因**。
  - 沿用 `tests/field.gd` 已验证的做法：推满 `elapsed` / `kills` 并 `chronicle_tick()`；决斗幕用 `mark_target_down()`；守卫幕需要先把守卫打倒（内层 8 次循环）。
  - 注意**不能**写成"循环推满"——`field.gd` 那个循环是用来清空**整章**的，照搬到"每幕一次"的调用点会一次推进两幕。
  - 最后处理幕间面板（`rest` → `choose_rest(-1)` 内含 `next_act()`；`upgrade` / `relic` 同理），内层上限 8。
  - 复杂度 O(8 + 8)。
- **状态与副作用**：推进幕与章节状态。无写盘。
- **调用例子或最短调用链**：`… --suites metrics_probe` → `run()` B 段 → `drive_act` → `complete_act()`。
- **相关测试 / 调试办法**：套件 `metrics_probe`。

#### `func spawn_delta(before: Dictionary, after: Dictionary) -> Dictionary`
- **签名**：`func spawn_delta(before: Dictionary, after: Dictionary) -> Dictionary`
- **功能与适用状态**：**工具函数**。算两个 `snapshot()["spawn"]` / `["attack"]` 分区之间的增量。
- **调用方 / 触发入口**：被 `run()` B 段每幕调用 2 次（`spawn` 与 `attack` 各一次）。
- **执行原理 / 关键分支**：遍历 `after` 的键，`key.begins_with("by_")` 的**跳过**（那是嵌套字典，不能相减），其余取 `int(after[key]) - int(before.get(key, 0))`。复杂度 O(键数)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：`… --suites metrics_probe` → `run()` B 段 → `spawn_delta(sp_before, snap2["spawn"])`。
- **相关测试 / 调试办法**：套件 `metrics_probe`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。外层 `for stage in STAGES` × `for difficulty in DIFFICULTIES`；每个组合先跑 A 段（3 角色 × 450 步），再跑 B 段（角色固定为岚，逐幕）。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 常量：`STAGES = [early→lan_1_gate, mid→lan_4_together, late→lan_6_heart]`、`DIFFICULTIES = [story, normal, nightmare]`、`CASE_STEPS = 450`、`ACT_STEP_CAP = 12000`、`SEED = 20261006`。
  - `game.metrics.detailed = true` —— 探针**显式打开**时间序列（正常游玩不开）。
  - A 段每格：`start_run(difficulty, SEED)` → `begin_chapter` → `fast_forward` → `drive(CASE_STEPS)` → `snapshot(game)` → 附上 `samples_raw` 与 `case` 元信息 → `print("METRICS-JSON: " + JSON.stringify(snap))`。
  - 未进入 `playing` 的格会 `check(false, ...)` 并 `continue`（**A 段失败就跳过该格**）。
  - B 段每幕：记录 `sp_before` / `at_before` → `drive_act` → `natural = used < ACT_STEP_CAP` → 打印 `METRICS-ACT-JSON`（含 `seconds` = `used / 30.0`、`natural`、`spawn` / `attack` 增量、`population`）→ `complete_act()`。
  - 未自然收束时打印 `PROBE-NOTE: … 第N幕未在 12000 步内自然收束（kind=…），窗口被安全阀截断`。
  - 离开 `playing` 时打印 `PROBE-NOTE: … 在第N幕前离开 playing（…），已采 M 幕`；若 `step == 0` 则 `check(false, "B段 … 一幕都没采到")`。
  - **口径说明（写进报告，不要静默）**：每幕开跑前只清**统计窗口**（`metrics.begin_act` + `samples.clear()`），**不动战场**——上一幕残留的敌人会算进本幕开头的同屏数，这是有意的。
  - 复杂度：**最高**（900 秒看门狗）。
- **状态与副作用**：
  - **不写 `user://`**（`archive.persist` / `achievements.persist` / `tutorial.persist` 全 false）。**无 PNG**。
  - 输出：大量 `METRICS-JSON:` / `METRICS-ACT-JSON:` / `PROBE-NOTE:` 行到 stdout，由 `tools/difficulty_report.py` 解析。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `METRICS-PROBE-CLEAN: checks=N failures=M grids=G`。
  - 退出前 `game.audio.shutdown()` + `queue_free()`。
- **调用例子或最短调用链**：`python3 tools/difficulty_report.py --observed` → 内部 `iso.prepare_project` → 跑 `tests/metrics_probe.gd` → `run()` → `drive` / `drive_act` / `complete_act` / `pin_beacon` / `spawn_delta` / `fast_forward`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/run_metrics.gd`（`detailed` / `samples` / `begin_act` / `snapshot`）、`scripts/systems/stage_director.gd`、`scripts/main.gd`。报告产出 `docs/generated/difficulty-report.md`。相关登记条目：`docs/development/RELEASE_GATE_GAPS.md` 第 101 行提到它的 27 用例矩阵（3 难度 × 3 角色 × 3 章节阶段）。

---

### 13. `tests/overlay.gd` — 12 个函数

遮罩层返回回归（v0.4.1 发现、v0.5.0 修复的**阻断缺陷**）。

**用户报告**：最终结算页点"查看章节图 · 因果账本"（印记）后返回**卡死**。
**实际代码路径**：`show_map()` 会 `ui.panel.hide()`，而 `close_map()` 只处理 `menu` 与 `paused` 两种 `state`，
`ending` 没有恢复路径——章节图关掉了、结局面板也没回来，页面停在空白，按钮全部失效。

这份脚本按"先复现再修复"的顺序写：**每条断言在旧代码上都会失败**。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("overlay")` → `call_deferred("run")`；挂 **120 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites overlay`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites overlay` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `overlay`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()`、`check_actions_visible()`、`open_and_close_map()` 调用，约 150 处（含循环展开）。
- **执行原理 / 关键分支**：混合状态断言、几何断言（`Rect2.encloses` / `intersects`）、以及**字典相等断言**（`before == after`，用于证明"开关章节图不会重复结算"）。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites overlay` → `run` → `open_and_close_map("结局页第 1 次", "ending")` → `check`。
- **相关测试 / 调试办法**：套件 `overlay`。

#### `func all_buttons() -> Array`
- **签名**：`func all_buttons() -> Array`（源码未标注返回元素类型）
- **功能与适用状态**：**工具函数**。收集面板上的全部按钮——行动按钮挂在页脚的 `HBoxContainer` 里，所以要多找一层。
- **调用方 / 触发入口**：被 `button_texts()`、`press_button()`、`check_actions_visible()` 调用。
- **执行原理 / 关键分支**：遍历 `[game.ui.box, game.ui.footer]`：`child is Button` 直接收；`child is Container` 再遍历一层的子节点收 `Button`。**只递归两层**。复杂度 O(按钮数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites overlay` → `run` → `check_actions_visible("结局页")` → `all_buttons()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/ui/game_ui.gd` 的 `box` / `footer`。套件 `overlay`。

#### `func button_texts() -> Array[String]`
- **签名**：`func button_texts() -> Array[String]`
- **功能与适用状态**：**工具函数**。面板上**可见**按钮的文案（用于断言"按钮回来了、还能用"）。
- **调用方 / 触发入口**：被 `run()` 与 `has_button()` 调用。
- **执行原理 / 关键分支**：遍历 `all_buttons()`，`is_visible_in_tree()` 才收 `text`。复杂度 O(按钮数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites overlay` → `run` → `button_texts()` → `check(ending_buttons.size() >= 3, ...)`。
- **相关测试 / 调试办法**：套件 `overlay`。

#### `func press_button(fragment: String) -> bool`
- **签名**：`func press_button(fragment: String) -> bool`
- **功能与适用状态**：**工具函数**。真的按下去：走 `Button.pressed` → 点击音效 → 回调 这条真实路径。返回是否找到并按下。
- **调用方 / 触发入口**：被 `open_and_close_map()` 与 `run()` 第 2、3、5 节调用，共约 10 次。
- **执行原理 / 关键分支**：遍历 `all_buttons()`，第一个"可见且 `text.contains(fragment)`"的按钮 `button.pressed.emit()` 并返回 `true`；都不匹配返回 `false`。
  - **与 `tests/acts.gd::click` 不同**：这里用 `pressed.emit()`（合成信号），不是真实鼠标注入。对本文件的被测缺陷（**返回后按钮是否还在**）足够——它测的是"按钮存在且回调接通"，不是"按钮有没有被遮挡"。
  - 复杂度 O(按钮数)。
- **状态与副作用**：触发按钮回调，可能改变 `game.state`、播放点击音效。无写盘。
- **调用例子或最短调用链**：`… --suites overlay` → `run` → `press_button("章节图")`。
- **相关测试 / 调试办法**：套件 `overlay`。

#### `func has_button(fragment: String) -> bool`
- **签名**：`func has_button(fragment: String) -> bool`
- **功能与适用状态**：**谓词工具函数**。可见按钮里是否有文案含某片段者。
- **调用方 / 触发入口**：被 `run()` 调用约 8 次（`"重走这条线"` / `"切换角色"` / `"章节图"` / `"重燃本章"` / `"继续"`）。
- **执行原理 / 关键分支**：遍历 `button_texts()`，`text.contains(fragment)` 即 `true`。复杂度 O(按钮数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites overlay` → `run` → `has_button("重走这条线")`。
- **相关测试 / 调试办法**：套件 `overlay`。

#### `func panel_visible() -> bool`
- **签名**：`func panel_visible() -> bool`
- **功能与适用状态**：**谓词工具函数**。`game.ui.panel.visible and game.ui.panel.is_visible_in_tree()`。
- **调用方 / 触发入口**：被 `open_and_close_map()` 与 `run()` 调用约 8 次。
- **执行原理 / 关键分支**：无分支。**两个条件都要**：`visible` 只反映自身标志，`is_visible_in_tree()` 才反映父链是否也可见。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites overlay` → `open_and_close_map("结局页第 1 次", "ending")` → `panel_visible()`。
- **相关测试 / 调试办法**：套件 `overlay`。

#### `func save_snapshot() -> Dictionary`
- **签名**：`func save_snapshot() -> Dictionary`
- **功能与适用状态**：**工具函数**。档案与成就的"可见状态"快照：用来证明重画不会重复结算。
- **调用方 / 触发入口**：被 `open_and_close_map()` 调用 2 次（`before` / `after`），比对 `before == after`。
- **执行原理 / 关键分支**：返回 6 个键：`victories`（int）、`endings` / `echoes`（`.duplicate()`）、`memories`（**size**，不是内容）、`unlocked` / `progress`（`.duplicate()`）。复杂度 O(容器大小)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites overlay` → `open_and_close_map(...)` → `save_snapshot()` → `check(before == after, ...)`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/story_archive.gd`、`scripts/systems/achievement_system.gd`。套件 `overlay`。

#### `func canvas_rect(control: Control) -> Rect2`
- **签名**：`func canvas_rect(control: Control) -> Rect2`
- **功能与适用状态**：**几何工具函数**。沿父链累加 `position` 求画布坐标矩形。
- **调用方 / 触发入口**：被 `check_actions_visible()` 调用（面板 / 滚动区 / 每个按钮）。
- **执行原理 / 关键分支**：同 `tests/dialogue_ui.gd::canvas_rect`——`get_global_rect()` 在隐藏容器上返回未布局的最小尺寸，不能用。复杂度 O(父链长度)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites overlay` → `check_actions_visible("结局页")` → `canvas_rect(button)`。
- **相关测试 / 调试办法**：套件 `overlay`。

#### `func check_actions_visible(label: String) -> void`
- **签名**：`func check_actions_visible(label: String) -> void`
- **功能与适用状态**：**断言工具函数**。行动按钮必须固定在可见区：不能落在滚动区里，也不能被面板裁掉。
- **调用方 / 触发入口**：被 `run()` 调用 2 次（`"结局页"` / `"失败页"`）。
- **执行原理 / 关键分支**：**刻意分三层断言，因为它们各自能独立失败（真实验收各抓到过一次）**：
  1. 不在滚动区里——旧版按钮排在因果账本后面，要滚动才看得见（`not scroll_rect.encloses(rect)`）；
  2. 完整落在面板内（`panel_rect.encloses(rect)`）且 `rect.end.y <= 800.0`；
  3. 按钮之间有真实尺寸（`≥60×40`）且互不重叠——**容器没把尺寸下发时，所有按钮会重叠在 (0,0)，这种状态同时满足上面两条断言，只有单独量重叠才抓得到**。
  - 另有 `check(rects.size() >= 2, ...)` 防空转。
  - 复杂度 O(按钮数²)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites overlay` → `run` → `check_actions_visible("结局页")`。
- **相关测试 / 调试办法**：被测试源码 `scripts/ui/game_ui.gd`（面板 / 滚动区 / 页脚布局）、`scripts/ui/chapter_map.gd`。套件 `overlay`。

#### `func open_and_close_map(label: String, expect_state: String) -> void`
- **签名**：`func open_and_close_map(label: String, expect_state: String) -> void`
- **功能与适用状态**：**断言工具函数 + 回归核心**。打开章节图再返回，断言返回后**原面板必须重新出现**且没有重复结算。
- **调用方 / 触发入口**：被 `run()` 调用 5 次（结局页 ×3 循环 + 失败页 + 暂停页）。
- **执行原理 / 关键分支**：`before = save_snapshot()` → `press_button("章节图")` → 断 `state == "map"`、`ui.map_open()`、`not panel_visible()`（打开时原面板让位）→ `game.close_map()` → 断 `state == expect_state`、`not ui.map_open()`、**`panel_visible()`**（"旧版这里是空白页"）→ `after = save_snapshot()` → 断 `before == after`。
  - `expect_state` 由调用方给：`"ending"` / `"lost"` / `"paused"`。
  - 复杂度 O(1)。
- **状态与副作用**：改变 `game.state`；可能触发按钮回调。
- **调用例子或最短调用链**：`… --suites overlay` → `run()` 第 1 节 → `open_and_close_map("结局页第 1 次", "ending")` → `press_button` / `save_snapshot` / `panel_visible`。
- **相关测试 / 调试办法**：被测试源码 `scripts/main.gd`（`show_map` / `close_map` / `show_ending` / `state`）、`scripts/ui/game_ui.gd`（`map_open` / `panel`）。套件 `overlay`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。6 个小节：① 先走到结局页；② 返回后按钮可用性；③ 失败页 → 章节图 → 返回；④ 暂停 / 战斗中 / 设置；⑤ 成就页往返；⑥ 章节图右栏排版。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `set_physics_process(false)` + `await process_frame`；`archive` / `achievements` persist 关闭；`mark_briefings_seen()`。
  - 第 1 节用固定抉择链 `["carry_mi","speak_truth","trust_yin","keep_memory","open_gate","share_ember"]` 走 `game.story` 到 `lan_complete` 结局，然后 `game.show_ending(final_ending)`——与玩家一致的路径（不写档）。
  - 第 6 节**直接量纯函数**：`load("res://scripts/ui/chapter_map.gd")` 的 `right_column(ledger_lines, relations, endings)`。9 组探针（`[0,4,3]` … `[40,4,3]` / `[15,0,0]` / `[12,2,1]`），断言：画出的行数不超过总数、账本末行与「人物关系」标题间距 ≥26、关系段与「已见结局」间距 ≥26、右栏内容不出框（`bottom <= LEDGER_RECT.size.y - 4`）。
  - 第 6 节还有一条**截断标记回归**：`cut = right_column(40,4,3)`、`full = right_column(10,4,3)`，断 `cut.truncated and not full.truncated`，且 `cut.ledger_bottom > full.ledger_bottom`（"……共 N 条"那行必须真的被算进高度）。
  - 复杂度：中等（120 秒看门狗）。
- **状态与副作用**：
  - **不写 `user://`**（两个 persist 关闭，但注意这里**没有**关 `tutorial.persist`）。
  - **无 PNG**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `OVERLAY-CLEAN: checks=N failures=M`。
  - 退出前 `game.ui.dialogue_layer.cancel()` → `game.queue_free()` → `await process_frame` → `await create_timer(0.4).timeout`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites overlay` → `_initialize` → `run` → `open_and_close_map` / `check_actions_visible` / `press_button` / `has_button` / `button_texts` / `all_buttons` / `panel_visible` / `save_snapshot` / `canvas_rect` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/main.gd`（`show_map` / `close_map` / `show_ending` / `show_achievements` / `chronicle_failed` / `restart_chapter` / `begin_chapter`）、`scripts/ui/chapter_map.gd`（`right_column` / `LEDGER_RECT`）、`scripts/ui/game_ui.gd`、`scripts/ui/achievement_page.gd`。截图产物 `docs/ending-chapter-map-v0.4.1.png` / `docs/ending-returned-v0.4.1.png`（由 `tests/v041_shots.gd` 产出）。套件 `overlay`。

---

### 14. `tests/pacing.gd` — 14 个函数

章节节奏检查（v0.4.1）：**数据侧的可复算设计目标** + **运行侧的"守卫生效 / 章节不卡住"回归**。

背景（用户反馈）："剧情关卡对局时间太短，像为了推进剧情而草草战斗"。查因发现两个独立问题：
- **A**：`StageDirector.chronicle_tick` 在守卫生成后的**下一帧**就 `finish_mission()`，守卫只闪一下就被换幕清掉——剧情章节从来没打过收尾战。
- **B**：威胁预算用 `director.index`（长夜纪事恒为 0），后期章节的同时在场敌人上限与第一章相同。

数据侧的秒数是**预测**：公式与阈值在 `data/pacing.json`，由 `tools/pacing_report.py` 生成同口径文档。
未做真人试玩前，这些数字只能用于章节之间的**横向比较**。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("pacing")` → `call_deferred("run")`；挂 **300 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites pacing`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites pacing` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `pacing`（DEFAULT）。配套脚本 `tools/pacing_report.py`。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 120 处调用（含 21 章 × 6 幕的循环展开）。
- **执行原理 / 关键分支**：混合数据断言、纯函数断言、运行期状态断言。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `pacing`。

#### `func load_chapters() -> Array`
- **签名**：`func load_chapters() -> Array`
- **功能与适用状态**：**数据工具函数**。读三条路线的章节 JSON，合并成 21 章数组。
- **调用方 / 触发入口**：被 `run()` 调用 2 次（第 1 节与第 6 节）。
- **执行原理 / 关键分支**：对 `["story_lan.json", "story_yin.json", "story_suo.json"]` 逐个 `JSON.parse_string`，把每章 append 进结果；**最后调 `apply_levels(result)`**。
  - **为什么必须合并后再断言**（源码注释）：v0.6.0 的关卡个性（逐幕地图主题 / 落焰 / 祭坛）来自 `data/levels.json`，由 `StoryGraph` 在装配时合并。数据侧检查必须先合并再断言，否则检查的是一份**已经不参与装配的**原文——**那种断言比没有断言更危险**。
  - 复杂度 O(章数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → `load_chapters()` → `apply_levels(result)`。
- **相关测试 / 调试办法**：数据文件 `res://data/story_lan.json` / `story_yin.json` / `story_suo.json` / `levels.json`。套件 `pacing`。

#### `func apply_levels(chapters: Array) -> void`
- **签名**：`func apply_levels(chapters: Array) -> void`（源码里参数名是 `chapters`；注释称"与 `StoryGraph._merge_level` 同口径的最小合并"）
- **功能与适用状态**：**数据合并工具函数**。把 `data/levels.json` 的逐幕 `map` / `hazard` 与章级 `altar` 覆盖进章节数组，**原地修改**。
- **调用方 / 触发入口**：只被 `load_chapters()` 调用一次。
- **执行原理 / 关键分支**：读 `levels.json`，非 Dictionary 就 `return`；取 `levels[chapter.id]`，为空则 `continue`；对每一幕 `i`：`i < maps.size()` 且非空 → `acts[i]["map"] = maps[i]`（`hazard` 同理）；`objective` 没有 `altar` 而 `level` 有 → 复制过去。复杂度 O(21 × 6)。
- **状态与副作用**：**原地修改入参数组**（因此 `load_chapters()` 每次返回的都是新解析的对象，不存在跨调用污染）。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → `load_chapters()` → `apply_levels(chapters)`。
- **相关测试 / 调试办法**：对应 `scripts/systems/story_graph.gd::_merge_level`。套件 `pacing`。

#### `func dps() -> float`
- **签名**：`func dps() -> float`
- **功能与适用状态**：**公式工具函数**。玩家每秒理论伤害，用 `pacing.json` 的 `model` 参数算。
- **调用方 / 触发入口**：被 `duel_seconds()` 与 `warden_seconds()` 调用。
- **执行原理 / 关键分支**：`float(pacing.model.player_damage) / float(pacing.model.player_interval)`。**没有防除零**（`player_interval` 由数据保证 > 0）。复杂度 O(1)。
- **状态与副作用**：纯函数（读全局 `pacing` 字典）。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → `act_seconds(act, chapter)` → `duel_seconds(merged)` → `dps()`。
- **相关测试 / 调试办法**：与 `tools/pacing_report.py` 同一套公式；`tests/ttk.gd::dps` 是另一处口径（从 `game.player` 实读）。套件 `pacing`。

#### `func merged_act(act: Dictionary, chapter: Dictionary) -> Dictionary`
- **签名**：`func merged_act(act: Dictionary, chapter: Dictionary) -> Dictionary`
- **功能与适用状态**：**数据工具函数**。幕没有声明 `bell` / `target` / `warden` / `scale` 时回落到章级声明——决斗幕与收尾幕用的是同一套对象。
- **调用方 / 触发入口**：只被 `act_seconds()` 调用。
- **执行原理 / 关键分支**：`result := act.duplicate()`（**不修改入参**）；对四个键：`result` 没有且 `objective` 有 → 复制。复杂度 O(1)。
- **状态与副作用**：纯函数（返回新字典）。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → `act_seconds` → `merged_act`。
- **相关测试 / 调试办法**：套件 `pacing`。

#### `func duel_seconds(act: Dictionary) -> float`
- **签名**：`func duel_seconds(act: Dictionary) -> float`
- **功能与适用状态**：**公式工具函数**。决斗幕的预测秒数 = 誓言钟节奏下限 + 目标血量 / DPS。
- **调用方 / 触发入口**：只被 `act_seconds()` 在 `kind == "duel"` 时调用。
- **执行原理 / 关键分支**：
  - `bell` 为空 → 返回 `0.0`。
  - `floor_seconds = bell.first + bell.interval × (oaths - 1) + bell.windup × oaths`（默认 `first=4.0` / `interval=9.0` / `windup=2.4` / `oaths=3`）。
  - `hp = enemies[target.kind].hp × act.scale × target.hp_scale × pacing.model.elite_hp_multiplier`（默认 `kind = "brute"`、`hp = 100.0`）。
  - 返回 `floor_seconds + hp / dps()`。
  - 复杂度 O(1)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → `act_seconds(act, chapter)` → `duel_seconds(merged)` → `dps()`。
- **相关测试 / 调试办法**：与 `tools/pacing_report.py` 同一套公式。套件 `pacing`。

#### `func warden_seconds(act: Dictionary) -> float`
- **签名**：`func warden_seconds(act: Dictionary) -> float`
- **功能与适用状态**：**公式工具函数**。收尾幕守卫的预测秒数 = `hp / dps`。
- **调用方 / 触发入口**：被 `act_seconds()` 调用（对所有 `kind`）。
- **执行原理 / 关键分支**：`kind = act.warden_kind`；`in ["none", ""]` → 返回 `0.0`；否则 `enemies[kind].hp × act.scale × act.warden_hp / dps()`（默认 `hp = 100.0`）。复杂度 O(1)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → `act_seconds` → `warden_seconds`。
- **相关测试 / 调试办法**：套件 `pacing`。

#### `func act_seconds(act: Dictionary, chapter: Dictionary) -> float`
- **签名**：`func act_seconds(act: Dictionary, chapter: Dictionary) -> float`
- **功能与适用状态**：**公式工具函数**。与 `tools/pacing_report.py` 同一套公式：单幕的预测秒数。
- **调用方 / 触发入口**：被 `run()` 第 1 节对每章每一幕调用（21 章 × ≥6 幕）。
- **执行原理 / 关键分支**：
  - `merged := merged_act(act, chapter)`；`kind == "duel"` → 返回 `duel_seconds(merged)`。
  - 否则 `kills × model.kill_seconds` 与幕 `duration` 取合适的那个：`purge` → 用击杀数算出的值；`defend` → 用 `duration`；`_` → 取两者最大值。
  - 最后加 `warden_seconds(merged)`。
  - 复杂度 O(1)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → 逐幕 `act_seconds(act, chapter)`。
- **相关测试 / 调试办法**：`run()` 第 1 节断言"中间幕（除最后一幕）预测秒数落在 `[targets.act_min_seconds, targets.act_max_seconds]`"。套件 `pacing`。

#### `func story_seconds(chapter: Dictionary) -> float`
- **签名**：`func story_seconds(chapter: Dictionary) -> float`
- **功能与适用状态**：**公式工具函数**。过场秒数：**直接数字符**，不依赖游戏实例（第 1 节在创建场景之前就跑）。
- **调用方 / 触发入口**：被 `run()` 第 1 节对每章调用一次。
- **执行原理 / 关键分支**：对 `["lines", "outcome_lines"]` 与 `variants[].lines_add` 三处，累加 `str(line.text).length()`；返回 `总字数 / model.reading_chars_per_second`。复杂度 O(行数)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → `story_seconds(chapter)`。
- **相关测试 / 调试办法**：套件 `pacing`。

#### `func has_field_mechanic(objective: Dictionary, chapter: Dictionary) -> bool`
- **签名**：`func has_field_mechanic(objective: Dictionary, chapter: Dictionary) -> bool`
- **功能与适用状态**：**谓词工具函数**。场地互动：灯链 / 誓言钟 / 地图主题 / 章节落焰，至少要有一样，否则这一章只有"站着打"。
- **调用方 / 触发入口**：在 `tests/pacing.gd` 内**无调用方**（定义后未被使用）。
- **执行原理 / 关键分支**：四条短路判断：`lamps` 非空 → `true`；有 `bell` → `true`；`map not in ["", "plain"]` → `true`；`hazard`（幕级，回落章级）`not in ["", "none"]` → `true`；否则 `false`。复杂度 O(1)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：无（未被调用）。
- **相关测试 / 调试办法**：如需清理可直接删除；删除前用 `rg -n "has_field_mechanic" tests/ tools/` 确认无其它引用。套件 `pacing`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。6 个小节：① 数据侧：幕结构与时长目标；② 路线合计与战斗占比；③ 运行侧：守卫语义（收尾战必须真的发生）；④ 运行侧：幕推进与后期压力；⑤ 运行侧：整章跑完不卡住（机器人下限跑测）；⑥ 21 章都能起来（章节装配）。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 第 1–2 节**在创建场景之前**就跑：`pacing = JSON.parse_string(...)`、`enemies = JSON.parse_string(...)`、`chapters = load_chapters()`。
  - 第 2 节断路线总时长 ≥7 × `chapter_min_seconds`、战斗占比落在 `ratio_target.combat_share_min/max` 之间。
  - 第 3 节起实例化主场景；用 `game.start_run("normal", FIXED_SEED)`（**种子走参数**，理由见 BAL-016）。
  - 第 3 节的核心回归：`check(game.state == "playing", "守卫出现当帧章节没有结算（旧版这里会立刻 finish_mission）")`，以及"守卫存活期间连续 tick 30 次也不会结算"。
  - 第 5 节是**机器人下限跑测**：`limit = 260.0` 秒、步长 `1/60`、上限 40000 次循环。注释明确："单章 30 分钟不可能在测试里全跑完，所以这里只跑第一幕：验证的是『这一幕能在有限时间内被真实推进到 `act_clear`』，而不是『整章跑通』"。`saw_warden` 用于排除"守卫根本没出现"的假通过。
  - 第 6 节逐章 `begin_chapter` + `fast_forward`，断言每章能进 `playing`、敌人池非空、`cap <= 64`、地图主题与**运行时真正生效的幕数据**一致（不是章节 JSON 里那份原文——后者已经不是装配来源了）。
  - 复杂度：高（300 秒看门狗）。
- **状态与副作用**：
  - **不写 `user://`**（`archive` / `achievements` persist 关闭）。**无 PNG**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `PACING-CLEAN: checks=N failures=M`。
  - 退出前 `game.ui.dialogue_layer.cancel()` → `queue_free()` → `await process_frame` → `await create_timer(0.4).timeout`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites pacing` → `_initialize` → `run` → `load_chapters` / `apply_levels` / `act_seconds` / `merged_act` / `duel_seconds` / `warden_seconds` / `dps` / `story_seconds` / `bot_target` / `fast_forward` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/stage_director.gd`（`chronicle_tick` / `has_warden` / `warden_requested` / `phase` / `act_count` / `act_index` / `act_text` / `current` / `current_act` / `is_chronicle` / `threat_budget` 相关）、`scripts/systems/spawn_director.gd`（`threat_budget`）、`scripts/main.gd`（`map_theme` / `choose_rest` / `on_enemy_died` / `duel_target` / `oath_bell` / `beacon` / `lamp_chain` / `begin_chapter`）、`res://data/pacing.json`、`res://data/enemies.json`、`res://data/levels.json`。配套脚本 `tools/pacing_report.py`。套件 `pacing`。

#### `func bot_target()`
- **签名**：`func bot_target()`（源码未声明返回类型与参数）
- **功能与适用状态**：**机器人策略函数**。守卫在场时**优先打守卫**（真人也会这么做），否则打最近的敌人。
- **调用方 / 触发入口**：被 `run()` 第 5 节跑测循环每步调用一次。
- **执行原理 / 关键分支**：`is_instance_valid(game.warden) and not game.warden.dead` → 返回守卫；否则线性扫敌人取最近的未死亡者。复杂度 O(敌人数)。
  - 注释明确：**这不是在模拟玩家水平**，只是为了让章节跑到"守卫倒下"这个终点。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites pacing` → `run()` 第 5 节 → `bot_target()` → `game.aim_override = target.position`。
- **相关测试 / 调试办法**：对比 `tests/difficulty.gd::bot_target`（无守卫优先级）。套件 `pacing`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。跳过章节卡与对话，直达战斗（与玩家按 Esc 跳过是同一路径）。
- **调用方 / 触发入口**：`run()` 内调用 5 次（第 3 节 2 次、第 4 节 2 次、第 5 节 1 次、第 6 节 21 次）。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites pacing` → `run` → `begin_chapter(id)` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `pacing`。

---

### 15. `tests/perf_probe.gd` — 6 个函数

性能探针（§59）。**必须用真实渲染器跑**——`--headless` 的 dummy 驱动下绘制调用、图元数与显存全是 0，量不到任何东西。

量的东西：帧间隔（自己用 `Time.get_ticks_usec()` 量）→ p50 / p95 / max，并断言「逐帧之和 ≈ 循环墙钟」；
`RENDER_TOTAL_DRAW_CALLS_IN_FRAME` / `..._PRIMITIVES_...` → 绘制开销；
`RENDER_TEXTURE_MEM_USED` / `RENDER_VIDEO_MEM_USED` → 显存；`OBJECT_COUNT` / `MEMORY_STATIC` → 对象数与常驻内存。

**A/B 对照**：同一负载下开 / 关受光层，差值即这一层的成本。**不估、不猜——直接量。**

**明确的局限（源码要求不得省略）**：单机计时、**不是受控基准**；只测一个负载场景（终章炼狱 + 满员 + 满特效）；
GPU 侧的片元成本只通过绘制调用 / 图元数间接反映，没有 GPU timer。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("perf_probe")` → `call_deferred("run")`；挂 **900 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites perf_probe`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。**本套件在 `RENDER_SUITES` 里**，所以 `run_suite()` **不加** `--headless`。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites perf_probe` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `perf_probe`（RENDER）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。**本套件的断言不是"性能很好"，而是"量到的数自洽、且没有异常"**。
- **调用方 / 触发入口**：被 `run()` 调用 4 次。
- **执行原理 / 关键分支**：失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites perf_probe` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `perf_probe`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。开场序列一次推到底。
- **调用方 / 触发入口**：被 `run()` 调用 1 次。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites perf_probe` → `run` → `begin_chapter("lan_6_heart")` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `perf_probe`。

#### `func apply_load() -> Dictionary`
- **签名**：`func apply_load() -> Dictionary`
- **功能与适用状态**：**负载施加函数**。把负载拉满：敌人打到硬上限，特效环拉满（受光层的闪光数 = 环数）。
- **调用方 / 触发入口**：被 `run()` 调用 1 次（首次），并按 `ROUNDS × 2` 次在 A/B 循环里重新拉满（**上一轮跑完敌人会死掉一部分**）。
- **执行原理 / 关键分支**：`for i in range(ENEMY_LOAD = 80)`：位置用确定性算式 `Vector2(120 + (i * 137) % 1000, 180 + (i * 91) % 500)`，`spawn_enemy("crawler", ...)` 非空则 `spawned += 1`；再 `for i in range(RING_LOAD = 32)`：`game.effects.ring(Vector2(200 + i * 28, 400), 90.0, Color("ffcf86"))`。返回 `{spawned, enemies, rings}`。复杂度 O(80 + 32)。
- **状态与副作用**：生成敌人与特效，影响后续帧时间。无写盘。
- **调用例子或最短调用链**：`… --suites perf_probe` → `run` → `apply_load()`。
- **相关测试 / 调试办法**：`ENEMY_LOAD = 80` 高于硬上限 64（注释："多试几次以确认确实打满"）。套件 `perf_probe`。

#### `func measure(label: String) -> Dictionary`
- **签名**：`func measure(label: String) -> Dictionary`（协程）
- **功能与适用状态**：**测量核心**。跑 `FRAMES = 180` 帧并采样，返回各项统计，并打印一行 `PERF-JSON:`。
- **调用方 / 触发入口**：被 `run()` 的 A/B 循环调用 `ROUNDS × 2 = 10` 次。
- **执行原理 / 关键分支**：
  - **关掉 vsync 与帧率上限**（`DisplayServer.window_set_vsync_mode(VSYNC_DISABLED)`、`Engine.max_fps = 0`），否则帧被节流，量到的是节流值而不是真实成本。
  - 先空转 `WARMUP = 30` 帧（着色器编译、资源首次上传都在这几帧里）。
  - 每帧记 `Time.get_ticks_usec()` 差分；排序后取 `frame_p50_ms`（`size/2`）、`frame_p95_ms`（`int(size*0.95)`）、`frame_max_ms`。
  - **自洽性**：`self_consistent = absf(sum_ms - loop_wall_ms) <= maxf(5.0, loop_wall_ms * 0.05)`。
    - **为什么不用 `Performance.TIME_PROCESS`**（源码长注释）：第一版就是那么写的，结果 `p50 == p95 == max`（180 个样本全同值），而且报出 `physics p50 = 609 ms`——**整个套件只跑了 3.1 秒**，180 帧若真是 609ms/帧需要 219 秒。**工具自己的墙钟就否证了它自己的读数。** Godot 的这几个 monitor 不是逐帧刷新（`TIME_FPS` 一类是每秒更新）。
  - 另采 `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` / `RENDER_TOTAL_PRIMITIVES_IN_FRAME` / `RENDER_TOTAL_OBJECTS_IN_FRAME` / `RENDER_TEXTURE_MEM_USED` / `RENDER_VIDEO_MEM_USED` / `OBJECT_COUNT` / `MEMORY_STATIC`（后三类**不是逐帧刷新**，只当快照看）。
  - 复杂度 O(30 + 180 帧)。
- **状态与副作用**：改变 vsync / `max_fps` 设置；打印 `PERF-JSON: {…}` 到 stdout。
- **调用例子或最短调用链**：`… --suites perf_probe` → `run` → `measure("round1_on")`。
- **相关测试 / 调试办法**：被测量源码 `scripts/systems/ground_light.gd`、`scripts/systems/effects.gd`。套件 `perf_probe`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。单场景 A/B 交替对照：终章 `lan_6_heart` + 炼狱 `nightmare`，`ROUNDS = 5` 轮，每轮开 / 关受光层各测一次。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `start_run(DIFFICULTY, 20261006)` + `begin_chapter(CHAPTER)` + `fast_forward()`；`player.invulnerable = 99999.0`。
  - **A/B 交替**（不是先跑完 A 再跑完 B）：`for round_index in range(ROUNDS): for arm in [true, false]:`——每轮 `clear_combat_enemies()` → `apply_load()` → `game.ground_light.visible = arm` → `await measure(...)`。
    - **为什么交替**（注释）：**单次对照分不清"真成本"与"运行间漂移"**——第一版 n=1，结果 p50 说没成本（-0.07ms）而 p95 说 +4.5ms，无法判定。而"先跑完 A 再跑完 B"会把系统负载随时间的变化全部算进两组之差里。
  - 取中位数后打印两行 `PERF-DELTA:`（帧 p50 / p95）。
  - **噪声底**：`noise_ms = max(两臂各自跨轮次的极差)`；`delta = med_on_p50 - med_off_p50`；若 `|delta| < noise_ms` 就打印"**低于噪声底，本方法量不出这层的成本**"，否则"高于噪声底，可判"。注释明确："这时**必须说『量不出来』，而不是挑一个符号来报**"。
  - `PERF-VERDICT:` 行对比 p95 与 60fps 预算 16.67ms；注释强调"**不判定『达标』**——单机计时、非受控基准——只标记是否越过一帧预算，越过就必须解释"。
  - 断言 3 条：`consistent`（每轮逐帧之和与墙钟一致）、`texture_mem_mb > 0`（纹理显存被测到——§59 此前只有估算值）、`on 的 draw_calls > off 的 draw_calls`（受光层确实增加了绘制调用）。
  - 复杂度：**最高**（900 秒看门狗；10 次 × 210 帧）。
- **状态与副作用**：
  - **不写 `user://`**（三个 persist 关闭）。**不回写 PNG**——虽然在 `RENDER_SUITES` 里，但它不产生 PNG，所以 `run_suite()` 的回写循环空转。
  - 输出：`PERF-JSON:` / `PERF-NOTE:` / `PERF-DELTA:` / `PERF-NOISE:` / `PERF-VERDICT:` 行。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `PERF-PROBE-CLEAN: checks=N failures=M`。
  - 退出前 `game.queue_free()` → `await process_frame` → `await create_timer(0.2).timeout`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites perf_probe` → `_initialize` → `run` → `apply_load` / `measure` / `fast_forward` / `check`。
- **相关测试 / 调试办法**：被测量源码 `scripts/systems/ground_light.gd`（§59 / C12 的地面受光层，每个光池约 384×384 的 alpha 混合，每帧运行）、`scripts/systems/effects.gd`（`rings`）。套件 `perf_probe`。

---

### 16. `tests/quit_smoke.gd` — 2 个函数

优雅退出检查。全仓库**最短**的套件（20 行）。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("quit_smoke")` → `call_deferred("run")`。无看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites quit_smoke`。
- **执行原理 / 关键分支**：沙盒判定。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites quit_smoke` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `quit_smoke`（DEFAULT，列表末位）。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程（本文件即全部）**。验证：优雅退出、连续关闭幂等、音频已停止。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 实例化主场景 → `await process_frame` → `game.request_quit()` **两次**（注释："连续关闭只执行一次"）。
  - `await create_timer(0.1).timeout`。
  - 断言：`game.state == "quitting"` 且 `game.audio == null`。
  - **注意**：本文件**没有 `check()` 函数**（是全仓库唯一没有的），失败路径是手写的 `if … : push_error("退出状态/音频清理失败"); quit(1); return`。
  - **没有 `quit(0)`**：成功路径只 `print("PASS: graceful exit; double close is idempotent; audio stopped")` 然后靠 `request_quit()` 自己走到退出（退出码由 `request_quit()` 的实现决定）。
  - 复杂度 O(0.1 秒)。
- **状态与副作用**：
  - **不写 `user://`**（未显式关 persist，但流程里不触发写档）。**无 PNG**。
  - 失败：`push_error` + `quit(1)`。
  - **无 `XXX-CLEAN` 标记行**；`run_suite()` 靠 `PASS: (.+)` 正则取 `pass_line`，本套件的 PASS 行能被正确捕获。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites quit_smoke` → `_initialize` → `run` → `game.request_quit()` ×2。
- **相关测试 / 调试办法**：被测试源码 `scripts/main.gd` 的 `request_quit()` / `state` / `audio`（对应"停音频 → 0.3 秒 → quit"的退出清理约定）。套件 `quit_smoke`。

---

### 17. `tests/repro.gd` — 7 个函数

v0.4.1 复现脚本：把"对话层旁白 / 说话人与正文、进度、跳过控件重叠"这一用户反馈
在**真实 SceneTree + 真实渲染**里跑出来，并输出每个控件的全局矩形，供人工与自动断言对照。

**这是诊断套件（`DIAGNOSTIC_SUITES`）**：它只做"观察与记录"，**不做修复断言**——
先证明问题存在，修复后再用 `tests/dialogue_ui.gd` 断言。

用法（源码注释给出）：`python3 tools/test_isolated.py --suites repro --keep`。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("repro")` → `call_deferred("run")`。无看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites repro`。
- **执行原理 / 关键分支**：沙盒判定。**本套件在 `RENDER_SUITES`**，所以不加 `--headless`。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites repro --keep` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `repro`（RENDER + DIAGNOSTIC）。

#### `func snapshot(name: String) -> void`
- **签名**：`func snapshot(name: String) -> void`（协程）
- **功能与适用状态**：**截图工具函数**。与其它套件不同，它接的是**文件名**（不是完整路径），拼到文件成员 `out_dir := "res://docs/"` 上。
- **调用方 / 触发入口**：被 `run()` 调用 6 次。
- **执行原理 / 关键分支**：`ui.refresh` → `view.queue_redraw` → 等两帧 → 等 `frame_post_draw` → `save_png(out_dir + name)` → 打印 `[repro] 截图 <path>`。复杂度 O(1)。
- **状态与副作用**：生成 PNG 到 `res://docs/repro-*.png`（沙盒内）。因为 `repro` 在 `RENDER_SUITES` 里，`run_suite()` 会按 mtime 差分把它们**回写仓库**（源码注释却说"这个脚本是诊断用的，不是交付物"）。
- **调用例子或最短调用链**：`… --suites repro` → `run` → `snapshot("repro-narration-campaign.png")`。
- **相关测试 / 调试办法**：产物 6 张：`repro-narration-campaign.png` / `repro-mixed-long.png` / `repro-speaker-unknown.png` / `repro-long-text.png` / `repro-narrow-1152x720.png` / `repro-narrow-1024x640.png`。套件 `repro`。

#### `func canvas_rect(control: Control) -> Rect2`
- **签名**：`func canvas_rect(control: Control) -> Rect2`
- **功能与适用状态**：**几何工具函数**。沿父链累加 `position`。
- **调用方 / 触发入口**：只被 `dump()` 调用。
- **执行原理 / 关键分支**：同 `tests/dialogue_ui.gd::canvas_rect`。注释强调：不用 `get_global_rect()`——容器在隐藏状态下不排序子节点，返回的是未布局的最小尺寸，会让"看起来没重叠"变成假结论。复杂度 O(父链长度)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites repro` → `run` → `dump(...)` → `canvas_rect(layer.panel)`。
- **相关测试 / 调试办法**：套件 `repro`。

#### `func dump(label: String) -> void`
- **签名**：`func dump(label: String) -> void`
- **功能与适用状态**：**诊断输出函数**。打印对话层关键控件的矩形；重叠判定用**面积交集**，避免"看着像"。
- **调用方 / 触发入口**：被 `run()` 调用 8 次（旧三幕开场、旁白 + 角色混排、8 个说话人循环、极端长文本、2 种窄画布）。
- **执行原理 / 关键分支**：
  - 收集 `panel` / `portrait` / `title` / `speaker` / `body` / `progress` / `hint` / `skip`（`skip` 为 valid 才收）。
  - 打印一行摘要：说话人、是否旁白、立绘回退类型、正文字数、是否溢出、逻辑分辨率。
  - 逐控件打印 `pos / size / end`。
  - 两两算 `intersection`，`> 0.5 × > 0.5` 即打印 `!! 重叠 …`。
  - **排除 `panel`**：它是容器，必然"包含"所有子控件，不属于重叠缺陷。
  - 另打印纵向 / 横向越界（`!! … 越界`）。
  - **不做断言**——全部走 `print`。
  - 复杂度 O(控件数²)。
- **状态与副作用**：只 `print`，无副作用。
- **调用例子或最短调用链**：`… --suites repro` → `run` → `dump("极端长文本")`。
- **相关测试 / 调试办法**：诊断套件不产 PASS 行，`run_suite()` 只检查 `exit == 0 and script_errors == 0 and errors == 0`（"记录完成"）。套件 `repro`。

#### `func set_canvas(width: int, height: int) -> void`
- **签名**：`func set_canvas(width: int, height: int) -> void`（协程）
- **功能与适用状态**：**环境工具函数**。改逻辑分辨率与窗口尺寸，等**两帧**（比 `dialogue_ui` 的三帧少一帧）。
- **调用方 / 触发入口**：被 `run()` 调用 3 次（起手 1280×800、1152×720、1024×640，末尾恢复到 1280×800）。
- **执行原理 / 关键分支**：`root.content_scale_size = Vector2i(w, h)` + `DisplayServer.window_set_size(Vector2i(w, h))` + `await process_frame` ×2。复杂度 O(1)。
- **状态与副作用**：改变全局窗口尺寸。
- **调用例子或最短调用链**：`… --suites repro` → `run` → `set_canvas(1024, 640)`。
- **相关测试 / 调试办法**：套件 `repro`。

#### `func play_lines(title: String, lines: Array) -> void`
- **签名**：`func play_lines(title: String, lines: Array) -> void`（协程）
- **功能与适用状态**：**场景工具函数**。播放一组对话并**把打字机推到底**。
- **调用方 / 触发入口**：被 `run()` 调用 6 次 + 8 个说话人循环里的 8 次。
- **执行原理 / 关键分支**：`game.state = "story"`；`panel.hide()`；`layer.play(...)`；循环 4 次：`not layer.playing or layer.shown >= layer.full_text.length()` 就 `break`，否则 `layer.advance()`；`await create_timer(0.35).timeout`。
  - **为什么必须推到底**：测量必须在"整段文字都已显示"这个最坏情况下做，否则短帧里的空白会被误判成"没有溢出"。
  - 注释警告：**不能无脑连按 `advance`**——多按一次就会翻到下一行、最后直接把整段结束掉。
  - `state` 保持 `story`，`_physics_process` 不会跑 `simulate`。
  - 复杂度 O(4)。
- **状态与副作用**：改 `game.state` 与对话层状态。
- **调用例子或最短调用链**：`… --suites repro` → `run` → `play_lines("极端长文本", [{...}])` → `dump` / `snapshot`。
- **相关测试 / 调试办法**：对比 `tests/dialogue_ui.gd::play`（上限 64 次、支持 `to_last`、等 0.3 秒 + 两帧）。套件 `repro`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**诊断主流程**。5 个小节：① 旧三幕开场（三行全是旁白）；② 旁白与角色说话混排（长文本）；③ 全部说话人（有立绘的、有别名映射的、没有映射的、空名字）；④ 极端长文本；⑤ 较窄的逻辑分辨率。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `archive.persist = false`；`mark_briefings_seen()`；`achievements.persist = false`；`await set_canvas(1280, 800)`。
  - 第 3 节遍历 `["岚", "守夜人岚", "砚", "朔", "弥", "织灯人弥", "城门守骸", ""]` 8 个说话人各拍一次。
  - 第 4 节的"极端长文本"是 9 段 × 40 字（与 `tests/dialogue_ui.gd` 用 24 段不同——后者是 v0.5 抬高阅读区之后才加量的）。
  - **无任何 `check()` 调用**：全靠 `print`。
  - 复杂度：低（6 张截图）。
- **状态与副作用**：
  - **不写 `user://`**。**生成 6 张 PNG**（见 `snapshot`）。
  - 退出：无条件 `quit(0)`，末尾打印 `[repro] 完成：以上为复现记录，不代表修复结论`；退出前只 `game.queue_free()` + `await process_frame`（**没有 `audio.shutdown()`，也没有 `dialogue_layer.cancel()`**——与其它套件不同）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites repro --keep` → `_initialize` → `run` → `set_canvas` / `play_lines` / `dump` / `snapshot`。
- **相关测试 / 调试办法**：被诊断源码 `scripts/ui/dialogue_layer.gd`、`scripts/ui/portrait.gd`。修复断言在 `tests/dialogue_ui.gd`。套件 `repro`。

---

### 18. `tests/repro_rest.gd` — 10 个函数

复现脚本：幕间休整面板"**选完之后不关闭**"——面板留在屏幕上，而 `state` 已经是 `playing`，
于是**面板看得见、点不动、数字键也没反应**（用户实机截图：第一章第 2/6 幕时界面卡死）。

**这是诊断套件（`DIAGNOSTIC_SUITES`）**：只做"观察与记录"，不做修复断言。
修复后的断言在 `tests/acts.gd` 的幕间休整小节（`advance_act_by_input` / `rest_panel_showing`）。

与前几个复现脚本一样，输入走**真实事件注入**（`Viewport.push_input`），而不是 `button.pressed.emit()`
——后者绕过了鼠标命中判定，**正是这条缺陷能从既有断言里漏过去的原因之一**。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("repro_rest")` → `call_deferred("run")`；挂 **180 秒**看门狗（本文件是诊断套件里**唯一有看门狗**的）。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites repro_rest`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。超时分支只 `print("FAIL: repro_rest 超时（脚本错误中断了 run()）")` + `quit(1)`（**没有 `push_error`**——与其它套件不同）。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites repro_rest` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `repro_rest`（RENDER + DIAGNOSTIC）。

#### `func report(tag: String) -> void`
- **签名**：`func report(tag: String) -> void`
- **功能与适用状态**：**诊断输出函数**。打印当前状态快照：`state` / `act` / `phase` / `playing`、休整面板的 `visible` / `in_tree` / 子按钮数 / 候选数 / 面板矩形、HUD 可见性、按钮首行文案列表。
- **调用方 / 触发入口**：被 `run()` 调用 5 次（第一幕达成后、点击第一个候选之后、再点「什么都不要」之后、0.5 秒之后）。
- **执行原理 / 关键分支**：全部 `print("[repro_rest] …")`；`buttons()` 的每个按钮取 `text.split("\n")[0]` 作为首行。**无断言**。复杂度 O(按钮数)。
- **状态与副作用**：只 `print`。
- **调用例子或最短调用链**：`… --suites repro_rest` → `run` → `force_meet_act()` → `report("第一幕达成后（应为 rest + 面板可见）")`。
- **相关测试 / 调试办法**：套件 `repro_rest`。

#### `func buttons() -> Array[Node]`
- **签名**：`func buttons() -> Array[Node]`
- **功能与适用状态**：**工具函数**。取 `game.ui.box` 下的直接子按钮。
- **调用方 / 触发入口**：被 `report()`、`count_buttons()` 与 `run()` 调用。
- **执行原理 / 关键分支**：`game.ui.box.get_children().filter(func(node): return node is Button)`。**不递归**。复杂度 O(子节点数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites repro_rest` → `run` → `buttons()[0]`。
- **相关测试 / 调试办法**：对比 `tests/acts.gd::rest_buttons`（手写循环而非 `filter`）。套件 `repro_rest`。

#### `func count_buttons() -> int`
- **签名**：`func count_buttons() -> int`
- **功能与适用状态**：**工具函数**。`buttons().size()`。
- **调用方 / 触发入口**：被 `report()` 调用 1 次、`run()` 调用 1 次。
- **执行原理 / 关键分支**：一行转发。复杂度 O(子节点数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites repro_rest` → `report("…")` → `count_buttons()`。
- **相关测试 / 调试办法**：套件 `repro_rest`。

#### `func click(control: Control) -> void`
- **签名**：`func click(control: Control) -> void`
- **功能与适用状态**：**工具函数**。真实鼠标点击：走 `Viewport` 的命中判定 → `Button` → `pressed` 信号 → 回调。
- **调用方 / 触发入口**：被 `run()` 调用 2 次（第一个候选、倒数第一个「什么都不要 · 直接继续」）。
- **执行原理 / 关键分支**：与 `tests/acts.gd::click` 逻辑相同，但**写成两个独立的 `InputEventMouseButton`**（`press` 与 `release`），而不是 `for pressed in [true, false]` 循环。两者等价。复杂度 O(1)。
- **状态与副作用**：可能触发按钮回调与点击音效。
- **调用例子或最短调用链**：`… --suites repro_rest` → `run` → `click(first)` → `report("点击第一个候选之后…")`。
- **相关测试 / 调试办法**：这条路径是缺陷**能否被复现**的关键——合成信号绕过命中判定，正是它能从既有断言里漏过去的原因之一。套件 `repro_rest`。

#### `func press_key(code: int) -> void`
- **签名**：`func press_key(code: int) -> void`
- **功能与适用状态**：**工具函数**。真实按键：走 `Window` → `Viewport` → `_unhandled_key_input`（`main.gd` 的数字键分支）。
- **调用方 / 触发入口**：被 `run()` 在"面板仍在"分支里调用 1 次（`press_key(KEY_2)`）。
- **执行原理 / 关键分支**：`InputEventKey` 同时填 `keycode` 与 `physical_keycode`，`root.push_input(event, true)`。逻辑同 `tests/acts.gd::press_key`。复杂度 O(1)。
- **状态与副作用**：可能改变 `game.state`。
- **调用例子或最短调用链**：`… --suites repro_rest` → `run` → 面板仍在 → `press_key(KEY_2)`。
- **相关测试 / 调试办法**：套件 `repro_rest`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。开场序列一次推到底。
- **调用方 / 触发入口**：被 `run()` 调用 2 次（`start_run` 之后、`begin_chapter("lan_1_gate")` 之后）。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites repro_rest` → `run` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `repro_rest`。

#### `func snapshot(name: String) -> void`
- **签名**：`func snapshot(name: String) -> void`（协程）
- **功能与适用状态**：**截图工具函数**。渲染预览：headless 的 dummy 渲染器不会发 `frame_post_draw`，因此**只在真实渲染时截图**。
- **调用方 / 触发入口**：被 `run()` 调用 3 次（`repro-rest-panel.png` / `repro-rest-after-choose.png`）。
- **执行原理 / 关键分支**：
  - **先判 `if DisplayServer.get_name() == "headless": return`**——这是本文件与其它截图函数的**唯一结构性差异**，它让本套件在 headless 下也能跑完（不会永久等待）。
  - 之后：`ui.refresh` → `view.queue_redraw` → 等两帧 → 等 `frame_post_draw` → `save_png("res://docs/" + name)` → 打印路径。
  - 注释明确："图片写到沙盒的 `res://docs/`，**不回写仓库**——这个脚本是诊断用的，不是交付物。"
  - 复杂度 O(1)。
- **状态与副作用**：真实渲染时生成 PNG 到 `res://docs/`。**但 `repro_rest` 在 `RENDER_SUITES` 里**，`run_suite()` 的 mtime 差分回写**仍会把它们倒回仓库**（源码注释与实际行为不一致，值得留意）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites repro_rest` → `run` → `snapshot("repro-rest-panel.png")`。
- **相关测试 / 调试办法**：套件 `repro_rest`。

#### `func force_meet_act() -> void`
- **签名**：`func force_meet_act() -> void`
- **功能与适用状态**：**工具函数**。把当前幕直接推到达成（与 `tests/acts.gd::force_meet_act` 同款，不改幕的其它状态）。
- **调用方 / 触发入口**：被 `run()` 调用 1 次（第 1 节）。
- **执行原理 / 关键分支**：写 `act_elapsed = 99999.0` / `kills = 999` / `spawn_timer = 99.0` → `chronicle_tick()`。复杂度 O(1)。
- **状态与副作用**：推进 `director.phase`，可能把 `game.state` 切成 `rest`。
- **调用例子或最短调用链**：`… --suites repro_rest` → `run` → `force_meet_act()` → `report("第一幕达成后（应为 rest + 面板可见）")`。
- **相关测试 / 调试办法**：套件 `repro_rest`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**诊断主流程**。4 步：① 第一幕达成 → 休整面板；② 用真实鼠标点击第一个候选；③ 面板还在吗？数字键还有反应吗？④ 让它真的跑一会儿（玩家在面板下面继续战斗 0.5 秒）。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `start_run("normal")` → `fast_forward()` → `begin_chapter("lan_1_gate")` → `fast_forward()`。
  - 第 2 步先确认"点得到"（面板在屏幕上、按钮也在屏幕上）；`buttons()` 为空则打印 `FAIL: 休整面板里没有按钮，无法复现点击路径` + `quit(1)` 并返回。
  - 第 3 步：若面板仍在（`stale`），按 `KEY_2` 并打印"候选已被清空"的判断；再点一次最后那个按钮。
  - 第 4 步：`game.director.spawn_timer = 0.1`，`await physics_frame` ×30。
  - 收尾打印**结论行**：`结论行：state=%s panel_in_tree=%s（若 state=playing 且 panel_in_tree=true 即复现）`。
  - **无任何断言 / `check()`**。
  - 复杂度：低。
- **状态与副作用**：
  - **不写 `user://`**（未显式关 persist，流程不触发写档）。真实渲染时生成 3 张 PNG。
  - 退出：无条件 `quit(0)`。退出前 `game.ui.dialogue_layer.cancel()` → `game.queue_free()` → `await process_frame` → `await create_timer(0.4).timeout`。
    - 注释说明原因：只 `quit` 会把字体等常驻资源留到退出时，报出 "resources still in use at exit" 的 ERROR 行，**而诊断套件按错误判定，会误判成失败**。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites repro_rest` → `_initialize` → `run` → `force_meet_act` / `report` / `click` / `press_key` / `buttons` / `count_buttons` / `snapshot` / `fast_forward`。
- **相关测试 / 调试办法**：被诊断源码 `scripts/ui/game_ui.gd`（休整面板）、`scripts/main.gd`（`choose_rest` / 数字键分支）。修复断言在 `tests/acts.gd` 的 `advance_act_by_input()` / `rest_panel_showing()`。套件 `repro_rest`。

### 19. `tests/runtime.gd` — 7 个函数

v0.3.1 运行期回归：在**真实 SceneTree、真实章节流程**下驱动 `main._physics_process`。

**背景（v0.3.0 漏测的真实报错）**：

```
SCRIPT ERROR: Invalid access to property or key 'animation' on a base object
of type 'Node2D (beacon.gd)' at _physics_process (res://scripts/main.gd:738)
```

冻结循环假定 `actors` 的每个子节点都是 `ActorBase`，而守灯灯芯 / 场地对象是普通 `Node2D`。
该错误会让 `_physics_process` **提前返回**：HUD、视野与重绘都不会刷新，且每帧刷屏。

本套件同时做两件事：① 断言每次冻结循环"完整执行"（用 `toast_timer` / 对话逐字进度这两个副作用作为**哨兵**）；
② 打印 `RUNTIME-CLEAN` 标记，供验收端扫描输出中零 `SCRIPT ERROR`、零 `ERROR`。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("runtime")` → `call_deferred("run")`；挂 **120 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites runtime`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。注释写明：**看门狗的存在是因为脚本错误会中断 `run()` 且不会抛异常**，没有它测试进程会一直挂住。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites runtime` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `runtime`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 25 处、`probe()` 3 处调用。
- **执行原理 / 关键分支**：含**真实引擎帧断言**（`await physics_frame`）。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites runtime` → `run` → `probe(...)` → `check`。
- **相关测试 / 调试办法**：套件 `runtime`。

#### `func clear_chapter_now() -> void`
- **签名**：`func clear_chapter_now() -> void`
- **功能与适用状态**：**流程推进工具函数**。逐幕推进（含休整、升级与守卫），直到章节真正结算。循环上限 32。
- **调用方 / 触发入口**：被 `run()` 第 1 节调用 1 次（守灯章节结算）。
- **执行原理 / 关键分支**：与 `tests/field.gd::clear_chapter_now` **逐字相同**（含主循环后的 6 次 `director.tick(0.01)` 收尾）。复杂度 O(32 × 6)。
- **状态与副作用**：大幅推进章节状态。
- **调用例子或最短调用链**：`… --suites runtime` → `run()` 第 1 节 → `clear_chapter_now()`。
- **相关测试 / 调试办法**：同构函数另见 `tests/field.gd` / `tests/story.gd`。套件 `runtime`。

#### `func probe(label: String, expected_state: String) -> void`
- **签名**：`func probe(label: String, expected_state: String) -> void`
- **功能与适用状态**：**哨兵函数（本套件的核心手法）**。冻结循环哨兵：`toast_tick` 位于 `ui.refresh()` 靠前位置，`_physics_process` 若中途报错就不会执行到这里。
- **调用方 / 触发入口**：被 `run()` 调用 9 次（守灯章节卡 / 剧情对话 / 暂停 / 升级面板 / 章节过场 / 失败面板 / 重燃章节卡 / 决斗章节暂停 / 同伴 + 灯芯 + 敌人 + 弹丸暂停 / 旧战役剧情 / 旧战役暂停）。
- **执行原理 / 关键分支**：
  - `probes += 1`；`game.ui.toast_timer = 2.0`；`game.ui.toast_panel.visible = false`；若对话层在播则 `shown = 0.0`。
  - 手工调 `game._physics_process(1.0 / 60.0)`。
  - 断言 ①：`game.ui.toast_timer < 2.0`（**冻结循环完整执行**——这条是核心哨兵，`v0.3.0` 的缺陷会让它失败）。
  - 断言 ②：`game.state == expected_state`。
  - 断言 ③（条件）：对话层在播时 `shown > 0.0`（逐字显示仍在推进）。
  - 复杂度 O(1)。
- **状态与副作用**：改 `toast_timer` / `toast_panel.visible` / 对话层 `shown`。无写盘。
- **调用例子或最短调用链**：`… --suites runtime` → `run()` 第 1 节 → `probe("守灯章节 · 章节卡", "story")`。
- **相关测试 / 调试办法**：`v0.3.1` 的对应强化版是 `tests/runtime_freeze.gd`（走真实 `await physics_frame`，不手工调 `_physics_process`）。套件 `runtime`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。6 个小节：① 守灯章节（灯芯是 `Node2D`，没有 `animation` 属性）；② 决斗章节；③ 同行者 + 灯芯 + 敌人 + 弹丸同时在场的暂停；④ 旧三幕不受影响；⑤ **真实引擎帧**：让 `SceneTree` 自己驱动 `_physics_process`；⑥ 清理：换幕 / 重开后不残留场地对象。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `set_physics_process(false)` + `await process_frame`；`archive` / `achievements` persist 关闭；`mark_briefings_seen()`。
  - 第 1 节还有一个**冻结接口的"效果"断言**：挂一个真实的 `AnimatedSprite2D` 到 `game.player.visual` 并赋给 `player.animation`，然后断言 `speed_scale == 0.0`（暂停时冻结）/ `== 1.0`（恢复后解冻）。**不能只断言不报错。**
  - 第 5 节是本套件区别于 `runtime_freeze` 的地方：`game.set_physics_process(true)` 后 `await physics_frame` ×30 / ×30 / ×60，让引擎真正驱动。
  - 复杂度：中等（120 秒看门狗）。
- **状态与副作用**：
  - **不写 `user://`**（两个 persist 关闭）。**无 PNG**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `RUNTIME-CLEAN: probes=P checks=N failures=M`。
  - 注释强调：「单靠 PASS 计数不足以证明没有脚本错误，验收命令必须同时检查日志文本。」
  - 退出前 `game.audio.shutdown()` + `queue_free()`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites runtime` → `_initialize` → `run` → `probe` / `clear_chapter_now` / `count_beacons` / `fast_forward` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/main.gd::_physics_process`（**第 738 行附近是事故点**）、`scripts/actors/actor_base.gd`、`scripts/systems/beacon.gd`、`scripts/ui/game_ui.gd`。套件 `runtime`。

#### `func count_beacons() -> int`
- **签名**：`func count_beacons() -> int`
- **功能与适用状态**：**工具函数**。`actors` 容器里的灯芯数量（场地对象清理检查）。
- **调用方 / 触发入口**：被 `run()` 第 2 节调用 1 次（`check(count_beacons() == 1, "换幕后场上只保留一盏灯芯（无残留）")`）。
- **执行原理 / 关键分支**：遍历 `game.actors.get_children()`，`child.get_script() == preload("res://scripts/systems/beacon.gd")` 计数。复杂度 O(子节点数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites runtime` → `run()` 第 2 节 → `count_beacons()`。
- **相关测试 / 调试办法**：套件 `runtime`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。跳过章节卡与对话，直达战斗 / 抉择状态。
- **调用方 / 触发入口**：`run()` 内调用约 10 次。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites runtime` → `run` → `begin_chapter(...)` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `runtime`。

---

### 20. `tests/runtime_freeze.gd` — 6 个函数

真实 SceneTree 回归测试（v0.3.0 hotfix）：`actors` 异构容器与非战斗冻结循环。

与 `tests/runtime.gd` 的**区别**：本套件**不手工调 `_physics_process`**，而是走真实的 `await physics_frame`，
让引擎自己驱动。原因写在注释里：「错误只在真实物理帧里出现，旧测试全部关掉了物理处理。」

覆盖：守灯章节卡、守灯剧情对话、暂停、升级、换章（结算 → 抉择 → 下一章）、死亡重开；
同时核对冻结语义（有动画者停帧、恢复模拟时还原、灯芯不 tick、模拟不推进）与**真实存档零写入**（用 md5 前后比对）。

**现行规则（AGENTS.md）**：遍历 `actors` 必须做类型判断、禁止属性探测；`ActorBase` 提供显式
`set_animation_frozen(frozen)` 冻结 / 还原接口。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("runtime_freeze")` → `call_deferred("run")`。无看门狗（但全程 `await physics_frame`，卡住会被 `test_isolated.py` 的 900 秒 timeout 收掉）。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites runtime_freeze`。
- **执行原理 / 关键分支**：沙盒判定。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites runtime_freeze` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `runtime_freeze`（DEFAULT）。`tools/build.py` 的说明里特别点名它「包含主线 hotfix 的 `tests/runtime_freeze.gd`」。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 45 处调用。
- **执行原理 / 关键分支**：以**真实引擎帧后**的状态为断言对象（`await frames(n)` 之后才 `check`）。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites runtime_freeze` → `run` → `frames(5)` → `check`。
- **相关测试 / 调试办法**：套件 `runtime_freeze`。

#### `func file_md5(path: String) -> String`
- **签名**：`func file_md5(path: String) -> String`
- **功能与适用状态**：**工具函数**。文件 md5，不存在则返回 `"<missing>"`。
- **调用方 / 触发入口**：被 `run()` 开头（对 `SAVE_FILES` 逐项存 `hashes_before`）与第 7 节（复查）调用，共 8 次。
- **执行原理 / 关键分支**：`FileAccess.get_file_as_string(path).md5_text()`。注释说明用的是"文件内容 md5"而非 `FileAccess.get_md5`（后者是本仓库的取舍：内容可读的同时算哈希）。
  - `SAVE_FILES = ["user://story.cfg", "user://achievements.cfg", "user://audio.cfg", "user://updates.cfg"]`。
  - 复杂度 O(文件大小)。
- **状态与副作用**：只读。**不写 `user://`**。
- **调用例子或最短调用链**：`… --suites runtime_freeze` → `run` → `file_md5("user://story.cfg")`。
- **相关测试 / 调试办法**：第 7 节断言 `check(dirty.is_empty(), "测试未写入真实存档：" + str(dirty))`。套件 `runtime_freeze`。

#### `func frames(count: int) -> void`
- **签名**：`func frames(count: int) -> void`（协程）
- **功能与适用状态**：**工具函数**。等 `count` 个**真实物理帧**。
- **调用方 / 触发入口**：被 `run()` 调用约 14 次（`frames(2)` ~ `frames(5)`）。
- **执行原理 / 关键分支**：`for i in range(count): await physics_frame`。复杂度 O(count)。
  - **这是本套件的核心手法**：修复前，守灯章节卡期间**每个物理帧一条 SCRIPT ERROR**（`beacon.gd` / `main.gd:738`）——只有让引擎真的跑帧才复现得到。
- **状态与副作用**：让引擎推进物理帧（会跑 `main._physics_process`）。
- **调用例子或最短调用链**：`… --suites runtime_freeze` → `run()` 第 1 节 → `await frames(5)`。
- **相关测试 / 调试办法**：套件 `runtime_freeze`。

#### `func to_playing() -> void`
- **签名**：`func to_playing() -> void`
- **功能与适用状态**：**工具函数**。走真实路径回到战斗：跳过章节卡 → 剧情里按"跳过 / 继续"（与玩家 Esc 同一条 `resume` 通道）。
- **调用方 / 触发入口**：被 `run()` 第 6 节调用 2 次。
- **执行原理 / 关键分支**：最多 4 轮：`state == "playing"` 即返回；否则 `skip_transition()` + `resume()`。复杂度 O(4)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites runtime_freeze` → `run()` 第 6 节 → `to_playing()`。
- **相关测试 / 调试办法**：套件 `runtime_freeze`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。7 个小节：① 守灯章节卡；② 剧情对话；③ 暂停；④ 升级；⑤ 换章；⑥ 死亡重开；⑦ 清理与存档核对。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - **先关持久化，再让任何流程运行**：`game.archive.persist = false` 在 `await process_frame` **之前**（注释："本测试只读真实档案，不写 `story.cfg` / `achievements.cfg`"）。
  - **探针手法**：给 `game.player.animation` 与某个敌人的 `animation` 挂真实的 `AnimatedSprite2D`（`SpriteFrames.new()` 空帧表），然后断言 `speed_scale` 在冻结态为 `0.0`、恢复后为 `1.0`。
    - 注释记录：当前源树没有 `assets/animations/*.tres`，正式包里部分角色会带动画；**两态都必须正确**。
    - **探针必须在 `start_run()` 之后挂**——`start_run()` 会重建玩家。
  - **敌人探针刻意加在灯芯之后**：修复前循环会在灯芯处中断，**灯芯之后的节点不会被冻结**——这条断言才抓得到。
  - 第 5 节用 `game.director.finish_mission()` 触发结算，断言"结算帧里旧灯芯仍在场（异构容器遍历）"。
  - 第 6 节断言"重燃复用章节任务缓存"（`chapter_missions.has(DEFEND_CHAPTER_LATE)`、`chapter_mission.kind == "defend"`）。
  - 第 7 节显式释放自建的探针（`probe.free()` / `enemy_probe.free()`），避免引擎在退出时报资源泄漏。
  - 复杂度：中等偏高（每节都有多组 `await physics_frame`）。
- **状态与副作用**：
  - **断言真实存档零写入**（md5 前后比对 4 个文件）。**无 PNG**。
  - 失败：`print("FAIL: runtime freeze checks=N failures=M")` + `quit(1)` + `return`（**不打印 PASS**）。
  - 成功：`print("PASS: N runtime-freeze checks; defend card, story, pause, upgrade, chapter change, death restart (real SceneTree frames)")`，然后调 `game.request_quit()`——**走游戏自己的退出清理**（停音频 → 0.3 秒 → `quit`），避免退出时残留音频资源被引擎计为泄漏。这是全仓库唯一以 `request_quit()` 收尾的套件。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites runtime_freeze` → `_initialize` → `run` → `file_md5` / `frames` / `to_playing` / `check` → `game.request_quit()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/main.gd::_physics_process`（**事故点 `main.gd:738`**）、`scripts/actors/actor_base.gd`（`set_animation_frozen`）、`scripts/systems/beacon.gd`、`scripts/systems/stage_director.gd`（`finish_mission`）、`scripts/main.gd`（`chapter_missions` / `chapter_mission` / `restart_chapter` / `begin_chapter`）。规则出处 `AGENTS.md`。套件 `runtime_freeze`。

---

### 21. `tests/sandbox_guard.gd` — 4 个函数

**沙盒判定规则自检（Test Safety / 隔离红线）**。它是 `DEFAULT_SUITES` 的**第一位**，被刻意安排在最前面跑。

**事故**：`tests/isolate_guard.gd` 曾有一条纯环境变量自证分支，`EMBERWATCH_TEST_SANDBOX` 非空即判定为沙盒。
于是 `EMBERWATCH_TEST_SANDBOX=1 godot --path <真实仓库> --script tests/smoke.gd` 可以**同时穿透**
本护栏与 `.claude/hooks/guard-isolation.py` 两道防线，把测试写进开发者真实 `user://`（AGENTS.md 红线，已真实发生过一次）。

本套件只做**纯断言**：不实例化主场景、不启动模拟、不碰任何 `user://` 路径。
因此即使判定逻辑将来再次写错，跑这个套件本身也不会污染真实存档——**这一点是有意的：验证安全机制的测试，不能自己成为风险。**

它同时含一条**静态守卫**：直接扫描 `isolate_guard.gd` 的源码，确认那条环境变量口子没有被重新加回来。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。此处的 `Isolate` 是**函数内局部变量**（`var Isolate = preload(...)`）。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites sandbox_guard`；**无参数运行 `test_isolated.py` 时它是第一个跑的套件**。
- **执行原理 / 关键分支**：`require_sandbox("sandbox_guard")` 不通过即返回；通过则 `call_deferred("run")`。无看门狗。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites sandbox_guard` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `sandbox_guard`（DEFAULT 首位）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 调用 15 次。
- **执行原理 / 关键分支**：全部为**纯布尔判定**（路径字符串 + 源码字符串）。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites sandbox_guard` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `sandbox_guard`。

#### `func _code_only(source: String) -> String`
- **签名**：`func _code_only(source: String) -> String`
- **功能与适用状态**：**工具函数**。逐行剔除**整行注释**后再返回，供静态守卫扫描。
- **调用方 / 触发入口**：被 `run()` 第 4 节调用 1 次（扫 `res://tests/isolate_guard.gd`）。
- **执行原理 / 关键分支**：跳过 `line.strip_edges().begins_with("#")` 的行，其余原样保留。
  - **为什么需要它**（源码长注释）：`isolate_guard.gd` 的文档注释里**必须写出那个被删除的标识符**，才能说清「为什么删掉它」。若把注释一并扫描，说明本身会被判成违规——于是作者只能删掉解释，**反而让下一个人不知道那条口子为什么不能加回来**。**守卫要管的是代码，不是文档。**
  - 复杂度 O(行数)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：`… --suites sandbox_guard` → `run()` 第 4 节 → `_code_only(source)`。
- **相关测试 / 调试办法**：同函数另见 `tests/art_ground.gd::_code_only`、`tests/state_vocab.gd::_code_only`。套件 `sandbox_guard`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。4 个小节：① 必须拒绝；② 必须放行；③ 本次运行本身；④ 静态守卫。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - **常量**：`SAMPLE_SANDBOX = "/Users/dev/Library/Application Support/EmberwatchSandbox-20260929-013519-39796"`（形态与 `build_sandbox()` 生成的 `f"EmberwatchSandbox-{stamp}-{os.getpid()}"` 一致）；`REAL_USER_DIR = "/Users/dev/Library/Application Support/Godot/app_userdata/余烬守夜人 · Emberwatch"`。
  - **第 1 节（必须拒绝，7 条）**：真实存档路径；`/Users/SandboxUser/...`（**用户名含 Sandbox 不得误判**）；目录名恰好是 `Sandbox` 但无前缀；`EmberwatchSandboxX-1-2`（**前缀相似但不是 `EmberwatchSandbox-`**）；只有前缀 `EmberwatchSandbox` 没有后续段；空串；`"////"`（只有分隔符）。
    - 旧实现用**整条路径的子串匹配**，只要用户名或上层目录含 `Sandbox` 就会误判为隔离环境——这些用例就是它的回归。
  - **第 2 节（必须放行，2 条）**：`SAMPLE_SANDBOX` 与 `SAMPLE_SANDBOX + "/"`（**带尾斜杠也要放行**）。
  - **第 3 节（本次运行本身，2 条）**：`_is_sandbox_path(OS.get_user_data_dir())` 与 `is_sandbox()` 都必须为真。
    - **关键性质**：判定只能依赖 `user://` 路径，不能依赖任何环境变量。本套件正跑在 `test_isolated.py` 建立的沙盒里，因此**仅凭路径就必须通过**——删掉环境变量分支之后这条断言仍然成立，正是它把口子钉死。
  - **第 4 节（静态守卫，4 条）**：`FileAccess.get_file_as_string("res://tests/isolate_guard.gd")` 非空；`_code_only(source)` 后**不含** `"EMBERWATCH_TEST_SANDBOX"`；**不含** `"OS.get_environment"`；原始 `source`（**含注释**）**含** `"SANDBOX_PREFIX"`。
    - 最后一条刻意扫**原文**而非 `code`——确认那个显式常量还在，不因删注释而消失。
  - 复杂度 O(1)。
- **状态与副作用**：
  - **不碰 `user://`**（这是本套件最重要的性质）。**无 PNG、无写盘**。
  - 退出：`quit(0 if failures == 0 else 1)`；打印两行：`("<PASS"|"FAIL") + ": N sandbox-guard checks"` 与 `SANDBOX-GUARD-CLEAN: checks=N failures=M`。
  - **不释放场景**（本来就没建）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites sandbox_guard` → `_initialize` → `run` → `_code_only` / `check`。
- **相关测试 / 调试办法**：被守卫源码 `tests/isolate_guard.gd`（`_is_sandbox_path` / `is_sandbox` / `require_sandbox` / `SANDBOX_PREFIX`）、沙盒建立处 `tools/test_isolated.py::build_sandbox`、另一道防线 `.claude/hooks/guard-isolation.py`。套件 `sandbox_guard`。

---

### 22. `tests/shots.gd` — 7 个函数

截图检查（自动部分）：加载 `tests/capture.gd` 产出的 v0.3.1 画面，检查尺寸、非空白、
关键颜色是否出现在正确位置（灯火的琥珀色、誓钟的青色、调试面板的红色边框），
并验证调试侧边栏没有盖住顶部 HUD 与底部按键提示。

**说明**（源码首段）：这是像素级自动检查，**不能替代人眼审阅**；本机没有视觉判断能力，
排版与中文可读性仍需人工逐张查看（见 `docs/qa/测试与试玩.md`）。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("shots")` → `call_deferred("run")`；挂 **90 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --capture`（`shots` 在 `CAPTURE_SUITES` 里）。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --capture` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `shots`（CAPTURE）。**依赖 `capture` 先跑过**（`CAPTURE_SUITES` 的顺序是 `["capture", "theme_shots", "shots"]`）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 调用约 35 处。
- **执行原理 / 关键分支**：像素级数值断言（`count_color` 的像素数、`count_bright` 的像素数）。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --capture` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `shots`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。对 6 张 v0.3.1 截图做自动检查。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `shots` 字典列出 6 张图：`lamp` / `bell` / `ally` / `debug` / `warnings` / `debug_reset`（全部 `res://docs/*-v0.3.1.png`）。
  - 每张：`FileAccess.file_exists` → `image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))` → `error == OK` → 宽高 `1280 × 800`。
  - 一张都没解码到 → `finish()` 并 `return`（防空转）。
  - **逐图非空白检查**：`not_nonblank(image)`。
  - **关键颜色断言**：
    - 灯链：点亮的那盏在 `Rect2(420, 400, 70, 60)` 内是琥珀 `ffcf86`（>8 像素）；充能中的一盏在 `Rect2(790, 400, 70, 60)` 内**不应**出现满亮核心 `fff4d0`（<12 像素）。
    - 誓钟：`Rect2(560, 250, 160, 160)` 内有青蓝 `89cbed`（>6）与琥珀进度环 `ffcf86`（>3）。
    - 同伴：`Rect2(360, 78, 560, 22)` 的"比背景亮"像素 > 40（HUD 场地 / 指令状态行有文字内容）。
    - 调试面板：`Rect2(48, 126, 1184, 598)` 内有警示红边框 `b3323f`（>200）；**顶部 HUD 条 `Rect2(0,0,1280,116)` 与底部提示区 `Rect2(0,730,1280,70)` 内该颜色必须为 0**；`get_pixel(60,140) != get_pixel(60, 799)`（面板内部与底部背景可区分）。
    - 预警生命周期：左上角 `Rect2(48, 126, 200, 130)` 内 `f99388` 必须为 0（**没有残留的幽灵预警圆环**）；同时 `Rect2(470, 240, 200, 140)` 内 `f99388` > 4（**画面里确实画着一个正在预警的重卫**，否则这个场景没有证明力）。
  - 复杂度 O(像素采样数 × 6 张)。
- **状态与副作用**：
  - **不写 `user://`、不生成 PNG**（只读 `docs/` 下已有的）。
  - 退出：由 `finish()` 完成。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --capture` → `capture` 产图 → `theme_shots` 产图 → `shots` → `_initialize` → `run` → `not_nonblank` / `count_color` / `count_bright` / `finish`。
- **相关测试 / 调试办法**：产物来源 `tests/capture.gd::capture_v031`。人眼审阅记录 `docs/qa/测试与试玩.md`。套件 `shots`。

#### `func finish() -> void`
- **签名**：`func finish() -> void`
- **功能与适用状态**：**收尾工具函数**。打印结果并退出。
- **调用方 / 触发入口**：被 `run()` 调用 2 处（防空转的提前返回、正常结尾）。
- **执行原理 / 关键分支**：`print(("<PASS"|"FAIL") + ": N screenshot checks")` + `print("SHOTS-CLEAN: checks=N failures=M")` + `quit(0/1)`。复杂度 O(1)。
- **状态与副作用**：**不 `queue_free()` 场景**（本套件从不实例化 `main.tscn`，无场景可释放）。
- **调用例子或最短调用链**：`… --capture` → `run` → `finish()`。
- **相关测试 / 调试办法**：套件 `shots`。

#### `func not_nonblank(image: Image) -> bool`
- **签名**：`func not_nonblank(image: Image) -> bool`
- **功能与适用状态**：**像素工具函数**。画面不是纯色（抽样 12×8 网格，判断存在亮度差异）。
- **调用方 / 触发入口**：被 `run()` 对每张解码成功的图调用一次。
- **执行原理 / 关键分支**：记 `first = image.get_pixel(8, 8)`；`for x in range(0, 1280, 106): for y in range(0, 800, 100):` 只要有一个像素 != `first` 就返回 `true`；全同返回 `false`。复杂度 O(13 × 8)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --capture` → `run` → `not_nonblank(images[key])`。
- **相关测试 / 调试办法**：套件 `shots`。

#### `func count_color(image: Image, rect: Rect2, target: Color, tolerance: float) -> int`
- **签名**：`func count_color(image: Image, rect: Rect2, target: Color, tolerance: float) -> int`
- **功能与适用状态**：**像素工具函数**。统计矩形内与目标颜色接近的像素数量（`tolerance` 为每通道容差）。
- **调用方 / 触发入口**：被 `run()` 调用 10 次。
- **执行原理 / 关键分支**：`for x in range(int(rect.position.x), int(rect.end.x), 2)`（**步长 2 采样**）、`for y in range(...)`（**纵向步长 1**，不采样）；比较三通道差值绝对值都小于 `tolerance`。复杂度 O(矩形面积 / 2)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --capture` → `run` → `count_color(lamp_image, Rect2(420, 400, 70, 60), Color("ffcf86"), 0.18)`。
- **相关测试 / 调试办法**：套件 `shots`。

#### `func count_bright(image: Image, rect: Rect2) -> int`
- **签名**：`func count_bright(image: Image, rect: Rect2) -> int`
- **功能与适用状态**：**像素工具函数**。统计矩形内"比背景亮"的像素（用于确认状态行确实画了字）。
- **调用方 / 触发入口**：被 `run()` 调用 1 次（同伴截图的 HUD 状态行）。
- **执行原理 / 关键分支**：`x` 步长 2、`y` 步长 1；判据 `pixel.r + pixel.g + pixel.b > 1.35`（三通道和阈值）。复杂度 O(矩形面积 / 2)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --capture` → `run` → `count_bright(ally_image, Rect2(360, 78, 560, 22))`。
- **相关测试 / 调试办法**：套件 `shots`。

---

### 23. `tests/smoke.gd` — 4 个函数

**核心冒烟测试**：标题 / 数据加载 / 音频、战斗基础（冲刺、无敌帧、扫掠碰撞、空间哈希神谕、安全出生）、
敌人 FSM、Boss 阶段、技能冷却、升级去重、战役三幕推进与胜负、重开清空构筑、
**240 秒连续多幕压力模拟**、长夜纪事 HUD、容器上限。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("smoke")` → `call_deferred("run")`。无看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites smoke`。
- **执行原理 / 关键分支**：沙盒判定。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites smoke` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `smoke`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 55 处调用（含循环内）。
- **执行原理 / 关键分支**：混合数值断言（冲刺、伤害、无敌帧时长）、**空间哈希神谕**（对 60 次随机查询比对暴力距离判断）、结构断言。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites smoke` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `smoke`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。无小节编号，但按顺序覆盖：标题与数据加载、音频（事件限流 / 静音 / 曲目）、剧情冻结、冲刺与无敌帧、扫掠圆碰撞（3 条解析用例）、空间哈希与**最早命中与插入顺序无关**、击杀掉落与拾取、升级与溢出经验、投射物 / 蓄力 / 决斗、护甲 / 护盾、4 种敌人 FSM、Boss 分阶段、主动技能冷却、**空间哈希 vs 暴力神谕**、安全出生距离、Boss 触发条件（时间**且**击杀）、三幕推进与奖励继承、战役胜负、重开清空构筑、**240 秒 / 14400 步压力模拟**、长夜纪事 HUD 与容器上限。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `set_physics_process(false)` + `await process_frame`；`archive.persist = false`；`mark_briefings_seen()`；`achievements.persist = false`。
  - **重要注释**（第 22 行附近）："测试不得写真实成就档：此前 `smoke` 会推进本机 `achievements.cfg`（如精英击杀计数）"——这正是 `persist = false` 那条的必要性来源。
  - 空间哈希神谕：`game.rng.seed = 77` 后放 50 只敌人，再对 60 次随机点 / 半径比对 `game.grid.query_circle` 与 `game.enemies.filter(...)`。
  - 压力模拟：`game.rng.seed = 42`，14400 步（60fps 下 240 秒），途中自动处理 `relic` / `upgrade` / `intermission` / `story`，并在 `won` / `lost` 时 `start_run()` 重开。
  - 复杂度：**高**（无看门狗，靠 `test_isolated.py` 的 900 秒）。
- **状态与副作用**：
  - **不写 `user://`**（`archive` / `achievements` persist 关闭）。**无 PNG**（除非带 `--capture`，见 `capture()`）。
  - 失败：`quit(1)`；成功 `quit(0)`；PASS 行较长：
    `PASS: N checks; combat, FSM attacks, swept collision, spatial oracle, safe spawn, progression, campaign, restart, soak`。
  - 退出前 `game.audio.shutdown()` + `queue_free()`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites smoke` → `_initialize` → `run` → `check`；带 `--capture` 时追加 → `capture`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/combat_system.gd`（`hurt_player` / `swept_circle_time` / `add_projectile` / `tick`）、`scripts/systems/spatial_grid.gd`（`rebuild` / `query_circle`）、`scripts/systems/spawn_director.gd`（`position_for` / `choose_kind`）、`scripts/systems/audio_system.gd`（`sounds` / `tracks` / `voices` / `music` / `play_sfx` / `played_events` / `set_volume` / `current_track`）、`scripts/systems/upgrade_system.gd`、`scripts/systems/story_graph.gd`、`scripts/actors/enemies/*.gd`、`scripts/main.gd`。套件 `smoke`。

#### `func capture() -> void`
- **签名**：`func capture() -> void`（协程）
- **功能与适用状态**：**可选截图子流程**。产出 4 张早期预览图，**不走后处理式的 `snapshot` 包装**，而是内联 `await` 序列。
- **调用方 / 触发入口**：只被 `run()` 末尾在 `failures == 0 and "--capture" in OS.get_cmdline_user_args()` 时调用。
- **执行原理 / 关键分支**：手工摆出"战役第 2 幕"场面（2 只 `crawler` + `runner` + `brute` + `caster` + `boss` + 12 颗经验宝石 + 敌方弹丸 + 特效环 / 爆发），`ui.refresh` + `view.queue_redraw` → `await process_frame` → `await RenderingServer.frame_post_draw` → `save_png`。重复四次：`campaign-preview.png` / `story-preview.png` / `menu-preview.png` / `settings-preview.png`。复杂度 O(4 张图)。
- **状态与副作用**：生成 4 张 PNG 到 `res://docs/`（沙盒内）。`smoke` **不在** `CAPTURE_SUITES` 也不在 `RENDER_SUITES`，所以 `test_isolated.py --capture` **不会**带上它；本函数只在直接给 `smoke` 传 `--capture` 用户参数时可达。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites smoke`（不带 `--capture` 时不会走到）。
- **相关测试 / 调试办法**：套件 `smoke`。

---

### 24. `tests/state_vocab.gd` — 5 个函数

**状态词表守卫（BAL-017）。纯静态**：不实例化主场景、不跑模拟、不碰 `user://`。

**为什么需要它**：C19 先写了个词法检查（`state = "字面量"` 对比 `state == "字面量"`），报出 6 个
「从未被赋值」的状态——**那个结果是错的**。原因是当时的检查忽略了两种写法：
三目 `state = "won" if ... else "lost"`，以及间接赋值 `state = target`。
后者让「任何字面量都可能被赋进去」，于是词法分析**答不了**这个问题。

这一版换了做法，并把「答不了」变成一条**断言**：
- 先枚举**全部写入点**：字面量赋值直接收下；
- 遇到间接赋值（`state = <标识符>`），去找同文件里的 `match <标识符>:` 并把它的 arm 字面量当作该赋值可能写入的值；
- **解析不了就 FAIL**——"答不了"必须是显式结果，不能静默当成"没问题"。**这一条是本守卫存在的核心理由。**

它守的性质是：**任何被读取的状态值，都必须先被写过。** 违反即「幽灵状态值」——
`if state in ["lost", "ghost"]` 里的 `ghost` 永远为假，读代码的人却会以为那条分支活着。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。此处的 `Isolate` 是**函数内局部变量**。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites state_vocab`。
- **执行原理 / 关键分支**：`require_sandbox("state_vocab")` → `call_deferred("run")`。无看门狗。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites state_vocab` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `state_vocab`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 调用 6 次。
- **执行原理 / 关键分支**：全为集合 / 数组判定。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites state_vocab` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `state_vocab`。

#### `func _re(pattern: String) -> RegEx`
- **签名**：`func _re(pattern: String) -> RegEx`
- **功能与适用状态**：**工具函数**。编译并返回一个 `RegEx` 实例。
- **调用方 / 触发入口**：被 `run()` 调用 8 次。
- **执行原理 / 关键分支**：`var r := RegEx.new(); r.compile(pattern); return r`。**每次调用都新编译**（不做缓存），因为用到的正则差别大且只跑一次。复杂度 O(模式长度)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：`… --suites state_vocab` → `run` → `_re('"([a-z_]+)"')`。
- **相关测试 / 调试办法**：套件 `state_vocab`。

#### `func _code_only(text: String) -> String`
- **签名**：`func _code_only(text: String) -> String`
- **功能与适用状态**：**工具函数**。逐行剔除整行注释。
- **调用方 / 触发入口**：被 `run()` 调用 1 次（扫 `res://scripts/main.gd`）。
- **执行原理 / 关键分支**：跳过 `stripped.begins_with("#")` 的行。
  - 注释说明：**`## ` 开头的说明里必然会写到状态名**（否则说不清为什么禁），扫进去会把解释本身判成违规。**守卫管代码，不管文档**（同 `sandbox_guard` 的做法）。
  - 复杂度 O(行数)。
- **状态与副作用**：纯函数。
- **调用例子或最短调用链**：`… --suites state_vocab` → `run` → `_code_only(source)`。
- **相关测试 / 调试办法**：套件 `state_vocab`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。3 个小节：① 枚举写入点；② 枚举读取点；③ 断言。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 目标文件 `TARGET := "res://scripts/main.gd"`；读不到就 `print("FAIL: 0 state-vocab checks (源码不可读)")` + `quit(1)` + `return`。
  - **写入点（逐行收）**：对含 `\bstate\s*=(?!=)` 的每一行，用 `"([a-z_]+)"` 收**该行全部**字面量。
    - **为什么逐行：一行里的 `state =` 可能带多个字面量**——三目 `state = "won" if ... else "lost"` 只取第一个就会漏掉 `lost`（第一版就是这么漏的，于是把明明写过的 `lost` / `credits` 报成幽灵）。
  - **间接赋值**：正则 `(?m)\bstate\s*=\s*([A-Za-z_][A-Za-z0-9_]*)\s*$`。
    - **`(?m)` 不能省**：Godot 的 `RegEx` 默认**不是多行模式**，不加的话 `\s*$` 只在**整个文件**结尾匹配，于是这个正则一条都匹配不到，下面的 match-arm 解析整段被跳过——`credits` 便会假报成幽灵（第一版就是这样）。
    - 对每个间接名字找 `match\s+<name>\s*:`；找不到就进 `unresolvable`（后面变成 FAIL）。
    - 找到后取冒号之后的文本，逐行（上限 400 行）：空行跳过；`_:` 开头则 `break`；取该行冒号**之前**的全部字面量。
      - **只取第一个会漏掉同一 arm 里的其它值**（第一版就是这么漏掉 `credits` 的）。
  - **读取点**：三组正则——`\bstate\s*==\s*"([a-z_]+)"`、`\bstate\s*!=\s*"([a-z_]+)"`、`\bstate\s+in\s*\[([^\]]*)\]`（后者再抽里面的字面量）。
  - **断言**：`written.size() >= 8`、`read.size() >= 8`、`unresolvable.is_empty()`、**`ghosts.is_empty()`**（幽灵值为空）。
  - 幽灵存在时逐条 `print("STATE-GHOST: " + g)`。
  - 复杂度 O(源码行数 × arm 数)。
- **状态与副作用**：
  - **不碰 `user://`、无 PNG、无写盘**。
  - 退出：`quit(0/1)`；打印三行：`[state_vocab] 写入 N 种 / 读取 M 种 / 幽灵 K 种`、`("<PASS"|"FAIL") + ": N state-vocab checks"`、`STATE-VOCAB-CLEAN: checks=N failures=M`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites state_vocab` → `_initialize` → `run` → `_re` / `_code_only` / `check`。
- **相关测试 / 调试办法**：被守卫源码 `res://scripts/main.gd` 的 `state` 字段（字面量赋值、三目赋值、`match` arm 赋值、`==` / `!=` / `in [...]` 读取）。对应事故编号 **BAL-017**。套件 `state_vocab`。

---

### 25. `tests/story.gd` — 10 个函数

长夜纪事专项检查：章节图校验、结局可达性、抉择的战场后果、目标类型、死亡重开的继承语义、
跨局回响与状态上限。全部在无窗口模式运行。（被测试源码主要是 `scripts/systems/story_graph.gd`。）

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("story")` → `call_deferred("run")`。无看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites story`。
- **执行原理 / 关键分支**：沙盒判定。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites story` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `story`（DEFAULT）。

#### `func step(label: String) -> void`
- **签名**：`func step(label: String) -> void`
- **功能与适用状态**：**输出工具函数**。打印 `[story] <label>` 并 `OS.delay_msec(1)`。
- **调用方 / 触发入口**：被 `run()` 调用 15 次左右（每个小节标题），以及 `check_path_ending()` 内每条路径。
- **执行原理 / 关键分支**：`print("[story] " + label)` + `OS.delay_msec(1)`。
  - `OS.delay_msec(1)` 的作用是**让 stdout 有机会被 flush**——本套件输出量大，若不延迟，`test_isolated.py` 在失败时回显的"输出尾部 25 行"可能截在半句中间。
  - 复杂度 O(1)。
- **状态与副作用**：只 `print`。
- **调用例子或最短调用链**：`… --suites story` → `run` → `step("1 章节图校验")`。
- **相关测试 / 调试办法**：套件 `story`。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 70 处、`check_path_ending()` 5 处调用。
- **执行原理 / 关键分支**：混合结构 / 数值 / 层级断言。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites story` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `story`。

#### `func clear_chapter_now() -> void`
- **签名**：`func clear_chapter_now() -> void`
- **功能与适用状态**：**流程推进工具函数**。逐幕推进，直到章节真正结算。循环上限 32。
- **调用方 / 触发入口**：被 `run()` 第 5、8 节各调用 1 次。
- **执行原理 / 关键分支**：与 `tests/field.gd::clear_chapter_now` **逐字相同**。复杂度 O(32 × 6)。
- **状态与副作用**：大幅推进章节状态。
- **调用例子或最短调用链**：`… --suites story` → `run` → `clear_chapter_now()` → `step("目标达成后进入章节过场")` 相关断言。
- **相关测试 / 调试办法**：套件 `story`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。14 个小节（用 `step()` 打标签）：① 章节图校验（含可达性规模打印）；② 条件语义；③ 未声明旗标；④ 抉择后果；⑤ 实际流程；⑥ 决斗与肃清；⑦ 章节事件；⑧ 同行者；⑨ 结局路径；⑩ 状态上限；⑪ 回响；⑫ 界面层；⑬ 旧模式；⑭ 缺图回退；⑮ 旧模式不受影响。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - 前 4 节是**纯 `StoryGraph` 操作**（不建场景）：`Graph.new(source)` / `load_routes()` / `start_route` / `choose` / `mission_for` / `resolve_next` / `options_for` / `apply` / `matches` / `reachability` / `validate`。
  - **可达性规模打印**（第 1 节，重要）：`print("[story]   可达性搜索：路径 %d 条、可达章节 %d 个、可达结局 %d 种、触顶=%s、超深=%s")`。
    - 注释说明理由：断言"9 个结局都可达"只是结论，而"搜了多少条路径、有没有触顶"是这个结论**可信度的边界**。触顶只会让结论**偏保守**（漏报可达），不会让它假过——但它会削弱"已经穷举过"这句话，所以必须显式记录。
  - 第 5 节起实例化主场景；`set_physics_process(false)`；两个 persist 关闭；`mark_briefings_seen()`。
  - 第 9 节用 `check_path_ending()` 走 9 条结局路径。
  - 第 14 节清空 `game.textures = {}` 后重开，验证素材缺失不阻塞运行（敌人 `sprite.texture == null` 但流程照走）。
  - 复杂度：高（无看门狗）。
- **状态与副作用**：
  - **不写 `user://`**（两个 persist 关闭）。**无 PNG、无临时测试文件**——本文件是少数完全不产文件的套件之一。
  - 失败：`quit(1)`；成功 `quit(0)`。
  - 退出前 `game.audio.shutdown()` + `queue_free()`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites story` → `_initialize` → `run` → `step` / `clear_chapter_now` / `check_path_ending` / `count_buttons` / `material_vision_radius` / `fast_forward` / `run_to_chronicle` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/story_graph.gd`（`matches` / `validate` / `reachability` / `start_route` / `choose` / `mission_for` / `resolve_next` / `options_for` / `apply` / `advance` / `resolve_ending` / `flag_persists` / `pending_achievements` / `data_issues` / `facts` / `ledger` / `log_lines` / `choices` / `visited` / `declared_speakers` / `chapter_lines` / `speaker_info` / `MAX_PATHS` / `MAX_DEPTH`）、`scripts/main.gd`（`handle_event` / `enemy_focus` / `has_ally` / `story` / `archive` / `ui` / `vision`）、`scripts/systems/story_archive.gd`、`res://data/story.json`。套件 `story`。

#### `func count_buttons(node: Node) -> int`
- **签名**：`func count_buttons(node: Node) -> int`
- **功能与适用状态**：**递归工具函数**。统计某节点子树里的按钮总数。
- **调用方 / 触发入口**：被 `run()` 第 12 节调用 1 次（`count_buttons(game.ui.box)`）。
- **执行原理 / 关键分支**：**递归**：遍历 `node.get_children()`，`child is Button` 则 `+1`，再无条件 `total += count_buttons(child)`。复杂度 O(节点数)。
  - 与 `tests/overlay.gd::all_buttons` 的"只递归两层"形成对比：这里是无深度限制的完整递归，因此能数到嵌套更深的按钮。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites story` → `run()` 第 12 节 → `count_buttons(game.ui.box)` → `check(buttons >= 9, ...)`。
- **相关测试 / 调试办法**：套件 `story`。

#### `func material_vision_radius() -> float`
- **签名**：`func material_vision_radius() -> float`
- **功能与适用状态**：**工具函数**。读视野着色器材质的 `vision_radius` 参数——用来验证"炼狱视野也遵守黑场收缩"。
- **调用方 / 触发入口**：被 `run()` 第 7 节调用 1 次。
- **执行原理 / 关键分支**：`float(game.vision.material.get_shader_parameter("vision_radius"))`。复杂度 O(1)。
  - **为什么读材质而不是读 `game.vision.radius`**：后者是名义半径，前者是**真正送进着色器**的值——断言必须落在实际生效的那一个上。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites story` → `run()` 第 7 节 → `material_vision_radius()` → `check(is_equal_approx(…, game.vision.radius * game.vision.BLACKOUT_RATIO), ...)`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/vision_system.gd`（`material` / `radius` / `BLACKOUT_RATIO` / `effective_radius`）。套件 `story`。

#### `func check_path_ending(target, route: String, ending_id: String, option_path: Array) -> void`
- **签名**：`func check_path_ending(target, route: String, ending_id: String, option_path: Array) -> void`（第一个参数 `target` **源码未标注类型，且函数体内从未使用**）
- **功能与适用状态**：**场景走查函数**。直接设置旗标并解析结局，避免测试依赖完整战斗流程。是该套件第 9 节的执行体。
- **调用方 / 触发入口**：被 `run()` 第 9 节调用 9 次（3 路线 × 3 结局）。
- **执行原理 / 关键分支**：
  - 每次新 `Graph.new(source)` + `load_routes()` + `start_route(route)`。
  - `while chapter_id != "" and step < option_path.size() + 4`：`graph.begin(chapter_id)`；有选项且 `step < option_path.size()` 时优先选 `option_path[step]`，**不匹配就退回 `options[0]`**（并**仍然 `step += 1`**）；`graph.advance(chapter_id)` 取 `next`。
  - 抵达结局时断言：`moved.ending.id == ending_id`；`ending.text.length() > 80 and ending.coda != ""`；`graph.resolve_ending().is_empty()`（**结局不会重复触发**）；`graph.flags.size()` 前后不变（**重复结算不会改变状态**）。然后 `return`。
  - 循环走完仍未抵达 → `check(false, "%s 路径没有抵达结局 %s")`。
  - 复杂度 O(章数)。
- **状态与副作用**：只操作本地的 `graph` 实例。无写盘。
- **调用例子或最短调用链**：`… --suites story` → `run()` 第 9 节 → `check_path_ending(game, "lan", "lan_complete", ["carry_mi", …])` → `step` / `check`。
- **相关测试 / 调试办法**：与 `tests/achievements.gd::walk_path_to_ending` 是同一批 9 条路径的**两种走法**（这里是纯图、不起场景；那边走真实游戏事件）。`target` 参数是无用残留，可安全删除。套件 `story`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。跳过章节卡与对话，直达战斗 / 抉择状态。
- **调用方 / 触发入口**：`run()` 内调用约 12 次。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites story` → `run` → `begin_chapter(...)` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `story`。

#### `func run_to_chronicle() -> void`
- **签名**：`func run_to_chronicle() -> void`
- **功能与适用状态**：**工具函数**。以岚 + 简单档开局长夜纪事。
- **调用方 / 触发入口**：被 `run()` 第 5 节调用 1 次。
- **执行原理 / 关键分支**：`game.selected_mode = game.data.mode_index("chronicle")`；`game.selected_character = 0`；`game.start_run("story")`。复杂度 O(1)。
- **状态与副作用**：重置本局。
- **调用例子或最短调用链**：`… --suites story` → `run()` 第 5 节 → `run_to_chronicle()` → `check(game.director.is_chronicle() and game.state == "story", ...)`。
- **相关测试 / 调试办法**：套件 `story`。

### 26. `tests/theme_shots.gd` — 3 个函数

四主题战场截图：为 §52（Art）与 §66（不在白底上验收战斗资产）提供**逐主题的目视验收物**。

**为什么需要它**：环境陈设与大型地标都是按 `map_theme.id` 分支的，而既有的 `capture.gd` 只落在单一主题上
——**四个主题里只有一个被真正看过**。「其余三主题未验收」因此一直是 §52 的一个盲区（C9 已如实登记）。

构图**固定**：同样的敌群、同样的玩家位置、同样的预警状态，四张图之间**只有主题不同**，差异可直接归因。

构图里有两处是**刻意安排**的：
- 玩家脚下画一圈**友方核心金**（`ffcf86`）——用来当场判断「地标 / 陈设有没有和友方金撞读」（§1.3）；
- 一只**近黑的 `archer` 站在地标正上方**——`archer` 是全 roster 亮度最低的（GAP-13），若地标太暗就会把敌人读没。这是对地标 alpha 上界的**实地检验**。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("theme_shots")` → `call_deferred("run")`。无看门狗。
- **调用方 / 触发入口**：引擎回调。触发方式有两条：`python3 tools/test_isolated.py --capture`（它在 `CAPTURE_SUITES` 里）或 `--suites theme_shots`。
- **执行原理 / 关键分支**：沙盒判定。**本套件同时在 `CAPTURE_SUITES` 与 `RENDER_SUITES` 里**，两处都必须出现：
  - 在 `CAPTURE_SUITES` 里才会被 `--capture` 带上；
  - 在 `RENDER_SUITES` 里才会用**真实渲染器**跑、并把四张主题图回写仓库。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --capture` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `theme_shots`（CAPTURE + RENDER）。

#### `func snapshot(path: String) -> void`
- **签名**：`func snapshot(path: String) -> void`（协程）
- **功能与适用状态**：**截图工具函数**。与其他截图函数同构（`ui.refresh` → `vision.refresh` → `queue_redraw` → 两帧 → `frame_post_draw` → `save_png`）。
- **调用方 / 触发入口**：被 `run()` 在四主题循环里调用 4 次。
- **执行原理 / 关键分支**：接**完整路径**（`res://docs/theme-<id>-v0.6.png`），不像 `repro.gd` 那样接文件名。复杂度 O(1)。
- **状态与副作用**：生成 PNG 到 `res://docs/`（沙盒内），由 `run_suite()` 的 mtime 差分回写仓库。
- **调用例子或最短调用链**：`… --capture` → `run` → `snapshot("res://docs/theme-frostfield-v0.6.png")`。
- **相关测试 / 调试办法**：产物 4 张：`theme-plain-v0.6.png` / `theme-frostfield-v0.6.png` / `theme-mire-v0.6.png` / `theme-wind-v0.6.png`。套件 `theme_shots`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。摆一次固定敌群，然后只换主题拍 4 张。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `set_physics_process(false)` + `await process_frame`；`archive` / `achievements` persist 关闭；`mark_briefings_seen()`。
  - 固定构图：`player.position = Vector2(640, 470)`；`crawler`(330,300) + `brute`(830,260) + **线状预警的 `archer`**(1005,300)（与地标的"直线段禁令"直接对照——这条是**合法**的机制预警）+ **近黑 `archer`**(212,600) 压在地标上 + 玩家足下 `effects.ring(..., Color("ffcf86"))`。
  - `for theme in ["plain", "frostfield", "mire", "wind"]: game.setup_map_theme({"map": theme})` → `await create_timer(0.2).timeout` → `await snapshot(...)`。
  - **无 `check()` 调用**——断言全靠人眼看图。
  - 复杂度 O(4 张图)。
- **状态与副作用**：
  - **不写 `user://`**。**生成 4 张 PNG**。
  - 退出：无条件 `quit(0)`；打印 `PASS: 四主题战场截图 4 张（固定构图，仅主题不同）` 与 `THEME-SHOTS-CLEAN: themes=plain,frostfield,mire,wind`。
  - 退出前 `game.queue_free()` → `await process_frame` → `await create_timer(0.2).timeout`。
    - 注释说明：**收尾必须显式释放主场景**，不释放会在退出时留下 `ERROR: N resources still in use at exit`，而本套件的判定是「`exit == 0` 且 0 个 `ERROR` 行」——那条退出期错误会把一次成功的截图判成失败。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --capture` → `_initialize` → `run` → `snapshot`。
- **相关测试 / 调试办法**：被拍源码 `scripts/systems/arena_view.gd`（陈设 / 地标）、`scripts/systems/map_theme.gd`、`scripts/main.gd::setup_map_theme`。套件 `theme_shots`。

---

### 27. `tests/ttk.gd` — 14 个函数

战斗度量（v0.6.0）：把「后期怪出生即死」从一个感受变成一把**可复现的尺子**。

**为什么单独一套**：`tests/difficulty.gd` 测的是「压力有没有随进度上升」，用的是"跑满一幕、看每秒受伤"的**宏观口径**。
它回答不了用户提的那个更具体的问题——**一只敌人在高 DPS 玩家面前活多久**。两者不是同一个量：
宏观口径里"受伤/秒"低，可能只是敌人死得快、根本没机会打到人，也可能只是玩家血厚；
只有把 TTK 单独量出来，"被秒"才可证伪。

**口径（写死在这里，任何数字都必须按这个口径读）**：
- 玩家**站定不动、朝单个目标持续开火、不放技能、不暴击**（`crit_chance` 置 0）；
- 敌人从固定距离直线走向玩家，只有**这一只**（导演被按停，本幕事件表被跳过）；
- 固定种子、固定 1/60 步长、固定上限 20 秒。

「这不是'玩家会怎么打'，而是**同一把尺子**：口径固定，横向比较才有意义。
**自动模拟不是真人试玩**，这里的任何数字都不能当手感结论。」

> **本文件是本卷唯一在两次扫描之间发生变化的文件**：第一次扫描实测 12 个函数，第二次实测 **14** 个
> （新增 `settle_transient()` 与 `baseline_build()`）。任务书原始清单写 11，两次都不吻合。
> 除本文件外，`tests/` 下其余 31 个文件的函数集合两轮完全一致。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("ttk")` → `call_deferred("run")`；挂 **900 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites ttk`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。900 秒是因为第 2 节要跑 3 阶段 × 3 难度 × 8 种敌人 = 72 次 TTK 测量（每次上限 20 秒）。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites ttk` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `ttk`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 16 处调用。
- **执行原理 / 关键分支**：**只断言方向，不锁死数值**——数值会随数据调整而变，方向不该变。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites ttk` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `ttk`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。开场序列一次推到底。
- **调用方 / 触发入口**：被 `run()` 调用 1 次、被 `prepare()` 调用 N 次。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites ttk` → `prepare("lan_1_gate", "normal")` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `ttk`。

#### `func freeze_director() -> void`
- **签名**：`func freeze_director() -> void`
- **功能与适用状态**：**测量准备函数**。把导演按停，只留"这一只敌人"。
- **调用方 / 触发入口**：被 `prepare()` 调用（因此每次测量都执行），并在 `run()` 第 1 节直接调用 1 次。
- **执行原理 / 关键分支**：源码注释强调**四件事缺一不可**（第四件是第二次扫描时才补上的）：
  1. `phase = "act_clear"` 让 `chronicle_tick` 提前返回（不出怪、不生成精英）；
  2. `event_index = 9999` 跳过本幕事件表（否则 wave 事件会额外放怪，把"这一只的 TTK"变成"这一波里谁先死"）；
  3. **`game.director.elite_spawned = true`** —— 精英那一段在 `phase` 检查**之前**，所以只置 `phase` 是不够的：
     幕内时间一到，精英照样会出场，测出来的就不再是"这一只"，而是"这一只 + 一只不知道从哪来的精英"。
     实测症状记为：`mid` 格的爆燃兽起手数 22/分，而 6 只自爆兽只可能起手 12/分（各一次）。
  4. `game.clear_combat_enemies()` 清空场上既有敌人。
  - 复杂度 O(敌人数)。
- **状态与副作用**：改导演状态（`phase` / `event_index` / `elite_spawned`）并清空敌人。
- **调用例子或最短调用链**：`… --suites ttk` → `prepare("lan_6_heart", "nightmare")` → `freeze_director()`。
- **相关测试 / 调试办法**：对应 `scripts/systems/stage_director.gd`（`phase` / `event_index` / `elite_spawned`）。套件 `ttk`。

#### `func settle_transient() -> String`（本卷第二次扫描时新增）
- **签名**：`func settle_transient() -> String`（**第二次扫描时新增**；同名函数在 `tests/difficulty.gd` 里也有一份，但**行为不完全相同**，见下）
- **功能与适用状态**：**测量工具函数**。解掉"等待玩家确认"的状态，让测量窗口跑满。返回 `""` 表示已回到 `playing`；非空表示**无法恢复**（终态或未预期状态），调用方必须把这个原因记下来。
- **调用方 / 触发入口**：只被本文件的 `measure_enemy_pressure()` 与 `measure_density()` 的每步循环顶部调用。
- **执行原理 / 关键分支**：
  - `match game.state`——`playing` → 返回 `""`；`rest` → `choose_rest(-1)`；`upgrade` → `choose_upgrade(0)`；`relic` → `game.resume()`（**不领遗物**：探针要的是同一构筑）；`paused` / `build` → `game.resume()`；`_`（终态与未预期状态）→ 返回 `game.state`。
  - 之后多一层：`if game.state in TERMINAL_STATES: return str(game.state)`，最后返回 `"" if game.state == "playing" else str(game.state)`。
  - **与 `tests/difficulty.gd::settle_transient` 的两处差异**（不要互相套用）：
    1. 本文件的 `TERMINAL_STATES` 是 `["lost", "won", "ending", "menu", "quitting"]`（**无 `"help"`**）；`difficulty.gd` 的是 `["lost", "won", "ending", "menu", "quitting", "help"]`。
    2. 本文件在 `match` 之后有那道 `if game.state in TERMINAL_STATES` 的**二次判定**；`difficulty.gd` 的那份没有。
  - **为什么需要它**（源码注释，与本仓库反复踩到的坑同源）：**静默截断**是本项目反复踩到的坑（`difficulty.gd` 的 TEST-001 是同一类）。
    本文件的真实事故：测 `bomber` 时窗口在 **3.67 秒**就结束了，起手数被"6 次 / 3.67 秒 × 60 = 98 次/分钟"放大成看起来正常的值，而真相是 **6 次 / 30 秒 = 12**。成因是爆燃兽自爆给经验 → 玩家升级 → `state` 变成 `"upgrade"` → 循环条件 `game.state == "playing"` 直接不成立。
    所以这里做同样两件事：**解掉它，并且把截断记下来**。
  - 复杂度 O(1)。
- **状态与副作用**：改变 `game.state` / `rest_offers` / `upgrades`。无写盘。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites ttk` → `run()` 第 3 节 → `measure_enemy_pressure(...)` → 循环顶部 `settle_transient()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/main.gd` 的 `state` / `choose_rest` / `choose_upgrade` / `resume`。对照实现见 `tests/difficulty.gd::settle_transient`（本卷第 7 节）。套件 `ttk`。

#### `func unfreeze_director() -> void`
- **签名**：`func unfreeze_director() -> void`
- **功能与适用状态**：**测量准备函数**。恢复导演。
- **调用方 / 触发入口**：只被 `measure_density()` 调用 1 次（在推进到目标幕之后）。
- **执行原理 / 关键分支**：`phase = "active"`；`event_index = 0`；`spawn_timer = 0.0`。
  - 源码注释记录了一个实测后果：**单只测量必须按停它，整场密度测量必须放开它**——两者共用 `prepare()`，所以放开这一步必须显式写出来。漏掉它的后果实测过：整场密度测出"40 秒 0 击杀、同屏峰值 0"，**看起来像"游戏不出怪了"，实际是探针把导演停着没开**。
  - 复杂度 O(1)。
- **状态与副作用**：改导演状态。
- **调用例子或最短调用链**：`… --suites ttk` → `run()` 第 4 节 → `measure_density("lan_6_heart", "normal", 0, 40.0)` → `unfreeze_director()`。
- **相关测试 / 调试办法**：套件 `ttk`。

#### `func prepare(chapter_id: String, difficulty: String) -> void`
- **签名**：`func prepare(chapter_id: String, difficulty: String) -> void`
- **功能与适用状态**：**测量准备函数**。开一局、进指定章节、推完开场、按停导演。
- **调用方 / 触发入口**：被 `measure_ttk()`、`measure_enemy_pressure()`、`measure_density()` 各自的第一步调用（共 72 + 72 + 4 次以上）。
- **执行原理 / 关键分支**：`selected_mode = chronicle`；`selected_character = 0`；`game.start_run(difficulty, FIXED_SEED)`（**种子走参数**，BAL-016）；`begin_chapter(chapter_id)`；`fast_forward()`；`freeze_director()`。复杂度 O(1) + 开场。
- **状态与副作用**：**重置本局**（每次测量都重开）。无写盘。
- **调用例子或最短调用链**：`… --suites ttk` → `measure_ttk("brute", "lan_6_heart", "nightmare")` → `prepare("lan_6_heart", "nightmare")`。
- **相关测试 / 调试办法**：常量 `FIXED_SEED = 20260929`（注释：与 `difficulty.gd` 用不同的种子，避免两套件共享同一串随机序列而"看起来一样"）。套件 `ttk`。

#### `func screenshot_build() -> Dictionary`
- **签名**：`func screenshot_build() -> Dictionary`
- **功能与适用状态**：**构筑重放函数**。逐项重放 v0.5.0 实机截图里的那一身构筑，返回 6 项关键数值。
- **调用方 / 触发入口**：被 `measure_ttk()` 与 `measure_density()` 调用；并在 `run()` 第 1 节直接调用 1 次做断言。
- **执行原理 / 关键分支**：
  - 基础值：`damage = 18.0`、`interval = 0.55`、`shots = 1`、`pierce = 0`、`crit_chance = 0.0`、`max_hp = 110.0`、`armor = 0.0`。
  - 然后**走真实入口**：`apply_upgrade("rate")` ×7、`apply_upgrade("damage")` ×4、`apply_upgrade("shots")` ×4、`apply_upgrade("pierce")` ×2、`apply_upgrade("health")` ×1；`game.rests.apply(game, {"id": "whetstone", "effects": {"damage": 5}}, game.data.rests)` ×3；`game.apply_character_upgrade({"resource_max": 25})` ×4。
  - **为什么要重放而不是直接赋值**（源码注释）：直接写 `player.damage = 57` 只是把数字抄了一遍，**它证明不了"这套数值真的能由游戏内的成长路径得到"**。这里走的全是真实入口，于是"截图里的 57 伤害"与"升级表能不能凑出 57"是同一件事的两个说法。
  - 返回 `{damage, interval, shots, pierce, max_hp, resource_max}`。
  - 复杂度 O(1)。
- **状态与副作用**：改 `player` 与 `kit` 的数值。无写盘。
- **调用例子或最短调用链**：`… --suites ttk` → `run()` 第 1 节 → `screenshot_build()` → `check(is_equal_approx(build.damage, 57.0), ...)`。
- **相关测试 / 调试办法**：被重放入口 `scripts/actors/player.gd::apply_upgrade`、`scripts/systems/rest_system.gd::apply`、`scripts/main.gd::apply_character_upgrade`、`res://data/upgrades.json`、`res://data/rests.json`。套件 `ttk`。
- **第二次扫描后的变化**：函数体未变，但它在 `measure_ttk()` 里的调用被改成**由 `use_baseline` 参数决定**——见下面的 `baseline_build()` 与 `measure_ttk()`。

#### `func baseline_build() -> void`（本卷第二次扫描时新增）
- **签名**：`func baseline_build() -> void`（**第二次扫描时新增**）
- **功能与适用状态**：**构筑设置函数**。把玩家设成**角色出厂的基准构筑**——这一把尺子量的是"敌人本身有多肉"。
- **调用方 / 触发入口**：只被 `measure_ttk()` 在 `use_baseline == true` 时调用（`run()` 第 2b 节的 3 阶段 × 3 难度 × 8 敌人 = 72 次）。
- **执行原理 / 关键分支**：无分支，直接赋值：`damage = 18.0`、`interval = 0.55`、`shots = 1`、`pierce = 0`、`crit_chance = 0.0`、`max_hp = 110.0`、`hp = 110.0`、`armor = 0.0`、`aura = 0`、`orbitals = 0`。
  - **为什么需要第二把尺子**（源码注释）：满构筑下每轮齐射 `5 × 57 = 285` 伤害，而全库敌人的有效生命在 **24~370** 之间——所以**所有敌人都死在第一轮齐射里**，TTK 退化成弹丸飞行时间，**与血量无关**。用那把尺子会得出"后期敌人没变强"的错误结论。
  - 基准构筑的 DPS 是 `18 / 0.55 ≈ 32.7`，敌人血量差会被放大成**秒数差**，于是"随章节变肉"这件事才可测量。
  - 与 `screenshot_build()` 的关系：两者共享同一段"基础赋值"前缀，但 `baseline_build()` **不做** `apply_upgrade` / `rests.apply` / `apply_character_upgrade` 那一串成长，也额外把 `aura` / `orbitals` 清零。
  - 复杂度 O(1)。**无返回值**（`-> void`），不像 `screenshot_build()` 那样返回字典。
- **状态与副作用**：改 `player` 的数值。无写盘。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites ttk` → `run()` 第 2b 节 → `measure_ttk("crawler", "lan_6_heart", "normal", true)` → `baseline_build()`。
- **相关测试 / 调试办法**：被测试源码 `scripts/actors/player.gd`（`damage` / `interval` / `shots` / `pierce` / `crit_chance` / `max_hp` / `armor` / `aura` / `orbitals`）。`run()` 第 2b 节用它的读数断言三条方向：终章小怪本身更肉、炼狱重卫比简单档更肉、终章重卫需要的弹丸不少于首章。套件 `ttk`。

#### `func dps() -> float`
- **签名**：`func dps() -> float`
- **功能与适用状态**：**公式工具函数**。与 HUD 完全相同的口径（`character_sheet.gd:154`）。
- **调用方 / 触发入口**：被 `run()` 第 1 节调用 1 次（打印 + 断言 1616.4）。
- **执行原理 / 关键分支**：`p.damage * p.shots * (1.0 / maxf(0.01, p.interval))`。
  - **刻意不在测试里另写一份公式**（源码注释）：口径分两处写迟早会漂移，而"界面上写着 1616.4"正是用户唯一的证据来源。
  - 复杂度 O(1)。
- **状态与副作用**：纯函数（读 `game.player`）。
- **调用例子或最短调用链**：`… --suites ttk` → `run()` 第 1 节 → `dps()` → `check(absf(dps() - 1616.4) < 0.1, ...)`。
- **相关测试 / 调试办法**：口径源 `scripts/ui/character_sheet.gd:154`。套件 `ttk`。

#### `func measure_ttk(kind: String, chapter_id: String, difficulty: String, use_baseline: bool = false) -> Dictionary`
- **签名**：`func measure_ttk(kind: String, chapter_id: String, difficulty: String, use_baseline: bool = false) -> Dictionary`
  （**第二次扫描后签名有变**：新增了带默认值的 `use_baseline` 形参）
- **功能与适用状态**：**测量核心**。测一只敌人从出生到死亡需要多久。`use_baseline` 决定用哪把尺子：
  `true` → `baseline_build()`（基准构筑，量"敌人本身有多肉"）；`false` → `screenshot_build()`（满构筑，量"是不是出生即死"）。
- **调用方 / 触发入口**：被 `run()` 分两处调用——第 2a 节 `measure_ttk(kind, chapter, difficulty, false)` 与第 2b 节 `measure_ttk(kind, chapter, difficulty, true)`，
  各 `STAGES × DIFFICULTIES × KINDS = 3 × 3 × 8 = 72` 次，合计 **144** 次。
- **执行原理 / 关键分支**：
  - `prepare(chapter_id, difficulty)` → **按 `use_baseline` 二选一**（`if use_baseline: baseline_build() else: screenshot_build()`）→ `player.position = game.ARENA.get_center()`。
  - `game.spawn_enemy(kind, false, p.position + Vector2(SPAWN_DISTANCE, 0), 1.0, "debug")`——**来源标记为 `debug`**，因此不进平衡统计（见 `tests/metrics.gd` 第 5 节）。`null` 则返回 `{"ok": false}`。
  - 循环到 `TTK_CAP = 20.0` 秒或敌人死亡：每步 `player.invulnerable = 999.0`（**玩家无敌**——这一节量的是"敌人在高 DPS 面前能活多久"，不是"玩家会不会被打死"；接触伤害会打断玩家走位、进而污染 TTK）、`game.aim_override = enemy.position`、比 `shot_timer` 增量来数 `volleys`、`simulate(SIM_STEP)`、`t += SIM_STEP`；`state != "playing"` 即 `break`。
  - `hits = int(round(dealt / maxf(1.0, p.damage)))`——**口径：不暴击，所以每发弹丸伤害就是 `p.damage`，命中数可由伤害反推**。注释说明这比"数命中次数"更稳：同一帧内穿透多目标时，逐次计数会漏。
  - 返回 `{ok, ttk, killed, max_hp, volleys, hits, shields}`，其中 `shields = hits + p.pierce * maxi(0, volleys - 1)`。返回前 `clear_combat_enemies()`。
  - 复杂度 O(20 秒 × 60)。
- **状态与副作用**：生成并清除敌人；改 `player` / `aim_override`。无写盘 / PNG。
- **调用例子或最短调用链**：`… --suites ttk` → `run()` 第 2 节 → `measure_ttk("crawler", "lan_6_heart", "normal")`。
- **相关测试 / 调试办法**：断言只看**方向**，不锁死数值。**第二次扫描后断言全部改用基准构筑的读数**——注释明确："用基准构筑断言——满构筑那把尺子上所有敌人都是 0.4x 秒，比不出东西来。"三条断言是：`base_late > base_early`（终章小怪本身更肉）、`base_nm > base_story`（炼狱重卫比简单档更肉）、`late/normal/brute 的 hits >= early/normal/brute 的 hits`。注释还明确"出生即死"这条事实**不写成断言**——"把它写成断言等于把『当前有问题』锁成『必须一直有问题』"（满构筑读数改为 `print` 出来）。套件 `ttk`。

#### `func measure_enemy_pressure(kind: String, chapter_id: String, difficulty: String, seconds: float) -> Dictionary`
- **签名**：`func measure_enemy_pressure(kind: String, chapter_id: String, difficulty: String, seconds: float) -> Dictionary`
- **功能与适用状态**：**测量核心**。敌人在**死之前**真正起了几次手（有效攻击次数）。
- **调用方 / 触发入口**：被 `run()` 第 3 节调用 `3 × 3 × 8 = 72` 次（每次 30 秒）。
- **执行原理 / 关键分支**：
  - `prepare()` → 把玩家改成**打不死的高血量**（`max_hp = hp = 100000.0`、`armor = 0`）；**玩家不还手**：`damage = 0.0`、`shots = 1`、`interval = 99.0`、`aura = 0`、`orbitals = 0`——否则"敌人能打几次"会被玩家的 DPS 决定。
  - 再按停导演（`phase = "act_clear"`、`event_index = 9999`），**一次放 6 只**围在玩家周围（`TAU * i / 6`、半径 150）——注释：单只测不出"并发上限下的排队"。
  - 记录 `attack_started` 与 `kills` 的前后差。
  - **循环条件是 `while t < seconds`（第二次扫描前是没有 `and game.state == "playing"` 的 `while t < seconds and game.state == "playing"`）**，每步先调 `settle_transient()`：
    非空则记进 `truncate` 并 `break`；否则 `p.xp = 0`、`p.invulnerable = 0.0`、`p.hp = p.max_hp`、`simulate(SIM_STEP)`、`t += SIM_STEP`。
    - 源码注释记录的真实事故（**本轮实测**）："测 `bomber` 时窗口在 **3.67 秒**就结束了，起手数被『6 次 / 3.67 秒 × 60 = 98 次/分钟』放大成看起来正常的值，而真相是 6 次 / 30 秒 = 12。成因：爆燃兽自爆会给经验 → 玩家升级 → `state` 变成 `"upgrade"` → 循环条件 `game.state == "playing"` 直接不成立。与 `difficulty.gd` 的 TEST-001 是**同一类**缺陷：**静默截断**。"
  - 返回 `{ok, seconds, alive, started, per_minute, deaths, left, truncated}`（`per_minute = started / maxf(0.001, t) × 60`）：
    - `deaths = game.kills - kills_before` —— "起手次数必须与『它活了几轮』对得上。对不上说明计数被按帧放大（这正是 bomber 那条 139 vs 12 的异常要回答的问题）。"
    - `left = game.enemies.size()` —— 场上剩下几只（**含不是这次投放的敌人**）。"若这个数大于 6，说明本格混进了别的东西，那一格的起手数不能按『6 只』读。"
    - `truncated` —— 空串表示跑满整个窗口。
  - **为什么这是关键指标**（源码注释）：用户说"攻击触不到玩家"。一只敌人在 0.2 秒内被杀掉，它的预警根本来不及走完，于是"敌人有攻击手段"这件事在实机里等于不存在。这一节量到的是"**如果玩家不秒它，它能打出多少次攻击**"，即攻击**机会**的上限。
  - 复杂度 O(30 秒 × 60)。
- **状态与副作用**：同 `measure_ttk`，另加每步 `p.xp = 0`（防止升级打断窗口）。
- **调用例子或最短调用链**：`… --suites ttk` → `run()` 第 3 节 → `measure_enemy_pressure("archer", "lan_6_heart", "normal", 30.0)`。
- **相关测试 / 调试办法**：断言三条——`truncated_pressure.is_empty()`（**30 秒窗口没有被提前截断**，"窗口截断必须先被看见：起手数的分母是『窗口长度』，窗口被截短会把 6 次 / 3.67 秒 放大成 98 次/分钟，看起来完全正常"）、`p_late >= p_early`（终章远程攻击机会不低于首章）、`p_late > 0.0`（终章远程 30 秒里至少起手一次——"起手为 0 说明它一直在排队或被秒，那『有攻击手段』就是空话"）。依赖 `scripts/systems/run_metrics.gd` 的 `attack_started`。套件 `ttk`。

#### `func measure_density(chapter_id: String, difficulty: String, act_index: int, seconds: float) -> Dictionary`
- **签名**：`func measure_density(chapter_id: String, difficulty: String, act_index: int, seconds: float) -> Dictionary`
- **功能与适用状态**：**测量核心**。一段真实战斗窗口里的击杀密度、补给掉落与补给使用机会。
- **调用方 / 触发入口**：被 `run()` 第 4 节对 4 个格调用（`["lan_1_gate",0]`、`["lan_3_yin",2]`、`["lan_6_heart",0]`、`["lan_6_heart",5]`，各 40 秒）。
- **执行原理 / 关键分支**：
  - `prepare()` → `rests.apply(whetstone)` → **推进到目标幕**（`while act_index < target and guard < 12`：写满 `act_elapsed` / `kills` → `chronicle_tick()` → `rest` 则 `choose_rest(-1)`，`phase == "act_clear"` 则 `next_act()`）。
  - **然后显式 `unfreeze_director()`**（见上）。
  - **用截图那一身构筑**（`screenshot_build()`）测密度——注释：要回答的是"高 DPS 玩家在后期能不能清场"，不是"基础构筑打得动不动"。用弱构筑测出来的低击杀数说明不了任何问题。
  - 玩家 `max_hp = hp = 100000.0`。
  - **循环同样改成 `while t < seconds` + 每步先 `settle_transient()`**（第二次扫描前是 `while t < seconds and game.state == "playing"`，中途还有一坨 `if game.state == "upgrade" / "relic"` 的临时处理）：
    非空则记进 `truncate` 并 `break`；否则 `p.xp = 0`、`p.hp = p.max_hp`、`p.invulnerable = 999.0`，再朝最近敌人设 `aim_override`、`simulate(SIM_STEP)`。
  - 统计 `peak`（同屏峰值）与 `collected`（`inventory.pickups` 的增量）。
  - 返回 `{seconds, kills, kills_per_second, peak, pickups, supplies, truncated}`（`truncated` 是第二次扫描后新增的字段，空串表示跑满）。
  - **"补给使用机会"的定义**（源码注释）：窗口内**掉落并进入拾取半径**的补给件数。**不用"玩家按了几次 Q"**——机器人不会做那个决定（见 `difficulty.gd` 的续命注释），强行让它按只会得到一个假数字。
  - 复杂度 O(40 秒 × 60)。
- **状态与副作用**：同 `measure_ttk`，另加幕推进与拾取统计。
- **调用例子或最短调用链**：`… --suites ttk` → `run()` 第 4 节 → `measure_density("lan_6_heart", "normal", 0, 40.0)`。
- **相关测试 / 调试办法**：**第二次扫描后断言被重写**。现在对比三格：`density_early`(`lan_1_gate` 第 0 幕)、`density_late_first`(`lan_6_heart` 第 0 幕)、`density_late_last`(`lan_6_heart` 第 5 幕)。断言：两端都测到；三格 `truncated == ""`（窗口跑满 40 秒）；终章第 1 幕击杀密度 > 首章第 1 幕；终章末幕击杀密度 > 终章第 1 幕。原「`peak >= 8`」**已改为 `peak > 0`**——注释说明了原因："不看同屏峰值——高 DPS 玩家会立刻把场清空，峰值反而可能更低（实测：首章峰值 3、终章峰值 7；若用峰值当判据会得出『后期怪更少』的反向结论）。"套件 `ttk`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。5 个小节：① 反推截图构筑；② 单只敌人存活时间（**2a 满构筑 / 2b 基准构筑两把尺子**）；③ 敌人的攻击机会；④ 击杀密度与补给机会；⑤ 清理。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `load("res://scenes/main.tscn").instantiate()` + `root.add_child`；`await process_frame`；`archive` / `achievements` / `tutorial` persist 关闭；`mark_briefings_seen()`；`start_run("normal", FIXED_SEED)` + `begin_chapter("lan_1_gate")` + `fast_forward()` + `freeze_director()`。
  - 第 1 节断言 6 项反推结果：`damage == 57.0`、`shots == 5.0`、`pierce == 2`、`max_hp == 130.0`、`resource_max == 200.0`、**`interval ∈ [0.175, 0.185)`**（HUD 用 `%.2f`，不落在界面会显示成 "0.18 秒" 的区间就不算复现）、以及**最关键的一条 `|dps() - 1616.4| < 0.1`**（截图写的 1616.4 必须由这套反推**精确**得出）。
  - 第 2a 节（**第二次扫描后新增**）：满构筑下 3 阶段 × 3 难度 × 8 敌人 的 TTK 表，只打印 `%5.2f` 秒数，**不做断言**。
    本节末尾打印两条**现状读数**（源码明确"**这是读数，不是通过项**"）：
    - `满构筑下最慢的一只也只活了 X 秒；弹丸飞行时间就有 0.54 秒`；
    - `→ 几乎所有敌人都倒在第 1 轮齐射，TTK 与血量无关。这就是用户说的『怪出生即死』。`
  - 第 2b 节（**第二次扫描后新增**）：基准构筑下同一张表，构造 `base_table` 字典供三条方向断言使用。
  - 第 3 节的打印格式改成 `起手次数/分钟 / 死了几只`，末尾 `!` 表示"场上还有非本次投放的敌人（该格不可按 6 只读）"；并先跑一遍 `truncated_pressure` 汇总再断言其为空。
  - 第 4 节改用三格对照（`lan_1_gate` 第 0 幕 / `lan_6_heart` 第 0 幕 / `lan_6_heart` 第 5 幕），断言击杀密度随进度上升、且幕内也有节奏。
  - 复杂度：**最高**（900 秒看门狗；`measure_ttk` 144 次 + `measure_enemy_pressure` 72 次 × 30 秒 + `measure_density` 4 格 × 40 秒）。
- **状态与副作用**：
  - **不写 `user://`**（三个 persist 关闭）。**无 PNG**。
  - 输出：大量 `[ttk] …` 表格行与 `TTK-CLEAN: checks=N failures=M`（**这一行在 `if` 之前打印，PASS / FAIL 判定行在其后**）。
  - 退出：`quit(1 if failures > 0 else 0)`（**注意不是 `quit(0 if failures == 0 else 1)` 的写法，但语义相同**）。成功时另打印 `PASS: N ttk checks`。
  - **不释放场景、不停音频**（本文件末尾没有 `audio.shutdown()` / `queue_free()`，与其它套件不同）。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites ttk` → `_initialize` → `run` → `screenshot_build` / `dps` / `measure_ttk` / `measure_enemy_pressure` / `measure_density` / `prepare` / `freeze_director` / `unfreeze_director` / `fast_forward` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/main.gd`（`spawn_enemy` / `aim_override` / `simulate` / `ARENA` / `clear_combat_enemies` / `kills`）、`scripts/systems/stage_director.gd`（`act_index` / `phase` / `event_index` / `spawn_timer` / `next_act`）、`scripts/systems/run_metrics.gd`（`attack_started`）、`scripts/systems/rest_system.gd`、`scripts/actors/player.gd`、`scripts/ui/character_sheet.gd:154`（DPS 口径）。**口径对照**：`tests/difficulty.gd` 用宏观口径（跑满一幕看每秒受伤），本套件用微观口径（一只敌人活多久 / 需要几发）。套件 `ttk`。

---

### 28. `tests/tutorial.gd` — 10 个函数

章节机制说明（新手教程）检查（v0.4.1）。

**背景**：玩家反馈"守护灯玩法看不懂"——灯芯为什么会掉血、次灯怎么点、同伴指令是哪个键、什么时候算赢，
游戏里原本一个字都没说。

这份脚本验证的不只是"弹了个窗"，而是：
① 说明文案里的每条规则都能在数据里对上（数值用该章节的真实值替换，不写死）；
② 提到的按键都真实存在于 `InputMap`（不编造按键）；
③ 第一次进入该类章节会自动弹出，第二次不再打扰；
④ 战斗中按 H、或从暂停菜单，都能随时重看，关掉后原样回到战斗；
⑤ 战斗中的语境提示只出现一次；
⑥ 说明状态写在独立的 `user://tutorial.cfg`，不碰剧情档案与成就。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("tutorial")` → `call_deferred("run")`；挂 **180 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites tutorial`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites tutorial` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `tutorial`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 90 处调用（含循环展开）。
- **执行原理 / 关键分支**：混合数据断言、`InputMap` 断言、`Keymap` 文本断言、界面几何断言、真实输入断言。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites tutorial` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `tutorial`。

#### `func push_intro() -> void`
- **签名**：`func push_intro() -> void`
- **功能与适用状态**：**流程工具函数**。把整段开场（章节卡 → 对话 → 首次机制说明 → 教程页）**一次推到底**，回到战斗。
- **调用方 / 触发入口**：被 `run()` 第 7 节调用 1 次。
- **执行原理 / 关键分支**：最多 10 次 `skip_intro()`；若 `game.ui.help_open()` 则 `game.close_help()`；最后 `game.resume()`。复杂度 O(10)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites tutorial` → `run()` 第 7 节 → `begin_chapter("lan_1_gate")` → `push_intro()`。
- **相关测试 / 调试办法**：与 `step_intro()` 的分工：`push_intro` 是"一次推完"，`step_intro` 是"只推一步"。套件 `tutorial`。

#### `func step_intro() -> void`
- **签名**：`func step_intro() -> void`
- **功能与适用状态**：**流程工具函数**。推进一步开场序列（章节卡 / 对话 / 机制说明），**只推一步**。
- **调用方 / 触发入口**：被 `run()` 第 3、5 节在 `for i in range(8)` 循环里调用（每轮判断 `briefing_open()` 或 `intro_pending()` 决定何时停）。
- **执行原理 / 关键分支**：三分支——`transition_pending()` → `skip_transition()`；`playing_dialogue()` → `skip_dialogue()`；`briefing_open()` → `skip_briefing()`。**不做 `resume()`**（那是调用方的事）。复杂度 O(1)。
- **状态与副作用**：推进一步。
- **调用例子或最短调用链**：`… --suites tutorial` → `run()` 第 3 节 → `step_intro()`。
- **相关测试 / 调试办法**：套件 `tutorial`。

#### `func first_key_event(action: String) -> InputEvent`
- **签名**：`func first_key_event(action: String) -> InputEvent`
- **功能与适用状态**：**工具函数**。把 `InputMap` 里某个动作的第一个键盘事件取出来，用来验证显示文本不是编的。
- **调用方 / 触发入口**：被 `run()` 第 1 节在 `key_rows` 循环里对每条按键条目调用一次。
- **执行原理 / 关键分支**：遍历 `InputMap.action_get_events(action)`，`event is InputEventKey` 即返回；都不匹配返回 `null`。复杂度 O(事件数)。
  - 配套断言：`InputMap.event_is_action(event, action)`——**证明显示出来的键真的能触发对应动作**。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites tutorial` → `run()` 第 1 节 → `first_key_event("dash")`。
- **相关测试 / 调试办法**：配合 `scripts/systems/keymap_text.gd::label_for` 使用。套件 `tutorial`。

#### `func collect_text(node: Node) -> String`
- **签名**：`func collect_text(node: Node) -> String`
- **功能与适用状态**：**工具函数**。递归收集某个容器下所有 `Label` 与 `Button` 的文本（教程页是嵌套的 `VBox` / `HBox` / `PanelContainer`）。
- **调用方 / 触发入口**：被 `run()` 第 7 节调用 5 次（教程页按键速查、全部、首页、设置、暂停菜单）。
- **执行原理 / 关键分支**：遍历 `all_text_controls(node)`，把每个的 `text` 拼上 `"\n"`。复杂度 O(文本控件数)。
  - **为什么同时收 `Button`**：面板里的"入口"是 `Button` 而不是 `Label`，两类都要收（`Button` 也有 `text` 属性）。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites tutorial` → `run()` 第 7 节 → `collect_text(layer.list)` → `check(keys_text.contains(Keymap.label_for("dash")), ...)`。
- **相关测试 / 调试办法**：套件 `tutorial`。

#### `func all_text_controls(node: Node) -> Array`
- **签名**：`func all_text_controls(node: Node) -> Array`
- **功能与适用状态**：**递归工具函数**。递归收集子树里所有 `Label` 与 `Button`。
- **调用方 / 触发入口**：只被 `collect_text()` 调用。
- **执行原理 / 关键分支**：对每个 child：`child is Label or child is Button` 则 `append`；再无条件 `append_array(all_text_controls(child))`。**完整递归**。复杂度 O(节点数)。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites tutorial` → `collect_text(layer.list)` → `all_text_controls(node)`。
- **相关测试 / 调试办法**：对比 `all_labels()`（只收 `Label`）。套件 `tutorial`。

#### `func all_labels(node: Node) -> Array`
- **签名**：`func all_labels(node: Node) -> Array`
- **功能与适用状态**：**递归工具函数**。递归收集子树里所有 `Label`（不含 `Button`）。
- **调用方 / 触发入口**：被 `run()` 第 7 节调用 1 次（量教程页正文字号）。
- **执行原理 / 关键分支**：同 `all_text_controls`，判据换成 `child is Label`。复杂度 O(节点数)。
  - 用途：`for label in all_labels(layer.list): counted += 1; if label.get_theme_font_size("font_size") < 15: small_fonts += 1`——断言 `small_fonts == 0`（1024×640 下约为 0.8 倍仍可读）。
- **状态与副作用**：只读。
- **调用例子或最短调用链**：`… --suites tutorial` → `run()` 第 7 节 → `all_labels(layer.list)`。
- **相关测试 / 调试办法**：套件 `tutorial`。

#### `func scan_hardcoded_keys() -> Array`
- **签名**：`func scan_hardcoded_keys() -> Array`
- **功能与适用状态**：**静态扫描函数**。扫描界面源码里"像是写死的键位提示"的字面量。
- **调用方 / 触发入口**：被 `run()` 第 7 节调用 1 次。
- **执行原理 / 关键分支**：
  - `patterns` 是一组**刻意保守**的形态：`"Q `、`"R `、`"F `、`"E `、`"G `、`"Z `、`"X `、`"C `、`"M `、`"Tab `、`"Esc `、`"WASD`、`"空格`、`空格 /`、`"F12`——只抓"冒号 / 空格开头的单字母键 + 中文动作词"这类形态，**不抓普通文本，避免误报**。
  - `files` 列出 9 个界面源码：`main.gd`、`game_ui.gd`、`hud_layer.gd`、`dialogue_layer.gd`、`character_sheet.gd`、`briefing_layer.gd`、`help_layer.gd`、`chapter_map.gd`、`achievement_page.gd`。
  - 对每个文件逐行：跳过 `#` / `##` 开头的行；含任一 pattern 则记 `"<文件名>:<行号> <前 60 字>"` 并 `break`（每行只记一次）。
  - **例外**（源码注释明说）：`keymap_text.gd` 自己（它就是键名表）不在 `files` 里。
  - **为什么扫源码而不是扫运行结果**：写死的键位只在"改过键之后"才暴露，**而那时已经晚了**。这条扫描是"集中同步校验"的机器化版本。
  - 复杂度 O(9 文件 × 行数 × 16 模式)。
- **状态与副作用**：只读源码文件。
- **调用例子或最短调用链**：`… --suites tutorial` → `run()` 第 7 节 → `scan_hardcoded_keys()` → `check(hardcoded.is_empty(), ...)`。
- **相关测试 / 调试办法**：被扫源码见上；键位文本的唯一合法来源 `scripts/systems/keymap_text.gd`。对应事故 **BAL-018**（`slot_keys` 声明了但从未被读取，三处各自把 `"Z"` / `"X"` 写死）。套件 `tutorial`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。7 个小节：① 说明数据与代码一致性；② 第一次进守灯章：进场前自动说明；③ 第二次进守灯章：不打扰；④ H 键 / 暂停菜单随时重看；⑤ 战斗中的语境提示只出现一次；⑥ 存档隔离；⑦ 教程页（v0.6.0）：入口 / 冻结 / 版式 / 重看。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `archive.persist = false`；`achievements.persist = false`；`game.tutorial.forget_all()`；`game.tutorial.persist = true`（**本套件是少数会真的把 `tutorial.cfg` 写到沙盒里**的）。
  - 第 1 节**按键表口径的关键变化（v0.6.0）**：按键条目只声明 `action` id，显示出来的键位必须真的来自 `InputMap`；`Keymap` = `preload("res://scripts/systems/keymap_text.gd")`。
    - 源码注释说明为何删掉了旧的"字面量 → 动作"对照表：「那张表本身就是『说明可能与配置不同步』的来源」，改成断言更强的一件事：**表里显示出来的每一个键，都真的能触发它对应的动作**。
  - 第 2 节断"说明用到了本章的真实值"：`joined.contains("钟芯")`（本章真实灯芯名）、`contains("150")`（真实灯芯生命）、`contains("105")`（真实时长）、`contains("G")`（同伴指令按键）、`contains("近战")`、**`not joined.contains("{")`**（没有残留未替换的占位符）。
  - 第 5 节用 `game.lamp_chain.tick(0.05, game)` + `game.damage_beacon(0.5)` 触发语境提示，断言"只出现一次"。
  - 第 7 节量教程页版式：面板不出 1280×800；`≥640×480`；`all_labels` 里没有 <15 号字；分类筛选切到"按键速查"后必须出现 `Keymap.label_for("dash")` 与 `Keymap.label_for("help")`。
  - 第 7 节还断言首页的教程入口必须是**滚动区第一个**（"首页右栏可滚动，排在后面等于要滚才看得到"），以及设置 / 暂停菜单各有一个入口。
  - 复杂度：高（180 秒看门狗）。
- **状态与副作用**：
  - **写 `user://tutorial.cfg`（沙盒 `user://` 内）**——并断言 `game.tutorial.path != game.archive.save_path` 与 `!= game.achievements.save_path`（"说明状态与剧情档案 / 成就档案是两个文件"）。
  - 第 6 节断言 `persist = false` 时只在内存里记录（`mark_seen("测试键")` 后 `seen.size()` 加一但**不落盘**）。
  - **无 PNG**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `TUTORIAL-CLEAN: checks=N failures=M`。
  - 退出前 `game.ui.dialogue_layer.cancel()` → `queue_free()` → `await process_frame` → `await create_timer(0.4).timeout`。**注意：本套件没有 `audio.shutdown()`。**
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites tutorial` → `_initialize` → `run` → `push_intro` / `step_intro` / `first_key_event` / `collect_text` / `all_text_controls` / `all_labels` / `scan_hardcoded_keys` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/tutorial_tracker.gd`（`forget_all` / `mark_seen` / `has_seen` / `seen` / `persist` / `path`）、`scripts/systems/keymap_text.gd`（`label_for`）、`scripts/ui/help_layer.gd`（`sections` / `select_section` / `list`）、`scripts/ui/briefing_layer.gd`、`scripts/main.gd`（`data.briefings` / `data.tutorial` / `briefing_texts` / `briefing_card_hint` / `show_chapter_briefing` / `show_help` / `close_help` / `show_codex` / `validate_tutorial_keys` / `guard_label` / `damage_beacon` / `ally_order`）、`res://data/briefings.json`、`res://data/tutorial.json`。对应事故 **BAL-018**。套件 `tutorial`；截图产物见 `tests/v060_shots.gd`（`help-*-v0.6.0.png`）。

---

### 29. `tests/v040.gd` — 4 个函数

v0.4.0 机制专项：角色资源循环、主动道具、地图主题、出怪组合与压力、Boss 阶段、
弹丸寿命、受伤减速与"无预警即死"防线、Tab 数值增量。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("v040")` → `call_deferred("run")`；挂 **240 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites v040`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites v040` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `v040`（DEFAULT）。

#### `func advance(seconds: float) -> void`
- **签名**：`func advance(seconds: float) -> void`
- **功能与适用状态**：**模拟工具函数**。按 30Hz 推进真实模拟，同时自动处理升级 / 遗物面板；返回是否一直在 `playing`。
- **调用方 / 触发入口**：被 `run()` 第 6 节调用约 6 次（每次 0.5 秒）。
- **执行原理 / 关键分支**：循环 `int(seconds * 30.0)` 次：`upgrade` → `choose_upgrade(0)`；`relic` → `decline_relic()`；`state != "playing"` 即 **`return`**（不推进）；否则 `simulate(1.0 / 30.0)`。
  - 与 `tests/field.gd::advance` 同构，**同样不处理 `rest`**。**返回值是 `void`，但注释说"返回是否一直在 playing"——注释与实现不符**（实现里只用 `return` 提前退出，没有返回布尔）。
  - 复杂度 O(秒数 × 30)。
- **状态与副作用**：推进模拟与面板状态。
- **调用例子或最短调用链**：`… --suites v040` → `run()` 第 6 节 → `advance(0.5)`。
- **相关测试 / 调试办法**：套件 `v040`。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 70 处调用（含循环展开）。
- **执行原理 / 关键分支**：混合数值断言、结构断言、字符串来源断言。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites v040` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `v040`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。12 个小节：① 数据完整性；② 三位主角的资源循环：积攒 → 消耗 → 归零；③ 主动道具：寒冰剑清弹与冰缓；④ 延时炸弹的投掷 / 倒计时 / 提前引爆 / 清理；④b 场上道具上限（**BAL-015**）；④c 键位文本不写死（**BAL-018** 的 `slot_keys`）；⑤ 弹丸寿命；⑥ 地图主题；⑦ 出怪组合与压力；⑧ Boss 阶段；⑨ 受伤减速与逃生窗口；⑩ Tab 数值与升级增量；⑪ 成就：新事件真实触发；⑫ 暂停 / 剧情冻结与清理。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `set_physics_process(false)` + `await process_frame`；`archive` / `achievements` persist 关闭；`mark_briefings_seen()`。
  - **第 4b 节（BAL-015 回归）**：事故是 `MAX_PENDING := 8` 写在 `item_system.gd` 里但**从未被引用**，于是 `pending` / `actives` 事实上无上限。
    - 注释原文：「声明了却没生效的护栏，和没有护栏一样——但它会让人以为已经有护栏。」
    - 断言：连续使用只成功 `cap` 次；`pending_count() == cap`；**超出上限的 3 次都被 `cap_blocked` 记下来**（不是静默丢弃）；**被拒绝时不写冷却**（"否则玩家为一次没有发生的效果付出代价"）；**满员时"提前引爆"仍须允许**（它是**减少**占用，不是增加——护栏放在引爆分支**之后**就是为了这个）。
  - **第 4c 节（BAL-018 回归）**：事故是 `data/items.json` 声明了 `slot_keys: ["item_1","item_2"]` 但这个字段**从未被读取**，而三处（`item_system.status_text`、`character_sheet`、拾取提示）各自把 `"Z"`/`"X"` 写死。玩家一旦改键，三处同时说谎。
    - **决定性的一条**：`InputMap.action_erase_events("item_1")` → 绑到 `KEY_K` → 断言 `label_k != label_z` **且 `status_text()` 含 `label_k`**、**不含 `label_z`**。
    - 注释说明：「上面那条断言在『硬编码的值恰好等于真实键名』时**会假过**——只有真的改一次键，才能把『读 `InputMap`』和『写死』区分开。」
    - 之后**还原 `InputMap`**（`saved` 事件逐个加回）并断言还原成功。
  - 第 9 节算**逃生窗口**：`escape_distance = player.speed × player.slow_factor × player.slow_duration` 必须 > 130.0（最大预警半径），否则就是"无预警即死"。
  - 第 10 节用 `Sheet.sheet_text(game)` / `Sheet.upgrade_preview(game, offer)` 断言 Tab 面板与升级增量。
  - 复杂度：高（240 秒看门狗）。
- **状态与副作用**：
  - 写 `user://test-v040-achievements.cfg`（`local.persist = false`，实际不落盘）。
  - **无 PNG**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `V040-CLEAN: checks=N failures=M`。
  - 退出前 `game.audio.shutdown()` + `queue_free()`。
  - **改全局 `InputMap`（`item_1`），末尾必须还原**——这是本套件的一个真实副作用。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites v040` → `_initialize` → `run` → `advance` / `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/systems/item_system.gd`（`use` / `use_slot` / `ready` / `owns` / `status_text` / `pending` / `actives` / `cooldowns` / `cooldown_left` / `clear` / `pending_count` / `count_owned` / `cap_blocked` / `MAX_ACTIVE_ITEMS` / `slot_actions`）、`scripts/systems/kits/*.gd`（`kit` / `value` / `resource_max` / `tick` / `mark_count` / `params`）、`scripts/systems/map_theme.gd`（`mechanic` / `uses_inertia` / `status_text` / `phase` / `zones` / `speed_multiplier` / `push_vector` / `active` / `clear` / `setup`）、`scripts/systems/spawn_director.gd`（`choose_kind` / `combos_available` / `apply_elite_aura` / `position_for`）、`scripts/ui/character_sheet.gd`（`sheet_text` / `upgrade_preview`）、`scripts/systems/achievement_system.gd`、`scripts/main.gd`（`use_skill` / `use_slot` / `setup_map_theme` / `apply_map_to_player` / `pressure_index` / `apply_character_upgrade` / `kit_text`）、`res://data/items.json` / `maps.json` / `spawns.json` / `characters.json` / `upgrades.json`。对应事故 BAL-015 / BAL-018。套件 `v040`。

---

### 30. `tests/v041_shots.gd` — 5 个函数

v0.5.0 验收截图：真实渲染后保存到 `docs/`，用于人工查看新对话层、机制说明、幕间休整与章节图往返。
只驱动公开接口，不修改数据；固定构图，**不作为随机试玩证据**。

用法（源码注释给出）：`python3 tools/test_isolated.py --suites v041_shots --keep`（必须隔离，且需要真实渲染）。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("v041_shots")` → `call_deferred("run")`。无看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites v041_shots`（在 `RENDER_SUITES` 里）。
- **执行原理 / 关键分支**：沙盒判定。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites v041_shots --keep` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `v041_shots`（RENDER）。

#### `func snapshot(path: String) -> void`
- **签名**：`func snapshot(path: String) -> void`（协程）
- **功能与适用状态**：**截图工具函数**。与其他截图函数同构，但**没有 `vision.refresh(game)`**（`capture` / `theme_shots` 有），因为它拍的是界面层而不是战场。
- **调用方 / 触发入口**：被 `run()` 调用 6 次。
- **执行原理 / 关键分支**：`ui.refresh` → `view.queue_redraw` → 两帧 → `frame_post_draw` → `save_png` → 打印 `[shots] <path>`。复杂度 O(1)。
- **状态与副作用**：生成 PNG 到 `res://docs/`（沙盒内），由 `run_suite()` 按 mtime 差分回写仓库。
- **调用例子或最短调用链**：`… --suites v041_shots` → `run` → `snapshot("res://docs/dialogue-portrait-v0.4.1.png")`。
- **相关测试 / 调试办法**：产物 6 张：`dialogue-portrait-v0.4.1.png` / `dialogue-narration-v0.4.1.png` / `briefing-defend-v0.4.1.png` / `act-hud-v0.4.1.png` / `rest-panel-v0.4.1.png` / `ending-chapter-map-v0.4.1.png` / `ending-returned-v0.4.1.png`（共 7 处调用点，其中一处是第 5 节的连续两张）。套件 `v041_shots`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。开场序列一次推到底。
- **调用方 / 触发入口**：在 `tests/v041_shots.gd` 内**无调用方**（定义后未被使用）。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：无（未被调用）。
- **相关测试 / 调试办法**：如需清理可直接删除；删除前用 `rg -n "fast_forward" tests/v041_shots.gd` 确认。套件 `v041_shots`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。5 个小节：① 对话层（角色说话 + 立绘 + 说话人信息层）；② 守灯机制说明（首次进场自动弹出）；③ 战斗 HUD（幕信息 + 机制行 + 灯链状态）；④ 幕间休整：三选一；⑤ 从结局页打开章节图后返回（**旧版在这里卡成空白页**）。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `set_physics_process(false)` + `await process_frame`；`archive` / `achievements` persist 关闭；`tutorial.forget_all()`；`tutorial.persist = false`。
  - 第 1 节**刻意停在第一行**（弥说话）拍立绘版式——注释说明："推进到最后一行会拍到旁白，拍不到立绘。"
  - 第 4 节与第 5 节用 `game.director.act_elapsed = 99999.0` / `kills = 999` / `chronicle_tick()` 触发休整面板。
  - 第 5 节用固定抉择链走到结局，再 `show_ending` → `show_map` → `snapshot` → `close_map` → `check_noop(state == "ending")` → `snapshot`（**这两张对照图就是"旧版卡成空白页"的回归证据**）。
  - **不做断言**，只用 `check_noop` 打印状态异常。
  - 复杂度 O(7 张图)。
- **状态与副作用**：
  - **不写 `user://`**（三个 persist 关闭）。**生成 7 张 PNG**。
  - 退出：无条件 `quit(0)`；打印 `PASS: captured v0.4.1 interface screenshots`。
  - 退出前 `game.ui.dialogue_layer.cancel()` → `game.queue_free()` → `await process_frame` → `await create_timer(0.3).timeout`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites v041_shots --keep` → `_initialize` → `run` → `snapshot` / `check_noop`。
- **相关测试 / 调试办法**：被拍源码 `scripts/ui/dialogue_layer.gd`、`scripts/ui/briefing_layer.gd`、`scripts/ui/hud_layer.gd`、`scripts/ui/chapter_map.gd`、`scripts/main.gd`。同一缺陷的**自动断言**在 `tests/overlay.gd`。套件 `v041_shots`。

#### `func check_noop(condition: bool, label: String) -> void`
- **签名**：`func check_noop(condition: bool, label: String) -> void`
- **功能与适用状态**：**状态打印函数（不是断言）**。截图脚本不做断言，但要保证流程状态正确：这里只打印，避免把截图脚本变成测试。
- **调用方 / 触发入口**：被 `run()` 调用 2 次（`check_noop(game.ui.briefing_open(), "说明已弹出")`、`check_noop(game.state == "ending", "返回结局页")`）。
- **执行原理 / 关键分支**：`if not condition: print("[shots] 状态异常：" + label)`。**没有 `failures` 计数、不影响退出码**。复杂度 O(1)。
- **状态与副作用**：只 `print`。
- **调用例子或最短调用链**：`… --suites v041_shots` → `run` → `check_noop(..., "返回结局页")`。
- **相关测试 / 调试办法**：名字里的 `noop` 就是"空操作"之意——**它不是 `check`**，读日志时不要把它当成断言。套件 `v041_shots`。

---

### 31. `tests/v060_shots.gd` — 4 个函数

v0.6.0 验收截图：真实渲染后保存到 `docs/`。拍的是**本轮新增或改动过的界面**：
教程页（含 1024×640 变窄窗口）、祭坛、护佑链、灯链共鸣、以及战斗 HUD 上新增的涌潮 / 恢复预算行。
只驱动公开接口，不修改数据；固定构图，**不作为随机试玩证据**。

用法（源码注释给出）：`python3 tools/test_isolated.py --suites v060_shots --keep`（必须隔离，且需要真实渲染）。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("v060_shots")` → `call_deferred("run")`。无看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites v060_shots`（在 `RENDER_SUITES` 里）。
- **执行原理 / 关键分支**：沙盒判定。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites v060_shots --keep` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `v060_shots`（RENDER）。

#### `func snapshot(path: String) -> void`
- **签名**：`func snapshot(path: String) -> void`（协程）
- **功能与适用状态**：**截图工具函数**。与其它截图函数**不同的一点**：它在拍之前把"这一刻的界面不变量"打印出来。
- **调用方 / 触发入口**：被 `run()` 调用 8 次。
- **执行原理 / 关键分支**：
  - 先打印 `[shots] <文件名> state=<state> hud_visible=<bool> panel_visible=<bool>`，**再**等两帧 + `frame_post_draw` + `save_png` + 打印路径。
  - **为什么先打印**（源码注释）：v0.6.0 的一次截图里首页背景上**透出了战斗 HUD 的文字**，靠打印才分清是"HUD 真的没隐藏"还是"抓住了上一帧的画面"。**截图是给人看的，但断言是给机器看的。**
  - 复杂度 O(1)。
- **状态与副作用**：生成 PNG 到 `res://docs/`（沙盒内），由 mtime 差分回写仓库。
- **调用例子或最短调用链**：`… --suites v060_shots` → `run` → `snapshot("res://docs/help-menu-v0.6.0.png")`。
- **相关测试 / 调试办法**：套件 `v060_shots`。

#### `func fast_forward() -> void`
- **签名**：`func fast_forward() -> void`
- **功能与适用状态**：**工具函数**。开场序列一次推到底。
- **调用方 / 触发入口**：被 `run()` 调用 4 次（第 3、4、5 节各一次）。
- **执行原理 / 关键分支**：最多 8 次 `skip_intro()`；`resume()`。复杂度 O(8)。
- **状态与副作用**：推进 `game.state`。
- **调用例子或最短调用链**：`… --suites v060_shots` → `run()` 第 3 节 → `begin_chapter("lan_4_alone")` → `fast_forward()`。
- **相关测试 / 调试办法**：套件 `v060_shots`。

#### `func run() -> void`
- **签名**：`func run() -> void`（协程）
- **功能与适用状态**：**套件主流程**。6 个小节：① 教程页（1280×800，5 张分节图）；② 变窄窗口下的可读性（1024×640）；③ 祭坛（风险换收益，2 张：充能中 / 已熄灭）；④ 祭司护佑（护佑链）；⑤ 灯链共鸣 + HUD 新行；⑥ 更新说明（v0.6.0）。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `set_physics_process(false)` + `await process_frame`；`archive` / `achievements` / `tutorial` persist 关闭；`tutorial.forget_all()`。
  - **`game.start_run("normal", FIXED_SEED)`**（`FIXED_SEED = 20261006`，**种子走参数**，BAL-016）。
  - 第 1 节按 `layer.sections[i].id` 逐个切换分类：`fields` / `characters` / `difficulties` / `failures`，每张前 `await create_timer(0.3).timeout`。
  - 第 2 节记录原窗口尺寸，缩到 1024×640，拍完**恢复**（`DisplayServer.window_set_size(window)`）。
    - 说明：画布用 `canvas_items` 拉伸，窗口变窄时逻辑画布仍是 1280×800 并整体缩放 0.8；**这张图是给人工确认"缩小后还读得清"用的**。
  - 第 3 节手工驱动祭坛：`game.player.position = game.altar.position` → `altar.tick(0.1, game)` → `altar.progress = 0.45` → `emit_timer = 0.0` → `tick` → `simulate(0.05)`；再 `progress = 0.999` → `tick(0.5)` 拍"已熄灭"。
  - 第 5 节手工把全部次灯设为 `State.LIT` 并 `game._update_resonance()`，再把 `recovery.spent` 设为 `capacity * 0.9`、`act_elapsed = 17.0` 以显示涌潮 / 预算行。
  - 第 6 节用 `game.ui.display(...)` / `game.ui.label(...)` / `game.ui.button(...)` 手工拼出更新说明页。
  - **不做断言**（无 `check()` 函数）。
  - 复杂度 O(8 张图)。
- **状态与副作用**：
  - **不写 `user://`**（三个 persist 关闭）。**生成 8 张 PNG**：`help-menu-v0.6.0.png` / `help-keys-v0.6.0.png` / `help-fields-v0.6.0.png` / `help-characters-v0.6.0.png` / `help-difficulties-v0.6.0.png` / `help-failures-v0.6.0.png` / `help-1024x640-v0.6.0.png` / `altar-charging-v0.6.0.png` / `altar-spent-v0.6.0.png` / `ward-links-v0.6.0.png` / `resonance-hud-v0.6.0.png` / `update-v0.6.0.png`。
    - 这批名字**全部登记在** `tools/test_isolated.py` 的 `--capture` 末尾白名单里。
  - 退出：无条件 `quit(0)`；打印 `[shots] v0.6.0 截图完成`。
  - 退出前 `game.ui.dialogue_layer.cancel()` → `game.queue_free()` → `await process_frame` → `await create_timer(0.5).timeout`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites v060_shots --keep` → `_initialize` → `run` → `fast_forward` / `snapshot`。
- **相关测试 / 调试办法**：被拍源码 `scripts/ui/help_layer.gd`、`scripts/systems/altar.gd`、`scripts/systems/ward.gd`、`scripts/systems/lamp_chain.gd`、`scripts/ui/hud_layer.gd`、`scripts/main.gd`（`_update_resonance` / `recovery` / `setup_map_theme`）。对应教程页的自动断言在 `tests/tutorial.gd` 第 7 节；祭坛 / 护佑 / 共鸣的断言在 `tests/difficulty.gd` 第 7 / 8 / 9 节。套件 `v060_shots`。

---

### 32. `tests/warnings.gd` — 3 个函数

预警字段生命周期回归（**玩家可见 bug：左上角红圈**）。

**事故**：`charger` / `caster` / `sentinel` 的预警结束后只清 `warning_line`，
留下 `warning_radius`（250/300/500）与默认 `warning_position`(0,0)；
`ArenaView` 把 (0,0) 当圆心画圆形预警 → **左上角出现红圈**；炼狱方位提示也会指向幽灵方向。

本套件对每个使用预警的敌人跑完整的"出现 → 解析"周期，断言字段全部归零，
并验证渲染 / 提示层的谓词在**残留数据**下也不会画出来。

#### `func _initialize() -> void`
- **签名**：`func _initialize() -> void`
- **功能与适用状态**：套件入口。`require_sandbox("warnings")` → `call_deferred("run")`；挂 **180 秒**看门狗。
- **调用方 / 触发入口**：引擎回调。`python3 tools/test_isolated.py --suites warnings`。
- **执行原理 / 关键分支**：沙盒判定 + 超时保护。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites warnings` → `_initialize` → `run`。
- **相关测试 / 调试办法**：套件 `warnings`（DEFAULT）。

#### `func check(condition: bool, message: String) -> void`
- **签名**：`func check(condition: bool, message: String) -> void`
- **功能与适用状态**：断言原语。
- **调用方 / 触发入口**：被 `run()` 约 50 处调用。
- **执行原理 / 关键分支**：混合字段断言（`warning_radius == 0.0`、`warning_position == Vector2.ZERO`）、谓词断言（`has_line_warning()` / `has_area_warning()` / `has_summon_warning()` / `has_ring_warning()`）、枚举断言、以及一段 30 秒压力模拟。失败不中断。
- **状态与副作用**：无。
- **调用例子或最短调用链**：`… --suites warnings` → `run` → `check`。
- **相关测试 / 调试办法**：套件 `warnings`。

#### `func run() -> void`
- **签名**：`func run() -> void`
- **功能与适用状态**：**套件主流程**。6 个小节：① 出生即无预警；② 冲锋兵：锁线 → 冲锋，冲锋期间不能留下圆形预警；③ 咒师 / 哨戒：解析后字段归零；④ 区域预警的完整周期（重卫 / 祭司 / 自爆兽 / 守卫）；④b Telegraph 词汇：预警类型必须与后续招式逐格一致；⑤ 残留数据也画不出来（渲染 + 炼狱方位提示）；⑥ 状态机压力：连续 60 秒不出现幽灵预警。
- **调用方 / 触发入口**：`_initialize()` 的 `call_deferred("run")`。
- **执行原理 / 关键分支**：
  - `set_physics_process(false)` + `await process_frame`；`archive` / `achievements` persist 关闭；`mark_briefings_seen()`。
  - 第 1 节遍历 8 种敌人断"出生时没有预警"且"初始预警字段为零值"。
  - **第 4 节的一条重要修正**（源码长注释）：召唤是**召唤预警**，不是落点圈——产物走 `spawn_enemy` 的安全出生距离（竞技场边缘），自己脚下不会结算任何伤害。
    - 断言因此是 `summoner.has_summon_warning()` **且 `not summoner.has_area_warning()`**。
    - 注释指出：**旧断言用 `has_area_warning()` 作探针，把"圆内会受伤"这个错误承诺固化了下来。**
  - **第 4b 节是另一条回归**：预警原按 `pattern % 2` 判定，结算却按 `stage` 再分 `%2` / `%3`，**两套判据不一致**。后果是第 3 阶段的环射拿到玩家位置上的**落点圈**（承诺一个不存在的受击区），第 2 阶段的召唤也拿到与召唤无关的圈。注释：「**预警在说谎，比没有预警更糟。**」
    - 用 `expect` 字典逐格断言 `boss.next_attack_kind()`：`"1/0"`→`area`、`"1/1"`→`ring`、`"2/0"`→`area`、`"2/1"`→`ring`、`"2/2"`→`summon`、`"3/0"`→`ring`、`"3/1"`→`ring`。
    - 端到端：把 Boss 推到第 3 阶段（`hp = max_hp * 0.2`，因为它 `tick(0.01)` 会 `enter_stage(3)` 并把 `attack_timer` 重置成 1.0，所以之后要再 `attack_timer = 0` 然后 `tick(0.01)`），断 `has_ring_warning()` 且 `not has_area_warning()`。
  - 第 5 节**人为构造旧版本的残留状态**（`ghost.warning_line = false` / `warning_radius = 250.0` / `warning_position = Vector2.ZERO`——"这正是 v0.3.0 冲锋兵冲锋时的字段组合"），断言渲染谓词与 `game.vision.hint.collect(...)` 都不会为它生成标记；同时用一只正常 `archer` 做对照，证明**谓词不是一刀切禁用**。
  - 第 6 节压力模拟：`game.rng.seed = 20260928`、6 种敌人 × 2 只、1800 步（30fps 下 60 秒），统计 `phase == "approach"` 却仍带预警字段的次数，断言为 0。
  - 复杂度：中等（180 秒看门狗）。
- **状态与副作用**：
  - **不写 `user://`**（两个 persist 关闭）。**无 PNG**。
  - 失败：`quit(1)`；成功 `quit(0)`；并打印 `WARNINGS-CLEAN: checks=N failures=M`。
  - 退出前 `game.audio.shutdown()` + `queue_free()`。
- **调用例子或最短调用链**：`python3 tools/test_isolated.py --suites warnings` → `_initialize` → `run` → `check`。
- **相关测试 / 调试办法**：被测试源码 `scripts/actors/enemies/*.gd`（`has_line_warning` / `has_area_warning` / `has_summon_warning` / `has_ring_warning` / `warning_radius` / `warning_position` / `warning_line` / `next_attack_kind` / `enter_stage` / `stage` / `pattern` / `phase`）、`scripts/systems/arena_view.gd`（预警渲染）、`scripts/systems/threat_hint.gd`（`collect`）、`scripts/systems/vision_system.gd`。对应的**像素级回归**在 `tests/shots.gd`（`warning-lifecycle-v0.3.1.png` 的"左上角没有残留的幽灵预警圆环"）。套件 `warnings`。

---

## 五、未覆盖名单

**空。**

`rg -c '^\s*(static\s+)?func ' tests/*.gd` 在**第二次扫描**（2026-09-29 15:46 CST）时合计 **226**，本卷逐条收录 **226** 条：

| 文件 | 本卷条数 | `rg` 实测 | 一致 |
|------|---------:|----------:|:----:|
| `tests/achievements.gd` | 9 | 9 | ✓ |
| `tests/acts.gd` | 11 | 11 | ✓ |
| `tests/art_ground.gd` | 8 | 8 | ✓ |
| `tests/capture.gd` | 5 | 5 | ✓ |
| `tests/debug.gd` | 5 | 5 | ✓ |
| `tests/dialogue_ui.gd` | 9 | 9 | ✓ |
| `tests/difficulty.gd` | 12 | 12 | ✓ |
| `tests/expansion.gd` | 5 | 5 | ✓ |
| `tests/field.gd` | 8 | 8 | ✓ |
| `tests/isolate_guard.gd` | 3 | 3 | ✓ |
| `tests/metrics.gd` | 5 | 5 | ✓ |
| `tests/metrics_probe.gd` | 9 | 9 | ✓ |
| `tests/overlay.gd` | 12 | 12 | ✓ |
| `tests/pacing.gd` | 14 | 14 | ✓ |
| `tests/perf_probe.gd` | 6 | 6 | ✓ |
| `tests/quit_smoke.gd` | 2 | 2 | ✓ |
| `tests/repro.gd` | 7 | 7 | ✓ |
| `tests/repro_rest.gd` | 10 | 10 | ✓ |
| `tests/runtime.gd` | 7 | 7 | ✓ |
| `tests/runtime_freeze.gd` | 6 | 6 | ✓ |
| `tests/sandbox_guard.gd` | 4 | 4 | ✓ |
| `tests/shots.gd` | 7 | 7 | ✓ |
| `tests/smoke.gd` | 4 | 4 | ✓ |
| `tests/state_vocab.gd` | 5 | 5 | ✓ |
| `tests/story.gd` | 10 | 10 | ✓ |
| `tests/theme_shots.gd` | 3 | 3 | ✓ |
| `tests/ttk.gd` | 14 | 14 | ✓（**任务书给定 11；第一次扫描 12，第二次 14**） |
| `tests/tutorial.gd` | 10 | 10 | ✓ |
| `tests/v040.gd` | 4 | 4 | ✓ |
| `tests/v041_shots.gd` | 5 | 5 | ✓ |
| `tests/v060_shots.gd` | 4 | 4 | ✓ |
| `tests/warnings.gd` | 3 | 3 | ✓ |
| **合计** | **226** | **226** | **✓** |

### 发现的不一致（共 5 项）

1. **函数总数任务书给定 223，两次实测都不等于 223**：
   - 第一次扫描（15:37）实测 **224**，差额来自 `tests/ttk.gd`（任务书 11 / 实测 12）；
   - 第二次扫描（15:46）实测 **226**，差额仍全部来自 `tests/ttk.gd`（14 个）。
   - 其余 31 个文件的函数集合两轮完全一致（`file::func` 粒度差分：新增 2、删除 0，均在 `ttk.gd`）。
   - 新增的两条是 `settle_transient()` 与 `baseline_build()`，原因见下方第 5 项。
2. **`git status --porcelain -- tests tools` 未能跑成**：本机 git CLI 因 Xcode 许可协议未同意而拒绝执行（退出码 69）。HEAD 改为直接读 worktree gitdir 元数据取得（`97e44c06ec3446bdd2c8a6427b9c99769a3a3488`，与模板给出的 `97e44c0` 一致）；「并发修改」一栏沿用任务书口径，未由 git 二次证实。第二次扫描时 HEAD 仍为 `97e44c0`。
3. **`tests/difficulty.gd` 的「新增 `settle_transient()`」在本卷首次扫描前就已存在**：该文件两轮读取内容一致（两次都是 833 行 / 12 个函数，`TERMINAL_STATES` 都含 `"help"`），因此第一版就已收录，**不构成漏项**。任务书提到的「约 111 行改动」是相对 HEAD 的未提交改动，其中包含的变更在本卷扫描时已经落盘。
4. **两处源码注释与实现不符**（不影响运行，仅记录）：
   - `tests/v040.gd::advance()` 的注释写"返回是否一直在 playing"，但签名是 `-> void`，实现里只用 `return` 提前退出，没有返回值。
   - `tests/repro_rest.gd::snapshot()` 的注释写"**不回写仓库**——这个脚本是诊断用的，不是交付物"，但 `repro_rest` **在 `RENDER_SUITES` 里**，`tools/test_isolated.py::run_suite()` 会按 mtime 差分把它的 PNG 回写仓库。`tests/repro.gd::snapshot()` 有同样的问题（只在注释里提到"回写"与否）。
5. **一个恒真断言**：`tests/field.gd::run()` 第 13 节的 `check(str(run_a) != str(run_c) or true, "不同种子允许不同结果（只用于说明随机来源）")` —— `or true` 使它永远通过，不构成有效断言（源码消息已自述"只用于说明随机来源"）。

### 本卷的三条阅读提示

1. **断言条数不是永久数字**。`tests/ttk.gd`、`tests/difficulty.gd` 与 `tests/metrics.gd` 正被并发修改，且多个套件的断言数随数据文件（`story_*.json` / `levels.json` / `arena_view.gd` 的字面量条数）变化。**请以实际运行输出为准**（`XXX-CLEAN: checks=N failures=M`）。
   - `tests/ttk.gd` 在本卷两轮扫描之间就新增了 2 个函数并重写了 3 个（`measure_ttk` 加参数、`measure_enemy_pressure` / `measure_density` / `run` 改口径），**其断言总数也随之变了**。
2. **「机器人跑测」不等于「真人试玩」**。`tests/difficulty.gd`、`tests/pacing.gd`、`tests/ttk.gd`、`tests/metrics_probe.gd` 都明确声明：它们测的是**机制是否接通、趋势是否存在**，不是手感、胜率或死亡率。
3. **`--capture` 的仓库副作用**。带 `--capture` 时 `RENDER_SUITES` 里的套件产出的 PNG 会被**回写真实仓库**（按 mtime 判定归属）。想只跑套件不脏仓库，就别带 `--capture`。
