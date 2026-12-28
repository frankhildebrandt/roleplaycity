"""Fitted kitchen runs. The sink faces the side window and the oven is below the hob."""

from math import pi, sin, cos

from finishes import BRASS, CHALK, CLAY, FOG, GOLD, GREEN, INK, LINEN, OAK, ONYX, SAGE, WALNUT, ZINC, oak, stone


def sink(m):
    m.box(ZINC, (-.545, -.01, .925), (.743, .526, .018), .006)
    m.box(INK, (-.545, -.048, .938), (.617, .391, .008))
    if m.near:
        m.rail(BRASS, [(-.545, .235, .932), (-.545, .235, 1.275),
                       (-.545, -.031, 1.275), (-.545, -.031, 1.18)], .019, .083, 10)
        m.disc(FOG, (-.545, .073, .943), .04, .005, sides=14)
        if m.fine:
            for x in (-.68, -.41):
                m.disc(BRASS, (x, .21, .97), .027, .072, sides=12)
                m.box(GOLD, (x, .193, 1.015), (.061, .115, .018), .007)


def cooking(m):
    m.box(ONYX, (.49, -.014, .923), (.781, .602, .014), .006)
    m.box(ONYX, (.49, -.336, .485), (.776, .046, .708), .016)
    if m.near:
        for i in range(4):
            r = .105 if i in (0, 3) else .122
            at = (.49+.183*(2*(i % 2)-1), -.014+.143*(2*(i // 2)-1))
            m.disc(ZINC, (*at, .933), r, .006, sides=18)
            if m.fine:
                m.disc(INK, (*at, .939), r-.012, .006, sides=18)
        m.box("#485866", (.49, -.363, .425), (.663, .012, .409), .005)
        m.box(BRASS, (.49, -.395, .682), (.708, .072, .034), .012)
        for x in (.202, .292, .688, .778):
            m.disc(ZINC, (x, -.377, .774), .032, .036, "+y", 12)
        if m.fine:
            m.box(FOG, (.49, -.363, .771), (.115, .008, .041))
            for z in (.313, .403, .493):
                m.box(ZINC, (.49, -.37, z), (.535, .004, .011))


def kitchen(m, villa):
    paint, panel, rim = (INK, WALNUT, BRASS) if villa else (GREEN, SAGE, CHALK)
    m.solid("base", (-.397, 0, .46), (2.94, .7, .92))
    m.solid("pantry", (1.486, 0, 1.10), (.775, .7, 2.2))
    m.box(ONYX, (-.397, .01, .064), (2.81, .557, .128))
    m.box(paint, (-.397, .012, .484), (2.882, .645, .748), .018)
    board = m.box(OAK if not villa else LINEN, (-.397, 0, .887), (2.944, .734, .058), .014)
    m.top(board, stone if villa else oak)
    m.box(paint, (1.486, .011, 1.1), (.774, .668, 2.2), .023)
    for z, h in ((.394, .64), (1.45, 1.435)):
        m.box(FOG if not villa else WALNUT, (1.486, -.349, z), (.741, .052, h), .024)
        if m.near:
            m.box(BRASS, (1.215, -.401, z), (.033, .052, .57*h), .012)
    sink(m)
    cooking(m)
    if not m.near:
        return
    for i in range(4):
        x = -.852 + .472*(i-1.5)
        m.box(panel, (x, -.332, .483), (.452, .043, .71), .01)
        m.box(rim, (x, -.376, .74), (.142, .045, .023), .009)
        if m.fine and not villa:
            m.box(FOG, (x, -.359, .412), (.352, .011, .472))
    if not villa:
        m.box(CHALK, (.47, .12, 1.85), (.761, .425, .135), .022)
        m.box(GREEN, (.47, .221, 2.175), (.344, .221, .515))
        if m.fine:
            m.box(BRASS, (.47, -.11, 1.837), (.714, .035, .059))
            for i, colour in enumerate((GOLD, CLAY, SAGE)):
                m.box(colour, (1.417+i*.129, -.38, 1.724-i*.113), (.086, .01, .104), turn=(0, 17-11*i, 0))


def island(m):
    """Honed stone wraps the end grain. Timber ribs line the public face."""
    m.solid("island", (0, 0, .46), (2.801, 1.05, .92))
    m.box(ONYX, (0, 0, .06), (2.565, .846, .12))
    m.box(WALNUT, (0, .017, .492), (2.671, .936, .744))
    for side in (-1, 1):
        m.box(LINEN, (side*1.374, 0, .432), (.066, 1.067, .864), .013)
    m.top(m.box(LINEN, (0, 0, .892), (2.817, 1.091, .056), .012), stone)
    if m.near:
        for i in range(4):
            x = -.996+i*.664
            m.box(INK, (x, -.476, .485), (.648, .05, .704), .011)
            m.box(BRASS, (x, -.522, .751), (.254, .042, .027))
        for i in range(31 if m.fine else 15):
            x = -1.244+i*(.083 if m.fine else .177)
            m.box(OAK, (x, .508, .495), (.04, .046, .728))


def fruit(m):
    """Hand-thrown bowl of apples and pears on the island."""
    m.lathe(CLAY, (0, 0, 0), [(0, 0), (.115, 0), (.198, .042), (.223, .103),
                              (.21, .112), (.154, .045), (0, .027)], 22)
    for i in range(5):
        a = i*2*pi/5
        x, y = .112*sin(a), .112*cos(a)
        m.oval((SAGE, GOLD, GREEN, GOLD, CLAY)[i], (x, y, .115), (.064, .061, .074), sides=9)
        if m.fine:
            m.disc(WALNUT, (x, y, .195), .006, .027, sides=6)
    if m.near:
        m.oval(GOLD, (0, 0, .185), (.074, .063, .072), sides=10)
