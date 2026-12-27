"""Wave-shaped timber brise-soleil, a projecting entrance portal and the raised daylight stage."""

from math import sin

from examples.cladding import open_box
from finishes import ASH, HONEY, INK, LIGHT, LIME, METAL, OAK, PETROL, SLATE, WHITE
from walls import HEIGHT, Opening, Wall


def facade(m):
    wall = Wall(m, y=.15, paint=LIME)
    wall.run(-12.7, -2.63, Opening(-12.24, -8.88, .6, 2.92, 3),
             Opening(-8.04, -4.62, .6, 2.92, 3), Opening(-3.87, -2.94, .42, 2.92))
    wall.run(2.63, 12.7, Opening(2.94, 3.87, .42, 2.92), Opening(4.62, 12.24, .6, 2.92, 6))
    wall.section(-1.2, 1.2, 2.797, HEIGHT)
    for side in (-1, 1):
        x = side*1.915
        m.solid(f"pocket_{side}", (x, .15, HEIGHT/2), (1.43, .3, HEIGHT))
        for y in (-.049, .349):
            m.box(PETROL, (x, y, HEIGHT/2), (1.43, .048, HEIGHT))
        for x0 in (1.24, 2.58):
            for y in (-.091, .391):
                m.box(ASH, (side*x0, y, 1.697), (.08, .036, 3.366))
        at, size = (side*2.39, -1.265, 1.56), (.25, .48, 3.12)
        m.put(INK, open_box(size, "-z", "+z", at=at))
        m.solid(f"porch_{side}", at, size)
        if m.near:
            m.box(ASH, (side*2.39, -1.536, 1.615), (.216, .062, 2.99))
            m.box(LIGHT, (side*2.39, -1.574, 1.79), (.036, .014, 2.13))
            m.box(METAL, (side*2.39, -1.265, .064), (.274, .52, .128))
        if m.fine:
            for i in range(8):
                m.box((ASH, HONEY, OAK)[i % 3], (side*(1.407+i*.145), -.1, 1.57), (.077, .054, 3.09))

    m.box(PETROL, (0, -.862, 3.215), (6.81, 1.676, .19))
    m.box(WHITE, (0, -.853, 3.096), (4.39, 1.52, .048))
    if m.near:
        m.box(LIGHT, (0, -1.652, 3.109), (6.65, .05, .022))
        for side in (-1, 1):
            m.box(ASH, (side*3.351, -.846, 3.407), (.072, 1.61, .194))
    fins(m)


def fins(m):
    """Hang a variable-depth timber fringe from the eaves above clear viewing height."""
    for side in (-1, 1):
        for x in (4.2, 12.65):
            m.box(PETROL, (x*side, -.117, 1.74), (.396, .234, 3.48))
            if m.near:
                for i in (-1, 0, 1):
                    m.box(HONEY, (side*x+.126*i, -.298, 1.74), (.069, .128, 3.475))
        if not m.near:
            continue
        m.box(INK, (side*8.46, -.692, 3.38), (9.94, .121, .2))
        m.box(ASH, (side*8.425, -.13, .334), (8.05, .26, .063))
        n = 51 if m.fine else 25
        for i in range(n):
            t = i/(n-1)
            depth = .68 + .27*sin(t*12 + side*.8) + .21*sin(t*5.7 - 2)
            x = side*(3.52 + t*9.78)
            size = (.069 if m.fine else .121, .215, depth)
            m.put((ASH, HONEY, OAK, ASH)[i % 4], open_box(size, "+z", at=(x, -.856, 3.48-depth/2)))


def slab(m, name, x0, x1, y0, y1, base):
    at = ((x0+x1)/2, (y0+y1)/2, base+.105)
    size = (x1-x0, y1-y0, .21)
    m.box(WHITE, at, size)
    m.solid(name, at, size)
    m.box(SLATE, (at[0], at[1], base+.254), (size[0], size[1], .088))


def roof(m, height, video):
    slab(m, "front", -13.6, 13.6, -1.03, 13.85, height)
    slab(m, "west", -13.6, 1.2, 13.85, 23.42, height)
    slab(m, "stage", .72, 13.6, 13.34, 23.42, video)
    m.box(PETROL, (0, -1.076, height+.191), (27.2, .092, .27))
    m.box(ASH, (7.16, 13.245, video+.119), (12.88, .19, .238))
    if not m.near:
        return
    for side in (-1, 1):
        m.box(ASH, (side*8.45, -.98, height-.037), (9.88, .086, .074))
        m.box(INK, (side*13.127, 13.386, 1.74), (.134, .354, 3.48))
        m.disc(SLATE, (side*13.127, 13.386, 1.74), .09, 3.46, sides=12)
    for i in range(6):
        x = 1.88+2.068*i
        m.box(ASH, (x, 18.325, video-.133), (.133, 8.29, .266))
        if m.fine:
            m.box(HONEY, (x, 18.325, video-.282), (.188, 8.294, .032))
    for i in range(7):
        m.box(INK, (1.82+1.785*i, 13.719, 4.479), (.093, .262, 1.402))
    if m.fine:
        for i in range(29):
            x = -13.19+i*.942
            m.box(METAL, (x, 6.32, height+.319), (.047, 14.42, .042))
        for i in range(14):
            m.box(METAL, (1.024+i*.93, 18.395, video+.316), (.057, 9.944, .036))
