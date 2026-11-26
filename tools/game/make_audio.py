"""Writes every sound in game/audio/: original 8-bit style music loops and sound effects, made from plain waves.

Nothing here is sampled or copied: each tune is written out below as notes, and the effects are shaped noise and
tones. Run it again after changing a tune:

    python3 tools/game/make_audio.py            # needs numpy and ffmpeg (for .ogg)

Why: the 2014 game played two licensed songs whose license does not allow sharing the files themselves, so a public
repository can't hold them. These loops take their place (see game/audio/README.md).
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
import wave

import numpy as np

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'game', 'audio')
NOTE_INDEX = {'C': 0, 'C#': 1, 'Db': 1, 'D': 2, 'D#': 3, 'Eb': 3, 'E': 4, 'F': 5, 'F#': 6, 'Gb': 6, 'G': 7,
              'G#': 8, 'Ab': 8, 'A': 9, 'A#': 10, 'Bb': 10, 'B': 11}


def freq(name: str) -> float:
    """'A4' -> 440.0. '-' is a rest (0)."""
    if name in ('-', '.'):
        return 0.0
    pitch, octave = name[:-1], int(name[-1])
    n = NOTE_INDEX[pitch] + 12 * (octave + 1)
    return 440.0 * 2 ** ((n - 69) / 12)


# ---------------------------------------------------------------- instruments

def env(n: int, a=0.005, d=0.08, s=0.6, r=0.05) -> np.ndarray:
    t = np.arange(n) / RATE
    dur = n / RATE
    e = np.ones(n) * s
    ai = t < a
    e[ai] = t[ai] / a
    di = (t >= a) & (t < a + d)
    e[di] = 1 - (1 - s) * (t[di] - a) / d
    ri = t > dur - r
    e[ri] *= np.clip((dur - t[ri]) / r, 0, 1)
    return e


def square(f: float, n: int, duty=0.25) -> np.ndarray:
    if f <= 0:
        return np.zeros(n)
    ph = (np.arange(n) * f / RATE) % 1.0
    return np.where(ph < duty, 1.0, -1.0)


def triangle(f: float, n: int) -> np.ndarray:
    if f <= 0:
        return np.zeros(n)
    ph = (np.arange(n) * f / RATE) % 1.0
    return 4 * np.abs(ph - 0.5) - 1


def sine(f: float, n: int) -> np.ndarray:
    return np.sin(2 * np.pi * f * np.arange(n) / RATE) if f > 0 else np.zeros(n)


def noise(n: int, seed=0) -> np.ndarray:
    return np.random.default_rng(seed).uniform(-1, 1, n)


def lowpass(x: np.ndarray, k: float) -> np.ndarray:
    """One-pole low-pass, k in (0, 1]: smaller is darker."""
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += k * (v - acc)
        y[i] = acc
    return y


def drum(kind: str, n: int) -> np.ndarray:
    t = np.arange(n) / RATE
    if kind == 'k':  # kick: falling sine
        f = 120 * np.exp(-t * 18) + 40
        return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t * 14)
    if kind == 's':  # snare: noise burst
        return noise(n, 3) * np.exp(-t * 22) * 0.7 + sine(190, n) * np.exp(-t * 30) * 0.3
    if kind == 'h':  # hat
        return np.diff(noise(n + 1, 5)) * np.exp(-t * 60) * 0.35
    return np.zeros(n)


# ---------------------------------------------------------------- tracker

def voice(pattern: str, bpm: float, inst, step=0.25, gain=1.0, **kw) -> np.ndarray:
    """pattern: space-separated notes, one per step (step in beats). 'x~' holds the previous note one more step."""
    tokens = pattern.split()
    step_n = int(RATE * 60 / bpm * step)
    out = np.zeros(step_n * len(tokens))
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        length = 1
        while i + length < len(tokens) and tokens[i + length] == '~':
            length += 1
        n = step_n * length
        if tok not in ('-', '~'):
            out[i * step_n:i * step_n + n] += inst(tok, n, **kw) * gain
        i += length
    return out


def lead(tok: str, n: int, duty=0.25, decay=0.6) -> np.ndarray:
    return square(freq(tok), n, duty) * env(n, s=decay, r=0.03) * 0.5


def soft(tok: str, n: int) -> np.ndarray:
    f = freq(tok)
    return (triangle(f, n) * 0.7 + sine(f * 2, n) * 0.15) * env(n, a=0.02, d=0.2, s=0.5, r=0.08)


def bass(tok: str, n: int) -> np.ndarray:
    return triangle(freq(tok), n) * env(n, a=0.003, d=0.1, s=0.8, r=0.02) * 0.9


def drums(tok: str, n: int) -> np.ndarray:
    return sum(drum(c, n) for c in tok)


def mix(*tracks: np.ndarray, reverb=0.0, bpm=120.0) -> np.ndarray:
    n = max(len(t) for t in tracks)
    out = np.zeros(n)
    for t in tracks:
        out[:len(t)] += t
    if reverb:
        d = int(RATE * 60 / bpm * 0.75)
        wet = np.zeros(n)
        wet[d:] = out[:-d] * reverb
        wet[2 * d:] += out[:-2 * d] * reverb * 0.5
        out = out + np.roll(wet, 0)
    peak = np.max(np.abs(out)) or 1.0
    return out / peak * 0.85


def rep(s: str, k: int) -> str:
    return ' '.join([s] * k)


# ---------------------------------------------------------------- tunes (all original)

def tune_v1_menu() -> np.ndarray:
    """Calm, slow and a little wistful, for the main menu (stands in for the 2014 menu song)."""
    bpm = 84
    mel = ('E5 ~ ~ D5 C5 ~ G4 ~ A4 ~ ~ ~ - - C5 D5 '
           'E5 ~ G5 ~ E5 D5 C5 ~ D5 ~ ~ ~ - - - - '
           'A4 ~ C5 ~ D5 ~ E5 D5 C5 ~ A4 ~ G4 ~ ~ ~ '
           'A4 ~ ~ C5 D5 ~ C5 A4 C5 ~ ~ ~ - - - - ')
    bas = rep('A2 ~ ~ ~ E3 ~ ~ ~ F2 ~ ~ ~ C3 ~ ~ ~', 2) + ' ' + rep('D3 ~ ~ ~ A2 ~ ~ ~ F2 ~ ~ ~ E2 ~ ~ ~', 2)
    arp = rep('A3 C4 E4 C4', 4) + ' ' + rep('F3 A3 C4 A3', 4) + ' ' + rep('D3 F3 A3 F3', 4) + ' ' + rep('E3 G#3 B3 G#3', 4)
    return mix(voice(mel, bpm, soft, step=0.5, gain=0.9), voice(bas, bpm, bass, step=0.5, gain=0.6),
               voice(arp, bpm, lead, step=0.5, gain=0.12, duty=0.5, decay=0.3), reverb=0.3, bpm=bpm)


def tune_v1_game() -> np.ndarray:
    """Upbeat and bouncy, for flying (stands in for the 2014 in-game song)."""
    bpm = 138
    mel = ('C5 - E5 G5 - E5 C5 - D5 - F5 A5 - F5 D5 - '
           'E5 - G5 C6 - G5 E5 - D5 E5 F5 E5 D5 - C5 - '
           'A4 - C5 E5 - C5 A4 - B4 - D5 G5 - D5 B4 - '
           'C5 E5 G5 E5 C5 E5 G5 C6 B5 - G5 - C5 - - - ')
    bas = ('C3 - C3 G2 C3 - C3 G2 D3 - D3 A2 D3 - D3 A2 '
           'E3 - E3 B2 E3 - E3 B2 F3 - F3 C3 G3 - G2 - '
           'A2 - A2 E3 A2 - A2 E3 G2 - G2 D3 G2 - G2 D3 '
           'C3 - C3 G2 C3 - E3 - G3 - G2 - C3 - - - ')
    dr = rep('k h s h k k s h', 8)
    return mix(voice(mel, bpm, lead, step=0.5, gain=0.8), voice(bas, bpm, bass, step=0.5, gain=0.7),
               voice(dr, bpm, drums, step=0.5, gain=0.5), reverb=0.12, bpm=bpm)


def tune_v2_menu() -> np.ndarray:
    """Hopeful title theme for v2: the young hawk leaving the nest."""
    bpm = 96
    mel = ('G4 ~ C5 ~ D5 ~ E5 ~ G5 ~ ~ E5 D5 ~ C5 ~ '
           'A4 ~ C5 ~ D5 ~ C5 A4 G4 ~ ~ ~ ~ ~ - - '
           'G4 ~ C5 ~ D5 ~ E5 ~ G5 ~ A5 G5 E5 ~ D5 ~ '
           'E5 ~ D5 C5 A4 ~ D5 ~ C5 ~ ~ ~ ~ ~ - - ')
    bas = rep('C3 ~ ~ ~ G2 ~ ~ ~ A2 ~ ~ ~ F2 ~ ~ ~', 2) + ' ' + rep('C3 ~ ~ ~ E3 ~ ~ ~ F2 ~ G2 ~ C3 ~ ~ ~', 2)
    arp = rep('C4 E4 G4 E4', 4) + ' ' + rep('A3 C4 F4 C4', 4) + ' ' + rep('C4 E4 G4 E4', 4) + ' ' + rep('F3 A3 C4 G3', 4)
    dr = rep('k - h - s - h - k - h k s - h -', 8)
    return mix(voice(mel, bpm, lead, step=0.5, gain=0.7, duty=0.5, decay=0.5), voice(bas, bpm, bass, step=0.5, gain=0.6),
               voice(arp, bpm, soft, step=0.5, gain=0.25), voice(dr, bpm, drums, step=0.25, gain=0.35), reverb=0.25, bpm=bpm)


def tune_v2_forest() -> np.ndarray:
    """Relaxing music for the forest (the 2014 design asked for relaxing music here)."""
    bpm = 90
    mel = ('E5 ~ D5 ~ B4 ~ D5 ~ E5 ~ ~ ~ G5 ~ E5 ~ D5 ~ B4 ~ A4 ~ ~ ~ - - - - - - - - '
           'B4 ~ D5 ~ E5 ~ G5 ~ A5 ~ G5 ~ E5 ~ D5 ~ E5 ~ ~ ~ ~ ~ ~ ~ - - - - - - - - ')
    bas = rep('E3 ~ ~ ~ B2 ~ ~ ~ C3 ~ ~ ~ D3 ~ ~ ~', 2)
    arp = rep('E4 G4 B4 G4', 4) + ' ' + rep('C4 E4 G4 E4', 2) + ' ' + rep('D4 F#4 A4 F#4', 2)
    arp = arp + ' ' + arp
    return mix(voice(mel, bpm, soft, step=0.5, gain=0.9), voice(bas, bpm, bass, step=1.0, gain=0.55),
               voice(arp, bpm, soft, step=0.5, gain=0.3), reverb=0.35, bpm=bpm)


def tune_v2_desert() -> np.ndarray:
    """Upbeat, country-style music for the desert ("country scenario" in the 2014 design)."""
    bpm = 150
    mel = ('G4 - B4 D5 - B4 G4 - A4 - C5 E5 - C5 A4 - '
           'B4 D5 G5 - F#5 E5 D5 - E5 D5 B4 - A4 - G4 - '
           'G4 - B4 D5 - B4 G4 - C5 - E5 G5 - E5 C5 - '
           'D5 - F#5 A5 - F#5 D5 - G5 F#5 E5 D5 G4 - - - ')
    bas = rep('G2 - D3 - G2 - D3 -', 1) + ' ' + rep('A2 - E3 - A2 - E3 -', 1) + ' ' + rep('G2 - D3 - G2 - D3 -', 1) + ' ' + \
        rep('D3 - A2 - D3 - G2 -', 1)
    bas = rep(bas, 2)
    dr = rep('k h s h k h s s', 8)
    return mix(voice(mel, bpm, lead, step=0.5, gain=0.75, duty=0.125, decay=0.4), voice(bas, bpm, bass, step=0.5, gain=0.7),
               voice(dr, bpm, drums, step=0.5, gain=0.45), reverb=0.1, bpm=bpm)


def tune_v2_city() -> np.ndarray:
    """Busy, upbeat music for the city ("upbeat music, city scenario" in the 2014 design)."""
    bpm = 144
    mel = ('A4 - A4 C5 - A4 E5 - D5 - C5 - A4 - G4 - '
           'A4 - A4 C5 - A4 E5 - G5 - E5 - D5 C5 D5 - '
           'F5 - F5 E5 - D5 C5 - E5 - E5 D5 - C5 B4 - '
           'A4 C5 E5 A5 G5 E5 C5 E5 D5 - B4 - A4 - - - ')
    bas = rep('A2 A2 A3 A2 A2 A2 A3 A2', 2) + ' ' + rep('F2 F2 F3 F2 F2 F2 F3 F2', 1) + ' ' + rep('E2 E2 E3 E2 E2 E2 E3 E2', 1)
    bas = rep(bas, 2)
    dr = rep('k h s h k k s h', 8)
    return mix(voice(mel, bpm, lead, step=0.5, gain=0.7), voice(bas, bpm, bass, step=0.5, gain=0.6),
               voice(dr, bpm, drums, step=0.5, gain=0.5), reverb=0.15, bpm=bpm)


def tune_v2_boss() -> np.ndarray:
    """Tense loop while the RC helicopter boss is on screen."""
    bpm = 160
    mel = rep('E5 - E5 F5 E5 - D#5 - E5 - G5 - F5 E5 D5 -', 2) + ' ' + rep('C5 - C5 D5 C5 - B4 - C5 - E5 - D5 C5 B4 -', 2)
    bas = rep('E2 E3 E2 E3 E2 E3 E2 E3', 4) + ' ' + rep('C2 C3 C2 C3 C2 C3 B1 B2', 4)
    dr = rep('k h k h s h k h', 8)
    return mix(voice(mel, bpm, lead, step=0.5, gain=0.65, duty=0.5), voice(bas, bpm, bass, step=0.5, gain=0.7),
               voice(dr, bpm, drums, step=0.5, gain=0.5), reverb=0.1, bpm=bpm)


# ---------------------------------------------------------------- effects

def fx_munch() -> np.ndarray:
    n = int(RATE * 0.22)
    t = np.arange(n) / RATE
    chomp = np.zeros(n)
    for start in (0.0, 0.1):
        s = int(start * RATE)
        m = int(0.08 * RATE)
        tt = np.arange(m) / RATE
        chomp[s:s + m] += lowpass(noise(m, int(start * 99)), 0.25) * np.exp(-tt * 40) * 1.4 + sine(260, m) * np.exp(-tt * 50) * 0.4
    return chomp + 0 * t


def fx_thud() -> np.ndarray:
    n = int(RATE * 0.3)
    t = np.arange(n) / RATE
    f = 90 * np.exp(-t * 10) + 45
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t * 12) + lowpass(noise(n, 7), 0.1) * np.exp(-t * 25) * 1.5


def fx_screech() -> np.ndarray:
    n = int(RATE * 0.55)
    t = np.arange(n) / RATE
    f = 2200 - 900 * t / t[-1] + 120 * np.sin(2 * np.pi * 28 * t)
    tone = np.sin(2 * np.pi * np.cumsum(f) / RATE)
    return tone * env(n, a=0.02, d=0.1, s=0.7, r=0.2) * 0.6 + noise(n, 11) * 0.08 * np.exp(-t * 4)


def fx_zap() -> np.ndarray:
    n = int(RATE * 0.5)
    t = np.arange(n) / RATE
    buzz = square(110, n, 0.5) * 0.5 + noise(n, 13) * (np.sin(2 * np.pi * 60 * t) > 0.6) * 0.8
    return buzz * np.exp(-t * 5)


def fx_startup() -> np.ndarray:
    notes = ['C5', 'E5', 'G5', 'C6']
    parts = [lead(nn, int(RATE * 0.09), duty=0.5) for nn in notes[:-1]] + [lead('C6', int(RATE * 0.3), duty=0.5)]
    return np.concatenate(parts)


def fx_pickup() -> np.ndarray:
    parts = [lead(nn, int(RATE * 0.06), duty=0.25) for nn in ['E5', 'G5', 'B5', 'E6']]
    return np.concatenate(parts)


def fx_powerdown() -> np.ndarray:
    parts = [lead(nn, int(RATE * 0.07), duty=0.25) for nn in ['E5', 'C5', 'A4', 'E4']]
    return np.concatenate(parts)


def fx_click() -> np.ndarray:
    n = int(RATE * 0.05)
    return square(880, n, 0.5) * np.exp(-np.arange(n) / RATE * 80) * 0.6


def fx_engine() -> np.ndarray:
    """A small motor, made to loop: the length is a whole number of its cycles."""
    n = int(RATE * 1.0)
    t = np.arange(n) / RATE
    return (square(70, n, 0.3) * 0.4 + square(140, n, 0.5) * 0.15) * (0.75 + 0.25 * np.sin(2 * np.pi * 12 * t))


def fx_electric() -> np.ndarray:
    n = int(RATE * 1.0)
    t = np.arange(n) / RATE
    return (sine(60, n) * 0.4 + sine(120, n) * 0.3 + noise(n, 17) * 0.05) * (0.8 + 0.2 * np.sin(2 * np.pi * 3 * t))


def fx_wind() -> np.ndarray:
    n = int(RATE * 1.4)
    t = np.arange(n) / RATE
    w = lowpass(noise(n, 19), 0.04) * 6
    return w * np.sin(np.pi * t / t[-1])


def fx_rocket() -> np.ndarray:
    n = int(RATE * 1.0)
    return lowpass(noise(n, 23), 0.3) * 0.9 + square(55, n, 0.5) * 0.15


def fx_chirp() -> np.ndarray:
    out = []
    for k in range(3):
        m = int(RATE * 0.07)
        tt = np.arange(m) / RATE
        f = 3200 + 1400 * tt / tt[-1]
        out.append(np.sin(2 * np.pi * np.cumsum(f) / RATE) * env(m, a=0.005, d=0.02, s=0.6, r=0.02) * 0.5)
        out.append(np.zeros(int(RATE * 0.04)))
    return np.concatenate(out)


def fx_sling() -> np.ndarray:
    n = int(RATE * 0.25)
    t = np.arange(n) / RATE
    f = 300 + 500 * t / t[-1]
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t * 12) * 0.7 + noise(n, 29) * np.exp(-t * 40) * 0.3


def fx_shot() -> np.ndarray:
    n = int(RATE * 0.35)
    t = np.arange(n) / RATE
    return lowpass(noise(n, 31), 0.5) * np.exp(-t * 18) * 1.5 + sine(80, n) * np.exp(-t * 20)


def fx_flap() -> np.ndarray:
    n = int(RATE * 0.12)
    t = np.arange(n) / RATE
    return lowpass(noise(n, 37), 0.12) * np.sin(np.pi * t / t[-1]) * 3


def fx_gameover() -> np.ndarray:
    parts = [soft(nn, int(RATE * 0.22)) for nn in ['G4', 'E4', 'C4']] + [soft('C3', int(RATE * 0.6))]
    return np.concatenate(parts)


def fx_challenge() -> np.ndarray:
    parts = [lead(nn, int(RATE * 0.08), duty=0.5) for nn in ['C5', 'E5', 'G5', 'E5', 'G5']] + [lead('C6', int(RATE * 0.35), duty=0.5)]
    return np.concatenate(parts)


# ---------------------------------------------------------------- output

def write(name: str, data: np.ndarray, quality=3) -> None:
    peak = np.max(np.abs(data)) or 1.0
    pcm = (data / peak * 0.9 * 32767).astype(np.int16)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, 'a.wav')
        with wave.open(wav, 'wb') as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes(pcm.tobytes())
        out = os.path.join(OUT, name + '.ogg')
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', str(quality), out], check=True)
    print(f'{name}.ogg  {len(data) / RATE:5.1f}s  {os.path.getsize(out) // 1024} KB')


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
    jobs = {
        'v1_menu': tune_v1_menu, 'v1_game': tune_v1_game,
        'v2_menu': tune_v2_menu, 'v2_forest': tune_v2_forest, 'v2_desert': tune_v2_desert, 'v2_city': tune_v2_city,
        'v2_boss': tune_v2_boss,
        'sfx_munch': fx_munch, 'sfx_thud': fx_thud, 'sfx_screech': fx_screech, 'sfx_zap': fx_zap,
        'sfx_startup': fx_startup, 'sfx_pickup': fx_pickup, 'sfx_powerdown': fx_powerdown, 'sfx_click': fx_click,
        'sfx_engine': fx_engine, 'sfx_electric': fx_electric, 'sfx_wind': fx_wind, 'sfx_rocket': fx_rocket,
        'sfx_chirp': fx_chirp, 'sfx_sling': fx_sling, 'sfx_shot': fx_shot, 'sfx_flap': fx_flap,
        'sfx_gameover': fx_gameover, 'sfx_challenge': fx_challenge,
    }
    for name, fn in jobs.items():
        if not only or name in only:
            write(name, fn())


if __name__ == '__main__':
    main()
