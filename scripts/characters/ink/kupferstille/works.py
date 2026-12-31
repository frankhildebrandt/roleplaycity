"""Page four: clockwork, instruments and the built edge of Lindenholm's harbours."""

from math import cos, pi, sin, tau

from kupferstille.burin import BOLD, CONTOUR, FINE, HAIR, loop
from kupferstille.parts import coil, crescent, gear, gem, wave


def arc(x, y, r, first, last, squash=1, steps=36):
    """Points on an ellipse, with degrees counted clockwise from the right."""
    return [complex(x+r*cos((first+(last-first)*i/steps)*pi/180), y+squash*r*sin((first+(last-first)*i/steps)*pi/180))
            for i in range(steps+1)]


def balance(p):
    """The heart of a watch: balance wheel, spring and bridge."""
    q = p.at(128, 132)
    gear(q.at(-60, 52), 32, 20, 0, 5)
    gear(q.at(66, 46), 25, 15, 0, 4)
    q.ring(0, -8, 70, CONTOUR)
    q.ring(0, -8, 60, CONTOUR, None)
    for i in range(16):
        s = q.at(0, -8, i*22.5)
        s.line("M0 -60 L0 -70", FINE)
        s.shape("M-2.500 -70 L-2.500 -76 2.500 -76 2.500 -70", FINE)
    for a in (22, 142, 262):
        s = q.at(0, -8, a)
        s.line("M-4 -14 L-3 -60 M4 -14 L3 -60", FINE)
    n = 150
    q.line([complex((10+34*i/n)*cos(i/n*tau*4), -8+(10+34*i/n)*sin(i/n*tau*4)) for i in range(n+1)], FINE)
    bridge = "M-8 -20 S0 -24 8 -20 14 -8 10 4 L20 70 S26 90 14 98 -14 98 -26 90 -20 70 L-10 4 S-14 -8 -8 -20"
    q.shape(bridge)
    q.ribs("M10 6 L20 70 S22 84 15 94", "M0 6 L4 70 4 94", 12, 0, .7)
    q.ring(0, -8, 7, CONTOUR)
    q.disc(0, -8, 2.6)
    q.ring(-6, 82, 8, CONTOUR)
    q.line("M-12 78 L0 86", CONTOUR)
    q.cut("M-6 20 S0 40 -8 62", FINE)
    coil(q.at(-3, 58, 180), 8, 1.3, FINE)


def hours(p):
    """An open pocket watch on its chain. The hands have come off and drift below."""
    q = p.at(122, 108, 8, .92)
    q.shape("M-9 -66 L-9 -76 9 -76 9 -66", CONTOUR)
    q.ring(0, -86, 10, CONTOUR)
    q.ring(0, 0, 67, CONTOUR)
    q.ring(0, 0, 59, FINE, None)
    q.ribs(arc(0, 0, 66, -30, 80), arc(0, 0, 59, -30, 80), 22, 0, 1, HAIR, (1, 1))
    for i in range(12):
        s = q.at(0, 0, i*30)
        if i % 3 == 0:
            s.solid("M-3 -53 L3 -53 1.500 -40 -1.500 -40")
        else:
            s.line("M0 -52 L0 -43", FINE)
    for i in range(48):
        if i % 4:
            q.at(0, 0, i*7.5).dot(0, -55.5, HAIR)
    q.ring(0, 22, 14, FINE)
    for i in range(8):
        q.at(0, 22, i*45).line("M0 -11 L0 -8", HAIR)
    q.line("M0 22 L6 14", FINE)
    q.ring(0, 0, 4, CONTOUR)
    q.cut(arc(0, 0, 46, 196, 250), FINE)
    q.cut(arc(0, 0, 40, 204, 240), HAIR)
    for i, s in enumerate(q.spread("M10 -90 S40 -106 66 -84 80 -44 76 -10 90 24", 15)):
        if i % 2:
            s.line("M-5 0 L5 0", CONTOUR)
        else:
            s.shape(loop("-5.500 0 -2.500 -3 2.500 -3 5.500 0 2.500 3 -2.500 3"), FINE)
    for x, y, a, n in ((-34, 100, 58, 44), (34, 112, -66, 32)):
        s = q.at(x, y, a)
        s.line(f"M0 8 L0 {-n+10}", CONTOUR)
        s.shape(f"M0 {-n-2} L-4 {-n+8} 0 {-n+13} 4 {-n+8}", FINE)
        s.ring(0, 2, 3.5, FINE)


def cascade(p):
    """Five wheels descend like water, joined by a chain and weighted at the end."""
    spots = ((152, 48, 32, 18, 6), (102, 80, 25, 14, 5), (146, 116, 28, 16, 5), (104, 150, 24, 14, 4), (138, 184, 19, 11, 4))
    p.line("M181 50 L181 158 M157 186 L157 206", FINE)
    for x, y, r, n, s in spots:
        gear(p.at(x, y), r, n, 0, s)
    for y in range(58, 158, 9):
        p.ring(181, y, 3, FINE)
    p.shape("M174 160 L188 160 191 194 181 202 171 194", CONTOUR)
    p.ribs("M189 164 L191 193", "M181 164 L181 200", 7, 0, .9)
    p.shape("M152 206 L162 206 160 226 157 232 154 226", CONTOUR)
    for x, y, r in ((74, 58, 5), (82, 116, 4), (76, 178, 5), (110, 206, 4), (190, 28, 4)):
        p.ring(x, y, r, FINE)
        p.dot(x, y, FINE)
    p.points("M74 66 S66 90 80 110", 6)
    p.points("M80 122 S70 148 75 171", 6)


def sextant(p):
    """A navigator's instrument over a short piece of horizon."""
    q = p.at(128, 74)
    limb, inner = arc(0, 0, 128, 58, 122), arc(0, 0, 114, 58, 122)
    q.shape(limb+inner[::-1])
    for i in range(31):
        s = q.at(0, 0, -30+i*2)
        s.line(f"M0 {126} L0 {117 if i%5 == 0 else 121}", HAIR if i % 5 else FINE)
    for s in q.sides(0):
        s.line("M4 6 L60 96 M-1 10 L54 101", CONTOUR)
    q.shape("M-34 58 L34 58 36 64 -36 64", FINE)
    q.ring(0, 88, 17, FINE)
    q.ring(0, 88, 11, FINE, None)
    a = q.at(0, 0, -13)
    a.shape("M-6 0 L-4 112 4 112 6 0", CONTOUR)
    a.ribs("M5 8 L4 108", "M0 8 L0 108", 15, 0, .9)
    a.shape("M-11 108 L11 108 13 134 -13 134", CONTOUR)
    a.line("M0 112 L0 130", FINE)
    q.ring(0, 0, 13, CONTOUR)
    q.ring(0, 0, 5, FINE)
    a.shape("M-3 -8 L3 -8 3 -30 -3 -30", CONTOUR)
    s = q.at(34, 44, -62)
    s.shape("M-9 -4 L-7 -40 7 -40 9 -4", CONTOUR)
    s.shape("M-11 -40 L11 -40 11 -48 -11 -48", CONTOUR)
    s.ribs("M9 -8 L7 -38", "M0 -8 L0 -38", 6, 0, .9)
    q.shape("M-42 26 L-26 34 -38 56 -54 47", FINE)
    q.hatch("M-42 26 L-26 34 -38 56 -54 47", 30, 4)
    for y, u, v in ((142, -84, 84), (150, -56, 100), (157, -92, 30)):
        q.cut(f"M{u} {y} S{(u+v)/2-20} {y-3} {(u+v)/2+18} {y+2} {v} {y}", FINE, .2, .2)


def beaconlight(p):
    """The west mole light on its rocks, with a storm coming in behind."""
    q = p.at(128, 128)
    for i, (y, u, v) in enumerate(((-70, -96, -30), (-60, -78, -24), (-50, -100, -40), (-78, 34, 92), (-66, 28, 76))):
        q.cut(f"M{u} {y} S{u+18} {y-7} {u+34} {y} {v} {y-2}", FINE, .2, .3)
    for s, n in ((q, 74), (q.at(flip=True), 58)):
        for a in (-13, 0, 13):
            s.at(16, -80, a).cut(f"M4 0 L{n} 0", FINE, 1, .15)
    q.shape("M-20 52 L-13 -58 13 -58 20 52", CONTOUR)
    for t, u in ((.12, .30), (.48, .66), (.84, 1)):
        a, b = 13+7*t, 13+7*u
        band = f"M{-a} {-58+110*t} Q0 {-53+110*t} {a} {-58+110*t} L{b} {-58+110*u} Q0 {-53+110*u} {-b} {-58+110*u}"
        q.hatch(band, 0, 3.1, FINE, (1, 1), 2)
        q.line(band+" Z", FINE)
    q.shape("M-20 -58 L20 -58 17 -65 -17 -65", CONTOUR)
    for x in range(-18, 19, 6):
        q.line(f"M{x} -65 L{x} -72", HAIR)
    q.line("M-20 -72 L20 -72", FINE)
    q.shape("M-10 -66 L-10 -90 10 -90 10 -66", CONTOUR)
    q.disc(0, -79, 5)
    q.line("M-10 -79 L10 -79", HAIR)
    q.shape("M-14 -90 S-8 -102 0 -104 8 -102 14 -90 -14 -90", CONTOUR)
    q.line("M0 -104 L0 -113", CONTOUR)
    q.shape("M-5 52 L-5 38 S0 31 5 38 L5 52", FINE)
    q.solid("M-3 -26 L3 -26 3 -17 -3 -17 M-3 12 L3 12 3 21 -3 21")
    rock = "M-74 88 L-62 70 -48 72 -38 54 -22 58 -8 50 14 52 28 56 40 50 52 66 66 68 80 88"
    q.shape(rock, CONTOUR)
    for d in ("M-38 56 L-34 70 -42 84", "M-10 52 L-4 66 -14 86", "M28 58 L22 72 30 86", "M52 68 L46 78 52 87", "M-60 72 L-56 84"):
        q.cut(d, FINE, 1, .3)
    q.hatch("M-34 58 L-22 58 -8 52 -4 66 -14 86 -36 86 -32 70", 62, 4.2)
    q.hatch("M42 52 L52 66 66 68 78 86 54 86 47 78", 62, 4.2)
    for i in range(3):
        wave(q.at(-94+i*8, 94+i*8), 180-i*18, 9-i, 6)


def gables(p):
    """Five merchant houses on the quay and their broken reflection."""
    q = p.at(128, 144)
    houses = ((-96, 34, 58, 0), (-62, 40, 78, 1), (-22, 36, 64, 2), (14, 42, 88, 1), (56, 38, 60, 0))
    for x, w, h, kind in houses:
        top = -h
        c = x+w/2
        if kind == 0:
            roof = f"L{x} {top} {c} {top-26} {x+w} {top}"
        elif kind == 1:
            s = w/8
            roof = (f"L{x} {top} {x+s} {top} {x+s} {top-9} {x+2*s} {top-9} {x+2*s} {top-18} {x+3*s} {top-18} {x+3*s} {top-27} "
                    f"{x+5*s} {top-27} {x+5*s} {top-18} {x+6*s} {top-18} {x+6*s} {top-9} {x+7*s} {top-9} {x+7*s} {top} {x+w} {top}")
        else:
            roof = f"L{x} {top} Q{x+3} {top-14} {c-7} {top-16} L{c-7} {top-24} Q{c} {top-32} {c+7} {top-24} L{c+7} {top-16} Q{x+w-3} {top-14} {x+w} {top}"
        q.shape(f"M{x} 0 {roof} L{x+w} 0", CONTOUR)
        q.line(f"M{x+2} {top+4} L{x+w-2} {top+4}", HAIR)
        rows = int((h-22)//19)
        for r in range(rows):
            for k in (.22, .5, .78):
                u, v = x+w*k, top+10+r*19
                q.shape(f"M{u-3.4} {v} L{u+3.4} {v} {u+3.4} {v+10} {u-3.4} {v+10}", FINE)
                if (r+int(k*10)+x) % 3 == 0:
                    q.solid(f"M{u-3.4} {v} L{u+3.4} {v} {u+3.4} {v+10} {u-3.4} {v+10}")
        q.solid(f"M{c-4} 0 L{c-4} -12 Q{c} -17 {c+4} -12 L{c+4} 0")
        q.ribs(f"M{x+w-1} {top+8} L{x+w-1} -4", f"M{x+w-9} {top+8} L{x+w-9} -4", round(h/6), 0, .6)
        q.line(f"M{c} {top-10} L{c} {top-4}", FINE)
    q.line("M-108 0 L106 0", BOLD)
    q.line("M-104 6 L102 6", FINE)
    for i in range(9):
        y = 14+i*6.5
        for k in range(5):
            u = -98+k*42+(i*17) % 23
            n = 30-i*2.2
            q.cut(f"M{u} {y} Q{u+n/2} {y+2} {u+n} {y}", FINE, .2, .2)


def stair(p):
    """A spiral stair seen from above, turning into its own dark eye."""
    q = p.at(120, 136)
    n, turns = 40, 2.0

    def spiral(t, inner):
        r = 104*(1-t)**1.25+9
        a = -90+360*turns*t
        k = .60 if inner else 1
        return complex(r*k*cos(a*pi/180), r*k*sin(a*pi/180))
    outer = [spiral(i/160, False) for i in range(161)]
    inside = [spiral(i/160, True) for i in range(161)]
    q.line(outer, BOLD)
    q.line(inside, CONTOUR)
    for i in range(n+1):
        t = i/n
        q.line([spiral(t, False), spiral(t, True)], FINE)
        if t < .93:
            a, b = spiral(t, True), spiral(t, False)
            c, d = spiral(min(1, t+.35/n), True), spiral(min(1, t+.35/n), False)
            if abs(b-a) > 16:
                q.line([a+(b-a)*.06, a+(b-a)*.94][:1]+[c+(d-c)*.94], HAIR)
    for i in range(24):
        z = spiral(i/40, False)
        u = z/abs(z)
        q.line([z, z+u*7], HAIR)
    rail = [spiral(i/160, False)*(1+7/abs(spiral(i/160, False))) for i in range(97)]
    q.line(rail, CONTOUR)
    q.disc(0, 0, 6.5)


def diver(p):
    """An old copper diving helmet with a small shoal passing its window."""
    q = p.at(128, 124, scale=.95)
    q.shape("M-74 88 S-70 58 -44 46 L44 46 S70 58 74 88 40 104 0 104 -40 104 -74 88")
    for s in q.sides(0):
        s.ring(52, 78, 6, CONTOUR)
        s.ring(22, 90, 6, CONTOUR)
    q.ribs("M66 68 S50 54 40 50", "M50 74 S38 64 30 60", 7, 0, .8)
    q.shape("M-46 34 L46 34 50 48 -50 48", CONTOUR)
    for i in range(9):
        q.dot(-40+i*10, 41, CONTOUR)
    dome = "M-44 34 S-66 14 -64 -22 -36 -72 0 -76 36 -72 64 -22 66 14 44 34"
    q.shape(dome)
    q.ribs("M63 -30 S66 14 45 33", "M40 -34 S44 6 30 32", 14, 0, .85)
    q.ribs("M58 -42 S44 -66 14 -75", "M34 -34 S26 -48 8 -54", 9, 0, .5)
    for s in q.sides(0):
        s.shape("M58 -22 L74 -24 78 -14 78 12 74 20 58 18", CONTOUR)
        for k in range(3):
            s.line(f"M61 {-12+k*11} L75 {-12+k*11}", HAIR)
    q.shape("M-9 -74 L-7 -88 7 -88 9 -74", CONTOUR)
    q.ring(0, -6, 38, CONTOUR)
    q.ring(0, -6, 30, CONTOUR)
    for i in range(12):
        q.at(0, -6, i*30+15).dot(0, -34, CONTOUR)
    q.hatch(arc(0, -6, 29, 0, 360), 0, 4.6)
    for x, y, k in ((-10, -12, 1), (10, 0, .85), (-6, 10, .7)):
        f = q.at(x, y, -10, k)
        f.shape("M-13 0 S-4 -7 6 -1 L14 -6 12 0 14 6 6 1 S-4 7 -13 0", FINE)
        f.dot(-7, -1, FINE)
    q.cut("M6 -88 S30 -112 62 -92 88 -90 94 -102", BOLD, 1, .8)
    for i, s in enumerate(q.along("M6 -88 S30 -112 62 -92 88 -90 94 -102", 7, 6)):
        s.line("M0 -4 L0 4", FINE)
    for x, y, r in ((-84, -40, 6), (-92, -60, 4), (-80, -76, 3)):
        q.ring(x, y, r, FINE)


def ropeway(p):
    """A cable car crosses between two lattice masts above the fog."""
    q = p.at(128, 128)
    q.line("M-108 -66 Q0 -38 108 -78", CONTOUR)
    q.line("M-108 -58 Q0 -26 108 -70", FINE)
    for x, y, k in ((-72, -56, 1), (76, -67, .84)):
        t = q.at(x, y, 0, k)
        t.line("M-6 0 L-19 112 M6 0 L19 112", CONTOUR)
        for i in range(7):
            u, v = i/7, (i+1)/7
            a, b = 6+13*u, 6+13*v
            t.line(f"M{-a} {112*u} L{a} {112*u}", FINE)
            t.line(f"M{-a} {112*u} L{b} {112*v} M{a} {112*u} L{-b} {112*v}", HAIR)
        t.line("M-17 0 L17 0", BOLD)
        for d in (-14, 14):
            t.ring(d, -3, 4, FINE)
    c = q.at(2, -46)
    c.line("M0 0 L0 30", CONTOUR)
    c.ring(-7, 1, 4.5, CONTOUR)
    c.ring(7, 1, 4.5, CONTOUR)
    c.shape("M-28 34 Q0 22 28 34 L32 44 32 74 S30 84 20 84 L-20 84 S-30 84 -32 74 L-32 44", CONTOUR)
    c.line("M-32 44 L32 44 M-32 66 L32 66", FINE)
    for x in (-21, 0, 21):
        c.shape(f"M{x-8} 47 L{x+8} 47 {x+8} 63 {x-8} 63", FINE)
    c.hatch("M13 47 L29 47 29 63 13 63", -50, 4)
    c.ribs("M31 68 S30 82 20 83", "M10 68 L8 83", 6, 0, .9)
    c.solid("M-3 63 L-3 56 S0 48 3 56 L3 63")
    for i in range(5):
        y = 62+i*8
        u, v = -104+i*7+(i % 2)*10, 100-i*11
        q.cut(f"M{u} {y} S{u+30} {y-9} {u+62} {y} {v-40} {y+5} {v} {y-3}", FINE if i % 2 else CONTOUR, .2, .2)


def gramophone(p):
    """A horn gramophone whose tone turns into small birds of dots."""
    q = p.at(118, 134)
    q.shape("M-58 54 L62 54 68 84 -64 84", CONTOUR)
    q.shape("M-66 84 L70 84 70 92 -66 92", CONTOUR)
    q.ribs("M63 58 L67 82", "M30 58 L32 82", 6, 0, .9)
    q.shape("M-46 61 L-6 61 -4 77 -48 77", FINE)
    coil(q.at(-26, 69), 6, 1.4, FINE)
    q.shape(arc(-4, 46, 48, 0, 360, .2), CONTOUR)
    q.line(arc(-4, 45, 34, 0, 360, .2), HAIR)
    q.line(arc(-4, 45, 22, 0, 360, .2), HAIR)
    q.disc(-4, 45, 3)
    q.line("M66 66 L82 66 82 76 92 76", CONTOUR)
    q.disc(93, 76, 4)
    q.cut("M54 52 S66 22 50 4 26 10 22 34 L18 42", BOLD, 1, .8)
    horn = "M50 6 S34 -12 10 -22 -34 -34 -46 -54 L38 -96 S46 -66 52 -44 64 -14 62 8"
    q.shape(horn)
    mouth = [complex(-4, -75)+(complex(47*cos(a), 17*sin(a))*complex(cos(-.46), sin(-.46)))
             for a in [i*tau/60 for i in range(61)]]
    q.ribs("M60 -8 S50 -44 40 -88", "M50 4 S16 -26 -30 -44", 13, 0, .42)
    for a, b in ((-24, 46), (-2, 50), (20, 54)):
        q.cut(f"M{a} {-52-(a+24)*.6} S{a*.4+30} {-26-(a+24)*.2} {b} 2", FINE, .8, .3)
    q.shape(mouth, CONTOUR)
    q.line([complex(-4, -75)+(z-complex(-4, -75))*.78 for z in mouth], FINE)
    q.hatch([complex(-4, -75)+(z-complex(-4, -75))*.78 for z in mouth], 62, 4.4)
    for x, y, k in ((-62, -72, 1), (-84, -50, .8), (-78, -92, .8), (-54, -100, .7)):
        q.at(x, y, -14, k).cut("M-11 -4 S-5 -9 0 0 S5 -10 12 -6", CONTOUR, .3, .3)
    q.points("M-54 -62 S-74 -58 -94 -36", 6)


SHEET = [
    ("Unruh", 190, balance), ("Verlorene Zeiger", 185, hours), ("Räderfall", 200, cascade),
    ("Sextant", 185, sextant), ("Westmolenlicht", 215, beaconlight), ("Giebelzeile", 240, gables),
    ("Schneckentreppe", 170, stair), ("Kupferhelm", 185, diver), ("Drahtseil", 215, ropeway),
    ("Trichterlied", 185, gramophone),
]
