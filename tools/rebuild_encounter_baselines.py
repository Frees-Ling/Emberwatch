#!/usr/bin/env python3
"""从剧情幕、敌人及章节设计表编译126个章幕基线；运行只读此表，不看玩家DPS。"""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
def read(name): return json.loads((ROOT/'data'/name).read_text())
def compile_baselines():
    enemies=read('enemies.json');campaign=read('campaign_v08.json');curve=read('difficulty.json')
    rows={}
    for route in ['lan','yin','suo']:
        for chapter in read('story_'+route+'.json'):
            for index,act in enumerate(chapter['objective']['acts']):
                rows[f"{chapter['id']}:{index}"]={
                    'chapter':chapter['id'],'act':index,'enemies':enemies,
                    'pool':act.get('pool',chapter['objective'].get('pool',[])),
                    'count':act.get('cap',32),'spawn_interval':act.get('spawn_interval',1),
                    'elite_at':act.get('elite_at',60),'elite_affixes':['armored','volatile','swift'],
                    'boss':campaign['chapters'][chapter['id']]['boss'],
                    'recovery_fraction':curve['recovery']['per_act_fraction'],
                    'drop_budget':{'gems':180,'supplies_each':3},
                    'scale':act.get('scale',1),'enemy_hp':act.get('enemy_hp',1),'enemy_damage':act.get('enemy_damage',1)}
    return {'schema':1,'source_files':['enemies.json','story_lan.json','story_yin.json','story_suo.json','campaign_v08.json','difficulty.json'], 'depth_role_hp':{'summoner':{'base':2,'chapter_growth':.25},'sentinel':{'base':2,'chapter_growth':.25},'caster':{'base':2,'chapter_growth':.25},'boss':{'base':3,'chapter_growth':0}},'acts':rows}
if __name__=='__main__':
    target=ROOT/'data/encounter_baselines.json'
    target.write_text(json.dumps(compile_baselines(),ensure_ascii=False,indent=2)+'\n')
    print('Compiled',len(compile_baselines()['acts']),'chapter/act baselines')
