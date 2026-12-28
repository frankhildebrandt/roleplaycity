"""A 2.64 m galley and a full-height fitted kitchen with a separate breakfast island."""

from functools import partial

from finishes import ASH, BLACK, BRASS, GLASS, INK, MILK, MINT, OAK, SLATE, TEAL, TIN, WALNUT, WHITE, timber

TOP = partial(timber, (203, 155, 110))
VENEER = partial(timber, (155, 89, 49), True)


def hob(m):
    """The recessed oven, induction zones and extractor share one 76 cm bay."""
    m.box(BLACK, (-.856, -.337, .526), (.744, .044, .661), .012)
    m.box(SLATE, (-.856, -.363, .449), (.638, .012, .392), .005)
    m.box(BLACK, (-.856, -.006, .925), (.734, .542, .01))
    if m.near:
        m.box(TIN, (-.856, -.395, .657), (.6, .052, .029), .008)
        for side in (-1, 1):
            m.disc(TIN, (-.856+side*.24, -.371, .774), .033, .027, "+y", 12)
            for x in (-1.032, -.68):
                m.disc(SLATE, (x, side*.127, .932), .098, .004, sides=18)
                if m.fine:
                    m.disc(BLACK, (x, side*.127, .935), .086, .004, sides=18)
        if m.fine:
            m.box(MINT, (-.856, -.365, .779), (.118, .012, .034))
            for x in (-.99, -.92):
                m.box(GLASS, (x, -.372, .443), (.023, .006, .29), turn=(0, 27, 0))


def sink(m):
    m.box(TIN, (.811, -.043, .926), (.783, .483, .012), .005)
    m.box(SLATE, (.811, -.043, .934), (.697, .392, .006))
    if m.near:
        m.rail(BRASS, [(.811, .241, .92), (.811, .241, 1.235), (.811, -.019, 1.235),
                       (.811, -.019, 1.161)], .021, .051, sides=10)
        m.disc(BRASS, (.811, .241, .94), .04, .044, sides=14)
    if m.fine:
        m.disc(TIN, (.811, .033, .939), .041, .005, sides=14)
        m.disc(BLACK, (.811, .033, .944), .03, .006, sides=14)
        for side in (-1, 1):
            m.disc(TIN, (.811+side*.152, .239, .958), .03, .076, sides=10)


def run(m, fitted):
    colour, edge = (TEAL, WALNUT) if fitted else (MINT, OAK)
    m.solid("worktop", (0, 0, .46), (2.64, .70, .92))
    m.box(INK, (0, .02, .064), (2.503, .566, .128))
    m.box(edge, (0, .011, .497), (2.581, .64, .738))
    stone = m.box(WHITE if fitted else ASH, (0, 0, .893), (2.64, .70, .054), .011)
    if not fitted:
        m.top(stone, TOP)
    hob(m)
    sink(m)
    if m.near:
        for i in range(3):
            y = .266+i*.236
            m.box(colour, (-.049, -.326, y), (.762, .034, .22), .008)
            m.box(BRASS, (-.049, -.357, y+.014), (.228, .028, .028), .007)
        for i in range(2):
            x = .573+i*.464
            m.box(colour, (x, -.326, .496), (.449, .034, .693), .01)
            m.box(BRASS, (x+(.158 if i == 0 else -.158), -.357, .645), (.027, .028, .184), .008)
    if fitted:
        tower(m)


def tower(m):
    m.solid("cold", (1.742, .014, 1.184), (.842, .674, 2.368))
    m.solid("upper", (0, .164, 1.991), (2.616, .362, .754))
    m.box(INK, (1.742, .014, 1.184), (.842, .674, 2.368))
    m.box(WALNUT, (0, .164, 1.991), (2.616, .362, .754))
    for z, h in ((.435, .746), (1.593, 1.516)):
        m.framed(SLATE, (1.742, -.34, z), (.816, .038, h), VENEER, (.758, h-.064))
        if m.near:
            m.box(BRASS, (1.453, -.383, z), (.021, .048, h*.44), .006)
    for i in range(4):
        x = -.978+.652*i
        m.framed(OAK, (x, -.032, 1.991), (.639, .03, .73), VENEER, (.602, .694))
    m.box(INK, (-.859, .052, 1.56), (.832, .584, .108), .014)
    if m.near:
        m.box(MILK, (.422, .023, 1.601), (1.596, .053, .026))
    if m.fine:
        for i in range(6):
            m.box(SLATE, (-.857, -.17+i*.061, 1.5), (.647, .038, .012))


def island(m):
    m.solid("block", (0, 0, .462), (2.36, 1.04, .924))
    m.box(INK, (0, .081, .084), (2.11, .691, .168))
    m.box(TEAL, (0, .079, .51), (2.188, .742, .684))
    m.box(WHITE, (0, 0, .888), (2.36, 1.04, .072), .019)
    for side in (-1, 1):
        m.box(WHITE, (side*1.137, 0, .426), (.075, 1.033, .852), .012)
    if m.near:
        for i in range(3):
            x = (i-1)*.719
            m.framed(INK, (x, .464, .51), (.704, .026, .66), VENEER, (.674, .63), both=True)
            m.box(BRASS, (x, .491, .735), (.208, .028, .032))
    if m.fine:
        for i in range(23):
            m.box(OAK if i % 2 else ASH, ((i-11)*.091, -.311, .507), (.042, .038, .672))
