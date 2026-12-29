"""Check rendered click locations after roleplaycity check3d tattoos."""

from pathlib import Path

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parents[1] / "build"


def read(tag, body):
    with Image.open(ROOT / f"ink-{tag}-{body}.png") as image:
        return image.convert("RGB")


def pixels(image):
    if hasattr(image, "get_flattened_data"):
        return image.get_flattened_data()
    return image.getdata()


def changed(body, tag, x, y, before=None):
    """Test the local neighbourhood, excluding gallery tiles and screen labels."""
    result = read(tag, body)
    previous = read(before or tag + "-before", body)
    region = (x-18, y-18, x+18, y+18)
    difference = ImageChops.difference(result.crop(region), previous.crop(region))
    count = sum(max(p) > 25 for p in pixels(difference))
    print(body, tag, count, "changed pixels around", x, y)
    assert count > 110, (body, tag, count)


def contrast(body, tag, box):
    delta = ImageChops.difference(read(tag, body).crop(box), read(tag + "-before", body).crop(box))
    return sum(max(p) > 25 for p in pixels(delta))


def seams(body):
    """Check the visible side of a strap, the crescent's lower arc and the reverse of a rotated arm."""
    area = (345, 360, 545, 520)
    visible = read("cassette", body).crop(area)
    assert contrast(body, "cassette", area) > 6500
    for tag in ("cassette-return", "cassette-loaded"):
        difference = ImageChops.difference(visible, read(tag, body).crop(area))
        assert not any(max(p) > 12 for p in pixels(difference)), (tag, body)
    assert contrast(body, "moon", (250, 520, 390, 540)) > 900
    assert contrast(body, "pin-around", (320, 455, 521, 585)) > 2400
    assert contrast(body, "pin-around", (130, 304, 310, 540)) < 12


def strength(body):
    """Keep the tight replay tolerance on the band and the usual edge tolerance on surrounding clothes."""
    area = (182, 260, 535, 530)
    before, solid, half, loaded = [read(tag, body).crop(area)
                                   for tag in ("band-before", "band", "half", "half-loaded")]

    def distance(image):
        return sum(sum(p) for p in pixels(ImageChops.difference(image, before)))

    full = distance(solid)
    assert full > 150000 and 0.39 < distance(half) / full < 0.60
    bounds = ImageChops.difference(solid, before).point(lambda v: 255 if v > 12 else 0).getbbox()
    replay = ImageChops.difference(half, loaded)
    assert max(hi for _, hi in replay.getextrema()) <= 12, body
    assert bounds and max(hi for _, hi in replay.crop(bounds).getextrema()) <= 4, body


for rig in (1, 2):
    strength(rig)
    seams(rig)
    changed(rig, "volume", 360, 410)
    changed(rig, "placed", 360, 410, "front")
    changed(rig, "side", 360, 440)
    changed(rig, "lower", 485, 400)
    changed(rig, "blackout", 355, 410)
    changed(rig, "zoom", 365, 360)
    changed(rig, "arm", 360, 395)
    changed(rig, "underwear-arm" if rig == 1 else "swim-arm", 360, 395)
    region = (445, 360, 525, 440)
    colour = read("lower", rig).crop(region)
    grey = read("grey", rig).crop(region)
    assert sum(r > g+35 for r, g, b in pixels(colour)) > 1200
    assert sum(r > g+35 for r, g, b in pixels(grey)) < 50
print("PASS projected points, colour and greyscale on both studio rigs")
