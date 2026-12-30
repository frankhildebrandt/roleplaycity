"""Two pieces around the throat: a laced feather collar and moon phases on chains."""

import numpy as np

from harness.gothic_shapes import band, crescent, disc, leaves, throat
from harness.surface import unit

BOTH = (-1, 1)


def raven(h):
    """A high laced collar above two rows of leather feathers."""
    settle = h.surface.settle
    root = h.surface.shoulder
    height = lambda rise: lambda angle: 1000 * (throat(h, angle, rise(angle))[1] - root)
    top = height(lambda angle: 20 - 17 * np.cos(np.radians(angle)))
    low = height(lambda angle: -14 - 8 * np.cos(np.radians(angle)))
    for row, (reach, width) in enumerate(((0.108, 42), (0.070, 36))):
        paths = []
        for angle in np.arange(-180, 180, 22.5) + 11.25 * row:
            start = h.side(angle, low(angle) + 4)
            ahead = np.cos(np.radians(angle))
            way = unit(np.array([np.sin(np.radians(angle)), -0.45 - 0.9 * max(0, ahead) ** 2, -ahead]))
            paths.append(h.path(start, settle((start + reach * way)[None])[0][0]))
        leaves(h, paths, width)
    h.wrap(top, low, thick=1.8)
    for angle in (55, 95, 140):
        for side in BOTH:
            h.bone(side * angle, top(angle) - 2, low(angle) + 2, width=6)
    for rim in (top, low):
        h.strap(*(h.side(angle, rim(angle)) for angle in range(-180, 180, 20)), width=8, stitch=False, thick=1.4, closed=True)
    tabs = [h.strap(h.side(s * 17, top(17) - 1), h.side(s * 17, low(17) + 1), width=11, stitch=False) for s in BOTH]
    h.lace(*tabs, 4)


def moonphase(h):
    """A choker with waxing and waning moons above chains that hang between two shoulder straps."""
    band(h, 22)
    disc(h, throat(h, 0), 8)
    for side in BOTH:
        for angle, bite in ((32, 0.05), (62, 0.55)):
            crescent(h, throat(h, side * angle), 8, turn=side * 90, bite=bite)
        ends = [h.ring(pin(side * 88, -58), 12) for pin in (h.front, h.back)]
        strap = h.strap(ends[0], h.top(side * 98), ends[1], width=24)
        h.studs(strap, 16, point=True, height=6)
    for pin, sags in ((h.front, (38, 118, 180)), (h.back, (60, 130))):
        for sag in sags:
            h.chain(pin(-88, -70), pin(88, -70), sag=sag, link=11)
    crescent(h, h.front(0, -118), 25)
