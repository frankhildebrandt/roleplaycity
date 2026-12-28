"""Five ground-floor plans. X runs along the street, Y towards the garden, Z up."""

from dataclasses import dataclass
from functools import partial

from exterior import cottage, villa
from finishes import ASH, BRASS, FOAM, LINEN, MINT, SAND, SEA, TEAL, WHITE, parquet, tile, timber
from walls import FLOOR, Opening, Wall, door, panel, window


@dataclass(frozen=True)
class House:
    width: float
    depth: float
    entry: float
    rear: float
    siding: tuple
    boards: tuple
    rise: float
    number: str

    @property
    def modern(self):
        return not self.rise

    @property
    def ceiling(self):
        return 3.32 if self.modern else 3.08


HOUSES = {
    "kutter": House(8, 10.6, 2.12, .59, (182, 63, 47), (207, 159, 104), 2.04, "1"),
    "boje": House(8.8, 11.6, 0, -.60, (42, 122, 129), (220, 181, 133), 2.89, "3"),
    "brise": House(9.6, 13.2, -2.45, 1.74, (225, 160, 62), (173, 120, 83), 2.34, "5"),
    "fjord": House(13.8, 14.6, 4.5, 2.45, (163, 106, 66), (), 0, "7a"),
    "sund": House(13.8, 15.6, -4.5, 2, (56, 83, 87), (225, 190, 141), 0, "7b"),
}


def floors(m, h, wet):
    """Split the boards around the bath. Even hidden strips under the partitions never stack."""
    wood = partial(timber, h.boards) if h.boards else parquet
    x0, x1, y0, y1 = wet
    left, right, back = -h.width/2+.26, h.width/2-.26, h.depth-.26

    def lay(paint, a, b, front, rear, u, v):
        if b-a < .001 or rear-front < .001:
            return
        coords = ((a, front), (b, front), (b, rear), (a, rear))
        panel(m, paint, [(x, y, FLOOR) for x, y in coords], [(x/u, -y/v) for x, y in coords])

    u, v = (3.4, 1.68) if h.boards else (2.1, 2.1)
    lay(wood, left, right, .26, y0, u, v)
    lay(wood, left, right, y1, back, u, v)
    lay(wood, left, x0, y0, y1, u, v)
    lay(wood, x1, right, y0, y1, u, v)
    lay(tile, x0, x1, y0, y1, 1.56, 1.56)
    at = (0, h.depth/2, h.ceiling+.06)
    size = (h.width, h.depth, .12)
    m.box(WHITE, at, size)
    m.solid("ceiling", at, size)


def outside(m, h, front, rear, west=(), east=()):
    r = h.width/2
    finish = partial(timber, h.siding, h.modern)

    def wall(side, **axis):
        return Wall(m, h.ceiling, outside=side, finish=finish, modern=h.modern, **axis)

    wall(-1, y=.13).run(-r, r, *front, Opening(h.entry, 1.56, head=2.38))
    wall(1, y=h.depth-.13).run(-r, r, *rear, Opening(h.rear, 2.08 if h.modern else 1.30,
                                                     head=2.49 if h.modern else 2.38))
    wall(-1, x=-r+.13).run(.26, h.depth-.26, *west)
    wall(1, x=r-.13).run(.26, h.depth-.26, *east)
    if h.modern:
        villa(m, h)
    else:
        cottage(m, h, finish)


def shower_mount(m, h, x, y):
    """Extend the curtain rod from the 3.026 m motel shower to this home's ceiling."""
    if m.near:
        z, top = FLOOR+3.0265, h.ceiling-.032
        m.disc(BRASS, (x, y, (z+top)/2), .016, top-z, sides=8)
        m.disc(WHITE, (x, y, h.ceiling-.016), .074, .032, sides=14)


def splashback(m, x, y, side):
    """Continue the ceramic floor up the wall behind the bath, below the privacy window."""
    paint = TEAL if side > 0 else SEA
    m.panel(tile, (x, y+.018*side, .69), 3.148, 1.194, (0, 0, 180 if side > 0 else 0), (2, .75))
    m.box(paint, (x, y+.011*side, 1.332), (3.15, .022, .09))
    if m.near:
        m.box(ASH, (x, y+.039*side, 1.395), (3.164, .078, .036))
        if m.fine:
            for i in range(-9, 10):
                m.box(WHITE, (x+.164*i, y+.024*side, 1.332), (.039, .004, .039), turn=(0, 45, 0))


def kutter(m, h):
    shower_mount(m, h, 2.06+.452, 9.812-.392)
    floors(m, h, (1.41, 3.74, 6.24, 10.34))
    outside(m, h, [window(-1.28, 3.15, 3)], [window(-2.01, 2.02), window(2.63, 1.1, 1, 1.86)],
            west=[window(2.03, 1.89), window(7.84, 1.49)])
    Wall(m, h.ceiling, y=6.24, inner=FOAM).run(-3.74, -.10, cap=1)
    Wall(m, h.ceiling, y=6.24, inner=FOAM).run(1.28, 3.74, cap=-1)
    Wall(m, h.ceiling, x=-.23).run(6.37, 10.34, door(7.46))
    Wall(m, h.ceiling, x=1.41).run(6.37, 10.34, door(7.46))


def boje(m, h):
    shower_mount(m, h, -3.621+.452, 10.812-.392)
    floors(m, h, (-4.14, -1.52, 6.65, 11.34))
    outside(m, h, [window(-2.56, 2.14), window(2.56, 2.14)],
            [window(-2.92, 1.36, 1, 1.9), window(2.33, 2.52, 3)])
    Wall(m, h.ceiling, y=6.65, inner=SAND).run(-4.14, -1.39, cap=1)
    Wall(m, h.ceiling, x=-1.52).run(6.78, 11.34, door(7.94))
    Wall(m, h.ceiling, y=6.65, inner=MINT).run(.19, 4.14, door(1.35), cap=-1)
    Wall(m, h.ceiling, x=.32).run(6.78, 11.34)


def brise(m, h):
    shower_mount(m, h, 3.917-.452, .788+.392)
    floors(m, h, (1.49, 4.54, .26, 4.25))
    outside(m, h, [window(-.03, 1.75), window(3.08, 1.61, 2, 1.86)],
            [window(-1.97, 2.66, 3), window(3.66, 1.18, 1)],
            east=[window(6.47, 2.31), window(10.604, 1.94, 2, 1.42)])
    Wall(m, h.ceiling, x=1.49, inner=FOAM).run(.26, 4.12, door(3.10))
    Wall(m, h.ceiling, y=4.25, inner=FOAM).run(1.36, 4.54, cap=-1)
    Wall(m, h.ceiling, y=8.12, inner=LINEN).run(-4.54, .57, door(-1), cap=1)
    Wall(m, h.ceiling, x=.44, inner=MINT).run(8.25, 12.94)


def picture(x, width, panes=3):
    return window(x, width, panes, .31, 2.91)


def fjord(m, h):
    shower_mount(m, h, -1.481-.452, 9.458+.392)
    splashback(m, -.51, 14.34, -1)
    floors(m, h, (-2.23, 1.21, 8.8, 14.34))
    outside(m, h, [picture(-3.3, 5.16, 4), picture(1.37, 2.13, 2)],
            [window(-4.51, 2.91, 3), window(-.51, 1.88, 2, 1.89), window(5.14, 1.92)],
            west=[picture(3.26, 4.49), window(11.62, 2.51)])
    Wall(m, h.ceiling, y=8.8, inner=FOAM, modern=True).run(-6.64, 1.34, door(-3.5), door(-.04), cap=1)
    Wall(m, h.ceiling, y=8.8, modern=True).run(3.56, 6.64, door(4.76), cap=-1)
    for x in (-2.23, 1.21, 3.69):
        Wall(m, h.ceiling, x=x, modern=True).run(8.93, 14.34)


def sund(m, h):
    shower_mount(m, h, -.484+.452, 5.392-.392)
    splashback(m, -1.44, .26, 1)
    floors(m, h, (-3.17, .29, .26, 6.05))
    outside(m, h, [window(-1.38, 2.22, 2, 1.86), picture(3.32, 4.6)],
            [window(-4.58, 2.36), picture(-.86, 1.64, 2), picture(4.97, 2.71, 2)],
            east=[picture(7.93, 2.27, 2), picture(12.04, 4.36)])
    Wall(m, h.ceiling, x=-3.17, inner=FOAM, modern=True).run(.26, 5.92, door(3.66))
    Wall(m, h.ceiling, x=.29, modern=True).run(.26, 5.92)
    Wall(m, h.ceiling, y=6.05, inner=SAND, modern=True).run(-3.30, 6.64, door(1.68), cap=-1)
    Wall(m, h.ceiling, y=10.4, modern=True).run(-6.64, -2.15, cap=1)
    Wall(m, h.ceiling, x=-2.28, inner=FOAM, modern=True).run(10.53, 15.34, door(11.66))


def shell(m, name):
    """Snap shared edges to the same grid after independent rotations and float32 conversion."""
    plans = {"kutter": kutter, "boje": boje, "brise": brise, "fjord": fjord, "sund": sund}
    plans[name](m, HOUSES[name])
    for _, part in m.parts:
        part.positions[:] = part.positions.round(5)
