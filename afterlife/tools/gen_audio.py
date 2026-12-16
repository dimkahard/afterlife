"""Legacy procedural audio generator.

WARNING: this overwrites the revised menu, all four boss themes and existing effects.
Use compose_afterlife_theme.py, compose_hollow_king_orchestral.py,
compose_three_boss_themes.py and compose_parry_sound.py for the newer assets;
do not run this generator over the project without explicitly restoring them.
"""
import numpy as np
import soundfile as sf
import os, math

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
os.makedirs(os.path.join(OUT, "sfx"), exist_ok=True)
os.makedirs(os.path.join(OUT, "music"), exist_ok=True)

rng = np.random.default_rng(1234)



class A(np.ndarray):
    """Array that broadcasts against length mismatches by trimming to min length."""
    def __new__(cls, input_array):
        obj = np.asarray(input_array).view(cls)
        return obj
    def _binop(self, other, op):
        if isinstance(other, np.ndarray) and other.ndim > 0 and len(other) != len(self):
            n = min(len(self), len(other))
            return op(self[:n], other[:n]).view(np.ndarray)
        r = op(np.asarray(self), other)
        if isinstance(r, np.ndarray) and r.ndim > 0:
            return A(r)
        return r
    def __mul__(self, other): return self._binop(other, np.multiply)
    def __rmul__(self, other): return self._binop(other, np.multiply)
    def __add__(self, other): return self._binop(other, np.add)
    def __radd__(self, other): return self._binop(other, np.add)
    def __truediv__(self, other): return self._binop(other, np.divide)
    def __sub__(self, other): return self._binop(other, np.subtract)
    def __isub__(self, other): return self._binop(other, np.subtract)
    def __imul__(self, other): return self._binop(other, np.multiply)
    def __iadd__(self, other): return self._binop(other, np.add)
    def __itruediv__(self, other): return self._binop(other, np.divide)

def fit(x, n=None):
    if n is None: return x
    if len(x) == n: return x
    if len(x) > n: return x[:n]
    return np.pad(x, (0, n - len(x)))

def save(data, name, kind="sfx", norm=0.9):
    peak = np.max(np.abs(data)) + 1e-9
    data = data / peak * norm
    path = os.path.join(OUT, kind, f"{name}.ogg")
    sf.write(path, data.astype(np.float32), SR, format="OGG", subtype="VORBIS")
    return path

def tone(*a, **k):
    return A(_tone(*a, **k))
def sweep(*a, **k):
    return A(_sweep(*a, **k))
def noise(n):
    return A(_noise(n))

def env(n, attack=0.01, decay=None, curve=2.0):
    e = np.ones(n)
    a = max(1, int(attack * SR))
    e[:a] = np.linspace(0, 1, a)
    if decay is None:
        decay = n / SR * 0.5
    d = max(1, int(decay * SR))
    tail = np.linspace(1, 0, min(d, n)) ** curve
    e[-len(tail):] *= tail
    return A(e)

def _noise(n):
    return rng.uniform(-1, 1, n)

def _tone(freq, dur, wave="sine", detune=0.0, phase=0.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = freq * (1 + detune)
    if wave == "sine":
        return np.sin(2 * np.pi * f * t + phase)
    if wave == "square":
        return np.sign(np.sin(2 * np.pi * f * t + phase))
    if wave == "saw":
        return 2 * ((f * t + phase / (2 * np.pi)) % 1.0) - 1
    if wave == "tri":
        return 2 * np.abs(2 * ((f * t) % 1.0) - 1) - 1
    return np.sin(2 * np.pi * f * t)

def _sweep(f0, f1, dur, wave="sine", curve="exp"):
    n = int(dur * SR)
    t = np.arange(n) / SR
    if curve == "exp":
        f = f0 * (f1 / f0) ** (t / max(t[-1], 1e-9))
    else:
        f = np.linspace(f0, f1, n)
    phase = 2 * np.pi * np.cumsum(f) / SR
    if wave == "sine":
        return np.sin(phase)
    if wave == "saw":
        return 2 * ((phase / (2 * np.pi)) % 1.0) - 1
    if wave == "square":
        return np.sign(np.sin(phase))
    return np.sin(phase)

def lowpass(x, cutoff, res=0.0):
    """Simple one-pole lowpass."""
    a = math.exp(-2 * math.pi * cutoff / SR)
    y = np.empty_like(x)
    acc = 0.0
    for i in range(len(x)):
        acc = (1 - a) * x[i] + a * acc
        y[i] = acc
    return y

def fast_lp(x, cutoff):
    """Vectorized-ish approximation via FFT brickwall."""
    X = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(len(x), 1 / SR)
    X[freqs > cutoff] = 0
    return A(np.fft.irfft(X, len(x)))

def fast_hp(x, cutoff):
    X = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(len(x), 1 / SR)
    X[freqs < cutoff] = 0
    return A(np.fft.irfft(X, len(x)))

def fast_bp(x, lo, hi):
    return fast_hp(fast_lp(x, hi), lo)

# ================= SFX =================
def gen_sfx():
    # sword swing: filtered noise whoosh with pitch rise
    n = int(0.22 * SR)
    s = noise(n) * env(n, 0.02, 0.15, 1.5)
    s = fast_bp(s, 700, 4500)
    # add motion
    mod = np.sin(np.linspace(0, 40, n)) * 0.5 + 0.5
    s *= mod
    save(s, "swing")

    # heavy swing: lower, longer
    n = int(0.38 * SR)
    s = noise(n) * env(n, 0.05, 0.25, 1.6)
    s = fast_bp(s, 250, 2200)
    save(s, "swing_heavy")

    # hit: low thump + noise crack
    n = int(0.16 * SR)
    thump = sweep(180, 60, 0.16) * env(n, 0.002, 0.1, 2.5)
    crack = noise(n) * env(n, 0.001, 0.05, 3.0)
    crack = fast_hp(crack, 1800)
    s = thump * 0.8 + crack * 0.7
    save(s, "hit")

    # crit: brighter, metallic ring
    n = int(0.3 * SR)
    ring = sum(tone(f, 0.3, "sine") for f in (2200, 3100, 4300)) / 3
    ring *= env(n, 0.002, 0.22, 2.5)
    crack = fast_hp(noise(n), 3000) * env(n, 0.001, 0.04, 3)
    s = ring * 0.6 + crack * 0.8
    save(s, "crit")

    # player hurt: dull impact + low growl
    n = int(0.3 * SR)
    s = (sweep(300, 90, 0.3, "saw") * 0.6 + fast_lp(noise(n), 900) * 0.5) * env(n, 0.005, 0.22, 2)
    save(s, "hit_taken")

    # dodge/roll: soft air
    n = int(0.25 * SR)
    s = fast_bp(noise(n), 1200, 6000) * env(n, 0.03, 0.18, 1.8)
    save(s, "dodge")
    save(s * 0.9, "roll")

    # death sting: descending dark tone
    n = int(1.2 * SR)
    s = sweep(220, 55, 1.2, "saw") * env(n, 0.05, 0.9, 1.4)
    sub = sweep(110, 30, 1.2, "sine") * env(n, 0.1, 0.9, 1.2)
    s = fast_lp(s + sub, 1200)
    save(s, "death")

    # enemy die: gurgly drop
    n = int(0.5 * SR)
    s = sweep(400, 70, 0.5, "square") * env(n, 0.01, 0.4, 2)
    s += fast_lp(noise(n), 600) * env(n, 0.01, 0.35, 2) * 0.6
    save(s, "enemy_die")

    # boss roar: layered growl
    n = int(1.4 * SR)
    growl = sweep(90, 55, 1.4, "saw") + sweep(140, 70, 1.4, "saw") * 0.7
    growl *= (1 + 0.4 * np.sin(2 * np.pi * 8 * np.arange(n) / SR))  # tremolo
    breath = fast_bp(noise(n), 200, 1400) * 0.5
    s = (growl * 0.7 + breath) * env(n, 0.08, 1.1, 1.5)
    s = fast_lp(s, 3000)
    save(s, "boss_roar")

    # pickup / soul gain: bright arpeggio blip
    n = int(0.25 * SR)
    s = np.zeros(n)
    for i, f in enumerate((660, 880, 1320)):
        seg = tone(f, 0.1, "sine") * env(int(0.1 * SR), 0.005, 0.07, 2)
        off = int(i * 0.055 * SR)
        s[off:off + len(seg)] += seg[:max(0, n - off)] if off + len(seg) <= n else seg[:n - off]
    save(s, "pickup")
    save(s, "soul_gain")

    # ui move: tick
    n = int(0.06 * SR)
    s = tone(900, 0.06, "square") * env(n, 0.002, 0.04, 3)
    save(s, "ui_move")
    # accept: two-note chime
    n = int(0.22 * SR)
    s = np.zeros(n)
    for i, f in enumerate((740, 1100)):
        seg = tone(f, 0.12, "sine") * env(int(0.12 * SR), 0.004, 0.09, 2)
        off = int(i * 0.07 * SR)
        s[off:off + len(seg)] += seg[:n - off]
    save(s, "ui_accept")
    # back: descending
    n = int(0.16 * SR)
    s = sweep(800, 400, 0.16, "sine") * env(n, 0.004, 0.12, 2)
    save(s, "ui_back")

    # ability cast: mystical swell
    n = int(0.5 * SR)
    s = sweep(300, 1200, 0.5, "sine") * 0.7 + sweep(450, 1800, 0.5, "tri") * 0.3
    shimmer = sum(tone(f, 0.5, "sine") for f in (2400, 3200, 4000)) / 3 * 0.2
    s = (s + shimmer) * env(n, 0.06, 0.4, 1.8)
    save(s, "ability")

    # dash: quick whoosh down
    n = int(0.3 * SR)
    s = sweep(2500, 400, 0.3, "saw") * env(n, 0.01, 0.24, 1.7)
    s = fast_lp(s, 4000)
    save(s, "dash")

    # echo spawn: ghostly reverse swell + chime
    n = int(0.9 * SR)
    ghost = sweep(700, 200, 0.9, "sine") * np.linspace(0.1, 1, n)
    ghost += sweep(1050, 300, 0.9, "sine") * np.linspace(0, 0.7, n)
    chime = tone(1568, 0.9, "sine") * env(n, 0.3, 0.5, 1.5) * 0.4
    s = (ghost + chime) * env(n, 0.15, 0.7, 1.3)
    save(s, "echo_spawn")

    # echo hit: ethereal strike
    n = int(0.2 * SR)
    s = (fast_bp(noise(n), 900, 5000) * 0.6 + tone(1400, 0.2, "sine") * 0.5) * env(n, 0.002, 0.16, 2.2)
    save(s, "echo_hit")

    # door: heavy stone slide
    n = int(0.7 * SR)
    grind = fast_lp(noise(n), 500) * (0.6 + 0.4 * np.sin(np.linspace(0, 60, n)))
    thud = sweep(120, 45, 0.2) * env(int(0.2 * SR), 0.002, 0.16, 2.5)
    s = grind * env(n, 0.1, 0.5, 1.5) * 0.8
    s[:len(thud)] += thud * 0.9
    save(s, "door")

    # level up: triumphant 3-note
    n = int(0.7 * SR)
    s = np.zeros(n)
    for i, f in enumerate((523, 659, 784, 1047)):
        seg = tone(f, 0.25, "tri") * env(int(0.25 * SR), 0.01, 0.2, 2)
        off = int(i * 0.1 * SR)
        end = min(n, off + len(seg))
        s[off:end] += seg[:end - off]
    save(s, "level_up")

    # heal: warm rising
    n = int(0.5 * SR)
    s = sweep(400, 900, 0.5, "sine") * env(n, 0.05, 0.4, 1.6)
    s += tone(1200, 0.5, "sine") * env(n, 0.15, 0.3, 1.5) * 0.3
    save(s, "heal")

    # stagger: crunch
    n = int(0.3 * SR)
    s = fast_lp(noise(n), 1500) * env(n, 0.002, 0.25, 2.5)
    s += sweep(150, 70, 0.3, "square") * 0.4 * env(n, 0.002, 0.2, 2)
    save(s, "stagger")

    # shield block: metallic clang
    n = int(0.4 * SR)
    clang = sum(tone(f, 0.4, "sine") for f in (1800, 2700, 3500, 5100)) / 4
    clang *= env(n, 0.002, 0.35, 2.2)
    save(clang, "shield")
    save(clang * 0.8, "boss_hit")

    # telegraph: ominous rising hum
    n = int(0.6 * SR)
    s = sweep(110, 220, 0.6, "saw") * env(n, 0.1, 0.45, 1.3)
    s = fast_lp(s, 900)
    save(s, "telegraph")

    # projectile: zappy
    n = int(0.25 * SR)
    s = sweep(900, 2400, 0.25, "square") * env(n, 0.01, 0.18, 2)
    s = fast_lp(s, 5000)
    save(s, "projectile")

    # wall hit: dull
    n = int(0.12 * SR)
    s = fast_lp(noise(n), 700) * env(n, 0.002, 0.09, 2.5)
    save(s, "wall")

    # chest open: creak + chime
    n = int(0.8 * SR)
    creak = sweep(200, 500, 0.3, "saw") * env(int(0.3 * SR), 0.05, 0.2, 1.5) * 0.4
    s = np.zeros(n)
    s[:len(creak)] += creak
    for i, f in enumerate((880, 1174, 1568)):
        seg = tone(f, 0.3, "sine") * env(int(0.3 * SR), 0.01, 0.25, 2)
        off = int((0.25 + i * 0.08) * SR)
        end = min(n, off + len(seg))
        s[off:end] += seg[:end - off] * 0.7
    save(s, "chest")

    # altar: deep resonant gong
    n = int(1.5 * SR)
    gong = sum(tone(f, 1.5, "sine") * (0.9 ** i) for i, f in enumerate((98, 147, 196, 294, 392)))
    gong *= env(n, 0.01, 1.3, 1.4)
    gong += fast_bp(noise(n), 300, 2000) * env(n, 0.002, 0.1, 3) * 0.5
    save(gong, "altar")

    # warning: alarm double-beep (boss phase)
    n = int(0.5 * SR)
    s = np.zeros(n)
    for i in range(2):
        seg = tone(620, 0.14, "square") * env(int(0.14 * SR), 0.01, 0.1, 2)
        off = int(i * 0.22 * SR)
        s[off:off + len(seg)] += seg
        seg2 = tone(780, 0.14, "square") * env(int(0.14 * SR), 0.01, 0.1, 2)
        s[off + len(seg):off + len(seg) + len(seg2)] += seg2
    save(s, "warning")

    # scatter (boss dispels echoes): breaking glass-ish ghosts
    n = int(0.8 * SR)
    s = fast_bp(noise(n), 2000, 8000) * env(n, 0.01, 0.4, 2) * 0.7
    s += sweep(1600, 300, 0.8, "tri") * env(n, 0.05, 0.6, 1.5) * 0.6
    save(s, "scatter")

    # perfect dodge: sharp shimmer
    n = int(0.35 * SR)
    s = sum(tone(f, 0.3, "sine") for f in (2000, 3000, 4500)) / 3
    s *= env(n, 0.002, 0.28, 2.5)
    save(s, "perfect")

    # secret unlock: eerie
    n = int(1.2 * SR)
    s = sweep(60, 240, 1.2, "saw") * env(n, 0.2, 0.9, 1.3)
    s = fast_lp(s, 700)
    save(s, "secret")

    print(f"SFX generated: {len(os.listdir(os.path.join(OUT, 'sfx')))}")

# ================= MUSIC =================
# Dark ambient procedural: drone pads, choir-ish sines, sparse percussion.
NOTE = lambda semi: 440.0 * 2 ** ((semi - 9) / 12.0)  # semitones from A4; use midi-like

def midi(m):
    return 440.0 * 2 ** ((m - 69) / 12.0)

def pad_chord(freqs, dur, amp=0.5, detune=0.006, attack=0.8, release=1.5):
    n = int(dur * SR)
    out = np.zeros(n)
    for f in freqs:
        for dt in (-detune, 0.0, detune):
            w = tone(f, dur, "saw", detune=dt)
            w += tone(f * 2, dur, "sine", detune=dt) * 0.3
            out += w
    out /= (len(freqs) * 3)
    # slow amplitude swell
    t = np.arange(n) / SR
    swell = 0.7 + 0.3 * np.sin(2 * np.pi * t / max(dur * 0.5, 0.1))
    e = np.ones(n)
    a = int(attack * SR); r = int(release * SR)
    if a > 0: e[:a] = np.linspace(0, 1, a)
    if r > 0 and r < n: e[-r:] *= np.linspace(1, 0, r)
    return out * e * swell * amp

def choir(freqs, dur, amp=0.35):
    """Formant-ish vocal pad: sines with vibrato."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for f in freqs:
        vib = 1 + 0.01 * np.sin(2 * np.pi * 5.2 * t + f)
        out += np.sin(2 * np.pi * f * t * vib)
        out += np.sin(2 * np.pi * f * 2 * t * vib) * 0.4
        out += np.sin(2 * np.pi * f * 3 * t * vib) * 0.15
    out /= len(freqs)
    e = np.ones(n)
    a = int(min(1.5, dur * 0.3) * SR); r = int(min(2.0, dur * 0.4) * SR)
    if a: e[:a] = np.linspace(0, 1, a)
    if r and r < n: e[-r:] *= np.linspace(1, 0, r)
    return out * e * amp

def kick(dur=0.3, f0=120, f1=40, amp=0.9):
    n = int(dur * SR)
    s = sweep(f0, f1, dur, "sine") * env(n, 0.002, dur * 0.8, 2)
    return s * amp

def tom(dur=0.25, f0=200, f1=90, amp=0.6):
    n = int(dur * SR)
    s = sweep(f0, f1, dur) * env(n, 0.003, dur * 0.7, 2)
    return s * amp

def hat(dur=0.08, amp=0.25, bright=9000):
    n = int(dur * SR)
    return fast_hp(noise(n), bright) * env(n, 0.001, dur * 0.6, 3) * amp

def taiko(dur=0.5, amp=1.0):
    n = int(dur * SR)
    s = sweep(90, 38, dur, "sine") * env(n, 0.002, dur * 0.85, 2)
    s += fast_lp(noise(n), 400) * env(n, 0.001, 0.06, 3) * 0.5
    return s * amp

def bell(f, dur=2.0, amp=0.4):
    n = int(dur * SR)
    s = np.zeros(n)
    for i, mul in enumerate((1, 2.76, 5.4, 8.9)):
        s += tone(f * mul, dur, "sine") * (0.85 ** i)
    s *= env(n, 0.002, dur * 0.9, 1.6)
    return s * amp / 2

def dark_bass(freq, dur, amp=0.5):
    n = int(dur * SR)
    s = tone(freq, dur, "saw") * 0.6 + tone(freq * 0.5, dur, "sine") * 0.5
    t = np.arange(n) / SR
    s *= 0.8 + 0.2 * np.sin(2 * np.pi * 0.4 * t)
    s = fast_lp(s, 400)
    e = np.ones(n)
    a = int(0.05 * SR); r = int(min(1.0, dur * 0.3) * SR)
    e[:a] = np.linspace(0, 1, a)
    if r < n: e[-r:] *= np.linspace(1, 0, r)
    return s * e * amp

def render_loop(parts, total_dur, amp=1.0):
    """parts: list of (time_offset, sample_array)."""
    n = int(total_dur * SR)
    out = np.zeros(n)
    for t, s in parts:
        off = int(t * SR)
        end = min(n, off + len(s))
        if off < n:
            out[off:end] += s[:end - off]
    # normalize softly
    peak = np.max(np.abs(out)) + 1e-9
    return out / peak * amp

def make_music_tracks():
    # ---- menu: slow dark drone + distant bells ----
    parts = []
    dur = 32.0
    parts.append((0, pad_chord([midi(33), midi(40), midi(45), midi(52)], dur, amp=0.5)))  # Am-ish
    parts.append((0, choir([midi(57), midi(60), midi(64)], dur, amp=0.22)))
    for i, t in enumerate(np.arange(2, dur - 2, 5.5)):
        parts.append((t, bell(midi(69 + (0 if i % 2 else 3)), 3.5, amp=0.3)))
    parts.append((0, dark_bass(midi(33), dur, amp=0.55)))
    save(render_loop(parts, dur, 0.85), "menu", "music")

    # ---- catacombs: low drone, heartbeat kick, minor choir ----
    dur = 28.0
    parts = []
    parts.append((0, pad_chord([midi(31), midi(38), midi(43)], dur, amp=0.45)))
    parts.append((0, dark_bass(midi(31), dur, 0.5)))
    parts.append((0, choir([midi(55), midi(58)], dur, amp=0.16)))
    for t in np.arange(0, dur, 1.4):
        parts.append((t, kick(0.35, 100, 36, 0.55 if (t // 1.4) % 2 else 0.75)))
    for t in np.arange(0.7, dur, 1.4):
        parts.append((t, hat(0.06, 0.14)))
    for i, t in enumerate(np.arange(3, dur, 7)):
        parts.append((t, bell(midi(45 + (i % 3) * 2), 2.5, 0.22)))
    save(render_loop(parts, dur, 0.8), "catacombs", "music")

    # ---- temple: ethereal choir + stone drums ----
    dur = 30.0
    parts = []
    parts.append((0, pad_chord([midi(36), midi(43), midi(48), midi(55)], dur, amp=0.4)))
    parts.append((0, choir([midi(60), midi(63), midi(67)], dur, amp=0.28)))
    parts.append((0, dark_bass(midi(36), dur, 0.4)))
    for t in np.arange(0, dur, 2.0):
        parts.append((t, taiko(0.6, 0.55)))
    for t in np.arange(1.0, dur, 2.0):
        parts.append((t, tom(0.3, 180, 80, 0.3)))
    for i, t in enumerate(np.arange(1.5, dur, 4)):
        parts.append((t, bell(midi(72 - i % 2 * 4), 3, 0.2)))
    save(render_loop(parts, dur, 0.8), "temple", "music")

    # ---- abyss: dissonant shimmer, deep swells ----
    dur = 30.0
    parts = []
    parts.append((0, pad_chord([midi(30), midi(36), midi(41), midi(47)], dur, amp=0.5, detune=0.012)))
    parts.append((0, dark_bass(midi(30), dur, 0.6)))
    # dissonant high shimmer
    n = int(dur * SR)
    shimmer = np.zeros(n)
    for f in (midi(74), midi(75.1), midi(79), midi(80.3)):
        t = np.arange(n) / SR
        shimmer += np.sin(2 * np.pi * f * t + 3 * np.sin(2 * np.pi * 0.13 * t)) * 0.15
    e = 0.5 + 0.5 * np.sin(2 * np.pi * np.arange(n) / SR * 0.09)
    parts.append((0, shimmer * e))
    for t in np.arange(0.5, dur, 3.5):
        parts.append((t, taiko(0.9, 0.7)))
    for t in np.arange(2.25, dur, 3.5):
        parts.append((t, kick(0.4, 90, 32, 0.5)))
    save(render_loop(parts, dur, 0.8), "abyss", "music")

    # ---- citadel: gothic organ-ish + war drums ----
    dur = 30.0
    parts = []
    parts.append((0, pad_chord([midi(34), midi(41), midi(46), midi(53)], dur, amp=0.48)))
    parts.append((0, choir([midi(58), midi(62), midi(65)], dur, amp=0.25)))
    parts.append((0, dark_bass(midi(34), dur, 0.55)))
    for t in np.arange(0, dur, 1.0):
        parts.append((t, taiko(0.4, 0.6 if int(t) % 2 else 0.8)))
    for t in np.arange(0.5, dur, 1.0):
        parts.append((t, tom(0.2, 220, 100, 0.3)))
    for i, t in enumerate(np.arange(0, dur, 4)):
        parts.append((t, bell(midi(58 + (i % 2) * 5), 2.5, 0.25)))
    save(render_loop(parts, dur, 0.82), "citadel", "music")

    # ---- boss themes: intense variants ----
    # executioner boss: pounding, slow, heavy
    dur = 26.0
    parts = []
    parts.append((0, pad_chord([midi(31), midi(37), midi(43)], dur, amp=0.5, detune=0.01)))
    parts.append((0, dark_bass(midi(31), dur, 0.65)))
    for t in np.arange(0, dur, 0.7):
        parts.append((t, taiko(0.55, 0.95)))
    for t in np.arange(0.35, dur, 0.7):
        parts.append((t, kick(0.3, 130, 40, 0.6)))
    for t in np.arange(0, dur, 2.8):
        parts.append((t, bell(midi(43), 1.8, 0.3)))
    # alarm stabs
    for t in np.arange(1.4, dur, 5.6):
        n = int(0.5 * SR)
        stab = sweep(300, 900, 0.4, "square") * env(n, 0.02, 0.35, 1.6)
        stab = fast_lp(stab, 2500)
        parts.append((t, stab * 0.35))
    save(render_loop(parts, dur, 0.85), "boss_executioner", "music")

    # hollow knight boss: fast strings-like arps + choir
    dur = 28.0
    parts = []
    parts.append((0, pad_chord([midi(33), midi(40), midi(45)], dur, amp=0.42, detune=0.008)))
    parts.append((0, dark_bass(midi(33), dur, 0.5)))
    parts.append((0, choir([midi(57), midi(62)], dur, amp=0.2)))
    # arpeggio 16ths
    arp_notes = [57, 60, 64, 67, 64, 60]
    step = 0.18
    t = 0.0
    idx = 0
    while t < dur:
        n = int(0.2 * SR)
        s = tone(midi(arp_notes[idx % len(arp_notes)]), 0.2, "tri") * env(n, 0.01, 0.15, 2) * 0.3
        parts.append((t, s))
        t += step; idx += 1
    for t in np.arange(0, dur, 1.4):
        parts.append((t, taiko(0.4, 0.7)))
    save(render_loop(parts, dur, 0.85), "boss_hollow_knight", "music")

    # abyssal beast boss: chaotic, growls
    dur = 26.0
    parts = []
    parts.append((0, pad_chord([midi(30), midi(36), midi(42)], dur, amp=0.5, detune=0.015)))
    parts.append((0, dark_bass(midi(30), dur, 0.6)))
    for t in np.arange(0, dur, 0.5):
        parts.append((t, taiko(0.45, 1.0 if int(t * 2) % 2 else 0.7)))
    for t in np.arange(0.25, dur, 0.5):
        parts.append((t, hat(0.07, 0.2, 6000)))
    # growl swells
    for t in np.arange(2, dur, 6):
        n = int(3 * SR)
        g = sweep(70, 110, 3, "saw") * (1 + 0.5 * np.sin(2 * np.pi * 6 * np.arange(n) / SR))
        g = fast_lp(g, 500) * env(n, 0.8, 1.5, 1.3)
        parts.append((t, g * 0.5))
    save(render_loop(parts, dur, 0.85), "boss_abyssal_beast", "music")

    # hollow king boss: grand gothic
    dur = 30.0
    parts = []
    parts.append((0, pad_chord([midi(34), midi(41), midi(48), midi(53)], dur, amp=0.5)))
    parts.append((0, choir([midi(58), midi(61), midi(65), midi(70)], dur, amp=0.3)))
    parts.append((0, dark_bass(midi(34), dur, 0.55)))
    for t in np.arange(0, dur, 1.0):
        parts.append((t, taiko(0.5, 0.85)))
    for t in np.arange(0.5, dur, 1.0):
        parts.append((t, tom(0.25, 240, 110, 0.4)))
    for i, t in enumerate(np.arange(0, dur, 3.5)):
        parts.append((t, bell(midi(70 - (i % 3) * 5), 3, 0.3)))
    # organ stabs
    for t in np.arange(1.75, dur, 7):
        n = int(1.6 * SR)
        stab = sum(tone(midi(m), 1.6, "saw") for m in (46, 53, 58, 62)) / 4
        stab = fast_lp(stab, 2400) * env(n, 0.03, 1.3, 1.6)
        parts.append((t, stab * 0.45))
    save(render_loop(parts, dur, 0.85), "boss_hollow_king", "music")

    # first death boss: distorted time-loop
    dur = 28.0
    parts = []
    parts.append((0, pad_chord([midi(29), midi(35), midi(41), midi(46)], dur, amp=0.5, detune=0.02)))
    parts.append((0, dark_bass(midi(29), dur, 0.6)))
    # reversed-feel swells (attack-heavy envelopes)
    for t in np.arange(0, dur, 4):
        n = int(3.5 * SR)
        rv = sweep(400, 150, 3.5, "saw")
        rv = fast_lp(rv, 1500)
        env_r = np.linspace(0, 1, n) ** 2.5
        parts.append((t, rv * env_r * 0.4))
    # glitchy pulse
    for t in np.arange(0, dur, 0.31):
        n = int(0.12 * SR)
        s = tone(midi(81), 0.12, "square") * env(n, 0.002, 0.09, 3) * 0.18
        parts.append((t, s))
    for t in np.arange(0, dur, 1.55):
        parts.append((t, taiko(0.6, 0.9)))
    save(render_loop(parts, dur, 0.85), "boss_first_death", "music")

    # victory / ending theme: bittersweet
    dur = 24.0
    parts = []
    parts.append((0, pad_chord([midi(41), midi(48), midi(53), midi(57)], dur, amp=0.4)))
    parts.append((0, choir([midi(65), midi(69), midi(72)], dur, amp=0.26)))
    for i, t in enumerate(np.arange(1, dur - 2, 3)):
        parts.append((t, bell(midi(77 - i % 2 * 5), 3, 0.3)))
    save(render_loop(parts, dur, 0.75), "ending", "music")

    # sanctum (between runs): quiet hope
    dur = 24.0
    parts = []
    parts.append((0, pad_chord([midi(38), midi(45), midi(50), midi(57)], dur, amp=0.38)))
    parts.append((0, choir([midi(62), midi(66)], dur, amp=0.2)))
    for t in np.arange(2, dur - 2, 6):
        parts.append((t, bell(midi(74), 4, 0.25)))
    save(render_loop(parts, dur, 0.7), "sanctum", "music")

    print(f"Music generated: {len(os.listdir(os.path.join(OUT, 'music')))}")

if __name__ == "__main__":
    gen_sfx()
    make_music_tracks()
    total = sum(os.path.getsize(os.path.join(dp, f))
                for dp, _, fs in os.walk(OUT) for f in fs)
    print(f"Total audio: {total / 1024 / 1024:.2f} MB")
