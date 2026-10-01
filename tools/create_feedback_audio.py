#!/usr/bin/env python3
"""项目原创环境层：不采样录音、不引用外部旋律；固定种子和整数周期确保接缝连续。"""
from pathlib import Path
import wave,math,array,json,hashlib
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/audio/v0.10'
RATE=22050;SECONDS=32
TRACKS={'night_wind':[(7,.024),(13,.016),(29,.011),(71,.008)],'lantern_room':[(33,.025),(66,.012),(99,.008),(132,.004)],'danger_layer':[(47,.025),(93,.018),(137,.012)]}
def generate():
    OUT.mkdir(parents=True,exist_ok=True);rows=[]
    for name,partials in TRACKS.items():
        data=array.array('h')
        for i in range(RATE*SECONDS):
            t=i/RATE
            pulse=.5+.5*math.cos(math.tau*4*t) if name=='danger_layer' else .72+.28*math.cos(math.tau*t/SECONDS)
            value=sum(gain*math.sin(math.tau*freq*t) for freq,gain in partials)*pulse
            data.append(round(value*32767))
        p=OUT/(name+'.wav')
        with wave.open(str(p),'wb') as f:f.setnchannels(1);f.setsampwidth(2);f.setframerate(RATE);f.writeframes(data.tobytes())
        rows.append({'id':name,'author':'Emberwatch项目原创合成','source':'tools/create_feedback_audio.py','license':'CC0-1.0','seconds':SECONDS,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
    (OUT/'sources.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2)+'\n')
    (OUT/'LICENSE.txt').write_text('本目录由项目原创算法生成，无第三方采样与旋律。项目作者将本目录音频按CC0-1.0提供；不改变其它素材原许可。https://creativecommons.org/publicdomain/zero/1.0/\n')
    p=ROOT/'data/audio.json';d=json.loads(p.read_text())
    for name in TRACKS:d['music'][name]='res://assets/audio/v0.10/'+name+'.wav'
    
    for key,asset in [('depth_explore','night_wind'),('depth_rest','lantern_room'),('depth_shop','lantern_room')]:
        if asset not in d['playlists'][key]: d['playlists'][key].append(asset)
    p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
if __name__=='__main__':generate()
