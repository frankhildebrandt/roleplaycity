"""Measure the Revierwechsel tattoos in the studio on each of the two rigs."""

from PIL import Image, ImageChops, ImageStat

from tattoo_folio_pixels import ASSETS, Captures, coverage, strength_ratio
from revier.build import book


def faded(session):
    """Use exactly the same skin, camera and placement for both exposures of every design."""
    for tag in range(309, 321):
        ratio = strength_ratio(session.stage(f"bare-{tag}"), session.stage(f"half-{tag}"), session.stage(tag))
        assert .38 < ratio < .62, (tag, session.body, ratio)


def palette(session):
    """Check all eight inks on the same dark outlines of Blindfracht, then colour and grey."""
    full, grey = session.stage(320), session.stage("dye-10")
    mask = coverage(full, session.stage("bare-320"))
    dark = ImageChops.multiply(mask, grey.convert("L").point(lambda x: 255 if x < 23 else 0))
    assert dark.histogram()[255] > 3000, session.body
    samples = []
    for dye in range(1, 9):
        rgb = ImageStat.Stat(session.stage(f"dye-{dye}"), dark).mean
        for other in samples:
            assert sum(abs(a-b) for a, b in zip(rgb, other)) > 12, (session.body, dye, rgb, other)
        samples.append(rgb)
    replay = ImageChops.difference(full, session.stage("dye-9"))
    assert max(hi for _, hi in replay.getextrema()) <= 5, session.body

    def reds(shot):
        r, g, _ = shot.split()
        red = ImageChops.multiply(mask, ImageChops.subtract(r, g))
        return sum(red.histogram()[40:])

    assert reds(full) > 1500 and reds(grey) < 10, session.body


if __name__ == "__main__":
    with Image.open(ASSETS / "revier.png") as atlas:
        for rig in (1, 2):
            session = Captures(book, rig)
            session.controls(atlas, 309)
            session.compare(atlas, "REVIERWECHSEL", (313, 316, 320))
            faded(session)
            palette(session)
    print("PASS 24 placements, fading, 10 pigments, orientation, clothing, size, position, undo and replay")
