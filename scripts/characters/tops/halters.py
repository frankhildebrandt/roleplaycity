"""Neck straps, open backs and folded fronts for the halter patterns."""

import numpy as np

from complexion import fade
from dresses.applique import Surface
from dresses.details import line
from underwear.bras import scoop
from underwear.panels import BAND, CLOTH, STITCH
from underwear.ties import NAPE, TURN, parts, strap

from .facings import support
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
    descent = np.clip((30 - y) / 170, 0, 1)
    arm = outer + (183 - outer) * descent**1.5 - side
    band = -cut.back - y
    if cut.style == "halter_v":
        band += 0.29 * side
    if cut.style == "halter_wrap":
        band += 0.14 * x
    rear, tie = strap(side, y, inner, outer, tip=6)
    band = np.minimum(179 - side, band)
    return front + back * (rear - front), arm + back * (np.maximum(band, tie) - arm)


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
    """Tie both straps into a bow and let its ends follow the bare back."""
    skin = support(shell, piece, back=True, skin=True)
    h = y + 0.001 * NAPE
    lower, centre, upper = Surface(shell, back=True).pin([[0, h - 0.004], [0, h], [0, h + 0.004]], 0)
    rise = (upper - lower)[1:3] / np.linalg.norm((upper - lower)[1:3])
    for local, faces, free in parts(108):
        rows = np.repeat(centre[None], len(local), axis=0)
        rows[:, 0] += 0.001 * local[:, 0]
        rows[:, 1:3] += 0.001 * (np.outer(local[:, 1], rise) + np.outer(local[:, 2], rise[::-1] * [-1, 1]))
        if free.any():
            rings = rows[:, :2].reshape(-1, len(TURN), 2).mean(axis=1)
            on = np.repeat(skin.pin(rings, 0.002), len(TURN), axis=0)
            rows[:, 2] = on[:, 2] + 0.001 * np.maximum(0, local[:, 2])
            rows[:, 3:] += np.sqrt(free)[:, None] * (on - rows)[:, 3:]
        shell.panel(faces + shell.add(rows)[0], CLOTH)


def decorate(front, y, style, piece):
    """Tie the bow at the nape, then bind or gather each neckline at the front."""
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
