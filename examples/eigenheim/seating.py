"""Seat surfaces are 47 cm high. The seat anchors are registered before the first placement."""

from math import cos, pi, sin

import greenware as gw

from finishes import BERRY, BLUE, BRASS, GOLD, HONEY, INK, LINEN, OAK, SAND, TIDE, WALNUT


def bolster(m, cloth, at, size, radius, turn=None):
    if m.fine:
        m.put(cloth, gw.bevel(gw.box(*size), radius, segments=3, at=at, turn=turn))
    else:
        m.box(cloth, at, size, turn=turn)


def sofa(m, villa):
    """The long sand-coloured sofa stands clear of the walls on a walnut plinth."""
    body, seat, trim = (SAND, LINEN, TIDE) if villa else (INK, BLUE, BERRY)
    bays, pitch = (3, .812) if villa else (2, .849)
    length = bays*pitch
    m.solid("sofa", (0, 0, .443), (length+.301, .912, .886))
    m.box(WALNUT, (0, .015, .068), (length+.108, .753, .136), .019)
    m.box(body, (0, 0, .224), (length+.295, .919, .19), .059)
    m.box(body, (0, .351, .579), (length+.272, .213, .52), .046)
    for i in range(bays):
        x = (i-(bays-1)/2)*pitch
        bolster(m, seat, (x, -.112, .395), (pitch-.012, .684, .152), .049)
        if m.near:
            bolster(m, seat, (x, .206, .704), (pitch-.018, .222, .502), .087, (-12, 0, 0))
            if m.fine and not villa:
                for offset in (-.193, .193):
                    m.disc(INK, (x+offset, .09, .722), .021, .04, "+y", 12)
    for side in (-1, 1):
        bolster(m, body, (side*(length/2+.088), -.112, .464), (.164, .681, .354), .053)
        if m.near:
            bolster(m, trim if side < 0 else GOLD, (side*(length/2-.157), -.046, .687), (.296, .199, .373),
                  .073, (-17, 15*side, 0))
        if m.fine and villa:
            m.box(OAK, (side*(length/2+.088), -.113, .651), (.145, .631, .022), .01)


def dining_chair(m):
    """A sculpted beech back bows around a woven reed seat."""
    m.solid("chair", (0, 0, .466), (.523, .532, .932))
    m.box(WALNUT, (0, -.012, .389), (.517, .492, .074), .023)
    m.box(HONEY, (0, -.026, .449), (.487, .459, .046), .018)
    for side in (-1, 1):
        for k in (-1, 1):
            m.box(WALNUT, (side*.207, k*.193, .185), (.05, .05, .37), .009, (k*7, -side*6, 0))
        m.box(WALNUT, (side*.199, .222, .645), (.043, .046, .502), .009, (-8, 0, 0))
    if m.near:
        n = m.sides(24)
        arc = [(i/n-.5)*1.69 for i in range(n+1)]
        m.rail(WALNUT, [(.35*sin(a), .28*cos(a), .898) for a in arc], .042, sides=14)
        for x in (-.034, .034):
            m.box(WALNUT, (x, .231, .668), (.033, .037, .426), .008, (-8, 0, 0))
        if m.fine:
            for side in (-1, 1):
                m.rail(OAK, [(.222*side, -.231, .468), (.222*side, .178, .468)], .008, sides=6)
    else:
        m.box(WALNUT, (0, .25, .835), (.501, .06, .144))


def dining_table(m):
    """Boat-shaped family table with two elliptical drums and a brass foot rail."""
    m.solid("table", (0, 0, .383), (2.79, 1.074, .766))
    n = (80, 36, 16)[m.lod]
    edge = (.018, .003, 0, .002, .013) if m.fine else (0, 0)
    forms = [[((1.463-d)*cos(2*pi*i/n), (.598-d)*sin(2*pi*i/n)) for i in range(n)] for d in edge]
    m.put(WALNUT, gw.loft(forms, .068, at=(0, 0, .698), crease_deg=56))
    for x in (-.753, .753):
        m.disc(INK, (x, 0, .349), .212, .698, sides=32)
        if m.near:
            m.disc(BRASS, (x, 0, .058), .242, .068, sides=32)
        if m.fine:
            for i in range(14):
                a = pi*i/7
                m.disc(OAK, (x+.207*cos(a), .207*sin(a), .395), .019, .603, sides=10)
