# v0.11.0 工程收敛与统一HUD设计、接口与调用

本期只改变工程入口、发布诊断和战斗信息呈现，保留v0.10.0的126幕基线、角色分支、七章首领组合、蓄力/右键交互及存档三域。实现状态以[实时任务](../plans/v0.11.0-工程收敛与UI重构实时任务表.md)为准；最终证据见[验收记录](../development/validation/v0.11.0-final-acceptance.md)。

## 开发前检查

唯一目录为 `/Users/freesling/Develop/GameTest/Emberwatch`。先在根运行 `python3 tools/project_identity.py`；`require_root()`读取真实工作目录、脚本目录、Git根、remote、branch、HEAD和status。在本机任何根不一致会直接退出，尚未导入资源或写文件；GitHub Actions只允许GITHUB_WORKSPACE对应的仓库检出。CI可以处于冻结标签的detached HEAD，不伪造main。

构建、发布、隔离测试、文档站、版本同步和索引生成入口均调用门禁。普通玩家运行不依赖开发者Mac路径；测试物理沙盒也不会触发开发门禁。Godot编辑器重新绑定唯一目录，项目管理器中的失效版本副本入口已移除。

迁移先比较SHA256、Git blob和所有可达对象，保留stash及历史分支引用。与当前一致或Git已可恢复的文件不额外复制；独有原始字节在[迁移历史资料](../archive/README.md)，个人互动记录/配置保留于忽略目录var。清理记录以真实删除结果追加，不把审计等同于已删除。

## 三层界面结构

逻辑画布1280×800，保持16:10，在宽屏中央等比例缩放。场地几何不因UI改动而漂移。

- 顶左：角色短名、生命、护盾层数、受伤减速/无敌剩余秒数和危急图标。调试沙盒以短警示标识，正式包不出现。
- 顶中：当前区域短名、短目标、最多五个规则图标。长章节名、机制与后果说明在悬停/F1/Tab保留。
- 顶右：等级与真实经验、角色资源数值及细进度条。货币和材料在底部左侧，读取真实库存。
- 底部：双武器、冲刺、技能、两个主动槽、三类补给、行囊，共十个72×72格，间距8、图标安全区48。武器额外短金线表示当前选择。

背景仅轻透明局部面板，取消四行常驻教程和武器独立196px长框。空槽显示变暗的行囊图标，悬停解释装配方法。图标字义统一，危险红、友方青、奖励金、余温橙、普通蓝灰；不单靠颜色识别。

## 每个新增函数

`ui_tokens.gd`的`frame(active=false)`创建统一8px圆角、1px边框StyleBoxFlat；只由界面使用。`SPACE/SLOT/ICON/RADIUS`控制所有Hotbar尺寸，`FONT`使用中文字体。

`hotbar_slot.gd`：

| 函数 | 输入/调用 | 原理与输出 |
| --- | --- | --- |
| `_init()` | `Slot.new()`自动触发 | 创建图标、冷却、键位与数量Label，不写入世界状态 |
| `caption(font_size,color)` | 初始化调用 | 统一中文字体、居中标签、禁止子控件抢输入 |
| `set_state(texture,key,count,left,total,selected,enabled,description)` | HUD刷新逐槽调用 | 剩余秒数大于0才显示冷却文字；图标亮度表示可用性；设置真实键位及悬停；请求重绘 |
| `_draw()` | Godot重绘调用 | 令牌面板、比例遮罩和冷却环；选择武器短线；不重复结算或修改冷却 |

`hud_layer.gd`：`setup(world)`建立三栏和统一槽；`make_label/make_rect/make_icon`只创建显示节点；`hidden_label`保留旧只读API但不显示常驻长行；`setup_icon_bar`一次创建十槽、四状态槽、五规则标记和资源计数。`refresh`由GameUI刷新，只读Player/StageDirector/Expedition/Kit；`refresh_icons`按装备/道具/补给类型组装槽模型并从InputMap取得键位；`refresh_statuses`读取真实shield_charges/invulnerable/slow_time/hp，仅显示实际存在的状态。`tick`不推进冷却；`refresh_depth`是兼容入口，转交refresh；`draw_item_cooldowns`保留兼容空入口，避免旧绘制层重复画。旧depth_view的屏幕Hotbar已删除，只保留世界状态与攻击视觉，敌人状态图标附真实剩余秒数。

调用例（新增技能必须通过槽模型呈现）：

```gdscript
var slot = preload("res://scripts/ui/hotbar_slot.gd").new()
add_child(slot)
slot.set_state(icon_texture, Keymap.label_for("skill"), "", player.skill_cd,
    player.skill_interval, false, true, "角色技能")
```

绘制只读，输入/冻结/冷却仍归既有Main/ItemSystem/Player。背包拖放仍由BackpackSystem重新核对拥有权，InventorySlot只复用边框令牌，不绕过装备限制。

## 发布函数和严格顺序

`release_preflight.py`中的`command`统一捕获gh退出码、`mask`遮蔽凭据格式、`release(tag)`核对标签/Release摘要/草稿/资产state/冻结commit，`expected_names(tag)`生成六个区分大小写的准确文件名，`preflight`执行并在finally始终落盘四证据，`main`解析当前和上一版标签。

认证失败AUTH；标签/访问TAG_OR_ACCESS；Tag存在但草稿不可见RELEASE_OR_DRAFT_ACCESS；文件缺失ASSET_MISSING；大小写不符ASSET_CASE；未上传完成ASSET_INCOMPLETE；下载失败DOWNLOAD；清单来源不符MANIFEST_SOURCE。权限无法读取时不武断认定标签不存在。上一版必须公开，EXE名随传入标签变化。

顺序：统一源码验收→干净冻结→DMG/EXE导出→Mac原生→创建草稿上传六附件→逐项远程SHA/大小/Tag核验→Preflight→Windows CI→取回证据→更新草稿报告→再次六附件核验→公开→正式文档/索引/提交推送。`release.py --phase prepare --previous-tag v0.10.0 --dispatch-native`只在上传且核验/Preflight通过后触发。发布命令须提供对应Windows证据，不能凭CI绿灯绕过来源SHA检查。

四失败证据为`release-preflight.json`、`release-assets.txt`、`gh-auth-status.txt`、`failure-summary.txt`。Workflow always上传，小文件无需下载EXE即可分析。近期v0.10初次失败实际原因：只读CI令牌看不到草稿；contents:write修正后的同一EXE原生通过，不能归咎源码或本地目录。

## 美术来源与边界

灰币和灰烬碎片图标为本期内置imagegen生成，保留透明原图、无文字、不覆盖用户素材。提示词和路径在根图片素材提示词中。金币计数来自inventory.gold，碎片来自cargo.counts，不用遗物数量冒充材料。既有30格图谱继续复用，同语义只由IconVocabulary读取。

技术验收核对真实几何、状态变化、资产/世代和诊断；“一眼明白”“成熟观感”需玩家复评，不用PASS数量代替主观体验。
