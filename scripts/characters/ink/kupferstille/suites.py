"""Page six: composed pieces for whole limbs, collarbone, ribs, back and hand."""

from math import cos, pi, sin

from kupferstille import faces
from kupferstille.burin import BOLD, CONTOUR, FINE, HAIR, loop, resample, trace
from kupferstille.garden import star
from kupferstille.parts import coil, crescent, feather, gear, gem, leaf, quill, shell, wave, wing


def ribbon(p, path, width, dots=True):
    """A pearl-set ornamental strap that ties the parts of a large piece together."""
    frames = list(p.spread(path, 60))
    left = [q.origin+q.axis*complex(0, -width) for q in frames]
    right = [q.origin+q.axis*complex(0, width) for q in frames]
    flat = p.at()
    flat.origin, flat.axis, flat.flip = 0j, 1+0j, False
    flat.solid(left+right[::-1], 0)
    flat.line(left, CONTOUR)
    flat.line(right, CONTOUR)
    if dots:
        p.beads(path, width*.42)


def swags(p, x, y, span, count=3, drop=9):
    """Pearl garlands hanging from one level."""
    for i in range(count):
        a = x+i*span
        p.points(f"M{a} {y} S{a+span*.25} {y+drop} {a+span*.5} {y+drop*1.3} {a+span*.75} {y+drop} {a+span} {y}", 2.2)
        gem(p.at(a+span/2, y+drop*1.3+4), 1.5, 3.6)
    for i in range(count+1):
        p.ring(x+i*span, y, 1.7, FINE)


def tidal(p):
    """Full arm: a face among plumes, a colonnade, a harbour light and the sea at the wrist."""
    for x, y, a, n, w in ((116, 58, -52, 48, 6), (112, 66, -78, 44, 6), (116, 74, -106, 36, 5), (150, 56, 38, 46, 6),
                          (156, 64, 62, 42, 6), (158, 74, 92, 36, 5)):
        feather(p.at(x, y, a), n, w, (.45, .7), FINE)
    f = p.at(134, 66, 4, .5)
    for i in range(6):
        f.cut(f"M{36+i*2} {-40+i*5} S{60+i*4} {-10+i*6} {48+i*3} {30+i*6} {62+i*3} {70+i*5} {46+i*3} {104+i*4}",
              FINE, .7, .2)
    faces.neck(f, (-10, 60), (26, 40), 40)
    faces.quarter(f, "closed")
    f.solid("M-38 -72 L48 -72 46 -44 Q2 -58 -34 -44", 0)
    f.shape("M-38 -44 S-30 -76 6 -86 44 -74 52 -42 4 -60 -38 -44")
    f.ribs("M50 -46 S42 -74 8 -85", "M24 -54 S20 -62 4 -66", 9, 0, .8)
    f.beads("M-36 -39 Q4 -54 49 -36", 3)
    shell(f.at(4, -74, 2), 17)
    for x, a in ((-22, -22), (28, 24)):
        s = f.at(x, -74, a)
        s.cut("M0 0 L0 -26", CONTOUR, 1, .6)
        s.ring(0, -31, 4, FINE)
    ribbon(p, "M80 108 S106 124 136 115 184 96", 4.4)
    swags(p.at(90, 120, -9), 0, 0, 25, 3)
    for x, y, a in ((72, 104, 200), (192, 93, 20)):
        coil(p.at(x, y, a), 7, 1.5)
    c = p.at(128, 156)
    for i in range(3):
        x = -36+i*24
        c.line([complex(x+12-8.6*cos(pi*k/20), -8-8.6*sin(pi*k/20)) for k in range(21)], CONTOUR)
        c.line([complex(x+12-11.4*cos(pi*k/20), -8-11.4*sin(pi*k/20)) for k in range(21)], FINE)
        c.cut(f"M{x+12} -16 L{x+12} -10", HAIR, 1, 1)
        gem(c.at(x+12, -7), 1.6, 3.4)
    for i in range(4):
        x = -36+i*24
        c.shape(f"M{x-2} -8 L{x+2} -8 {x+2} 12 {x-2} 12", FINE)
        c.shape(f"M{x-3.4} -10 L{x+3.4} -10 {x+3.4} -7.5 {x-3.4} -7.5", FINE)
    c.line("M-40 12 L42 12 M-44 15.500 L46 15.500 M-48 19 L50 19", FINE)
    for x, y, a, n in ((-44, 10, -38, 40), (-46, 16, -64, 34), (-46, 22, -90, 28)):
        quill(c.at(x, y, a), n, 4.500, FINE)
    for x, y, a, n in ((46, 8, 30, 38), (48, 14, 56, 34), (48, 20, 82, 28)):
        quill(c.at(x, y, a), n, 4.500, FINE)
    t = p.at(140, 202, 3)
    for s, n in ((t, 30), (t.at(flip=True), 38)):
        for a in (-13, 0, 13):
            s.at(4, -23, a).cut(f"M2 0 L{n} 0", FINE, 1, .15)
    t.shape("M-6.5 18 L-4 -17 4 -17 6.5 18", CONTOUR)
    for y in (-11, 0, 11):
        t.hatch(f"M-7 {y} L7 {y} 7 {y+4.6} -7 {y+4.6}", 0, 3, FINE, (1, 1))
    t.shape("M-6 -17 L6 -17 5 -19.500 -5 -19.500", FINE)
    t.shape("M-3 -19.500 L-3 -26 3 -26 3 -19.500", FINE)
    t.disc(0, -23, 1.4)
    t.shape("M-4.500 -26 S-2 -30.500 0 -31 2 -30.500 4.500 -26 -4.500 -26", FINE)
    t.shape("M-24 24 L-18 17 -9 19 -4 14 6 15 13 19 20 16 28 25", CONTOUR)
    t.hatch("M-8 19 L-4 14 6 15 10 24 -6 24", 60, 4)
    for i in range(4):
        x = 72+i*30
        crest = "M-8 16 S0 12 7 2 20 -8 29 -4 30 5 24 6 21 1 17 5 20 13 32 16"
        w = p.at(x, 228+abs(i-1.5)*1.5)
        w.shape(crest, CONTOUR)
        w.ribs("M-4 14 S6 8 11 0 24 -7", "M14 16 S13 8 15 2 24 -4", 7, .05, .6)
    p.points("M70 247 L192 247", 3)
    for x, y, r in ((96, 190, 5), (86, 206, 3.4), (180, 200, 4.500), (106, 214, 3), (170, 214, 2.800)):
        star(p.at(x, y), r)
    p.points("M76 186 S70 204 80 222 M190 182 S198 202 188 222", 3)


def horologist(p):
    """Full arm: a cracked mask, trains of wheels and a winding stair of columns."""
    p = p.at(3, 5, scale=.975)
    ribbon(p, "M160 18 S178 74 146 106 92 136 104 178 146 214 142 240", 3.6)
    p.points("M64 84 S60 114 76 138 M204 112 S212 90 206 74", 3)
    for x, y, a, n in ((92, 122, -52, 30), (100, 116, -24, 26), (150, 178, 150, 30), (160, 172, 122, 26)):
        feather(p.at(x, y, a), n, 4.500, (.5,), FINE)
    for x, y, r, n, k in ((62, 34, 17, 14, 5), (70, 65, 11, 11, 4), (74, 92, 13, 12, 4), (192, 50, 14, 12, 4), (172, 112, 17, 14, 5),
                          (194, 134, 10, 10, 4), (170, 150, 13, 11, 4), (84, 152, 13, 12, 5), (74, 178, 9, 9, 4), (166, 206, 14, 12, 5), (112, 214, 10, 10, 4)):
        gear(p.at(x, y), r, n, 0, k)
    m = p.at(117, 60, -5, .5)
    faces.front(m, "down")
    m.solid("M-40 -64 L40 -64 39 -57 -39 -57", 0)
    m.line("M-40 -56 S-32 -72 0 -78 32 -72 40 -56", CONTOUR)
    m.cut("M12 -76 L4 -58 12 -44 6 -30", FINE, 1, .3)
    m.cut("M12 -44 L24 -36", FINE, 1, .3)
    for i in range(7):
        s = m.at(0, -40, -54+i*18)
        s.line("M0 -38 L0 -48", FINE)
        gem(s.at(0, -56), 5, 10)
    m.beads("M-40 -50 Q0 -66 40 -50", 3)
    c = p.at(124, 150, 8)
    c.shape("M-8 -30 L8 -30 7 28 -7 28", CONTOUR)
    for x in (-3.500, 0, 3.500):
        c.line(f"M{x} -28 L{x} 26", HAIR)
    c.shape("M-13 -36 L13 -36 9 -30 -9 -30", CONTOUR)
    for s in c.sides(0):
        coil(s.at(12, -32), 4, 1.3, FINE)
    c.shape("M-11 28 L11 28 13 34 -13 34", CONTOUR)
    leaf(c.at(-7, 8, -62), 17, 6, 3, FINE)
    leaf(c.at(7, -6, 58), 17, 6, 3, FINE)
    leaf(c.at(-7, -14, -48), 14, 5, 3, FINE)
    for x, y, n in ((196, 142, 34), (188, 142, 22), (70, 190, 30), (80, 192, 18)):
        p.points(f"M{x} {y} L{x} {y+n}", 2.8)
        gem(p.at(x, y+n+5), 1.8, 4.4)
    d = p.at(138, 226)
    d.ring(0, 0, 12, CONTOUR)
    d.ring(0, 0, 9.500, HAIR, None)
    for i in range(12):
        d.at(0, 0, i*30).line("M0 -8.500 L0 -6.500", HAIR)
    d.line("M0 1 L0 -6 M0 1 L4 3", FINE)


def pauldron(p):
    """Upper arm: engraved plates in courses, with pearls and a fringe of plumes."""
    q = p.at(128, 118)
    for i in range(7):
        u = (i-3)/3
        feather(q.at(u*44, 44-abs(u)*18, 180-u*22), 62-abs(u)*12, 8, (.55,))
    for y, w, h in ((34, 64, 26), (8, 72, 28), (-20, 74, 30), (-48, 62, 30)):
        edge = f"M{-w} {y-h*.5} S{-w*.86} {y+h*.15} {-w*.45} {y+h*.42} 0 {y+h*.82} {w*.45} {y+h*.42} {w*.86} {y+h*.15} {w} {y-h*.5}"
        top = f"M{-w*.8} {y-h} Q0 {y-h*.6} {w*.8} {y-h}"
        plate = edge+f" L{w*.86} {y-h*1.15} Q0 {y-h*.6} {-w*.86} {y-h*1.15}"
        q.shape(plate, CONTOUR)
        q.line(edge.replace(f" {y+h*.82} ", f" {y+h*.70} ").replace(f"{y+h*.42}", f"{y+h*.30}").replace(f"{y+h*.15}", f"{y+h*.02}"), HAIR)
        q.ribs(edge, top, 26, .2, lambda t: .34+.2*abs(2*t-1))
        for s in q.sides(0):
            s.dot(w*.9, y-h*.3, BOLD)
    crown = "M-58 -66 S-34 -92 0 -96 34 -92 58 -66 26 -54 0 -52 -26 -54 -58 -66"
    q.shape(crown)
    q.beads("M-50 -67 Q0 -44 50 -67", 3)
    for i in range(7):
        s = q.at(0, -62, -66+i*22)
        s.shape("M0 -8 S-7 -16 0 -29 7 -16 0 -8", FINE)
        s.cut("M0 -11 L0 -24", HAIR)
    gem(q.at(0, 2), 8, 14)
    for s in q.sides(0):
        coil(s.at(20, 0), 8, 1.4)
        coil(s.at(36, -8, 30), 6, 1.4, FINE)


def nightmother(p):
    """Upper arm: a frontal face held by two wings, under a horned moon."""
    q = p.at(128, 132, scale=.86)
    for s in q.sides(0):
        wing(s.at(44, -34, -42), 88, 9, 104)
        for i in range(3):
            s.cut(f"M{30+i*5} {28+i*2} S{40+i*6} {58} {28+i*7} {84-i*4} {34+i*6} {108-i*7}", FINE, .8, .2)
    faces.neck(q, (-14, 54), (14, 54), 34)
    faces.front(q, "down")
    q.solid("M-46 -78 L46 -78 42 -46 Q0 -66 -42 -46", 0)
    for s in q.sides(0):
        s.shape("M0 -58 S22 -62 42 -42 S50 -66 30 -76 8 -76 0 -72", CONTOUR)
        s.ribs("M44 -48 S46 -66 30 -75 10 -76", "M30 -52 S24 -62 8 -61", 8, 0, .7)
        s.beads("M42 -38 S46 -14 44 6", 2.3)
        gem(s.at(44, 16), 4.500, 9)
    crescent(q.at(0, -88, -90), 24, .5)
    star(q.at(0, -98), 9)
    q.beads("M-26 82 S-12 92 0 94 12 92 26 82", 2.8)
    gem(q.at(0, 106), 5, 10)
    q.at(0, -40).points("M-26 2 Q0 -12 26 2", 4)


def column(p):
    """Forearm: a broken column carries ivy, a plume and a dotted plan of itself."""
    q = p.at(122, 128)
    feather(q.at(18, 92, 13), 190, 17, (.36, .58, .78))
    q.shape("M-24 -62 L-14 -70 -6 -62 4 -74 14 -64 24 -70 22 70 -24 70", CONTOUR)
    for x in (-16, -8, 0, 8, 16):
        q.cut(f"M{x} {-60+abs(x)*.2} L{x} 68", FINE if x % 16 else CONTOUR, .5, 1)
    q.ribs("M22 -58 L21 66", "M9 -58 L8 66", 30, 0, .8)
    q.shape("M-30 70 L30 70 30 76 -30 76", CONTOUR)
    q.shape("M-34 76 Q-38 82 -34 88 L34 88 Q38 82 34 76", CONTOUR)
    q.shape("M-42 88 L42 88 42 98 -42 98", CONTOUR)
    for i in range(10):
        q.line(f"M{-36+i*8} 88 L{-36+i*8} 98", HAIR)
    vine = "M-34 96 S-46 60 -18 44 26 26 24 6 -22 -12 -24 -34 -4 -54 -8 -86"
    q.cut(vine, CONTOUR, 1, .4)
    for i, s in enumerate(q.spread(vine, 13, False)):
        s = s.at(0, 0, 40 if i % 2 else 140)
        s.shape("M0 0 L-6 -4 -9 -11 -4 -12 0 -20 4 -12 9 -11 6 -4", FINE)
        s.cut("M0 -1 L0 -15", HAIR, 1, .4)
    q.line("M-58 -70 L-58 98 M-62 -70 L-54 -70 M-62 98 L-54 98", FINE)
    q.points("M-56 -70 L-24 -70", 5)
    for y in range(-52, 98, 18):
        q.line(f"M-61 {y} L-55 {y}", HAIR)


def bridal(p):
    """Back of the hand: a rosette with chains running to four fingers and the wrist."""
    q = p.at(128, 138)
    for a, n in ((-44, 84), (-16, 104), (8, 108), (31, 98)):
        s = q.at(0, 0, a)
        s.beads(f"M0 -46 L0 {-n+13}", 3.2, 1)
        s.shape(f"M0 {-n-8} L-9 {-n+3} 0 {-n+14} 9 {-n+3}", CONTOUR)
        s.dot(0, -n+3, BOLD)
    for i in range(8):
        s = q.at(0, 0, i*45)
        s.shape("M0 -20 S-15 -28 0 -48 15 -28 0 -20", CONTOUR)
        s.cut("M0 -24 L0 -37", FINE, 1, .3)
        s.at(0, 0, 22.5).dot(0, -40, CONTOUR)
    q.ring(0, 0, 20, CONTOUR)
    q.ring(0, 0, 9, CONTOUR)
    q.disc(0, 0, 3.5)
    for s in q.sides(0):
        s.beads("M10 48 S26 68 58 80", 3.2, 1)
        s.points("M6 58 S20 84 48 96", 7, CONTOUR)
    gem(q.at(0, 68), 7, 14)
    q.points("M0 87 L0 102", 6, CONTOUR)


def clavicle(p):
    """Collarbone: two mirrored sprays open from a small moon."""
    q = p.at(128, 120, scale=.93)
    for s in q.sides(0):
        s.cut("M12 10 S40 24 72 8 112 -30", BOLD, .8, .3)
        s.cut("M34 18 S56 34 86 26", CONTOUR, 1, .3)
        for x, y, a, n in ((24, 14, 20, 24), (34, 18, 152, 20), (44, 19, 26, 28), (60, 14, 40, 28), (70, 9, 146, 24), (78, 4, 22, 26),
                           (90, -7, 100, 22), (96, -13, 18, 24), (112, -30, 42, 20), (58, 29, 60, 18), (70, 30, 150, 18), (86, 26, 88, 20)):
            leaf(s.at(x, y, a), n, n*.34, 3, FINE)
        for x, y in ((18, -4), (52, -14), (70, -26), (90, -42), (46, 42), (98, 12)):
            s.dot(x, y, CONTOUR)
        s.beads("M10 20 S24 44 50 50 92 40", 2.2)
    crescent(q.at(0, -2, -90), 17, .45)
    star(q.at(0, -22), 8)
    q.cut("M0 18 L0 34", FINE, 1, 1)
    gem(q.at(0, 44), 5, 11)


def wisteria(p):
    """Ribs: a twisting bough lets five loose clusters of blossom hang."""
    q = p.at(126, 132)
    clusters = ((-62, -90, 92, 13), (-31, -80, 178, 17), (4, -68, 122, 15), (38, -76, 158, 16), (72, -84, 86, 12))
    for k, (x, y, n, w) in enumerate(clusters):
        sway = 7 if k % 2 else -6
        axis = resample(trace(f"M{x} {y} S{x+sway} {y+n*.5} {x+sway*.3} {y+n}")[0], 60)
        q.cut(axis, CONTOUR, 1, .4)
        rows = round(n/10)
        for j in range(rows):
            t = (j+.6)/rows
            z = axis[round(t*59)]
            r = w*(1-t)**.55*min(1, .55+t*3)
            for side in (-1, 1):
                s = q.at(z.real, z.imag+(3 if side > 0 else 0), side*(118-22*t))
                if t < .62:
                    s.cut(f"M0 0 L0 {-r*.42}", HAIR, 1, 1)
                    f = s.at(0, -r*.38, scale=.5+r/w*.55)
                    f.shape("M0 1 S-8 -3 -8 -10 0 -13 8 -10 8 -3 0 1", FINE)
                    f.cut("M-5 -10 S0 -5 5 -10", HAIR, 1, 1)
                else:
                    s.shape(f"M0 0 S-3.500 {-r*.5-1} 0 {-r*.9-3} 3.500 {-r*.5-1} 0 0", FINE)
        q.at(x+sway*.3, y+n).shape("M0 -1 S-3 4 0 9 3 4 0 -1", FINE)
    bough = "M-88 -92 S-46 -90 -14 -70 26 -62 48 -80 78 -92 96 -80"
    q.line(bough, 5.4)
    q.line(bough, 2.4, 0)
    q.cut("M-74 -100 S-30 -72 8 -72 48 -92 84 -98", CONTOUR, .5, .3)
    for x, y, a in ((-80, -94, -60), (-46, -86, -8), (-10, -74, 24), (24, -70, -12), (58, -88, 10), (92, -84, 62)):
        s = q.at(x, y, a, .88)
        for d in (-52, 52, 0):
            leaf(s.at(0, -4 if d else -7, d), 21, 7, 2, FINE)


def spine(p):
    """Back: a hanging lamp follows the spine between two folded wings."""
    q = p.at(128, 130)
    for s in q.sides(0):
        wing(s.at(22, -52, 32), 90, 10, 60)
        coil(s.at(27, -62, 60), 9, 1.5)
    q.solid("M-20 -66 L20 -66 20 30 -20 30", 0)
    q.line("M0 -118 L0 108", CONTOUR)
    for i in range(3):
        m = q.at(0, -114+i*12)
        m.ring(0, 0, 4.4, FINE)
        if i < 2:
            m.solid([complex(4.4*sin(pi*k/16), -4.4*cos(pi*k/16)) for k in range(17)] +
                    [complex(4.4*(.45-i*.9)*sin(pi*k/16), 4.4*cos(pi*k/16)) for k in range(17)])
        else:
            m.disc(0, 0, 4.4)
    q.ring(0, -73, 11, CONTOUR)
    star(q.at(0, -73), 7)
    for y, w in ((-44, 24), (-14, 30), (16, 24)):
        for s in q.sides(0):
            s.points(f"M{w*.95} {y+6} S{w*.8} {y+20} 3 {y+27}", 2.6)
            coil(s.at(w+3, y+2, 90), 4.500, 1.3, FINE)
        q.shape(f"M0 {y-12} S{-w*.5} {y-10} {-w} {y+2} {-w*.45} {y+6} 0 {y+13} {w*.45} {y+6} {w} {y+2} {w*.5} {y-10} 0 {y-12}", CONTOUR)
        for a in (-64, 64, -32, 32, 0):
            q.at(0, y+8, a).shape("M0 -2 S-4 -9 0 -17 4 -9 0 -2", FINE)
    q.ring(0, 52, 9, CONTOUR)
    q.disc(0, 52, 4)
    for i in range(12):
        q.at(0, 52, i*30).cut("M0 -11 L0 -17", FINE, 1, .4)
    for x, n in ((-18, 16), (-9, 28), (9, 28), (18, 16)):
        q.points(f"M{x} 66 L{x} {66+n}", 2.8)
        gem(q.at(x, 66+n+6), 2.6, 6)
    gem(q.at(0, 106), 3.4, 9)


def mast(p):
    """Full leg: a ship above the knee, its anchor chain winding down to the kelp."""
    q = p.at(128, 128)
    q.shape("M-2 4 L-1.300 -108 1.300 -108 2 4", FINE)
    q.solid("M1.300 -112 S8 -117 15 -111 24 -108 24 -104 S16 -102 10 -104 L1.300 -101")
    q.line("M0 -100 L0 -114", CONTOUR)
    q.shape("M-6 -86 L6 -86 4.500 -80 -4.500 -80", FINE)
    for y, w in ((-76, 20), (-46, 27)):
        q.line(f"M{-w} {y+2} L{w} {y-2}", CONTOUR)
        sail = f"M{-w+2} {y+3} S{-w-2} {y+13} {-w+2} {y+24} Q0 {y+15} {w-1} {y+21} S{w+4} {y+10} {w-2} {y-1}"
        q.shape(sail, FINE)
        q.ribs(f"M{w-2} {y+1} S{w+3} {y+11} {w-1} {y+20}", f"M{w*.1} {y+3} L{w*.1} {y+17}", 7, 0, .75)
        q.cut(f"M{-w*.4} {y+3} Q{-w*.5} {y+11} {-w*.4} {y+18}", HAIR)
    for s in q.sides(0):
        s.line("M4 -80 L26 2 M4 -80 L18 2", HAIR)
        for i in range(8):
            t = .18+i*.1
            s.line(f"M{4+14*t} {-80+82*t} L{4+22*t} {-80+82*t}", HAIR)
    hull = "M-36 -8 L-30 18 Q0 25 28 17 L38 -13 28 -9 Q0 4 -36 -8"
    q.shape(hull, CONTOUR)
    q.ribs("M-32 8 Q0 18 32 4", "M-35 -5 Q0 6 34 -9", 16, 0, .6)
    q.cut("M-31 12 Q0 22 30 11", FINE, 1, 1)
    q.line("M-36 -8 L-50 -20", CONTOUR)
    q.line("M-50 -20 L-2 -78 M-50 -20 L-22 -42", HAIR)
    for i in range(4):
        c = q.at(-44+i*22, 24+abs(i-1.500)*1.500)
        c.shape("M-6 10 S0 7 5 0 15 -6 22 -2 22 5 18 5 16 1 13 4 16 9 24 10", FINE)
        c.ribs("M-2 8 S5 4 8 -1 17 -5", "M11 10 S10 4 12 1 18 -2", 5, .05, .6)
    chain = "M-24 14 S-30 44 -8 54 20 66 14 84 2 90 2 94"
    for i, s in enumerate(q.spread(chain, 25)):
        if i % 2:
            s.line("M-2.400 0 L2.400 0", CONTOUR)
        else:
            s.shape(loop("-3 0 -1.500 -1.600 1.500 -1.600 3 0 1.500 1.600 -1.500 1.600"), HAIR)
    a = q.at(3, 98, 14)
    a.ring(0, -2, 2.400, FINE)
    a.line("M0 1 L0 16 M-6 4 L6 4", CONTOUR)
    a.line("M-10 9 S-7 16 0 17 7 16 10 9", CONTOUR)
    a.solid("M-13 11 L-10 5 -7 11 M13 11 L10 5 7 11")
    for x, y, r, k in ((26, 48, 10, 1), (-30, 74, 172, .85), (32, 72, -12, .7), (-34, 48, 8, .6)):
        f = q.at(x, y, r, k)
        f.shape("M-14 0 S-4 -7 6 -1 L13 -6 11 0 13 6 6 1 S-4 6 -14 0", FINE)
        f.dot(-9, -1, FINE)
        f.cut("M-5 -4 Q-3 0 -5 4", HAIR, 1, 1)
    for x, n, b in ((-34, 30, 5), (-27, 20, -4), (-18, 13, 3), (32, 36, -5), (38, 24, 4), (25, 16, 4)):
        q.cut(f"M{x} 117 S{x+b} {117-n*.4} {x-b*.6} {117-n*.7} {x+b*.4} {117-n}", CONTOUR, 1, .3)
    q.cut("M-42 117 S0 112 42 117", CONTOUR, .3, .3)
    for x, y in ((-12, 74), (-16, 82), (-11, 88), (20, 96), (24, 88)):
        q.ring(x, y, 1.500, HAIR)


SHEET = [
    ("Gezeitenarm", 600, tidal), ("Uhrmacherarm", 590, horologist), ("Schulterharnisch", 290, pauldron),
    ("Nachtmutter", 295, nightmother), ("Efeusäule", 265, column), ("Kettenhand", 160, bridal),
    ("Schlüsselbeinzweig", 330, clavicle), ("Blauregenfall", 380, wisteria), ("Rückgratlampe", 510, spine),
    ("Mastbein", 900, mast),
]
