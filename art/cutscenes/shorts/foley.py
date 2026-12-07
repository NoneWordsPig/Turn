"""Mix the offline cutscenes' mono environmental soundtracks at 48 kHz."""
from pathlib import Path
from math import gcd

import numpy as np
import soundfile as sf
from scipy.signal import butter, sosfilt, resample_poly


RATE = 48000
SFX = Path(__file__).resolve().parents[3] / "code/assets/audio"
SAMPLES = {
    "door": "sfx/mechanisms/sliding_door/opening/cue.wav",
    "clunk": "sfx/mechanisms/crate/slide_stop/cue.wav",
    "step": "sfx/character/running/footstep.wav",
    "paper": "sfx/mechanisms/record/open/cue.wav",
    "button": "sfx/mechanisms/button/press/cue.wav",
    "click": "sfx/mechanisms/button/release/cue.wav",
    "key": "sfx/mechanisms/button/press/cue.wav",
    "confirm": "menu/confirm.wav",
    "latch": "sfx/mechanisms/lever/switch_off/cue.wav",
    "return": "sfx/character/control_handoff/to_outer.wav",
}
# Duration, low tone in Hz, cutoff for air/friction noise, noise mix.
SYNTH = {
    "drain": (2.0, 90, 1650, .85), "lift": (3.8, 54, 680, .22),
    "breath": (1.25, 0, 930, 1), "cloth": (.45, 0, 1700, 1),
    "wheel": (1.5, 124, 1400, .65), "tap": (.12, 120, 780, .5),
    "tick": (.05, 980, 2900, .45), "beat": (1.8, 76, 370, .14),
    "alarm": (.52, 445, 1200, .07), "ping": (.34, 580, 1600, .04),
    "jet": (.85, 0, 2200, 1),
}
LEVEL = {"step": .14, "tap": .10, "tick": .05, "key": .09, "breath": .12,
         "drain": .17, "alarm": .18, "ping": .13, "return": .15, "lift": .13}


def noise(rng, n, cutoff):
    return sosfilt(butter(2, cutoff, fs=RATE, output="sos"), rng.normal(size=n))


def cue(name, rng):
    if name in SAMPLES:
        wave, rate = sf.read(SFX / SAMPLES[name], always_2d=True)
        scale = gcd(rate, RATE)
        wave = resample_poly(wave.mean(axis=1), RATE // scale, rate // scale)
    else:
        seconds, hz, cutoff, amount = SYNTH[name]
        t = np.arange(round(RATE * seconds)) / RATE
        hiss = noise(rng, len(t), cutoff)
        hiss /= max(np.max(np.abs(hiss)), .01)
        tone = np.sin(2 * np.pi * hz * t)
        wave = (1 - amount) * tone + amount * hiss
        if name in ("beat", "wheel", "drain"):
            wave *= .7 + .3 * np.cos(2 * np.pi * (3 if name == "beat" else 8) * t)
        attack = min(.2, seconds * .07)
        wave *= np.minimum(t / attack, 1) * np.minimum((seconds - t) / (seconds * .25), 1)
        if name in ("ping", "tap", "tick"):
            wave *= np.exp(-t * 4 / seconds)
    wave = wave / max(np.max(np.abs(wave)), .001) * LEVEL.get(name, .20)
    return wave


def mix(reel, dest):
    rng = np.random.default_rng(sum(map(ord, reel["id"])))
    t = np.arange(round(reel["duration_ms"] * RATE / 1000)) / RATE
    mixdown = (.013 * np.sin(2 * np.pi * 52 * t) + noise(rng, len(t), 320) * .035)
    for shot in reel["shots"]:
        start = round(shot["start_ms"] * RATE / 1000)
        if shot["motion"] == "title":
            mixdown[start:] = 0
        for at, name in shot["cues"]:
            wave = cue(name, rng)
            begin = start + round(at * RATE / 1000)
            n = min(len(wave), len(t) - begin)
            mixdown[begin:begin+n] += wave[:n]
    mixdown *= np.minimum(t / .22, 1) * np.minimum((len(t) / RATE - t) / .4, 1)
    sf.write(dest, mixdown, RATE, subtype="PCM_16")
