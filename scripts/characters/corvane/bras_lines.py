"""Recurring lines of the wire bras. Points are millimetres from the breastbone and below the shoulder."""

from typing import NamedTuple

import numpy as np

from corvane.bras_cups import Cup
from corvane.bras_outline import BACK, FRONT, Line, smooth
from underwear.panels import BAND, STITCH

SIDE = ((168, -126), (230, -126))
HEM = ((0, -190), (60, -196), (230, -196))
TAIL = ((0, -196), (230, -196))
LOW_BAND = ((0, -206), (230, -206))

# Upper edges of the back, from the spine to the side seam.
STRAIGHT = ((0, -152), (60, -150), (84, -134), (100, -134), (130, -128), *SIDE)
SCOOP = ((0, -146), (40, -142), (70, -112), (84, -40), (108, -40), (122, -100), (146, -122), *SIDE)
RACER = ((0, -56), (16, -56), (30, -70), (34, -104), (62, -136), (110, -132), *SIDE)
BALLET = ((0, -170), (50, -168), (92, -138), (108, -70), (126, -70), (138, -112), *SIDE)
VEE = ((0, -152), (8, -150), (78, -34), (108, -34), (128, -104), *SIDE)
OPEN = ((0, -160), (90, -152), (130, -134), *SIDE)


class Insert(NamedTuple):
    """A closed outline within the cloth and the material that fills it."""
    shape: Line
    role: int


class Cut(NamedTuple):
    """One bra: the edges of front and back, the straps that join them, the cup and its seams.
    A fine cut gets a denser front, a slim one denser straps, because several run side by side."""
    top: tuple
    straps: tuple = ()
    rear: tuple = STRAIGHT
    cup: Cup = Cup()
    seams: tuple = ()
    hem: tuple = HEM
    tail: tuple = TAIL
    windows: tuple = ()
    inserts: tuple = ()
    work: tuple = ()
    wired: bool = True
    band: float = 12
    neck: tuple = (4, STITCH)
    webbing: int = BAND
    pad: float = 0
    fine: bool = False
    slim: bool = False
    hooks: int = 2
    sliders: bool = True
    details: tuple = ()


def run(points, width, shoulder, side):
    """Lead a strap from the cloth to the top of the shoulder."""
    return Line((*points, (shoulder, 14), (shoulder, 40), (shoulder, 220)), width, side)


def over(front, shoulder, back, width):
    """Lead a strap from the cup over the shoulder to the back."""
    return run((front,), width, shoulder, FRONT), run((back,), width, shoulder, BACK)


def crossed(front, shoulder, back, width):
    """Lead a strap over the shoulder and across the spine to the other side."""
    return run((front,), width, shoulder, FRONT), run(((-back[0], back[1]),), width, shoulder, BACK)


def seam(*points, width=2.6):
    return Line(points, width)


def shape(*points, side=FRONT, mirror=True):
    """Draw a window or an insert."""
    return Line(points, 0, side, mirror)


def scallops(points, pitch, depth):
    """Swing an edge outwards in even arcs that meet in points."""
    path = smooth(points)
    along = np.append(0, np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1)))
    count = round(along[-1] / pitch)
    steps = np.linspace(0, along[-1], 8 * count + 1)
    x, y = (np.interp(steps, along, axis) for axis in path.T)
    out = np.column_stack((-np.gradient(y), np.gradient(x)))
    out *= depth * abs(np.sin(np.pi * count * steps / along[-1] + np.pi / 2))[:, None]
    out /= np.linalg.norm(np.column_stack((np.gradient(x), np.gradient(y))), axis=1)[:, None]
    out[0, 0] = 0
    return tuple(map(tuple, np.column_stack((x, y)) + out))
