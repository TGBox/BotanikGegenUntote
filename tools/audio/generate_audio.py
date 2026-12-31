"""Composes and renders all music and sounds of Wurzelwacht.

Everything is synthesised from scratch, no samples are used.
Usage: python tools/audio/generate_audio.py   (needs numpy and ffmpeg)
"""

import subprocess
from pathlib import Path

import numpy as np

RATE = 44100
OUTPUT = Path(__file__).resolve().parents[2] / "assets" / "audio"
NOTE_NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
random = np.random.default_rng(11)


def frequency(note: str) -> float:
    """Converts names such as 'A4', 'F#3' or 'Bb2' to Hertz."""
    semitone = NOTE_NAMES[note[0]] + note.count("#") - note[1:].count("b")
    return 440.0 * 2.0 ** ((semitone + 12 * (int(note[-1]) + 1) - 69) / 12.0)


def seconds(length: float) -> np.ndarray:
    return np.arange(int(length * RATE)) / RATE


def noise(length: float, low: float, high: float) -> np.ndarray:
    """Band limited noise."""
    count = int(length * RATE)
    spectrum = np.fft.rfft(random.standard_normal(count))
    bins = np.fft.rfftfreq(count, 1.0 / RATE)
    spectrum *= (bins > low) & (bins < high)
    signal = np.fft.irfft(spectrum, count)
    return signal / (np.abs(signal).max() + 1e-9)


def fade(signal: np.ndarray, attack: float, release: float) -> np.ndarray:
    envelope = np.ones(len(signal))
    rise, fall = int(attack * RATE), int(release * RATE)
    if rise:
        envelope[:rise] = np.linspace(0.0, 1.0, rise)
    if fall:
        envelope[-fall:] *= np.linspace(1.0, 0.0, fall)
    return signal * envelope


# --- Instruments ------------------------------------------------------------


def harp(note: str, length: float = 2.4) -> np.ndarray:
    t, base = seconds(length), frequency(note)
    tone = sum(
        np.sin(2 * np.pi * base * k * (1 + 0.0002 * k * k) * t) * np.exp(-t * (1.3 + 0.9 * k)) / k**1.3
        for k in range(1, 9)
    )
    return fade(tone, 0.003, 0.2)


def wood(note: str, length: float = 0.7) -> np.ndarray:
    """A small wooden tongue drum."""
    t, base = seconds(length), frequency(note)
    tone = np.sin(2 * np.pi * base * t) * np.exp(-7 * t)
    tone += 0.35 * np.sin(2 * np.pi * base * 3.93 * t) * np.exp(-22 * t)
    tone += 0.12 * np.sin(2 * np.pi * base * 9.1 * t) * np.exp(-45 * t)
    return fade(tone, 0.002, 0.05)


def flute(note: str, length: float) -> np.ndarray:
    t, base = seconds(length), frequency(note)
    vibrato = 0.006 * np.sin(2 * np.pi * 4.8 * t) * np.clip(t * 2 - 0.5, 0, 1)
    phase = 2 * np.pi * np.cumsum(base * (1 + vibrato)) / RATE
    tone = np.sin(phase) + 0.28 * np.sin(2 * phase) + 0.08 * np.sin(3 * phase)
    tone += 0.07 * noise(length, base * 0.9, base * 3.5)
    return fade(tone, 0.09, min(0.22, length * 0.4))


def pad(notes: list[str], length: float) -> np.ndarray:
    t = seconds(length)
    tone = np.zeros(len(t))
    for note in notes:
        for detune in (-0.0025, 0.0, 0.003):
            base = frequency(note) * (1 + detune)
            tone += sum(np.sin(2 * np.pi * base * k * t + k) / k**2 for k in range(1, 6))
    return fade(tone / (3 * len(notes)), length * 0.3, length * 0.3)


def bass(note: str, length: float) -> np.ndarray:
    t, base = seconds(length), frequency(note)
    tone = np.sin(2 * np.pi * base * t) + 0.4 * np.sin(4 * np.pi * base * t) * np.exp(-4 * t)
    return fade(tone * np.exp(-1.4 * t), 0.008, 0.08)


def drum(length: float = 0.5, start: float = 120.0, end: float = 48.0) -> np.ndarray:
    t = seconds(length)
    pitch = end + (start - end) * np.exp(-22 * t)
    return fade(np.sin(2 * np.pi * np.cumsum(pitch) / RATE) * np.exp(-8 * t), 0.002, 0.05)


def shaker(length: float = 0.09) -> np.ndarray:
    return fade(noise(length, 4500, 11000) * np.exp(-40 * seconds(length)), 0.004, 0.02)


# --- Music ------------------------------------------------------------------


class Loop:
    """A stereo track whose tails wrap around, so it repeats without a gap."""

    def __init__(self, length: float) -> None:
        self.data = np.zeros((int(length * RATE), 2))

    def add(self, start: float, signal: np.ndarray, volume: float, pan: float = 0.0) -> None:
        places = (int(start * RATE) + np.arange(len(signal))) % len(self.data)
        angle = (pan + 1) * np.pi / 4
        np.add.at(self.data, places, volume * np.outer(signal, [np.cos(angle), np.sin(angle)]))

    def with_reverb(self, amount: float, decay: float) -> np.ndarray:
        count = len(self.data)
        t = np.arange(count) / RATE
        result = self.data.copy()
        for side in range(2):
            echo = random.standard_normal(count) * np.exp(-t * decay) * (t < 4)
            echo /= np.sqrt((echo**2).sum())
            wet = np.fft.irfft(np.fft.rfft(self.data[:, side]) * np.fft.rfft(echo), count)
            result[:, side] += amount * wet
        return result


def compose_forest_theme() -> np.ndarray:
    """Quiet waltz in D dorian for the menus."""
    beat = 0.8
    chords = [
        ("D2", ["D3", "A3", "F4"]), ("D2", ["E3", "A3", "D4"]), ("G2", ["D3", "B3", "G4"]), ("A2", ["E3", "C4", "A4"]),
        ("F2", ["C3", "A3", "E4"]), ("C2", ["G3", "C4", "E4"]), ("G2", ["D3", "B3", "F4"]), ("G2", ["D3", "G3", "B3"]),
        ("D2", ["A3", "D4", "F4"]), ("B2", ["F3", "A3", "D4"]), ("C2", ["E3", "G3", "D4"]), ("A2", ["C3", "G3", "E4"]),
        ("F2", ["A3", "C4", "G4"]), ("E2", ["G3", "B3", "D4"]), ("A2", ["E3", "A3", "D4"]), ("A2", ["E3", "A3", "C4"]),
    ]
    melody = [
        (6, 1.5, "A4"), (7.5, 0.5, "B4"), (8, 1, "G4"), (9, 2.6, "E4"),
        (12, 1, "C5"), (13, 0.5, "B4"), (13.5, 1.5, "A4"), (15, 1, "G4"), (16, 2, "E4"), (18, 2, "F4"), (20, 1, "D4"), (21, 2.6, "B3"),
        (27, 1, "D5"), (28, 0.5, "A4"), (28.5, 1.5, "F4"), (30, 1.5, "G4"), (31.5, 0.5, "E5"), (32, 1, "D5"), (33, 2.5, "C5"),
        (36, 1, "A4"), (37, 1, "C5"), (38, 1, "G4"), (39, 2, "B4"), (41, 1, "G4"), (42, 1.5, "A4"), (43.5, 0.5, "E4"), (44, 3, "D4"),
    ]
    track = Loop(len(chords) * 3 * beat)
    for bar, (root, notes) in enumerate(chords):
        start = bar * 3 * beat
        track.add(start, pad(notes, 3.6 * beat), 0.17)
        track.add(start, bass(root, 2.6 * beat), 0.26)
        order = [0, 1, 2, 1, 2, 1] if bar % 2 == 0 else [1, 2, 0, 2, 1, 0]
        for step, index in enumerate(order):
            human = random.uniform(0.0, 0.018)
            track.add(start + step * beat / 2 + human, harp(notes[index]), 0.17 if step else 0.23, 0.35 - 0.14 * step)
    for start, length, note in melody:
        track.add(start * beat, flute(note, length * beat * 1.05), 0.17, -0.2)
    return track.with_reverb(0.55, 2.2)


def compose_battle_theme() -> np.ndarray:
    """Uneasy but playful march in 7/8, E minor with a dark F major turn."""
    step = 0.215
    bar_length = 7 * step
    roots = ["E2", "E2", "C2", "D2", "E2", "G2", "F2", "B1"]
    patterns = {
        "E2": ["E4", "B3", "G4", "E4", "F#4", "B3", "D4"], "C2": ["E4", "C4", "G4", "E4", "B4", "G4", "C4"],
        "D2": ["F#4", "D4", "A4", "F#4", "E4", "A3", "D4"], "G2": ["D4", "B3", "G4", "D4", "A4", "G4", "B3"],
        "F2": ["C4", "A3", "F4", "C4", "E4", "A3", "F4"], "B1": ["D#4", "B3", "F#4", "D#4", "A4", "F#4", "B3"],
    }
    # Two phrases as (bar, step, steps held, note).
    melody = [
        (8, 0, 4, "B4"), (8, 4, 3, "G4"), (9, 0, 7, "F#4"), (10, 0, 2, "E4"), (10, 2, 2, "G4"), (10, 4, 3, "C5"), (11, 0, 4, "A4"), (11, 4, 3, "D5"),
        (12, 0, 5, "B4"), (12, 5, 2, "E5"), (13, 0, 4, "D5"), (13, 4, 3, "B4"), (14, 0, 4, "C5"), (14, 4, 3, "A4"), (15, 0, 7, "F#4"),
        (24, 0, 2, "E5"), (24, 2, 2, "D5"), (24, 4, 3, "B4"), (25, 0, 4, "G4"), (25, 4, 3, "B4"), (26, 0, 4, "C5"), (26, 4, 3, "E5"),
        (27, 0, 7, "F#5"), (28, 0, 4, "G5"), (28, 4, 3, "E5"), (29, 0, 4, "D5"), (29, 4, 3, "G4"), (30, 0, 2, "A4"), (30, 2, 2, "C5"),
        (30, 4, 3, "F5"), (31, 0, 4, "D#5"), (31, 4, 3, "B4"),
    ]
    bars = 32
    track = Loop(bars * bar_length)
    for bar in range(bars):
        start, root = bar * bar_length, roots[bar % 8]
        is_calm = 16 <= bar < 20
        for index, note in enumerate(patterns[root]):
            accent = 0.21 if index in (0, 2, 4) else 0.13
            track.add(start + index * step, wood(note), accent, 0.45 if index % 2 else -0.45)
        track.add(start, bass(root, 4 * step), 0.36)
        track.add(start + 4 * step, bass(root, 3 * step), 0.25)
        chord = [patterns[root][0], patterns[root][1], patterns[root][2]]
        track.add(start, pad(chord, bar_length * 1.2), 0.1)
        if not is_calm:
            track.add(start, drum(), 0.42)
            track.add(start + 4 * step, drum(0.4, 150, 62), 0.28)
            if bar % 4 == 3:
                for index in (5, 5.5, 6, 6.5):
                    track.add(start + index * step, drum(0.25, 210, 95), 0.2, 0.3)
            for index in range(7):
                track.add(start + index * step, shaker(), 0.05 if index % 2 else 0.09, 0.2)
    for bar, first, held, note in melody:
        track.add(bar * bar_length + first * step, flute(note, held * step * 1.02), 0.16, 0.1)
    return track.with_reverb(0.32, 3.4)


def compose_boss_theme() -> np.ndarray:
    """Heavy procession in 5/4, C minor, with a slow chant and a limping bell."""
    step = 0.17
    bar_length = 10 * step
    bars = 24
    roots = ["C2", "C2", "Ab2", "G2", "F2", "Db2", "G2", "G2"]
    chords = {"C2": ["C3", "Eb3", "G3"], "Ab2": ["Ab2", "C3", "Eb3"], "G2": ["G2", "B2", "D3"], "F2": ["F2", "Ab2", "C3"], "Db2": ["Db3", "F3", "Ab3"]}
    riffs = {"C2": ["C4", "G3", "Eb4", "D4"], "Ab2": ["C4", "Ab3", "Eb4", "F4"], "G2": ["B3", "G3", "D4", "F4"], "F2": ["Ab3", "F3", "C4", "Eb4"], "Db2": ["Ab3", "F3", "Db4", "Eb4"]}
    # (bar, step, steps held, note)
    chant = [
        (8, 0, 6, "G4"), (8, 6, 4, "Ab4"), (9, 0, 10, "G4"), (10, 0, 4, "Eb4"), (10, 4, 6, "Ab4"), (11, 0, 10, "D4"),
        (12, 0, 6, "F4"), (12, 6, 4, "C5"), (13, 0, 6, "Db5"), (13, 6, 4, "Ab4"), (14, 0, 10, "B4"), (15, 0, 6, "D5"), (15, 6, 4, "B4"),
        (16, 0, 6, "C5"), (16, 6, 4, "Eb5"), (17, 0, 10, "D5"), (18, 0, 4, "C5"), (18, 4, 6, "Ab4"), (19, 0, 6, "G4"), (19, 6, 4, "F4"),
        (20, 0, 6, "Eb4"), (20, 6, 4, "F4"), (21, 0, 6, "Ab4"), (21, 6, 4, "F4"), (22, 0, 10, "G4"), (23, 0, 10, "B3"),
    ]
    track = Loop(bars * bar_length)
    for bar in range(bars):
        start, root = bar * bar_length, roots[bar % 8]
        for beat, weight in ((0, 0.55), (3, 0.3), (6, 0.42), (8, 0.3)):
            track.add(start + beat * step, drum(0.6, 105, 40), weight)
            track.add(start + beat * step, bass(root, 2 * step), 0.3)
        track.add(start, pad(chords[root], bar_length * 1.2), 0.15)
        if bar % 2 == 0:
            track.add(start + 9 * step, big_bell(), 0.07, 0.3)
        if bar >= 4:
            for index, position in enumerate((0, 1, 3, 4, 6, 7, 8, 9)):
                track.add(start + position * step, wood(riffs[root][index % 4]), 0.16 if index % 2 else 0.22, 0.4 if index % 2 else -0.4)
        for index in range(10):
            track.add(start + index * step, shaker(), 0.07 if index in (0, 3, 6, 8) else 0.035, -0.2)
    for bar, first, held, note in chant:
        track.add(bar * bar_length + first * step, flute(note, held * step * 1.03), 0.17, -0.1)
    return track.with_reverb(0.36, 3.8)


# --- Sounds -----------------------------------------------------------------


def mix(length: float, *parts: tuple[float, float, np.ndarray]) -> np.ndarray:
    """Combines parts given as (start, volume, signal)."""
    result = np.zeros(int(length * RATE))
    for start, volume, signal in parts:
        first = int(start * RATE)
        usable = signal[: len(result) - first]
        result[first : first + len(usable)] += volume * usable
    return result


def crack(length: float, low: float, high: float, speed: float) -> np.ndarray:
    return noise(length, low, high) * np.exp(-speed * seconds(length))


def glide(length: float, start: float, end: float) -> np.ndarray:
    t = seconds(length)
    return np.sin(2 * np.pi * np.cumsum(start * (end / start) ** (t / length)) / RATE)


def hoot(start: float, end: float, length: float) -> np.ndarray:
    return fade(glide(length, start, end) + 0.12 * noise(length, 300, 1400), 0.04, length * 0.6)


def big_bell() -> np.ndarray:
    t = seconds(2.2)
    partials = [(0.5, 1.2, 0.5), (1.0, 1.8, 1.0), (1.19, 2.4, 0.6), (1.56, 3.0, 0.4), (2.0, 3.6, 0.5), (2.74, 5.5, 0.3), (4.1, 8.0, 0.2)]
    return fade(sum(v * np.sin(2 * np.pi * 311 * r * t) * np.exp(-d * t) for r, d, v in partials), 0.002, 0.3)


def rattle(count: int, length: float) -> np.ndarray:
    parts = []
    for _ in range(count):
        note = random.choice(["E5", "G5", "B5", "D6", "F6"])
        parts.append((random.uniform(0, length * 0.6), random.uniform(0.3, 0.8), wood(note, 0.16)))
    return mix(length, *parts)


def tune(notes: list[str], gap: float, instrument, length: float) -> np.ndarray:
    return mix(length, *[(index * gap, 0.6, instrument(note)) for index, note in enumerate(notes)])


def create_sounds() -> dict[str, np.ndarray]:
    return {
        "select": mix(0.18, (0, 0.8, wood("A5", 0.15)), (0, 0.2, crack(0.05, 2000, 7000, 90))),
        "place": mix(0.5, (0, 0.9, drum(0.3, 160, 70)), (0.02, 0.5, crack(0.35, 1200, 6000, 14)), (0.06, 0.3, wood("D4", 0.4))),
        "bite": mix(0.2, (0, 0.8, crack(0.05, 700, 4200, 70)), (0.05, 0.7, wood("G3", 0.14)), (0.06, 0.4, crack(0.08, 1800, 6500, 50))),
        "owl": mix(0.45, (0, 0.7, hoot(520, 430, 0.2)), (0.17, 0.5, hoot(440, 380, 0.26))),
        "throw": mix(0.3, (0, 0.8, fade(noise(0.26, 350, 1800), 0.09, 0.15)), (0, 0.3, fade(glide(0.26, 180, 420), 0.05, 0.12))),
        "hit": mix(0.22, (0, 0.9, drum(0.18, 230, 90)), (0, 0.5, crack(0.12, 900, 5000, 40))),
        "crumble": mix(0.8, (0, 0.8, rattle(12, 0.7)), (0.05, 0.3, crack(0.6, 300, 2500, 7))),
        "compost": tune(["D5", "A5", "E6"], 0.07, lambda note: harp(note, 0.6), 0.8),
        "rise": mix(1.1, (0, 0.7, fade(glide(1.0, 62, 118) + 0.4 * glide(1.0, 93, 172), 0.3, 0.4)), (0.3, 0.4, crack(0.6, 200, 1600, 6)), (0.55, 0.4, rattle(5, 0.4))),
        "bell": big_bell(),
        "wither": mix(0.7, (0, 0.6, fade(glide(0.6, 330, 120), 0.01, 0.4)), (0, 0.5, crack(0.5, 900, 5000, 8))),
        "heart_hit": mix(1.4, (0, 1.0, drum(0.9, 110, 34)), (0, 0.5, crack(0.7, 80, 700, 6)), (0.15, 0.4, fade(glide(1.1, 98, 55), 0.05, 0.8))),
        "wave": mix(1.9, (0, 0.5, flute("E3", 0.9)), (0.55, 0.6, flute("B3", 1.2)), (0.55, 0.35, flute("F3", 1.2))),
        "win": mix(2.6, (0, 1.0, tune(["D4", "A4", "B4", "D5", "F#5", "A5"], 0.13, harp, 2.6)), (0.65, 0.3, flute("D5", 1.6)), (0.65, 0.25, flute("F#4", 1.6))),
        "lose": mix(2.8, (0, 0.5, flute("B3", 0.7)), (0.6, 0.5, flute("A3", 0.7)), (1.2, 0.6, flute("F3", 1.5)), (1.2, 0.8, drum(1.2, 90, 36))),
        "toad": mix(0.9, (0, 0.8, fade(glide(0.28, 392, 370), 0.03, 0.18)), (0.34, 0.8, fade(glide(0.34, 294, 277), 0.03, 0.24)), (0, 0.25, wood("G4", 0.3)), (0.34, 0.25, wood("D4", 0.3))),
        "stag": mix(0.9, *[(index * 0.11, 0.9 - index * 0.09, drum(0.16, 190, 80)) for index in range(7)], (0, 0.35, fade(noise(0.8, 300, 1500), 0.2, 0.5))),
        "wail": mix(1.5, (0, 0.6, fade(glide(1.4, 740, 415), 0.25, 0.7)), (0.05, 0.4, fade(glide(1.35, 784, 392), 0.3, 0.7)), (0, 0.2, fade(noise(1.4, 700, 2200), 0.3, 0.8))),
        "regrow": tune(["G4", "B4", "D5", "G5"], 0.06, lambda note: harp(note, 0.7), 1.0),
        "king": mix(1.8, (0, 1.0, drum(1.0, 85, 30)), (0.02, 0.5, fade(glide(1.6, 73, 55) + 0.5 * glide(1.6, 104, 78), 0.1, 0.9)), (0.3, 0.4, rattle(9, 0.9))),
        "mirror": mix(0.7, (0, 0.7, fade(glide(0.5, 1860, 1790) * np.exp(-6 * seconds(0.5)), 0.002, 0.2)), (0, 0.4, fade(glide(0.5, 2790, 2700) * np.exp(-9 * seconds(0.5)), 0.002, 0.2)), (0, 0.4, crack(0.08, 2500, 9000, 60))),
        "dry": mix(0.8, (0, 0.8, crack(0.7, 500, 3500, 6)), (0.1, 0.4, rattle(4, 0.5))),
        "sprout": tune(["E5", "G5", "C6"], 0.05, lambda note: wood(note, 0.3), 0.6),
        "pit": mix(0.7, (0, 0.6, fade(glide(0.35, 520, 130), 0.01, 0.1)), (0.3, 1.0, drum(0.3, 140, 50)), (0.3, 0.5, crack(0.3, 200, 2000, 14))),
        "dig": mix(0.4, (0, 0.7, crack(0.14, 400, 3000, 26)), (0.12, 0.7, crack(0.2, 300, 2200, 18)), (0.1, 0.4, drum(0.2, 150, 80))),
        "net": mix(0.7, (0, 0.8, fade(noise(0.35, 500, 2600), 0.12, 0.2)), (0.28, 0.6, rattle(8, 0.35)), (0.3, 0.5, drum(0.2, 170, 80))),
        "surge": mix(2.2, (0, 0.9, fade(noise(2.1, 120, 1500), 0.7, 1.1)), (0.3, 0.5, fade(noise(1.7, 1500, 6000), 0.6, 1.0)), (0.2, 0.7, drum(1.2, 80, 34))),
        "spit": mix(0.6, (0, 0.5, fade(glide(0.16, 260, 520), 0.01, 0.08)), (0.05, 0.8, crack(0.5, 1800, 8000, 8)), (0.05, 0.4, crack(0.4, 250, 1100, 9))),
        "scream": mix(1.3, (0, 0.6, fade(glide(1.2, 980, 620), 0.02, 0.6)), (0, 0.5, fade(glide(1.2, 1310, 830), 0.02, 0.6)), (0, 0.4, fade(noise(1.2, 900, 4200), 0.02, 0.7))),
        "swoop": mix(0.8, (0, 0.8, fade(noise(0.6, 400, 2200), 0.2, 0.3)), (0.05, 0.4, fade(glide(0.2, 420, 300), 0.02, 0.1)), (0.24, 0.4, fade(glide(0.22, 400, 280), 0.02, 0.12))),
        "clang": mix(1.2, (0, 0.9, drum(0.5, 130, 45)), (0, 0.5, fade(glide(1.0, 640, 630) * np.exp(-5 * seconds(1.0)), 0.002, 0.2)), (0, 0.35, fade(glide(1.0, 1510, 1490) * np.exp(-8 * seconds(1.0)), 0.002, 0.2))),
        "roots": mix(1.5, (0, 0.9, drum(0.9, 95, 32)), *[(0.05 + index * 0.09, 0.75 - index * 0.06, crack(0.22, 250, 2600, 18)) for index in range(7)], *[(0.08 + index * 0.12, 0.5, drum(0.2, 150 - index * 9, 60)) for index in range(5)], (0.1, 0.35, fade(glide(1.2, 70, 140), 0.2, 0.7))),
        "freeze": mix(1.3, (0, 0.5, fade(noise(1.1, 2500, 9000), 0.35, 0.6)), *[(0.1 + index * 0.08, 0.45, harp(note, 0.5)) for index, note in enumerate(["B6", "F#6", "D6", "B5"])], (0.35, 0.5, crack(0.6, 2500, 9500, 12))),
        "shatter": mix(1.0, (0, 0.9, crack(0.25, 1800, 9500, 24)), (0.04, 0.5, tune(["E7", "B6", "G6", "D6"], 0.05, lambda note: harp(note, 0.4), 0.7)), (0, 0.5, drum(0.3, 200, 80))),
        "pounce": mix(0.6, (0, 0.7, fade(noise(0.4, 300, 1900), 0.14, 0.2)), (0.02, 0.5, fade(glide(0.35, 190, 330), 0.05, 0.15)), (0.3, 0.6, drum(0.2, 170, 70))),
    }


def save(name: str, signal: np.ndarray, peak: float) -> None:
    data = np.clip(signal / np.abs(signal).max() * peak, -1, 1)
    channels = 1 if data.ndim == 1 else 2
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(RATE), "-ac", str(channels), "-i", "-",
         "-c:a", "libvorbis", "-q:a", "4", str(OUTPUT / f"{name}.ogg")],
        input=(data * 32767).astype("<i2").tobytes(), check=True,
    )


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    save("music_forest", compose_forest_theme(), 0.7)
    save("music_battle", compose_battle_theme(), 0.7)
    save("music_boss", compose_boss_theme(), 0.7)
    for name, signal in create_sounds().items():
        save(f"sfx_{name}", signal, 0.8)


if __name__ == "__main__":
    main()
