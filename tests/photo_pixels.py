"""Check channel order and ensure the HUD did not reach disk or the reviewed attachment."""
from pathlib import Path
import sys

from PIL import Image


def check(path, size=None, tolerance=0):
    with Image.open(path) as image:
        if size:
            assert image.size == size, (path, image.size)
        points = ((0.36, 0.36, (146, 13, 41)), (0.64, 0.64, (235, 176, 100)), (0.21, 0.20, (18, 110, 121)))
        for x, y, expected in points:
            rgb = image.getpixel((int(x * image.width), int(y * image.height)))[:3]
            assert max(abs(a - b) for a, b in zip(rgb, expected)) <= tolerance, (path, rgb)


def verify(directory):
    sources = sorted(directory.glob("Lindenholm-*.png"))
    assert len(sources) >= 4
    for path in sources:
        check(path)
    for width in (0, 1920, 3840, 7680):
        if width:
            check(next(directory.glob(f"Lindenholm-*-{width}.png")), (width, width * 9 // 16))
        check(directory / f"proof-{width}.jpg", (1920, 1080), 4)
        check(directory / f"proof-{width}.png", tolerance=4)
    print(f"{directory} passed {len(sources)} originals, 4 JPEGs, 4 GPU previews")


if __name__ == "__main__":
    for directory in sys.argv[1:]:
        verify(Path(directory))
