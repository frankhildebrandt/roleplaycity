"""Cut the nine original 48 kHz takes into compact mono game effects. Requires NumPy."""

import argparse
import wave
from pathlib import Path

import numpy as np

RATE = 24000
STEPS = {
    "stone": ("sohlen", (0.32, 1.34, 2.37, 3.36, 4.35)),
    "wood": ("sohlen", (6.37, 7.48, 8.52, 9.59, 10.61, 11.60)),
    "soft": ("sohlen", (12.79, 14.25, 15.39, 16.52, 17.63)),
    "grass": ("felder", (0.83, 2.37, 3.97, 5.61)),
    "gravel": ("felder", (7.29, 8.16, 10.31, 11.03, 11.88)),
    "sand": ("felder", (13.50, 14.29, 15.09, 15.91, 16.65, 17.45)),
    "wet": ("bewegung", (0.711, 1.36, 1.96, 2.53, 3.09, 3.69, 4.28)),
}
SHOTS = {
    "open": ("tueren", 0.465, 1.93),
    "close": ("tueren", 3.78, 4.98),
    "car": ("tueren", 7.5, 8.82),
    "coins": ("tueren", 11.97, 12.54),
    "bag": ("dinge", 0.294, 0.93),
    "zip": ("dinge", 1.18, 1.798),
    "take": ("dinge", 9.483, 10.105),
    "drop": ("dinge", 7.999, 8.74),
    "cap": ("dinge", 16.079, 16.545),
    "tap": ("dinge", 17.036, 17.401),
    "start": ("motor", 0.46, 2.72),
    "brake": ("reifen", 5.425, 6.068),
}
# Keep the loops at different lengths so they rarely meet at the same instant.
LOOPS = {
    "surf": ("brandung", 0.1, 18.8, 1.05),
    "wind": ("wetter", 0.4, 12.90, 1.12),
    "rain": ("wetter", 13.72, 24.7, 1.52),
    "idle": ("motor", 3.2, 8.62, 0.38),
    "engine": ("reifen", 12.72, 18.10, 0.24),
    "road": ("reifen", 6.32, 12.02, 0.42),
}


def read(path):
    with wave.open(str(path), "rb") as wav:
        if wav.getframerate() != RATE * 2 or wav.getsampwidth() != 2:
            raise ValueError(f"{path} requires 48 kHz signed 16-bit PCM")
        samples = np.frombuffer(wav.readframes(wav.getnframes()), dtype="<i2")
        mono = samples.reshape(-1, wav.getnchannels()).mean(axis=1) / 32768
    # Anti-alias before halving the sample rate.
    lowpass = np.sinc(0.45 * np.arange(-48, 49)) * np.hanning(97)
    return np.convolve(mono, lowpass / lowpass.sum(), mode="same")[::2]


def cut(take, start, end, overlap=0):
    if not 0 <= start < end <= len(take) / RATE:
        raise ValueError(f"Bad cue {start}..{end}")
    clip = take[round(start * RATE):round(end * RATE)]
    clip = clip - clip.mean()
    if overlap:
        n = round(overlap * RATE)
        angle = np.linspace(0, np.pi / 2, n)
        clip[-n:] = clip[-n:] * np.cos(angle) + clip[:n] * np.sin(angle)
        clip = clip[n:]
    else:
        fade = 96 if end - start < 0.4 else 504
        clip[:fade] *= np.linspace(0, 1, fade)
        n = min(len(clip) // 3, 2880)
        clip[-n:] *= np.cos(np.linspace(0, np.pi / 2, n)) ** 2
    return clip


def render(folder, name, clip):
    # Match the most audible 40 ms rather than amplifying the silence in short takes.
    frames = clip[:len(clip) // 960 * 960].reshape(-1, 960)
    loud = np.sqrt((frames * frames).mean(axis=1)).max()
    peak = np.max(np.abs(clip))
    if not peak or not loud:
        raise ValueError(f"Silent effect {name}")
    samples = np.rint(clip * min(0.15 / loud, 0.76 / peak) * 32767)
    with wave.open(str(folder / f"{name}.wav"), "wb") as wav:
        wav.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        wav.writeframes(samples.astype("<i2").tobytes())


def electric():
    """Make a looping traction motor effect with winding noise and a faint gear whine."""
    count = 3 * RATE
    angle = np.arange(count) * (2 * np.pi / count)
    shaft = 387 * angle + 0.4 * np.sin(angle * 4) + 0.11 * np.sin(angle * 19)
    rotor = np.sin(2 * shaft) + 0.28 * np.sin(7 * shaft) + 0.19 * np.sin(11 * shaft)
    bins = np.fft.rfftfreq(count, 1 / RATE)
    air = np.fft.rfft(np.random.default_rng(42).standard_normal(count))
    air *= np.exp(-((bins - 860) / 520) ** 2) * np.minimum(bins / 260, 1)
    return 0.38 * rotor + np.fft.irfft(air)


def bake(files, folder):
    folder.mkdir(exist_ok=True, parents=True)
    render(folder, "electric", electric())
    source = {key: read(path) for key, path in files.items()}
    for material, (key, cues) in STEPS.items():
        for i, t in enumerate(cues, 1):
            render(folder, f"{material}{i}", cut(source[key], t - 0.017, t + 0.35))
    for name, (key, *cues) in {**SHOTS, **LOOPS}.items():
        render(folder, name, cut(source[key], *cues))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("takes", type=Path, help="directory with the original WAVs named by take")
    parser.add_argument("--out", type=Path, default=Path("assets/sounds"))
    args = parser.parse_args()
    names = {src[0] for src in {**STEPS, **SHOTS, **LOOPS}.values()}
    bake({name: args.takes / f"{name}.wav" for name in names}, args.out)
