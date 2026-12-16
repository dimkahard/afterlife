"""Original synthesized boss music for AFTERLIFE: Hollow King.

32 bars, 120 BPM, D minor, 64 s, 32 kHz stereo. Melody deliberately recalls
an interval from the menu but has a separate combat arrangement. No borrowed
recordings or samples; this is a synthetic ensemble, not a real orchestra.
Notes/ambience are mixed circularly so the last reverb tail joins the loop.
Requires numpy, scipy and soundfile with Vorbis support.
"""
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy import signal
from compose_afterlife_theme import voice

SR = 32000
BEAT = 0.5
BARS = 32
N = round(BARS * 4 * BEAT * SR)
rng = np.random.default_rng(275109)
# D minor, Bb major, G minor, A major with inversions for a dark-modal pull.
HARMONY = [[38,45,50,53],[34,41,46,50],[31,38,43,46],[33,40,45,49],
           [38,45,50,53],[36,43,48,52],[34,41,46,50],[33,40,45,49]]
# Motifs are (beat offset, MIDI, duration); explicit rests avoid an endless wall.
LEAD = [
 [(0,62,1),(1,65,.5),(1.5,69,.5),(2,74,1.5)],
 [(0,70,1),(1,69,.5),(1.5,65,.5),(2,62,1.5)],
 [(0,67,1),(1,70,1),(2,74,.75),(3,77,.75)],
 [(0,76,1.5),(1.5,73,.5),(2,69,1.5)],
 [(0,74,1),(1,77,.5),(1.5,76,.5),(2,74,1),(3,69,.75)],
 [(0,72,1),(1,69,1),(2,67,1.5)],
 [(0,70,.75),(.75,74,.75),(1.5,77,.5),(2,74,1),(3,70,.75)],
 [(0,69,1.5),(1.5,73,.5),(2,76,1),(3,73,.75)],
]

def drum(kind):
    length = {'low': 1.05, 'snare': .45, 'metal': 1.8}[kind]
    t = np.arange(round(length*SR),dtype=np.float64)/SR
    if kind == 'low':
        hz = 45 + 85*np.exp(-t*9)
        tone = np.sin(2*np.pi*np.cumsum(hz)/SR)*np.exp(-t*3.8)
        return (tone + .085*rng.standard_normal(len(t))*np.exp(-t*35)).astype(np.float32)
    if kind == 'snare':
        noise = rng.standard_normal(len(t))
        filtered = signal.sosfilt(signal.butter(2,[500,3500],btype='bandpass',fs=SR,output='sos'),noise)
        return (.45*filtered*np.exp(-t*12)+.22*np.sin(2*np.pi*185*t)*np.exp(-t*17)).astype(np.float32)
    noise = rng.standard_normal(len(t))
    filtered = signal.sosfilt(signal.butter(2,3200,btype='highpass',fs=SR,output='sos'),noise)
    return (.30*filtered*np.exp(-t*3.2)).astype(np.float32)

def put(bus, clip, seconds, gain):
    start = round(seconds*SR) % N
    split = min(len(clip),N-start)
    bus[start:start+split] += clip[:split]*gain
    if split < len(clip): bus[:len(clip)-split] += clip[split:]*gain

def main():
    left = np.zeros(N,dtype=np.float32)
    right = np.zeros(N,dtype=np.float32)
    def add(clip, beat, gain, pan=0):
        put(left,clip,beat*BEAT,gain*np.sqrt((1-pan)/2))
        put(right,clip,beat*BEAT,gain*np.sqrt((1+pan)/2))
    for bar in range(BARS):
        start = bar*4
        chord = HARMONY[bar%8]
        # Four deliberate acts: ominous entrance, pursuit, apex, return to the loop.
        strength = .68 if bar < 4 else (1.0 if bar < 16 else (1.15 if bar < 24 else .86))
        for j,note in enumerate(chord):
            add(voice(note,BEAT*3.8,'strings'),start,.045*strength,[-.55,-.2,.2,.55][j])
            if j > 0:
                add(voice(note+12,BEAT*3.8,'choir'),start,.017*strength,[-.3,0,.3][j-1])
        for beat,note,duration in LEAD[bar%8]:
            # Introduce the identity before reinforcing it an octave up at the apex.
            add(voice(note,BEAT*duration,'horn'),start+beat,.064*strength,.12)
            if 16 <= bar < 24:
                add(voice(note+12,BEAT*duration,'strings'),start+beat,.018,-.46)
        # Repeated strings with rhythmic rests and alternating stereo placement.
        if bar >= 4:
            order = [1,2,3,2,1,2,3,2]
            for k in range(8):
                if k == 7 and bar%4 == 3: continue
                pitch = chord[order[k]]+12
                add(voice(pitch,BEAT*.28,'strings'),start+k*.5,.019*strength, -.64 if k%2==0 else .64)
        # Sparse opening gives way to pounding but readable accents.
        beats = [0,2] if bar < 8 else ([0,1.5,2,3.5] if bar < 24 else [0,2])
        for beat in beats:
            add(drum('low'),start+beat,.17*strength,0)
        if bar >= 8:
            for beat in [1,3]: add(drum('snare'),start+beat,.064*strength,.12)
        if bar%4 == 0: add(drum('metal'),start,.045*strength,.55)
        if bar in [0,8,16,24]: add(voice(chord[2]+24,BEAT*.8,'bell'),start,.045,.48)
    # Small circular stereo ambience: no external impulse response or samples.
    dry_l,dry_r = left.copy(),right.copy()
    for delay,gain in ((.071,.105),(.151,.085),(.267,.065),(.409,.048),(.613,.033),(.913,.02)):
        shift = round(delay*SR)
        left += np.roll(dry_r,shift)*gain
        right += np.roll(dry_l,shift+71)*gain
    stereo = np.stack((left,right),axis=1)
    peak = float(np.max(np.abs(stereo)))
    stereo *= .78/max(peak,1e-9)
    target = Path(__file__).resolve().parent.parent/'assets/audio/music/boss_hollow_king.ogg'
    sf.write(target,stereo,SR,format='OGG',subtype='VORBIS')
    print(f'{target}: {N/SR:.3f}s stereo {SR}Hz, peak {np.max(np.abs(stereo)):.3f}')
if __name__ == '__main__': main()
