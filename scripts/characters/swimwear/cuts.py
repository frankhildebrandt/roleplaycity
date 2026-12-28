"""Lindenholm swim patterns. All lengths are in millimetres except sleeve and leg fractions."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from tops.cuts import openings
from tops.tailor import cuff
from underwear.bras import scoop


class Cut(NamedTuple):
    """Measure the top down from the shoulder and the brief up from the pelvis. Zero drop joins them."""

    style: str
    front: int
    back: int
    inside: int
    outside: int
    drop: int
    rise: int
    side: int
    inner: int
    sleeve: float = 0


CUTS = {
    2: Cut("pool", 86, 269, 92, 123, 0, 0, 6, -139),
    3: Cut("race", 14, 17, 81, 148, 0, 0, -281, -299),
    4: Cut("bias", 31, 47, 80, 135, 0, 0, 21, -131),
    5: Cut("triangle", 166, 162, 81, 97, 205, 74, 33, -132),
    6: Cut("bandeau", 62, 103, 0, 0, 220, 56, -74, -151),
    7: Cut("square", 67, 94, 95, 137, 226, 144, -36, -145),
    8: Cut("racer", 28, 1, 81, 142, 241, 88, -119, -166),
    9: Cut("retro", 68, 108, 80, 108, 217, 122, -97, -153),
    10: Cut("tank", 52, 94, 100, 128, 367, 57, -49, -150),
    11: Cut("dress", 82, 82, 90, 142, 0, 0, 132, 132),
    12: Cut("brief", 31, 58, 81, 163, 303, 74, -58, -148),
    13: Cut("boxer", 17, 4, 86, 0, 288, 83, -212, -217, 0.39),
    14: Cut("board", 51, 35, 92, 152, 334, 81, -362, -377),
    15: Cut("guard", -7, -13, 74, 0, 383, 56, -152, -215, 1.84),
    16: Cut("shorty", -6, -13, 79, 0, 0, 0, -315, -324, 0.70),
    17: Cut("surf", -11, -20, 74, 0, 0, 0, 0, 0, 1.88),
    18: Cut("laced", 83, 122, 102, 128, 218, 75, -24, -139),
    19: Cut("string", 178, 175, 81, 94, 195, 72, 57, -127),
    20: Cut("slim", 89, 115, 0, 0, 193, 55, 24, -130),
}


def triangles(cut, x, y, rear):
    """Run two separate wedges up to narrow neck ties, joined by a continuous underband."""
    heights = [-184, -162, -102, -45, 10, 52]
    inner = np.interp(y, heights, [6, 14, 33, 54, 68, cut.inside])
    outer = np.interp(y, heights, [142, 128, 107, 81, 81, cut.outside])
    front = np.maximum(x - inner, -cut.front - y)
    back = scoop(x, y, cut.inside, 41, 28)
    strap = np.maximum(np.minimum(-cut.back - y, 182 - x), np.minimum(cut.outside - x, y - 18))
    return front + rear * (back - front), (outer - x) * (1 - rear) + rear * strap


def upper(piece, block, cut):
    """Fit narrow straps, a single shoulder or a full sleeve to the same armholes."""
    x, y, z = piece.points.T
    x = x * 175 / block.width
    y = (y - block.shoulder) * 1000
    rear = fade(-0.055, 0.008, z)
    style, side = cut.style, abs(x)
    shape = {"race": "racer", "square": "bodice", "retro": "loop", "dress": "peplum",
             "brief": "muscle", "triangle": "loop", "laced": "bodice"}.get(style, style)
    neck, arm = openings(cut._replace(style=shape), x, y, rear)
    if style == "triangle":
        front = np.maximum(side - cut.inside, (2.12 * side - cut.front - y) * 0.43)
        neck = front + rear * (scoop(side, y, cut.inside, 41, 28) - front)
        arm -= 17 * fade(-24, -77, y) * fade(-148, -90, y) * (1 - rear)
    if style == "string":
        neck, arm = triangles(cut, side, y, rear)
    if style == "slim":
        neck = -cut.front - y - (cut.back - cut.front) * rear - 11 * np.exp(-(x / 39)**2)
        arm = 176 - side
    if style in ("retro", "laced"):
        arch = 19 * np.exp(-((side - 72) / 54)**2) - 13 * np.exp(-(x / 20)**2)
        neck += (1 - rear) * fade(10, -35, y) * arch
    if cut.sleeve:
        arm = np.maximum(cuff(piece.points, block.model.joints, cut.sleeve), 195 - side)
    armpit = np.minimum(-y - (cut.back if style == "string" else 157), 208 - side)
    arm = np.maximum(np.maximum(arm, armpit), 1000 * (block.hip - piece.points[:, 1]) + 95)
    hem = y + cut.drop
    if style == "bandeau":
        hem -= 18 * np.exp(-(x / 39)**2)
    if style == "slim":
        hem -= 22 * rear + 9 * np.exp(-(x / 39)**2)
    if style == "tank":
        hem -= 16 * fade(58, 165, side)
    if style in ("guard", "board"):
        hem += 17 * rear - 12 * fade(100, 173, side)
    piece.values.update(x=x, y=y, rear=rear, arm=arm, neck=neck, hem=np.maximum(hem, side - 240))


def lower(piece, block, cut):
    """Round the openings over the hip while retaining the whole seat and centre panel."""
    x, y, z = piece.points.T
    h, side = 1000 * (y - block.hip), 1000 * abs(x)
    back = fade(-0.080, 0.008, z)
    rise = cut.rise - h - 6 * (1 - back) * np.exp(-(side / 85)**2)
    if cut.style in ("string", "slim"):
        dip = 46 if cut.style == "string" else 31
        rise = cut.rise - h - dip * (1 - 0.58 * back) * fade(137, 0, side)
    if cut.style == "surf":
        leg = 1000 * (y - 0.241)
    else:
        limit = {"string": 139, "slim": 148}.get(cut.style, 169)
        swing = fade(26, limit, side)
        swing += back * (swing**2.5 - swing)
        opening = cut.inner + (cut.side - cut.inner) * swing
        if cut.inner < -240:
            opening *= (block.hip - block.model.joints["calf_r"][1]) / 0.440
        leg = h - opening
    piece.values.update(h=h, side=side, leg=leg, rise=rise)
