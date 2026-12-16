"""Original Hollow King boss cue with compact CC0 orchestral samples.

32 bars at 120 BPM (64 s), stereo 32 kHz. Original melody/harmony; no music
from other games. Samples from Versilian Studios VSCO 2 CE (CC0), documented
with pinned source URLs and checksums in audio_samples/vsco2/MANIFEST.json.
Sustained/short strings, horns and timpani are sampled; subtle choir and drum
layers are synthesized. This is a mockup, not a recording of a full orchestra.
Requires numpy, scipy, soundfile. Deterministic output from a fixed RNG seed.
"""
from pathlib import Path
from functools import lru_cache
import numpy as np
import soundfile as sf
from scipy import signal
from compose_afterlife_theme import voice
from compose_hollow_king_theme import HARMONY, LEAD

SR=32000
BEAT=.5
N=32*4*int(BEAT*SR)
SAMPLES=Path(__file__).resolve().parent/'audio_samples/vsco2'
BANK={
 'low':[(36,'cello_c1'),(43,'cello_g1'),(50,'cello_d2'),(57,'cello_a2'),(60,'cello_c3'),(67,'cello_g3')],
 'strings':[(69,'vln_a3'),(72,'vln_c4'),(79,'vln_g4'),(86,'vln_d5')],
 'spic':[(72,'spic_c4'),(79,'spic_g4'),(86,'spic_d5')],
 'brass':[(57,'horn_a2'),(60,'horn_c3'),(74,'horn_d4'),(77,'horn_f4')],
}
rng=np.random.default_rng(85931)

@lru_cache(maxsize=None)
def load_sample(name):
 x,rate=sf.read(SAMPLES/(name+'.flac.source'),dtype='float32',always_2d=True)
 assert rate==SR and np.isfinite(x).all()
 if x.shape[1]==1:x=np.repeat(x,2,axis=1)
 # Trim quiet leader only; preserve the recorded attack.
 mag=np.max(np.abs(x),axis=1)
 hits=np.flatnonzero(mag > max(float(mag.max())*.015, .00001))
 start=max(0,int(hits[0])-int(.012*SR)) if len(hits) else 0
 x=x[start:]
 rms=float(np.sqrt(np.mean(x[:min(len(x),SR*2)]**2)))
 return x * min(3.5,.18/max(rms,1e-5))

@lru_cache(maxsize=1024)
def note(kind, midi, beats):
 root,name=min(BANK[kind],key=lambda item:abs(item[0]-midi))
 src=load_sample(name)
 ratio=2**((midi-root)/12)
 length=round((beats*BEAT+.20)*SR)
 t=np.arange(length,dtype=np.float64)
 # Resample pitch using interpolation. Samples are much longer than sustained
 # notes; short articulations naturally decay and are zero-padded if necessary.
 src_index=t*ratio
 n=np.arange(len(src),dtype=np.float64)
 out=np.stack([np.interp(src_index,n,src[:,c],left=0,right=0) for c in range(2)],axis=1).astype('float32')
 attack=.018 if kind=='spic' else (.09 if kind=='brass' else .12)
 release=.12 if kind=='spic' else .20
 seconds=t/SR
 env=np.minimum(1,seconds/attack)*np.minimum(1,np.maximum(0,(beats*BEAT+release-seconds)/release))
 return out*env[:,None]

def put(bus,clip,beat,gain,pan=0):
 start=round(beat*BEAT*SR)%N
 if clip.ndim==1:clip=np.column_stack((clip,clip))
 clip=clip*np.array([np.sqrt((1-pan)/2),np.sqrt((1+pan)/2)],dtype='float32')*gain
 split=min(len(clip),N-start)
 bus[start:start+split]+=clip[:split]
 if split<len(clip):bus[:len(clip)-split]+=clip[split:]

def synthetic_drum(kind):
 length=.85 if kind=='low' else .65
 t=np.arange(round(length*SR))/SR
 if kind=='low':
  f=43+75*np.exp(-t*10)
  return (np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t*4)+.08*rng.standard_normal(len(t))*np.exp(-t*30)).astype('float32')
 n=rng.standard_normal(len(t))
 filtered=signal.sosfilt(signal.butter(2,[450,3500],btype='bandpass',fs=SR,output='sos'),n)
 return (filtered*.35*np.exp(-t*11)).astype('float32')

def main():
 bus=np.zeros((N,2),dtype='float32')
 timpani=[load_sample('timpani_1'),load_sample('timpani_3')]
 for bar in range(32):
  start=bar*4
  chord=HARMONY[bar%8]
  level=.67 if bar<4 else (1.0 if bar<16 else (1.14 if bar<24 else .88))
  # Actual recorded cello section underpins sustained harmonies.
  for i,pitch in enumerate(chord):
   put(bus,note('low',pitch,3.65),start,.085*level,[-.48,-.2,.2,.48][i])
  # Upper sustained strings and a soft synthesized wordless-choir texture.
  for i,pitch in enumerate(chord[1:]):
   put(bus,note('strings',pitch+24,3.60),start,.042*level,[-.45,0,.45][i])
   put(bus,voice(pitch+24,BEAT*3.65,'choir'),start,.016*level,[-.3,0,.3][i])
  # French horn carries a distinct original melody; octave strings on climax.
  for beat,pitch,duration in LEAD[bar%8]:
   put(bus,note('brass',pitch,duration),start+beat,.115*level,.10)
   if 16<=bar<24: put(bus,note('strings',pitch+12,duration),start+beat,.052,-.35)
  if bar>=4:
   for k,j in enumerate([1,2,3,2,1,2,3,2]):
    if k==7 and bar%4==3: continue
    put(bus,note('spic',chord[j]+24,.42),start+k*.5,.077*level,-.52 if k%2==0 else .52)
  for beat in ([0,2] if bar<8 else ([0,1.5,2,3.5] if bar<24 else [0,2])):
   put(bus,synthetic_drum('low'),start+beat,.11*level)
   # Recorded orchestral timpani kept short so attacks do not swamp cues.
   clip=timpani[(bar+int(beat))%2][:int(.9*SR)]
   fade=np.minimum(1,np.maximum(0,(len(clip)-np.arange(len(clip)))/(.12*SR)))
   put(bus,clip*fade[:,None],start+beat,.32*level,-.18)
  if bar>=8:
   for beat in (1,3):put(bus,synthetic_drum('snare'),start+beat,.06*level,.15)
  if bar%8==0: put(bus,voice(chord[2]+24,BEAT*.8,'bell'),start,.042,.45)
 # Circular ambience maintains the actual reverb tail across the loop seam.
 dry=bus.copy()
 for seconds,gain in ((.083,.105),(.163,.085),(.271,.065),(.419,.048),(.631,.032),(.927,.019)):
  shift=round(seconds*SR)
  bus[:,0]+=np.roll(dry[:,1],shift)*gain
  bus[:,1]+=np.roll(dry[:,0],shift+73)*gain
 # A tiny 8 ms equal-power window at the wrap avoids a codec-induced click;
 # the rest of the musical tail is already circularly mixed above.
 edge=round(.008*SR)
 ramp=np.sin(np.linspace(0,np.pi/2,edge,dtype='float32'))**2
 bus[:edge]*=ramp[:,None]
 bus[-edge:]*=ramp[::-1,None]
 peak=float(np.max(np.abs(bus)))
 bus*=.78/max(peak,1e-9)
 target=Path(__file__).resolve().parent.parent/'assets/audio/music/boss_hollow_king.ogg'
 sf.write(target,bus,SR,format='OGG',subtype='VORBIS')
 print(f'{target}: {N/SR:.1f}s stereo, peak {np.max(np.abs(bus)):.3f}, RMS {np.sqrt(np.mean(bus*bus)):.3f}')
if __name__=='__main__':main()
