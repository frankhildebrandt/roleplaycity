"""Report RGB changes between two matching check3d microdetails series."""

import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageStat


def compare(before, after):
    """Measure absolute channel error and count each changed pixel once."""
    with Image.open(before) as a, Image.open(after) as b:
        if a.size != b.size:
            raise SystemExit(f"{before.name}: {a.size} vs {b.size}")
        delta = ImageChops.difference(a.convert("RGB"), b.convert("RGB"))
    red, green, blue = delta.split()
    peak = ImageChops.lighter(red, ImageChops.lighter(green, blue))
    histogram = peak.histogram()
    mean = sum(ImageStat.Stat(delta).mean) / 3
    print(f"{before.name:<32} {mean:9.5f} {sum(histogram[9:]):9d} {sum(histogram[41:]):9d}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    args = parser.parse_args()
    before = {p.name for p in args.before.glob("*.png")}
    after = {p.name for p in args.after.glob("*.png")}
    if not before or not after:
        parser.error("Both folders must contain PNG captures")
    if before != after:
        parser.error("Unpaired PNGs: " + ", ".join(sorted(before ^ after)))
    print(f"{'PNG':<32} {'MAE RGB':>9} {'px >8':>9} {'px >40':>9}")
    for name in sorted(before):
        compare(args.before / name, args.after / name)
