"""Numeric checks only. They do not replace listening, mixing or music review."""
from pathlib import Path
import numpy as np
import soundfile as sf

root = Path(__file__).resolve().parents[1] / 'assets/audio'

def read(relative):
    x, rate = sf.read(root / relative, dtype='float32', always_2d=True)
    assert np.isfinite(x).all()
    assert np.max(np.abs(x)) < .99
    return x, rate

x, sr = read('music/menu.ogg')
assert sr == 32000 and x.shape == (60*sr,2)
assert np.sqrt(np.mean(x*x)) > .01
assert np.mean(np.abs(x[:,0]-x[:,1])) > .001
step = np.max(np.abs(x[0]-x[-1]))
# Boundary is comfortably below ordinary high-frequency adjacent-sample changes.
assert step < .02 and step < np.max(np.abs(np.diff(x,axis=0)))
king, king_rate = read('music/boss_hollow_king.ogg')
assert king_rate == 32000 and king.shape == (64*king_rate,2)
assert np.sqrt(np.mean(king*king)) > .01
assert np.mean(np.abs(king[:,0]-king[:,1])) > .001
king_step = np.max(np.abs(king[0]-king[-1]))
assert king_step < .02 and king_step < np.max(np.abs(np.diff(king,axis=0)))
# Distinct, compact boss cues. Numeric integrity is not a listening test.
import hashlib
hashes = set()
for name in ('boss_executioner','boss_hollow_knight','boss_abyssal_beast','boss_hollow_king'):
    audio, rate = read('music/'+name+'.ogg')
    assert rate == 32000 and audio.shape == (64*rate,2)
    assert np.sqrt(np.mean(audio*audio)) > .01
    assert np.mean(np.abs(audio[:,0]-audio[:,1])) > .001
    assert np.max(np.abs(audio[0]-audio[-1])) < .02
    hashes.add(hashlib.sha256((root/'music'/(name+'.ogg')).read_bytes()).hexdigest())
assert len(hashes)==4
fx, rate = read('sfx/parry.ogg')
assert rate == 32000 and fx.shape[1] == 2 and .6 < len(fx)/rate < .8
assert np.max(np.abs(fx)) > .1
print(f'PASS menu and four distinct boss files, no clipping, loop boundaries {step:.5f}/{king_step:.5f}, parry duration {len(fx)/rate:.2f}s')
