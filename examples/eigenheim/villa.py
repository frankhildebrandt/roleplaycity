"""L-shaped coastal house. The private wing shelters the western side of the sun deck."""

from finishes import CHALK, FOG, HONEY, INK, LINEN, OAK, ONYX, SAND, WALNUT, WOOD, oak, stone
from walls import VILLA, Opening, Wall, door, paving

SALON = 3.96


def wing(m):
    Wall(m, VILLA, y=.15, outside=-1, paint=CHALK).run(-10.4, -1.27,
            Opening(-9.62, -6.59, .54, 2.83, 3), Opening(-5.43, -2.62, 1.83, 2.83, 3))
    Wall(m, VILLA, x=-10.25, outside=-1, paint=CHALK).run(.3, 15.3,
            Opening(4.97, 6.24, .45, 2.86), Opening(7.05, 8.98, .64, 2.86, 2),
            Opening(11.45, 13.28, 1.78, 2.81, 2))
    Wall(m, VILLA, y=15.45, outside=1, paint=CHALK).run(-10.4, -1.0,
            Opening(-9.63, -7.52, 1.74, 2.81, 2), Opening(-6.43, -5.57, .41, 2.85),
            Opening(-2.78, -1.79, .41, 2.85))
    Wall(m, VILLA, x=-1.15, outside=1, paint=CHALK).run(10.62, 15.3, Opening(12.13, 14.86, .36, 2.85, 3))
    Wall(m, VILLA, x=-5.81, paint=FOG).run(.3, 4.52)
    Wall(m, VILLA, x=-2.26, paint=FOG).run(.3, 4.76)
    Wall(m, VILLA, y=4.64).run(-10.1, -2.38, door(-7.48), door(-3.55))
    Wall(m, VILLA, y=6.56).run(-10.1, -5.93)
    Wall(m, VILLA, x=-5.81, paint=SAND).run(6.44, 10.62, door(8.13))
    Wall(m, VILLA, y=10.74, paint=FOG).run(-10.1, -1.3, door(-3.23))
    Wall(m, VILLA, x=-6.91).run(10.86, 15.3, door(12.15))


def lounge(m):
    Wall(m, SALON, y=.15, outside=-1, paint=CHALK).run(-1.27, 10.4,
            door(0, 2.24, 2.71), Opening(1.82, 4.84, .32, 3.24, 3), Opening(5.41, 7.94, .32, 3.24, 2))
    Wall(m, SALON, x=10.25, outside=1, paint=CHALK).run(.3, 11.5,
            Opening(1.83, 3.35, 1.21, 3.24, 2), Opening(4.75, 6.83, .26, 3.24, 2),
            Opening(10.04, 11.17, .26, 3.24))
    Wall(m, SALON, y=11.65, outside=1, paint=CHALK).run(-1, 10.4,
            Opening(-.74, .55, .25, 3.24), door(2.5, 2.84, 2.79), Opening(4.34, 9.91, .25, 3.24, 5))
    Wall(m, SALON, x=-1.12, paint=SAND).section(.3, 11.8, VILLA, SALON)
    if m.near:
        for i in range(5):
            x = .26 + 2.08*i
            m.box(INK, (x, 5.87, 3.844), (.138, 11.14, .232))
            m.box(OAK, (x, 5.87, 3.708), (.187, 11.14, .04))


def roofs(m):
    """Two slender parapets meet over the gallery at different heights."""
    for name, x0, x1, y0, y1, h in (
        ("wing", -11.08, -1.24, -1.08, 16.33, VILLA),
        ("suite", -1.24, -.64, 11.8, 16.33, VILLA),
        ("salon", -1.78, 11.42, -1.48, 12.98, SALON),
    ):
        x, y = (x0+x1)/2, (y0+y1)/2
        w, d = x1-x0, y1-y0
        m.solid(name, (x, y, h+.16), (w, d, .32))
        m.box(LINEN, (x, y, h+.062), (w, d, .124))
        m.box(INK, (x, y, h+.235), (w, d, .222))
        m.box(ONYX, (x, y, h+.367), (w, d, .042))
        if m.near and name != "suite":
            m.box(OAK, (x, y0-.033, h+.062), (w, .066, .118))
            m.box(WALNUT, (x, y0/2, h-.026), (w-.28, -y0, .052))
    if m.near:
        m.box(INK, (4.72, 12.87, 3.815), (13.05, .204, .29))
        m.box(OAK, (4.72, 12.87, 3.637), (12.95, .15, .066))
        m.box(INK, (-10.87, 8.07, 3.20), (.205, 16.14, .12))


def fins(m):
    """Deep oak screens flank the tall entrance and shade the short bathroom windows."""
    for a, b, top in ((-5.77, -2.25, 3.17), (-2.12, -1.29, 3.17), (8.19, 10.29, 3.88)):
        count = round((b-a)/(.18, .24, .36)[m.lod])
        for i in range(count):
            x = a+(i+.5)*(b-a)/count
            m.box((WOOD, OAK, WOOD)[i % 3], (x, -.141, top/2+.033), (.085, .266, top-.066))
        for z in (.11, top-.11):
            m.box(INK, ((a+b)/2, -.042, z), (b-a, .074, .044))
    m.box(INK, (0, -.774, 3.083), (3.69, 1.548, .173))
    m.box(HONEY, (0, -.907, 2.974), (3.59, 1.294, .045))
    for side in (-1, 1):
        m.box(WALNUT, (side*1.356, -.576, 1.468), (.139, 1.152, 2.936))
        m.solid(f"wingwall_{side}", (side*1.356, -.576, 1.468), (.139, 1.152, 2.936))
        if m.near:
            m.box(HONEY, (side*1.356, -1.17, 1.53), (.045, .036, 2.755))
    if m.fine:
        for i in range(15):
            m.box(OAK, (1.84+i*.43, -.677, 3.673), (.084, 1.354, .389))


def villa(m):
    paving(m, oak, -10.1, -5.81, .3, 4.64, (2.83, 1.88))
    paving(m, stone, -5.81, -2.26, .3, 4.64, (1.35, 1.35))
    paving(m, stone, -2.26, 10.1, .3, 4.64, (1.35, 1.35))
    paving(m, stone, -10.1, 10.1, 4.64, 6.56, (1.35, 1.35))
    paving(m, oak, -10.1, -1.15, 6.56, 10.74, (2.83, 1.88))
    paving(m, oak, -1.15, 10.1, 6.56, 11.5, (2.83, 1.88))
    paving(m, stone, -10.1, -6.91, 10.74, 15.3, (1.35, 1.35))
    paving(m, oak, -6.91, -1.3, 10.74, 15.3, (2.83, 1.88))
    paving(m, stone, -1.81, 1.81, -1.70, 0, (1.35, 1.35))
    paving(m, oak, -1.0, 11.36, 11.8, 18.8, (2.96, 1.58))
    wing(m)
    lounge(m)
    roofs(m)
    fins(m)
