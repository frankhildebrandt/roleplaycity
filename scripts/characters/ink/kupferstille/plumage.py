"""Page two: feathers, birds and insects, drawn like plates from a field guide."""

from math import cos, pi, sin

from kupferstille.burin import BOLD, CONTOUR, FINE, HAIR, loop
from kupferstille.parts import coil, feather, gem, leaf, quill, wing


def nib(p):
    """A cut quill writes one long flourish."""
    feather(p.at(104, 150, 24), 132, 23, (.3, .5, .72))
    q = p.at(104, 150, 24)
    q.shape("M-2.500 -6 L-3 30 0 46 3 30 2.500 -6", CONTOUR)
    q.line("M0 30 L0 44", HAIR)
    q.line("M-3 14 L3 14 M-3 20 L3 20", FINE)
    p.cut("M85 192 S70 214 52 204 58 186 78 196 120 216 150 200 178 176 196 188 186 206 170 200", CONTOUR, .5, .2)
    p.cut("M78 198 S110 226 150 214 192 214 214 204", FINE, .3, .1)
    for x, y, w in ((62, 226, 4.2), (76, 232, 2.6), (90, 228, 1.8)):
        p.dot(x, y, w)


def barnowl(p):
    """Heart-shaped face, wings raised around it."""
    q = p.at(128, 124)
    for i in range(5):
        quill(q.at(0, 34, 180+(i-2)*13), 62-abs(i-2)*4, 7)
    for s in q.sides(0):
        wing(s.at(24, -4, -34), 98, 9, 84)
        s.cut("M30 -14 S20 -24 8 -16", CONTOUR, .6, .6)
    body = loop("-24 -12 -28 16 -18 46 0 58 18 46 28 16 24 -12 0 -20")
    q.shape(body)
    q.stipple(body, lambda x, y: .15+.7*abs(x)/28, 4.6, FINE, 8)
    face = "M0 -46 S14 -58 28 -48 30 -26 18 -6 0 8 -18 -6 -30 -26 -28 -48 -14 -58 0 -46"
    q.shape(face, BOLD)
    for s in q.sides(0):
        s.disc(12, -28, 6)
        s.disc(10, -30, 1.8, 0)
        for k in range(9):
            s.at(12, -28, -50+k*26).cut("M0 -9 L0 -14", HAIR, 1, .3)
        s.cut("M2 -42 S5 -30 3 -18", FINE)
    q.shape("M0 -22 L4 -16 0 -7 -4 -16", FINE)
    q.ribs("M20 -8 Q0 14 -20 -8", "M10 -10 Q0 4 -10 -10", 9, 0, .45)
    for s in q.sides(0):
        for k in (-1, 0, 1):
            s.at(11, 56, k*22).cut("M0 -3 S3 5 0 11", CONTOUR, 1, .4)


def bundle(p):
    """Three plumes held by a wound cord with loose, beaded ends."""
    q = p.at(128, 162)
    for a, n, w in ((-34, 118, 14), (32, 122, 14), (-2, 150, 17)):
        feather(q.at(0, 0, a), n, w, (.38, .66))
    for i in range(6):
        q.line(f"M{-9+abs(i-2.5)*.5} {-12+i*5} Q0 {-8+i*5} {9-abs(i-2.5)*.5} {-13+i*5}", CONTOUR)
    for s, n in ((q, 50), (q.at(flip=True), 38)):
        s.cut(f"M4 14 S16 26 12 {n-6}", FINE, 1, .8)
        for k in range(3):
            s.ring(12.5-k*.6, n+k*7, 2.7, FINE)
        gem(s.at(11, n+27), 3.6, 7)
    q.cut("M0 14 L-1 30", CONTOUR, 1, .4)


def needlebird(p):
    """A hummingbird whose bill is a needle. The thread leads out of the plate."""
    q = p.at(138, 116, scale=1.06)
    wing(q.at(12, -8, -62), 78, 7, 62)
    for i in range(4):
        quill(q.at(22, 38, 146+i*11), 52-i*3, 5.5)
    body = "M-34 -34 S-26 -46 -12 -42 6 -22 22 6 34 34 28 46 4 34 -14 14 -22 -10 -34 -26 -34 -34"
    q.shape(body)
    q.clip(body, lambda b: [b.at(-22+i*7, -18+j*8+i*5, 35).cut("M-4 0 Q0 5 4 0", HAIR, 1, 1)
                            for i in range(9) for j in range(-2, 6)])
    q.solid("M-32 -33 S-26 -44 -14 -40 -10 -30 -16 -24 -28 -22 -32 -33", 0)
    q.disc(-23, -34, 3.2)
    q.cut("M-16 -22 S-6 -20 0 -14", FINE)
    q.line("M-34 -31 L-98 -14", CONTOUR)
    q.ring(-92, -15.500, 2.2, HAIR)
    q.cut("M-93 -15 S-104 10 -82 26 -52 22 -58 40 -84 48 -78 70 -40 84 -10 72 22 82 44 98", FINE, .8, .2)
    wing(q.at(-2, -18, -26), 86, 8, 72)


def migration(p):
    """Nine birds on a rising curve, reduced to a few swelling cuts."""
    spots = [(38, 198, .72), (74, 172, .86), (58, 128, .74), (112, 150, 1), (104, 98, .86), (152, 114, 1.12),
             (148, 58, .8), (196, 76, .95), (208, 34, .66)]
    for i, (x, y, k) in enumerate(spots):
        q = p.at(x, y, -16+i%3*8, k)
        q.cut("M0 2 S-7 -10 -16 -13 -28 -6", BOLD, .9, .15)
        q.cut("M0 2 S4 -13 14 -19 29 -17", BOLD, .9, .15)
        q.solid("M-9 5 S0 -2 9 0 L14 1 8 4 S0 8 -9 5")
        if k > .8:
            q.cut("M-9 -7 L-17 -4 M7 -8 L18 -10", HAIR, 1, .3)
    p.points("M22 226 S96 208 146 168 206 124 230 92", 9)


def heron(p):
    """One leg drawn up, among reeds and three water lines."""
    q = p.at(126, 128)
    for x, n, a in ((-52, 128, -5), (-62, 100, -10), (54, 116, 6), (64, 84, 13)):
        r = q.at(x, 96, a)
        r.cut(f"M0 0 L0 {-n}", CONTOUR, 1, .4)
        r.solid(loop(f"-3 {-n+4} -3.5 {-n-14} 0 {-n-20} 3.5 {-n-14} 3 {-n+4} 0 {-n+7}"))
        r.cut(f"M0 -10 S{12*(1 if x > 0 else -1)} {-n*.4} {20*(1 if x > 0 else -1)} {-n*.55}", FINE, 1, .2)
    q.line("M6 34 L8 92 M8 92 L-6 98 M8 92 L20 98", CONTOUR)
    q.line("M12 34 L24 56 4 62", CONTOUR)
    body = "M-8 -40 S14 -34 28 -6 44 32 46 46 20 42 0 36 -18 12 -16 -14 -8 -40"
    q.shape(body)
    for i, (x, y, a, n) in enumerate(((2, -6, 138, 58), (-2, 0, 146, 52), (-6, 8, 154, 44), (6, -18, 134, 56))):
        quill(q.at(x, y, a), n, 8, FINE)
    neck = ("M-8 -38 S-24 -46 -14 -62 0 -78 -10 -92 -26 -94 -30 -86 L-28 -82 S-18 -86 -14 -80 -24 -66 -28 -52 -20 -28 -14 -12")
    q.shape(neck)
    q.shape("M-29 -87 L-66 -78 -28 -81", FINE)
    q.disc(-22, -87, 1.8)
    q.cut("M-12 -93 S4 -98 16 -88", CONTOUR, 1, .2)
    q.cut("M-11 -90 S2 -92 11 -83", FINE, 1, .2)
    q.ribs("M-26 -48 S-20 -30 -14 -14", "M-16 -50 S-10 -34 -4 -16", 7, 0, .5)
    for y, a, b in ((99, -40, 36), (106, -26, 48), (113, -12, 24)):
        q.cut(f"M{a} {y} Q{(a+b)/2} {y+3} {b} {y}", FINE, .2, .2)


def pinion(p):
    """A single wing for the shoulder. Pearls follow the bone."""
    q = p.at(58, 84)
    wing(q.at(0, 0, 4), 168, 12, 92)
    bone = "M-14 22 S-22 0 -10 -16 14 -22 52 -19 92 -10 90 -4 54 -7 20 -3 8 8 2 26 -14 22"
    q.shape(bone)
    q.ribs("M-13 -8 S6 -21 50 -18 88 -10", "M4 8 S22 -4 54 -7 88 -5", 16, 0, .5)
    q.beads("M10 14 S20 4 40 1 72 1", 3)


def nest(p):
    """Three speckled eggs in a woven nest on a forked twig."""
    q = p.at(128, 128, scale=.88)
    q.cut("M-104 60 S-50 56 0 60 62 50 104 18", BOLD, .5, .3)
    q.cut("M34 56 S62 70 92 70", CONTOUR, 1, .2)
    for x, y, a in ((-76, 57, -44), (80, 34, 20), (96, 23, 76), (68, 66, 128), (-98, 60, -98)):
        leaf(q.at(x, y, a), 32, 11, 3)
    for x, y, a in ((-24, -14, -20), (24, -14, 18), (0, -24, 2)):
        e, egg = q.at(x, y, a), loop("0 -25 13 -11 16 6 0 20 -16 6 -13 -11")
        e.shape(egg)
        e.stipple(egg, lambda u, v: .7 if u > 3 else .14, 4.4, FINE, int(x)+30)
    bowl = "M-66 -6 S-40 10 0 13 40 10 66 -6 S68 22 48 46 22 60 0 62 -22 60 -48 46 -68 22 -66 -6"
    q.solid(bowl, 0)
    for i in range(6):
        y, w = 1+i*10.5, 67-i*i*1.55
        q.cut(f"M{-w} {y-7} S{-w*.5} {y+6+i%2*3} 0 {y+8-i%2*3} {w*.5} {y+5+i%2*2} {w} {y-8}", CONTOUR, .6, .6)
        q.cut(f"M{-w*.8} {y+3} S{-w*.3} {y+4} {w*.2} {y+14} {w*.6} {y+7}", FINE, .3, .3)
        q.cut(f"M{-w*.3} {y+13} S{w*.2} {y+3} {w*.8} {y+1}", FINE, .3, .3)
    for d in ("M-62 0 S-80 -8 -86 -20", "M62 -2 S80 -12 82 -26", "M-54 34 S-72 38 -80 34", "M50 40 S66 46 76 42",
              "M-28 56 S-40 68 -38 80", "M22 58 S36 68 34 82", "M-60 14 S-74 12 -84 8", "M60 18 S76 18 84 10"):
        q.cut(d, FINE, 1, .2)

def cicada(p):
    """Seen from above, with glassy, veined wings folded to a roof."""
    q = p.at(128, 118)
    for s in q.sides(0):
        s.cut("M16 -30 S38 -46 46 -66", CONTOUR, 1, .4)
        s.cut("M18 -10 S44 -14 58 -34", CONTOUR, 1, .4)
        s.cut("M16 14 S42 18 58 50", CONTOUR, 1, .4)
        w = "M10 -22 S34 -8 48 34 50 84 40 108 24 96 12 60 6 10 10 -22"
        s.shape(w)
        s.cut("M12 -18 S34 20 38 98", FINE, 1, .5)
        s.cut("M12 -10 S22 40 27 86", FINE, 1, .5)
        for a, b in (((25, 10), (39, 6)), ((31, 34), (47, 28)), ((35, 58), (49, 54)), ((37, 78), (47, 80)),
                     ((17, 24), (31, 34)), ((21, 48), (35, 58)), ((24, 68), (37, 78))):
            s.line(f"M{a[0]} {a[1]} L{b[0]} {b[1]}", HAIR)
    q.shape("M0 98 L-9 70 S-13 30 -9 0 L9 0 S13 30 9 70 Z")
    for i in range(8):
        y = 10+i*9.5
        w = 11-max(0, i-4)*2
        q.cut(f"M{-w} {y} Q0 {y+5} {w} {y}", FINE, 1, 1)
    q.shape("M-19 -6 S-23 -26 -17 -40 0 -46 17 -40 23 -26 19 -6 0 2 -19 -6")
    q.cut("M-12 -36 S-4 -20 -10 -6 M12 -36 S4 -20 10 -6", FINE)
    q.shape("M-20 -40 S-14 -56 0 -57 14 -56 20 -40 0 -34 -20 -40")
    for s in q.sides(0):
        s.disc(20, -46, 5)
        s.cut("M7 -56 S12 -70 22 -76", FINE, 1, .4)
        s.ribs("M18 -10 S22 -26 17 -36", "M8 -8 L8 -34", 6, 0, .7)
    q.cut("M-9 -50 Q0 -45 9 -50", HAIR)


def stag(p):
    """A stag beetle with branching jaws and engraved wing cases."""
    q = p.at(128, 134)
    for s in q.sides(0):
        for d in ("M20 -22 S46 -34 54 -56 62 -62", "M26 0 S54 -2 66 14 72 20", "M24 30 S50 42 54 70 60 80"):
            s.cut(d, BOLD, 1, .5)
        jaw = "M5 -58 S26 -70 30 -92 18 -112 6 -112 S18 -102 18 -94 L8 -98 14 -88 S14 -76 3 -68"
        s.shape(jaw)
        s.ribs("M28 -80 S30 -92 24 -104", "M16 -78 S19 -92 16 -102", 6, 0, .7)
        s.cut("M20 -52 L38 -64 44 -78", CONTOUR, 1, .8)
        s.solid(loop("41 -78 47 -80 50 -88 45 -87"))
        case = "M1 -14 S20 -18 29 -4 32 34 20 62 1 76 1 -14"
        s.shape(case)
        for i in range(4):
            x = 6+i*5.6
            s.cut(f"M{x} -10 S{x+3} 24 {x*.72} {66-i*6}", HAIR if i % 2 else FINE, .5, .3)
        s.ribs("M29 0 S31 34 20 60", "M18 2 S19 32 12 56", 12, 0, .8)
    q.shape("M-27 -18 S-32 -34 -22 -44 0 -48 22 -44 32 -34 27 -18 0 -11 -27 -18")
    q.stipple("M-27 -18 S-32 -34 -22 -44 0 -48 22 -44 32 -34 27 -18 0 -11 -27 -18", lambda x, y: .15+abs(x)/36, 4, FINE, 5)
    q.shape("M-18 -44 S-20 -60 0 -62 20 -60 18 -44 0 -40 -18 -44")
    q.shape("M0 -14 L-6 -14 0 -2 6 -14", FINE)


SHEET = [
    ("Tintenkiel", 175, nib), ("Schleiereule", 225, barnowl), ("Federbund", 185, bundle),
    ("Nadelkolibri", 180, needlebird), ("Vogelzug", 150, migration), ("Schilfreiher", 230, heron),
    ("Einflügel", 235, pinion), ("Nestwärme", 170, nest), ("Zikade", 150, cicada), ("Hirschkäfer", 150, stag),
]
