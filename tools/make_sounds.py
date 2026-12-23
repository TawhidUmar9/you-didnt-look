#!/usr/bin/env python3
"""Make every sound in audio/.

All of it is synthesised, except the laugh and the cough: those two are real, and
come from tools/recordings (sources and licences are in SOURCES.txt there).
Replace any file in audio/ with a sound of the same name and the game picks it up.

  python3 tools/make_sounds.py audio                 # write every sound
  python3 tools/make_sounds.py audio key_1 key_2     # write only these

Needs: numpy, scipy.
"""
import sys
import wave
from pathlib import Path

import numpy as np
from scipy.signal import butter, lfilter, sosfilt

SR = 32000
RECORDINGS = Path(__file__).parent / "recordings"
rng = np.random.default_rng(7)


def t(sec):
    return np.arange(int(sec * SR)) / SR


def noise(sec):
    return rng.uniform(-1, 1, int(sec * SR))


def band(x, lo, hi, order=2):
    if lo <= 0:
        sos = butter(order, hi, "lowpass", fs=SR, output="sos")
    elif hi >= SR / 2:
        sos = butter(order, lo, "highpass", fs=SR, output="sos")
    else:
        sos = butter(order, [lo, hi], "bandpass", fs=SR, output="sos")
    return sosfilt(sos, x)


def ring(freq, sec, decay):
    x = t(sec)
    return np.sin(2 * np.pi * freq * x) * np.exp(-x * decay)


def add(dst, src, at, gain=1.0):
    i = int(at * SR)
    n = min(len(src), len(dst) - i)
    if n > 0:
        dst[i:i + n] += src[:n] * gain


def loop(x, fade=0.6):
    """Cross-fade the tail into the head, so the file loops without a click."""
    n = int(fade * SR)
    k = np.sqrt(np.linspace(0, 1, n))
    head = x[:n] * k + x[-n:] * k[::-1]
    return np.concatenate([head, x[n:-n]])


def slow(sec, period):
    """A smooth random curve in 0..1, one new value every `period` seconds."""
    pts = rng.uniform(0, 1, int(sec / period) + 3)
    return np.interp(t(sec), np.arange(len(pts)) * period, pts)


def save(name, x, peak=0.8):
    x = np.asarray(x, float)
    x = x / (np.max(np.abs(x)) + 1e-9) * peak
    e = min(64, len(x) // 4)
    if not name.startswith("loop_"):
        x[-e:] *= np.linspace(1, 0, e)
    with wave.open(f"{OUT}/{name}.wav", "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


# ---- taps ------------------------------------------------------------------
def pencil_tap():
    """A pencil point set down on paper. Noise only: nothing in it rings."""
    x = band(noise(0.05), 1500, 6500) * np.exp(-t(0.05) * 190)
    add(x, band(noise(0.03), 250, 900) * np.exp(-t(0.03) * 150), 0, 0.5)
    add(x, band(noise(0.02), 3000, 9000) * np.exp(-t(0.02) * 300), 0.006, 0.4)
    return x


# ---- typewriter ------------------------------------------------------------
# The sound of the text. Every part is filtered noise, so a key clacks and never
# rings. Each variant has its own random numbers and so never changes.
def _own(seed):
    r = np.random.default_rng(1000 + seed)
    return r, lambda sec: r.uniform(-1, 1, int(sec * SR))


def key(seed):
    """A light portable typewriter: the scientist's thoughts."""
    r, nz = _own(seed)
    j = r.uniform(0.86, 1.16)                      # no two keys sit at the same pitch
    x = np.zeros(int(0.12 * SR))
    hit = r.uniform(0.007, 0.011)
    # the key goes down and the type bar leaves its rest
    add(x, band(nz(0.006), 3000 * j, 9000) * np.exp(-t(0.006) * 900), 0, 0.3)
    # the slug strikes the paper: the clack
    add(x, band(nz(0.045), 900 * j, 5200 * j) * np.exp(-t(0.045) * 150), hit, 1.0)
    # the rubber roller behind the paper
    add(x, band(nz(0.07), 140, 520 * j) * np.exp(-t(0.07) * 80), hit, 0.9)
    # the basket of type bars rattles
    add(x, band(nz(0.04), 2200 * j, 4200 * j, 1) * np.exp(-t(0.04) * 200), hit + 0.002, 0.15)
    # the bar falls back
    add(x, band(nz(0.012), 1800, 6000) * np.exp(-t(0.012) * 420), hit + r.uniform(0.036, 0.05), r.uniform(0.14, 0.24))
    return np.tanh(x * 1.3)


def key_heavy(seed):
    """A heavy office machine: everything the Authority prints."""
    r, nz = _own(50 + seed)
    j = r.uniform(0.92, 1.08)
    x = np.zeros(int(0.16 * SR))
    add(x, band(nz(0.06), 500 * j, 3200 * j) * np.exp(-t(0.06) * 110), 0.004, 1.0)
    add(x, band(nz(0.11), 60, 300) * np.exp(-t(0.11) * 55), 0.004, 1.2)
    add(x, band(nz(0.02), 300, 1500) * np.exp(-t(0.02) * 200), 0.05, 0.28)
    return np.tanh(x * 1.6)


def key_space():
    """The space bar: a dull knock with no clack."""
    r, nz = _own(99)
    x = band(nz(0.08), 100, 700) * np.exp(-t(0.08) * 110)
    add(x, band(nz(0.01), 1200, 4000) * np.exp(-t(0.01) * 400), 0, 0.22)
    return x


def stamp():
    x = band(noise(0.14), 60, 900) * np.exp(-t(0.14) * 55)
    add(x, ring(140, 0.12, 40), 0, 0.9)
    add(x, band(noise(0.02), 1500, 5000) * np.exp(-t(0.02) * 260), 0, 0.5)
    return x


def stamp_big():
    x = band(noise(0.7), 40, 700) * np.exp(-t(0.7) * 14)
    add(x, ring(62, 0.7, 7), 0, 1.6)
    add(x, ring(128, 0.4, 16), 0, 0.8)
    add(x, band(noise(0.04), 1200, 5000) * np.exp(-t(0.04) * 140), 0, 0.7)
    return np.tanh(x * 1.6)


def finger():
    x = ring(210, 0.12, 48)
    add(x, ring(330, 0.08, 80), 0, 0.35)
    add(x, band(noise(0.04), 200, 1600) * np.exp(-t(0.04) * 160), 0, 0.5)
    return x


def here():
    """The "I am here" tap. Always the same sound: floor, gap and door."""
    x = ring(118, 0.45, 15)
    add(x, ring(176, 0.3, 24), 0, 0.5)
    add(x, ring(92, 0.45, 12), 0.004, 0.6)
    add(x, band(noise(0.06), 120, 1400) * np.exp(-t(0.06) * 90), 0, 0.8)
    return x


# ---- objects ---------------------------------------------------------------
def drip():
    x = t(0.35)
    f = 1050 + 900 * (1 - np.exp(-x * 26))
    y = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x * 22)
    add(y, band(noise(0.02), 2000, 8000) * np.exp(-t(0.02) * 220), 0, 0.3)
    return y


def water():
    x = band(noise(1.8), 500, 5200) * (0.6 + 0.4 * slow(1.8, 0.05))
    e = np.minimum(1, t(1.8) * 14) * np.minimum(1, (1.8 - t(1.8)) * 2.2)
    return x * e


def step():
    x = band(noise(0.16), 90, 1300) * np.exp(-t(0.16) * 34)
    add(x, band(noise(0.1), 1500, 5000) * np.exp(-t(0.1) * 60), 0.02, 0.2)
    add(x, ring(74, 0.12, 30), 0, 0.5)
    return x


def door_shut():
    x = np.zeros(int(1.1 * SR))
    add(x, band(noise(0.8), 40, 500) * np.exp(-t(0.8) * 11), 0.05, 1.2)
    add(x, ring(58, 0.8, 8), 0.05, 1.4)
    add(x, band(noise(0.05), 900, 4000) * np.exp(-t(0.05) * 80), 0.05, 0.8)
    add(x, band(noise(0.05), 1500, 5000) * np.exp(-t(0.05) * 120), 0.2, 0.35)
    return np.tanh(x * 1.5)


def door_open():
    x = np.zeros(int(1.2 * SR))
    add(x, band(noise(0.04), 1500, 5000) * np.exp(-t(0.04) * 120), 0.02, 0.7)
    n = t(0.9)
    creak = np.sign(np.sin(2 * np.pi * np.cumsum(58 + 34 * n + 10 * np.sin(n * 17)) / SR))
    add(x, band(creak, 400, 2200) * np.sin(np.pi * n / 0.9) ** 2, 0.15, 0.35)
    return x


def crack():
    x = np.zeros(int(0.5 * SR))
    add(x, band(noise(0.05), 900, 9000) * np.exp(-t(0.05) * 90), 0, 2.0)
    add(x, band(noise(0.04), 1400, 9000) * np.exp(-t(0.04) * 130), 0.035, 1.2)
    add(x, ring(620, 0.12, 50), 0, 0.8)
    add(x, band(noise(0.35), 300, 3000) * np.exp(-t(0.35) * 16), 0.01, 0.25)
    return np.tanh(x * 1.4)


def crackle():
    x = band(noise(1.3), 700, 3600) * 0.12
    for _ in range(60):
        add(x, band(noise(0.012), 800, 6000) * np.exp(-t(0.012) * 400), rng.uniform(0, 1.25), rng.uniform(0.2, 1.1))
    x += np.sin(2 * np.pi * 100 * t(1.3)) * 0.05
    return x * np.minimum(1, (1.3 - t(1.3)) * 4)


def fork(down=False):
    x = np.zeros(int(0.7 * SR))
    for f, g, d in [(2350, 1, 14), (3720, 0.7, 20), (5210, 0.45, 26), (6900, 0.25, 34)]:
        add(x, ring(f, 0.6, d), 0, g)
        if down:
            add(x, ring(f * 0.99, 0.5, d * 1.5), 0.09, g * 0.5)
    if not down:
        scrape = band(noise(0.3), 2500, 7500) * np.sin(np.pi * t(0.3) / 0.3) ** 2
        add(x, scrape, 0.12, 0.5)
    add(x, band(noise(0.03), 700, 4000) * np.exp(-t(0.03) * 130), 0, 0.6)
    return x


def click():
    x = band(noise(0.06), 700, 5000) * np.exp(-t(0.06) * 130)
    add(x, ring(420, 0.05, 90), 0, 0.5)
    return x


def lever():
    x = np.zeros(int(0.4 * SR))
    add(x, band(noise(0.2), 300, 2400) * np.sin(np.pi * t(0.2) / 0.2), 0, 0.3)
    add(x, click(), 0.17, 1.2)
    add(x, ring(110, 0.15, 30), 0.17, 0.9)
    return x


def paper():
    x = band(noise(0.45), 1500, 9000) * slow(0.45, 0.025) ** 2
    return x * np.sin(np.pi * t(0.45) / 0.45)


def scribble():
    n = t(0.22)
    return band(noise(0.22), 1800, 6500) * (0.4 + 0.6 * np.abs(np.sin(2 * np.pi * 9 * n))) * np.sin(np.pi * n / 0.22) ** 0.7


def printer():
    x = np.zeros(int(0.9 * SR))
    for k in range(14):
        add(x, click(), k * 0.055, 0.6)
    return x + band(noise(0.9), 200, 900) * 0.08


def panel():
    x = np.zeros(int(1.0 * SR))
    add(x, band(noise(0.7), 150, 1500) * slow(0.7, 0.04) * np.sin(np.pi * t(0.7) / 0.7), 0, 0.7)
    add(x, ring(96, 0.4, 14), 0.62, 1.0)
    add(x, band(noise(0.1), 200, 1600) * np.exp(-t(0.1) * 45), 0.62, 0.8)
    return x


def beam():
    n = t(1.4)
    return band(noise(1.4), 100, 900) * (n / 1.4) ** 2 + 0.3 * np.sin(2 * np.pi * 60 * n) * (n / 1.4) ** 2


def lamp():
    x = np.zeros(int(0.7 * SR))
    add(x, click(), 0, 1.0)
    add(x, ring(100, 0.6, 7) + 0.4 * ring(200, 0.6, 9), 0.01, 0.7)
    return x


# ---- memory ----------------------------------------------------------------
def room(x, wet=0.35, tail=0.9):
    ir = noise(tail) * np.exp(-t(tail) * 6)
    y = np.convolve(x, band(ir, 200, 4000))[:len(x) + int(tail * SR)]
    y = y / (np.max(np.abs(y)) + 1e-9)
    z = np.zeros(len(y))
    z[:len(x)] = x / (np.max(np.abs(x)) + 1e-9)
    return z * (1 - wet) + y * wet


def recording(name, start, end, pitch=1.0):
    """Part of a real recording. pitch above 1 is a smaller, younger voice."""
    with wave.open(str(RECORDINGS / f"{name}.wav")) as w:
        assert w.getframerate() == SR and w.getnchannels() == 1
        x = np.frombuffer(w.readframes(-1), "<i2") / 32768
    x = x[int(start * SR):int(end * SR)]
    x = np.interp(np.arange(0, len(x) - 1, pitch), np.arange(len(x)), x)
    e = int(0.03 * SR)
    x[:e] *= np.linspace(0, 1, e)
    x[-e:] *= np.linspace(1, 0, e)
    return x


def remembered(x):
    """Heard from the next room, a long time ago: no edge on it, and a tail."""
    return room(band(x, 260, 3400), 0.45, 1.1)


def laugh():
    return remembered(recording("laugh_children", 0.62, 2.62))


def cough():
    return remembered(recording("cough", 0.05, 1.0, 1.26))


def laugh_again():
    return remembered(recording("laugh_children", 2.65, 3.75))


def scream():
    """Through two doors. Cut short, because in the kitchen a door shuts on it."""
    x = recording("scream", 5.18, 5.95)
    return room(band(x, 280, 2300), 0.55, 1.2)


# ---- loops -----------------------------------------------------------------
def wind():
    s = 11
    x = band(noise(s), 120, 520) * (0.35 + 0.65 * slow(s, 1.3))
    x += band(noise(s), 500, 1100) * slow(s, 0.9) ** 2 * 0.45
    return loop(x)


def hum():
    n = t(6)
    x = sum(g * np.sin(2 * np.pi * f * n + p) for f, g, p in [(50, 1, 0), (100, 0.7, 1), (150, 0.22, 2), (200, 0.2, 0.3), (400, 0.05, 1.1)])
    return loop(x * (0.9 + 0.1 * np.sin(2 * np.pi * 0.5 * n)) + band(noise(6), 80, 700) * 0.25, 1.0)


def crowd():
    """Many people breathing together: one breath every 6.98 s (0.9 rad/s, as drawn)."""
    period = 2 * np.pi / 0.9
    n = t(period)
    env_in = np.clip(np.sin(2 * np.pi * n / period), 0, 1) ** 1.3
    env_out = np.clip(-np.sin(2 * np.pi * n / period), 0, 1) ** 1.1
    x = np.zeros(len(n))
    for _ in range(9):
        sh = int(rng.normal(0, 0.09) * SR)
        lo = rng.uniform(260, 420)
        x += np.roll(env_in, sh) * band(noise(period), lo * 1.7, lo * 5)[:len(n)] * 0.7
        x += np.roll(env_out, sh) * band(noise(period), lo, lo * 3.4)[:len(n)]
    return x


def rumble():
    s = 9
    x = band(noise(s), 25, 110) * (0.6 + 0.4 * slow(s, 0.8)) + band(noise(s), 100, 260) * 0.12
    return loop(x, 1.2)


def room_tone():
    return loop(band(noise(6), 60, 380) * (0.8 + 0.2 * slow(6, 0.7)), 0.8)


def rain():
    s = 9
    x = band(noise(s), 900, 5200) * (0.8 + 0.2 * slow(s, 1.1)) + band(noise(s), 120, 700) * 0.5
    for _ in range(420):                       # the nearer drops
        add(x, ring(rng.uniform(900, 2600), 0.03, 160) * rng.uniform(0.05, 0.5), rng.uniform(0, s - 0.1))
    return loop(x, 1.0)


def _wail():
    """A horn that rises and falls once in 8 s. Low on purpose: heard for minutes."""
    n = t(8)
    phase = 2 * np.pi * (250 * n + 55 * 8 / (2 * np.pi) * (1 - np.cos(2 * np.pi * n / 8)))
    return sum(g * np.sin(k * phase) for k, g in [(1, 1.0), (2, 0.42), (3, 0.3), (4, 0.1), (5, 0.07)])


def siren():
    x = np.tile(_wail(), 3)
    y = room(np.tanh(1.5 * x), 0.3, 0.8)
    return y[8 * SR:16 * SR]                   # the middle one, so that the end meets the start


def siren_far():
    x = np.tile(_wail(), 3)
    y = room(band(x, 150, 520), 0.75, 2.4)
    return y[8 * SR:16 * SR]


OUT = sys.argv[1] if len(sys.argv) > 1 else "audio"
ONLY = sys.argv[2:]
SOUNDS = [
    ("tap_pencil", pencil_tap, 0.55), ("tap_stamp", stamp, 0.6), ("stamp_big", stamp_big, 0.98),
    ("tap_finger", finger, 0.7), ("tap_here", here, 0.9), ("drip", drip, 0.5), ("water", water, 0.5),
    ("step", step, 0.5), ("door_shut", door_shut, 0.95), ("door_open", door_open, 0.6),
    ("pencil_crack", crack, 0.95), ("crackle", crackle, 0.5), ("fork", fork, 0.4),
    ("fork_down", lambda: fork(True), 0.45), ("click", click, 0.4), ("lever", lever, 0.6),
    ("paper", paper, 0.35), ("scribble", scribble, 0.35), ("printer", printer, 0.4), ("panel", panel, 0.6),
    ("beam", beam, 0.7), ("lamp", lamp, 0.6), ("laugh", laugh, 0.6), ("cough", cough, 0.55),
    ("loop_wind", wind, 0.5), ("loop_hum", hum, 0.5),
    ("loop_crowd", crowd, 0.5), ("loop_rumble", rumble, 0.8), ("loop_room", room_tone, 0.35),
    ("key_space", key_space, 0.4),
]
SOUNDS += [("key_%d" % n, lambda n=n: key(n), 0.62) for n in range(1, 6)]
SOUNDS += [("key_heavy_%d" % n, lambda n=n: key_heavy(n), 0.7) for n in range(1, 4)]
SOUNDS += [("laugh_again", laugh_again, 0.6), ("scream", scream, 0.6), ("loop_rain", rain, 0.45),
    ("loop_siren", siren, 0.6), ("loop_siren_far", siren_far, 0.5)]
for name, fn, peak in SOUNDS:
    x = fn()          # made even when it is not written, so the others stay the same
    if not ONLY or name in ONLY:
        save(name, x, peak)
        print(name)
