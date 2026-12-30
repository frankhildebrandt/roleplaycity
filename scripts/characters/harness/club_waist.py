"""Club pieces for ribs and waist."""

import numpy as np

from harness.club_fittings import ROUND, belt, plug, zipper
from harness.kit import DARK


def vector(h):
    """Four chevrons point down over the ribs and meet on a spiked bar."""
    for level in (-192, -219, -246, -273):
        h.strap(h.back(0, level - 14), h.side(90, level), h.front(0, level - 58), h.side(-90, level), width=13, closed=True)
    bar = h.strap(h.front(0, -234), h.front(0, -346), width=18)
    h.studs(bar, 13.5, point=True, height=7)
    h.studs(h.strap(h.back(0, -192), h.back(0, -302), width=18), 13.5)


def zenith(h):
    """A wide latex belt with a zip in front and two plug straps on each side."""
    top = lambda angle: -258 + 10 * np.cos(np.radians(2 * angle))
    low = lambda angle: -366 - 10 * np.cos(np.radians(2 * angle))
    h.wrap(top, low)
    for edge in (top, low):
        h.strap(*(h.side(angle, edge(angle)) for angle in range(-180, 180, 20)), width=9, closed=True, stitch=False)
    zipper(h, h.strap(h.front(0, top(0) + 4), h.front(0, low(0) - 4), width=22, role=DARK, stitch=False, thick=1.2))
    for side in (-1, 1):
        for level in (-290, -334):
            strap = h.strap(*(h.side(side * angle, level) for angle in (30, 60, 90, 120, 150)), width=16)
            plug(h, strap, 0.36)
            for share in (0.05, 0.95):
                h.stud(strap, share)


def raster(h):
    """A lattice of rhombs between two belts. Its corners divide both belts evenly."""
    levels, count = (-206, -362), 10
    high, low = (h.path(*(h.side(angle, level) for angle in ROUND), closed=True) for level in levels)
    for i in range(count):
        for step in (-2, 2):
            h.strap(high.at(i / count)[0], low.at((i + step) % count / count)[0], width=9, stitch=False, thick=1.2)
    for level in levels:
        plug(h, belt(h, level, 18), 0.5)
