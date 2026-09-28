#!/usr/bin/env python3
"""可复算静态数值；不把理想 DPS 当成真实游玩胜率。"""
import json
import math
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
enemies = json.loads((ROOT/'data/enemies.json').read_text())
stages = json.loads((ROOT/'data/stages.json').read_text())
lines = ['# 静态数值测算表', '', '运行 `python3 tools/balance_report.py` 更新。当前基础弹丸18伤害、间隔0.55秒，假设无护甲、不计暴击、全部命中、首次攻击在0秒；TTK未加飞行时间，不是试玩结果。', '', '| 幕 | 敌人 | 标准HP | 18伤害命中数 | 理想TTK(s) | 30伤害命中数 |', '| --- | --- | ---: | ---: | ---: | ---: |']
for index, stage in enumerate(stages):
 for kind, stats in enemies.items():
  hp = stats['hp'] * stage['scale']
  if kind == 'boss': hp *= [0.75,1.0,1.25][index]
  n = math.ceil(hp/18)
  lines.append(f"| {index+1} | {stats['name']} | {hp:.1f} | {n} | {(n-1)*.55:.2f} | {math.ceil(hp/30)} |")
lines += ['', '## 经验累计', '', '| 达到等级 | 累计XP | 下一等级需求 |', '| --- | ---: | ---: |']
for level in range(1,16):
 cumulative = sum(5+3*k for k in range(1,level))
 assert cumulative == 5*(level-1)+1.5*level*(level-1)
 lines.append(f'| {level} | {cumulative} | {5+3*level} |')
lines += ['', '## 攻速路线', '', '| 攻速升级次数 | 攻击间隔 | 单弹理想DPS |', '| --- | ---: | ---: |']
for k in range(10):
 interval = max(.15,.55*.85**k)
 lines.append(f'| {k} | {interval:.4f} | {18/interval:.2f} |')
lines += ['', '对照条件：0.55秒间隔发射的远程攻击，还要加距离/560的飞行时间；实际最近目标切换和扇形散射会改变命中率。表中敌人包括不一定出现在该幕普通池的原型，目的是统一核对倍率。']
(ROOT/'docs/design/数值测算表.md').write_text('\n'.join(lines)+'\n')
print('Updated docs/design/数值测算表.md')
