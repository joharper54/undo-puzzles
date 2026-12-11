#!/usr/bin/env python3
"""Original sound for Undo Puzzles.

Synthesized in this script. No third-party samples, recordings, or loops.
Run from the repo root: python3 tools/make_audio.py
"""

import math
import random
import struct
import wave
from pathlib import Path

SR = 22050
ROOT = Path(__file__).resolve().parents[1] / "audio"


def write_wav(path: Path, samples, peak_target: float = 0.9) -> None:
    peak = max(abs(s) for s in samples) if samples else 1.0
    peak = max(peak, 1e-6)
    gain = peak_target / peak
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(SR)
        frames = bytearray()
        for sample in samples:
            value = max(-1.0, min(1.0, sample * gain))
            frames += struct.pack("<h", int(value * 32767))
        handle.writeframes(frames)
    print(f"wrote {path.name}  {len(samples) / SR:.2f}s")


def tone(freqs, duration: float, decay: float) -> list:
    count = int(duration * SR)
    buffer = [0.0] * count
    for i in range(count):
        t = i / SR
        envelope = math.exp(-t * decay)
        sample = 0.0
        for freq, amp in freqs:
            sample += math.sin(2.0 * math.pi * freq * t) * amp
        buffer[i] = sample * envelope
    return buffer


def clink() -> list:
    body = tone([(620.0, 0.55), (1680.0, 0.42), (2140.0, 0.28), (2860.0, 0.08)], 0.2, 18.0)
    rng = random.Random(3)
    for i in range(int(0.012 * SR)):
        body[i] += rng.uniform(-0.35, 0.35) * (1.0 - i / (0.012 * SR))
    return body


def whoosh() -> list:
    count = int(0.34 * SR)
    buffer = [0.0] * count
    rng = random.Random(11)
    low = 0.0
    for i in range(count):
        t = i / SR
        u = i / count
        noise = rng.uniform(-1.0, 1.0)
        coeff = 0.08 + 0.55 * (1.0 - u)
        low += (noise - low) * coeff
        sweep = math.sin(2.0 * math.pi * (640.0 - 460.0 * u) * t)
        envelope = math.sin(u * math.pi) ** 0.85
        buffer[i] = (low * 0.85 + sweep * 0.22) * envelope
    return buffer


def chime() -> list:
    return tone(
        [(880.0, 0.48), (1318.5, 0.26), (1760.0, 0.12), (1174.0, 0.08)],
        0.48,
        3.4,
    )


def fanfare() -> list:
    count = int(1.15 * SR)
    buffer = [0.0] * count
    notes = [
        (0.00, 523.25, 0.34),
        (0.12, 659.25, 0.32),
        (0.24, 783.99, 0.32),
        (0.38, 1046.5, 0.4),
    ]
    for start, freq, amp in notes:
        for i in range(int(0.7 * SR)):
            at = int(start * SR) + i
            if at >= count:
                break
            t = i / SR
            buffer[at] += math.sin(2.0 * math.pi * freq * t) * math.exp(-t * 3.1) * amp
            buffer[at] += math.sin(2.0 * math.pi * freq * 2.0 * t) * math.exp(-t * 6.0) * amp * 0.18
    chord = [(523.25, 0.12), (659.25, 0.1), (783.99, 0.1)]
    for i in range(count):
        t = i / SR
        if t < 0.18:
            continue
        envelope = math.exp(-(t - 0.18) * 1.6)
        for freq, amp in chord:
            buffer[i] += math.sin(2.0 * math.pi * freq * t) * amp * envelope
    return buffer


def _add_pluck(buffer, start_s, freq, amp, decay, duration) -> None:
    begin = int(start_s * SR)
    count = int(duration * SR)
    for i in range(count):
        at = begin + i
        if at >= len(buffer):
            break
        t = i / SR
        envelope = math.exp(-t * decay)
        sample = math.sin(2.0 * math.pi * freq * t) * envelope
        sample += 0.28 * math.sin(2.0 * math.pi * freq * 2.0 * t) * math.exp(-t * decay * 1.7)
        buffer[at] += sample * amp


def music() -> list:
    bpm = 88.0
    beat = 60.0 / bpm
    bars = 8
    duration = bars * 4 * beat
    buffer = [0.0] * int(duration * SR)
    scale = [261.63, 293.66, 329.63, 392.00, 440.00, 523.25, 587.33, 659.25]
    # beat, scale degree, length in beats
    melody = [
        (0, 2, 1.0), (1, 3, 1.0), (2, 4, 1.0), (3, 2, 1.0),
        (4, 1, 1.0), (5, 0, 1.5), (6.5, 1, 0.5),
        (8, 4, 1.0), (9, 3, 1.0), (10, 5, 1.0), (11, 4, 1.0),
        (12, 2, 1.0), (13, 1, 1.0), (14, 0, 1.6),
        (16, 4, 0.5), (16.5, 5, 0.5), (17, 4, 1.0), (18, 3, 1.0), (19, 2, 1.0),
        (20, 1, 1.0), (21, 2, 1.0), (22, 0, 1.5),
        (24, 3, 1.0), (25, 4, 1.0), (26, 5, 1.0), (27, 3, 1.0),
        (28, 4, 1.0), (29, 2, 1.0), (30, 0, 1.4),
    ]
    for beat_at, degree, length in melody:
        _add_pluck(buffer, beat_at * beat, scale[degree], 0.22, 4.6, length * beat * 1.35)
    bass = [130.81, 196.00, 130.81, 164.81, 130.81, 196.00, 146.83, 130.81]
    for bar, freq in enumerate(bass):
        _add_pluck(buffer, bar * 4 * beat, freq, 0.16, 2.4, beat * 3.2)
        _add_pluck(buffer, (bar * 4 + 2) * beat, freq * 1.5 if bar % 2 == 0 else freq, 0.08, 3.0, beat * 1.6)
    fade = int(0.02 * SR)
    for i in range(fade):
        buffer[i] *= i / fade
        buffer[-1 - i] *= i / fade
    return buffer


def main() -> None:
    random.seed(7)
    write_wav(ROOT / "clink.wav", clink(), 0.85)
    write_wav(ROOT / "whoosh.wav", whoosh(), 0.8)
    write_wav(ROOT / "chime.wav", chime(), 0.8)
    write_wav(ROOT / "fanfare.wav", fanfare(), 0.85)
    write_wav(ROOT / "music.wav", music(), 0.62)


if __name__ == "__main__":
    main()
