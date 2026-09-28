#!/usr/bin/env python3
"""只重建v0.2追加提示词与目录，不改已有基础提示词或用户PNG。"""
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
MARKER = '## v0.2补充：新增角色、敌人与首页'
assets = {
 'home':('2560×1600','首页背景','暗黑奇幻2D故城，三座高低不同的石质灯塔，左半画面清晰塔影与微弱金色灯火，右半深蓝空旷负空间供程序界面覆盖，顶部左侧留标题区域，克制灰烬微粒与薄雾，不画人物、文字、按钮或UI'),
 'player_yin':('512×512','砚 · 钟楼弩手','女性钟楼弩手，灰蓝短披风、皮革护腕、便携腕弩和带空槽的弩匣，内敛坚决的姿态，蓝银余烬，朝右三分之四俯视，全身单人'),
 'player_suo':('512×512','朔 · 炉心执灯者','男性炉心执灯者，灰岩与暗紫铁甲，手持温金小灯，肩部开裂旧誓纹章，厚重而温和剪影，朝右三分之四俯视，全身单人'),
 'archer':('512×512','裂羽散射手','暗蓝灰影短弓手，五枚细小裂羽围在弓臂旁，轻巧尖锐剪影，朝右三分之四俯视，全身单怪物'),
 'bomber':('512×512','赤核爆燃兽','低伏四足灰烬兽，腹部发光赤红熔核，黑岩皮肤与红橙裂痕，小巧急促轮廓，朝右三分之四俯视，全身单怪物，不画爆炸'),
 'summoner':('512×512','唤灰祭司','绿色灰烬祭司，宽短破袍、三枚悬浮灰石和草绿符文，手持召唤铃，支援型轮廓，朝右三分之四俯视，全身单怪物，不画召唤出的单位'),
 'sentinel':('512×512','断光哨戒','金褐石质哨戒傀儡，单眼晶核，细长断光炮臂，稳定低重心剪影，朝右三分之四俯视，全身单怪物，不画射出的光束'),
 'chest':('256×256','遗物宝箱','单个关闭的金褐宝箱，灰铁包边，余烬锁扣，略俯视，完整居中'),
 'item_heal':('256×256','Q回复药','单个矮圆透明药瓶，青绿液体，木塞，无文字小叶符号，略俯视，完整居中'),
 'item_barrier':('256×256','R护盾符','单张折叠灰蓝符纸，银蓝盾形纹样，克制微光，不带大范围光晕，略俯视，完整居中'),
 'item_bomb':('256×256','F爆燃瓶','单个红橙爆燃瓶，黑铁瓶身、短引线、赤核标记，无现实军用标志，略俯视，完整居中')
}
p=ROOT/'图片素材提示词.md'
if not p.exists(): raise SystemExit('先从Git恢复基础提示词文件，再运行本工具。')
base=p.read_text().split(MARKER)[0].rstrip()
text='\n\n'+MARKER+'（11张静态图，均已预留路径）\n\n缺图时首页采用代码灯塔，角色和怪物用旧图颜色变体，补给用几何符号。新增图不会替换已有PNG。所有提示词统一在此文件，目录README只说明放置规则。先生成静态参考图，再生成动画，动画可以稍后制作。\n'
for key,(size,purpose,subject) in assets.items():
 background='深蓝不透明完整背景，不烘焙UI。' if key=='home' else '真正RGBA透明背景，无地面、无棋盘格、无场景、无文字或水印。主体占画布约75%，底部对齐画布85%高度，完整留边不裁切。'
 text+=f'\n### {key} · {purpose}\n\n放置：`assets/generated/{key}.png`；尺寸{size}；用途：{purpose}。\n\n详细提示词：{subject}。二维俯视手绘像素风，清晰外轮廓，克制细节，统一左上光照，匹配现有player.png和怪物的线条、材质与色彩密度。{background}以已有图作为风格参考，不复制第三方游戏角色。\n'
text+='\n## v0.2新增动画（24张，可选）\n\n工具支持12类对象的SpriteFrames。新角色使用player_yin/player_suo命名；其余为敌人kind。每类四张水平等宽帧图，idle/walk循环、attack/hurt不循环。导入后运行Godot的`--headless --path . --script tools/build_animations.gd`，会覆盖对应.tres，已有手工资源先备份。缺动画图仍使用静态图。\n'
for kind in ['player_yin','player_suo','archer','bomber','summoner','sentinel']:
 for state,count,action in [('idle',4,'轻微呼吸的自然循环'),('walk',6,'原地步行循环，四肢交替，脚点稳定'),('attack',4,'依次准备、明确蓄力、释放、恢复；不烘焙弹丸或伤害区域'),('hurt',2,'轻微后仰与恢复；不烘焙闪白')]:
  text+=f'\n### {kind} / {state}\n\n放置：`assets/generated/animations/{kind}/{state}.png`；尺寸{count*256}×256，单行{count}帧，每帧256×256。\n\n详细提示词：以{kind}.png为唯一外形参考，为{assets[kind][1]}制作二维俯视手绘像素风动作精灵表。动作：{action}。严格一行{count}个等宽网格，无间隙、边框或帧号；各帧朝右，统一俯视角、比例、装备、配色、线条和光照，完整居中，脚底统一y=220，动作只改姿态，不改角色设计。透明RGBA背景，无场景、地面、棋盘格或背景投影，不画文字。生成后手工核验帧数、网格、透明通道及角色一致性，再导入切片。\n'
p.write_text(base+text)
folder=ROOT/'assets/generated'
folder.mkdir(exist_ok=True)
(folder/'README.md').write_text('''# 图片素材放置入口

全部详细提示词、尺寸与路径见根目录 [图片素材提示词.md](../../图片素材提示词.md)。

- 已有8张基础PNG保持原文件；caster.png与新增角色/敌人可选生成。
- v0.2首页：home.png；角色：player_yin.png、player_suo.png。
- 新敌人：archer.png、bomber.png、summoner.png、sentinel.png。
- 战场道具：chest.png、item_heal.png、item_barrier.png、item_bomb.png。
- 动画水平帧图放animations/对象名/idle.png、walk.png、attack.png、hurt.png。

放图后等待Godot导入，再重新运行。动画还需运行tools/build_animations.gd生成SpriteFrames。

误还原提示词时可运行python3 tools/rebuild_asset_docs.py恢复v0.2追加清单和目录；不会生成或覆盖任何PNG。恢复基础清单请使用Git中已有版本，不用本工具覆盖基础提示词。
''')
anim=folder/'animations';anim.mkdir(exist_ok=True)
(anim/'README.md').write_text('''# 可选动画水平帧图

每个对象目录放idle.png（4帧）、walk.png（6帧）、attack.png（4帧）、hurt.png（2帧）。每帧256×256。详细提示词统一在根目录《图片素材提示词.md》。先做参考角色图，再做动画。导入Godot后运行tools/build_animations.gd切片。
''')
for kind in ['player','crawler','runner','brute','caster','boss','player_yin','player_suo','archer','bomber','summoner','sentinel']:
 path=anim/kind;path.mkdir(exist_ok=True);(path/'.gitkeep').touch()
print('Restored v0.2 prompts and 12 animation directories; PNG files unchanged.')
