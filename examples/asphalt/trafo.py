"""Former transformer station, now a small two-room punk club."""

from examples.gaengeviertel.surfaces import boards, clinker
from examples.glow import lamp

from fixtures import slab, wall
from paint import BLACK, BONE, GOLD, IRON, RUST, STEEL, ZINC


def grille(m, x, y, side):
    m.box(BLACK, (x, y, 3.288), (.129, 2.337, 1.502))
    m.box(STEEL, (x+side*.053, y, 3.288), (.064, 2.155, 1.324))
    if m.near:
        for i in range(-4, 5):
            m.box(IRON, (x+side*.117, y, 3.288+i*.138), (.092, 2.149, .074), turn=(0, side*25, 0))
    if m.fine:
        m.box(BLACK, (x+side*.169, y, 3.288), (.042, .101, 1.457))


def hall(m):
    """The steel double door uses a separate, animated game controller in the 2.4 m opening."""
    slab(m, boards, -7.59, 7.59, 0, 17.12, 3.2)
    wall(m, "rear", clinker, (0, 17.21, 2.3), (15.6, .32, 4.6))
    wall(m, "lintel", clinker, (0, .15, 3.613), (2.4, .3, 1.974))
    m.box(BLACK, (0, 8.702, 4.748), (16.178, 17.975, .296))
    m.solid("ceiling", (0, 8.702, 4.748), (16.178, 17.975, .296))
    for sign in (-1, 1):
        wall(m, f"wall_{sign}", clinker, (sign*7.64, 8.675, 2.3), (.32, 16.75, 4.6), True)
        wall(m, f"front_{sign}", clinker, (sign*4.5, .15, 2.3), (6.6, .30, 4.6))
        m.box(IRON, (sign*1.262, -.029, 1.325), (.118, .166, 2.65))
        m.box(IRON, (sign*7.441, 8.686, .587), (.093, 16.809, 1.174))
        m.box(BLACK, (sign*7.419, 8.686, 1.203), (.144, 16.809, .104))
        m.box(IRON, (sign*7.904, 8.686, 4.926), (.205, 17.876, .19))
        for i, y in enumerate((.33, 5.86, 11.55, 17.05)):
            x = sign*7.807
            m.box(RUST, (x, y, 2.3), (.349, .463, 4.6))
            m.solid(f"column_{sign}_{i}", (x, y, 2.3), (.349, .463, 4.6))
            if m.near:
                for z in (.356, 4.209):
                    m.box(IRON, (x, y, z), (.414, .505, .271))
        for y in (3.15, 8.697, 14.33):
            grille(m, sign*7.831, y, sign)
        if m.near:
            for x in (-5.542, -4.854):
                u = x if sign == -1 else -x
                m.box(IRON, (u, -.067, 2.766), (.316, .195, 2.39))
                m.box(lamp("#FFB779"), (u, -.164, 2.766), (.218, .063, 2.25))
                for z in (2.19, 2.744, 3.309):
                    m.box(BLACK, (u, -.184, z), (.34, .094, .061))
    m.box(IRON, (0, -.052, 2.694), (2.689, .18, .135))
    m.box(IRON, (0, -.175, 4.957), (16.204, .288, .26))
    m.box(IRON, (0, 17.56, 4.957), (16.204, .288, .26))
    if m.near:
        for y in (1.66, 4.22, 6.78, 9.34, 11.9, 14.46, 17.02):
            m.box(IRON, (0, y, 4.451), (15.01, .142, .301))
            m.box(BLACK, (0, y, 4.311), (15.01, .253, .061))
    if m.fine:
        for x in (-7.26, 7.26):
            for z in (3.837, 3.983):
                m.rail(STEEL, [(x, .29, z), (x, 15.581, z), (x*.74, 16.941, z)], .047, .167)
        for i in range(-7, 8):
            m.box(IRON, (i*1.034, 9.314, 4.905), (.045, 16.229, .039))


def tower(m):
    """A surviving brick turret, three ribbed porcelain insulators and a luminous lightning bolt."""
    wall(m, "tower", clinker, (0, 0, 2.685), (4.414, 4.498, 5.37))
    for side in (-1, 1):
        m.panel(clinker, (side*2.208, 0, 2.685), 4.498, 5.37, (0, 0, side*90), (1.125, 1.79))
        m.box(RUST, (side*2.153, -2.202, 2.679), (.293, .289, 5.358))
        for i in range(3):
            y = (i-1)*.841
            m.box(IRON, (side*2.24, y, 2.589), (.103, .582, 3.308))
            m.box(lamp("#FFB979"), (side*2.301, y, 2.589), (.041, .399, 3.139))
            if m.near:
                for z in (1.715, 2.59, 3.467):
                    m.box(BLACK, (side*2.311, y, z), (.064, .476, .093))
    m.box(IRON, (0, 0, 5.418), (4.877, 5.01, .247))
    m.box(BLACK, (0, 0, 5.624), (4.717, 4.806, .191))
    m.box(IRON, (0, -2.303, 2.661), (2.412, .211, 3.996))
    m.box(BLACK, (0, -2.406, 2.661), (2.213, .047, 3.801))
    flash = [(-.013, 4.28), (.813, 4.28), (.028, 3.006), (.779, 3.006),
             (-.721, 1.027), (-.176, 2.449), (-.842, 2.449), (-.013, 4.28)]
    m.rail(lamp(GOLD), [(x, -2.528, z) for x, z in flash], .084, sides=8)
    m.box(STEEL, (0, -.157, 5.907), (3.694, .269, .499))
    for x in (-1.354, 0, 1.354):
        m.disc(IRON, (x, -.157, 6.587), .088, 1.188, sides=10)
        m.disc(BONE, (x, -.157, 6.58), .131, .802, sides=10)
        if m.near:
            for i in range(5):
                m.disc(BONE, (x, -.157, 6.243+i*.149), .204, .053, sides=12)
        if m.fine:
            m.rail(BLACK, [(x, -.157, 7.076), (x, .923, 6.852), (x, 1.473, 5.729)], .043, .234)
            m.disc(ZINC, (x, 1.473, 5.823), .137, .188, sides=10)
