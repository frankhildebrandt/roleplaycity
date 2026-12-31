"""Page one: calm portraits under invented headdresses, two masks, an eye and two hands."""

from kupferstille import faces
from kupferstille.burin import BOLD, CONTOUR, FINE, HAIR, loop
from kupferstille.parts import coil, crescent, feather, finger, gear, gem, moth, shell, wave


def tide(p):
    """Seen from the front: a crown of coral and shells, with the sea running down as hair."""
    q = p.at(128, 142, scale=.98)
    for s in q.sides(0):
        for i in range(5):
            x = 40+i*8
            s.cut(f"M{34-i*2} {-50-i*4} S{x+4} {-30+i*2} {x-3} {4+i*5} {x+5} {34+i*4} {x-4} {66+i*5} "
                  f"{x-12} {84+i*4}", CONTOUR if i in (0, 4) else FINE, .6, .15)
    faces.neck(q, (-14, 54), (14, 54), 38)
    faces.front(q, "closed")
    q.solid("M-44 -74 L44 -74 42 -50 Q0 -36 -42 -50", 0)
    for s in q.sides(0):
        for x, y, a, n in ((36, -57, 48, 34), (24, -62, 26, 46), (9, -64, 8, 52)):
            c = s.at(x, y, a)
            c.cut(f"M0 0 S2 {-n*.5} -1 {-n}", BOLD, 1, .5)
            for k, side in ((.3, 1), (.5, -1), (.7, 1)):
                c.cut(f"M0 {-n*k} S{side*5} {-n*k-6} {side*7} {-n*k-14}", CONTOUR, 1, .6)
                c.dot(side*7, -n*k-15, CONTOUR)
            c.dot(-1, -n-1, BOLD)
    q.beads("M-40 -51 Q0 -36 40 -51", 3.1)
    q.line("M-43 -57 Q0 -43 43 -57", FINE)
    shell(q.at(0, -51), 17)
    for s in q.sides(0):
        shell(s.at(27, -55, 24), 11)
        s.beads("M41 -46 L43 6", 2.3)
        gem(s.at(43, 13), 5, 9)


def beacon(p):
    """In profile, carrying the lamp room of a lighthouse. Its rays stay open skin between the lines."""
    q = p.at(116, 154, scale=1)
    for i in range(6):
        q.cut(f"M{22+i*3} {-42+i*3} S{46+i*5} {-20+i*6} {38+i*4} {20+i*6} {50+i*4} {60+i*3}",
              CONTOUR if i in (0, 5) else FINE, .8, .15)
    faces.neck(q, (-8, 62), (26, 36), 26)
    faces.profile(q, "closed")
    q.shape("M-24 -34 S-6 -42 14 -36 36 -16 L42 -22 S38 -50 26 -62 -6 -70 -24 -56 Z")
    q.ribs("M42 -24 S38 -50 26 -62", "M20 -30 S14 -44 8 -58", 8, 0, .75)
    q.points("M-20 -42 S0 -50 18 -44 32 -30", 5)
    t = q.at(2, -62, 9)
    t.shape("M-26 2 L-22 -8 22 -8 26 2")
    t.ribs("M-24 -3 L24 -3", "M-22 -8 L22 -8", 11, 0, 1, HAIR, (1, 1))
    t.shape("M-16 -8 L-16 -40 16 -40 16 -8")
    for x in (-8, 0, 8):
        t.line(f"M{x} -8 L{x} -40", FINE)
    t.line("M-16 -29 L16 -19 M-16 -19 L16 -29", HAIR)
    t.disc(0, -24, 5.5)
    t.shape("M-21 -40 L21 -40 S16 -54 0 -60 -16 -54 -21 -40")
    t.ribs("M20 -41 S15 -54 1 -59", "M-4 -41 L-1 -59", 7, 0, .8)
    t.line("M0 -60 L0 -68", CONTOUR)
    t.ring(0, -71, 2.6, FINE)
    for s, reach in ((t, 62), (t.at(flip=True), 40)):
        for a in (-24, -8, 8, 24):
            r = s.at(20, -24, a)
            r.cut(f"M4 0 L{reach-abs(a)*.7} 0", FINE, 1, .2)
        s.points("M32 -24 L58 -24" if reach > 50 else "M30 -24 L38 -24", 6)
    gem(q.at(25, 18), 4, 9)


def thistle(p):
    """Three-quarter view with thistle heads over a veil of points."""
    q = p.at(122, 146, scale=1.0)
    veil = "M40 -60 S70 -20 66 30 80 86 L20 90 S36 50 40 10"
    faces.neck(q, (-10, 60), (26, 40), 36)
    q.solid(veil, 0)
    q.stipple(veil, lambda x, y: .95 if x+y*.12 > 62 else .4, 4.6, FINE, 4)
    q.cut("M42 -60 S72 -20 68 30 82 86", CONTOUR, .8, .2)
    q.cut("M41 14 S38 46 30 84", FINE, .8, .2)
    faces.quarter(q, "down")
    q.solid("M-36 -70 L48 -70 46 -44 Q2 -58 -33 -46", 0)
    for x, y, a, n in ((-26, -54, -34, .8), (34, -56, 42, .86), (3, -60, 2, 1.15)):
        h = q.at(x, y, a, n)
        for i in range(13):
            f = (i-6)/6
            h.cut(f"M{f*8} -24 Q{f*14} -38 {f*23} {-54+abs(f)*13}", FINE, 1, .3)
        h.shape(loop("-13 -14 -11 -24 0 -27 11 -24 13 -14 9 -3 0 0 -9 -3"))
        for r in range(3):
            for k in range(-2+r%2, 3):
                h.cut(f"M{k*5-3-r%2*2.500} {-20+r*6} L{k*5-r%2*2.500} {-15+r*6} {k*5+3-r%2*2.500} {-20+r*6}", HAIR, 1, 1)
    for x, y, a, s in ((-12, -53, -64, 1), (17, -55, 66, 1), (-32, -46, -112, .8), (42, -46, 118, .9)):
        spiked(q.at(x, y, a, s))
    q.line("M-34 -46 Q4 -60 45 -44", CONTOUR)
    q.beads("M-32 -41 Q4 -54 43 -38", 2)


def spiked(p):
    """A cut thistle leaf with points along both sides."""
    p.shape("M0 0 L-5 -6 -3 -8 -9 -14 -4 -15 -8 -23 -3 -23 0 -34 3 -23 8 -23 4 -15 9 -14 3 -8 5 -6", FINE)
    p.cut("M0 -2 L0 -27", HAIR)


def reverie(p):
    """Eyes closed beneath a resting moth whose wings become the hair."""
    q = p.at(128, 170, scale=.92)
    faces.neck(q, (-13, 54), (13, 54), 22)
    faces.front(q, "closed")
    q.solid("M-60 -80 L60 -80 42 -46 Q0 -28 -42 -46", 0)
    moth(q.at(0, -82), 1.3)
    for s in q.sides(0):
        s.beads("M8 -39 Q24 -34 36 -44", 1.9)
        s.cut("M41 -40 S52 -6 46 24 56 60", CONTOUR, .6, .15)
        s.cut("M46 -42 S60 -10 54 20 65 52", FINE, .6, .15)
        s.cut("M51 -44 S68 -14 62 14 72 40", FINE, .6, .15)
    gem(q.at(0, -31), 4, 8)


def frigate(p):
    """A ship under sail rides on hair combed into waves."""
    q = p.at(108, 164, scale=1)
    faces.neck(q, (-8, 62), (26, 36), 18)
    faces.profile(q, "down")
    hair = "M-23 -40 S-34 -56 -20 -70 8 -84 38 -72 56 -40 48 -6 36 12 S30 -6 34 -22 8 -40 -23 -40"
    q.shape(hair)
    for i in range(6):
        d = i*5.4
        q.cut(f"M{-20+d*.5} {-46-d*.7} S{4+d*.2} {-54-d*.8} {30+d*.3} {-38-d*.9} {38+d*.4} {-4-d*.7}", FINE, .3, .4)
    for x, y in ((40, 22), (45, 36), (38, 48)):
        coil(q.at(x, y, 20), 8)
    s = q.at(6, -82, -5, 1.05)
    s.shape("M-32 -8 L-28 6 Q0 14 26 5 L34 -14 24 -9 Q-4 -4 -32 -8")
    s.ribs("M-29 2 Q0 9 27 1", "M-30 -7 Q-4 -3 29 -11", 12, 0, .55)
    s.line("M-32 -8 L-46 -16", FINE)
    for x, n in ((-16, 34), (2, 44), (19, 33)):
        s.line(f"M{x} -7 L{x} {-n-10}", CONTOUR)
        for k in range(2 if n < 40 else 3):
            y, w = -13-k*14, 10-k*2
            s.shape(f"M{x-w} {y} Q{x-w-5} {y-6} {x-w+1} {y-11} L{x+w-1} {y-11} Q{x+w-5} {y-6} {x+w} {y}", FINE)
            s.cut(f"M{x-w+3} {y-3} L{x+w-6} {y-3}", HAIR)
        s.solid(f"M{x} {-n-10} L{x+10} {-n-7} {x} {-n-4}")
    s.line("M-46 -16 L-16 -43 M-46 -16 L-16 -27", HAIR)
    wave(q.at(-28, -72), 74, 4)


def masque(p):
    """A half mask on its rod, with three plumes and hanging pearls."""
    q = p.at(128, 142)
    for x, a, n in ((30, 34, .95), (16, 13, 1.12), (0, -8, 1.02)):
        feather(q.at(x, -20, a), 88*n, 13)
    face = "M0 -20 S26 -34 58 -28 78 -42 S80 -10 62 8 36 26 18 14 6 2 0 6"
    for s in q.sides(0):
        s.shape(face)
        s.shape("M12 -7 S26 -18 50 -8 S38 8 24 6 12 -7", CONTOUR)
        s.cut("M10 -12 S28 -24 56 -11", FINE)
        s.ribs("M76 -34 S74 -8 60 7", "M56 -26 S58 -10 48 2", 8, 0, .7)
        s.points("M10 -21 S30 -29 58 -21", 5)
        s.beads("M70 0 S66 26 56 44", 2.4)
        gem(s.at(55, 50), 4, 8)
    q.solid("M-2 -22 L2 -22 2 6 -2 6", 0)
    gem(q.at(0, -13), 6, 10)
    q.line("M-62 6 L-84 84", BOLD)
    for t in (.2, .5, .8):
        q.ring(-62-22*t, 6+78*t, 2.6, FINE)
    q.ring(-85, 88, 4, CONTOUR)


def workings(p):
    """A cracked porcelain face. Behind the missing cheek a small movement keeps time."""
    q = p.at(128, 128, scale=1.42)
    faces.front(q, "closed")
    q.solid("M-39 -64 L39 -64 38 -58 -38 -58", 0)
    q.line("M-39.500 -56 S-34 -68 -20 -73 0 -75 20 -73 34 -68 39.500 -56", CONTOUR)
    q.points("M-31 -52 Q0 -64 31 -52", 5)
    hole = "M46 -30 L24 -34 14 -22 4 -24 8 -6 2 4 14 12 10 26 26 24 44 34 60 0"
    q.solid(hole, 0)
    q.clip("M37 -62 S42 -40 42 -16 39 8 33 30 20 49 L0 40 0 -62", lambda w: movement(w))
    q.line("M41 -31 L24 -34 14 -22 4 -24 8 -6 2 4 14 12 10 26 26 24 33 29", CONTOUR)
    q.line("M42 -28 S42 -20 42 -16 39 8 33 30", FINE)
    for d in ("M14 -22 L10 -40 16 -50 12 -64", "M10 26 L4 32 6 44", "M24 -34 L30 -46 28 -56", "M4 -24 L-4 -36 -2 -46"):
        q.cut(d, FINE, 1, .3)
    q.at(-22, 22).points("M-9 0 Q0 7 9 0", 4)


def movement(p):
    p.solid("M4 -40 L60 -40 60 40 0 40", 0)
    p.solid("M46 -30 L24 -34 14 -22 4 -24 8 -6 2 4 14 12 10 26 26 24 44 34 60 0", 255)
    gear(p.at(27, -10), 14, 12, 255)
    gear(p.at(17, 11), 8, 9, 255)
    gear(p.at(37, 16), 9, 10, 255)


def meridian(p):
    """The iris is a compass rose. Pearls hang from the lower lid."""
    q = p.at(128, 118)
    white = "M-92 8 Q-30 -62 46 -34 Q74 -22 96 6 Q40 50 -20 40 Q-62 34 -92 8"
    q.shape(white, BOLD)

    def iris(e):
        e.ring(4, -2, 38, CONTOUR)
        for i in range(32):
            r = e.at(4, -2, i*11.25)
            r.cut(f"M0 -37 L0 {-30 if i%4 else -26}", FINE, 1, .4)
        for i in range(8):
            r = e.at(4, -2, i*45, 1 if i%2 == 0 else .62)
            r.shape("M0 -34 L-5 -11 5 -11", FINE)
            r.solid("M0 -34 L5 -11 0 -11")
        e.disc(4, -2, 12)
        e.disc(0, -7, 3.4, 0)
    q.clip(white, iris)
    q.line("M-92 8 Q-30 -62 46 -34 Q74 -22 96 6", BOLD)
    for i, r in enumerate(q.spread("M-74 -14 Q-20 -60 46 -36 Q70 -26 88 -4", 13)):
        r.cut(f"M0 -2 Q-3 -12 {-6+i} {-20-(i%2)*5}", CONTOUR, 1, .2)
    q.cut("M-88 -14 Q-30 -88 54 -54 Q84 -40 98 -16", FINE)
    q.beads("M-62 32 Q-10 58 66 32", 2.8)
    for i, (x, y) in enumerate(((-44, 43), (-14, 50), (18, 50), (46, 43))):
        n = (12, 26, 26, 12)[i]
        q.points(f"M{x} {y} L{x} {y+n}", 5)
        gem(q.at(x, y+n+9), 4.5, 9)


HAND = ("M-20 76 S-24 48 -30 30 -38 8 -40 -8 -34 -14 -29 -6 -24 8 L-26 -26 S-28 -58 -22 -66 -14 -60 -13 -30 L-11 -8 "
        "S-10 -50 -7 -78 0 -86 6 -78 6 -46 5 -8 L9 -10 S14 -50 19 -66 27 -68 29 -58 24 -22 21 0 L24 2 "
        "S34 -22 40 -36 48 -38 49 -28 44 4 38 26 26 48 24 76")


def palmist(p):
    """An open left hand with a sun in the palm, bordered like an old chart."""
    q = p.at(122, 134, scale=1.22)
    q.shape(HAND)
    for x, y, a in ((-21, -36, -5), (0, -48, 0), (19, -38, 9), (38, -14, 20)):
        f = q.at(x, y, a)
        f.cut("M-6 0 Q0 3 6 0", FINE)
        f.cut("M-6 18 Q0 21 6 18", FINE)
        f.dot(0, -17, CONTOUR)
        f.cut("M-3 -9 Q0 -7 3 -9", HAIR)
    q.ring(4, 22, 10, CONTOUR)
    q.disc(4, 22, 3)
    for i in range(12):
        q.at(4, 22, i*30).cut("M0 -13 L0 -19" if i % 2 else "M0 -13 L0 -17", FINE, 1, .3)
    q.cut("M-22 8 S-6 4 14 6 30 0", FINE)
    q.cut("M-22 14 S-14 34 -10 58", FINE)
    q.line("M-23 62 Q2 68 25 62 M-22 68 Q2 74 24 68", FINE)
    q.beads("M-21 74 Q2 80 23 74", 1.9)
    q.ribs("M27 48 S24 60 24 72", "M10 48 L8 70", 5, 0, .5)


def cradle(p):
    """Two hands hold a figure of thread. A small moon hangs from its lowest loop."""
    q = p.at(128, 110)
    q.line("M-24 -46 Q0 -32 24 -46 M-17 -6 Q0 8 17 -6", FINE)
    q.cut("M-24 -46 L17 -6 M24 -46 L-17 -6", FINE, 1, 1)
    for s in q.sides(0):
        weaver(s)
    q.line("M0 1 L0 58", FINE)
    crescent(q.at(4, 80, -12), 21)
    for x, y, w in ((16, 70, BOLD), (24, 84, CONTOUR), (14, 95, CONTOUR)):
        q.dot(x, y, w)


def weaver(p):
    """A right hand from the side: long fingers fanned upwards, thumb and forefinger at the thread."""
    finger(p, "72 0 82 -28 78 -54 70 -72", 6.5, 4)
    finger(p, "64 -6 68 -38 58 -64 48 -80", 7, 4.2)
    finger(p, "54 -8 54 -40 42 -58 31 -68", 7, 4.4)
    palm = "M104 74 S92 48 86 22 80 -6 66 -16 48 -14 40 -2 42 14 50 26 62 40 70 62 80 88"
    p.solid(palm, 0)
    p.line(palm, CONTOUR)
    finger(p, "50 -2 46 -24 34 -38 22 -46", 6.8, 4.2)
    finger(p, "54 20 42 10 30 -2 16 -7", 7.5, 4.6)
    p.solid("M46 -6 L58 -4 62 18 52 22 48 8", 0)
    p.cut("M48 -8 S56 0 56 12", FINE, .3, .4)
    p.ribs("M87 26 S93 48 102 68", "M62 32 S72 56 84 78", 8, 0, .55)
    p.line("M76 74 L97 58 M81 83 L102 67", FINE)


SHEET = [
    ("Gezeitenkönigin", 230, tide), ("Laternenfrau", 230, beacon), ("Distelbraut", 225, thistle),
    ("Falterschlaf", 215, reverie), ("Segelhaar", 235, frigate), ("Lagunenmaske", 180, masque),
    ("Bruchstunde", 190, workings), ("Kompassblick", 165, meridian), ("Sonnenhand", 160, palmist),
    ("Fadenspiel", 175, cradle),
]
