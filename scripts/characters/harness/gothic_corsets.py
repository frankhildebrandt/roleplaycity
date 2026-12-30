"""Five corsets: a pointed front, a level cincher, a scooped bodice, a waistcoat and a raised back."""

import numpy as np

from harness.gothic_shapes import band, boned, curve, disc, edge, facing, rivets, throat

BOTH = (-1, 1)


def nocturne(h):
    """An underbust corset with a deep pointed front, laced in the back and closed by a studded busk."""
    top = lambda angle: -196 - 14 * np.cos(np.radians(angle)) ** 2
    low = lambda angle: -368 - 48 * np.exp(-(angle / 30) ** 2)
    boned(h, top, low, -172, 172, [s * a for a in (22, 48, 80, 112, 142) for s in BOTH])
    ring = h.ring(h.front(0, -168), 11)
    h.strap(ring, h.front(0, top(0) - 8), width=12)
    busk = h.strap(h.front(0, top(0)), h.front(0, low(0)), width=20)
    h.studs(busk, 22, radius=3.6)
    h.lace(*(facing(h, s * 168, top, low) for s in BOTH), 7)
    for side in BOTH:
        end = h.side(side * 62, top(62) - 15)
        h.chain(ring, end, sag=34)
        disc(h, end, 6)


def vesper(h):
    """A level waist cincher of two halves, laced at both sides and shut by three buckled belts."""
    top, low = (lambda angle: -258), (lambda angle: -366)
    boned(h, top, low, -80, 80, [s * a for a in (34, 60) for s in BOTH])
    boned(h, top, low, 100, 260, [180 + s * a for a in (0, 28, 56) for s in (BOTH if a else (1,))])
    for y in (-280, -312, -344):
        belt = h.strap(*(h.side(angle, y) for angle in (-76, -38, 0, 38, 76)), width=17)
        h.buckle(belt, 0.5, holes=3)
    for side in BOTH:
        h.lace(facing(h, side * 78, top, low, 13), facing(h, side * 102, top, low, 13), 5)


def swallow(h):
    """A scooped bodice with shoulder straps, laced down the front."""
    top = curve((0, -232), (28, -212), (52, -180), (95, -168), (150, -172), (180, -182))
    low = curve((0, -396), (40, -376), (90, -362), (180, -384))
    boned(h, top, low, 8, 352, [s * a for a in (32, 58, 88, 120, 152) for s in BOTH] + [180])
    for side in BOTH:
        strap = h.strap(h.side(side * 40, top(40) - 8), h.front(side * 80, -112), h.front(side * 86, -56), h.top(side * 92), h.side(side * 152, top(152) - 8), width=24)
        h.buckle(strap, 0.24, holes=3)
    h.lace(facing(h, -11, top, low, 15), facing(h, 11, top, low, 15), 8)


def undertaker(h):
    """A corseted waistcoat with a deep neckline, two points in front and a watch chain."""
    top = curve((0, -210), (16, -160), (36, -34), (47, -28), (62, -112), (80, -164), (100, -160), (134, -38), (146, -38), (160, -84), (180, -97))
    low = curve((0, -372), (16, -412), (44, -376), (90, -366), (180, -392))
    h.wrap(top, low, thick=4.5)
    for angle, start in ((22, -190), (46, -52), (88, -172), (122, -190), (150, -190)):
        for side in BOTH:
            h.bone(side * angle, start, low(angle) + 3, width=9)
    for side in BOTH:
        h.strap(h.side(side * 43, top(43) - 14), h.top(side * 92), h.side(side * 142, top(142) - 14), width=44, stitch=False)
    for height in (top, low):
        edge(h, height, -180, 180)
    for side in BOTH:
        h.strap(h.front(0, -214), h.front(side * 44, -130), h.front(side * 74, -52), h.top(side * 82),
                h.back(side * 68, -52), h.back(0, -92), width=30)
    placket = h.strap(h.front(0, top(0)), h.front(0, low(0)), width=24)
    h.studs(placket, 27, radius=5, height=2.6)
    for y in (-268, -320):
        half = [h.strap(h.side(s * 122, y), h.side(s * 150, y), h.back(0, y), width=16, stitch=False) for s in BOTH]
        h.buckle(half[0], 0.72, holes=0)
    pocket = h.strap(h.side(34, -302), h.side(54, -298), width=12)
    h.chain(h.front(0, -254), pocket.at(0.5)[0], sag=60, link=10)


def briar(h):
    """A corset whose back climbs to a pointed arch, crowned by a thorny spine and held by a collar."""
    arch = [(180 - away, -232 + 200 * (1 - away / 84) ** 0.7) for away in range(84, -1, -6)]
    top = curve((0, -238), *arch)
    low = curve((0, -352), (45, -372), (90, -398), (140, -378), (180, -372))
    boned(h, top, low, 8, 352, [s * a for a in (36, 64, 94, 124, 148) for s in BOTH])
    rivets(h, band(h, 18), 22, radius=2.6)
    ring = h.ring(h.back(0, -22), 12)
    h.strap(ring, throat(h, 180, -5), width=16)
    spine = h.strap(ring, h.back(0, -180), h.back(0, low(180)), width=20)
    for i, share in enumerate(np.linspace(0.05, 0.95, 17)):
        h.stud(spine, share, point=True, radius=3, height=9, offset=4.5 * (-1) ** i)
    h.lace(facing(h, -11, top, low, 15), facing(h, 11, top, low, 15), 5)
