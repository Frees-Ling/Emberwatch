"""人工设计七类首领、区域与逐章后果的数据装配。可重复生成，不改旧剧情选择。"""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def move(kind,warning,radius=110,**kw):
 return dict(kind=kind,warning=warning,radius=radius,windup=1.4,recovery=2.8,**kw)
bosses={
 'gate':dict(name='断链门卫',color='d99b5b',hp=1.05,counter='门卫正面减伤；绕到背后，踩碎两枚锁印后反击。',moves=[move('charge','line',320),move('area','area',100),move('fan','fan',140,count=3)]),
 'tower':dict(name='失声钟匠',color='ac95db',hp=1.1,counter='钟声环射会留出缝隙；看放射刻度，停止直线退后。',moves=[move('ring','ring',140,count=10),move('echo','area',100),move('area','area',120)]),
 'list':dict(name='无名巡簿者',color='82c7cd',hp=1.08,counter='名单召唤支援单位；先处理术士，再从扇形边缘接近。',moves=[move('summon','summon',120,pool=['caster','sentinel']),move('fan','fan',160,count=5),move('ring','ring',130,count=8)]),
 'oath':dict(name='不动誓碑',color='96aab6',hp=1.2,counter='冲锋锁定后横向闪避；不要被墙角封住，仪式锁印是反击窗口。',moves=[move('charge','line',360),move('tide','area',170),move('area','area',135)]),
 'ash':dict(name='灰渡摆舟人',color='c18472',hp=1.1,counter='落潮预警逐个落下；在留白里换位，别站在第二次回声上。',moves=[move('tide','area',150),move('echo','area',120),move('fan','fan',130,count=5)]),
 'loom':dict(name='缄灯织母',color='93b491',hp=1.15,counter='先拆召唤的祭司；灯下并不总安全，观察延迟落点。',moves=[move('summon','summon',140,pool=['summoner','archer']),move('echo','area',120),move('ring','ring',140,count=12)]),
 'heart':dict(name='借火的旧王',color='ec7964',hp=1.5,counter='三阶段轮换锁线、落潮、环射；救援可削弱召唤，契约会追加黑潮。',moves=[move('charge','line',380),move('ring','ring',150,count=10),move('tide','area',170),move('summon','summon',150,pool=['brute','caster']),move('echo','area',140)])}
regions={
 'gate':dict(name='断灯城门',color='668999',walls=[[320,220,26,170],[880,470,26,165]]),
 'tower':dict(name='钟楼回廊',color='817a9f',walls=[[270,300,200,26],[825,490,170,26]]),
 'ash':dict(name='灰渡旧堤',color='a27c69',walls=[[330,500,190,28],[825,235,28,175]]),
 'heart':dict(name='余烬炉心',color='ba775e',walls=[[265,275,28,190],[975,425,28,190]])}
chapters={}
for route in ['lan','yin','suo']:
 for c in json.loads((ROOT/f'data/story_{route}.json').read_text()):
  identity={'gate':'gate','tower':'tower','ash':'ash','heart':'heart'}[c['scene']]
  if 'list' in c['id'] or 'names' in c['id']: identity='list'
  elif 'oath' in c['id'] or 'memory' in c['id']: identity='oath'
  elif 'together' in c['id'] or 'wake' in c['id'] or 'repair' in c['id']: identity='loom'
  if c['index']==6: identity='heart'
  chapters[c['id']]=dict(region=c['scene'],boss=identity,consequences=[])
consequences={
 'lan_2_tower':[dict(**{'if':{'flags':['lan_mi_carried']}},text='因果 · 弥的返城信：你在城门背过她，她把剩余灯线交到你手中。',cargo='返城灯线',ally='mi')],
 'lan_4_together':[dict(**{'if':{'flags':['lan_truth_public']}},text='因果 · 公开旧事：有人愿意带路，砚来到钟楼与你一同面对。',ally='yin')],
 'lan_5_gate_of_ash':[dict(**{'if':{'flags':['lan_memory_kept']}},text='因果 · 保留记忆：弥没有遗忘创伤，也留下了破解闸门的针。',cargo='织灯针')],
 'yin_3_suo':[dict(**{'if':{'flags':['yin_rope_truth']}},text='因果 · 承认剪绳：你说出了自己的那一刀，朔愿意听你的下一句话。',cargo='断索结')],
 'yin_4_wake':[dict(**{'if':{'flags':['yin_suo_trusted']}},text='因果 · 唤醒朔：他带伤赶来；同行并不等于过去已经被原谅。',ally='suo',loss=True)],
 'yin_5_names':[dict(**{'if':{'flags':['yin_list_kept']}},text='因果 · 保留名单：真实名字成为巡簿者无法抹去的物证。',cargo='有名字的名单')],
 'suo_3_together':[dict(**{'if':{'flags':['suo_lan_trusted']}},text='因果 · 相信岚：她留下了一条绕过旧誓碑的灯路。',ally='lan')],
 'suo_5_repair':[dict(**{'if':{'flags':['suo_oath_rewritten']}},text='因果 · 改写誓言：修炉者带来了拆解手册，你不再只能守在原地。',cargo='修炉手册')],
 'suo_6_light':[dict(**{'if':{'flags':['suo_village_led']}},text='因果 · 带村民走：活人把归路送进炉心，交还灯钥匙。',cargo='归路灯钥匙')]}
for id,rows in consequences.items(): chapters[id]['consequences']=rows
(ROOT/'data/campaign_v08.json').write_text(json.dumps(dict(schema=1,chapters=chapters,regions=regions,bosses=bosses),ensure_ascii=False,indent=2)+'\n')
