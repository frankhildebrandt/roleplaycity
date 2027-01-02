"""Build an overview of every filter from the pictures of check3d photo_filters and compare the review with the file."""
from pathlib import Path
import sys

from PIL import Image, ImageChops, ImageDraw, ImageStat


def overview(original, versions, target):
    width, height, columns = 640, 360, 4
    pictures = [original, *versions]
    rows = (len(pictures) + columns - 1) // columns
    sheet = Image.new("RGB", (width * columns, (height + 24) * rows), (13, 29, 35))
    pen = ImageDraw.Draw(sheet)
    for i, path in enumerate(pictures):
        x, y = i % columns * width, i // columns * (height + 24)
        with Image.open(path) as image:
            sheet.paste(image.convert("RGB").resize((width, height), Image.LANCZOS), (x, y))
        name = path.stem.removeprefix(original.stem).strip("-") or "original"
        pen.text((x + 8, y + height + 6), name, fill=(255, 249, 238))
    sheet.save(target, quality=93)


def check(root):
    originals = [path for path in root.glob("Lindenholm-*.png") if path.stem.endswith("-1920")]
    assert originals, root
    for original in sorted(originals):
        versions = sorted(root.glob(original.stem + "-*.png"), key=lambda path: path.stat().st_mtime_ns)
        for path in versions:
            with Image.open(path) as image:
                assert image.size == (1920, 1080), path
                with Image.open(path.with_suffix(".jpg")) as shown:
                    delta = ImageStat.Stat(ImageChops.difference(image.convert("RGB"), shown.convert("RGB"))).mean
                assert max(delta) < 3, (path, delta)
        overview(original, versions, root / (original.stem + "-alle.jpg"))
        print("PASS", original.stem, len(versions))


if __name__ == "__main__":
    check(Path(sys.argv[1]))
