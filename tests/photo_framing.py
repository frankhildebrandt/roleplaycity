"""Check the real 16:10 finder, exported 8K image and review against the same composition."""
from pathlib import Path
import sys

from PIL import Image, ImageChops, ImageStat


def read(path, size, crop=None):
    with Image.open(path) as image:
        assert image.size == size, (path, image.size)
        if crop:
            image = image.crop(crop)
        return image.convert("RGB").resize((512, 288))


def compare(label, frame, expected):
    # Exclude control bars and allow small differences in filtering, shadows and the JPEG.
    delta = ImageChops.difference(frame, expected).crop((20, 36, 492, 222))
    means = ImageStat.Stat(delta).mean
    print(label, [round(x, 2) for x in means])
    assert max(means) < 10, (label, means)


def check(root):
    path = max(root.glob("Lindenholm-*-7680.png"), key=lambda file: file.stat().st_mtime_ns)
    original = read(path, (7680, 4320))
    finder = read(root / "sucher.png", (1280, 800), (0, 40, 1280, 760))
    review = read(root / "vorschau.png", (1280, 800), (100, 72, 1180, 679))
    compare("Finder to PNG", finder, original)
    compare("Review to PNG", review, original)
    attachment = root / "bildkopie.jpg"
    assert attachment.stat().st_size <= 1536 * 1024
    compare("Confirmed JPEG to PNG", read(attachment, (1920, 1080)), original)


if __name__ == "__main__":
    check(Path(sys.argv[1]))
