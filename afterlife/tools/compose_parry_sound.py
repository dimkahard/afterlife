"""Original synthetic metal-on-metal parry accent; no external recordings."""
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy import signal
SR = 32000
rng = np.random.default_rng(92066)
t = np.arange(round(.72 * SR)) / SR
# A brief broadband scrape, followed by non-harmonic, decaying metal modes.
noise = rng.standard_normal(len(t))
sos = signal.butter(3,[950,7500],btype='bandpass',fs=SR,output='sos')
crack = signal.sosfilt(sos,noise)*np.exp(-t*38)
ring = sum(a*np.sin(2*np.pi*f*t + p)*np.exp(-d*t) for f,a,d,p in [
    (680,.50,10,.1),(1034,.40,8,.4),(1477,.31,7,1.2),(2278,.20,9,.2),
    (3110,.12,12,.9),(4170,.08,16,.5)])
body = np.sin(2*np.pi*(170*t+50*(1-np.exp(-12*t))/12))*np.exp(-t*17)
mono = .35*crack + .48*ring + .16*body
# Short attack suppression prevents a discontinuity.
mono *= np.minimum(1,t/.0015)
left = mono + np.pad(mono[:-240],(240,0))*.09
right = mono + np.pad(mono[:-387],(387,0))*.09
stereo = np.column_stack([left,right]).astype(np.float32)
stereo *= .75/(np.max(np.abs(stereo))+1e-9)
out = Path(__file__).resolve().parent.parent/'assets/audio/sfx/parry.ogg'
sf.write(out,stereo,SR,format='OGG',subtype='VORBIS')
print(out)
