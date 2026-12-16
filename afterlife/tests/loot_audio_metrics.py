"""Check decoded cue format, finite samples, headroom and a quiet tail."""
from pathlib import Path
import soundfile as sf
import numpy as np
root=Path(__file__).resolve().parents[1]/'assets/audio/sfx'
expected={'chest_open':.86,'loot_common':.48,'loot_magic':.68,'loot_rare':.94,'loot_legendary':1.18}
for name,length in expected.items():
 p=root/(name+'.ogg');audio,sr=sf.read(p,always_2d=True,dtype='float32')
 assert sr==32000 and audio.shape[1]==2 and abs(len(audio)/sr-length)<.01
 assert np.isfinite(audio).all() and .1<np.max(np.abs(audio))<.95
 assert np.sqrt(np.mean(audio[-int(.01*sr):]**2))<.01
 assert p.stat().st_size<30000
 print(name, 'peak',round(float(np.max(np.abs(audio))),3),'size',p.stat().st_size)
print('PASS five compact synthetic loot cues, stereo, headroom and tails')
