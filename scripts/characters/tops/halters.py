"""Neck straps, open backs and folded fronts for the halter patterns."""

import numpy as np

from complexion import fade
from dresses.details import line
from underwear.bras import scoop
from underwear.panels import BAND, CLOTH, STITCH

from .facings import knot, ribbon, support
from .hardware import eyelet


def halter(cut, x, y, back):
    """Run the front up to a narrow nape band, leaving both shoulder blades uncovered."""
    side = abs(x)
    clearance = (77 - cut.inside) * fade(21, 80, y)
    inner, outer = cut.inside + clearance, cut.outside + clearance
    if cut.style == "halter_v":
        front = np.maximum(side - inner, (1.69 * side - cut.front - y) * 0.51)
    elif cut.style == "halter_wrap":
        front = np.maximum(side - inner, (1.12 * abs(x + 17) - cut.front - y) * 0.67)
    else:
        front = scoop(side, y, inner, -cut.front, 38)
        if cut.style == "halter_crop":
            keyhole = np.hypot(x, (y + 31) * 0.61) - 23
            front = np.minimum(front, keyhole)
    rear = scoop(side, y, inner, 56, 23)
    descent = np.clip((30 - y) / 170, 0, 1)
    arm = outer + (183 - outer) * descent**1.5 - side
    band = -cut.back - y
    if cut.style == "halter_v":
        band += 0.29 * side
    if cut.style == "halter_wrap":
        band += 0.14 * x
    gather = 18 * fade(63, 0, side)
    strap = np.minimum(outer - side, y - 22 - 0.0016 * x**2 - gather)
    band = np.minimum(179 - side, band)
    return front + back * (rear - front), arm + back * (np.maximum(band, strap) - arm)


def wrap(front, y):
    """Carry the offset V into a folded sash threaded through the side ring."""
    t = np.linspace(0, 1, 21)
    path = np.column_stack((-0.014 + 0.104 * t, y - 0.100 - 0.197 * t))
    inner = path - np.column_stack((0.012 + 0.044 * np.sin(t * np.pi), 0.019 * (1 - t)))
    front.patch(inner, path, CLOTH, 0.006, 5)
    front.tape(path, 0.016, BAND, 0.009)
    front.tape(inner, 0.004, STITCH, 0.008)
    for side in (-1, 1):
        tail = line(path[-1], [0.063 + side * 0.024, y - 0.390 - side * 0.019])
        front.tape(tail, 0.021, BAND, 0.009)
    eyelet(front, *path[-1], 0.019, 0.014)


def nape(shell, piece, y):
    """Wrap two crossed turns around the gathered band and let the ends follow the bare back."""
    skin = support(shell, piece, back=True, skin=True)
    h = y + 0.048
    t = np.linspace(0, 1, 16)
    for side in (-1, 1):
        x = side * (0.004 + 0.011 * t + 0.015 * np.sin(3.0 * t)) + 0.008 * t**2
        drop = (0.108 + side * 0.014) * t
        path = np.column_stack((x, h - drop))
        width = np.column_stack((0.004 + 0.005 * np.sin(2.4 * t), side * 0.005 * t**4))
        height = 0.006 + 0.0015 * np.cos(7 * t + side) + 0.002 * fade(0.22, 0, t)
        curl = 0.0015 * np.sin(8 * t + side)
        left, right = skin.pin(path - width, height - curl), skin.pin(path + width, height + curl)
        ribbon(shell, left, right, 0.0009, ridge=0.0006)
    knot(skin, [0, h], 1, 0.005)


def decorate(front, y, style, piece):
    """Tie the nape, then bind or gather each neckline at the front."""
    nape(front.shell, piece, y)
    if style == "halter_high":
        for side in (-1, 1):
            for width in (0.025, 0.064):
                pleat = line([side * width * 0.46, y + 0.030], [side * width, y - 0.083], 8)
                front.patch(pleat, pleat + [side * 0.009, 0.006], CLOTH, 0.005)
    elif style == "halter_v":
        front.tape(line([0, y - 0.130], [0, y - 0.178], 6), 0.013, STITCH)
        eyelet(front, 0, y - 0.154, 0.013, 0.009)
    elif style == "halter_wrap":
        wrap(front, y)
    else:
        front.button(0, y + 0.014, 0.007)
