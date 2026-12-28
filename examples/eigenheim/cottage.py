"""Two bedrooms along the quiet side and a garden room open to the farmhouse kitchen."""

from finishes import CHALK, CLAY, FOG, GREEN, HONEY, INK, OAK, SAGE, WALNUT, ZINC, oak
from gables import roof
from walls import COTTAGE, Opening, Wall, door, paving


def shutters(m, centre):
    """Hinged frames lie flat beside the sash, with separate louvers and strap hinges."""
    for side in (-1, 1):
        x = centre + side*1.168
        m.box(GREEN, (x, -.054, 1.605), (.596, .076, 1.51))
        if not m.near:
            continue
        m.box(SAGE, (x, -.098, 1.605), (.49, .012, 1.38))
        if m.fine:
            for i in range(12):
                m.box(GREEN, (x, -.119, 1.015+.108*i), (.475, .032, .086), turn=(-13, 0, 0))
            for z in (1.13, 2.08):
                m.box(INK, (x-side*.204, -.157, z), (.231, .024, .044))
                m.disc(HONEY, (x-side*.138, -.171, z), .012, .012, "+y", 8)


def outside(m):
    front = Wall(m, COTTAGE, y=.15, outside=-1)
    front.run(-6.6, 6.6, Opening(-5.07, -3.43, .85, 2.36, 2),
              door(0, 1.60, 2.39), Opening(3.43, 5.07, .85, 2.36, 2))
    Wall(m, COTTAGE, y=10.25, outside=1).run(-6.6, 6.6, Opening(-4.44, -2.72, .85, 2.36, 2),
            Opening(-.86, .51, 1.76, 2.46, 2), door(3.04, 1.98, 2.39), Opening(4.49, 5.99, .66, 2.36, 2))
    Wall(m, COTTAGE, x=-6.45, outside=-1).run(.3, 10.1, Opening(.91, 2.41, .85, 2.36, 2),
                                               Opening(5.47, 6.97, .85, 2.36, 2))
    Wall(m, COTTAGE, x=6.45, outside=1).run(.3, 10.1, Opening(2.24, 3.57, 1.12, 2.41, 2),
                                             Opening(6.26, 8.67, .78, 2.36, 3))
    for side in (-1, 1):
        shutters(m, side*4.25)
        at, size = (side*1.48, -1.045, 1.426), (.155, .155, 2.852)
        m.box(CHALK, (side*1.48, -1.045, 1.61), (.155, .155, 2.484))
        m.solid(f"porch_{side}", at, size)
        m.box(GREEN, (side*1.48, -1.045, .184), (.212, .212, .368))
        if m.near:
            m.box(GREEN, (side*1.48, -1.045, 2.648), (.221, .221, .184))
            m.box(CHALK, (side*1.275, -1.045, 2.539), (.085, .098, .658), turn=(0, -42*side, 0))
            m.box(INK, (side*6.626, .15, 1.464), (.052, .30, 2.928))
            m.box(INK, (side*6.626, 10.25, 1.464), (.052, .30, 2.928))
            for y in (-.11, 10.51):
                m.disc(ZINC, (side*6.44, y, 1.401), .058, 2.802, sides=10)
        if m.fine:
            m.box(CHALK, (side*1.48, -1.045, .388), (.238, .238, .03))
            m.box(CLAY, (side*1.13, -.061, 1.405), (.058, .122, 2.81))
    m.box(GREEN, (0, -1.037, 2.785), (3.45, .226, .13))
    paving(m, oak, -1.71, 1.71, -1.53, 0, (2.54, 1.33))


def inside(m):
    paving(m, oak, -6.3, 6.3, .3, 6.4, (2.57, 1.61))
    paving(m, oak, -6.3, -1.98, 6.4, 10.1, (2.57, 1.61))
    paving(m, oak, 1.42, 6.3, 6.4, 10.1, (2.57, 1.61))
    paving(m, FOG, -1.98, 1.42, 6.4, 10.1, (1, 1))
    Wall(m, COTTAGE, x=-1.98).run(.3, 10.1, door(1.88), door(5.62))
    Wall(m, COTTAGE, y=4.84, paint=SAGE).run(-6.3, -2.1)
    Wall(m, COTTAGE, y=6.4, paint=FOG).run(-1.86, 1.30, door(.22))
    Wall(m, COTTAGE, x=1.42, paint=FOG).run(6.28, 10.1)
    if m.near:
        for i in range(6):
            y = .86 + 1.72*i
            start = -1.86 if y < 6.28 else 1.54
            m.box(WALNUT, ((start+6.3)/2, y, 2.849), (6.3-start, .134, .142))
            if m.fine:
                m.box(OAK, ((start+6.3)/2, y, 2.764), (6.3-start, .086, .028))


def cottage(m):
    inside(m)
    outside(m)
    roof(m)
