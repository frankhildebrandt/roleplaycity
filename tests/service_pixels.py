"""Check opaque workwear over contrasting skin tones in the hidden studio captures."""

import argparse
from pathlib import Path

import numpy as np
from PIL import Image


def changes(folder, name):
    """Split a pair of matched frames by adult rig and outfit."""
    def read(suffix):
        with Image.open(folder / f"service-{name}{suffix}.png") as image:
            return np.asarray(image, dtype=np.int16)[:, :, :3]

    delta = np.abs(read("") - read("-contrast")).max(axis=2)
    return [np.hsplit(row, 5) for row in np.vsplit(delta, 2)]


def sample(tile, top, bottom, margin):
    h, w = tile.shape
    return tile[int(h * top):int(h * bottom), int(w * margin):int(w * (1 - margin))]


def check(folder):
    """Leave the moving hands and the exposed skin above each cuff outside the samples."""
    for body, row in enumerate(changes(folder, "front"), 1):
        base = row[4]
        assert sample(base, 0.43, 0.50, 0.38).mean() > 50, (body, "missing skin contrast")
        assert sample(base, 0.27, 0.38, 0.35).max() < 8, (body, "bustier")
        assert sample(base, 0.56, 0.69, 0.34).max() < 8, (body, "boxers")
    for body, row in enumerate(changes(folder, "waist"), 1):
        for cut, tile in enumerate(row[2:4], 7):
            waist = sample(tile, 0.49 if body == 1 else 0.53, 0.67, 0.085)
            assert waist.max() < 8, (body, cut, "skin through waistband while running")
    for body, row in enumerate(changes(folder, "legs"), 1):
        for i, tile in enumerate(row):
            assert sample(tile, 0.32, 0.98, 0.02).max() < 8, (body, i, "sheer compression knit")
    print("PASS service | opaque underwear and knit, bare and shod feet, running waistbands")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path, nargs="?", default=Path("build"))
    check(parser.parse_args().folder)
