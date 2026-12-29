"""Gleishaken, a former tram depot with a shallow barrel roof and old inspection rails."""

from math import cos, pi, sin

from examples.gaengeviertel.surfaces import clinker
from examples.glow import lamp

from fixtures import quad, slab, wall
from paint import BONE, GOLD, INK, IRON, RUST, SAND, STEEL, TEAL, ZINC, concrete


def roof(m):
    def arch(i, y, offset=0):
        t = i*pi/segments
        return -9.83*cos(t), y, 4.93+3.03*sin(t)+offset

    segments = (20, 12, 8)[m.lod]
    for i in range(segments):
        for h, shade in ((0, TEAL), (-.18, "#808F8E")):
            points = [arch(i, .75, h), arch(i+1, .75, h), arch(i+1, 19.54, h), arch(i, 19.54, h)]
            quad(m, shade, points if h == 0 else points[::-1])
        for y in (.75, 19.54):
            edge = [arch(i, y, -.18), arch(i+1, y, -.18), arch(i+1, y), arch(i, y)]
            quad(m, RUST, edge if y < 1 else edge[::-1])
        if m.fine and i > 0:
            m.box(IRON, arch(i, 10.145), (.047, 18.81, .085))
    for sign in (-1, 1):
        m.box(IRON, (sign*9.786, 10.145, 4.865), (.133, 18.84, .203))
    for j in range(4):
        y = 1.21+j*5.9
        m.box(TEAL, (0, y, 4.66), (19.16, .21, .316))
        if not m.near:
            continue
        m.rail(IRON, [arch(i, y, -.21) for i in range(segments+1)], .119, sides=6)
        for k in range(-4, 5):
            x = k*2.08
            h = 4.76 + 2.98*(1-(x/9.83)**2)**.5
            m.box(STEEL, (x, y, (h+4.7)/2), (.092, .114, h-4.7))
            if m.fine and k:
                m.rail(IRON, [(x, y, h), (x*.75, y, 4.734)], .046, sides=5)
        m.box(IRON, (0, y, 4.5), (19.34, .32, .062))
    for i in (-1, 1):
        m.box(IRON, (i*2.79, 1.082, 5.377), (.104, .094, 1.7))
    m.solid("tie", (0, 10.1, 4.74), (19.1, 17.99, .32))


def windows(m, x):
    m.box(IRON, (x, 18.818, 3.27), (4.34, .13, 2.04))
    m.box("#708887", (x, 18.739, 3.27), (4.16, .036, 1.884))
    if m.near:
        m.box(SAND, (x, 18.735, 2.22), (4.63, .34, .114))
        for i in range(-2, 3):
            m.box(IRON, (x+i*.692, 18.7, 3.27), (.055, .061, 1.895))
        for z in (2.955, 3.585):
            m.box(IRON, (x, 18.696, z), (4.214, .078, .041))
    if m.fine:
        m.box("#4C5F63", (x-.346, 18.711, 3.901), (.636, .025, .591))


def depot(m):
    slab(m, concrete, -12, 12, 0, 22)
    wall(m, "wall", clinker, (0, 19, 2.38), (19, .32, 4.76))
    roof(m)
    for side in (-1, 1):
        windows(m, side*5.45)
        for i in range(4):
            x, y = side*9.35, 1.21+i*5.9
            m.solid(f"column_{i}_{side}", (x, y, 2.37), (.54, .58, 4.74))
            m.box(TEAL, (x, y, 2.398), (.346, .38, 4.796))
            m.box(STEEL, (x, y, .497), (.651, .663, .994))
            m.box(SAND, (x, y, 1.02), (.694, .71, .103))
            if m.near:
                for t in (-1, 1):
                    m.box(IRON, (x, y+t*.19, 2.79), (.479, .067, 3.45))
                m.rail(IRON, [(x, y, 3.41), (x-side*1.436, y, 4.64)], .101, sides=5)
                for z in (.36, .6):
                    m.box(GOLD, (x, y, z), (.661, .673, .111))
        wall(m, f"side_{side}", clinker, (side*9.35, 13.01, .741), (.257, 11.84, 1.482), True)
        m.box(SAND, (side*9.35, 13.01, 1.521), (.392, 11.96, .098))
        m.box(TEAL, (side*2.353, 18.71, 2.266), (.21, .26, 4.532))
        for track in (-.72, .72):
            u = side*5.22+track
            m.box(IRON, (u, 9.424, -.014), (.172, 18.84, .042))
            if m.near:
                m.box(ZINC, (u, 9.424, .011), (.054, 18.84, .014))
        if m.near:
            m.box(IRON, (side*3.18, 10.06, 4.39), (.134, 17.944, .236))
            for y in (6.2, 10, 13.8):
                m.box(TEAL, (side*3.18, y, 4.254), (.531, 1.54, .16))
                m.box(lamp("#FFEFCA"), (side*3.18, y, 4.159), (.44, 1.434, .066))
            for i in range(5):
                m.box(BONE, (side*7.31, 2+i*.55, .006), (.1, .358, .009))
    m.box(IRON, (0, 18.78, 2.032), (4.58, .166, 4.064))
    m.box("#446F70", (0, 18.661, 2.025), (4.379, .112, 3.985))
    m.box(TEAL, (0, 18.671, 4.21), (4.93, .493, .433))
    if m.fine:
        for i in range(25):
            m.box(STEEL, (0, 18.598, .11+i*.158), (4.401, .031, .027))
    for i in range(2):
        m.box(IRON, (0, 7.11+i*5.9, 4.409), (9.34, .244, .184))
    for side in (-1, 1):
        m.box(TEAL, (side*5.49, 15.96, 4.393), (.16, 5.94, .233))
