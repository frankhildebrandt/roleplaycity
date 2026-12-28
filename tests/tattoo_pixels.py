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


for rig in (1, 2):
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
