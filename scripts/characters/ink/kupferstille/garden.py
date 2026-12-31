"""Page five: engraved plants and animals, the night sky and small pieces for the gaps."""

from math import cos, pi, sin, tau

from kupferstille.burin import BOLD, CONTOUR, FINE, HAIR, loop
from kupferstille.parts import coil, crescent, gem, leaf


def poppies(p):
    """Three dry seed heads. One has tipped and lets its seed fall."""
    q = p.at(128, 128)
    for d in ("M-6 104 S-2 50 -8 -34", "M0 104 S14 60 40 -2", "M-10 104 S-20 64 -44 24 -60 10 -62 28"):
        q.cut(d, CONTOUR, 1, .8)

    def pod(s, k):
        s = s.at(scale=k)
        body = loop("0 0 -14 -6 -21 -22 -15 -38 0 -42 15 -38 21 -22 14 -6")
        s.shape(body)
        for x in (-12, -5, 3, 10):
            s.cut(f"M{x*.3} -2 S{x*1.3} -20 {x*.8} -40", FINE, .5, .5)
        s.ribs("M20 -28 S20 -14 10 -4", "M8 -30 S9 -14 4 -4", 7, 0, .8)
        s.shape("M-20 -41 L-16 -49 -8 -46 0 -52 8 -46 16 -49 20 -41 0 -37", CONTOUR)
        for x in (-10, 0, 10):
            s.line(f"M0 -39 L{x} -46", HAIR)
        s.shape("M-6 1 Q0 -4 6 1 Q0 5 -6 1", FINE)
    pod(q.at(-8, -34, -3), 1.25)
    pod(q.at(40, -2, 22), 1)
    pod(q.at(-62, 27, 186), .86)
    for i, (x, y) in enumerate(((-64, 74), (-58, 82), (-68, 86), (-62, 94), (-72, 98), (-54, 98), (-66, 108))):
        q.dot(x, y, CONTOUR if i % 2 else FINE)
    for x, y, a, n in ((-7, 62, -62, 48), (6, 80, 66, 56)):
        s = q.at(x, y, a)
        s.shape(f"M0 0 L-7 -10 -4 -14 -12 -24 -6 -26 -10 -36 0 {-n} 9 -34 5 -28 12 -20 4 -15 6 -8", FINE)
        s.cut(f"M0 0 L0 {-n*.85}", FINE, 1, .3)


def rosehips(p):
    """A thorny branch heavy with hips."""
    q = p.at(128, 128)
    stem = "M-92 -76 S-50 -70 -18 -34 26 22 80 44"
    q.cut(stem, BOLD, 1, .4)
    for i, s in enumerate(q.spread(stem, 9, False)):
        s.solid("M-3 -1 L3 -1 6 -9" if i % 2 else "M-3 1 L3 1 6 9")
    for a, b, c in ((-52, -62, "M-52 -62 S-40 -84 -20 -88"), (-30, -46, "M-30 -46 S-50 -30 -54 -10"),
                    (4, -8, "M4 -8 S30 -24 42 -44"), (20, 10, "M20 10 S10 34 -6 48"), (58, 36, "M58 36 S66 54 62 70")):
        q.cut(c, CONTOUR, 1, .7)

    def hip(s, k=1.0):
        s = s.at(scale=k)
        s.shape(loop("0 0 -12 6 -15 20 -8 34 0 37 8 34 15 20 12 6"))
        s.ribs("M14 14 S13 28 5 36", "M3 12 S4 24 0 34", 7, 0, .85)
        s.cut("M-8 11 S-11 18 -8 26", FINE)
        for t in (-34, -12, 12, 34):
            s.at(0, 35, t).cut("M0 0 L0 12", CONTOUR, 1, .2)
    hip(q.at(-20, -88, -66), 1.05)
    hip(q.at(-54, -11, 6), 1.15)
    hip(q.at(42, -44, -160), 1.1)
    hip(q.at(-6, 47, 14), 1.2)
    hip(q.at(62, 69, -8), .9)
    for x, y, a, n in ((-74, -74, -28, 38), (-80, -76, 200, 34), (-14, -30, 148, 0), (44, 28, 24, 44), (76, 43, 96, 32), (34, 20, 196, 38)):
        if n:
            s = q.at(x, y, a)
            leaf(s, n, n*.42, 4)


def umbel(p):
    """Angelica: rays, small umbels and a folded sheath."""
    q = p.at(128, 118)
    q.line("M-3 6 S-6 60 -2 116 M3 6 S4 60 5 116", CONTOUR)
    q.ribs("M3.500 16 L5 112", "M-3 16 L-3 112", 18, 0, .7)
    for i in range(11):
        a = (-82+i*16.4)
        n = 74+10*cos(a*pi/90)
        s = q.at(0, 4, a)
        s.cut(f"M0 0 Q{-a*.06} {-n*.5} 0 {-n}", FINE, 1, .7)
        for k in range(7):
            t = s.at(0, -n, -72+k*24)
            t.cut("M0 0 L0 -14", HAIR, 1, .7)
            t.ring(0, -16, 2.2, FINE)
    q.disc(0, 5, 5)
    for s, y in ((q, 58), (q.at(flip=True), 78)):
        s.shape(f"M2 {y+14} S14 {y+6} 18 {y-14} 10 {y-10} 2 {y-6}", CONTOUR)
        s.cut(f"M15 {y-10} S34 {y-26} 56 {y-24}", CONTOUR, 1, .4)
        for x, d, a in ((30, -22, -16), (36, -20, 128), (46, -25, 4), (55, -24, 74)):
            leaf(s.at(x, y+d, a), 25, 9, 2, FINE)


def artichoke(p):
    """Overlapping scales, each with its own small shadow."""
    q = p.at(128, 132)
    q.line("M-7 52 L-9 104 M7 52 L9 104", CONTOUR)
    q.ribs("M7 58 L9 102", "M-4 58 L-5 102", 9, 0, .8)
    for s in q.sides(0):
        leaf(s.at(9, 88, 74), 62, 14, 5)
    for row, (y, half, count, size) in enumerate(((-34, 16, 3, 34), (-22, 34, 4, 38), (-6, 46, 5, 40), (12, 53, 6, 40),
                                                  (30, 50, 5, 38), (46, 38, 4, 34), (58, 22, 3, 26))):
        for i in range(count):
            u = 2*i/(count-1)-1
            s = q.at(u*half, y+abs(u)**2*(-6 if row < 3 else -10), u*(34 if row < 4 else 48))
            w = 13
            s.shape(f"M{-w*.6} 8 S{-w} -8 {-w*.8} {-size*.55} 0 {-size} {w*.8} {-size*.55} {w} -8 {w*.6} 8", CONTOUR)
            s.ribs(f"M{w*.75} {-size*.5} S{w*.95} -10 {w*.6} 5", f"M1 {-size*.6} L1 4", 5, 0, .75)
            s.dot(0, -size-3, FINE)


def hare(p):
    """A leaping hare, stretched long, over a few grasses."""
    q = p.at(128, 122, -6)
    q.shape("M-62 26 S-82 44 -104 52 -110 58 -100 60 -74 52 -46 36", CONTOUR)
    q.shape("M42 14 S66 36 88 40 104 42 104 48 92 52 62 46 34 28", CONTOUR)
    body = ("M74 -34 S62 -36 52 -26 30 -18 4 -26 -34 -30 -60 -12 -72 18 -58 34 -34 34 -14 26 14 26 34 24 56 18 62 4 70 -6 "
            "S84 -4 92 -10 96 -20 90 -28 74 -34")
    q.shape(body)
    q.shape("M-60 20 S-50 40 -70 62 -92 74 -98 82 -88 86 -58 74 -30 44 -26 28", CONTOUR)
    q.shape("M50 8 S72 18 94 20 110 20 110 26 98 31 70 30 46 22", CONTOUR)
    for d in ("M74 -34 S56 -52 28 -62 18 -60 26 -50 48 -34 66 -28", "M80 -34 S70 -58 46 -74 36 -74 42 -64 58 -46 70 -31"):
        q.shape(d, CONTOUR)
    q.cut("M34 -57 S52 -46 64 -34", FINE)
    q.cut("M50 -68 S66 -52 73 -38", FINE)
    q.disc(80, -21, 2.6)
    q.cut("M76 -25 Q80 -28 85 -24", HAIR)
    q.shape("M-62 -8 S-74 -20 -80 -12 -76 0 -66 2", CONTOUR)
    for x, y, a in ((-46, -14, 24), (-34, -20, 14), (-20, -22, 6), (-6, -21, 0), (8, -18, -4), (22, -14, -8), (-50, 2, 34), (-36, -4, 22),
                    (-22, -8, 12), (-8, -8, 4), (6, -5, 0), (20, 0, -6), (34, -8, -12), (-44, 18, 30), (-26, 10, 16), (-10, 8, 6), (6, 10, 0),
                    (46, -8, -20), (38, 6, -14)):
        q.at(x, y, a).cut("M-6 0 Q0 -2 7 1", FINE, .5, .2)
    q.ribs("M-14 26 S14 26 34 24", "M-14 10 S14 12 34 10", 9, 0, .5)
    for y in (-13, -9):
        q.cut(f"M91 {y-4} Q104 {y-9} 114 {y-3}", HAIR, 1, .2)
    for x, a, n in ((-34, -20, 26), (-24, -4, 34), (-14, 12, 26), (32, -14, 24), (42, 6, 30)):
        q.at(x, 100, a+6).cut(f"M0 0 Q{a*.3} {-n*.6} {a*.8} {-n}", FINE, 1, .2)


def snail(p):
    """A snail carries a banded house up a stem."""
    q = p.at(128, 112, -14)
    foot = "M-96 58 S-60 52 -30 58 30 64 78 58 S96 44 88 26 82 4 74 2 60 10 62 26 48 40 20 40 -40 38 -96 58"
    q.shape(foot)
    q.ribs("M-80 56 S-30 58 30 62 74 58", "M-80 44 S-30 42 30 44 74 40", 22, 0, .5)
    for x, a in ((76, 4), (84, 26)):
        s = q.at(x, 4, a)
        s.cut("M0 0 Q3 -12 0 -26", CONTOUR, 1, .8)
        s.disc(0, -28, 3)
    q.cut("M88 34 L100 32 M86 40 L98 42", FINE, 1, .5)
    q.disc(-8, 0, 52, 0)
    n = 160

    def whorl(t, k=1.0):
        a = .9+tau*2.6*t
        r = 54*(1-t)**1.15+3
        return complex(-8-8*t, 2*t)+r*k*complex(cos(a), sin(a))
    q.line([whorl(i/n) for i in range(n+1)], CONTOUR)
    for i in range(64):
        t = i/76
        a, b = whorl(t), whorl(min(1, t+1/2.6))
        q.cut([a+(b-a)*.08, a+(b-a)*(.62 if i % 2 else .4)], HAIR, 1, .3)
    q.points([whorl(i/n*.62)*1+(whorl(min(1, i/n*.62+1/2.6))-whorl(i/n*.62))*.78 for i in range(n+1)], 5)
    q.cut("M-110 66 S-20 72 100 66", BOLD, .3, .3)
    leaf(q.at(-70, 68, 208), 32, 10, 3)
    leaf(q.at(40, 70, 150), 30, 10, 3)


def ladder(p):
    """A rope ladder leads up to a resting moon."""
    q = p.at(136, 82)
    crescent(q.at(8, 0, -24), 56, .42)
    q.points("M8 -40 S26 -14 16 24", 6)
    q.line("M-24 44 S-20 90 -30 150 M-6 50 S0 96 -8 154", CONTOUR)
    for i in range(9):
        t = i/9
        x = -23-6*t*t+3*sin(t*3)
        y = 56+t*94
        q.line(f"M{x-1} {y} L{x+20} {y+2}", FINE)
    for x, y, r in ((34, -18, 9), (52, 18, 6), (26, 40, 5), (62, -34, 5)):
        star(q.at(x, y), r)
    for x, y in ((44, -44), (40, 2), (58, 44), (30, 66), (-56, 60), (-50, 96)):
        q.dot(x, y, CONTOUR)
    for y, a, b in ((152, -76, 34), (158, -52, 56), (164, -66, 16)):
        q.cut(f"M{a} {y} S{(a+b)/2} {y-3} {b} {y+1}", FINE, .2, .2)


def star(p, r):
    """Four long and four short rays, half of each filled."""
    for a in range(0, 360, 90):
        s = p.at(0, 0, a)
        s.solid(f"M0 {-r*1.3} L{r*.26} {-r*.26} 0 0")
        s.line(f"M0 {-r*1.3} L{-r*.26} {-r*.26} 0 0", HAIR)
        s.at(0, 0, 45).cut(f"M0 {-r*.35} L0 {-r*.75}", HAIR, 1, .3)


def chart(p):
    """A round star chart with invented constellations of the island."""
    q = p.at(128, 128)
    q.ring(0, 0, 108, CONTOUR)
    q.ring(0, 0, 97, FINE, None)
    for i in range(72):
        q.at(0, 0, i*5).line(f"M0 -97 L0 {-104 if i%6 else -108}", HAIR)
    for r in (34, 66):
        q.points([complex(r*cos(a*pi/90), r*sin(a*pi/90)) for a in range(181)], 6.5, HAIR)
    for a in range(0, 180, 45):
        q.at(0, 0, a).line("M0 -95 L0 95", HAIR)
    figures = (((-70, -26), (-48, -44), (-24, -36), (-12, -58), (14, -66), (-24, -36), (-34, -10)),
               ((24, -30), (46, -46), (70, -30), (62, -4), (36, -6), (24, -30)),
               ((-62, 22), (-40, 30), (-22, 20), (-6, 36), (-20, 58), (-46, 62), (-40, 30)),
               ((20, 24), (38, 16), (58, 28), (44, 50), (20, 24), (10, 66), (44, 50)))
    for nodes in figures:
        q.line([complex(*z) for z in nodes], FINE)
        for i, (x, y) in enumerate(dict.fromkeys(nodes)):
            q.disc(x, y, 4.4, 0)
            if i == 1:
                star(q.at(x, y), 8)
            else:
                q.ring(x, y, 2.6, FINE)
    for i in range(26):
        a, r = i*2.4, 18+i*2.9
        q.dot(r*cos(a), r*sin(a), FINE if i % 3 else CONTOUR)


def comet(p):
    """A comet drags its tail in long broken cuts."""
    q = p.at(178, 70, 0)
    t = q.at(0, 0, 136)
    for i in range(13):
        f = (i-6)/6
        n = 186-abs(f)*76-(i % 3)*14
        t.cut(f"M{14-abs(f)*6} {f*15} S{n*.5} {f*26+4} {n} {f*40-10}", FINE if i % 2 else CONTOUR, 1, .1)
    for i in range(12):
        a, d = (i*37 % 24)-12, 70+i*10
        t.at(0, 0, a).dot(d, 0, FINE)
    q.ring(0, 0, 21, CONTOUR)
    q.ribs([complex(20*cos(a*pi/90), 20*sin(a*pi/90)) for a in range(-20, 61)],
           [complex(8*cos(a*pi/90), 8*sin(a*pi/90)) for a in range(-20, 61)], 13, 0, .8)
    for i in range(9):
        q.at(0, 0, -80+i*22).cut("M0 -27 L0 -36", FINE, 1, .3)


def scatter(p):
    """Sparks, rings and points to close the gaps of a sleeve."""
    q = p.at(128, 128)
    for x, y, r in ((-52, -58, 26), (34, -20, 34), (-30, 44, 22), (58, 62, 18)):
        star(q.at(x, y), r)
    for x, y, r in ((4, -74, 8), (-74, 2, 7), (16, 82, 9), (84, 16, 6)):
        q.ring(x, y, r, CONTOUR)
        q.dot(x, y, FINE)
    for path in ("M-76 -18 S-84 -40 -80 -64", "M64 -60 S86 -44 88 -14", "M-64 74 S-34 92 -4 86", "M-10 -40 S-24 -10 -4 20"):
        q.points(path, 8, CONTOUR)
    for x, y in ((66, -78), (-14, -96), (96, 44), (-88, 44), (40, 34), (-56, 14)):
        q.dot(x, y, 2.8)


SHEET = [
    ("Mohnkapseln", 195, poppies), ("Hagebutten", 195, rosehips), ("Engelwurz", 215, umbel),
    ("Artischocke", 175, artichoke), ("Hasensprung", 190, hare), ("Schneckenhaus", 170, snail),
    ("Mondleiter", 190, ladder), ("Sternkarte", 215, chart), ("Kometenschweif", 175, comet),
    ("Funkenstreu", 110, scatter),
]
