"""生成原创简谱合成音色，不读取或改编第三方录音；输出有限且可重建。"""
from pathlib import Path
import wave,math,array
ROOT=Path(__file__).resolve().parents[1]
RATE=22050
OUT=ROOT/'assets/audio/v0.7'
def save(name,values):
    samples=array.array('h',(int(max(-.8,min(.8,v))*32767) for v in values))
    with wave.open(str(OUT/(name+'.wav')),'wb') as f:
        f.setnchannels(1);f.setsampwidth(2);f.setframerate(RATE);f.writeframes(samples.tobytes())
def tone(freq,t): return math.sin(2*math.pi*freq*t)+.25*math.sin(2*math.pi*freq*2*t)
def run():
    OUT.mkdir(exist_ok=True)
    for name,freq in {'weapon_frost':760,'weapon_ember':180,'weapon_thunder':90,'weapon_wind':1100,'weapon_switch':430,'reaction':640,'shield_break':320,'build_complete':880}.items():
        duration=.28 if name!='build_complete' else .65
        save(name,(.19*tone(freq*(1-.25*i/(RATE*duration)),i/RATE)*math.exp(-9*i/(RATE*duration))*min(1,i/120) for i in range(int(RATE*duration))))
    for name,tempo,root in [('depth_battle',108,110),('depth_boss',138,82.4),('depth_danger',126,98),('depth_rest',72,130.8)]:
        duration=32*60/tempo
        values=[]
        ratios=[1,1.1892,1.4983,1.3348]
        for i in range(int(RATE*duration)):
            t=i/RATE;beat=t*tempo/60;local=beat%1;bar=int(beat)//4
            f=root*ratios[bar%4]
            # 声部在各拍边界自然衰减，首尾淡化以降低循环接缝。
            pad=.07*tone(f,t)*(.65+.35*math.cos(2*math.pi*local))
            pulse=.09*math.sin(2*math.pi*f*2*t)*math.exp(-8*local)*min(1,local*80)
            fade=min(1,t/.1,(duration-t)/.1)
            values.append((pad+pulse)*fade)
        save(name,values)
if __name__=='__main__':run()
