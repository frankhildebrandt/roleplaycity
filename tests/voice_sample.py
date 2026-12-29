"""Compare the voice path with the LuaJIT reference using a local mono WAV."""

import argparse
from pathlib import Path
import subprocess
import tempfile

import numpy as np
from scipy.io import wavfile
from scipy.signal import correlate, resample_poly, stft


def speech(path):
    rate, pcm = wavfile.read(path)
    if pcm.ndim != 1 or pcm.dtype != np.int16 or not 1 <= len(pcm) / rate <= 30:
        raise ValueError("Expected 1 to 30 seconds of mono signed 16-bit speech")
    samples = resample_poly(pcm.astype(float), 48_000, rate)
    if not np.any(samples):
        raise ValueError("The reference is silent")
    tail = 960 + (-len(samples)) % 960
    return np.pad(np.rint(samples).clip(-32768, 32767), (0, tail)).astype("<i2")


def spectrum(samples):
    hz, _, bins = stft(samples, 48_000, window="hann", nperseg=960, noverlap=720)
    return abs(bins[hz < 10_000])


def compare(source, result):
    """Align the Opus delay and gain before measuring active time-frequency bins."""
    a, b = source.astype(float), result.astype(float)
    delay = correlate(b, a).argmax() - len(a) + 1
    if not 0 <= delay < 960 or not b.any():
        raise ValueError("Unexpected decoder delay or silent result")
    a, b = a[:len(a)-delay], b[delay:]
    ref, out = spectrum(a), spectrum(b * ((a @ b) / (b @ b)))
    active = ref > ref.max() * 0.002
    db = abs(20 * np.log10(np.maximum(out[active], 1e-5) / ref[active]))
    return f"mean {db.mean():.2f} dB, p90 {np.percentile(db, 90):.2f} dB"


def measure(game, source, output):
    with tempfile.TemporaryDirectory() as work:
        root = Path(work)
        source.tofile(root / "speech.pcm")
        subprocess.run(["luajit", "tests/voice_sample.lua", root], check=True)
        subprocess.run([game.resolve(), "test", "spatial", "sample", root], check=True)

        def read(name):
            return np.fromfile(root / f"{name}.pcm", "<i2")

        native = read("native")
        delta = np.abs(native.astype(int) - read("reference"))
        print(f"{len(native)} stereo samples, max deviation {delta.max()} LSB")
        if len(native) != 2 * len(source) or delta.max() > 1:
            raise ValueError("Convolution does not match the reference")
        for name in ("mono", "loss"):
            print(name, compare(source, read(name)))
        if output:
            wavfile.write(output, 48_000, read("moving").reshape(-1, 2))


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("game", type=Path)
    cli.add_argument("sample", type=Path)
    cli.add_argument("--headphones", type=Path)
    args = cli.parse_args()
    measure(args.game, speech(args.sample), args.headphones)
