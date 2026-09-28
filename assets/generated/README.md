# 图片素材放置入口

全部详细提示词、尺寸与路径见根目录 [图片素材提示词.md](../../图片素材提示词.md)。

- 已有8张基础PNG保持原文件；另12张静态PNG已用内置生图工具补齐并在Godot中使用，逐文件摘要见[v0.2生成清单](v0.2-generation-manifest.json)。
- v0.2首页：home.png；角色：player_yin.png、player_suo.png。
- 新敌人：archer.png、bomber.png、summoner.png、sentinel.png。
- 战场道具：chest.png、item_heal.png、item_barrier.png、item_bomb.png。
- 动画水平帧图放animations/对象名/idle.png、walk.png、attack.png、hurt.png。

静态图已完成导入；动画帧仍待逐张制作与验收。动画图完成后运行tools/build_animations.gd生成SpriteFrames。

误还原提示词时可运行python3 tools/rebuild_asset_docs.py恢复v0.2追加清单和目录；不会生成或覆盖任何PNG。恢复基础清单请使用Git中已有版本，不用本工具覆盖基础提示词。
