"""原创合成的场景音乐与反馈音，不使用第三方录音/旋律；固定算法可重建。"""
from pathlib import Path
import math,wave,array,json
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/audio/v0.8'; RATE=22050
TRACKS={
 'depth_explore':(72,130.81,.03,.07), 'depth_battle':(112,110,.12,.05),
 'depth_danger':(128,98,.14,.03), 'depth_boss':(132,82.407,.13,.08),
 'boss_phase2':(144,82.407,.16,.07), 'boss_phase3':(156,82.407,.17,.09),
 'depth_event':(96,146.83,.06,.08), 'depth_rest':(66,130.81,.025,.075),
 'depth_shop':(90,164.81,.04,.08), 'depth_blackout':(84,65.406,.07,.065),
 'depth_ending':(60,130.81,.025,.09)}
SFX={'boss_phase':(150,900,.7),'shield_absorb':(730,440,.2),'freeze':(950,1300,.27),'slow':(440,160,.3),'burn':(120,320,.25),'rare_pickup':(600,1200,.45),'skill_ready':(660,880,.2),'resource_full':(440,1047,.35),'stun':(580,240,.2),'gate':(95,62,.4),'craft':(523,1047,.4)}
def save(name,values):
 samples=array.array('h',(round(max(-.85,min(.85,v))*32767) for v in values))
 with wave.open(str(OUT/(name+'.wav')),'wb') as f:
  f.setnchannels(1);f.setsampwidth(2);f.setframerate(RATE);f.writeframes(samples.tobytes())
def generate():
 OUT.mkdir(exist_ok=True)
 for n,(tempo,root,pulse,pad) in TRACKS.items():
  seconds=64*60/tempo; ratios=[1,1.189207,1.334840,1.498307,1.334840,1.189207,1.587401,1]
  melody=[0,2,1,3,2,4,1,0,3,5,2,1,4,2,0,1]
  def values():
   for i in range(round(RATE*seconds)):
    t=i/RATE;beat=t*tempo/60;local=beat%1;bar=int(beat)//4;f=root*ratios[bar%8]
    bass=pad*(math.sin(math.tau*f*t)+.25*math.sin(math.tau*f*1.498307*t))
    rhythm=pulse*math.sin(math.tau*f*2*t)*math.exp(-9*local)*min(1,local*80)
    note=f*2*(2**(melody[(int(beat)//2)%16]/12))
    lead=.035*math.sin(math.tau*note*t)*math.exp(-2*(beat%2))*min(1,(beat%2)*18)
    # 结尾衰减和交叉淡入另在AudioSystem管理。各曲目64拍、八个和声小节。
    fade=min(1,t/.15,(seconds-t)/.3)
    yield (bass+rhythm+lead)*max(0,fade)
  save(n,values())
 for n,(f1,f2,duration) in SFX.items():
  save(n,(.23*math.sin(math.tau*(f1*t+(f2-f1)*t*t/(2*duration)))*math.exp(-4*t/duration)*min(1,t/.008) for t in (i/RATE for i in range(round(RATE*duration)))))
 p=ROOT/'data/audio.json';d=json.loads(p.read_text())
 for n in TRACKS:d['music'][n]='res://assets/audio/v0.8/'+n+'.wav'
 for n in SFX:d.setdefault('depth_sfx',{})[n]='res://assets/audio/v0.8/'+n+'.wav'
 p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
if __name__=='__main__':generate()
