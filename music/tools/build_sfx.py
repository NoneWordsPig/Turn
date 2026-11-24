"""Render the original TURN sound effects and sync the Godot audition copies."""

import argparse
from dataclasses import dataclass
from hashlib import sha256
from pathlib import Path
import wave

import numpy as np


ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "music/sfx"
RUNTIME = ROOT / "code/tests/audio-binging/audio"
RATE = 44_100
LIMIT_MS = 400
SILENT = ("character/running/stop", "character/turning/pivot")
LOOPS = {"hum", "roll", "steam", "tremolo"}


@dataclass(frozen=True)
class Sound:
    family: str
    ms: int
    low: float
    high: float
    variants: int = 1


# For animated events the duration is rounded from the authored frame count / FPS.
# Frequencies are in Hz. A rising or falling pair also sets the direction of the cue.
SOUNDS = {
    "character/climbing/ladder_step": Sound("contact", 86, 156, 1150, 2),
    "character/climbing/rope_grip": Sound("brush", 104, 132, 875),
    "character/control_handoff/to_inner": Sound("notes", 184, 392, 262, 2),
    "character/control_handoff/to_outer": Sound("notes", 184, 262, 440, 2),
    "character/dashing/recover": Sound("brush", 67, 230, 940),
    "character/dashing/start": Sound("wind", 150, 198, 495),
    "character/dashing/wall_hit": Sound("impact", 96, 112, 970, 3),
    "character/jumping/land": Sound("jump_land", 100, 365, 1520, 3),
    "character/jumping/takeoff": Sound("jump_lift", 100, 840, 2240),
    "character/pull_push/effort": Sound("breath", 134, 182, 144),
    "character/pull_push/grip": Sound("brush", 80, 151, 1260),
    "character/pull_push/release": Sound("brush", 72, 205, 1850),
    "character/respawn/return": Sound("notes", 225, 330, 523, 2),
    "character/running/footstep": Sound("footstep", 112, 565, 1680, 4),
    "mechanisms/breakable_wall/break": Sound("debris", 278, 98, 2900, 3),
    "mechanisms/breakable_wall/crack": Sound("impact", 89, 149, 2850, 2),
    "mechanisms/bridge/deploy": Sound("servo", 278, 122, 256, 2),
    "mechanisms/bridge/retract": Sound("servo", 278, 216, 101),
    "mechanisms/button/press": Sound("switch", 125, 243, 1050, 2),
    "mechanisms/button/release": Sound("switch", 125, 351, 1340, 2),
    "mechanisms/collector/complete": Sound("notes", 256, 440, 698, 2),
    "mechanisms/collector/wrong_order": Sound("notes", 168, 313, 196, 2),
    "mechanisms/coupled_anchor/engage": Sound("servo", 200, 146, 283, 2),
    "mechanisms/coupled_anchor/settle": Sound("servo", 200, 202, 106),
    "mechanisms/coupled_anchor/strained_loop": Sound("tremolo", 333, 66, 610),
    "mechanisms/crate/slide_loop": Sound("roll", 320, 64, 1350),
    "mechanisms/crate/slide_start": Sound("impact", 131, 104, 975),
    "mechanisms/crate/slide_stop": Sound("impact", 135, 85, 630, 2),
    "mechanisms/door_lock/relock": Sound("switch", 200, 180, 790, 2),
    "mechanisms/door_lock/unlock": Sound("switch", 200, 264, 1400, 2),
    "mechanisms/electrified_rail/active_loop": Sound("hum", 250, 93, 1620),
    "mechanisms/electrified_rail/power_off": Sound("wind", 109, 448, 182),
    "mechanisms/electrified_rail/power_on": Sound("wind", 126, 277, 650, 2),
    "mechanisms/fragile_floor/collapse": Sound("debris", 278, 87, 1600, 2),
    "mechanisms/fragile_floor/warning": Sound("tremolo", 333, 111, 1930),
    "mechanisms/goal/complete": Sound("notes", 310, 392, 784, 2),
    "mechanisms/key/collect": Sound("notes", 250, 494, 740, 3),
    "mechanisms/laser_hazard/activate": Sound("wind", 115, 262, 700, 2),
    "mechanisms/laser_hazard/active_loop": Sound("hum", 240, 201, 985),
    "mechanisms/laser_hazard/deactivate": Sound("wind", 105, 622, 260),
    "mechanisms/lever/switch_off": Sound("switch", 200, 167, 860, 2),
    "mechanisms/lever/switch_on": Sound("switch", 200, 211, 1020, 2),
    "mechanisms/moving_wall/move_loop": Sound("roll", 333, 83, 940),
    "mechanisms/moving_wall/move_start": Sound("servo", 130, 94, 219),
    "mechanisms/moving_wall/move_stop": Sound("impact", 128, 94, 750),
    "mechanisms/optic_emitter/active_loop": Sound("hum", 300, 138, 765),
    "mechanisms/optic_mirror/rotate": Sound("switch", 208, 301, 1620, 2),
    "mechanisms/optic_prism/rotate": Sound("switch", 208, 392, 2190, 2),
    "mechanisms/optic_receiver/dim": Sound("notes", 167, 415, 277, 2),
    "mechanisms/optic_receiver/light_up": Sound("notes", 167, 392, 587, 3),
    "mechanisms/portal/blocked": Sound("notes", 117, 220, 174, 2),
    "mechanisms/portal/enter": Sound("notes", 320, 294, 523, 3),
    "mechanisms/pressure_plate/press": Sound("switch", 167, 140, 687, 2),
    "mechanisms/pressure_plate/release": Sound("switch", 167, 222, 970, 2),
    "mechanisms/record/close": Sound("brush", 250, 150, 1160, 2),
    "mechanisms/record/open": Sound("brush", 250, 202, 1720, 2),
    "mechanisms/sliding_door/closing": Sound("door", 300, 246, 91, 2),
    "mechanisms/sliding_door/opening": Sound("door", 300, 112, 225, 2),
    "mechanisms/spikes/arm": Sound("servo", 200, 168, 362, 2),
    "mechanisms/spikes/disarm": Sound("servo", 200, 284, 151, 2),
    "mechanisms/spikes/hit": Sound("impact", 123, 110, 1860, 2),
    "mechanisms/spikes/movement_loop": Sound("roll", 320, 95, 2100),
    "mechanisms/spring/launch": Sound("spring", 167, 175, 570, 2),
    "mechanisms/steam_vent/active_loop": Sound("steam", 320, 113, 3300),
    "mechanisms/steam_vent/start": Sound("wind", 147, 87, 291),
    "mechanisms/steam_vent/stop": Sound("wind", 161, 242, 73),
    "mechanisms/timed_switch/countdown_tick": Sound("switch", 37, 418, 2230, 2),
    "mechanisms/timed_switch/expired": Sound("notes", 133, 329, 207, 2),
    "mechanisms/timed_switch/trigger": Sound("switch", 125, 346, 1450, 2),
    "mechanisms/tuning_dial/matched": Sound("notes", 200, 466, 698, 2),
    "mechanisms/tuning_dial/step": Sound("switch", 200, 285, 1630, 3),
}

PEAK = {
    "breath": .14, "contact": .26, "brush": .22, "wind": .29, "impact": .34,
    "debris": .41, "switch": .30, "servo": .32, "door": .36, "notes": .31,
    "spring": .35, "hum": .20, "roll": .20, "steam": .22, "tremolo": .23,
    "footstep": .13, "jump_lift": .14, "jump_land": .18,
}


def noise(rng, size, bands):
    """Shape white noise with a periodic FFT filter, including for loop cells."""
    frequency = np.fft.rfftfreq(size, 1 / RATE)
    curve = sum(weight * np.exp(-0.5 * ((frequency - center) / spread) ** 2)
                for center, spread, weight in bands)
    filtered = np.fft.irfft(np.fft.rfft(rng.standard_normal(size)) * curve, n=size)
    return filtered / max(float(filtered.std() * 3), 1e-9)


def envelope(t, start, end, attack, decay=2):
    width = end - start
    progress = np.clip((t - start) / width, 0, 1)
    rise = np.clip((t - start) / attack, 0, 1)
    return np.sin(rise * np.pi / 2) ** 2 * (1 - progress) ** decay


def tone(t, start, end, first, last, softness=.18, decay=2, attack=.006):
    local = np.maximum(t - start, 0)
    phase = 2 * np.pi * (first * local + (last - first) * local ** 2 / (2 * (end - start)))
    soft_pulse = np.sin(phase) + softness * np.sin(2 * phase) - softness * .28 * np.sin(3 * phase)
    return soft_pulse * envelope(t, start, end, attack, decay)


def click(t, texture, start, tail, root, strength):
    sound = .58 * texture * envelope(t, start, start + tail, .0018, 2.8)
    sound += .42 * tone(t, start, start + tail, root, root * .64, .24, 2.7, .002)
    return strength * sound


def breathing(t, duration, low, high, rng):
    throat = noise(rng, len(t), [(620, 250, .75), (1220, 310, .68), (2800, 790, .32)])
    air = throat * (.94 * envelope(t, 0, duration, .012, 2.3)
                    + .18 * envelope(t, .038, duration, .013, 2.1))
    voiced_start = .016
    local = np.maximum(t - voiced_start, 0)
    phase = 2 * np.pi * (low * local + (high - low) * local ** 2 / (2 * (duration - voiced_start)))
    pitch = (low + high) * .5
    # A weak open-vowel resonance gives the breath its brief "呵" articulation.
    voice = np.zeros(len(t))
    for harmonic in range(1, 14):
        frequency = pitch * harmonic
        formants = (.95 * np.exp(-.5 * ((frequency - 560) / 165) ** 2)
                    + .54 * np.exp(-.5 * ((frequency - 1260) / 230) ** 2)
                    + .16 * np.exp(-.5 * ((frequency - 2570) / 350) ** 2))
        voice += formants * np.sin(harmonic * phase) / harmonic
    return air + .39 * voice * envelope(t, voiced_start, duration, .012, 2.7)


def loop(t, duration, low, high, kind, rng):
    # Map each oscillator to a whole number of cycles over the WAV cell.
    phase = 2 * np.pi * t / duration
    root_bin = round(low * duration)
    carrier = sum(np.sin(phase * root_bin * harmonic + rng.uniform(-np.pi, np.pi)) / harmonic ** 1.5
                  for harmonic in range(1, 5))
    texture = noise(rng, len(t), [(high * .24, high * .16, .8), (high * .66, high * .28, .35)])
    mix, pulses, depth = {
        "hum": (.21, 3, .14), "roll": (.7, 4, .24), "steam": (.96, 2, .09),
        "tremolo": (.64, 3, .44),
    }[kind]
    sound = ((1 - mix) * carrier + mix * texture) * (1 - depth * (1 + np.sin(phase * pulses)) * .5)
    return sound - sound.mean()


def surface_foley(t, duration, low, high, kind, variant, rng):
    # The same sole brush passes over grass, gravel, stone, and planks.
    body_color, brush_color, roughness = [
        (.91, .94, .27),
        (.80, 1.18, .54),
        (1.09, 1.04, .34),
        (1.14, .66, .21),
    ][variant - 1]
    sole = noise(rng, len(t), [(low * body_color, low * .58, 1.0)])
    brush_hz = high * brush_color
    brush = noise(rng, len(t), [(brush_hz, brush_hz * .47, .82), (brush_hz * 1.72, 1150, .28)])
    grains = noise(rng, len(t), [(88, 44, 1.0)])
    brush *= 1 + roughness * np.clip(grains, -1, 1)
    brush *= envelope(t, 0, duration, .014, 2.35) + .29 * envelope(t, .028, duration, .017, 2.1)
    if kind == "jump_land":
        # Broad, damped contact and a small scuff as the sole settles.
        cushion = sole * envelope(t, 0, .084, .013, 2.2)
        return .70 * cushion + .70 * brush
    return brush + .15 * sole * envelope(t, .006, .076, .013, 2.2)


def one_shot(t, duration, low, high, kind, variant, rng):
    if kind in {"footstep", "jump_land"}:
        return surface_foley(t, duration, low, high, kind, variant, rng)
    if kind == "jump_lift":
        # A breath of air opens up as the character leaves the ground.
        air = noise(rng, len(t), [(low, low * .5, .82), (1320, 560, .30)])
        lift = noise(rng, len(t), [(high, 930, 1.0)])
        return (.76 * air * envelope(t, 0, .079, .012, 2.2)
                + .64 * lift * envelope(t, .011, duration, .015, 2.4))
    if kind == "breath":
        return breathing(t, duration, low, high, rng)
    if kind == "notes":
        middle = (low * high) ** .5 * (1.05946 if variant == 2 else 1.0)
        steps = [(0.0, low), (.24, middle), (.49, high)]
        if duration < .14:
            steps = [(0.0, low), (.40, high)]
        return sum(tone(t, start * duration, duration, hz, hz * .994, .12, 1.5)
                   * (0.83 if index == 0 else 1.0) for index, (start, hz) in enumerate(steps))
    if kind in {"door", "servo", "wind", "spring"}:
        wind = noise(rng, len(t), [(540, 390, .65), (1630 + 180 * variant, 950, .45)])
        if kind == "spring":
            pluck = tone(t, .012, duration, low, high, .36, 2.15, .004)
            sparkle = tone(t, .033, duration, low * 1.86, high * 1.58, .09, 3.4)
            return .36 * click(t, wind, 0, .038, 117, 1) + .83 * pluck + .27 * sparkle
        drive = tone(t, 0, duration, low, high, .26, .70, min(.030, duration * .23))
        if kind == "wind":
            return drive * .45 + wind * envelope(t, 0, duration, min(.024, duration * .17), 1.5)
        # The moving layer stops at the latch. The latch is the final audible frame.
        latch = duration * (.82 if kind == "door" else .76)
        motion = .62 * drive * (1.0 - np.clip((t - latch + .03) / .047, 0, 1))
        rail = wind * envelope(t, 0, latch + .012, .012, .85) * (.37 + .12 * variant)
        return (motion + rail + click(t, wind, 0, .042, low * 1.36, .29)
                + click(t, wind, latch, duration - latch, 134 if high < low else 182, .92))
    texture = noise(rng, len(t), [(high * .31, high * .28, .92), (high, high * .42, .36)])
    if kind == "switch":
        at = duration * (.66 if duration > .09 else .18)
        return (click(t, texture, 0, min(.065, duration), low, .74)
                + click(t, texture, at, duration - at, low * 1.33, .86))
    if kind == "debris":
        return sum(click(t, texture, duration * at, duration * (1 - at), low + i * 33, 1 / (i + 1))
                   for i, at in enumerate((0, .13, .28, .51, .72)))
    if kind == "brush":
        paper = texture * (envelope(t, 0, duration, .018, 1.9)
                           + .34 * envelope(t, duration * .47, duration, .011, 1.5))
        return .91 * paper + click(t, texture, duration * .67, duration * .33, low, .45)
    if kind == "contact":
        return .76 * click(t, texture, 0, duration, low, 1) + click(t, texture, .028, .038, high * .38, .24)
    return click(t, texture, 0, duration, low, 1) + .32 * tone(t, .003, duration, high * .59, high * .39, .19, 3.6)


def clips():
    for event, sound in sorted(SOUNDS.items()):
        for variant in range(1, sound.variants + 1):
            label = f"备选{variant}" if sound.variants > 1 else event.rsplit("/", 1)[1]
            yield event, sound, variant, Path(event) / f"{label}.wav"


def render(event, settings, variant):
    count = round(settings.ms * RATE / 1000)
    if not 0 < settings.ms <= LIMIT_MS:
        raise ValueError(f"Invalid duration for {event}")
    duration = count / RATE
    time = np.arange(count) / RATE
    seed = int.from_bytes(sha256(f"{event}/{variant}".encode()).digest()[:8], "little")
    rng = np.random.default_rng(seed)
    low = settings.low * (1 + (variant - 1) * .049)
    high = settings.high * (1 + (variant - 1) * .13)
    if settings.family in LOOPS:
        values = loop(time, duration, low, high, settings.family, rng)
    else:
        values = one_shot(time, duration, low, high, settings.family, variant, rng)
        values *= np.sin(np.clip((duration - time - 1 / RATE) / .008, 0, 1) * np.pi / 2) ** 2
    values *= PEAK[settings.family] / max(abs(values))
    return (values * 32767).round().astype("<i2").tobytes()


def write_bank():
    paths = {path: render(event, sound, variant) for event, sound, variant, path in clips()}
    for bank in (SOURCE, RUNTIME):
        for event in SILENT:
            (bank / event).mkdir(parents=True, exist_ok=True)
            (bank / event / ".gitkeep").touch()
        for path, frames in paths.items():
            target = bank / path
            target.parent.mkdir(parents=True, exist_ok=True)
            with wave.open(str(target), "wb") as stream:
                stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
                stream.writeframes(frames)
        for event in (*SOUNDS, *SILENT):
            for old in (bank / event).iterdir():
                filename = old.name.removesuffix(".import")
                if Path(filename).suffix.lower() in {".ogg", ".wav"} and Path(event, filename) not in paths:
                    old.unlink()


def verify_bank():
    expected = {path: sound for _, sound, _, path in clips()}
    for bank in (SOURCE, RUNTIME):
        found = {path.relative_to(bank) for path in bank.rglob("*") if path.suffix.lower() in {".wav", ".ogg"}}
        if found != expected.keys():
            raise ValueError(f"{bank} differs from the manifest: {found ^ expected.keys()}")
        for event in SILENT:
            if not (bank / event / ".gitkeep").is_file():
                raise ValueError(f"Silent event folder not retained: {bank / event}")
    for path, sound in expected.items():
        source = SOURCE / path
        with wave.open(str(source), "rb") as stream:
            frames = stream.getnframes()
            expected_frames = round(sound.ms * RATE / 1000)
            if (stream.getnchannels(), stream.getsampwidth(), stream.getframerate(), frames) != (1, 2, RATE, expected_frames):
                raise ValueError(f"Unexpected WAV format or duration: {source}")
            samples = np.frombuffer(stream.readframes(frames), dtype="<i2").astype(int)
            if not 300 < np.max(abs(samples)) < 32767:
                raise ValueError(f"Empty or clipped WAV: {source}")
            if sound.family in LOOPS:
                if abs(samples[-1] - samples[0]) > np.quantile(abs(np.diff(samples)), .99) + 1:
                    raise ValueError(f"Discontinuous loop boundary: {source}")
            elif samples[0] or samples[-1]:
                raise ValueError(f"One-shot still contains a transient at an endpoint: {source}")
        if source.read_bytes() != (RUNTIME / path).read_bytes():
            raise ValueError(f"Source and audition copy differ: {path}")
    return len(expected)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="Overwrite the event WAVs and sync the audition bank.")
    args = parser.parse_args()
    if args.write:
        write_bank()
    count = verify_bank()
    print(f"{len(SOUNDS)} events, {count} WAVs, maximum {max(sound.ms for sound in SOUNDS.values())} ms")


if __name__ == "__main__":
    main()
