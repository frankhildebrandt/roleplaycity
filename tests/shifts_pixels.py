"""Verify visible knitting and opaque stockings using only the hidden studio captures."""

import argparse
from pathlib import Path

import numpy as np
from PIL import Image


def delta(folder, name, suffix):
    """Compare matching poses at fixed dye and pixel coordinates."""
    def read(variant):
        with Image.open(folder / f"rollenmode-{name}-{variant}.png") as image:
            return np.asarray(image, dtype=np.int16)[:, :, :3]

    return np.abs(read("uni") - read(suffix)).max(axis=2)


def check(folder):
    for garment, columns in (("struempfe", 3), ("socken", 4)):
        changes = delta(folder, garment, "tausch")
        for body, row in enumerate(np.vsplit(changes, 2), 1):
            samples = row[len(row) // 4:4 * len(row) // 5]
            coverage = [np.mean(tile > 35) for tile in np.hsplit(samples, columns)]
            assert min(coverage) > 0.045, (garment, body, coverage)
    ink = delta(folder, "struempfe", "dicht")
    assert ink.mean() < 0.001 and ink.max() <= 8, (ink.mean(), ink.max())
    print("PASS shifts | both rigs, distinct knits at one dye, no visible ink with a saved sheer weave")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path, nargs="?", default=Path("build"))
    check(parser.parse_args().folder)
