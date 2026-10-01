# Godot 从零制作到导出：余烬守夜人

对应v0.2.1余光。原单脚本已迁移为模块化结构，当前API以本教程为准。研究专题见[文档入口](docs/README.md)。

## 1. 运行项目

1. 打开Godot 4.7.2普通版，项目管理器点“导入”，选择本目录project.godot。
2. 文件系统双击scenes/main.tscn，点击顶部“2D”看静态预览。
3. 右上角▶或F5运行；Mac可能需Fn+F5。F6仅运行当前场景，F8停止。
4. 首页下拉选择角色、玩法、简单/复杂/炼狱，点击“开始游戏”；剧情自动跟随关卡出现，读完或跳过后点“举灯前行”。
5. WASD/方向键移动、自动发射、空格冲刺、E角色技能、Esc暂停；Q回复药/R护盾/F炸弹、C弹型、Tab构筑。简单追踪敌人；复杂与炼狱受鼠标持续引导，后者限制视野。升级按1/2/3或鼠标选。v0.2.1起，炼狱会在视野边界标记视野外正在预警的攻击，生命偏低时出现边缘微光；两者都能用“减少粒子”关掉脉动。
6. 每幕满足时间与击杀目标才出现守卫，击败后选幕间奖励。第三幕胜利，死亡重开。

模板只用于打包，编辑器运行不用先装模板。顶部“游戏”标签未启动时空白，不代表2D场景缺失。

## 2. 节点、场景、脚本、资源

节点是功能单元：Node2D管位置、Sprite2D管图片、Button管点击、AudioStreamPlayer管声音。场景是保存的一组节点，能够重复实例化。脚本定义行为，资源保存图片/音频/动画等可复用内容。

主场景挂main.gd；运行时创建ArenaView（地板/预警）、Actors（按y排序的实体）、Effects（短效反馈）、GameUI（CanvasLayer界面）、Audio（声音）。角色具有各自脚本，不再由一个main.gd包揽全部逻辑。

res://表示项目根目录；user://表示用户可写目录，音量保存在后者的audio.cfg和story.cfg（人物手记/胜利/无尽轮次，不保存半局）。Godot生成.godot缓存不要手动编辑；.import与.gd.uid保持进源码。builds是构建输出，不进Git源码历史。

## 3. 最小GDScript知识

~~~gdscript
extends Node2D
var hp: float = 100.0
const SPEED: float = 220.0
func take_damage(amount: float) -> void:
	hp = maxf(0, hp - amount)
	if hp <= 0:
		print("角色死亡")
~~~

这是独立语法示例，不要复制到已定义同名变量/函数的脚本。extends继承功能，var会变化，const固定，func定义函数，缩进表示属于哪个条件。int是整数、float小数、String文本、bool真假。Vector2存二维位置/方向，x向右增加、y向下增加。Dictionary按名称取数据，Array装一组对象。

:=推导类型；从字典读值有时不能推导，应明确写var position: Vector2。GDScript像Python但不是Python，不直接运行Python库。

## 4. 每一帧做什么

_ready进入场景初始化一次。_physics_process固定物理步长调用。_draw负责展示。main仅在playing运行simulate：输入→移动→导演/刷怪→敌人状态机→碰撞/伤害→经验→特效→升级。

位置更新为position += velocity * dt。dt为秒，不乘dt会让不同帧率速度不同。Input.get_vector保证斜走归一。菜单/剧情/升级/暂停/结算冻结模拟，按钮仍能响应；AnimatedSprite2D额外设置speed_scale=0，防止自动帧动画在暂停时推进。

如果新建CharacterBody2D，其移动写法不同：

~~~gdscript
extends CharacterBody2D
@export var move_speed: float = 220.0
func _physics_process(_delta: float) -> void:
	velocity = Input.get_vector("move_left", "move_right", "move_up", "move_down") * move_speed
	move_and_slide()
~~~

先在Input Map添加动作、给角色加CollisionShape2D。move_and_slide内部处理时间，不再次乘delta。本Demo手动圆形碰撞，没有墙或导航寻路。

## 5. 继承与系统组合

ActorBase管理生命、死亡一次、半径与视觉。Player继承后增加移动/冲刺/成长；EnemyBase继承后由Chaser、Charger、Brute、Caster、Boss分别实现行为tick。

Combat、StageDirector、SpawnDirector、Grid、UpgradeSystem、Audio互相组合，不建立复杂继承链。死亡died信号通知主控制器掉经验、增击杀、发反馈；按钮pressed信号调用绑定函数。这比每个系统独立扫描“有没有对象死”更清楚。

详细职责/算法/限制见[架构与算法](docs/engineering/架构与算法.md)。

## 6. 从改数值到添加机制

data/enemies.json管HP/移速/伤害/半径/XP；stages.json管时间/击杀/敌人池/倍率/剧情；upgrades.json管升级名称与说明，真实效果仍在Player.apply_upgrade。只改说明不会改变机制。

练习一：爬行者HP30改36再改37，观察18伤害的命中数阈值。练习二：改变第一幕击杀目标但不改时间，确认Boss仍需双条件。练习三：加治疗祝福，定义id、实现效果、加入自动检查，再补专题文档。

python3 tools/balance_report.py更新DPS/TTK/经验表。理想命中和无敌模拟不能证明平衡，仍需真人记录Boss耗时与失败原因。

## 7. 图片、动作、特效

基础图片放assets/generated，按[提示词清单](图片素材提示词.md)命名。等编辑器导入后重启；图片尺寸不自动改变碰撞，透明边距会影响可见主体。缺图有回退，咒师缺图时用青色疾行兽。

程序动作已有呼吸/步行/蓄力/闪白；逐帧动作需SpriteFrames。可选水平帧图放assets/generated/animations/角色/状态.png，idle4、walk6、attack4、hurt2帧，运行tools/build_animations.gd生成assets/animations/角色.tres。需统一尺寸、中心和脚底，助手只切片，不能修正模型生成的角色漂移。

EffectsSystem管理粒子/圆环/飘字，Shader管理闪白。预警先画再结算伤害，不能让无关发光遮住危险。系统均有对象上限，新增内容也要有清理路径。

## 8. 声音与许可

data/audio.json映射事件。AudioSystem拥有16音效播放器、2音乐播放器、重复限流、交叉淡化、Master/Music/SFX总线与本地音量。按钮、射击、受伤、拾取、升级、脚步、技能、预警、Boss和胜负已接入。

替换音乐不只改文件名，还要确认许可、记录作者/来源，更新THIRD_PARTY_NOTICES.md与素材manifest。CC0音频不代表用户生成图片或整个项目都是CC0。设置页可调音量、静音，并查看完整引擎/素材许可。

## 9. 检查与排错

看底部“输出”和“调试器”，按行定位。解析错误可能令整份脚本失效；运行错误可能只在特定条件发生。

| 症状 | 先检查 |
| --- | --- |
| 2D空白 | 是否打开main.tscn、顶部2D、解析错误 |
| F5无反应 | ▶、Fn+F5、主场景设置 |
| 无法移动 | 是否playing，剧情/升级尚未关闭，窗口焦点 |
| 素材不替换 | 路径/真实格式/导入/重启 |
| Boss不出 | 时间和击杀是否同时达标 |
| 没声音 | 系统设备、总音量、Music/SFX、静音 |
| 导出后JSON缺失 | include_filter是否包含data/*.json |

~~~sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/smoke.gd
~~~

当前171项基础＋102项扩展检查，另有退出检查；基础240秒模拟及三玩法各200秒压力模拟。模拟给玩家无敌，只验证机制和生命周期；改画面需要看渲染，改声音需要听感评价，Windows包需要Windows实测。Godot有些解析失败仍返回0，所以构建脚本同时检查错误文本。

## 10. 导出macOS的DMG

1. 编辑器→管理导出模板，安装与Godot完全一致的4.7.2。本机已安装官方macOS/Windows模板及中文ICU数据；新电脑需重装。
2. 项目→导出，选macOS。已配置bundle ID与版本、Universal 2和ARM64所需纹理选项。
3. 点“导出项目”，保存builds/macos/Emberwatch-v0.2.1-macos.dmg，取消带调试导出。
4. 打开DMG，将.app复制到Applications。启动确认中文、声音、输入和流程。
5. 当前ad-hoc签名，未做Apple Developer ID签名或公证。公开下载可能被Gatekeeper拦截；正式分发需补证书、公证与staple，不把导出成功当成已公证。

DMG是包含.app的磁盘镜像，需macOS宿主生成。Universal 2包含Intel与Apple Silicon，本机只验证Apple Silicon。

## 11. 导出Windows的EXE

1. 项目→导出，选Windows Desktop。
2. 架构x86_64，Embed PCK已开启。
3. 点“导出项目”，保存builds/windows/Emberwatch-v0.2.1-windows-x64.exe，取消调试导出。
4. 资源嵌在.exe，无需另配.pck。若关闭Embed PCK，应两文件一起分发。
5. 在Windows电脑双击检查中文/音效/输入/三玩法/退出。当前Mac只验证生成，不证明Windows运行。该包没有商业代码签名。

不要选择“导出PCK/ZIP”替代独立程序；它只导出项目数据，没有运行引擎。

## 12. 一键构建和GitHub发布

~~~sh
python3 tools/build.py                      # 导入 → 隔离测试（沙盒）→ macOS + Windows 导出
python3 tools/build.py --platform macos     # 只导出 macOS
python3 tools/build.py --export-only        # 只导入 + 导出，跳过所有测试（用户只要 DMG/EXE 时用它）
python3 tools/build.py --platform none      # 只导入不导出，用来验证脚本本身
python3 tools/build.py --help               # 查看全部选项

# 测试只能走隔离运行器：临时项目副本 + 独立 user://，绝不写真实存档。
# 旧写法（从真实项目路径直接跑 tests/*.gd）会被 tests/isolate_guard.gd 拒绝，并且可能污染真实进度。
python3 tools/test_isolated.py               # 10 套件
python3 tools/test_isolated.py --suites v040 # 只跑指定套件
~~~

先导入与检查，再导出；日志、manifest.json、SHA256SUMS.txt在builds。自定义Godot路径用环境变量EMBERWATCH_GODOT。

发布顺序：提交推送源码→从干净提交构建→核对manifest.commit→创建版本标签→创建Release→上传.dmg/.exe/校验/鸣谢→读取Release确认附件。修复用新标签，不悄悄移动旧标签。[详细导出流程](docs/engineering/导出与分发.md)

从v0.2.0起，完成一到两个可试玩功能后先更新`data/release_notes.json`、`docs/releases/vX.Y.Z.md`和`tools/build.py`内VERSION；检查与提交通过后运行`python3 tools/release.py`，脚本自动重复验证、构建DMG/EXE、打标签并上传附件。若工作区未提交、版本不一致或同名Release已存在，会停止，避免覆盖历史版本。游戏下次启动时只显示新版本的更新说明一次。

官方：[导出项目](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html)、[macOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html)、[Windows](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html)。

## 13. 下一步怎么学、怎么开发

先读专题，每次只改一个机制，记录目标→实现→检查→试玩→提交。优先完整咒师与帧动画，再做一幕地图机制和三种构筑，再做声音风格、存档与目标平台验证。不要同时加入地图、武器、永久成长而无法定位失衡。

第一天跑通并改数值，第二天增加一项实际生效的祝福，第三天试切动画，第四天阅读敌人状态机并加一种可反制攻击，第五天导出给朋友测试。已有完整循环不等于成品；研究假设与未完成项都在[项目文档](docs/README.md)中保留。


## 14. 本轮新增内容怎么维护

每轮先读[创意与迭代](创意与迭代.md)。角色开局与剧情在data/characters.json，玩法在modes.json，遗物在relics.json，难度与无尽倍率在StageDirector。弹丸制导在CombatSystem，库存/宝箱/补给在RunInventory，故事记录在StoryArchive，炼狱遮罩在VisionSystem。

v0.2.1的两个反馈都用“屏幕空间小节点”实现，不改战斗数值：`scripts/systems/threat_hint.gd`是挂在VisionSystem同一CanvasLayer上的Control，加在暗幕之后，所以画在暗幕之上、界面之下；它只读敌人状态机里已经存在的phase/windup，不新增AI。低生命反馈`scripts/ui/low_health_vignette.gd`是加入GameUI的第一个子节点，因此天然位于HUD与面板下方，材质使用`shaders/low_health_vignette.gdshader`的`blend_add`，只叠光不压暗。新增这类反馈时应遵守三条：只读现有状态、不遮挡预警与HUD、在“减少粒子”下保留信息但去掉脉动；检查写进tests/expansion.gd。

新增弹型先记录数据与状态，再接发射快照、逐步移动和扫掠碰撞；不要仅改显示名称。暂停时只保留界面刷新，不调用simulate。新遗物必须过滤无效/重复项并提供清理，新怪物必须先预警再结算。新增检查放tests/expansion.gd；一键构建会执行基础、退出与扩展检查。

误还原本轮素材清单时运行`python3 tools/rebuild_asset_docs.py`，只恢复v0.2追加提示词和目录，不覆盖PNG。12张新增静态图已补齐，`python3 tools/export_image_jobs.py`现在应输出0个缺失静态任务；加`--include-animations`才包含仍待制作的48张可选动画。这个工具不生图；密钥不要写进项目或Git。

项目文档可本机直接阅读：先用`brew install pandoc`安装转换器，再从根目录运行`python3 tools/serve_docs.py`，浏览器打开`http://127.0.0.1:8765/`，结束时按Ctrl+C。服务只监听127.0.0.1，不向局域网开放。


## v0.3 追加：把长篇剧情做成数据、把界面做成分层

这一节记录 v0.3 里真正用到的做法，命令都能在本仓库直接跑。

### 1. 剧情写成数据，而不是写在主脚本里

章节图分两个层次：

- `data/story.json`：全局字典（旗标声明、关系、路线、结局）。
- `data/story_lan.json` / `story_yin.json` / `story_suo.json`：每条路线的章节数组。

每个章节是一份普通字典：`lines`（台词）、`objective`（战斗目标）、`events`（时间轴事件）、
`choice.options[].effects`（选项效果）、`next[].if`（带条件的跳转）。`scripts/systems/story_graph.gd`
只做四件事：**条件求值、效果写入、跳转解析、结局判定**，它不创建任何节点。

最小示例（改数据即可加一章）：

```json
{
  "id": "lan_7_new", "route": "lan", "index": 7, "chapter_label": "第七章", "title": "新的一章",
  "map": [0.5, 0.5],
  "lines": [{"who": "岚", "text": "……"}],
  "objective": {"kind": "purge", "kills": 20, "pool": ["runner", "brute"], "cap": 32, "scale": 1.2},
  "choice": {"prompt": "……", "options": [
	{"id": "a", "label": "……", "consequence": "下一章：敌人生命 +6%",
	 "effects": [{"flag": "some_flag"}, {"battle": {"enemy_hp": 1.06, "note": "……"}}]}
  ]},
  "next": [{"to": "lan_6_heart", "if": {"flags": ["some_flag"]}}]
}
```

加完之后必须让它可达：`StoryGraph.reachability()` 会穷举所有选项组合（有路径与深度上限），
`validate()` 会报告不可达章节、不可达结局、引用了未声明旗标、跨路线跳转与环。把它们接进 CI 式脚本（`tests/story.gd`）即可。

### 2. 一处数据，三种消费者

同一份章节数据被三种消费者读取：

1. `main.gd` 编排流程（开场对话、战斗、结算、抉择）；
2. `stage_director.gd` 只接受“任务字典”（目标类型、池、事件时间轴、守卫），不认识旗标；
3. `chapter_map.gd` 只读章节的 `map` 坐标与 `next` 连线，画出章节图。

这种“同一数据、多种只读视图”的写法，比让界面直接读游戏状态更容易维护。

### 3. 界面分层与冻结

`GameUI` 用一个 `CanvasLayer`，内部按**添加顺序**决定层级：低生命边缘 → 战斗HUD → 转场 → 面板 → 对话 → 章节图。
冻结不是靠 `get_tree().paused`，而是靠主状态机：

```gdscript
func _physics_process(dt: float) -> void:
	if state == "playing": simulate(dt)     # 只有战斗状态推进世界
	ui.refresh(); vision.refresh(self); view.queue_redraw()
```

对话、抉择、章节卡、章节图都不在 `playing`，因此“读剧情时怪物还在打你”这类问题在结构上不会发生。

### 4. 可跳过与减少动态

转场层保留一份 `pending: Callable`，既可以被 Tween 正常触发，也可以被“任意键/点击”调用 `finish_now()` 立刻触发——
两条路径共用一个回调，避免“跳过之后卡住”。减少动态时把所有 Tween 时长压到 0.01 秒，逐字机直接整行显示。

### 5. 渲染截图做人工视觉检查

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --script tests/capture.gd
```

脚本驱动到固定画面后：

```gdscript
await process_frame
await RenderingServer.frame_post_draw
root.get_texture().get_image().save_png("res://docs/xxx.png")
```

这一步在本轮抓到 3 个真实问题（文字被裁切、两处文字重叠、边界列表溢出），比只看代码有效得多。

### 6. 自动化流水线

`tools/build.py` 现在是：导入 → **隔离测试一次**（`tools/test_isolated.py`，10 套件；`--export-only` 可跳过）
→ 校验 Git 元数据（`git rev-parse`/`git status` 非零直接中止，不写假信息）→ 导出 macOS/Windows，
任一环节出现 `ERROR:` 或缺少 `PASS:`/`RESULT: PASS` 都会中止；它**不会**再从真实路径直接运行 `tests/*.gd`。
发布脚本 `tools/release.py` 会校验版本号、工作区干净、
标签未占用、产物数量为 2 再上传，避免“构建成功但内容不对”。

### 7. 数据驱动的成就与“防刷”约定

`data/achievements.json` 只描述“什么条件解锁什么”，代码不认识具体条目。三种常见形态：

```json
// 计数：每次事件 +1
{"id": "hundred_kills", "event": "enemy_killed", "kind": "counter", "target": 100}
// 集合：按上下文字段去重，同一结局反复抵达不会涨进度
{"id": "chronicle_three_endings", "event": "ending_seen", "kind": "set", "distinct_field": "ending_id", "target": 3}
// 总成就：前置 + 解锁数量门槛（计数不含总成就自身，避免循环定义）
{"id": "collection_main_story", "kind": "meta",
 "requires": ["ending_kind_complete", "ending_kind_tragedy", "echo_four", "choice_ten"],
 "requires_count": {"count": 30}}
```

事件上报时带上上下文，条件就能写得非常具体：

```gdscript
achieve("chapter_cleared", chapter_facts())   # 含 chapter_id/route/objective/branch/beacon_intact...
```

两条工程约定值得照搬：

1. **解锁只增不减**：存档里单独记 `unlocked`，读档时使用“已标记解锁 **或** 进度 ≥ 目标”。
   这样以后把“计数型”改成“集合型”、或追加新成就，都不会让玩家已经拿到的成就消失。
2. **判定只看真实事件**：`chapter_cleared` 只在战斗状态结算、死亡重开不写完成、跳过过场不产生事件；
   剧透项在未解锁时只显示提示语。这些都能用无窗口测试直接验证（本仓库见 `tests/achievements.gd`）。

## v0.4.0：按键、测试隔离与调试侧边栏

- **新增按键**：Z/X 主动道具，Tab 角色状态与因果账本，G 同伴指令，F12（或 F10）调试侧边栏。
- **测试必须隔离**：`python3 tools/test_isolated.py` 会复制项目到私有临时目录，
  并把 `user://` 指向 `EmberwatchSandbox-*`（通过 `application/config/use_custom_user_dir`），
  跑完删除；`tests/isolate_guard.gd` 让任何非隔离运行的测试直接退出，避免写坏真实存档。
- **调试侧边栏**：跳转全部章节/结局/旧模式/战斗状态，带沙盒存档与“按路径回放”；三级重置，
  真实进度重置必须二次确认并先备份到 `user://debug-backup/`。
- **导出**：`export_presets.cfg` 已指向 `Emberwatch-v0.4.0-macos.dmg` 与 `Emberwatch-v0.4.0-windows-x64.exe`；
  `python3 tools/build.py` 会先跑隔离测试再导出。


## v0.7.0新增系统如何阅读与导出

玩法选择器选交织篇章；默认按键45秒后V切换、I查看行囊、J活动、Tab状态、F1帮助。完整新函数讲解见[交织手册](docs/code/交织构筑函数手册-v0.7.0.md)，讨论原稿与本期差异见[执行映射](docs/development/讨论包执行映射-v0.7.0.md)。

先运行`python3 tools/test_isolated.py`，技术检查完成并提交清洁源码后，运行`python3 tools/build.py --export-only`导出已验收的版本，避免重复跑整套测试。首次需要安装Godot导出模板。产物为`builds/macos/Emberwatch-v0.7.0-macos.dmg`和`builds/windows/Emberwatch-v0.7.0-windows-x64.exe`，builds/manifest.json记录实际提交、dirty状态与SHA256SUMS。dirty必须为false才作为发布来源。

macOS发布前需要核对DMG挂载和应用版本；Windows在macOS交叉导出能生成EXE，但不能据此宣称Windows实机通过。正式公证仍需开发者签名资格。当前包为开发预发布。


## v0.8.0完整篇章：验收和导出

新增教程见[完整篇章开发实践](docs/learning/12-完整篇章系统与开发实践.md)，新API见[函数手册](docs/code/完整篇章函数手册-v0.8.0.md)。当前版本从data/release_notes.json、main.version、export_presets与tools/build.py同步读取；历史示例仍保留旧版本。

1. 完成所有功能后运行`python3 tools/test_isolated.py`及截图/性能、文档站检查，扫描零SCRIPT ERROR与零ERROR，记录实际边界。
2. 只提交源码、原素材、数据、文档和测试。固定干净提交，记录其哈希，不提交builds或.godot。
3. Godot 4.7.2安装同版本官方导出模板；在macOS准备可用命令行开发工具后，运行`python3 tools/build.py --export-only`。这是复用此前完整验收，不表示没验收。
4. 得到`builds/macos/Emberwatch-v0.8.0-macos.dmg`、`builds/windows/Emberwatch-v0.8.0-windows-x64.exe`及manifest/SHA256SUMS；manifest.dirty必须为false。
5. 启动macOS包并正常退出，检查EXE格式；Windows实机未做时必须写明。macOS为ad-hoc签名，未公证，不能写成已公证。
6. 将两个包、源码和验收记录上传GitHub草稿；比较云端附件SHA256与本地，再公开发布。云端失败保留本地文件等待重试，不发布残缺页面。
7. 云端文件确认可下载后，可以移除本地大型发布副本；保留开发源码和小型验收记录。正式发布工具只允许main，标签不得指向不同提交。

## v0.9.0 开发补充：终幕与音乐

完整篇章每章最后一幕有三个独立首领生命阶段；1/2/3阶段消耗后推进，2秒转场暂停输出。查看 `docs/design/章节终幕与声画设计-v0.9.0.md` 的函数调用表，再通过网页逐函数手册读取实际源码。休整按1～4选择奖励；风险奖励明确支付当前生命/护甲，资源不足灰显；下方固定行商/行囊/继续。

音乐配置在 `data/audio.json`：music登记资源，playlists按情境组合曲目；不要在每帧随机换歌，逻辑情境不变只由音频节点每90秒轮换，双播放器交叉淡入淡出。新增素材先核验作者发布页许可，记录作者/原网址/文件摘要到sources.json，游戏内许可页同步。新首领阶段图集是2列7行，列对应阶段2/3，行对应七种身份；不要打乱图集顺序。原图与完整提示词保留，缺新图仍有回退。


## v0.10.0：当前工程的完整开发与发布入口

当前功能与代码以[详细系统原理](docs/design/战场可读性与开发工具-v0.10.0.md)、[玩家图文教程](docs/learning/游戏玩法完整指南-v0.10.0.md)、[真实反馈实施清单](docs/plans/v0.10.0-真实游玩反馈实现清单.md)为准；前文各版本保留作为学习历史。

### 本轮开发顺序

1. 先在意见台账登记需求，再改数据或系统代码；不要只改截图对应文字。
2. 改章幕原始数据后执行 `python3 tools/rebuild_encounter_baselines.py`；固定基线先装配，玩家因果随后覆盖。
3. 修改机制完成后，用隔离运行器做全量验收；不要直接运行测试脚本污染真实进度。
4. 图标、布局和照明改动要跑真实渲染并查看图片；4K探针使用16:10游戏区域3456×2160。
5. 音乐长期检查 `python3 tools/test_isolated.py --suites music_live_v010` 使用真实30分钟和CoreAudio。它与加速战斗压力是两种证据。
6. `python3 tools/rebuild_docs_index.py`生成全部函数手册、代码索引和正式分类清单；再运行`python3 tools/check_release_sources.py`，核对版本、素材、数值与导航。
7. 重启本地文档站 `python3 tools/serve_docs.py --port 8767`，在网页搜索新版日志与函数；检查 `python3 tools/check_docsite.py --base http://127.0.0.1:8767`。

### 导出DMG和EXE

用官方Godot 4.7.2及同版本模板，菜单“项目→导出”已有macOS和Windows Desktop预设。唯一版本源`data/version.json`更新后执行`python3 tools/sync_version.py`；不要把目录名当版本或改历史标签。

完成验收、提交为干净来源后，运行`python3 tools/build.py --export-only`。这只跳过已经完成的测试，不跳过资源导入、来源检查或导出错误检查。输出在`builds/macos/Emberwatch-v0.10.0-macos.dmg`和`builds/windows/Emberwatch-v0.10.0-windows-x64.exe`，附manifest与SHA256摘要。源码/模板不一致、导出ERROR、资源或索引缺失应停止发布。

`python3 tools/native_release_probe.py --dmg builds/macos/Emberwatch-v0.10.0-macos.dmg`挂载真实DMG并检查版本、临时签名、原生启动。为保护真实进度，它复制挂载app，在临时副本中放入同源码、仅改变用户目录的隔离PCK（副本资源封印因此不同，但发行二进制保持原SHA）；原始DMG签名和未改动发行二进制SHA另核对。4.7官方模板禁止`--main-pack`路径覆盖，不能用该参数加载测试包。这个隔离差异明确记录，不触碰真实玩家目录。

Windows工作流“Windows 发布包原生验收”下载对应草稿Release的真实EXE与清单，在干净Windows主机上启动旧v0.9.0，再验新包清零、同世代保留、开发功能禁用与零脚本错误。CI检查通过不等于Windows真人长时间试玩。

### 发布附件与存档清零

每个发行包提升发布世代，本期`v0.10.0-r1`。首次运行新的世代会清除全部旧玩家数据，包括自动/备份/调试档；同世代普通重开保留新进度。必须在日志与安装说明中告诉玩家，不能悄悄迁移或恢复旧备份。

GitHub Release包含DMG、EXE、源码ZIP、验收报告、manifest和SHA256SUMS六附件。先上传草稿，核对云端字节数和SHA、确认标签冻结提交，再发布。发布后立即更新README、CHANGELOG、日志、验收表、正式导航与搜索索引并推送。只清理云端核对过的本地重复大包，保留开发文件与证据。

官方macOS目录实现依据：[Godot 4.7 OS_MacOS源码](https://github.com/godotengine/godot/blob/4.7-stable/platform/macos/os_macos.mm)。测试不通过改写HOME来接管真实路径；使用物理隔离工程及临时app副本保护玩家数据。

原生CI显式传入`-- --release-smoke-exit`，仅无窗口时自动调用退出按钮的正常清理逻辑；不使用`--quit-after`把混音线程强停当作实际退出验收。路径覆盖约束依据[Godot主程序源码](https://github.com/godotengine/godot/blob/4.7-stable/main/main.cpp)。
