"""Draft the three-quarter tights and long base layers of the sports series."""

import numpy as np

from corvane.active_fields import oval, within
from corvane.active_shorts import shorts
from underwear.panels import BAND, STITCH


def knee(c):
    """Return the distance across and above both knees in millimetres."""
    x, y, _ = c.block.model.joints["calf_r"]
    return abs(c.side - 1000 * x), c.y - 1000 * (y - c.block.hip)


def yoga(c):
    """Yoga: tights to the calf below a high waist wrapped from both sides."""
    leg = {24: -532 * c.reach, 150: -532 * c.reach, 190: -470 * c.reach, 230: -450 * c.reach}
    shorts(c, (108, 126, 128), leg)
    c.bind("hem", 7)
    for sign in (-1, 1):
        c.line(c.y - 66 - sign * 0.36 * c.x, 6, STITCH, c.front)
    c.panel(BAND, c.y - 66 + 0.36 * c.side * (1 - 2 * c.back))
    c.line(c.side - 150 + 0.06 * c.y, 4, STITCH)


def climbing(c):
    """Climbing: three-quarter tights with shaped knees, a cut-in seat and a drawcord."""
    shorts(c, (72, 76, 92), {24: -492 * c.reach, 240: -492 * c.reach})
    c.bind("rise", 25, BAND)
    c.bind("hem", 22, BAND)
    across, above = knee(c)
    c.pad(oval(across, above, 44, 74), 3, 12)
    c.line(c.pad_field, 5, STITCH, c.front)
    c.line(c.y + 34 - 0.50 * c.side, 6, BAND)
    c.loose().bow(0, 59, 1.2, ribbons=58)


def touring(c):
    """Ski touring: a base layer that ends above the boot, with warm knees and chevrons on the thigh."""
    shorts(c, (112, 112, 124), {24: -620 * c.reach, 240: -620 * c.reach})
    c.bind("rise", 34, BAND)
    c.bind("hem", 13)
    across, above = knee(c)
    c.panel(BAND, c.front, oval(across, above, 45, 100))
    for level in (-120, -148, -176):
        c.line(c.y - level * c.reach + 0.40 * abs(c.side - 118), 8, BAND)


def long_johns(c):
    """Merino: long johns to the ankle with a buttoned fly and ribbed cuffs."""
    shorts(c, (96, 98, 106), {24: -742 * c.reach, 240: -742 * c.reach})
    c.bind("rise", 18, BAND)
    c.bind("hem", 74, BAND)
    c.line(c.x, 34, BAND, c.front, c.y + 66)
    c.line(c.side - 23, 4, STITCH, c.front, c.y + 72)
    for height in (54, 20, -14):
        c.button(0, height, 0.85)
    c.line(c.side - 150 + 0.10 * c.y, 4, STITCH)


def taped(c):
    """Compression: ankle-length tights with tapes that wind around thigh and calf."""
    shorts(c, (92, 92, 100), {24: -735 * c.reach, 240: -735 * c.reach})
    c.bind("rise", 38, BAND)
    c.bind("hem", 8)
    c.line(c.rise - 44, 3, STITCH)
    across, above = knee(c)
    c.line(across - 48 - 0.0009 * above**2, 13, BAND)
    c.line(c.y + 60 - 0.55 * c.side + 40 * c.back, 13, BAND)


def riding(c):
    """Riding: breeches with a full grip seat, grip knees and long calf cuffs."""
    shorts(c, (104, 104, 118), {24: -690 * c.reach, 240: -690 * c.reach})
    c.bind("rise", 15, STITCH)
    c.bind("hem", 108, BAND)
    inner = {60: -20, 36: 34, 0: 84, -70: 112, -160: 122, -260: 110, -330: 112, -520: 120}
    c.piece.values["grip"] = c.mix(within(c.side, c.y / c.reach, {60: -60, -90: -20, -160: 60, -260: 98, -520: 112}),
                                   within(c.side, c.y / c.reach, inner))
    c.line(c.grip, 5, STITCH)
    c.panel(BAND, c.grip)
    c.line(c.rise - 46 - 0.10 * c.side, 4, STITCH)


def fencing(c):
    """Fencing: wide breeches gathered into a buttoned cuff below the knee."""
    shorts(c, (120, 120, 126), {24: -476 * c.reach, 240: -476 * c.reach})
    c.bind("rise", 28, BAND)
    c.bind("hem", 30, BAND)
    low = np.clip((c.hem - 31) / 70, 0, 1)
    rise = np.clip((c.rise - 34) / 120, 0, 1) * np.clip((c.side - 14) / 60, 0, 1)
    c.lift(17 * low**1.5 * rise)
    c.line(c.depth, 4, STITCH, c.side - 90)
