"""Original synthesized main-theme arrangement for AFTERLIFE.

No samples, voices, or outside assets. Seeded percussion; loop length is exactly
24 4/4 bars at 96 BPM. Notes wrap into the start, as does the stereo delay tail.
Requires numpy, scipy, soundfile (libsndfile with Vorbis support).
"""
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy import signal

SR = 32000
BPM = 96
BEAT = 60 / BPM
BARS = 24
N = round(BARS * 4 * BEAT * SR)
RNG = np.random.default_rng(38015)
# All musical material below was written for this project: D-minor/modal colours.
CHORDS = [
 [38,45,50,53], [34,41,46,50], [29,36,41,45], [36,43,48,52],
 [38,45,50,53], [34,41,46,50], [31,38,43,46], [33,40,45,49],
 [38,45,50,53], [36,43,48,52], [34,41,46,50], [33,40,45,49],
 [38,45,50,53], [34,41,46,50], [31,38,43,46], [33,40,45,49],
 [34,41,46,50], [36,43,48,52], [38,45,50,53], [33,40,45,49],
 [34,41,46,50], [31,38,43,46], [33,40,45,49], [38,45,50,53],
]
# Each tuple is (offset in beats, MIDI note, duration in beats). Deliberate rests.
MELODY = [
 [(0,62,1.5),(1.5,65,.5),(2,69,1),(3,67,1)],
 [(0,65,2),(2,62,1),(3,60,1)],
 [(0,61,1.5),(1.5,64,.5),(2,69,2)],
 [(0,67,1),(1,64,1),(2,60,2)],
 [(0,62,1),(1,65,1),(2,69,1.5),(3.5,72,.5)],
 [(0,70,1.5),(1.5,69,.5),(2,65,2)],
 [(0,67,1),(1,70,1),(2,74,1.5),(3.5,72,.5)],
 [(0,69,2.5),(3,64,.5),(3.5,61,.5)],
 [(0,74,1.5),(1.5,72,.5),(2,69,1),(3,65,1)],
 [(0,72,1.5),(1.5,69,.5),(2,67,2)],
 [(0,70,1),(1,69,.5),(1.5,65,.5),(2,62,2)],
 [(0,69,2),(2,64,1),(3,61,1)],
 [(0,74,1),(1,77,1),(2,76,.5),(2.5,74,.5),(3,69,1)],
 [(0,70,1),(1,74,1),(2,77,2)],
 [(0,79,1),(1,77,1),(2,74,1),(3,70,1)],
 [(0,76,1.5),(1.5,73,.5),(2,69,2)],
 [(0,70,2),(2,65,1),(3,62,1)],
 [(0,72,1.5),(1.5,69,.5),(2,67,2)],
 [(0,74,1),(1,69,1),(2,65,1),(3,62,1)],
 [(0,69,2.5),(3,64,1)],
 [(0,70,1),(1,65,1),(2,62,2)],
 [(0,67,1.5),(1.5,70,.5),(2,74,2)],
 [(0,73,1),(1,69,1),(2,64,1),(3,61,1)],
 [(0,62,3),(3,57,.5),(3.5,60,.5)],
]

def hz(note): return 440.0 * 2.0 ** ((note - 69) / 12.0)

def envelope(t, dur, attack, release):
    # Includes a separate release after the nominal note length.
    return np.minimum(1.0, t / attack) * np.minimum(1.0, np.maximum(0.0, (dur + release - t) / release))

def voice(note, dur, instrument):
    if instrument == 'strings': attack, release = .28, .48
    elif instrument == 'choir': attack, release = .45, .8
    elif instrument == 'horn': attack, release = .10, .32
    else: attack, release = .008, 1.1
    t = np.arange(int((dur + release) * SR), dtype=np.float64) / SR
    f = hz(note)
    # Detuned additive voices give a synthetic ensemble, not real recordings.
    if instrument == 'strings':
        x = sum((np.sin(2*np.pi*f*d*t + .2) + .33*np.sin(4*np.pi*f*d*t) + .12*np.sin(6*np.pi*f*d*t)) for d in (.996,1,1.004))/3
        x *= (0.92 + .08*np.sin(2*np.pi*4.3*t))
    elif instrument == 'choir':
        vibrato = .7*np.sin(2*np.pi*4.4*t)
        phase = 2*np.pi*f*t + vibrato
        x = np.sin(phase) + .24*np.sin(2*phase) + .13*np.sin(3*phase)
    elif instrument == 'horn':
        phase = 2*np.pi*f*t + .3*np.sin(2*np.pi*4.7*t)
        x = np.sin(phase) + .40*np.sin(2*phase) + .19*np.sin(3*phase) + .08*np.sin(4*phase)
    else:
        x = np.sin(2*np.pi*f*t)*np.exp(-1.4*t) + .30*np.sin(2*np.pi*f*2.76*t)*np.exp(-3*t)
    return (x * envelope(t,dur,attack,release)).astype(np.float32)

def drum(kind):
    dur = 1.25 if kind == 'low' else .65
    t = np.arange(int(dur*SR), dtype=np.float64)/SR
    if kind == 'low':
        f = 44 + 70*np.exp(-t*10)
        phase = 2*np.pi*np.cumsum(f)/SR
        x = np.sin(phase)*np.exp(-t*3.3) + .12*RNG.standard_normal(len(t))*np.exp(-t*25)
    else:
        noise = RNG.standard_normal(len(t))
        filtered = signal.sosfilt(signal.butter(2,[350,2500],btype='bandpass',fs=SR,output='sos'),noise)
        x = filtered*np.exp(-t*10)*.5 + np.sin(2*np.pi*150*t)*np.exp(-t*15)*.3
    return x.astype(np.float32)

def put(bus, clip, offset, gain=1):
    """Circular mix preserves notes/reverb which cross the loop boundary."""
    pos = round(offset*SR) % N
    end = min(len(clip),N-pos)
    bus[pos:pos+end] += clip[:end]*gain
    if end < len(clip): bus[:len(clip)-end] += clip[end:]*gain

def main():
    l = np.zeros(N,dtype=np.float32)
    r = np.zeros(N,dtype=np.float32)
    def add(clip, beat, gain, pan=0):
        put(l,clip,beat*BEAT,gain*np.sqrt((1-pan)/2))
        put(r,clip,beat*BEAT,gain*np.sqrt((1+pan)/2))
    for bar,chord in enumerate(CHORDS):
        start = bar*4
        # Evolving texture while preserving a stable 24-bar loop.
        body = .72 if bar < 4 else (1.0 if bar < 20 else .79)
        for i,note in enumerate(chord):
            add(voice(note,BEAT*4,'strings'),start,.058*body,(-.48,-.2,.2,.48)[i])
            if i in (1,2,3): add(voice(note+12,BEAT*4,'choir'),start,.022*body,(-.3,0,.3)[i-1])
        for beat,note,length in MELODY[bar]:
            add(voice(note,BEAT*length,'horn'),start+beat,.078*body,.1)
            if bar in range(8,16): add(voice(note+12,BEAT*length,'strings'),start+beat,.025,-.38)
        # Broken inner strings, quieter during opening; rests let melody breathe.
        if bar >= 4 and bar < 20:
            for k in range(8):
                note = chord[[1,2,3,2,1,2,3,2][k]]+12
                add(voice(note,BEAT*.32,'strings'),start+k*.5,.018, -.6 if k%2==0 else .6)
        if 4 <= bar < 20:
            for b in (0,2): add(drum('low'),start+b,.16 if bar < 12 else .20,0)
            if bar >= 8:
                for b in (1,3): add(drum('snare'),start+b,.075,.08)
        if bar in (0,4,8,12,16,20): add(voice(chord[2]+24,BEAT*.55,'bell'),start,.055,.5)
    # Modest stereo ambience made from circular multi-tap echoes; loop is seamless.
    dry_l,dry_r = l.copy(),r.copy()
    for delay,gain in ((.083,.11),(.157,.09),(.269,.07),(.411,.05),(.617,.035),(.917,.023)):
        shift = round(delay*SR)
        l += np.roll(dry_r,shift)*gain
        r += np.roll(dry_l,shift+83)*gain
    stereo = np.stack((l,r),axis=1)
    # Controlled headroom; no hard clipping, no random or external samples.
    peak = float(np.max(np.abs(stereo)))
    stereo *= .79/max(peak,1e-9)
    target = Path(__file__).resolve().parent.parent/'assets/audio/music/menu.ogg'
    sf.write(target,stereo,SR,format='OGG',subtype='VORBIS')
    print(f'{target}: {N/SR:.3f}s, stereo {SR}Hz, peak {float(np.max(np.abs(stereo))):.3f}')
if __name__ == '__main__': main()
