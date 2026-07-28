"""Mistik açılış + yumuşak tuş sesleri üretir (WAV)."""
from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

OUT = Path(r"C:\xampp\htdocs\FALCI BABA\assets\sounds")
SR = 44100


def _env(i: int, n: int, attack: float = 0.02, release: float = 0.35) -> float:
    t = i / n
    a = min(1.0, t / attack) if attack > 0 else 1.0
    r = 1.0
    if t > 1.0 - release:
        r = max(0.0, (1.0 - t) / release)
    return a * r


def write_wav(path: Path, samples: list[float], amp: float = 0.35) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s * amp))
            frames += struct.pack("<h", int(v * 32767))
        w.writeframes(frames)


def mystic_splash(seconds: float = 2.6) -> list[float]:
    n = int(SR * seconds)
    # Soft pad + bell-ish partials (mistik, korkutmayan)
    freqs = [196.0, 246.9, 311.1, 392.0, 493.9, 622.3]
    gains = [0.55, 0.4, 0.35, 0.55, 0.3, 0.22]
    out = [0.0] * n
    for f, g in zip(freqs, gains):
        for i in range(n):
            t = i / SR
            # gentle vibrato + slow shimmer
            vib = 1.0 + 0.003 * math.sin(2 * math.pi * 3.2 * t)
            tone = math.sin(2 * math.pi * f * vib * t)
            # soft triangle-ish for warmth
            tone += 0.25 * math.sin(2 * math.pi * (f * 2) * t) * math.exp(-1.8 * t)
            out[i] += tone * g * _env(i, n, attack=0.08, release=0.55) * math.exp(-0.55 * t)
    # sparkle chime at start
    for f in (784.0, 987.8, 1174.7):
        for i in range(int(SR * 1.2)):
            t = i / SR
            out[i] += 0.18 * math.sin(2 * math.pi * f * t) * math.exp(-3.5 * t)
    return out


def soft_tap(seconds: float = 0.14) -> list[float]:
    n = int(SR * seconds)
    out = [0.0] * n
    for i in range(n):
        t = i / SR
        env = math.exp(-18 * t)
        out[i] = (
            0.55 * math.sin(2 * math.pi * 880 * t)
            + 0.35 * math.sin(2 * math.pi * 1320 * t)
            + 0.2 * math.sin(2 * math.pi * 1760 * t)
        ) * env
    return out


def main() -> None:
    splash = OUT / "splash_mystic.wav"
    tap = OUT / "ui_tap.wav"
    write_wav(splash, mystic_splash(), amp=0.32)
    write_wav(tap, soft_tap(), amp=0.28)
    print("wrote", splash, tap)


if __name__ == "__main__":
    main()
