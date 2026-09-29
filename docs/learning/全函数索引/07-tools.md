> 本卷扫描时间：2026-09-29 15:37 CST ｜ 工作树 HEAD：97e44c0 ｜ 分支：feature/v0.6.0-difficulty-depth
> 未提交变动：tools/test_isolated.py 正被并发修改；本索引以最后扫描的工作树版本为准。
> v0.6.0 仍在开发中；参数与行为请以 `--help` 与源码为准。

# 全函数索引 · 卷七：tools/

`tools/` 是**开发者工具目录**，不是游戏运行时的一部分。GDScript 侧只在编辑器/命令行里通过
`--script` 调用（只有 `build_animations.gd` 一个文件），其余 15 个 Python 文件全部是命令行脚本。
它们可以粗分成四类：

| 类别 | 文件 | 运行时机 |
| --- | --- | --- |
| 隔离测试与构建（红线基础设施） | `test_isolated.py`、`build.py`、`release.py` | 每次提交前 / 每次发版 |
| 数据复算与报告生成 | `difficulty_report.py`、`pacing_report.py`、`balance_report.py` | 改 `data/*.json` 之后 |
| 一次性迁移脚本（跑完即退休） | `apply_v05_acts.py`、`apply_v06_levels.py`、`apply_deepseek_story.py` | 各自版本落地时跑过一次 |
| 外部素材/文本流水线 | `deepseek_*.py`、`render_deepseek_systems.py`、`export_image_jobs.py`、`rebuild_asset_docs.py`、`build_animations.gd`、`serve_docs.py` | 取材与本地查阅 |

**全仓库没有 CI 配置**（`.github/workflows/` 不存在）。所以本目录里所有 `--check` 都是
**人工在提交前跑的自检开关**，不是流水线闸门；唯一被别的工具强制调用的是
`test_isolated.py`——`build.py` 会跑它并要求输出里出现 `RESULT: PASS`。

## 本卷覆盖

| 文件 | 函数数 | 类别 |
| --- | ---: | --- |
| `tools/test_isolated.py` | 6 | 隔离测试运行器（**重点**） |
| `tools/build.py` | 4 | 构建与导出（**重点**） |
| `tools/release.py` | 2 | 发版 |
| `tools/serve_docs.py` | 3 | 本地文档服务器 |
| `tools/difficulty_report.py` | 17 | 难度复算 + 运行时探针报告 |
| `tools/pacing_report.py` | 7 | 章节节奏复算 |
| `tools/apply_v05_acts.py` | 5 | 一次性迁移（多幕结构） |
| `tools/apply_v06_levels.py` | 7 | 生成 `data/levels.json` |
| `tools/deepseek_text_batch.py` | 2 | 外部文本流水线 |
| `tools/deepseek_systems_batch.py` | 2 | 外部文本流水线 |
| `tools/build_animations.gd` | 1 | GDScript 编辑器脚本 |
| **合计** | **56** | |

以下 5 个文件**没有定义任何函数**，是模块级直接执行的顶层脚本，各有一小节说明（见卷末）：

| 文件 | 行数 | 一句话 |
| --- | ---: | --- |
| `tools/apply_deepseek_story.py` | 21 | 把审核过的 DeepSeek 剧情字段写进 `data/characters.json` |
| `tools/balance_report.py` | 27 | 生成 `docs/design/数值测算表.md` |
| `tools/export_image_jobs.py` | 24 | 把缺图导成 `builds/image_jobs.json` 出图任务 |
| `tools/rebuild_asset_docs.py` | 54 | 恢复被误还原的 v0.2 素材提示词与目录 |
| `tools/render_deepseek_systems.py` | 33 | 把系统设计草案渲染成逐篇 `docs/design/*.md` |

### 阅读约定

- **签名**按源码原样抄写；Python 未标注返回类型时写「源码未声明」，GDScript 一直标注。
- **调用例子**里的命令行与源码中的 `argparse` 定义逐字对齐，已用 `--help` 实跑核对。
- **副作用**里的相对路径一律相对仓库根（`ROOT = Path(__file__).resolve().parents[1]`）。
- 标注 `[只读]` 表示该模式不写任何文件（可能仍会启动子进程）。

---

# 1 tools/test_isolated.py（6 个函数）

**为什么要读这个文件**：它是这个仓库最重要的一条工程红线。历史上两个工作树共用同一个
`user://`（`~/Library/Application Support/Godot/app_userdata/余烬守夜人 · Emberwatch`），
测试脚本一旦写档案就污染开发者真实进度；而"测试开始时 `persist=false`"不够——`main._ready()`
在测试代码之前就运行过，且测试可能忘记设置。于是这里把整个项目复制到私有临时目录，
并把 `user://` 指向沙盒，跑完删除。

模块级常量（读代码时先看这些）：

| 常量 | 内容 |
| --- | --- |
| `ROOT` | 仓库根 |
| `DEFAULT_SUITES` | 22 个套件名，**顺序即执行顺序**，`sandbox_guard` 固定在最前 |
| `CAPTURE_SUITES` | `["capture", "theme_shots", "shots"]`，只有 `--capture` 才带上 |
| `RENDER_SUITES` | `["repro","repro_rest","v041_shots","v060_shots","theme_shots","perf_probe"]`——**必须真实渲染**（不能 `--headless`），且**决定哪些套件产出的 PNG 会被回写仓库** |
| `DIAGNOSTIC_SUITES` | `["repro","repro_rest"]`，不做 PASS 判定，但仍按错误判定 |
| `COPY_DIRS` | `["scripts","scenes","data","shaders","assets","tests"]` |
| `COPY_FILES` | `["project.godot","icon.svg","icon.svg.import","export_presets.cfg"]` |
| `REAL_USER_DIR` / `REAL_FILES` | 真实档案目录与要取哈希的 4 个 cfg |

> 工作树未提交版本相对 HEAD 的差异只有一处：`DEFAULT_SUITES` 里新增了 `"ttk"`
> （位于 `difficulty` 与 `metrics` 之间），默认套件数由 21 变 22。

### 1.1 `find_godot() -> str`

- **签名**：`def find_godot() -> str`
- **功能与适用状态**：定位 Godot 可执行文件；找不到就直接终止进程。给开发者跑的命令行工具的基础设施。
- **调用方 / 触发入口**：`main()`；也被 `tools/difficulty_report.py` 经 `_load_isolated()` 复用（不复制一份）。
- **执行原理 / 关键分支**：按 4 级优先级探测——① 环境变量 `EMBERWATCH_GODOT`；② `shutil.which("godot")`；③ `shutil.which("godot4")`；④ 硬编码 `/Applications/Godot.app/Contents/MacOS/Godot`。全失败走 `sys.exit("找不到 Godot：设置 EMBERWATCH_GODOT")`（退出码 1）。每级 O(1)。
- **状态与副作用**：只做文件系统探测（`Path.exists` / `which`）；不写文件、不起子进程、不联网。
- **调用例子**：`EMBERWATCH_GODOT=/Applications/Godot.app/Contents/MacOS/Godot python3 tools/test_isolated.py`
- **相关测试 / 调试办法**：失败信息本身就是排错入口，`docs/engineering/导出与分发.md` 与 `tools/build.py` 的模块 docstring 都指向同一个环境变量。

### 1.2 `hash_real_user_data() -> dict`

- **签名**：`def hash_real_user_data() -> dict`
- **功能与适用状态**：给真实 `user://` 档案取 SHA-256 指纹，用作"隔离红线"运行前后的比对基准。
- **调用方 / 触发入口**：`main()` 在沙盒建立**前**与 `finally` 块中各调一次；`difficulty_report.run_probe()` 同样前后各一次。无独立 CLI。
- **执行原理 / 关键分支**：对 `REAL_FILES = ["story.cfg","achievements.cfg","audio.cfg","updates.cfg"]` 逐个 `(REAL_USER_DIR / name)`：文件存在则 `sha256(path.read_bytes()).hexdigest()`，不存在则记为字面量字符串 `"missing"`；再扫子目录 `REAL_USER_DIR / "debug-backup"`，对其中每个文件以 `debug-backup/<文件名>` 为键、内容哈希为值。复杂度 O(读取总字节)，无缓存。
- **状态与副作用**：**只读**，绝不写入真实 `user://`；不联网。
- **调用例子**：无独立入口；`python3 tools/test_isolated.py` 与 `python3 tools/difficulty_report.py --observed` 会在内部调用。
- **相关测试 / 调试办法**：比较结果直接决定最终 `RESULT: PASS / FAIL`；不一致时把所有差异键打印成 `<key>: <before> -> <after>`，并把 `real-user-data-changed` 计入失败列表。`tests/sandbox_guard.gd` 断言的是同一套隔离判定。

### 1.3 `build_sandbox() -> tuple`

- **签名**：`def build_sandbox() -> tuple`
- **功能与适用状态**：复制项目到私有临时目录，并把副本的 `user://` 指向沙盒目录。返回 `(project 路径, sandbox_name)`。给开发者与 `--observed` 探针共用。
- **调用方 / 触发入口**：`main()`；`difficulty_report.run_probe()`。
- **执行原理 / 关键分支**：
  1. `tempfile.mkdtemp(prefix="emberwatch-test-")` 建临时工程目录，随后 `os.chmod(project, 0o700)` 收紧权限；
  2. `shutil.copytree` 复制 `COPY_DIRS` 六个目录，`ignore_patterns("*.uid", ".godot", "__pycache__")` —— 不复制导入缓存与 UID 元数据；
  3. `shutil.copy2` 复制 `COPY_FILES`，**存在才复制**（`export_presets.cfg` 允许缺失）；
  4. `(project / "docs").mkdir(exist_ok=True)` 建空的 `docs/`，给截图套件当落点——沙盒 `docs/` 起始为空这一点是后面 PNG 归属判定（按 mtime）成立的前提；
  5. 读 `ROOT / "project.godot"` 文本，把 `config/name="余烬守夜人 · Emberwatch"` 整行替换成三行：`config/name="EmberwatchTestSandbox"`、`config/use_custom_user_dir=true`、`config/custom_user_dir_name="EmberwatchSandbox-<时间戳>-<pid>"`，写回**副本**；
  6. 返回副本路径与沙盒名。
  沙盒名形如 `EmberwatchSandbox-20260929-153500-39796`，`user://` 实际落在 `~/Library/Application Support/<sandbox_name>`——因为 `use_custom_user_dir=true`，它**不在** `Godot/app_userdata` 之下。
- **状态与副作用**：写 `/tmp` 下的临时目录；写**副本的** `project.godot`；`ROOT / "project.godot"` 只被读取，真实仓库配置不受影响。无子进程、不联网。
- **调用例子**：`python3 tools/test_isolated.py --keep`（跑完打印保留的临时目录路径，删除需手动 `rm -rf`）
- **相关测试 / 调试办法**：`tests/sandbox_guard.gd` 里的常量 `SAMPLE_SANDBOX` 就是本函数命名形态的样本，注释明确写"与 tools/test_isolated.py 的 build_sandbox() 生成的形态一致"。

### 1.4 `prepare_project(godot: str, project: pathlib.Path) -> tuple`

- **签名**：`def prepare_project(godot: str, project: pathlib.Path) -> tuple`
- **功能与适用状态**：对副本工程做编辑器导入，返回 `(ERROR 行数, 最后一次完整输出)`。
- **调用方 / 触发入口**：`main()`；`difficulty_report.run_probe()`。源码 docstring 明说抽成函数就是为了让 `difficulty_report.py --observed` 复用同一套隔离流程——"复制出来的那份迟早与这里漂移"。
- **执行原理 / 关键分支**：`for _ in range(2)` 最多跑两遍 `subprocess.run([godot, "--headless", "--path", str(project), "--editor", "--import", "--quit"], cwd=project, text=True, stdout=PIPE, stderr=STDOUT, timeout=600)`；若某次的 `result.stdout` 里不含子串 `"ERROR"` 就 `break`。**首次导入会因字体尚未导入而报错，所以固定允许第二次**。返回时用 `re.findall(r"^ERROR", result.stdout, re.M)` 数行首 ERROR 的条数——注意这是**宽松匹配**（`Error`/`ERROR` 大小写、行内出现都不算），与 `build.py` 的 `'ERROR:'` 判定口径不同。
- **状态与副作用**：在**副本**内写 `.godot/` 导入缓存与 `*.import` 文件；启动 Godot 子进程（headless，无窗口）；不联网。**没有只读模式**——它本身就是破坏性的，只是破坏范围限于副本。
- **调用例子**：无独立入口；`python3 tools/test_isolated.py` 运行时打印 `[import] 二次导入错误行：N`。
- **相关测试 / 调试办法**：`main()` 里 `import_errors` 非零就把字符串 `"import"` 加进失败列表，并回显输出尾部 2000 字符；`difficulty_report.run_probe()` 则直接 `raise SystemExit` 中止探针。

### 1.5 `run_suite(godot: str, project: pathlib.Path, suite: str) -> dict`

- **签名**：`def run_suite(godot: str, project: pathlib.Path, suite: str) -> dict`
- **功能与适用状态**：在副本里跑 `tests/<suite>.gd`，解析出 ERROR / SCRIPT ERROR / PASS 行与耗时，返回结构化结果。
- **调用方 / 触发入口**：`main()` 的套件循环；`difficulty_report.run_probe()`（`suite` 传 `PROBE_SUITE = "metrics_probe"`）。
- **执行原理 / 关键分支**：
  - 脚本路径拼成 `tests/{suite}.gd`；副本里**不存在**该文件则直接返回 `{"suite": suite, "skipped": True}`，不算失败；
  - 命令基底 `[godot, "--path", str(project), "--script", script]`；**只有**当 `suite not in RENDER_SUITES and suite != "capture"` 时才 `command.insert(1, "--headless")`——理由写在注释里：`--headless` 的 dummy 渲染器不会发出 `frame_post_draw`，截图脚本的 `snapshot()` 会永久等待；
  - `timeout=900`，stdout/stderr 合并；
  - 计数：`script_errors = len(re.findall(r"SCRIPT ERROR", output))`、`errors = len(re.findall(r"^ERROR", output, re.M))`；`pass_line` 取**最后一条** `PASS: (.+)` 的捕获组（`passes[-1]`），无则空串；
  - 返回 `{"suite","exit","script_errors","errors","pass_line","output","seconds"}`，`seconds` 取一位小数。
- **状态与副作用**：启动 Godot 子进程跑游戏脚本；截图类套件会写**副本**的 `docs/*.png`；是否 headless 由套件分类决定。不联网。
- **调用例子**：`python3 tools/test_isolated.py --suites story`
- **相关测试 / 调试办法**：调用方用 `clean = exit == 0 and script_errors == 0 and errors == 0` 三重判定；非诊断套件还要再加 `pass_line` 非空才叫通过。`EMBERWATCH_RAW=1` 可打印某个套件的完整输出。

### 1.6 `main() -> int`

- **签名**：`def main() -> int`（入口 `if __name__ == "__main__": sys.exit(main())`）
- **功能与适用状态**：整个隔离测试运行器的主流程。**CI/提交前检查**式工具；`build.py` 会强制调用它。
- **调用方 / 触发入口**：`if __name__ == "__main__"`；以及 `tools/build.py` 的 `run('isolated-tests', [sys.executable, str(ROOT / 'tools/test_isolated.py')])`。
- **执行原理 / 关键分支**：
  1. `argparse`：`--suites`（字符串，默认 `""`）、`--capture`（布尔）、`--keep`（布尔）；
  2. 套件列表：`--suites` 非空则 `split(",")` 并过滤空串（**覆盖**默认清单），否则用 `DEFAULT_SUITES`；`--capture` 再 `+= CAPTURE_SUITES`；
  3. `before = hash_real_user_data()` → `build_sandbox()` → `sandbox_dir = ~/Library/Application Support/<sandbox_name>`；
  4. `prepare_project`；`import_errors` 非零 → 失败列表加 `"import"` 并回显尾部 2000 字符；
  5. 逐套件循环：
     - 先记录 `pngs_before`（`(project/"docs").glob("*.png")` 的 `name -> st_mtime_ns`）；
     - `report.get("skipped")` → 打印「跳过（副本里没有这个脚本）」并 `continue`；
     - `clean = exit == 0 and script_errors == 0 and errors == 0`；
     - **`DIAGNOSTIC_SUITES`**（`repro`/`repro_rest`）：只按 `clean` 判，标签是「记录完成」或 `FAIL`，**不要求 PASS 行**（这两个脚本自己声明"不代表修复结论"，因此不产出 `PASS:`，见 `docs/qa/测试与试玩.md` 第 101 行）；不干净一样计入失败；
     - 其它套件：`ok = clean and report["pass_line"]`，打印 `OK `/`FAIL` 加耗时与 PASS 行；不 ok 则回显最后 `EMBERWATCH_TAIL`（默认 25）行；
     - `EMBERWATCH_RAW` 为真时打印该套件完整输出；
     - **PNG 归属回写**：`suite in RENDER_SUITES` 时，遍历副本 `docs/*.png`，凡 `pngs_before.get(name) == 当前 st_mtime_ns` 的**跳过**，其余 `shutil.copy2` 到 `ROOT/docs/` 并打印 `[capture] 回写 docs/<name>`。源码注释解释了为什么必须按 mtime 精确判定：截图**不是逐字节可复现**（粒子、特效与随机状态），早先"回写沙盒里全部 PNG"会让每跑一次 `--capture` 就有 16 张已提交截图变脏；
  6. `--capture` 且**失败列表为空**时，再按一张 36 项的显式文件名清单（`lamp-chain-v0.3.1.png` … `update-v0.6.0.png`，含 v0.6.0 的 help/altar/ward/link/resonance 系列）把副本里存在的图回写到 `ROOT/docs/`。注意这条路径依赖 `not failures`——任何套件失败它都不会执行（`docs/development/AUTONOMOUS_STATUS.md` 的 SHOT-001 就是记录这个"事实上是死的"刷新路径）；
  7. `finally`：重算真实 `user://` 哈希。一致打印「真实 user:// 哈希前后一致：未被触碰」；不一致打印「真实 user:// 发生变化！」+ 差异行，并把 `"real-user-data-changed"` 计入失败。`--keep` 则打印保留路径，否则 `shutil.rmtree` 掉副本与沙盒目录；
  8. 打印 `RESULT: PASS` 或 `RESULT: FAIL <逗号分隔的失败项>`，`return 0 if not failures else 1`。
- **退出码语义**：`0` 全绿；`1` 任一失败（含 `import`、任一套件、`real-user-data-changed`）。**套件不存在（skipped）不算失败**，所以 `--suites` 写错名字会"静默全绿"——这是使用上的一个坑。
- **状态与副作用**：启动 Godot 子进程多次；读真实 `user://`（只读，并被校验不变）；写 `/tmp` 临时目录与沙盒 `user://`；**回写 `ROOT/docs/*.png`**（仅 `RENDER_SUITES` 与 `--capture` 路径）。不联网。**没有 `--check` 式只读模式。**
- **调用例子**：
  - `python3 tools/test_isolated.py` —— 全部默认套件
  - `python3 tools/test_isolated.py --suites story,ttk` —— 只跑指定套件（逗号分隔）
  - `python3 tools/test_isolated.py --suites v060_shots` —— 渲染套件，走真实渲染
  - `python3 tools/test_isolated.py --capture` —— 额外跑截图套件并回写 `docs/*.png`（需要显示器）
  - `python3 tools/test_isolated.py --keep` —— 保留临时目录便于排查
  - `EMBERWATCH_TAIL=400 python3 tools/test_isolated.py --suites field` —— 放大失败回显行数
  - `EMBERWATCH_RAW=1 python3 tools/test_isolated.py --suites metrics`
- **套件名 → 测试文件映射**：统一是 `tests/<suite>.gd`。已核对（`command ls tests/*.gd` 共 32 个文件）：`DEFAULT_SUITES`（22）、`CAPTURE_SUITES`（3）、`RENDER_SUITES`（6）、`DIAGNOSTIC_SUITES`（2）里出现的名字**全部**有对应文件；`difficulty_report.PROBE_SUITE = "metrics_probe"` 同样存在。`tests/isolate_guard.gd` **不在任何清单里**——它是被其它测试 `preload` 的护栏（`sandbox_guard.gd` 里 `const Isolate = preload(...)`），由 `sandbox_guard` 套件间接验证。
- **相关测试 / 调试办法**：`tests/sandbox_guard.gd` 被固定排在第一位，它只做纯断言（不实例化主场景、不写任何 `user://`），断言"隔离判定本身"仍然成立，并静态扫描 `isolate_guard.gd` 源码确认某个曾被用来穿透护栏的环境变量分支没有被加回来。输出被 `docs/qa/测试与试玩.md`、`docs/releases/v0.6.0.md`、`README.md` 引用为验收口径。

---

# 2 tools/build.py（4 个函数）

**为什么要读这个文件**：它是唯一一条"从源码到可分发产物"的路径，也是**唯一会在构建前强制校验 Git 元数据**的地方。它由两次合并演化而来，两边的约束都保留着：
主线 hotfix（`6b1d595`）要求 Git 元数据失败即停，防止 `manifest.json` 记录假的 commit/dirty；
v0.4.0 要求不再从真实项目路径直接跑 `tests/*.gd`（那些脚本带 `tests/isolate_guard.gd`，非隔离环境会直接失败且可能污染真实存档），测试只在隔离运行器里跑一次，并新增 `--export-only` / `--skip-tests`。

> **重要结构事实**：`build.py` **没有 `main()`，也没有 `if __name__ == "__main__"` 保护**。
> `argparse`（第 41–47 行）、`git = find_git()`（第 87 行）以及整条构建流程都在**模块顶层**。
> 因此 `import build` 会执行一次完整构建。它只能当脚本跑，不能被当模块引用。

模块级状态：`ROOT`、`VERSION = '0.6.0'`（**硬编码**，`release.py` 会交叉校验它）、`parser` / `args`、`git`、`revision`、`dirty`、`godot`、`out = ROOT / 'builds'`。

### 2.1 `find_godot() -> str`

- **签名**：`def find_godot() -> str`
- **功能与适用状态**：定位 Godot 可执行文件。与 `test_isolated.py` 的同名函数逻辑一致，只有提示文案不同。
- **调用方 / 触发入口**：模块顶层第 95 行 `godot = find_godot()`（在任何构建动作之前）。
- **执行原理 / 关键分支**：`EMBERWATCH_GODOT` → `which('godot')` → `which('godot4')` → `/Applications/Godot.app/Contents/MacOS/Godot`；全失败 `sys.exit('找不到 Godot：设置 EMBERWATCH_GODOT 为 Godot 可执行文件路径')`。
- **状态与副作用**：只读探测；不写文件、不起子进程、不联网。
- **调用例子**：`EMBERWATCH_GODOT=/Applications/Godot.app/Contents/MacOS/Godot python3 tools/build.py --platform none`
- **相关测试 / 调试办法**：`docs/engineering/导出与分发.md` 记录了这个变量。

### 2.2 `find_git() -> str`

- **签名**：`def find_git() -> str`
- **功能与适用状态**：找到一个**真正可用**的 git。专治 macOS 上 Apple 自带 git 在未接受 Xcode 许可时返回非零的问题（本索引的扫描环境就正好命中了这个故障）。
- **调用方 / 触发入口**：模块顶层第 87 行。它的结果被 `git_meta()` 闭包使用。
- **执行原理 / 关键分支**：按序收集候选——`EMBERWATCH_GIT` 环境变量、`shutil.which('git')`、`/opt/homebrew/bin/git`、`/usr/local/bin/git`；对每个候选跑 `subprocess.run([path, '--version'])`，`OSError` 则 `continue`，`returncode == 0` 才采用。全部失败 → `sys.exit('找不到可用的 git：设置 EMBERWATCH_GIT（Apple 自带 git 需要先接受 Xcode 许可）')`。**探测用 `--version` 而不是猜路径**，这是它能绕开 `/usr/bin/git` 坏掉的关键。
- **状态与副作用**：启动最多 4 个 `git --version` 子进程；不写文件、不联网。
- **调用例子**：`EMBERWATCH_GIT=/opt/homebrew/bin/git python3 tools/build.py`
- **相关测试 / 调试办法**：`docs/engineering/开发流程.md` 第 21 行与 `docs/engineering/导出与分发.md` 第 41 行都专门记录了这个失败模式（"不再写 `commit="uncommitted"` 或凭 stdout 判 `dirty`"）。

### 2.3 `git_meta(*arguments) -> str`

- **签名**：`def git_meta(*arguments) -> str`
- **功能与适用状态**：取 Git 元数据；**非零返回立即终止构建**。docstring：「非零返回立即终止构建（不写假 commit/dirty）」。
- **调用方 / 触发入口**：模块顶层两次——`git_meta('rev-parse', 'HEAD')` 与 `git_meta('status', '--porcelain')`。
- **执行原理 / 关键分支**：`subprocess.run([git, *arguments], cwd=ROOT, text=True, capture_output=True)`；`returncode != 0` → `sys.exit(f"git {' '.join(arguments)} 失败（返回 {result.returncode}）：构建记录无法标注真实 commit/dirty，停止构建。\n{result.stderr.strip()}")`；否则返回 `result.stdout.strip()`。
- **状态与副作用**：只读 git 仓库；不写文件、不联网。
- **调用例子**：无独立入口；`python3 tools/build.py` 会先打印 `git 元数据 OK：commit <10位>，工作区干净|有未提交改动`。
- **相关测试 / 调试办法**：紧随其后的两道校验是 `re.fullmatch(r'[0-9a-fA-F]{40}', revision)`（防止把非哈希写进 manifest）与 `dirty = bool(git_meta('status', '--porcelain'))`。`release.py` 之后会回读 `builds/manifest.json` 的 `dirty` / `commit` 做二次核对。

### 2.4 `run(label: str, command: list, allow_retry: bool = False) -> str`

- **签名**：`def run(label: str, command: list, allow_retry: bool = False) -> str`
- **功能与适用状态**：跑一条构建命令，日志留档，失败即中止构建。构建工具的基础设施。
- **调用方 / 触发入口**：模块顶层三处——`run('import', [...], allow_retry=True)`、`run('isolated-tests', [...])`、循环里的 `run('export-' + platform, [...])`。
- **执行原理 / 关键分支**：
  - `subprocess.run(command, cwd=ROOT, text=True, stdout=PIPE, stderr=STDOUT)`，把 `result.stdout` 写入 `builds/<label>.log`（**每次都覆盖**）；
  - `allow_retry and 'ERROR:' in result.stdout` → 重跑一次并重写日志。唯一用到这个参数的是导入步骤，注释写明「首次导入会因为字体尚未导入而报错：再跑一次即可（项目约定）」；
  - 判定：`if result.returncode or 'SCRIPT ERROR:' in result.stdout or 'ERROR:' in result.stdout:` → 先 `print(result.stdout)`，再 `sys.exit(f'{label} 失败，请查看 builds/{label}.log')`。**注意判定是"输出里出现 `ERROR:` 子串"，比 `test_isolated.py` 的 `^ERROR` 行首匹配更严**；
  - 通过则 `print(f'{label} OK')` 并返回输出。
- **状态与副作用**：写 `builds/<label>.log`（导入步骤可能写两次）；启动子进程（Godot 或 Python）；不联网。无只读模式。
- **调用例子**：无独立入口。三处产出分别对应 `builds/import.log`、`builds/isolated-tests.log`、`builds/export-macos.log` / `builds/export-windows.log`。
- **相关测试 / 调试办法**：`builds/` 已被 `.gitignore` 忽略（`.gitignore` 第 5 行 `builds/`），所以这些日志是本地排错用的，不入库。隔离测试那一步还有各自的二次判定（见下）。

### 2.5 模块顶层流程（没有 `main()`，但这是它的"主函数"）

这一段没有函数名，但本卷必须写清楚，因为 `build.py` 的行为全在这里：

1. **Git 元数据校验（任何构建动作之前）**：`find_git()` → `rev-parse HEAD` 必须是 40 位十六进制 → `status --porcelain` 决定 `dirty` → 打印 `git 元数据 OK：commit <hash>，工作区...`。
2. **导入**：`run('import', [godot, '--headless', '--path', ROOT, '--editor', '--import', '--quit'], allow_retry=True)`。只动本工作树的 `.godot` 缓存。
3. **隔离测试**：
   - `--export-only` / `--skip-tests` 时打印 `跳过测试（--export-only）：不运行任何 tests/*.gd`，**完全跳过**；
   - 否则 `run('isolated-tests', [sys.executable, str(ROOT / 'tools/test_isolated.py')])`，随后**额外一行硬校验**：
     `if 'RESULT: PASS' not in (out / 'isolated-tests.log').read_text(): sys.exit('隔离测试没有返回 RESULT: PASS，请查看 builds/isolated-tests.log')`。
     这一条就是本卷开头说的「唯一被别的工具强制调用的红线」——`test_isolated.py` 里少一行 `RESULT: PASS`，构建就走不下去。
4. **导出**：遍历 `[('macos', 'macOS', 'dmg'), ('windows', 'Windows Desktop', 'exe')]`，`args.platform not in ['all', platform]` 就 `continue`。
   - 产物路径：`builds/macos/Emberwatch-v0.6.0-macos.dmg`、`builds/windows/Emberwatch-v0.6.0-windows-x64.exe`（文件名里的 `VERSION` 来自硬编码常量，Windows 多一段 `-x64`）。
   - 命令：`run('export-' + platform, [godot, '--headless', '--path', ROOT, '--export-release', preset, str(artifact)])`，`preset` 是 `export_presets.cfg` 里的预设名。
   - **尺寸护栏**：`if not artifact.is_file() or artifact.stat().st_size < 1_000_000: sys.exit('导出文件缺失/异常')`。
5. **记录**：写 `builds/manifest.json`（字段：`version`、`commit`、`dirty`、`godot` = `godot --version` 输出、`macos_signing: 'ad-hoc; not notarized'`、`windows_signing: 'unsigned'`、`windows_runtime_test: 'not performed on macOS'`、`tests` = `'skipped (--export-only)'` 或 `'tools/test_isolated.py (sandboxed, incl. runtime_freeze)'`、`assets[]` 每项含 `file`/`size`/`sha256`）与 `builds/SHA256SUMS.txt`（`<sha256>  <文件名>` 两空格分隔）。最后打印 `产物在 builds/，记录为 manifest.json 和 SHA256SUMS.txt`。
6. **退出码**：所有失败都经 `sys.exit(<字符串>)`，弹出到 shell 就是退出码 1 + 消息进 stderr；成功走完是 0。

- **调用例子**：
  - `python3 tools/build.py` —— 导入 → 隔离测试 → macOS + Windows 导出
  - `python3 tools/build.py --platform macos` —— 只导出 macOS
  - `python3 tools/build.py --platform windows`
  - `python3 tools/build.py --export-only` —— 跳过测试，只导入 + 导出
  - `python3 tools/build.py --skip-tests` —— 与 `--export-only` 完全等价（同一 `dest`）
  - `python3 tools/build.py --platform none` —— 只导入，用于验证脚本本身
  - `EMBERWATCH_GODOT=... EMBERWATCH_GIT=... python3 tools/build.py`
- **相关测试 / 调试办法**：产物被 `tools/release.py` 消费（回读 `builds/manifest.json`，要求 `dirty` 为假、`commit` 等于当前 HEAD、`assets` 恰好 2 项）；流程与红线写在 `docs/engineering/导出与分发.md`、`docs/engineering/开发流程.md`。

---

# 3 tools/release.py（2 个函数）

**为什么要读这个文件**：它是**唯一会往外发布**的脚本——没有 `--dry-run`、没有 `--check`，跑起来就会推 tag、建 GitHub Release。发版它做，验证它不做（验证靠 `build.py`）。

### 3.1 `run(*command, capture=False)`

- **签名**：`def run(*command, capture=False)`（源码未声明返回类型）
- **功能与适用状态**：一层薄封装，在仓库根跑外部命令。发版脚本的基础设施。
- **调用方 / 触发入口**：`main()` 里的 5 处 git/gh 调用。
- **执行原理 / 关键分支**：`subprocess.run(command, cwd=ROOT, check=True, text=True, capture_output=capture)`。`check=True` 意味着**命令非零直接抛 `CalledProcessError` 并带栈回溯退出**，不像 `build.py` 那样给中文提示。返回 `CompletedProcess`。
- **状态与副作用**：取决于传入命令；`capture=True` 时只读（`git status` / `git branch` / `git rev-parse`），`capture=False` 时是写操作（`git tag` / `git push` / `gh release create`）。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：失败时的报错是原生 Python 回溯，信息量不如 `build.py` 的中文 `sys.exit`，排错要直接看栈。

### 3.2 `main()`

- **签名**：`def main()`（源码未声明返回类型；入口是 `if __name__ == "__main__": main()`）
- **功能与适用状态**：从干净提交一键构建 + 验证 + 发布一个 tagged 的 macOS/Windows 版本。**手工触发的发版工具**。
- **调用方 / 触发入口**：`if __name__ == "__main__"`。**无 argparse、不接受任何参数**。
- **执行原理 / 关键分支（12 道顺序校验，任一不过即 `SystemExit`）**：
  1. 读 `data/release_notes.json`，取 `tag = notes["version"]`；
  2. `re.fullmatch(r"v\d+\.\d+\.\d+", tag)`，不符 → `SystemExit("更新说明中的版本必须为 vX.Y.Z")`；
  3. 读 `tools/build.py` 源码文本，要求其中含字面量 `VERSION = '<tag 去掉 v>'`，不符 → `SystemExit("tools/build.py 的 VERSION 与更新说明不一致")`——**这就是防止 `build.py` 硬编码版本与发布说明漂移的交叉校验**；
  4. `git status --porcelain` 必须为空 → 否则 `SystemExit("工作区有未提交更改；请先验证并提交，再发布")`；
  5. `git branch --show-current` 必须是 `main` → 否则 `SystemExit("只从 main 发布")`；
  6. `head = git rev-parse HEAD`；
  7. 若 `git tag --list <tag>` 已有该标签，且 `git rev-list -n 1 <tag>` 不等于 `head` → `SystemExit("版本标签已指向其他提交；请递增版本")`（标签已存在**且指向当前 HEAD** 是允许的，走后面的"复用已有 tag"分支）；
  8. `gh release view <tag>` 返回码为 0（即已发布）→ `SystemExit("该版本已经发布；下一次功能更新请递增版本")`；
  9. `run(sys.executable, "tools/build.py")` —— **完整构建**（导入 + 隔离测试 + 双平台导出）；
  10. 回读 `builds/manifest.json`：要求 `not manifest["dirty"]`、`manifest["commit"] == head`、`len(manifest["assets"]) == 2`，否则 `SystemExit("构建清单与当前提交不一致，停止发布")`；
  11. 检查 `builds/macos/Emberwatch-<tag>-macos.dmg` 与 `builds/windows/Emberwatch-<tag>-windows-x64.exe` 都存在，否则 `SystemExit("DMG 或 EXE 构建产物缺失")`；再检查发布说明 `docs/releases/<tag>.md` 存在，否则 `SystemExit(f"缺少发布说明：{body}")`；
  12. 若标签先前不存在：`git tag -a <tag> -m "Emberwatch <tag>"` + `git push origin <tag>`；然后
      `gh release create <tag> <dmg> <exe> builds/SHA256SUMS.txt builds/manifest.json --title "余烬守夜人 <tag>" --notes-file docs/releases/<tag>.md --prerelease`
      （**`--prerelease`**：当前所有发布都是预发布）。最后打印 `发布完成：https://github.com/Frees-Ling/Emberwatch/releases/tag/<tag>`。
- **状态与副作用**：创建 git 注解标签并 `git push` 到 origin；**联网**调用 `gh`（GitHub API）创建 Release；间接通过 `build.py` 写 `builds/` 全部产物。**没有任何只读/演练模式**——第 12 步之前的所有校验是它仅有的安全网。
- **调用例子**：`python3 tools/release.py`（无参数）。前置条件：工作区干净、在 `main` 分支、`data/release_notes.json` 的版本与 `tools/build.py` 的 `VERSION` 一致、`docs/releases/v<X.Y.Z>.md` 已写好。
- **相关测试 / 调试办法**：`docs/engineering/导出与分发.md` 记录「从干净提交一键发布 `tools/release.py`」。想只验证不发布，就只跑 `python3 tools/build.py`——`release.py` 的第 9 步与它等价，其余都是闸门。

---

# 4 tools/serve_docs.py（3 个函数）

**为什么要读这个文件**：它是唯一一个**监听端口**的脚本。只绑 `127.0.0.1`，docstring 明说 "no network exposure"。

### 4.1 `Viewer.do_GET(self)`

- **签名**：`def do_GET(self)`（`Viewer(BaseHTTPRequestHandler)` 的方法；源码未声明返回类型）
- **功能与适用状态**：处理一个 HTTP GET：把仓库里的 Markdown 用 pandoc 渲染成带样式的 HTML，其它文件按 MIME 原样返回。**给人看的本地文档浏览工具**。
- **调用方 / 触发入口**：由 `ThreadingHTTPServer` 在收到请求时回调；不能直接调用。
- **执行原理 / 关键分支**：
  - `raw = unquote(urlsplit(self.path).path)`；
  - `raw == "/"` → 302 重定向到 `/docs/README.md`；
  - `target = (ROOT / raw.lstrip("/")).resolve()`；**路径穿越护栏**：`if not target.is_relative_to(ROOT) or not target.is_file(): self.send_error(404, "文档不存在")`；
  - `target.suffix.lower() == ".md"` 分支：`shutil.which("pandoc") is None` → `send_error(500, "请先安装 pandoc：brew install pandoc")`；否则 `subprocess.run(["pandoc", "--from=gfm", "--to=html"], input=<文件内容>, check=True)` 渲染，套上内嵌的 `CSS`（深色主题）与一个 sticky header，header 里三个链接是 `/docs/README.md`、`/创意与迭代.md`、`/docs/research/DeepSeek综合研究.md`，`Content-Type: text/html; charset=utf-8`；
  - 其它后缀：`mimetypes.guess_type` 猜类型，`text/*` 或 `application/json` 追加 `; charset=utf-8`，原样回字节。
- **状态与副作用**：只读磁盘文件；**启动 `pandoc` 子进程**（每请求一次，`check=True`，pandoc 报错会冒异常）；绑定回环地址；无写入、不联网（除本机）。
- **调用例子**：先 `python3 tools/serve_docs.py`，再访问 `http://127.0.0.1:8765/docs/README.md`；需要预装 `brew install pandoc`。
- **相关测试 / 调试办法**：无自动化测试。它读的 CSS 与页头链接是硬编码的，改文档目录结构时容易漏改。

### 4.2 `LocalServer.server_bind(self)`

- **签名**：`def server_bind(self)`（`LocalServer(ThreadingHTTPServer)` 的重写方法；源码未声明返回类型）
- **功能与适用状态**：绕开 macOS 上 `HTTPServer.server_bind` 缓慢的反向 DNS 查询。
- **调用方 / 触发入口**：由 `socketserver` 在 `__init__` 里回调；不能直接调用。
- **执行原理 / 关键分支**：直接调 `socketserver.TCPServer.server_bind(self)`（跳过 `HTTPServer` 的那层），然后手工设 `self.server_name = "localhost"`、`self.server_port = self.server_address[1]`。
- **状态与副作用**：绑定套接字；无文件写入、无联网。
- **调用例子**：无独立入口（`main()` 里 `LocalServer(("127.0.0.1", args.port), Viewer)` 时生效）。
- **相关测试 / 调试办法**：注释里写了动机（"on some macOS setups"）；症状是启动时卡住数秒。

### 4.3 `main()`

- **签名**：`def main()`（源码未声明返回类型；入口是 `if __name__ == "__main__": main()`）
- **功能与适用状态**：启动本地文档服务器。开发者查阅工具。
- **调用方 / 触发入口**：`if __name__ == "__main__"`；无 `sys.exit` 包装，正常结束时返回 `None` → 退出码 0。
- **执行原理 / 关键分支**：`argparse`（`description="本地查看余烬守望的完整Markdown文档"`）：`--port`（`type=int`，默认 `8765`）、`--no-browser`（布尔）。建 `LocalServer(("127.0.0.1", args.port), Viewer)`；拼 `url = f"http://127.0.0.1:{args.port}/"`；`print` 提示 + `flush=True`；非 `--no-browser` 则 `webbrowser.open(url)`；`server.serve_forever()`，`except KeyboardInterrupt` 时 `server.server_close()`。**只绑 `127.0.0.1`**，局域网不可达。
- **状态与副作用**：监听本机端口；打开默认浏览器；无文件写入、不联网。
- **调用例子**：`python3 tools/serve_docs.py`、`python3 tools/serve_docs.py --port 9000`、`python3 tools/serve_docs.py --no-browser`
- **相关测试 / 调试办法**：无测试。`docs/README.md` 是它的落地页；`pandoc` 缺失时会返回 500 并在浏览器里显示安装指引。

---

# 5 tools/difficulty_report.py（17 个函数）

**为什么要读这个文件**：它是"文档说的和跑起来不一样"这个问题的解法。曲线一旦分散在文档、代码和测试三处，改一处就会不一致；这里和 `tests/difficulty.gd` 读**同一份数据**（`data/difficulty.json`、`data/levels.json`、`data/enemies.json`）、用**同一套公式**复算，因此三者只可能在"公式本身被改"时不一致——而那是一次显式的代码改动。

文件里有**两种模式，回答两个不同问题**，源码 docstring 强调「不要混为一谈」：

- **ANALYTICAL（默认）**：曲线本身长什么样。读 `data/*.json` 复算 → `docs/design/难度曲线数据表.md`。
- **OBSERVED（`--observed`）**：在隔离沙盒里实跑 `tests/metrics_probe.gd`，解析它打印的 `METRICS-JSON` 行 → `docs/generated/difficulty-report.md`。解析模式答不了「后期是 budget 还是 cap 在约束」，那需要运行时观测：出怪路径有三个闸门（软上限 / 威胁预算 / 硬上限）与一个攻击调度闸门（同时蓄力上限），只有实跑才知道哪个真的在生效。

模块级常量：`ROOT`、`TARGET = docs/design/难度曲线数据表.md`、`OBSERVED_TARGET = docs/generated/difficulty-report.md`、`DIFFICULTIES = ["story","normal","nightmare"]`、`BASE_WINDUP`（7 种敌人 × 基础预警秒数，注释说与 `tests/difficulty.gd` 的 `BASE_WINDUP` 一致）、`PROBE_SUITE = "metrics_probe"`。

### 5.1 `load(name)`

- **签名**：`def load(name)`（源码未声明返回类型）
- **功能与适用状态**：读 `data/<name>` 并 `json.loads`。复算工具的内部读函数。
- **调用方 / 触发入口**：`build_report()` 里三次（`difficulty.json`、`enemies.json`、`levels.json`）。
- **执行原理 / 关键分支**：`json.loads((ROOT / "data" / name).read_text())`。**没有传 `encoding`**，用平台默认编码（macOS 上是 UTF-8，所以能读中文；跨平台时有风险）。
- **状态与副作用**：只读 `data/` 下的 JSON；不写文件、不起子进程、不联网。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`docs/design/难度曲线数据表.md` 是它的主要消费物；`tests/difficulty.gd` 读同一批文件。

### 5.2 `curve_at(curve, key, position)`

- **签名**：`def curve_at(curve, key, position)`
- **功能与适用状态**：按"路线内位置"取章节曲线值，口径与游戏的 `difficulty_curve.curve_at` 一致。复算核心函数。
- **调用方 / 触发入口**：`build_report()` 中被反复调用（章节基线表、终章/首章比、爬行者数值表、成长对照表）。
- **执行原理 / 关键分支**：`values = curve["chapter_curve"].get(key, [])`；空列表直接 `return 1.0`；否则 `float(values[max(0, min(position - 1, len(values) - 1))])`——**超出长度夹到最后一档，不回落**（docstring 原话）。`position` 是 1 起算。O(1)。
- **状态与副作用**：纯计算，无 I/O。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：与 `scripts/systems/difficulty_curve.gd` 的同名函数必须保持同口径；一旦游戏侧改了夹取规则而这里没改，`--check` 不会有任何反应（因为 `--check` 只比较"生成器输出 vs 已提交文档"，不比较游戏代码）。

### 5.3 `act_profile(curve, index)`

- **签名**：`def act_profile(curve, index)`
- **功能与适用状态**：取幕内压力曲线的第 `index` 档（0 起算）。复算核心函数。
- **调用方 / 触发入口**：`build_report()` 第 4 节（爬行者实际数值）。
- **执行原理 / 关键分支**：`shape = curve.get("act_profile", {}).get("shape", [])`；空 → `1.0`；否则 `float(shape[max(0, min(index, len(shape) - 1))])`——同样夹取不回落。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`build_report()` 第 3 节直接读 `curve["act_profile"]["shape"]` 而不经本函数（用 `min()` 找最低点），两处口径要一起看。

### 5.4 `mode_value(curve, difficulty, key)`

- **签名**：`def mode_value(curve, difficulty, key)`
- **功能与适用状态**：取某难度下的模式修正值，缺失时回落 1.0。
- **调用方 / 触发入口**：`build_report()` 第 1 节（`windup_cap`/`surge`）与第 5 节（`warning`）。
- **执行原理 / 关键分支**：`float(curve.get("modes", {}).get(difficulty, {}).get(key, 1.0))`——三层 `.get` 链，缺任一层都不报错。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：静默回落到 1.0 意味着 `data/difficulty.json` 里拼错 key 不会报错，只会让表格里出现 1.00。改数据后应肉眼核对表格。

### 5.5 `build_report()`

- **签名**：`def build_report()`
- **功能与适用状态**：生成 ANALYTICAL 模式的完整 Markdown 文本（返回字符串，**自己不写文件**）。给开发者跑的数据复算工具。
- **调用方 / 触发入口**：`main()` 的默认分支。
- **执行原理 / 关键分支**：读 `difficulty.json` / `enemies.json` / `levels.json`，拼 8 个小节：
  1. **三难度基线**——用 `modes[d]` 的 `name`/`hp`/`damage`/`spawn` 加 `mode_value(..., 'windup_cap')`、`recovery.per_act_fraction[d]`、`mode_value(..., 'surge')`；
  2. **章节基线**——`for p in range(1, positions + 1)` 逐位置列 hp/damage/budget/spawn/elite，并算终章/首章比；
  3. **幕内峰谷**——读 `shape`，用 `min(range(1, len(shape)), key=lambda i: shape[i]-shape[i-1])` 找最低点、`max(..., key=...)` 找峰值；
  4. **爬行者实际数值**——`base_hp * curve_at(hp,p) * act_profile(0) * modes["normal"]["hp"]`，出怪间隔 `curve_at(spawn,p) / max(0.2, act_profile(0))`，附"伤害涨得比生命快"的百分比结论；
  5. **公平护栏**——`fairness.reaction_floor` 作为预警下限，逐敌人算 `max(floor, 基础预警 × mode_value(warning))`；同时蓄力上限 = `min(windup_cap_hard, int(mode_value(windup_cap)) + (p-1)//windup_bonus_per_positions)`；
  6. **每幕恢复预算**——`per_act_fraction[d] * 110.0`（"110 生命的角色"），并列出 `recovery.sources`；
  7. **玩家成长对照**——读 `model.player_upgrades_per_chapter` / `player_damage_share`，输出相对首章倍率与 `model.caveat`；
  8. **逐章场地个性**——遍历 `levels["levels"]`，按 `(position, id)` 排序，列 signature / maps / hazards 里的 `ashfall` 幕号 / `altar.name`。
  返回 `"\n".join(lines) + "\n"`。
- **状态与副作用**：只读 `data/difficulty.json`、`data/enemies.json`、`data/levels.json`；无写入、无子进程、不联网。
- **调用例子**：`python3 tools/difficulty_report.py`（打印到 stdout）
- **相关测试 / 调试办法**：输出与 `tests/difficulty.gd` 同源同公式；`docs/README.md` 第 26 行登记了这一页是"**自动生成**"。第 8 节读的 `levels.json` 由 `tools/apply_v06_levels.py` 生成，所以两个工具的链是 `apply_v06_levels.py` → `data/levels.json` → `difficulty_report.py`。

### 5.6 `_load_isolated()`

- **签名**：`def _load_isolated()`
- **功能与适用状态**：把 `tools/` 加进 `sys.path` 并 `import test_isolated`，返回模块对象。**复用隔离流程的接缝**。
- **调用方 / 触发入口**：`run_probe()`。
- **执行原理 / 关键分支**：`sys.path.insert(0, str(ROOT / "tools"))` 后 `import test_isolated`。**副作用是全局的**：`sys.path` 被永久修改（进程生命周期内）。
- **状态与副作用**：修改 `sys.path`；不写文件。注意 `import test_isolated` 会在 `test_isolated` 模块顶层执行（该模块顶层只有常量与 `def`，无危险副作用）。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：源码注释解释了为什么不在本文件里复制一份隔离代码——"复制出来的那份迟早与这里漂移"。

### 5.7 `run_probe() -> list`

- **签名**：`def run_probe() -> list`（**注意：注解与实际不符，见下**）
- **功能与适用状态**：在隔离沙盒里实跑 `tests/metrics_probe.gd`，解析 `METRICS-JSON` / `METRICS-ACT-JSON` / `PROBE-NOTE` 三种行，返回 `(cases, act_rows, notes)` 三个列表。
- **调用方 / 触发入口**：`main()` 的 `--observed` 分支。
- **执行原理 / 关键分支**：
  1. `iso = _load_isolated()` → `iso.find_godot()` → `before = iso.hash_real_user_data()`；
  2. `project, sandbox_name = iso.build_sandbox()`，`sandbox_dir = ~/Library/Application Support/<sandbox_name>`；
  3. `iso.prepare_project(godot, project)`，`errors` 非零 → `raise SystemExit("导入报错 %d 行，中止探针：\n%s" % (errors, output[-2000:]))`；
  4. `iso.run_suite(godot, project, PROBE_SUITE)`（suite = `"metrics_probe"`）；若 `exit != 0 or script_errors or errors` → 收集所有 `PROBE-NOTE:` 行与含 `FAIL:` 的行作为"关键行"，**再**附上完整输出一起抛 `SystemExit`。注释写明了理由：「只给末几行会把自己变成瞎子（上一轮就是这么被自己的截断坑掉的）」；
  5. 重算真实 `user://` 哈希，与 `before` 不同 → `raise SystemExit("真实 user:// 在探针运行期间发生了变化——这是红线，中止")`；
  6. `EMBERWATCH_PROBE_RAW` 为真时把探针原始输出整个打印（成功时原始输出默认丢弃，注释说会导致"为什么这一格没有数据"无从查证）；
  7. 逐行解析：前缀 `"METRICS-JSON: "` → `json.loads` 进 `cases`；`"METRICS-ACT-JSON: "` → 进 `act_rows`；`"PROBE-NOTE: "` → 进 `notes`；
  8. `if not cases: raise SystemExit("探针没有输出任何 METRICS-JSON 行")`；
  9. `finally` 里 `shutil.rmtree` 掉副本与沙盒目录（**即使前面 `SystemExit` 也会清理**）。
- **状态与副作用**：启动 Godot 子进程；写 `/tmp` 与沙盒 `user://`；读真实 `user://`（并断言不变）；**不写任何仓库文件**。不联网。无只读模式。依赖 `tests/metrics_probe.gd` 存在（探针自身 `timeout=900` 由 `run_suite` 提供，内部另有 12000 步安全阀，见 `PROBE-NOTE` 说明）。
- **调用例子**：`python3 tools/difficulty_report.py --observed`、`EMBERWATCH_PROBE_RAW=1 python3 tools/difficulty_report.py --observed`
- **相关测试 / 调试办法**：**注解不准确**——`-> list` 但实际返回的是三元组 `(cases, act_rows, notes)`；`main()` 里按三元组解包。探针实体是 `tests/metrics_probe.gd`（用例扫描 3 难度 × 3 角色 × 3 阶段 × 15 秒；幕扫描 3 难度 × 3 阶段 × 6 幕 × 整幕）。

### 5.8 `_pct(values: list, q: float) -> float`

- **签名**：`def _pct(values: list, q: float) -> float`
- **功能与适用状态**：最近秩（nearest-rank）分位数。
- **调用方 / 触发入口**：`_usage()` 里算 `p95`。
- **执行原理 / 关键分支**：空列表 → `0.0`；否则 `ordered = sorted(values)`，索引 `min(len(ordered) - 1, max(0, int(round(q * (len(ordered) - 1)))))`，返回该元素。复杂度 O(n log n)（排序）。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：这是**报告启发式**的分位数算法，与游戏的任何统计口径无关；注释反复强调阈值"不是游戏规则"。

### 5.9 `_usage(samples: list, numerator: str, denominator: str) -> dict`

- **签名**：`def _usage(samples: list, numerator: str, denominator: str) -> dict`
- **功能与适用状态**：给定样本序列，算占用率的 Mean/P95/Peak 与越阈时长占比。docstring：「给定样本序列，算占用率的 Mean/P95/Peak 与越阈时长占比。」
- **调用方 / 触发入口**：`build_observed()` 的 Constraint Classification 表；`_act_means()`。
- **执行原理 / 关键分支**：逐样本取 `den = float(s.get(denominator, 0.0))`，**只有 `den > 0.0`** 才把 `numerator/den` 记进 `ratios`（除以零样本被静默丢弃）。无有效样本 → `{"n": 0}`。否则返回 `n`、`mean`、`p95`（走 `_pct`）、`peak`、`ge80`（≥0.80 的占比）、`ge90`、`at_cap`（≥0.999 的占比）。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：取占用率的两个组合是 `("n","cap")`（软/硬上限占用）与 `("cost","budget")`（威胁预算占用）；`ge80`/`ge90`/`at_cap` 三列的语义要连 `classify()` 一起读。

### 5.10 `classify(cap_use: dict, budget_use: dict) -> str`

- **签名**：`def classify(cap_use: dict, budget_use: dict) -> str`
- **功能与适用状态**：把"谁在约束出怪"归成 5 个标签。**报告启发式，不是游戏规则**——docstring 原话："阈值只是筛选线索。只有长期/频繁贴近某个上限，才说明它真的在约束；某一帧到过不算。"
- **调用方 / 触发入口**：`build_observed()` 的 Constraint Classification 表。
- **执行原理 / 关键分支**：任一侧 `n == 0` → `"insufficient-samples"`；`cap_high = cap_use["p95"] >= 0.90`、`budget_high = budget_use["p95"] >= 0.90`；两者皆高 → `"dual-bound"`；只 cap → `"cap-bound"`；只 budget → `"budget-bound"`；都不高 → `"neither-bound"`。
- **状态与副作用**：纯计算。阈值 0.90 硬编码在这两个赋值里，报告正文里也把 0.90 写成了文字（改阈值要同时改两处）。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`build_observed()` 会把各类计数汇总成 `分类汇总：cap-bound=N, ...` 一行。

### 5.11 `_act_means(row: dict) -> tuple`

- **签名**：`def _act_means(row: dict) -> tuple`
- **功能与适用状态**：把一条幕级记录压成 5 个标量。docstring：`(逐幕平均敌数, 逐幕平均威胁成本, 逐幕 Cap 占用 P95, 逐幕 Budget 占用 P95)`。
- **调用方 / 触发入口**：`build_act_section()` 的多张表。
- **执行原理 / 关键分支**：`samples = row.get("samples") or []`；`n` 与 `cost` 各自取平均（空列表回 0.0）；`cap_use = _usage(samples, "n", "cap")`、`budget_use = _usage(samples, "cost", "budget")`；返回 `(mean_n, mean_cost, cap_use["p95"] 或 0.0, budget_use["p95"] 或 0.0, len(samples))`。**第 5 个返回值（样本数）没写进 docstring**。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`row["seconds"]` 不在本函数里用，速率归一由调用方单独算。

### 5.12 `_trend_ratio(vals: list) -> str`

- **签名**：`def _trend_ratio(vals: list) -> str`
- **功能与适用状态**：算幕级趋势比值，**基准固定取第 2 幕**，返回 `"N.NN×"` 或 `"—"`。
- **调用方 / 触发入口**：`build_act_section()` 的三张趋势表。
- **执行原理 / 关键分支**：`real = [v for v in vals if v is not None]`；有效值 < 3 条、或 `real[1]` 为假值、或 `real[1] <= 0` → 返回 `"—"`；否则 `"%.2f×" % (real[-1] / real[1])`。docstring 详细解释了为什么不用第 1 幕当基准：第 1 幕是 `duration=0` 的**击杀幕**，窗口长度由"机器人多快打够数"决定，与后面定长幕不是同一种东西——拿它当基准会得到 `early/story 122.61×` 这种数字，测的是"第 1 幕有多短"而不是"压力涨了多少"。**倍率只对同一种幕有意义**，所以基准取第一个定长幕。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`build_act_section()` 里有两个 `real = [v for v in vals if v is not None]` 赋值**算完就没再用**（`ratio = _trend_ratio(vals)` 用的是 `vals`）——死代码，读代码时不必深究。

### 5.13 `build_act_section(act_rows: list) -> list`

- **签名**：`def build_act_section(act_rows: list) -> list`
- **功能与适用状态**：生成 OBSERVED 报告的 `## Per-Act Trend（幕间趋势）` 整节（返回行列表）。docstring：「逐幕趋势：同一章内 幕1→幕6，以及跨章节的早/中/晚。」
- **调用方 / 触发入口**：`build_observed()`。
- **执行原理 / 关键分支**：
  - 先写一段**方法学限制**：幕按**自然推进**获取（跑完当前幕 → 休整里 `next_act()` 推进下一幕），窗口即**整幕**，不再是固定的 40 秒采样（C14 之前那版只采幕首 40 秒，会把爬升段斜率当成整幕平均水平）；速率一律按各幕**实际秒数**归一；未消除的偏差是防御幕里被动机器人不守灯、信标被打掉就提前离开 → 该幕窗口显著偏短；玩家在探针中无敌，敌人照常出场，因此人口与闸门数据有效，**压力体感不在本表范围内**；
  - `if not act_rows:` → 输出「（探针未产出幕级数据）」直接返回；
  - 排序键 `(order.get(r["stage"], 9), r["difficulty"], r["act"])`，`order = {"early":0,"mid":1,"late":2}`；`max_act = max(act)+1`；
  - 四张表：① 平均同屏敌数（按幕）；② 平均威胁成本（按幕）；③ 逐幕闸门占用（P95）与出怪结果——含 `Cap P95`/`Budget P95`/出怪尝试/成功/软上限挡/预算挡/**攻击/秒**/排队挡/样本；④ 攻击吞吐（起手次数/秒）按幕；
  - 表 ③ 里 `rate = float(at.get("started", 0)) / max(0.001, secs)`，`secs = float(r.get("seconds") or 40.0)`；**分母兜底 40.0** 是历史默认值；
  - 每张按幕的表最后都有一列 `幕2→末`，走 `_trend_ratio`；
  - 正文强调「攻击/秒」才是能回答"攻击压力够不够"的指标：`started` 是真实吞吐，`attempts` 与并发挡会被空转放大（被挡的敌人每帧再试一次，那两列是**排队人数**的近似，不是帧计数）。
- **状态与副作用**：纯计算，返回字符串列表；无 I/O。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：产出的表格落到 `docs/generated/difficulty-report.md`（生成物，**不要手改**，手改会在下次生成时丢失）；`docs/design/难度曲线数据表.md` 里也有一条指向它的说明（"实测下限（机器人跑测）在 tests/difficulty.gd 第 11 节"）。

### 5.14 `build_observed(cases: list, act_rows: list = None, probe_notes: list = None) -> str`

- **签名**：`def build_observed(cases: list, act_rows: list = None, probe_notes: list = None) -> str`
- **功能与适用状态**：生成完整的 OBSERVED 报告 Markdown 文本。**运行时实测**报告，与解析式复算严格区分。
- **调用方 / 触发入口**：`main()` 的 `--observed` 分支（`--observed-json` 时不会走到这里）。
- **执行原理 / 关键分支**：
  - 函数内 `import subprocess as _sp`，跑两次 git 子进程取 `rev-parse --short HEAD` 与 `status --porcelain`，据此在 Configuration 表里写 `Git HEAD` 与「工作区 DIRTY（结果不可复现）/ clean」；
  - 章节顺序：**Configuration**（含 4 条"方法学限制"，注明"不得省略"：脚本化保守行为不是手感、**探针让玩家无敌**因此不能回答死亡率/承伤/续航、矩阵只覆盖 3 难度 × 3 角色 × 3 代表章节**不覆盖全部 21 章**、固定种子跨例不可比绝对值）→ **Spawn Composition**（聚合 7 个计数器 + 成功率 + 失败原因占比 + by_source/by_kind/by_combo）→ **Attack Gate（不是出怪约束）**（`attempts`/`started`/`blocked_concurrency`/`blocked_other` + 放行率，并提示并发挡占比高说明"继续加敌人很可能只增加肉墙"）→ **Constraint Classification**（逐用例 `_usage` + `classify`）→ **Raw Case Table** → `lines.extend(build_act_section(act_rows or []))` → **Probe Notes** → **Conclusions**（Observed / Inferred / Unknown / Human Playtest Required 四段固定话术）；
  - 用例标签 `label = "%s/%s/C%d" % (stage, difficulty, character)`，如 `mid/nightmare/C2`；
  - Probe Notes 一节把探针自述的异常分**两类**并给出解读纪律：「提前离开 playing」→ 该章档幕数少于 6，表里的「—」是缺口，**不要当成 0**；「安全阀截断」→ 该幕在 12000 步（400 秒）内没有自然收束，**主因通常是探针机器人自己的 DPS**（它清不掉场上的敌人 → 存活敌人占满威胁预算 → 新敌人出不来 → 击杀配额够不到，自锁），因此**不要把截断读成"这幕打不过"**，它首先说明"这个机器人打不过"；无 notes 时写「（无：所有章档都跑满了全部幕）」；
  - 返回 `"\n".join(lines) + "\n"`。
- **状态与副作用**：启动 `git` 子进程两次（**只读**）；不写文件、不联网。真正的文件写入在 `main()`。
- **调用例子**：无独立入口；`python3 tools/difficulty_report.py --observed --write` 会调它并写 `docs/generated/difficulty-report.md`。
- **相关测试 / 调试办法**：结论区固定声明"任何结论都不能替代真人试玩"；数据源是 `tests/metrics_probe.gd`。**改这个函数后务必重跑 `--observed --write`**，因为 `docs/generated/difficulty-report.md` 是生成物。

### 5.15 `fmt(u)`（内嵌于 `build_observed`）

- **签名**：`def fmt(u)`（源码未声明返回类型）
- **功能与适用状态**：把 `_usage()` 结果格式化成 `"Mean/P95/Peak"` 一段。
- **调用方 / 触发入口**：`build_observed()` 的 Constraint Classification 行构造。
- **执行原理 / 关键分支**：`"%.2f/%.2f/%.2f" % (u["mean"], u["p95"], u["peak"])` if `u.get("n")` else `"—"`。用 `u.get("n")` 的真值判断，因此 **`n == 0` 走 `"—"`**。
- **状态与副作用**：纯格式化。
- **调用例子**：无独立入口（闭包，不可从外部调用）。
- **相关测试 / 调试办法**：与 `pc()` 是一对，两者共用同一个 `n` 判定口径。

### 5.16 `pc(u, k)`（内嵌于 `build_observed`）

- **签名**：`def pc(u, k)`（源码未声明返回类型）
- **功能与适用状态**：把 `_usage()` 结果里的某个占比键格式化成百分比。
- **调用方 / 触发入口**：`build_observed()`（分别以 `"ge80"`、`"ge90"`、`"at_cap"` 调用）。
- **执行原理 / 关键分支**：`"%.0f%%" % (100 * u[k])` if `u.get("n")` else `"—"`。键名由调用方保证存在，**传错键会 `KeyError`**（没有 `.get` 兜底）。
- **状态与副作用**：纯格式化。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：与 `_usage()` 的返回键集耦合；改 `_usage` 的字段名要同步改这里的调用点。

### 5.17 `main()`

- **签名**：`def main()`（源码未声明返回类型；入口 `if __name__ == "__main__": raise SystemExit(main())`）
- **功能与适用状态**：两种模式共用的入口。**命令行工具 + 自检开关**。
- **调用方 / 触发入口**：`if __name__ == "__main__"`。
- **执行原理 / 关键分支**：`argparse`：`--write`、`--check`、`--observed`（help：「在隔离沙盒里实跑探针，输出观测报告（需要 Godot）」）、`--observed-json`（help：「配合 --observed：改为输出原始 JSON，便于二次分析」）。
  - **`--observed` 分支**：`run_probe()` → 把每个 case 的 `samples_raw` 改名成 `_samples`（原始采样可能上千条，不原样打印）→ 若 `--observed-json`：`print(json.dumps({"cases": raw, "acts": act_rows}, ensure_ascii=False, indent=1))` 并 `return 0` → 否则 `build_observed(cases, act_rows, probe_notes)`；`--write` 则 `OBSERVED_TARGET.parent.mkdir(parents=True, exist_ok=True)` 后写入，打印 `写入 <相对路径>（N 行）`，`return 0`；否则 `print(text)` 后 `return 0`。
  - **默认（ANALYTICAL）分支**：`text = build_report()`；`--write` → 写 `docs/design/难度曲线数据表.md` 并打印行数，`return 0`；`--check` → `if not TARGET.exists() or TARGET.read_text() != text:` → 打印 `docs/design/难度曲线数据表.md 已过期：请运行 python3 tools/difficulty_report.py --write` 并 **`return 1`**；一致则打印「难度曲线数据表与数据一致」，`return 0`；都没有则 `print(text)`，`return 0`。
  - 注意：`--check` 与 `--write` 同时给时 `--write` 先命中（`return 0`），`--check` 被跳过；`--observed` 与 `--check` 同给时 `--observed` 优先。
- **退出码语义**：`0` 正常；`1` **只在** ANALYTICAL 的 `--check` 检测到文档过期时返回。`--observed` 走的是 `SystemExit`（退出码 1 + 消息）而不是返回值。
- **状态与副作用**：`--write` 写 `docs/design/难度曲线数据表.md` 或 `docs/generated/difficulty-report.md`；`--observed` 启动 Godot 子进程、读写临时目录、再启动 git 子进程；**`--check` 只读**（但要求目标文档已存在）；都不联网。
- **调用例子**（与源码 argparse 逐字一致）：
  - `python3 tools/difficulty_report.py` —— 打印 ANALYTICAL 表格
  - `python3 tools/difficulty_report.py --write` —— 写 `docs/design/难度曲线数据表.md`
  - `python3 tools/difficulty_report.py --check` —— 文档过期返回 1（本索引扫描时实跑：输出「难度曲线数据表与数据一致」，exit=0）
  - `python3 tools/difficulty_report.py --observed` —— 跑隔离沙盒并打印
  - `python3 tools/difficulty_report.py --observed --write` —— 写 `docs/generated/difficulty-report.md`
  - `python3 tools/difficulty_report.py --observed --observed-json` —— 输出原始 JSON
- **相关测试 / 调试办法**：`docs/README.md` 第 26 行明确登记 `--check` 的行为；`tests/difficulty.gd` 用同一份数据与同一套公式做断言，两者互为交叉验证。`docs/design/难度曲线数据表.md` 与 `docs/generated/difficulty-report.md` **都必须视为生成物**，不要手改。

---

# 6 tools/pacing_report.py（7 个函数）

**为什么要读这个文件**：它是"每章 25~35 分钟"这个目标的复算入口，产物 `docs/design/章节节奏表.md` 是章节长度的**唯一权威**。模型口径全部写在模块 docstring 里（**预测，不是实测**）：

```
dps        = player_damage / player_interval   —— 开局构筑，不含升级/暴击/穿透
warden     = 守卫基础生命 × 章节 scale × warden.hp_scale / dps
duel 下限  = first + interval × (oaths - 1) + windup × oaths   —— 钟声是设计好的时钟
章节时长   = 目标达成时间 + 守卫时间（声明了守卫的章节必须打到守卫倒下）
目标达成   = survive/defend 取 max(duration, kills × kill_seconds)；purge 取 kills × kill_seconds
```

模块顶层就把数据读进来了：`PACING = data/pacing.json`、`ENEMIES = data/enemies.json`、`MODEL = PACING["model"]`、`TARGETS = PACING["targets"]`、`DPS = MODEL["player_damage"] / MODEL["player_interval"]`。**顶层 I/O 意味着 import 本模块就会读文件。**

### 6.1 `chapters()`

- **签名**：`def chapters()`（源码未声明返回类型）
- **功能与适用状态**：把三条路线的剧情文件拼成一个章节列表。数据加载函数。
- **调用方 / 触发入口**：`main()`。
- **执行原理 / 关键分支**：`for name in ["story_lan.json", "story_yin.json", "story_suo.json"]`，逐个 `json.loads((ROOT / "data" / name).read_text(encoding="utf-8"))` 并 `extend`。顺序是 **lan → yin → suo**（注意 `apply_v06_levels.load_chapters()` 的顺序是 lan → suo → yin，两者不同；因为只是拼列表，顺序不影响结果，但对比阅读时会困惑）。
- **状态与副作用**：只读 `data/story_*.json`（显式 `encoding="utf-8"`，比 `difficulty_report.load()` 稳）；无写入、无子进程、不联网。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：这三个文件同时是 `tools/apply_v05_acts.py` 的**写**目标——所以跑过 `apply_v05_acts.py` 之后必须重跑本脚本，否则节奏表是旧的。

### 6.2 `act_seconds(act, chapter=None)`

- **签名**：`def act_seconds(act, chapter=None)`
- **功能与适用状态**：算单幕的**预测**秒数。节奏复算的核心函数。docstring（见下）：「单幕的预测秒数：与 tests/pacing.gd 同一套公式。」
- **调用方 / 触发入口**：`main()`（对每章每一幕调用）。
- **执行原理 / 关键分支**：先 `act = _merged(act, chapter)`；`kind = str(act.get("kind", "survive"))`；
  - `kind == "duel"` → 直接 `return duel_seconds(act)`（**不叠加守卫**）；
  - 否则 `kills = int(act.get("kills", 0) or 0)`、`duration = float(act.get("duration", 0) or 0)`、`by_kills = kills * MODEL["kill_seconds"]`；
  - `purge` → `base = by_kills`；`defend` → `base = duration`；其它（含 `survive`）→ `base = max(duration, by_kills)`；
  - 返回 `base + warden_seconds(act)`。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：**docstring 位置有问题**——那行字符串被放在 `act = _merged(act, chapter)` **之后**，所以它只是个被丢弃的表达式，`act_seconds.__doc__` 实际是 `None`（已用 `ast.get_docstring` 核实）。功能无影响，但用 `help()` / IDE 悬浮看不到这段说明。`tests/pacing.gd` 用同一套公式做断言，所以这里的口径必须与游戏一致。

### 6.3 `_merged(act, chapter)`

- **签名**：`def _merged(act, chapter)`
- **功能与适用状态**：幕没声明 `bell`/`target`/`warden`/`scale` 时回落到章级 `objective` 的同名键。docstring：「幕没有声明 bell/target/warden 时回落到章级声明：决斗幕与收尾幕用的是同一套对象。」
- **调用方 / 触发入口**：`act_seconds()`。
- **执行原理 / 关键分支**：`if not chapter: return act`（**返回同一对象，不是副本**）；否则 `merged = dict(act)` 浅拷贝，对 `["bell","target","warden","scale"]` 四个键做「键不在 merged 且键在 `chapter["objective"]` 里则补上」。
- **状态与副作用**：纯计算；浅拷贝意味着补进来的 `bell`/`target` 仍是章级对象本身，**下游若原地改它会污染章级数据**（`duel_seconds` 只读，所以目前安全）。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：注意 docstring 只提了 3 个键，实际处理 **4 个**（含 `scale`）。

### 6.4 `duel_seconds(act)`

- **签名**：`def duel_seconds(act)`
- **功能与适用状态**：算决斗幕的预测秒数 = 钟声下限 + 打倒目标的时间。
- **调用方 / 触发入口**：`act_seconds()`（`kind == "duel"`）。
- **执行原理 / 关键分支**：`bell = act.get("bell") or {}`，**空则 `return 0.0`**（决斗幕没有钟就按 0 秒算——不是报错）。否则：
  - `oaths = int(bell.get("oaths", 3))`；
  - `floor = first(默认 4.0) + interval(默认 9.0) × (oaths - 1) + windup(默认 2.4) × oaths`；
  - 目标 HP = `ENEMIES[kind].hp`（`kind` 默认 `"brute"`，hp 默认 100）× `act.scale`（默认 1.0）× `target.hp_scale`（默认 1.0）× `MODEL["elite_hp_multiplier"]`；
  - 返回 `floor + hp / DPS`。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`apply_v05_acts.tune_duel()` 就是**反着用这个公式**把 `hp_scale` 调到"决斗幕约 210 秒"——两个文件必须一起改，否则节奏表会与数据对不上。

### 6.5 `warden_seconds(act)`

- **签名**：`def warden_seconds(act)`
- **功能与适用状态**：算收尾幕守卫的预测击杀时间。
- **调用方 / 触发入口**：`act_seconds()` 末尾。
- **执行原理 / 关键分支**：`kind = str(act.get("warden_kind", "none"))`；`kind in ("none", "")` → `return 0.0`；否则 `hp = ENEMIES[kind].hp`（默认 100）× `act.scale` × `act.warden_hp`（默认 1.0），返回 `hp / DPS`。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`act.warden_hp` 由 `apply_v05_acts.build_acts()` 按"目标 35 秒（boss 45 秒）"反推写入；本函数是它的复算对侧。

### 6.6 `story_seconds(chapter)`

- **签名**：`def story_seconds(chapter)`
- **功能与适用状态**：算过场阅读时间（秒）。docstring 记录了它的由来：v0.5 验收反馈"节奏表里每章过场只有 15~41 秒"，查因是这里只数了章节台词、**没数幕间节拍**（每章 6 幕、每幕 3 条）；玩家实际读到的字比表里的多一倍以上，表却没算，等于把叙事量少报了一半。现在按同一个阅读速度一起计入。
- **调用方 / 触发入口**：`main()`。
- **执行原理 / 关键分支**：累加**字符数**（不是行数）：
  - 章级 `lines` 与 `outcome_lines` 里每个 dict 的 `text`；
  - `variants[].lines_add[]` 的 `text`；
  - 每幕 `(chapter["objective"]["acts"][i]).after[]` 的 `text`（**幕间节拍**）；
  - 每幕 `after_if[].lines_add[]` 的 `text`；
  - 非 dict 条目（如纯字符串）**静默跳过**；
  - 最后 `total / MODEL["reading_chars_per_second"]`。
  复杂度 O(文本条目数)。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：产物表格里『过场』一列的口径说明直接写在这段逻辑对应处；改 `data/pacing.json` 的 `reading_chars_per_second` 会整体缩放这一列。

### 6.7 `main() -> int`

- **签名**：`def main() -> int`（入口 `if __name__ == "__main__": raise SystemExit(main())`）
- **功能与适用状态**：复算全部 21 章并**无条件写入** `docs/design/章节节奏表.md`。给开发者跑的数据复算工具。
- **调用方 / 触发入口**：`if __name__ == "__main__"`。**无 argparse、不接受任何参数、没有 `--check`。**
- **执行原理 / 关键分支**：
  - `rest = float(targets["rest_seconds"])`；遍历 `chapters()`：`acts = chapter["objective"].get("acts") or [{}]`（缺省给一个空幕占位，避免除零）；`seconds = [act_seconds(act, chapter) for act in acts]`；`rest_total = rest * max(0, len(acts) - 1)`（**幕间休整次数 = 幕数 - 1**）；`combat = sum(seconds)`；`story = story_seconds(chapter)`；按 `str(chapter.get("route"))` 累加进 `routes`；
  - 每章行记录 `id/title/acts/combat/rest/story/total/longest/shortest/maps`（`maps` 取各幕 `map` 或 `"-"`）；
  - 拼 markdown：标题 + 口径行 + 目标行 + 章节表 + 「路线合计」表（`combat / total` 百分比）+ 三条路线总分钟数 + 「## 已知偏差」5 条（未计走位/闪避/失误 → 拉长；未计升级/暴击/穿透/道具/休整增益 → 缩短；两者方向相反量级未知，**本表只能用于章节之间横向比较**；**真人试玩仍是空白**；首轮机器跑测只覆盖单章）；
  - `(ROOT / "docs/design/章节节奏表.md").write_text("\n".join(lines) + "\n", encoding="utf-8")`；
  - `print(f"已更新 docs/design/章节节奏表.md（{len(rows)} 章，合计 {grand / 60:.0f} 分钟）")`；`return 0`。
  - 注意：`targets = PACING["targets"]` 在函数开头重新取了一次（模块顶层 `TARGETS` 已有同一值），`TARGETS` 实际未被使用。
- **状态与副作用**：**写 `docs/design/章节节奏表.md`（每次运行都覆盖，无备份、无只读模式）**；只读 `data/pacing.json`、`data/enemies.json`、`data/story_{lan,yin,suo}.json`；无子进程、不联网。
- **调用例子**：`python3 tools/pacing_report.py`（无参数）
- **相关测试 / 调试办法**：`tests/pacing.gd` 用同样的 `data/pacing.json` 与同一套公式做断言（它还会读 `data/levels.json` 校验关卡个性）；对比两侧数字不一致就说明公式被单侧改动了。想让节奏表保持新鲜，跑 `apply_v05_acts.py` 之后必须重跑本脚本。

---

# 7 tools/apply_v05_acts.py（5 个函数）

**为什么要读这个文件**：它是 v0.5 多幕结构的**唯一生成器**——把 21 个章节从"一章一段"改写成"一章六幕"，每幕一个独立目标段。用户要求是「每章 25~35 分钟、每段 4~6 分钟、阶段目标/出怪/场地机关/战斗事件/角色能力协同/休整抉择都要变，且不能只是把 duration 调大、不能让玩家原地等」，由此定下两条设计原则：

- **时长必须是目标的结果而不是目标本身**：每幕有自己的击杀/守护要求、出怪间隔与压力曲线、场地机关与事件表；
- **5 分钟的"守着"不是空等**：一幕里 4~6 个事件、精英、以及幕内逐渐收紧的出怪间隔。

结构上是"统一框架 + 每章个性化"：`FRAMEWORK` 给 6 种幕角色的数值形状（全章共用），`ARCS` 给每章 6 幕的名字、说明、场地机关、敌群增补与角色能力协同（**这一层是逐章手写的，占了这个 65 KB 文件绝大部分**）。

模块级常量：`FILES`（lan/yin/suo 三个 `data/story_*.json`）、`FRAMEWORK`、`ROLE_EVENTS`、`ARCS`、`MAP_ROTATION`（第 74 行）、`ENEMIES`（第 76 行读 `data/enemies.json`）、`DPS = 18.0 / 0.55`（第 77 行，**硬编码**，与 `data/pacing.json` 的 model 是两套独立来源）、`PACING_ELITE = 2.5`（第 78 行，同样硬编码）、`AFTER`（第 80 行）、`FINAL_BEATS`（第 650 行）、`AFTER_VARIANTS`（第 677 行）、`DUEL_ACT_SECONDS = 210.0`、`DUEL_BELL`。

`FRAMEWORK` 的时长口径注释很关键（**预测，不是实测**）：只有 `duration` 之和 = 1440 秒那部分是"计时型幕"；一章的预测时长还要加上开场幕（62 × 2.2 ≈ 136 秒，无 duration）、收尾幕守卫（约 35~45 秒）、5 次幕间休整（5 × 35 = 175 秒，**模型假设**），合计约 1786 秒 ≈ 29.8 分钟。注释明确写：「**唯一权威是 tools/pacing_report.py 复算出的 docs/design/章节节奏表.md**」。

### 7.1 `_events_for(chapter: dict, role: str, act_events: list) -> list`

- **签名**：`def _events_for(chapter: dict, role: str, act_events: list) -> list`
- **功能与适用状态**：算一幕的事件表。docstring：「幕的事件 = 框架事件（按幕角色）+ 章节自己的事件（按顺序分配到各幕）。章节事件原本写的是"整章时间轴"，多幕之后会全部挤在第一幕，所以这里重新分配。」
- **调用方 / 触发入口**：`build_acts()`（每幕调用一次）。
- **执行原理 / 关键分支**：遍历 `ROLE_EVENTS.get(role, [])`，每条 `dict(event)` 浅拷贝；**若 `copy["pool"] == []`**（框架事件用空 list 表示"用章级池"占位），则替换成 `chapter["objective"]["pool"][:3] or ["crawler"]`（**取前 3 种且非空兜底**）；然后把该幕分到的 `act_events` 追加进来；最后 `sorted(result, key=lambda e: float(e.get("at", 0)))` 按 `at` 升序。复杂度 O(n log n)。
- **状态与副作用**：纯计算（会替换 event 的 `pool` 字段，但作用在拷贝上）。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：产出的 `events` 数组由 `scripts/systems/story_graph.gd` 读取；`tests/acts.gd` 断言幕结构。空 `pool` 的约定（`[]` 表示继承章级池）是框架事件里的隐式契约，手写 `ARCS` 时不要写非空 pool 来"占位"。

### 7.2 `build_acts(chapter: dict) -> list`

- **签名**：`def build_acts(chapter: dict) -> list`
- **功能与适用状态**：为单章构造完整的 6 幕列表。本文件的**核心函数**。
- **调用方 / 触发入口**：`apply()`。
- **执行原理 / 关键分支**：
  - `arc = ARCS.get(str(chapter.get("id")))`；`None` → **`raise KeyError("ARCS 缺少章节：" + str(id))`**（硬失败，不静默跳过）；
  - 6 个角色固定为 `["opening", "advance", "hold", "press", "break", "finale"]`；
  - **章节剧情事件分配**：`buckets = [[] for _ in range(6)]`，`chapter["story_events"]` 的第 `i` 条进 `buckets[(i % 5) + 1]`——即铺到**第 2~6 幕**，**开场幕保留框架事件**（注释：避免一上来就念台词）；
  - 逐幕从 `FRAMEWORK[role]` 取 `kind/duration/kills/cap/spawn_interval/scale/elite`；`spec["scale"] = round(shape.scale × objective.scale, 3)`；`elite_at = int(duration × 0.45)` 或 60（duration 为 0 时）；`elite > 0` 才写 `elite` 键；
  - **目标类型必须和场上真实存在的对象一致**（注释原话）：
    - `kind == "defend"` 但章里既没有 `objective.beacon` 也没有 `objective.lamps` → 改成 `"survive"`（没有灯芯的章节不该出现"守灯"幕）；
    - `role == "break"` 且章里有 `objective.bell` → 改成 `"duel"`（没有誓言钟的章节不该出现"决斗"幕）；
  - **守卫（warden）**：`shape.warden` 为真时，`warden_kind` 取 `objective.warden.kind`（缺省 `"brute"`），若为 `""`/`"none"` 则**回落到 `objective.target.kind`**（章只声明了决斗目标而没有守卫时，收尾战用同类敌人当守卫）；同时把 `spec["hazard"]` 置 `"none"`；
    - `warden_hp` 按"目标时长"反推：`target_seconds = 45.0 if warden_kind == "boss" else 35.0`（注释：boss 自带三阶段状态机，倍率给低一档）；`spec["warden_hp"] = round(target_seconds × DPS / max(1.0, base_hp × spec["scale"]), 2)`；
  - `pool = base_pool`（章级 `objective.pool`）；`pool_add` 有则加 `spec["pool_add"]`；
  - `map = env.get("map", MAP_ROTATION[i])`；`hazard = env.get("hazard", "ashfall" if i in (3, 4) else "none")`——**注意这行会覆盖前面 warden 分支设的 `"none"`**，即守卫幕的 hazard 最终由 `i in (3,4)` 决定（收尾幕 `i = 5`，所以是 `"none"`；但如果收尾幕被 `env` 显式指定 hazard 则以 `env` 为准）；
  - `kit`（角色能力协同）写成 `{"note":..., "gain":...}`；`role == "hold"` 且章有 `lamps` → `spec["lamps_required"] = 1`；
  - `spec["events"] = _events_for(chapter, role, buckets[i])`；
  - **幕间节拍 `after`**：`beat = AFTER[chapter.id]`；`i < len(beat)` 时取 `entry = beat[i]`，支持**单条 `(who, text)`** 或**三条的列表**（`lines = [entry] if isinstance(entry[0], str) else list(entry)`，这是 v0.5 反馈"故事太短"之后中段幕统一写三条的产物：战斗后果 / 旁人回应 / 伏笔），转成 `[{"who","text"}]`；`i == len(beat)` 时（收尾幕）用 `FINAL_BEATS[chapter.id]`——因为收尾幕没有休整页了，这一条由章节结尾的过场读出；
  - **`after_if`**：遍历 `AFTER_VARIANTS[chapter.id]` 的 `(act_index, flag, vwho, vtext)`，`act_index == i` 才追加 `{"if": {"flags": [flag]}, "lines_add": [{"who","text"}]}`（条件化台词，注释强调"只有读者，没有写者——它不写旗标、不改关系，因此不可能影响九种结局的可达性"）；
  - 复杂度 O(6 + 章节事件数 + 变体数)。
- **状态与副作用**：纯计算，不改 `chapter` 本身（除了浅读）；返回新的幕列表。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：产物写入 `data/story_*.json` 的 `objective.acts`，由 `scripts/systems/story_graph.gd` 读取（第 205/621/643/653/843 行都在处理 `acts`），`tests/acts.gd` 断言其结构。**改 FRAMEWORK 或 ARCS 后必须重跑 `tools/pacing_report.py`**（模块注释明确写了这一点）。

### 7.3 `tune_duel(chapter: dict) -> None`

- **签名**：`def tune_duel(chapter: dict) -> None`
- **功能与适用状态**：把决斗章的钟与目标耐久调到"决斗幕约 `DUEL_ACT_SECONDS = 210.0` 秒"。docstring：「钟的层数与间隔决定下限（这是设计好的时钟），目标耐久补足剩下的部分。」
- **调用方 / 触发入口**：`apply()`（每章先调它、再 `build_acts`——顺序不能反，因为 `build_acts` 会读 `objective`）。
- **执行原理 / 关键分支**：`objective = chapter.get("objective", {})`；**没有 `objective.bell` 就直接 `return`**（无钟就不是决斗章）；否则 `bell = dict(objective["bell"])`，`bell.update(DUEL_BELL)`（`DUEL_BELL = {"oaths": 6, "interval": 15.0, "first": 6.0, "windup": 3.6, "break_fraction": 0.05}`——**整体覆盖**章级钟参数），写回 `objective["bell"]`；算下限 `floor = first + interval × (oaths-1) + windup × oaths`；`per_unit = max(1.0, base_hp × scale × PACING_ELITE)`；`target["hp_scale"] = round(max(1.0, (210.0 - floor) × DPS / per_unit), 2)`，写回 `objective["target"]`。
- **状态与副作用**：**原地修改传入的 `chapter["objective"]`**（`bell` 与 `target` 两个键被覆盖）；不返回值。无 I/O。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`tools/pacing_report.duel_seconds()` 是这条公式的复算对侧——`hp_scale` 反推得对不对，要看节奏表里决斗幕的时长是否接近 210 秒。`PACING_ELITE = 2.5` 与 `DPS = 18.0/0.55` 都是硬编码，与 `data/pacing.json` 的 model 各自独立，**改一处不会自动同步**。

### 7.4 `apply() -> int`

- **签名**：`def apply() -> int`
- **功能与适用状态**：把新幕结构写回三个剧情文件，返回变更计数。**一次性迁移脚本的主写入流程**（可重复运行，幂等）。
- **调用方 / 触发入口**：`main()` 的默认（无 `--check`）分支。
- **执行原理 / 关键分支**：
  - 遍历 `FILES`（`lan`/`yin`/`suo` → `data/story_lan.json` 等），用 `json.loads(..., object_pairs_hook=collections.OrderedDict)` 载入以**保持键序**（否则整文件重排，评审时看不出改了什么）；
  - 逐章：先 `tune_duel(chapter)`（改 `objective.bell`/`objective.target`），再 `acts = build_acts(chapter)`；
  - `objective = chapter.setdefault("objective", OrderedDict())`；**变更加计**：`if objective.get("acts") != acts: changes += 1`（只有 `acts` 真的不同才计数）；写 `objective["acts"] = acts`；`objective.pop("phases", None)`（清掉 v0.4 遗留下来的旧字段）；
  - **事件搬家**：`if chapter.get("events"):` → `chapter["story_events"] = list(chapter["events"])`、`chapter["events"] = []`、`changes += 1`。注释说明了原因：章级事件是"素材库"，每幕从这里取自己那几条；顶层 `events` 必须清空，否则会回到 v0.4 那样"一开场全放完"；
  - 序列化：`json.dumps(chapters, ensure_ascii=False, indent=2) + "\n"`，然后用正则 `re.sub(r"\[\s*\n\s*(-?[\d.]+),\s*\n\s*(-?[\d.]+)\s*\n\s*\]", r"[\1, \2]", text)` 把**两元素数值数组**压回单行（免得每个坐标对都撑成三行）；
  - `path.write_text(text, encoding="utf-8")`——**三个文件各自整体重写**；
  - 返回 `changes`。
- **状态与副作用**：**直接改写 `data/story_lan.json`、`data/story_yin.json`、`data/story_suo.json`**（三个 300 KB 级文件，`ensure_ascii=False` 保留中文）；**无备份、无 dry-run**。纯文本处理，无子进程、不联网。
- **调用例子**：无独立入口；`python3 tools/apply_v05_acts.py` 会调它。
- **相关测试 / 调试办法**：`changes == 0` 就说明"已经是目标状态"，所以**重跑是安全的**（`main()` 会打印「幕数据已经是目标状态，没有改动（脚本可重复运行）」）。产物被 `tests/acts.gd` 与 `scripts/systems/story_graph.gd` 消费；跑完记得重跑 `tools/pacing_report.py`。

### 7.5 `main() -> int`

- **签名**：`def main() -> int`（入口 `if __name__ == "__main__": sys.exit(main())`）
- **功能与适用状态**：命令行入口，两种模式。**一次性迁移脚本 + 覆盖自检**。
- **调用方 / 触发入口**：`if __name__ == "__main__"`。
- **执行原理 / 关键分支**：`argparse` 只有 `--check`。
  - **`--check`**：遍历 `FILES.values()` 里每个章节，`str(chapter["id"]) not in ARCS` 就收进 `missing`；打印 `设计表覆盖 {len(ARCS)} 章；缺少：{missing or '无'}`；**`return 1 if missing else 0`**。注意它**只报告覆盖情况**，不比较文件内容是否已是目标状态、也不写任何文件——所以 `--check` 通过并不意味着 `apply()` 无事可做。
  - **无参**：`changes = apply()`；`changes == 0` → 打印「幕数据已经是目标状态，没有改动（脚本可重复运行）」；否则打印 `已写入 {len(ARCS)} 章的幕结构，{changes} 处变更`；`return 0`。
- **退出码语义**：`0` 正常（含"无改动"）；`1` 只在 `--check` 发现 `ARCS` 缺章时返回。`build_acts` 抛的 `KeyError` 会带栈回溯退出（退出码 1）。
- **状态与副作用**：无参时**写三个剧情 JSON**；`--check` 是**只读**（只读三个 JSON 与内存里的 `ARCS`）。不联网、无子进程。
- **调用例子**：`python3 tools/apply_v05_acts.py`、`python3 tools/apply_v05_acts.py --check`（本索引扫描时实跑：输出「设计表覆盖 21 章；缺少：无」，exit=0）
- **相关测试 / 调试办法**：`--check` 的定位是"CI/自检用"（本仓库无 CI，实际是提交前手跑）；`docs/design/章节幕结构.md` 记录幕结构设计。`ARCS` 有 21 个键，与 `data/` 里的 21 章一一对应。

---

# 8 tools/apply_v06_levels.py（7 个函数）

**为什么要读这个文件**：它单独生成 `data/levels.json`（每章的**场地个性**：逐幕地图主题、逐幕落焰、余烬祭坛）。源码 docstring 解释了为什么不直接改 `story_*.json`：

1. 三个剧情文件加起来 300 KB 且格式不统一（同一类数组有的单行有的多行），任何"读进来再写回去"的处理都会产生整文件重排的大 diff，评审时看不出改了什么；
2. 关卡设计与剧情文本是两类改动，混在一起以后无法单独回退；
3. `data/levels.json` 是**一份可以逐行读的表**，`StoryGraph` 在 `mission_for()` 里合并它，章节 JSON 保持原样。

所以本脚本**只写 `data/levels.json`，不碰任何剧情文件**。

v0.5 的问题（`why` 字段里写明）：21 章共用同一套幕骨架——第 1 幕恒为 `plain`、第 3 幕恒为 `frostfield`、第 4 幕恒为 `wind`、第 5 幕恒为 `mire`、第 6 幕恒为 `wind`，落焰恒定落在第 4/5 幕。也就是说每一章的**地面与场地机关完全一样**，章节差异只体现在文本、敌种和数值上。本文件让每章有 4/6 幕落在自己的签名主题上，落焰密度随章节位置增长。

模块级常量：`SIGNATURE`（21 章 × `(主题, 理由)`，理由都写了"为什么是这张图"）、`THEMES = ["plain", "frostfield", "mire", "wind"]`、`HAZARD_BY_POSITION`、`ALTARS`（10 章的祭坛，`charge`/`risk`/`boon`/`text`/`name`）。

### 8.1 `act_maps(signature: str, position: int) -> list`

- **签名**：`def act_maps(signature: str, position: int) -> list`
- **功能与适用状态**：给 6 幕排地图主题。docstring：「签名主题占 4 幕，另外 2 幕是与它不同的对照主题。第 1 幕与收尾幕一定是签名主题——开场与收尾决定玩家记住哪张图。对照主题按章节位置轮换，因此三张不同的图不会总落在同样的幕上。」
- **调用方 / 触发入口**：`build()`。
- **执行原理 / 关键分支**：`others = [t for t in THEMES if t != signature]`（3 个）；`contrast_a = others[(position - 1) % len(others)]`、`contrast_b = others[position % len(others)]`；返回 `[signature, signature, contrast_a, signature, contrast_b, signature]`——签名主题落在第 **1/2/4/6** 幕，对照主题落在第 3/5 幕。`position` 轮换使不同章节的对照图错开。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`data/levels.json` 的 `rules.act_map_pattern` 字段把这条规则写成了给读者看的文字；`tests/pacing.gd` 第 369 行的注释提到"v0.6.0 起第一幕的主题可能来自 data/levels.json 的关卡个性覆盖"。

### 8.2 `act_hazards(position: int, total_acts: int = 6) -> list`

- **签名**：`def act_hazards(position: int, total_acts: int = 6) -> list`
- **功能与适用状态**：给每一幕标是否落焰。
- **调用方 / 触发入口**：`build()`（`total_acts` 传实际幕数 `len(acts)`）。
- **执行原理 / 关键分支**：`wanted = set(HAZARD_BY_POSITION.get(position, [3]))`（缺省位置按 `[3]`）；返回 `["ashfall" if i in wanted and i < total_acts else "none" for i in range(total_acts)]`——**0 起算**，且 `i < total_acts` 这道保护让"位置 5/6 有第 5 幕落焰"在幕数不足时自动退化。密度规律（`HAZARD_BY_POSITION`）：位置 1~2 → 1 幕；3~4 → 2 幕；5~6 → 3 幕，即"灰潮越深，火与灰落得越密"。
- **状态与副作用**：纯计算。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`build_document()` 会把 `HAZARD_BY_POSITION` 原样写进 `rules.hazard_by_position`，所以改常量会同时改文档字段。

### 8.3 `build(chapters: list) -> dict`

- **签名**：`def build(chapters: list) -> dict`
- **功能与适用状态**：逐章算 `levels` 条目。
- **调用方 / 触发入口**：`build_document()`。
- **执行原理 / 关键分支**：对每章取 `cid = chapter["id"]`、`position = int(chapter.get("index", 1))`（**缺省 1**）；`signature, reason = SIGNATURE.get(cid, ("plain", "未指定，使用标准战场"))`；`acts = chapter["objective"]["acts"]`；条目字段 `position` / `signature` / `signature_reason` / `maps = act_maps(signature, position)[: len(acts)]`（**按实际幕数截断**）/ `hazards = act_hazards(position, len(acts))`；`ALTARS.get(cid)` 有值则补 `altar` 子字典，其中 `wave_every` 固定 `7.0`、`wave_count` 固定 `2`、`hint` 是拼出来的「站进符文圈不要离开；充能期间受伤 ×%.1f」。返回 `{cid: entry}`。
- **状态与副作用**：纯计算（读传入的 chapters）。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：**依赖 `chapters` 里已经有 `objective.acts`**——所以必须先跑 `tools/apply_v05_acts.py` 再跑本脚本，否则 `acts` 为空、`maps`/`hazards` 会退化成空列表。

### 8.4 `load_chapters() -> list`

- **签名**：`def load_chapters() -> list`
- **功能与适用状态**：读三个剧情文件并拼接。
- **调用方 / 触发入口**：`build_document()`。
- **执行原理 / 关键分支**：`for name in ["story_lan.json", "story_suo.json", "story_yin.json"]`，`result += json.loads((ROOT / "data" / name).read_text())`。顺序是 **lan → suo → yin**（与 `pacing_report.chapters()` 的 lan → yin → suo 不同；因为最终按 `id` 建字典、按 `position` 排序，顺序不影响结果）。**没有传 `encoding`**（同 `difficulty_report.load()`）。
- **状态与副作用**：只读 `data/story_*.json`；无写入、无子进程、不联网。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：这些文件同时是 `apply_v05_acts.py` 的写目标，所以两个迁移脚本有先后依赖。

### 8.5 `build_document() -> dict`

- **签名**：`def build_document() -> dict`
- **功能与适用状态**：组装要写进 `data/levels.json` 的完整文档对象。
- **调用方 / 触发入口**：`main()`。
- **执行原理 / 关键分支**：`chapters = load_chapters()`；`positions = sorted({int(c.get("index", 1)) for c in chapters})`——**算了但从未使用**（死变量）；返回 dict，字段：
  - `version: 1`；
  - `summary`：说明这是 v0.6.0 的场地个性、由本脚本生成、`StoryGraph.mission_for()` 合并、**章节 JSON 不被修改**（含理由）；
  - `why`：v0.5 的 21 章共用骨架问题 + 本文件带来的改变；
  - `rules`：`act_map_pattern`、`hazard_by_position`（`{str(k): v for k, v in sorted(HAZARD_BY_POSITION.items())}`）、`hazard_note`、`altar_note`（说明祭坛只在 10 章出现、位置缺省时由主控制器按主灯/场地中心推导，避免压住任务目标）；
  - `levels`：`{k: levels_sorted(k, v) for k, v in sorted(build(chapters).items())}`——按章 id 排序。
- **状态与副作用**：只读 `data/story_*.json`；无写入。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：`--check` 比较的是 `json.dumps(build_document(), ...)` 与磁盘文件全文，所以**任何字段顺序变化都会判为"不一致"**；`version` 字段目前恒为 1，没有迁移逻辑。

### 8.6 `levels_sorted(_key, value)`

- **签名**：`def levels_sorted(_key, value)`
- **功能与适用状态**：**恒等函数**，`return value`。
- **调用方 / 触发入口**：`build_document()` 里的字典推导。
- **执行原理 / 关键分支**：没有分支，没有排序也没有过滤。存在的意义只是给"排序后逐项构造"一个可读的名字——真正的排序由外层 `sorted(build(chapters).items())` 完成。参数名 `_key` 下划线开头是"有意不用"的约定。
- **状态与副作用**：无。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：读代码时不要以为这里藏着排序规则；想改每章字段顺序就该改 `build()`。

### 8.7 `main() -> int`

- **签名**：`def main() -> int`（入口 `if __name__ == "__main__": raise SystemExit(main())`）
- **功能与适用状态**：命令行入口，两种模式。**数据生成工具 + 完整只读自检**。
- **调用方 / 触发入口**：`if __name__ == "__main__"`。
- **执行原理 / 关键分支**：`argparse` 只有 `--check`。先无条件 `document = build_document()`、`target = ROOT / "data" / "levels.json"`、`text = json.dumps(document, ensure_ascii=False, indent=2) + "\n"`。
  - **`--check`**：`target` 不存在 → 打印「缺少 data/levels.json」`return 1`；`target.read_text() != text`（**全文严格比较**）→ 打印「data/levels.json 与生成器不一致：请运行 python3 tools/apply_v06_levels.py」`return 1`；一致 → 打印 `data/levels.json 与生成器一致（%d 章）`，`return 0`；
  - **无参**：`target.write_text(text)`，打印 `写入 data/levels.json（%d 章，%d 个祭坛）`（祭坛数用 `sum(1 for v in document["levels"].values() if "altar" in v)` 现算），`return 0`。
- **退出码语义**：`0` 成功/一致；`1` `--check` 失败（文件缺失或内容不一致）。
- **状态与副作用**：无参时**只写 `data/levels.json`**；`--check` **完全只读**（但仍会读三个剧情文件）；不联网、无子进程。
- **调用例子**：`python3 tools/apply_v06_levels.py`、`python3 tools/apply_v06_levels.py --check`（本索引扫描时实跑：输出「data/levels.json 与生成器一致（21 章）」，exit=0）
- **相关测试 / 调试办法**：产物被 `StoryGraph.mission_for()` 合并，并被 `tests/difficulty.gd`（第 149 行取 `levels`）、`tests/pacing.gd`（第 45/53/369 行校验关卡个性）读取；`tools/difficulty_report.py` 第 8 节也直接读它。**先 `apply_v05_acts.py` 后本脚本**是硬顺序。

---

# 9 tools/deepseek_text_batch.py（2 个函数）

**为什么要读这个文件**：它是唯一直接向外部 API 发请求的脚本。**密钥只从环境变量取**（docstring：「key from environment only」），产物是**草案**，`purpose` 字段里明写"须人工审核后才能入游戏"。

模块级常量：`OUT = docs/research/DeepSeek文本草案.json`、`TASKS`（4 个任务：`lan`/`yin`/`suo` 三个角色剧情 + `design` 三个玩法机制，每个 prompt 都写死了字数区间、JSON 字段名与剧情红线，例如"岚必须存活，不得使用男性代词"）。

### 9.1 `ask(item)`

- **签名**：`def ask(item)`（源码未声明返回类型）
- **功能与适用状态**：向 DeepSeek 发一次对话补全请求并解析 JSON 回复。外部素材流水线的**唯一网络出口**。
- **调用方 / 触发入口**：`main()` 的线程池；**也被 `tools/deepseek_systems_batch.py` 以 `from deepseek_text_batch import ask` 复用**（同进程 import，不是子进程）。
- **执行原理 / 关键分支**：
  - `name, prompt = item`（参数是一个 `(名, prompt)` 二元组，供 `pool.map` 直接喂）；
  - payload：`model = "deepseek-flash"`、`thinking: {"type": "disabled"}`、system 消息强约束「你仅输出一个合法 JSON 对象，不写 Markdown 代码块。dialogue 字段必须是两个字符串组成的 JSON 数组，不是单个字符串。」、user 消息是任务 prompt、`response_format: {"type": "json_object"}`、`max_tokens: 1900`；
  - `urllib.request.Request("https://api.deepseek.com/chat/completions", data=..., headers={"Authorization": "Bearer " + os.environ["DEEPSEEK_API_KEY"], "Content-Type": "application/json"})`——**用 `os.environ[...]` 直取，键名不存在会抛 `KeyError`**（本文件有先检查，见 `main()`）；
  - `with urllib.request.urlopen(request, timeout=100) as response: result = json.load(response)`；
  - 校验：`choice.get("finish_reason") != "stop"` → `raise ValueError(f"{name}: finish_reason={...}")`（**长度截断会在这里被抓出来**）；`content` 为空 → `raise ValueError(f"{name}: empty content")`；
  - 返回 `(name, json.loads(content))`。
- **状态与副作用**：**联网**（HTTPS 到 `api.deepseek.com`，超时 100 秒）；读环境变量 `DEEPSEEK_API_KEY`；**不写任何文件**（写盘在 `main()`）。每个任务一次请求；`main()` 用线程池并发，所以 4 个请求同时发出。
- **调用例子**：无独立入口（`python3 tools/deepseek_text_batch.py` 会调它）。单独调试某个专题用 `python3 tools/deepseek_systems_batch.py` 更直接。
- **相关测试 / 调试办法**：无自动化测试。它返回的是**未经审核的外部文本**；`render_deepseek_systems.py` 的 `REVIEWS` 就是人工审核环节留下的记录。

### 9.2 `main()`

- **签名**：`def main()`（源码未声明返回类型；入口是 `if __name__ == "__main__": main()`）
- **功能与适用状态**：批量拉 4 份草案并落盘 + 结构校验。**手工触发的一次性取材脚本**。
- **调用方 / 触发入口**：`if __name__ == "__main__"`。**无 argparse、不接受任何参数。**
- **执行原理 / 关键分支**：
  1. `if not os.environ.get("DEEPSEEK_API_KEY"): raise SystemExit("Set DEEPSEEK_API_KEY in the environment")`；
  2. `with ThreadPoolExecutor(max_workers=4) as pool: responses = dict(pool.map(ask, TASKS.items()))`——4 个任务并发（与 `max_workers` 相等）；
  3. `OUT.parent.mkdir(parents=True, exist_ok=True)`；
  4. **先写盘**：`OUT.write_text(json.dumps({"model": "deepseek-flash", "purpose": "剧情及玩法创意草案；须人工审核后才能入游戏", "drafts": responses}, ensure_ascii=False, indent=2) + "\n")`；
  5. **后校验**：对 `("lan", "yin", "suo")` 三个键逐个检查 `data.get("id") == key`、`intro`/`dialogue`/`ending` 都非空、且 `len(data["dialogue"]) == 2`；`design` 检查 `len(responses["design"]["ideas"]) == 3`；任一不符 → `raise ValueError(f"Invalid character draft: {key}; keys={...}; dialogue_type={...}")`（错误信息特意带上 `dialogue_type`，因为最常见的失败是模型把 `dialogue` 写成了单个字符串）；
  6. `print("Saved", OUT, "characters=3 ideas=3")`。
- **状态与副作用**：**联网**；**写 `docs/research/DeepSeek文本草案.json`（每次运行覆盖）**。**注意顺序陷阱：第 4 步在第 5 步之前，所以校验失败时文件已经落盘了**——磁盘上会留下一份未通过校验的草案。
- **调用例子**：`DEEPSEEK_API_KEY=sk-... python3 tools/deepseek_text_batch.py`
- **相关测试 / 调试办法**：产物被 `tools/apply_deepseek_story.py`（取 `drafts`）与 `tools/render_deepseek_systems.py` 的姊妹脚本消费；`purpose` 字段就是给审核者的提醒。**四份草案全部为中文，且源码反复强调"勿把尚未实现的建议写成已完成"。**

---

# 10 tools/deepseek_systems_batch.py（2 个函数）

**为什么要读这个文件**：它是 `deepseek_text_batch.py` 的"专题版"——同样的 API 出口，但任务是 5 个**系统设计专题**（伤害/成就/地图/玩法/等级），且输出字段是结构化的设计草案。

模块级常量：`OUT = docs/research/DeepSeek系统设计草案.json`、`CONTEXT`（一段游戏现状描述，明确要求"勿把尚未实现的建议写成已完成"）、`TOPICS`（5 个专题 → 各自的 prompt，都指定了必须给出的字段与"不要虚构已实现"）。

### 10.1 `draft(item)`

- **签名**：`def draft(item)`（源码未声明返回类型）
- **功能与适用状态**：为一个专题拼 prompt 并请 DeepSeek 出草案。
- **调用方 / 触发入口**：`main()` 的线程池（`pool.map(draft, TOPICS.items())`）；文件顶部 `from deepseek_text_batch import ask`——**跨文件复用同进程内的函数**。
- **执行原理 / 关键分支**：`name, topic = item`；`prompt = CONTEXT + "\n" + topic + "\n" + 字段清单`，字段清单要求"仅输出 JSON 对象"，且必须含 `title`(专题名)、`player_value`、`current_state`(一句话，现有可据上下文推断的状态)、`proposal`(3-5 个简短字符串的数组)、`algorithm`(公式或事件流程，必须可实现)、`edge_cases`(2-3 字符串数组)、`validation`(2-3 可量测验收项字符串数组)、`integration`(分阶段集成顺序，短字符串)，并强调"所有字段均为中文；不要给虚构数据结论"；最后 `return ask((name, prompt))`。
- **状态与副作用**：**联网**（经 `ask`，单次超时 100 秒，`max_tokens=1900`）；`DEEPSEEK_API_KEY` 缺失时经 `ask` 抛 **`KeyError`**（**本文件不像 `main()` 那样先给出友好提示**）；不写文件。
- **调用例子**：无独立入口。
- **相关测试 / 调试办法**：产物由 `tools/render_deepseek_systems.py` 渲染成 5 篇 `docs/design/*.md`（**已核实存在**：`docs/design/伤害系统.md`、`成就系统.md`、`地图设计.md`、`玩法设计.md`、`等级设计.md`）。

### 10.2 `main()`

- **签名**：`def main()`（源码未声明返回类型；入口是 `if __name__ == "__main__": main()`）
- **功能与适用状态**：并发拉 5 份专题草案、落盘、字段完整性校验。**手工触发的一次性取材脚本**。
- **调用方 / 触发入口**：`if __name__ == "__main__"`。**无 argparse、不接受任何参数。**
- **执行原理 / 关键分支**：
  1. `with ThreadPoolExecutor(max_workers=5) as pool: result = dict(pool.map(draft, TOPICS.items()))`——**5 个专题全部并发**（比 `deepseek_text_batch` 的 4 并发更激进，但两者不是同时跑的）；
  2. `OUT.parent.mkdir(parents=True, exist_ok=True)`；
  3. **先写盘**：`OUT.write_text(json.dumps({"model": "deepseek-flash", "status": "待技术审核草案", "systems": result}, ensure_ascii=False, indent=2) + "\n")`；
  4. **后校验**：逐项检查 7 个必需字段 `("title","player_value","proposal","algorithm","edge_cases","validation","integration")` 都有值，缺任一 → `raise ValueError(f"Incomplete draft: {name}")`；
  5. `print("Saved", OUT, "systems=5")`。
- **状态与副作用**：**联网**（5 个并发请求）；**写 `docs/research/DeepSeek系统设计草案.json`（每次运行覆盖；同样是先写后校验）**；**无 `DEEPSEEK_API_KEY` 前置检查**——环境变量缺失时会在 `ask` 里抛 `KeyError`，且此时线程池里的失败会以异常形式冒出。
- **调用例子**：`DEEPSEEK_API_KEY=sk-... python3 tools/deepseek_systems_batch.py`
- **相关测试 / 调试办法**：**必须从仓库根以脚本方式运行**——`from deepseek_text_batch import ask` 依赖 `tools/` 被自动加进 `sys.path[0]`（运行脚本时 Python 会把脚本所在目录放进去）。若改用 `python3 -m tools.deepseek_systems_batch` 就会 `ModuleNotFoundError`。产物由 `render_deepseek_systems.py` 渲染；`status` 字段固定为"待技术审核草案"，是给读者的状态标记。

---

# 11 tools/build_animations.gd（1 个函数）

**为什么要读这个文件**：整个 `tools/` 里**唯一的 GDScript 文件**。它 `extends SceneTree`，靠 Godot 的 `--script` 机制启动，因此它和 Python 工具的调用方式完全不同——**必须先让 Godot 导入过帧图 PNG**，否则 `ResourceLoader.exists()` 一律为假、脚本会静默什么都不做。

### 11.1 `func _initialize() -> void`

- **签名**：`func _initialize() -> void`（`extends SceneTree` 的入口钩子）
- **功能与适用状态**：把四张水平帧图（`idle`/`walk`/`attack`/`hurt`）切成 `SpriteFrames`，按 12 类对象各保存一个 `.tres`。**资源生成工具**，不是游戏运行时逻辑。
- **调用方 / 触发入口**：**只能**由 Godot 以 `--script` 方式调用（`SceneTree` 的子类被实例化时 Godot 会自动调用 `_initialize()`）。没有 `if __name__` 之类的守卫。
- **执行原理 / 关键分支**：
  - 遍历 12 个 `kind`：`["player", "crawler", "runner", "brute", "caster", "boss", "player_yin", "player_suo", "archer", "bomber", "summoner", "sentinel"]`；
  - 每个 kind 新建 `SpriteFrames` 并 `remove_animation("default")`（去掉 Godot 默认动画）；
  - 遍历 `{"idle": 4, "walk": 6, "attack": 4, "hurt": 2}`（帧数写在**字典和另一处重复的字典字面量**里，`count` 取了两次：一次用于循环、一次用于除法判定）；
  - 路径 `res://assets/generated/animations/<kind>/<animation>.png`；`ResourceLoader.exists(path)` 为假 → `continue`（**缺图静默跳过**）；
  - `if texture.get_width() % count != 0:` → `push_warning("帧图宽度不能均分：" + path)` 并 `continue`（**整张动画跳过，不是裁剪**）；
  - `frames.add_animation(animation)`；`set_animation_speed(animation, 8 if animation == "idle" else 12)`；`set_animation_loop(animation, animation in ["idle", "walk"])`（attack/hurt 不循环）；
  - 逐帧建 `AtlasTexture`：`atlas.atlas = texture`（整张原图作为图集）、`atlas.region = Rect2(i * texture.get_width() / count, 0, texture.get_width() / count, texture.get_height())`——**水平等宽切分**，第 `i` 帧取第 `i` 条竖带；
  - `frames.add_frame(animation, atlas)`；
  - 只要有 `idle` 动画：`DirAccess.make_dir_recursive_absolute("res://assets/animations")`，`output = "res://assets/animations/%s.tres" % kind`；`ResourceSaver.save(frames, output) != OK` → `push_error("保存失败：" + output)` + `quit(1)` + `return`（**保存失败会中止整个脚本，但不回滚已写出的别的 .tres**）；成功则 `print("Created " + output)`；
  - 12 类跑完 `quit()`（退出码 0）。
  - 复杂度 O(12 × 四张动画 × 帧数)。
- **状态与副作用**：**写 `assets/animations/<kind>.tres`（12 个文件，会直接覆盖同名资源）**；读 `assets/generated/animations/<kind>/{idle,walk,attack,hurt}.png`；不联网、不起子进程（它自己就在 Godot 进程里）。`res://` 映射到仓库根，所以写的是真实仓库文件。
- **调用例子**：`godot --headless --path . --script tools/build_animations.gd`
- **相关测试 / 调试办法**：`tools/rebuild_asset_docs.py` 生成的 `assets/generated/animations/README.md` 与 `assets/generated/README.md` 都把这条命令写成了下一步操作；`docs/design/动画与特效.md` 是动画设计文档。**注意事项**：README 明确提醒"会覆盖对应 `.tres`，已有手工资源先备份"；缺动画图时游戏会回落到静态图。`tools/build_animations.gd.uid` 是 Godot 生成的 UID 旁文件（`build_sandbox()` 复制时会用 `*.uid` 忽略规则排除）。

---

# 12 无函数顶层脚本（5 个）

以下 5 个文件**没有定义任何函数**（`rg -n "^\s*(async\s+)?def "` 无命中），所有逻辑都在模块顶层，**import 即执行**。它们都是一次性/低频的辅助脚本，不是一个可以 `import` 的库。

## 12.1 `tools/apply_deepseek_story.py`（21 行）

- **这个脚本做什么**：把人工审核过的 DeepSeek 剧情草案（`docs/research/DeepSeek文本草案.json` 的 `drafts`）写进角色档案 `data/characters.json`。docstring 的一句话是「Apply reviewed DeepSeek narrative fields without touching character balance」——它只覆盖 `intro`、`ending`、`dialogue` 三个**叙事字段**，不碰任何数值字段，所以这句话是成立的。
- **读什么**：`docs/research/DeepSeek文本草案.json`（取 `["drafts"]`）、`data/characters.json`。
- **写什么**：`data/characters.json`（整份写回，`json.dumps(profiles, ensure_ascii=False, indent=2) + "\n"`）。**无备份。**
- **怎么运行**：`python3 tools/apply_deepseek_story.py`（无参数、无 argparse、无 `--check`）。跑完打印 `Applied 3 DeepSeek character stories`。
- **注意事项**：对每个 profile 有三条 `assert`——`narrative["id"] == profile["id"]`、`dialogue` 是 `list` 且长度恰好 2、`intro`/`ending` 是非空 `str`。**`assert` 失败会抛 `AssertionError`，而写盘在循环之后，所以中途失败时文件没被改动**（这一点是安全的）。它依赖 `deepseek_text_batch.py` 的产物存在——那份 JSON 的 `purpose` 字段写着"须人工审核后才能入游戏"。**必须先人工审核再跑本脚本**，它不是自动流水线的一环。

## 12.2 `tools/balance_report.py`（27 行）

- **这个脚本做什么**：生成**静态数值测算表** `docs/design/数值测算表.md`，含三张表：逐幕逐敌人的标准 HP 与命中数/理想 TTK、经验累计表（1~15 级）、攻速路线的攻击间隔与单弹 DPS。docstring 的免责声明很直接：「可复算静态数值；不把理想 DPS 当成真实游玩胜率。」
- **读什么**：`data/enemies.json`（enemies）、`data/stages.json`（stages）。
- **写什么**：`docs/design/数值测算表.md`（整份覆盖，`'\n'.join(lines)+'\n'`）。**无备份。**
- **怎么运行**：`python3 tools/balance_report.py`（无参数、无 argparse、**无 `--check`**）。跑完打印 `Updated docs/design/数值测算表.md`。
- **注意事项**：
  - 表里的公式——`hp = stats['hp'] * stage['scale']`，boss 再乘 `[0.75, 1.0, 1.25][index]`；命中数 `math.ceil(hp/18)`；理想 TTK `(n-1)*0.55`；`ceil(hp/30)`；攻速 `interval = max(.15, .55*.85**k)`、DPS `18/interval`——**全部围绕"18 伤害 / 0.55 秒间隔"这一组硬编码假设**，与 `data/pacing.json` 的 model 是两套独立来源，改一处不会同步另一处；
  - 经验表里有一句 `assert cumulative == 5*(level-1)+1.5*level*(level-1)`，是"累加"与"闭式"两种算法的自洽校验；
  - 文件用的是**单空格缩进**（`for` 循环体只有 1 个空格），语法合法但不符合 PEP8；
  - 表头自带口径限制（"假设无护甲、不计暴击、全部命中、首次攻击在0秒；TTK 未加飞行时间，不是试玩结果"），正文里还有"表中敌人包括不一定出现在该幕普通池的原型"的说明。

## 12.3 `tools/export_image_jobs.py`（24 行）

- **这个脚本做什么**：把 `图片素材提示词.md` 里**尚未存在**的图片，导出成一份批量出图任务清单 `builds/image_jobs.json`，交给外部出图流程。docstring：「导出缺失素材的批量任务；不访问API，不读取密钥，不覆盖图片。」
- **读什么**：根目录 `图片素材提示词.md`。
- **写什么**：`builds/image_jobs.json`（`{"schema": 1, "jobs": [...]}`，`ensure_ascii=False, indent=2`）；`builds/` 目录不存在会自动 `mkdir(exist_ok=True)`。每个 job 的字段是 `output`（相对仓库根的路径）、`prompt`、`overwrite: false`、`needs_transparency`（`path.stem != 'home'`，因为首页要不透明背景）、`status: "awaiting_image_provider"`。
- **怎么运行**：`python3 tools/export_image_jobs.py`、`python3 tools/export_image_jobs.py --include-animations`（`argparse` 只这一个开关；**不加时 `animations/` 下的路径会被跳过**）。
- **注意事项**：
  - 解析方式是 `re.split(r'\n(?=#{2,3} )', 提示词文件全文)` 切成小节，每节用 `(?:保存位置：|放置：)\s*`([^`]+\.png`)` 抓路径、用 `(?:详细)?提示词[：:]\s*([\s\S]+)` 抓正文；**两侧都抓不到就跳过该节**（`continue`），所以小节格式写歪了会静默漏掉；
  - 正文里的 `>` 引用前缀会被 `re.sub(r'^>\s?', '', ..., flags=re.M)` 去掉；
  - `path.exists()` 的图**不会**进任务列表——所以它是"当前还缺哪些图"的快照；
  - **不联网、不读密钥、不覆盖图片**（docstring 明说，`overwrite: false` 也在数据里体现了）；
  - `builds/` 被 `.gitignore` 忽略，所以任务清单不入库。

## 12.4 `tools/rebuild_asset_docs.py`（54 行）

- **这个脚本做什么**：重建 `图片素材提示词.md` 的 **v0.2 追加段**（`MARKER = '## v0.2补充：新增角色、敌人与首页'`：11 张静态图 + 6 类对象 × 4 状态 = 24 张动画的水平帧图提示词）与 `assets/generated/` 下的两个目录 README。docstring：「只重建 v0.2 追加提示词与目录，不改已有基础提示词或用户 PNG。」
- **读什么**：根目录 `图片素材提示词.md`。
- **写什么**：
  - `图片素材提示词.md`——切成 `base = 文件内容.split(MARKER)[0].rstrip()`，再写 `base + 新追加段`（**MARKER 之后的一切被替换掉**）；
  - `assets/generated/README.md`（放置入口说明）；
  - `assets/generated/animations/README.md`（动画帧图规格：idle 4 帧 / walk 6 / attack 4 / hurt 2，每帧 256×256）；
  - 为 12 个 `kind` 建 `assets/generated/animations/<kind>/` 目录并 `touch('.gitkeep')`。
- **怎么运行**：`python3 tools/rebuild_asset_docs.py`（无参数、无 argparse、无 `--check`）。跑完打印 `Restored v0.2 prompts and 12 animation directories; PNG files unchanged.`
- **注意事项**：
  - 若 `图片素材提示词.md` 不存在 → `raise SystemExit('先从Git恢复基础提示词文件，再运行本工具。')`——它**不负责**恢复基础清单；
  - 因为它会重写 `图片素材提示词.md` 的 MARKER 之后部分，**只应在"误还原"时用**，常规改动不要跑它。文件末尾的 README 文本自己也写了这一点（"误还原提示词时可运行 python3 tools/rebuild_asset_docs.py 恢复 v0.2 追加清单和目录；不会生成或覆盖任何 PNG。恢复基础清单请使用 Git 中已有版本，不用本工具覆盖基础提示词。"）；
  - 全程**不生成、不覆盖任何 PNG**；无备份。

## 12.5 `tools/render_deepseek_systems.py`（33 行）

- **这个脚本做什么**：把 `docs/research/DeepSeek系统设计草案.json` 里的 5 个专题渲染成**独立的、边界清楚的**设计文档 `docs/design/<专题名>.md`。每篇的结构是：状态提示 → 玩家价值 → DeepSeek 候选规则 → 算法与数据流草案 → 边界情况 → 可验证条件 → 集成顺序 → **现版核对与采纳边界** → 原始输出链接。
- **读什么**：`docs/research/DeepSeek系统设计草案.json` 的 `["systems"]`。
- **写什么**：`docs/design/伤害系统.md`、`成就系统.md`、`地图设计.md`、`玩法设计.md`、`等级设计.md`（**已核实这 5 个文件存在**）。
- **怎么运行**：`python3 tools/render_deepseek_systems.py`（无参数、无 argparse）。跑完打印 `Rendered 5 separate system proposals`。
- **注意事项**：
  - 文件里内嵌一个 `REVIEWS` 字典（5 个专题的**工程审核结论**，逐条说明哪些提案"不适用/未采用"及原因，例如"草案的'同一 enemy_id 反刷'不适用：实例ID随每个新敌人变化"、"草案提议的经验软上限、10级封顶与局外代币没有数据支持，会破坏无尽模式，暂不采用"）。**`REVIEWS` 的键必须与 JSON 里的专题名逐字一致，否则 `KeyError`**；
  - 写文件在 `for` 循环内，**中途失败会留下"写了一半"的目录**（前面的专题已落盘、后面的没有）；
  - 每篇开头固定一句「> 状态：DeepSeek 提案与工程审核；尚未实现的规则不能当作当前游戏行为。」，结尾固定一句「数值目标是待验证假设，不是已测结果。」——**这是本仓库"不把建议写成已完成"的书面纪律**；
  - `integration` 字段的渲染做了类型分支：`isinstance(integration, list)` 就逐条 `- ` 列出，否则整段字符串直接放——因为模型偶尔会给字符串而不是数组。

---

# 未覆盖名单

**理想为空。本卷已覆盖 `tools/` 下全部 16 个源码文件。**

核对记录（2026-09-29 扫描）：

- `rg -n "^\s*(async\s+)?def " tools --glob '*.py'`（排除 `__pycache__`）→ **55 个函数**，分布：`test_isolated.py` 6、`pacing_report.py` 7、`deepseek_systems_batch.py` 2、`deepseek_text_batch.py` 2、`apply_v06_levels.py` 7、`apply_v05_acts.py` 5、`release.py` 2、`serve_docs.py` 3、`build.py` 4、`difficulty_report.py` 17。（`difficulty_report.py` 的 17 个里有 2 个是 `build_observed()` 的内嵌函数 `fmt` / `pc`。）
- `rg -n "^\s*func " tools --glob '*.gd'` → **1 个函数**：`build_animations.gd:3 func _initialize() -> void`。
- **合计 56**，与卷首表格一致。
- 5 个无函数脚本已各写一节：`apply_deepseek_story.py`、`balance_report.py`、`export_image_jobs.py`、`rebuild_asset_docs.py`、`render_deepseek_systems.py`。
- 未列入本卷的 `tools/` 内容：`tools/__pycache__/`（Python 字节码缓存，非源码）、`tools/build_animations.gd.uid`（Godot 生成的 UID 旁文件，20 字节，非源码）。

### 本次扫描发现的不一致

1. **`tools/test_isolated.py` 有未提交改动**（`git status --porcelain -- tools` 只报这一条 ` M`）。工作树版本在 `DEFAULT_SUITES` 里新增了 `"ttk"`（位于 `difficulty` 与 `metrics` 之间），默认套件数由 21 变 22。本卷按**工作树版本**写。
2. **`tools/difficulty_report.py::run_probe` 的返回注解与实际不符**：签名写 `-> list`，实际返回三元组 `(cases, act_rows, notes)`（`main()` 按三元组解包）。
3. **`tools/pacing_report.py::act_seconds` 的 docstring 失效**：那行说明文字被放在 `act = _merged(act, chapter)` 之后，成了被丢弃的表达式，`ast.get_docstring` 返回 `None`。功能无影响，但 IDE 悬浮与 `help()` 看不到说明。
4. **`tools/pacing_report.py::story_seconds` 是把 docstring 放对了的**（对照案例），可见上一条是位置笔误而非风格。
5. **`tools/difficulty_report.py::build_observed` 里的 `fmt`/`pc` 是内嵌函数**——它们是本卷统计到的 17 个函数的一部分，但无法从模块外部调用（闭包）。
6. **`tools/build.py` 没有 `main()`、没有 `if __name__ == "__main__"` 保护**：`argparse` 与整条构建流程都在模块顶层，`import build` 会触发一次完整构建。
7. **`tools/build.py` 的 `VERSION = '0.6.0'` 是硬编码**，靠 `tools/release.py` 与 `data/release_notes.json` 做交叉校验——两者不一致时 `release.py` 会拒绝发布。
8. **本仓库没有 CI**（`.github/workflows/` 不存在），所以所有 `--check` 都是人工自检开关。本索引扫描时实跑三个只读检查，**全部通过**：`difficulty_report.py --check`（「难度曲线数据表与数据一致」，exit=0）、`apply_v06_levels.py --check`（「data/levels.json 与生成器一致（21 章）」，exit=0）、`apply_v05_acts.py --check`（「设计表覆盖 21 章；缺少：无」，exit=0）。
9. **两个迁移脚本有硬顺序依赖**：`apply_v05_acts.py`（写三个剧情 JSON 的 `objective.acts`）必须在 `apply_v06_levels.py`（读 `objective.acts` 来定 `maps`/`hazards` 长度）**之前**跑；而两者跑完都应当重跑 `pacing_report.py` 刷新 `docs/design/章节节奏表.md`。
10. **`tools/builds/` 不存在于工作树**（`builds/` 已被 `.gitignore` 第 5 行忽略）。因此涉及 `builds/manifest.json`、`builds/SHA256SUMS.txt`、`builds/<label>.log`、`builds/image_jobs.json` 的副作用描述都是"**运行后生成**"，不是"已存在"。
11. **扫描环境的 `git` 需要 `DEVELOPER_DIR` 才能工作**：直接跑 `git` 会因未接受 Xcode 许可而报错（`You have not agreed to the Xcode license agreements`）。设 `DEVELOPER_DIR=/Library/Developer/CommandLineTools` 后正常，HEAD = `97e44c0`，分支 = `feature/v0.6.0-difficulty-depth`。这正是 `tools/build.py::find_git()` 与 `tools/release.py` 要防的那个故障模式。
