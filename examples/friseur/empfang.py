"""Front-of-house joinery and buttoned upholstery."""

from functools import partial
from math import cos, pi, sin

from examples.friseur.polster import pad

from material import BRASS, BRONZE, CREAM, DEEP, GOLD, INK, LINEN, OAK, TEAL, TIDE, WALNUT, veneer
from schrift import label


def fluting(m):
    """Continue the walnut battens around the two curved counter ends."""
    for side in (-1, 1):
        for i in range(14):
            angle = i*pi/13
            x, y = side*(1.042+.394*sin(angle)), -.394*cos(angle)
            m.disc(OAK if i % 2 else BRONZE, (x, y, .546), .024, .706, sides=10)
        for i in range(5):
            m.disc(OAK, (side*(.699+i*.071), -.397, .546), .021, .706, sides=8)
    for x in (-.687, 0, .687):
        for h in (.33, .587, .844):
            m.panel(veneer, (x, .401, h), .659, .228, (0, 0, 180))
            m.box(BRASS, (x, .431, h+.036), (.218, .057, .025), .008)


def empfang(m):
    """Racetrack counter, with an ivory writing surface at 1.04 m."""
    m.solid("tresen", (0, 0, .52), (2.813, .851, 1.04))
    if not m.near:
        m.box(WALNUT, (0, 0, .478), (2.859, .812, .956))
        m.box(CREAM, (0, 0, .998), (2.996, .923, .084))
        return
    m.slab(INK, (0, 0, .068), (2.735, .698, .136), .331)
    m.slab(WALNUT, (0, 0, .542), (2.874, .792, .837), .388)
    for z in (.164, .917):
        m.slab(BRASS, (0, 0, z), (2.928, .858, .058), .416)
    m.slab(CREAM, (0, 0, 1), (3.012, .941, .08), .452)
    m.slab(BRONZE, (0, 0, .956), (2.989, .913, .023), .446)
    m.box(DEEP, (0, -.401, .544), (1.281, .11, .691), .043)
    m.panel(partial(label, "EMPFANG"), (0, -.459, .539), 1.145, .255)
    if m.fine:
        fluting(m)
        for z in (.328, .758):
            m.box(BRASS, (0, -.459, z), (.783, .012, .019))
            m.box(GOLD, (0, -.468, z), (.059, .012, .059), turn=(0, 45, 0))


def wartebank(m):
    """Three separate cushions, each 0.79 m wide. Seat height matches the cutting chairs."""
    m.solid("bank", (0, .024, .533), (2.622, .769, 1.066))
    m.box(WALNUT, (0, .031, .255), (2.58, .679, .186), .032)
    m.box(DEEP, (0, .276, .687), (2.591, .211, .796), .054, (-6, 0, 0))
    if not m.near:
        m.box(TEAL, (0, -.044, .395), (2.471, .574, .13))
        m.box(INK, (0, .04, .094), (2.395, .578, .188))
        return
    m.box(BRASS, (0, -.313, .313), (2.511, .034, .032))
    for side in (-1, 1):
        x = side*1.245
        for y in (-.237, .274):
            m.disc(BRASS, (x*.931, y, .091), .049, .182, sides=12)
        m.box(WALNUT, (x, .007, .483), (.114, .669, .347), .037)
        pad(m, DEEP, (x, -.014, .631), (.141, .658, .072), .061)
        m.box(GOLD, (x, -.328, .487), (.053, .02, .167), .007)
    for centre in (-.79, 0, .79):
        pad(m, TEAL, (centre, -.064, .334), (.773, .587, .126), .089)
        if m.fine:
            m.slab(LINEN, (centre, -.064, .381), (.777, .59, .009), .09)
            for i in range(-2, 3):
                x = centre+i*.156
                pad(m, TEAL if i % 2 else TIDE, (x, .207, .758), (.154, .619, .114), .074, (-6, 0, 0))
                m.disc(BRASS, (x, .092, .734), .015, .019, "+y", 8)
        else:
            m.box(TEAL, (centre, .152, .75), (.771, .136, .593), turn=(-6, 0, 0))


def couchtisch(m):
    m.solid("platte", (0, 0, .242), (.839, .839, .484))
    if m.near:
        m.lathe(TEAL, (0, 0, 0), [(.297, 0), (.314, .022), (.232, .064), (.085, .083),
                                 (.048, .248), (.071, .37), (.301, .424)], sides=24 if m.fine else 20)
        m.disc(BRASS, (0, 0, .414), .439, .031, sides=40 if m.fine else 32)
        if m.fine:
            m.disc(GOLD, (0, 0, .077), .137, .019)
            m.lathe(GOLD, (0, 0, .47), [(.444, .004), (.444, .01), (.438, .014),
                                        (.421, .014), (.418, .01)], sides=40)
        top = m.disc(WALNUT, (0, 0, .454), .442, .058 if m.fine else .06, sides=40 if m.fine else 36)
        m.top(top, veneer)
        return
    m.disc(TEAL, (0, 0, .216), .116, .432, sides=24)
    m.disc(WALNUT, (0, 0, .453), .442, .058, sides=36)
