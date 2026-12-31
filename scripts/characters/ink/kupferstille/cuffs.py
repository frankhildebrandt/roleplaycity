"""Page three: eight endless cuffs and two pieces of jewellery that hang from a single point."""

from math import cos, pi, sin

from kupferstille.burin import BOLD, CONTOUR, FINE, HAIR, SPACE, loop
from kupferstille.parts import coil, crescent, feather, gear, gem, leaf, shell

PERIOD = 224
LEFT, BLEED = 16, 6


def endless(motif):
    """Draw three neighbouring repeats in the same order, so both joins show identical ink."""
    def paint(p):
        for turn in (-1, 0, 1):
            motif(p.at(LEFT+turn*PERIOD, 128))
        for a, b in ((-40, LEFT-BLEED), (LEFT+PERIOD+BLEED, SPACE+40)):
            p.solid(f"M{a} -10 L{b} -10 {b} {SPACE+10} {a} {SPACE+10}", 0)
    paint.__doc__ = motif.__doc__
    paint.__name__ = motif.__name__
    return paint


def rail(p, *lines):
    """Straight border lines, given as height and weight."""
    for y, weight in lines:
        p.line(f"M0 {y} L{PERIOD} {y}", weight)


@endless
def rope(p):
    """A laid rope between dotted edges."""
    for i in range(14):
        q = p.at(i*16, 0)
        q.shape("M-5 15 S-2 2 8 -4 20 -15 L27 -15 S24 -2 14 4 3 15", CONTOUR)
        q.ribs("M20 -13 S9 -4 -2 12", "M25 -12 S14 0 5 12", 4, 0, .75)
    for y in (-26, 26):
        p.points(f"M0 {y} L{PERIOD-7} {y}", 7)
    for i in range(7):
        for s in (p.at(i*32+16, 0), p.at(i*32+16, 0, 180)):
            s.cut("M-9 -32 Q0 -44 9 -32", FINE, .6, .6)
            s.dot(0, -45, CONTOUR)


@endless
def pearls(p):
    """Strings of pearls swing below a set row."""
    rail(p, (-44, CONTOUR), (-26, CONTOUR))
    for i in range(16):
        p.ring(i*14+7, -35, 4.2, FINE)
    for i in range(4):
        q = p.at(i*56, -26)
        q.beads("M0 3 S14 26 28 32 42 26 56 3", 2.7)
        q.beads("M8 3 S18 13 28 16 38 13 48 3", 1.9)
        q.shape("M-6 0 L6 0 0 9", FINE)
        gem(q.at(0, 20), 5, 11)
        q.cut("M28 36 L28 44", FINE, 1, 1)
        q.shape(loop("28 43 33 53 28 60 23 53"), FINE)
        q.dot(28, 53, FINE)


@endless
def vine(p):
    """A running scroll with leaves to both sides."""
    rail(p, (-48, FINE), (48, FINE))
    p.points(f"M0 -55 L{PERIOD-8} -55", 8)
    p.points(f"M0 55 L{PERIOD-8} 55", 8)
    for i in range(2):
        for q in (p.at(i*112, 0), p.at(i*112+112, 0, 180)):
            q.cut("M54 -6 S50 14 34 18", CONTOUR, 1, .9)
            coil(q.at(30, 2, 74), 16, 1.5)
            q.dot(30, 2, CONTOUR)
    for i in range(2):
        q = p.at(i*112, 0)
        q.line("M0 0 S12 -36 40 -36 56 0 72 36 100 36 112 0", CONTOUR)
        for x, y, a in ((14, -28, -40), (52, -20, 62), (34, -37, 12), (56, 0, 118),
                        (70, 28, 220), (108, 20, 120), (90, 37, 190), (112, 0, 60)):
            leaf(q.at(x, y, a), 17, 6, 0, FINE)


@endless
def arcade(p):
    """An open colonnade with a balustrade and a small lamp in each second arch."""
    rail(p, (-52, CONTOUR), (-46, FINE), (44, CONTOUR), (50, CONTOUR))
    for i in range(28):
        p.line(f"M{i*8+4} -46 L{i*8+4} -52", HAIR)
    for i in range(4):
        q = p.at(i*56, 0)
        for r, weight in ((20.5, CONTOUR), (27, FINE)):
            q.line([complex(28-r*cos(pi*k/24), -14-r*sin(pi*k/24)) for k in range(25)], weight)
        for k in range(7):
            q.at(28, -14, -72+k*24).line("M0 -21 L0 -26.500", HAIR)
        q.line("M7.500 -14 L7.500 -10 M48.500 -14 L48.500 -10", CONTOUR)
        q.shape("M-7 -10 L7 -10 5 -5 -5 -5", FINE)
        q.shape("M-4.500 -5 L4.500 -5 4.500 36 -4.500 36", CONTOUR)
        q.line("M1.500 -4 L1.500 35", HAIR)
        q.shape("M-8 36 L8 36 8 44 -8 44", FINE)
        for k in range(4):
            x = 14+k*9.4
            q.line(f"M{x} 44 S{x-2} 38 {x+1.500} 33 {x} 26", FINE)
        q.line("M8 25 L48 25", CONTOUR)
        if i % 2 == 0:
            q.line("M28 -34 L28 -18", HAIR)
            q.shape("M24 -18 L32 -18 34 -5 22 -5", FINE)
            q.disc(28, -11, 2)
        else:
            crescent(q.at(31, -8), 9, .5, FINE)


@endless
def train(p):
    """Meshing wheels, alternately large and small, on a riveted strip."""
    rail(p, (-50, CONTOUR), (50, CONTOUR))
    for i in range(16):
        for y in (-43, 43):
            p.dot(i*14+7, y, FINE)
    for i in range(2):
        gear(p.at(i*112+28, -2), 33, 18, 0, 6)
        q = p.at(i*112+84, 5)
        gear(q, 24, 13, 0, 4)


@endless
def swell(p):
    """Rolling breakers with engraved hollows and spray."""
    rail(p, (38, CONTOUR), (45, FINE))
    for i in range(4):
        q = p.at(i*56, 0)
        crest = ("M-22 38 S-10 34 0 12 20 -24 46 -24 56 -4 44 2 34 -4 36 -12 S28 -12 26 0 34 28 62 38")
        q.shape(crest, CONTOUR)
        q.ribs("M-14 34 S0 24 6 6 20 -18 38 -23", "M20 36 S16 22 20 4 28 -10 36 -14", 9, .06, .62, HAIR, (.7, .3))
        q.cut("M30 14 S36 28 52 33", FINE, .3, .3)
        for x, y, w in ((52, -26, FINE), (58, -18, CONTOUR), (48, -34, FINE), (60, -30, FINE)):
            q.dot(x, y, w)
    p.points(f"M0 53 L{PERIOD-7} 53", 7)


@endless
def fringe(p):
    """A row of small plumes under a braided edge."""
    for i in range(8):
        q = p.at(i*28, -44)
        q.line("M0 0 C7 -8 21 8 28 0", CONTOUR)
        q.line("M0 0 C7 8 21 -8 28 0", CONTOUR)
        q.dot(7, 0, FINE)
        q.dot(21, 0, FINE)
    rail(p, (-54, FINE), (-34, CONTOUR))
    for k, (n, w) in enumerate(((66, 8.5), (88, 10))):
        for i in range(4):
            feather(p.at(i*56+(28 if k == 0 else 0), -34, 180), n, w, (.6,), FINE if k == 0 else CONTOUR)
    for i in range(8):
        p.ring(i*28, -34, 3.4, FINE)


@endless
def lace(p):
    """Lozenges of bobbin lace with a scalloped lower edge."""
    rail(p, (-50, CONTOUR), (-43, FINE))
    for i in range(4):
        q = p.at(i*56+28, -8)
        q.shape("M0 -35 L28 0 0 35 -28 0", CONTOUR)
        q.shape("M0 -24 L19 0 0 24 -19 0", FINE)
        for a in range(0, 360, 45):
            r = q.at(0, 0, a)
            r.solid("M0 -3 Q-3.500 -10 0 -15 Q3.500 -10 0 -3")
        for y, x in ((-19, 21), (19, 21), (-19, -21), (19, -21)):
            q.dot(x, y, FINE)
        t = p.at(i*56, -8)
        t.ring(0, -26, 4, FINE)
        t.ring(0, 26, 4, FINE)
    for i in range(8):
        q = p.at(i*28, 32)
        q.line("M0 0 C2 23 26 23 28 0", CONTOUR)
        q.points("M7 1 C8 11 20 11 21 1", 4)
        q.dot(0, 5, CONTOUR)


def necklace(p):
    """Three chains for the neckline, gathered at a shell."""
    q = p.at(128, 84)
    for s in q.sides(0):
        s.beads("M12 58 S56 48 82 10 94 -38", 3.1)
        s.points("M10 46 S46 36 70 2 80 -38", 5)
        for i, r in enumerate(s.spread("M16 70 S68 60 96 16 106 -36", 14)):
            if i % 2:
                r.shape(loop("-5 0 -2 -2.400 2 -2.400 5 0 2 2.400 -2 2.400"), FINE)
            else:
                r.line("M-5 0 L5 0", CONTOUR)
        for x, y, n in ((36, 65, 14), (62, 49, 12), (83, 25, 10)):
            s.cut(f"M{x} {y+3} L{x} {y+n}", FINE, 1, 1)
            gem(s.at(x, y+n+8), 4, 8)
    shell(q.at(0, 72), 22)
    q.line("M0 76 L0 88", FINE)
    q.shape(loop("0 87 10 106 0 118 -10 106"))
    q.ribs("M9 102 S9 112 1 117", "M0 100 L-3 114", 5, 0, .7)
    q.dot(-3, 101, FINE)


def pendant(p):
    """A long drop earring: moon, lattice, bell and a fringe of chains."""
    q = p.at(128, 26)
    q.ring(0, 0, 6, CONTOUR)
    q.line("M0 7 L0 20", CONTOUR)
    q.ring(0, 44, 24, CONTOUR)
    crescent(q.at(4, 44), 19, .4)
    for a in range(0, 360, 30):
        q.at(0, 44, a).dot(0, -29, FINE)
    q.dot(8, 38, BOLD)
    q.dot(12, 48, FINE)
    q.shape("M-9 74 L9 74 28 104 -28 104")
    q.hatch("M-9 74 L9 74 28 104 -28 104", 52, 5)
    q.hatch("M-9 74 L9 74 28 104 -28 104", -52, 5)
    q.beads("M-28 109 L28 109", 3.2)
    for i in range(7):
        n = 34+(3-abs(i-3))*13
        x = -27+i*9
        q.points(f"M{x} 118 L{x} {118+n}", 5.500)
        q.shape(loop(f"{x} {118+n} {x+3.2} {126+n} {x} {131+n} {x-3.2} {126+n}"), FINE)


SHEET = [
    ("Kordelreif", 210, rope), ("Perlenreif", 220, pearls), ("Rankenreif", 230, vine), ("Säulenreif", 255, arcade),
    ("Räderreif", 230, train), ("Wogenreif", 215, swell), ("Federreif", 235, fringe), ("Spitzenreif", 220, lace),
    ("Muschelkette", 275, necklace), ("Mondgehänge", 205, pendant),
]
