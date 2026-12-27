"""Two rear rooms. The local origin coincides with the middle of the showroom's back wall."""

from functools import lru_cache
from random import Random

from PIL import Image, ImageDraw

from examples.cladding import open_box
from oberflaechen import brick


@lru_cache
def parquet():
    rng = Random(21)
    image = Image.new("RGB", (512, 512), "#995b38")
    d = ImageDraw.Draw(image)
    for j in range(16):
        for i in range(-1, 2):
            x, y = 256*i + 64*(j % 4), 32*j
            d.rectangle((x+1, y+1, x+255, y+31), rng.choice(("#e9ac71", "#f0bb83", "#e7ae74", "#e5a56b")))
            for _ in range(18):
                u, v = x+rng.randrange(2, 195), y+rng.randrange(2, 30)
                d.line((u, v, u+51, v+1), rng.choice(("#d99b60", "#f2c385")))
    return image


@lru_cache
def tiles():
    """Glazed sea-green squares with a diamond inlay on alternating joints."""
    image = Image.new("RGB", (256, 256), "#f8f2dc")
    d = ImageDraw.Draw(image)
    for x in range(0, 256, 64):
        for y in range(0, 256, 64):
            d.rectangle((x+1, y+1, x+62, y+62), "#98d2ca" if (x+y) % 128 else "#a5dcd1")
            d.line((x+3, y+57, x+3, y+3, x+57, y+3), "#c2eee1", 2)
    for x in (64, 192):
        for y in (64, 192):
            d.polygon([(x-15, y), (x, y-15), (x+15, y), (x, y+15)], "#20747c")
            d.ellipse((x-5, y-5, x+5, y+5), "#ffe5a0")
    return image


def wall(m, name, centre, size, colour="cream", facing=None):
    if facing and m.lod < 2:
        m.add(colour, open_box(size, facing), centre)
    else:
        m.box(colour, centre, size)
    m.solid(name, centre, size)


def elevations(m):
    for s in (-1, 1):
        wall(m, f"seite_{s}", (s*6.68, 2.38, 1.64), (.24, 4.438, 3.28), facing="+x" if s > 0 else "-x")
    wall(m, "trennung", (1.7, 2.38, 1.64), (.2, 4.438, 3.28))
    for name, x, z, w, h in (("links", -6.22, 1.64, 1.16, 3.28), ("rechts", 3.22, 1.64, 7.16, 3.28),
                             ("bank", -3, .46, 5.28, .92), ("sturz", -3, 3.06, 5.28, .44)):
        wall(m, name, (x, 4.72, z), (w, .24, h), facing="+y")
        if m.lod < 2:
            m.panel("ziegel", (x, 4.84, z), w, h, (0, 0, 180), repeat=(w/1.5, h/1.44))
    wall(m, "dach", (0, 2.61, 3.394), (14.18, 4.898, .228), "white")
    m.box("petrol", (0, 2.625, 3.522), (14.27, 4.93, .116))
    if m.lod == 2:
        return
    m.images["ziegel"] = brick()
    m.box("gold", (0, 2.61, 3.427), (14.21, 4.92, .048))
    m.box("navy", (0, 4.84, .147), (13.61, .095, .294))
    for s in (-1, 1):
        m.panel("ziegel", (s*6.8, 2.38, 1.64), 4.438, 3.28, (0, 0, 90*s), repeat=(3, 2.28))
        m.box("navy", (s*6.8, 2.38, .147), (.077, 4.45, .294))
        m.box("cream", (s*6.73, 4.773, 1.792), (.21, .22, 2.996))
        m.box("ash", (s*6.538, 2.38, 3.19), (.1, 4.44, .18))
    m.box("ash", (0, 4.57, 3.19), (13.13, .1, .18))


def windows(m):
    """The office has open mullioned windows. Opaque clerestory glass screens the WC."""
    for x in (-4.32, -3, -1.68):
        wall(m, f"sprosse_{x}", (x, 4.72, 1.88), (.075, .134, 1.92), "petrol")
    if m.lod == 2:
        return
    for z in (.94, 2.44, 2.81):
        m.box("navy", (-3, 4.72, z), (5.33, .183, .092))
    m.box("oak", (-3, 4.687, .889), (5.532, .54, .092))
    for x in (-5.61, -.39):
        m.box("navy", (x, 4.72, 1.88), (.09, .18, 1.94))
    for s in (-1, 1):
        y = 4.72 + s*.137
        m.box("navy", (4.38, y, 2.54), (3.15, .073, .695))
        m.box("ice", (4.38, y+s*.04, 2.54), (3.01, .042, .584))
        for x in (3.88, 4.88):
            m.box("lagoon", (x, y+s*.059, 2.54), (.06, .047, .62))
        if not m.lod:
            for i in range(24):
                m.box("mist", (2.94+.125*i, y+s*.062, 2.54), (.062, .009, .575))


def finish(m):
    m.images.update(parkett=parquet(), fliesen=tiles())
    m.panel("parkett", (-2.5, 2.44, .012), 8.4, 4.56, (-90, 0, 0), repeat=(3, 1.75))
    m.panel("fliesen", (4.2, 2.44, .012), 5, 4.56, (-90, 0, 0), repeat=(4, 4))
    m.panel("fliesen", (4.18, 4.591, .678), 4.76, 1.346, repeat=(4, 1))
    for x, angle in ((1.81, 90), (6.55, -90)):
        m.panel("fliesen", (x, 2.38, .678), 4.441, 1.346, (0, 0, angle), repeat=(4, 1))
        m.box("petrol", (x, 2.38, 1.36), (.064, 4.44, .075))
    m.box("petrol", (4.18, 4.575, 1.36), (4.76, .07, .075))
    m.box("petrol", (-2.48, 4.579, .087), (8.16, .055, .174))
    for x in (-6.54, 1.58):
        m.box("petrol", (x, 2.38, .087), (.055, 4.44, .174))
    for x in (-4.8, 4.8):
        for s in (-1, 1):
            m.box("navy", (x+s*.73, 0, 1.22), (.1, .482, 2.44))
            m.box("gold", (x+s*.738, -.244, 1.23), (.026, .016, 2.38))
        m.box("petrol", (x, 0, 2.499), (1.568, .461, .118))
        m.box("gold", (x, 0, .014), (1.36, .388, .004))


def anbau(m):
    floor = (0, 2.44, -.051)
    size = (13.4, 4.56, .126)
    if m.lod < 2:
        m.add("sand", open_box(size, "+z"), floor)
    else:
        m.box("sand", floor, size)
    elevations(m)
    windows(m)
    if m.lod < 2:
        finish(m)
