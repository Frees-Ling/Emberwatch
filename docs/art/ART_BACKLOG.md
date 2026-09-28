# Emberwatch — Art & Presentation Backlog

> **地位**：本文件是持续美术轨道的**唯一** Backlog。它随开发动态增减，
> 不是一次性任务表。原 `test/v1.0-素材需求.md` 已被本文件取代。
>
> **来源**：Snapshot `b5a9885c` 视觉/音频/叙事审计（11 视角，151 条发现）
> + v1.0 Release Gate 差距分析。每条「问题」都带证据。
>
> **维护规则**：新增条目须写明触发条件（见 §6）；进入 L4 LOCKED 的素材，
> 除非有新证据，不再重做（见 §2.4）。

---

## 1. Canonical 规范

### 1.1 相机（**已修正**）
**Orthographic / near-orthographic three-quarter top-down。**

- 「三分之四」是**观察角度**，「orthographic」是**投影方式**——两者不是互斥关系，
  早期文档把它们写成对立是错的。
- 允许：三分之四俯视。
- 禁止：明显透视汇聚、广角畸变、前大后小、平视。

### 1.2 渲染语言
成熟资产族的既有语言：**hard-edged cel shading + 粗深色描边 + 有限色阶（3–4 阶）
+ 克制纹理 + 左上暖金主光 + 深蓝灰世界**。

禁止切入：柔光喷枪、照片贴图、写实厚涂、科幻镀铬、现代全息 UI、高频随机细节。

### 1.3 颜色语义是**分层**的，不是禁色（**已修正**）

早期写成「敌人绝对不能含金色」是过头的绝对规则。正确口径：

| 层 | 特征 | 用途 |
|---|---|---|
| **Friendly Core Gold** | 高明度、高饱和、暖、**面积明显** | 玩家、灯火、友方关键机制、奖励 |
| **Enemy Metal / Amber** | 低饱和黄铜、陈旧琥珀、氧化金属；**面积小、亮度低** | 敌方材质点缀 |

目标不是禁掉一个色相，而是**避免形成与友方金色相同的视觉焦点**。

**判断必须结合 Hue / Saturation / Value / Area / Context / Outline / Movement 六项，
不能只比 Hex**：两个对象 Hex 不同仍可能实机撞色；同一色相的小面积材质也未必冲突。

> 已知案例（**已修正的算法**）：`player_yin` 身份色 `89cbed`（H 200.4° S 42.2% V 92.9%）
> 与 `archer` 的 `modulate 8cb9ed`（H 212.2° S 40.9% V 92.9°）。
> 色相差 **11.8°**，S/V 几乎相同。早期用「蓝通道差 3/255」描述是错的算法，
> 但结论方向不变：同等明度饱和度下 11.8° 的色相差，在实机 51px 尺寸下不足以区分。

### 1.4 动画漂移（**已修正**）
不要求「所有帧零位移」——动画本来就需要运动。真正要求的是：

- **Zero Identity Drift**：装备、比例、角色身份、透视、光源、材质**不变**
- **Controlled Anchor Drift**：脚底/pivot 通常控制在 **约 2–3 px**；攻击动作可有意图地偏移
- **无意缩放**尽量控制在 **约 2%** 以内

### 1.5 动态光照的归属（**已修正**）
玩家灯、爆炸、技能、Boss 产生的动态受光**不得烘焙进固定 floor**。

- `Floor` 负责 **Material Identity**
- `VFX / Shader / Overlay / Decal` 负责 **Dynamic Lighting**

### 1.6 地面服务战斗（**已澄清口径**）
地面不得包含容易被误读为危险圈/目标标记/箭头/敌方弹丸/可交互辉光的高对比形状。
**Gameplay Telegraph 永远拥有更高层级。**

> **口径修正（C9）**：本条的「高对比」修饰的是**形状**，不是**整体亮度**。
> 禁止的是**会被误读的语义**——闭合圆/圆弧、直线段、暖金实心块、箭镞、辉光；
> **可见度本身不被禁止**。
>
> 误读本条为「地面要低对比」的后果，C9 已实测过一次：把 alpha 压到 0.03–0.10 后，
> 实机截图里**什么都看不见**——地面依旧没有身份，规范也没有被满足，**两头落空**。
> 这比违反规范更难发现，因为它以「什么都没做」的方式表面达标。
>
> **可执行的判据**（由 `tests/art_ground.gd` 强制，不靠自觉）：
> - `draw_dressing` 内**不得出现** `draw_circle` / `draw_arc`（闭合＝危险圈语汇）
>   与 `draw_line`（直线段＝`warning_kind == "line"` 的预警语汇）
> - 需要「一条线」时画**折线**或**两端收窄的多边形**
> - 亮度落在 **[0.06, 0.32]**：下界来自 §2.2 的判读基线，上界来自本条

### 1.7 尺寸与锚点
| 类型 | 源画布 | 锚点 |
|---|---|---|
| 战斗精灵 | 1254×1254 | 脚底对齐 |
| 立绘 | 约 1114×1411 | — |
| 动画帧 | 256×256/帧 | 脚底 `y=220` |

**Source Canvas ≠ Runtime Texture**：源图尺寸不假设等于运行时最佳尺寸；
实际只显示 40–60px 的资产，需评估导入压缩与 mipmap（见 §7）。

### 1.8 环境层不得把玩法信息读没（**C10 新增**）

环境美术（地面陈设、建筑地标）的第一职责不是好看，是**不损坏可读性**。
C10 实测踩到过这一条，值得单列：

- 第一版把地标画成**整块近黑**（`171c22`，alpha 0.55）。640 宽判读下确实"有东西"了，
  但满分辨率细看发现：站在其上的 `archer`（全 roster 亮度最低，GAP-13）
  **几乎读不出来**——地标把敌人吞掉了，这比没有地标更糟。
- 正确解不是"继续调暗到什么程度"，而是回到本项目既有的渲染语言
  （§1.2 硬边赛璐璐 + **有限色阶** + 左上暖金主光）：**两调式**——
  低饱和**中间调主体**（比地板亮，暗色敌人压上去仍有对比）
  + 小块**接地阴影**（只负责"落地"）+ **受光边**（640 宽判读靠它站住）。
- **判据**：环境层新增任何大面积元素后，必须检查「最暗的敌人站在最亮的
  环境元素上」与「最亮的环境元素与 Telegraph 并置」两种组合。

**验收物**：`docs/theme-{plain,frostfield,mire,wind}-v0.6.png`，
由 `tests/theme_shots.gd` 生成。四张图**固定构图**（同敌群、同玩家位置、同预警
状态），只换主题，因此差异可直接归因；构图里刻意放了一只近黑 `archer`
站在地标上，以及一圈友方核心金作为撞色参照。

---

## 2. 质量等级与 Art Debt

### 2.1 等级
`L0 Placeholder` · `L1 Functional` · `L2 Production Candidate` · `L3 Final Candidate`
（经实机截图/动画/UI/战斗环境验证） · `L4 Locked`

### 2.2 项目级判读标准
**截图缩到 640 宽仍能识别玩家与危险**（`docs/design/动画与特效.md:33` 项目自定）。
实测：`crawler` 眼 2.5px、`runner` 0.82px、`caster` 0.97px、`brute` 0.24px
**在 640 宽下全部消失**。

### 2.3 Art Debt 与 Tech Debt 必须分开归档
例：HUD overflow 可能是 **UI implementation debt**（不是图片素材）；
Boss 静态可能是 **Animation asset debt**；地面动态光缺失是 **Rendering/VFX debt**。

### 2.4 L4 Locked
进入 L4 后除非有新系统、新截图、玩家反馈或明显 Bug 证明有问题，**不再重做**。
不因「还能更漂亮」无限重画。

---

## 3. Backlog（按类别，含目标里程碑）

里程碑口径：**v0.6** 可读性/Telegraph/教程/HUD/关键敌人身份 ·
**v0.7** 角色身份/Build VFX/敌人动画/成长反馈 ·
**v0.8** 大件美术/表情/Boss/环境/UI 风格/音频状态 ·
**v0.9** 动画完整度/结局演出/叙事道具/收束 ·
**RC** 视觉回归/性能/缺件/许可。

### 3.1 ASSET（静帧）

| ID | 资产 | 问题（带证据） | 成本 | 里程碑 | 状态 |
|---|---|---|---|---|---|
| AS-01 | `archer.png` | 与可玩角色「砚」设计语言几乎重合（蓝兜帽+白发+黑面罩+金饰）；色相差仅 11.8°（§1.3）。**实机 51px 下易被读成队友** | M | **v0.6** | DISCOVERED |
| AS-02 | `sentinel.png` | 配色与造型双断裂：全套是深蓝灰+暗玫瑰+暖金，只有它是高饱和「金+黑」；单眼球+炮管是科幻语汇。实机 40px 下识别性只剩金眼 | M | v0.7 | DISCOVERED |
| AS-03 | `summoner.png` | 渲染语言是全库唯一的「软烟厚涂」，与硬边赛璐璐不同族；烟拖尾静态烘焙，移动时读成贴纸 | M | v0.7 | DISCOVERED |
| AS-04 | `caster.png` | `86cfce` 青乘算后**品红身份色被压掉**；`图片素材提示词.md` 写「暖灰手绘像素风」与实际不符（文档漂移） | S | v0.7 | DISCOVERED |
| AS-05 | `floor_frost.png` | **MISSING**。`图片素材提示词.md` 全篇只有一条地面条目，四主题共用一张 floor | S | v0.7 | DISCOVERED |
| AS-06 | `bomber.png` | **无 pre-explosion state**。若只能靠地面红圈判断「要爆了」，角色设计失败一半 | S | **v0.6** | DISCOVERED |
| AS-07 | `gem.png` | 16px 显示 → 78 倍下采样，切面全丢 | S | v0.8 | DISCOVERED |
| AS-08 | `chest.png` | 1374×1145 被画进 42px 正方形 → **横向压缩** | S | v0.8 | DISCOVERED |
| AS-09 | `bullet.png` | **被加载但从不绘制**：`main.gd:204` 循环 load 进 `textures["bullet"]`，但全仓库未发现对该键的读取（`textures["bullet"]` 与 `bullet.png` 均无命中）。**不据此推算 VRAM 数值**（§59），删留需与同类项一并评估 | S | v0.9 | DISCOVERED |
| AS-10 | 旁白立绘位 | 缺图时画「竖线+圆点+五条短线」，读起来像调试图形；是叙事层唯一没有真实美术的说话人位 | M | v0.8 | DISCOVERED |
| AS-11 | 表情变体立绘 | **MISSING（14 张）**。4 张立绘承载全线 506 条台词。硬约束：整图+光照烘焙 → **不能图层换脸**，只能整张重出；朔的面甲锁死脸、岚与砚的嘴被遮挡 → 通用「每人 8 张」方案不适用 | L | v0.8 | DISCOVERED |

### 3.2 ANIMATION

| ID | 资产 | 问题 | 成本 | 里程碑 | 状态 |
|---|---|---|---|---|---|
| AN-01 | 全角色/敌人逐帧 | **MISSING**。`assets/generated/animations/` 12 个子目录**只有 0 字节 `.gitkeep`**，全库 `*.tres` = 0；`actor_base.gd:37` 加载必然失败，`animation` 恒 `null` | L | v0.7→v0.9 | DISCOVERED |
| AN-02 | 攻击起手（Tier 1） | 三人**共享且仅有**同一套程序动作；攻击语言完全一致（同一组 `(1.12, 0.88)` 挤压）。「朔是重卫、岚是机动」在动作语言上毫无体现 | L | **v0.6** | DISCOVERED |
| AN-03 | 每类敌人 Motion Language | 9 个敌人零专属起手。方向性缺失：`runner` 上下不对称仅 **4.0%**，`actor_base.gd:85` 只有 `flip_h` | L | v0.7 | DISCOVERED |
| AN-04 | Boss 动画四态 | `动画与特效.md:37-40` 的加载路径**完全不可达**（DESIGNED-but-not-implemented）；`图片素材提示词.md:222-244` **四套提示词已写好但零产出** → 可直接复用 | L | v0.8 | DISCOVERED |
| AN-05 | Boss 阶段视觉递进 | Stage 1/2/3 需可感知（完整→损坏→失稳）。**不要求三张完全不同的 Boss**；Overlay / Crack / Core exposure / VFX / Animation / Lighting 组合即可 | M | v0.8 | DISCOVERED |

### 3.3 VFX

| ID | 资产 | 问题 | 成本 | 里程碑 | 状态 |
|---|---|---|---|---|---|
| ~~VF-01~~ | ~~动态受光层~~ | Floor 是纯装饰，**玩家灯/爆炸/技能都不在地面留痕**。按 §1.5 由 Shader/Overlay/Decal 承担，不烘焙 | M | **v0.6** | ✅ **INTEGRATED**（C12，`scripts/systems/ground_light.gd`；四主题实机截图目视验收。**技能余晖尚未接线**——目前只有爆炸/特效，角色技能还没往这一层投光） |
| VF-02 | 浅沼四态 | Inactive/Warning/Active/Recovery **地面视觉为零**（idle 期场地上零主题痕迹）；且「湿」不能用圆表达（圆是 Telegraph 语汇） | M | v0.7 | **PARTIAL**（C9：四主题 idle 陈设已落地并受 `art_ground` 守卫；**四态区分仍未做**；`frost`/`mire`/`wind` 未经实机目视验收） |
| VF-03 | 角色资源反馈 | 余温/弩势/灯愿在**身体上**无表达，只存在于 HUD。按 §41 三种资源应有不同 Shape Language（岚 流动/砚 收束刻度/朔 环与灯） | M | v0.7 | DISCOVERED |
| ~~VF-04~~ | Telegraph 词汇表 | 预警圈语义不统一：`summoner` 与 `boss` 的圈不代表落点 | M | **v0.6** | ✅ **INTEGRATED**（C4，`warning_kind` + `next_attack_kind()`；待实机截图验收） |
| ~~VF-05~~ | ~~大型地标几何（GAP-1 的真正答案）~~ | C9 实测：20px 级碎屑在 §2.2 的 640 宽判读基线下**降级成「地面有磨损质感」**；原因是**尺寸不是亮度**。C10 落地四座 150–400px 剪影级地标：`plain` 断灯的钟楼基座（基座 + 断口 + 残索）· `frostfield` 冰封灯柱 · `mire` 半沉栈桥 · `wind` 倒下的风旗桅杆。硬编码构图、只受 §1.6 语汇纪律约束 | M | **v0.6** | ✅ **INTEGRATED**（C10；四主题实机截图逐张目视验收，见下） |

### 3.4 UI

| ID | 资产 | 问题 | 成本 | 里程碑 | 状态 |
|---|---|---|---|---|---|
| UI-01 | HUD 溢出 | 三处并存：中栏第 3 行**已被省略号截断**（`hud_layer.gd:76` 固定宽 520）；toast 横幅压住顶边灯座标记；左右栏均逼近 `TOP_HEIGHT=116` | M | **v0.6** | DISCOVERED |
| UI-02 | 浮字重叠 | `altar.gd:134` 与 `:143` 锚点几乎重合；`effects_system.gd:32-36` **无同位置去重或错行**。按 §50 应统一进 Floating Text/Notification System | M | **v0.6** | DISCOVERED |
| ~~UI-03~~ | Elite/光环环同色 | 精英金环与「被光环加持」琥珀环色相几乎相同、半径只差 1px | S | **v0.6** | ✅ **INTEGRATED**（C3，`69d8254`；待实机截图验收） |
| UI-04 | `settings-preview.png` | 三滑块是 **Godot 默认 HSlider**；四按钮与滑块同列等宽同底色，主次不分；开关语义却用按钮实现 | M | v0.8 | DISCOVERED |
| UI-05 | `home-v0.3.png` 面板 | 右侧面板是**现代 SaaS 弹窗语言**，与左侧灯塔油画无材质联系；主行动按钮不突出 | M | v0.8 | DISCOVERED |
| UI-06 | `briefing-defend` 裁切 | 末张卡片正文**被底部按钮横向切穿**；「不再显示」是**唯一未套视觉的默认 CheckBox** | S | v0.8 | DISCOVERED |
| UI-07 | `ally-guard` HUD 重叠 | 中栏固定宽 Label 与左对齐提示串**同 y 带重叠绘制**，形成双重文字 | S | v0.8 | DISCOVERED |
| UI-08 | 抉择面板 | 全章情绪最高点却是最不像演出的界面（纯文字菜单）；**48 个选项里 18 个直接在按钮文本写出「结局：圆满/悲剧/平淡」**（剧透） | M | v0.8 | DISCOVERED |

### 3.5 NARRATIVE PRESENTATION

| ID | 资产 | 问题 | 成本 | 里程碑 | 状态 |
|---|---|---|---|---|---|
| NP-01 | 结局屏 | 正文后**立刻**接 15 条旗标清单，情绪被机制清单切断；唯一能承载环境叙事的终点只有一块砖墙背景；无立绘、无音画收束 | M | v0.9 | DISCOVERED |
| NP-02 | 章节卡过场 | 一整屏只有标题+一行数值；**横竖黑边吃掉大半画面**。断灯城门的过场本可以是城门暗剪影+一盏灭灯 | M | v0.9 | DISCOVERED |
| NP-03 | 环境叙事机会 | 「钟楼已经失声」等**本可用场景/声音/沉默表达**的内容目前全靠文字 | M | v0.9 | DISCOVERED |
| NP-04 | 叙事道具 | 灯芯/钟/名单/灰岩/闸门/炉心等**剧情反复提及的对象未在场景中实体化** | M | v0.9 | DISCOVERED |

### 3.6 AUDIO

| ID | 资产 | 问题 | 成本 | 里程碑 | 状态 |
|---|---|---|---|---|---|
| AU-01 | 音乐状态 | `battle.ogg` **26.65s 循环**，战斗占一章 **72%~95%**；Boss/收尾幕/涌潮**全部沿用同一条**；6 幕间无音乐变化；**全工程无 `stop_music`** | M | v0.7 | DISCOVERED |
| AU-02 | `dark.ogg` 复用 | **一首曲承担 5 个场景**（标题/对话/休整/结算/结局），一章内重复 8~20 次，三线合计上百次 | M | v0.8 | DISCOVERED |
| AU-03 | 环境音 | `data/audio.json` 的 `music.ambient` 是**单条路径**，四主题与 21 章共用 | M | v0.8 | DISCOVERED |
| AU-04 | `nightmare` SFX | 脚步声 **0.674~0.778s** 远超 `audio_system.gd:105` 的 **0.32s 步频** → 必然自叠；同事件三档时长差 **4~7 倍**；**Boss 出场音是三档最短** | M | v0.8 | DISCOVERED |
| AU-05 | Telegraph 音频复用 | `charger.gd:9`、`caster.gd:21`、`brute.gd:16`、`boss.gd:85` 四处调用**逐字相同** `("warning", -10, 0.25, 0.85)` | S | v0.7 | DISCOVERED |

---

## 4. 与 v1.0 Release Gate 的对应

| Gate | 相关 Backlog | 当前判定 |
|---|---|---|
| §52 Art | AS-*, VF-*, UI-* | **FAIL** |
| §53 Animation | AN-* | **FAIL**（零动画帧） |
| §54 Audio | AU-* | **UNKNOWN**（须人工试听，不得对音质下判断） |
| §55 UX | UI-01/04/06/07 | PARTIAL |

`RELEASE_GATE_GAPS.md` 的 **GAP-1（战场缺视觉身份）= §1.5 + VF-01 + AS-05/06**；
**GAP-2（零动画帧）= AN-01**。

---

## 5. 当前选中批次（v0.6 里程碑，对 Gameplay 提升最大）

按 §99 第 6 项与 §74「v0.6 若某敌人完全不可读，现在就修」：

| 优先 | ID | 为什么现在做 | 依赖 |
|---|---|---|---|
| 1 | **UI-03** 精英环/光环环同色 | 成本 S、纯代码（非图片），直接影响**战斗中敌我识别**——玩家要在同一丛怪里读出「1 个精英」与「N 个被加持」 | 无 |
| 2 | **VF-04** Telegraph 圈语义 | 成本 M、纯代码；`summoner`/`boss` 的圈不代表落点，属**可读性缺陷**（§43 危险提示优先清晰） | 无 |
| 3 | **AS-01** `archer` 与「砚」撞脸 | 直接影响**敌我识别**；但需图片生成——先出 Production Prompt，未到位前不阻塞 | 图像生成能力 |

前两项**不需要图片**，可直接用程序实现（§88）。

---

## 6. 新增条目的触发条件

出现以下任一情况即新增 Backlog 条目：

**Gameplay Trigger** — 玩家无法通过视觉理解敌人职责/攻击方向/危险范围/角色资源/地图机制/交互对象
**Narrative Trigger** — 文字正在承担本可由表情/构图/环境/声音/动画表达的信息
**UI Trigger** — 拥挤/截断/重叠/风格断裂/过 Debug/过 SaaS/默认 Godot 控件裸露
**Identity Trigger** — 两个单位颜色/轮廓/装备/姿态过于相似
**Quality Trigger** — AI Artifact/透视错误/Frame Drift/画风错误/色彩语义错误/尺度错误/分辨率不合理
**Missing Trigger** — 代码已支持 Animation/Expression/Environment Variant/Audio State 但资产不存在

**开发新系统时自动问**：是否需要 New Sprite / Animation / VFX / UI Icon / Portrait /
Environment State / Audio Cue / Tutorial Illustration？若是 → 加入本 Backlog。

---

## 7. 验收与回归

### 7.1 战斗资产**不在白底上验收**
必须放到**真实 Emberwatch 地面 + 实际 HUD + 实际 VFX + 敌群**中验收（§66）。
孤立 PNG 很漂亮没有意义。

### 7.2 必做的截图场景
Normal combat · High population · Boss · Nightmare · Map hazard · Low HP · Objective event
· 1280×800 与 1024×640 · 640-width review。

### 7.3 Collision Test
角色与敌人同场时检查：Color collision / Silhouette collision / Size hierarchy /
Facing readability。重点：**砚 vs archer**、玩家金 vs 敌方琥珀、caster/summoner。

### 7.4 可自动化的部分（Asset Regression）
代码测试不能证明美术正确，但**可以**自动检查：缺件、路径错误、尺寸错误、
alpha、动画资源缺失、表情缺失、fallback 断裂 → 建 **Asset Validation Script**（待建）。

### 7.5 生成资产的处置
新生成资产先为 **Candidate**，必须 integrate → 跑游戏 → 截图 → 实际缩放 → 看上下文，
然后 KEEP / POLISH / REGENERATE / REJECT（§65）。

### 7.6 Prompt 写法
用 **Canonical Template + Per-asset Delta**，避免 12 个 Prompt 重复 80% 相同文字。
只描述必要内容，**不堆** `cinematic` / `masterpiece` / `ultra-detailed` / `8k`
（会破坏 Sprite 可读性与一致性）。
