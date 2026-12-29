"""Resample Gardner & Martin's diffuse-field KEMAR measurements for the game.

Source and attribution in NOTICE.md. Only the local, pinned MIT archive is read.
"""

import argparse
import hashlib
from pathlib import Path
import re
import subprocess

import numpy as np
from scipy.signal import resample_poly

ARCHIVE = "70a4daef0ff9b8dadadfa20e9d236b1cf21abef3a5b8498cf6392ff7e9e398c3"


def measurements(archive: Path):
    if hashlib.sha256(archive.read_bytes()).hexdigest() != ARCHIVE:
        raise ValueError("Expected the MIT diffuse.tar.Z archive")
    names = subprocess.check_output(["tar", "-tf", archive], text=True)
    offsets = [(int(e), int(a)) for e, a in re.findall(r"H(-?\d+)e(\d+)a\.dat", names)]
    raw = subprocess.check_output(["tar", "-xOf", archive])
    pairs = np.frombuffer(raw, ">i2").reshape(368, 128, 2)
    if len(set(offsets)) != len(pairs):
        raise ValueError("Incomplete KEMAR grid")
    # Preserve the impulse area when increasing the sampling rate.
    bank = resample_poly(pairs.astype("f8"), 160, 147, axis=1) * (147 / 160)
    return dict(zip(offsets, bank, strict=True))


def ring(pairs, elevation):
    """Align the sparse upper rings to a common 5 degree grid, keeping both ears."""
    angles = sorted(a for e, a in pairs if e == elevation)
    data = [pairs[elevation, a] for a in angles]
    # At 50 degrees the measured ring ends at 176. At the zenith only 0 exists.
    if angles[-1] < 180:
        angles.append(180)
        data.append((data[-1] + data[-1][:, ::-1]) / 2)
    for angle in range(0, 181, 5):
        i = max(1, int(np.searchsorted(angles, angle)))
        t = (angle - angles[i - 1]) / (angles[i] - angles[i - 1])
        yield (1 - t) * data[i - 1] + t * data[i]


def build(archive: Path, output: Path):
    pairs = measurements(archive)
    table = np.stack([h for e in range(-40, 91, 10) for h in ring(pairs, e)])
    if table.shape != (14 * 37, 140, 2) or np.max(np.abs(table)) >= 32767:
        raise ValueError("Unexpected filter dimensions or peak")
    # 0 degrees is straight ahead. A sound at +90 reaches the right ear first.
    side = np.argmax(abs(table[4 * 37 + 18]), axis=0)
    if side[0] - side[1] < 25:
        raise ValueError("Unexpected ear order")
    output.write_bytes(b"KEMAR48\n" + np.rint(table).astype("<i2").tobytes())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("--out", type=Path, default=Path("assets/sounds/kemar.bin"))
    args = parser.parse_args()
    build(args.archive, args.out)
