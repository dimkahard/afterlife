"""Three original AFTERLIFE boss cues, using the project's compact CC0 samples.

Distinct themes for Executioner, Hollow Knight and Abyssal Beast. No melodies
from other games. Sample provenance/license: audio_samples/vsco2/MANIFEST.json.
Strings, horns and timpani are sourced from Versilian Studios VSCO 2 CE (CC0);
choir and additional percussion are synthesized. This is a sampled mockup,
not a recording of an orchestra performing the composition.
"""
from functools import lru_cache
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy import signal
from compose_afterlife_theme import voice
from compose_hollow_king_orchestral import load_sample, BANK

SR=32000
# Thirty / thirty-two / thirty-six bars deliberately yield exact 64-second loops.
SCORES={
 'boss_executioner': {
  'bpm':112.5,'bars':30,'seed':1001,'profile':'heavy',
  'chords':[[38,45,50,53],[34,41,46,50],[31,38,43,46],[33,40,45,49],
            [38,45,50,53],[37,44,49,52],[34,41,46,50],[33,40,45,49]],
  'melody':[[(0,62,1.5),(2,65,.6),(3,57,.8)],[(0,58,1),(1.5,62,.8),(3,65,.8)],
            [(0,55,1.5),(2,58,.7),(3,62,.8)],[(0,61,1.5),(2,64,.7),(3,57,.8)],
            [(0,62,1),(1,65,.7),(2,69,1.5)],[(0,61,1),(1,64,.7),(2,68,1.5)],
            [(0,70,1.5),(2,65,.8),(3,62,.8)],[(0,64,1),(1,61,.8),(2,57,1.5)]]},
 'boss_hollow_knight': {
  'bpm':120,'bars':32,'seed':1002,'profile':'duelist',
  'chords':[[40,47,52,55],[36,43,48,52],[33,40,45,48],[35,42,47,51],
            [40,47,52,55],[38,45,50,54],[36,43,48,52],[35,42,47,51]],
  'melody':[[(0,76,.8),(1,71,.7),(2,67,.8),(3,71,.6)],[(0,72,1.1),(1.5,76,.6),(2.5,79,1)],
            [(0,81,.8),(1,76,.7),(2,72,.7),(3,69,.7)],[(0,71,1.3),(1.5,75,.6),(2.5,78,1)],
            [(0,79,.6),(.75,76,.6),(1.5,71,.6),(2.25,76,.6),(3,83,.8)],[(0,78,.8),(1,74,.7),(2,69,1.4)],
            [(0,76,1),(1,72,.8),(2,67,.8),(3,72,.7)],[(0,75,1.4),(1.5,71,.7),(2.5,66,1)]]},
 'boss_abyssal_beast': {
  'bpm':135,'bars':36,'seed':1003,'profile':'savage',
  'chords':[[36,43,48,51],[32,39,44,48],[35,41,47,50],[31,38,43,47],
            [36,43,48,51],[34,41,46,50],[32,39,44,48],[31,38,43,47]],
  'melody':[[(0,60,.6),(.75,63,.6),(1.5,67,.6),(2.25,72,.6),(3,70,.8)],[(0,68,1),(1,63,.6),(1.75,60,.6),(2.5,56,1)],
            [(0,59,.7),(.75,65,.6),(1.5,71,.6),(2.25,74,.6),(3,71,.8)],[(0,67,.7),(.75,62,.7),(1.5,59,.6),(2.25,55,1)],
            [(0,72,.6),(.75,75,.6),(1.5,74,.6),(2.25,72,.6),(3,67,.8)],[(0,70,.8),(1,74,.6),(1.75,77,.6),(2.5,74,1)],
            [(0,68,.7),(.75,63,.7),(1.5,60,.7),(2.25,56,1)],[(0,59,.7),(.75,62,.7),(1.5,67,.6),(2.25,71,.6),(3,62,.8)]]},
}

@lru_cache(maxsize=2048)
def note(kind,midi,length_seconds):
 root,name=min(BANK[kind],key=lambda a:abs(a[0]-midi))
 src=load_sample(name)
 ratio=2**((midi-root)/12)
 release=.12 if kind=='spic' else .2
 n=round((length_seconds+release)*SR)
 times=np.arange(n,dtype=np.float64)
 idx=times*ratio
 source_index=np.arange(len(src),dtype=np.float64)
 data=np.stack([np.interp(idx,source_index,src[:,c],left=0,right=0) for c in range(2)],axis=1).astype('float32')
 attack=.018 if kind=='spic' else (.08 if kind=='brass' else .11)
 t=times/SR
 env=np.minimum(1,t/attack)*np.minimum(1,np.maximum(0,(length_seconds+release-t)/release))
 return data*env[:,None]

def generate(track,score):
 beat=60/score['bpm']
 size=round(score['bars']*4*beat*SR)
 assert size==64*SR
 mix=np.zeros((size,2),dtype='float32')
 rng=np.random.default_rng(score['seed'])
 def put(clip,position,gain,pan=0):
  if clip.ndim==1:clip=np.column_stack((clip,clip))
  clip=clip*np.array([np.sqrt((1-pan)/2),np.sqrt((1+pan)/2)],dtype='float32')*gain
  start=round(position*beat*SR)%size
  split=min(len(clip),size-start)
  mix[start:start+split]+=clip[:split]
  if split<len(clip):mix[:len(clip)-split]+=clip[split:]
 def n(kind,pitch,beats):return note(kind,pitch,round(beats*beat,5))
 def drum(kind):
  t=np.arange(round((.9 if kind=='low' else .50)*SR))/SR
  if kind=='low':
   f=42+78*np.exp(-t*9)
   return (np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t*3.8)+.07*rng.standard_normal(len(t))*np.exp(-t*28)).astype('float32')
  noise=rng.standard_normal(len(t))
  shaped=signal.sosfilt(signal.butter(2,[500,3200],btype='bandpass',fs=SR,output='sos'),noise)
  return (shaped*.34*np.exp(-t*12)).astype('float32')
 timpani=[load_sample('timpani_1'),load_sample('timpani_3')]
 for bar in range(score['bars']):
  chord=score['chords'][bar%8]
  start=bar*4
  level=.70 if bar<4 else (1.12 if score['bars']//2<=bar<score['bars']-6 else .96)
  profile=score['profile']
  for i,pitch in enumerate(chord):
   put(n('low',pitch,3.6),start,.095*level,[-.50,-.15,.15,.5][i])
  for i,pitch in enumerate(chord[1:]):
   put(n('strings',pitch+24,3.55),start,.038*level,[-.5,0,.5][i])
   put(voice(pitch+24,3.5*beat,'choir'),start,.011*level,[-.25,0,.25][i])
  for off,pitch,duration in score['melody'][bar%8]:
   if profile=='duelist':
    put(n('strings',pitch,duration),start+off,.10*level,-.22)
    if bar>=8:put(n('brass',pitch-12,duration),start+off,.045*level,.30)
   else:
    put(n('brass',pitch,duration),start+off,(.11 if profile=='heavy' else .095)*level,.12)
    if bar>=score['bars']//2: put(n('strings',pitch+12,duration),start+off,.043*level,-.35)
  if bar>=4:
   order=([1,2,3,2,1,2,3,2] if profile!='savage' else [1,3,2,3,1,2,3,1])
   for k,j in enumerate(order):
    if profile=='heavy' and k in (3,7):continue
    if profile=='duelist' and k==6 and bar%2:continue
    put(n('spic',chord[j]+24,.36),start+k*.5,(.060 if profile=='heavy' else .083)*level, -.55 if k%2==0 else .55)
  if profile=='heavy': beats=[0,1.5,2.5] if bar%2==0 else [0,2,3.25]
  elif profile=='duelist':beats=[0,2] if bar<8 else [0,1.5,2.5]
  else:beats=[0,1,2,3] if bar%2==0 else [0,.75,2,2.75,3.5]
  for k,off in enumerate(beats):
   put(drum('low'),start+off,(.13 if profile=='heavy' else .10)*level)
   clip=timpani[(bar+k)%2][:int(.85*SR)]
   fade=np.minimum(1,np.maximum(0,(len(clip)-np.arange(len(clip)))/(.12*SR)))
   put(clip*fade[:,None],start+off,(.33 if profile=='heavy' else .24)*level,-.20)
  if bar>=8:
   for off in ([1,3] if profile!='savage' else [1.5,3.5]):put(drum('snare'),start+off,.055*level,.18)
  if bar%8==0:put(voice(chord[2]+24,beat*.7,'bell'),start,.038,.45)
 dry=mix.copy()
 for delay,gain in ((.081,.1),(.157,.08),(.263,.06),(.407,.045),(.619,.03),(.911,.018)):
  shift=round(delay*SR)
  mix[:,0]+=np.roll(dry[:,1],shift)*gain
  mix[:,1]+=np.roll(dry[:,0],shift+71)*gain
 edge=round(.008*SR)
 ramp=np.sin(np.linspace(0,np.pi/2,edge,dtype='float32'))**2
 mix[:edge]*=ramp[:,None]
 mix[-edge:]*=ramp[::-1,None]
 peak=float(np.max(np.abs(mix)))
 mix*=.78/max(peak,1e-9)
 target=Path(__file__).resolve().parents[1]/'assets/audio/music'/(track+'.ogg')
 sf.write(target,mix,SR,format='OGG',subtype='VORBIS')
 print(f'{track}: {score["bpm"]} BPM, {score["bars"]} bars, {size/SR:.1f}s, RMS {np.sqrt(np.mean(mix*mix)):.3f}')

if __name__=='__main__':
 for name,score in SCORES.items():generate(name,score)
