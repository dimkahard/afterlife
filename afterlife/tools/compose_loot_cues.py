"""Original deterministic synthetic chest/loot sounds, no external recordings.

32 kHz stereo Vorbis; the source synthesizes small wooden/metal transients and
non-harmonic resonances. These are preliminary cues, not final mastered audio.
"""
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy import signal

SR=32000
OUT=Path(__file__).resolve().parents[1]/'assets/audio/sfx'
OUT.mkdir(parents=True,exist_ok=True)

def tone(t,f,decay,partials=()):
 out=np.sin(2*np.pi*f*t)*np.exp(-decay*t)
 for ratio,amp,d in partials:
  out+=amp*np.sin(2*np.pi*f*ratio*t+0.31)*np.exp(-d*t)
 return out

def filtered_noise(n,rng,lo,hi):
 x=rng.standard_normal(n)
 return signal.sosfilt(signal.butter(3,[lo,hi],btype='bandpass',fs=SR,output='sos'),x)

def make(name,duration,seed,peaks,events,noise_amp=0.0):
 rng=np.random.default_rng(seed)
 t=np.arange(round(duration*SR))/SR
 mono=np.zeros_like(t)
 for at,f,amp,decay in events:
  local=t-at; mask=local>=0; x=local[mask]
  env=np.minimum(1.0,x/.004)
  mono[mask]+=amp*tone(x,f,decay,[(2.01,.24,decay*1.4),(3.91,.11,decay*1.8)])*env
 for at,amp,d in peaks:
  local=t-at; mask=local>=0; x=local[mask]
  transient=filtered_noise(len(x),rng,180,5500)
  mono[mask]+=amp*transient*np.exp(-d*x)*np.minimum(1.0,x/.0015)
 if noise_amp:
  mono+=noise_amp*filtered_noise(len(t),rng,1300,7500)*np.exp(-t*22)*np.minimum(1,t/.002)
 mono*=np.minimum(1,t/.003)*np.minimum(1,(duration-t)/.035)
 # Short, quiet offset reflections for width; no long tail into the next cue.
 l=mono+np.pad(mono[:-173],(173,0))*.075
 r=mono+np.pad(mono[:-281],(281,0))*.075
 stereo=np.column_stack([l,r]);stereo*=.68/max(1e-9,np.max(np.abs(stereo)))
 dest=OUT/f'{name}.ogg';sf.write(dest,stereo.astype(np.float32),SR,format='OGG',subtype='VORBIS')
 print(name,'duration',duration,'bytes',dest.stat().st_size)

if __name__=='__main__':
 # Weighted latch, creaking wooden motion and restrained hinge clink.
 make('chest_open',.86,501,[(0,.21,47),(.14,.10,20),(.37,.07,27)],
      [(.01,145,.23,18),(.17,210,.10,10),(.43,530,.08,12)],.025)
 # A single cue per enemy, chosen by the rarest item, not one per particle.
 make('loot_common',.48,502,[(0,.10,40)],[(.02,540,.26,11),(.06,810,.09,15)],.018)
 make('loot_magic',.68,503,[(0,.09,36)],[(.02,660,.22,8),(.11,990,.17,8)],.02)
 make('loot_rare',.94,504,[(0,.09,36)],[(.02,740,.20,7),(.12,1110,.16,7),(.23,1480,.12,8)],.02)
 make('loot_legendary',1.18,505,[(0,.10,34)],[(.02,660,.18,6),(.12,990,.15,6),(.23,1320,.13,7),(.34,1650,.10,8)],.02)
