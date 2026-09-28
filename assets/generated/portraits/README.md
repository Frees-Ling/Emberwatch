# 角色立绘目录（v0.4.1）

程序只按固定文件名查找，缺任何一个都能正常运行（回退见下）。

| 文件名 | 角色 | 用途 |
| --- | --- | --- |
| `lan.png` | 岚 · 归城守夜人 | 剧情对话层的立绘 |
| `yin.png` | 砚 · 钟楼弩手 | 同上 |
| `suo.png` | 朔 · 炉心执灯者 | 同上 |
| `mi.png` | 织灯人弥 | 同上 |

## 载入顺序（`main.gd` 的 `load_portraits()`）

1. `res://assets/generated/portraits/<key>.png` ← 本目录，优先使用；
2. `res://assets/generated/player_<key>.png` ← 旧的主角贴图，作为兼容回退；
3. `res://assets/generated/player.png`（仅 lan）；
4. 都没有时，`dialogue_portrait.gd` 画程序剪影 + 虚线框占位。

- 本目录**不覆盖**任何已有 PNG；旧文件改名会破坏回退链。
- 期望规格与生成提示词见根目录 `图片素材提示词.md` 的「v0.4.1 角色立绘」一节。
- 立绘上不烘焙任何文字：名字与身份由 `dialogue_layer.gd` 的说话人信息层绘制。
