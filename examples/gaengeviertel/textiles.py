"""An old rope sampler and a pair of gathered cotton curtains."""

from functools import lru_cache
from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from signs import age, plaque, text
from surfaces import BEAM, BRASS, CREAM, HEMP, OAK, OXIDE, PETROL, SOAP


@lru_cache
def sampler():
    cloth = Image.new("RGB", (432, 280), PETROL)
    d = ImageDraw.Draw(cloth)
    d.rectangle((6, 6, 425, 273), outline=BRASS, width=2)
    text(d, (216, 37), "D I E   R E E P S C H L Ä G E R", 21, CREAM, 1)
    for i, label in enumerate(("I", "II", "III")):
        x = i*136+80
        d.line((x-55, 62, x+55, 62), BRASS)
        text(d, (x, 240), label, 21, CREAM)
    return age(cloth, 512)


def knots(m):
    plaque(m, sampler, 1.85, 1.24, BEAM)
    if not m.near:
        return
    n = 28 if m.fine else 16
    for i, colour in enumerate((CREAM, HEMP, SOAP)):
        x = .573*(i-1)
        m.disc(BRASS, (x, -.133, .877), .026, .126, "+y", 10)
        m.disc(OAK, (x, -.196, .877), .048, .022, "+y", 12)
        cord = []
        for j in range(n+1):
            t = (j/n-.5)*tau
            if i == 0:
                u, v, h = .146*sin(t), .018*sin(2*t), .276*cos(t)
            elif i == 1:
                u, v, h = .151*sin(2*t), .034*sin(t), .281*cos(t)
            else:
                u, v, h = .161*sin(2*t), .031*sin(3*t), .285*cos(2*t)
            cord.append((x+u+.023*t, -.153+v, .603+h))
        m.rail(colour, cord, .024, sides=6)
        if m.fine:
            for a, b, c in (cord[0], cord[-1]):
                m.disc(OXIDE, (a, b, c), .027, .063, sides=8)


def panel(m, side):
    columns = (12, 8, 4)[m.lod]
    rings = [(0, .733, .37), (.448, .877, .158), (1.087, .762, .375), (1.584, .68, .487)]
    for face in (-1, 1):
        points, triangles = [], []
        for j, (h, centre, width) in enumerate(rings):
            for i in range(columns+1):
                u = i/columns
                x = side*centre+(u-.5)*width
                y = .038*(-1)**i+face*.005
                points.append((x, y, h))
                if i and j:
                    v = len(points)-1
                    p, q = v-columns-2, v-columns-1
                    triangles.extend([(p, q, v), (p, v, v-1)])
        if face > 0:
            triangles = [f[::-1] for f in triangles]
        m.put(CREAM, gw.mesh(points, triangles))
    m.box(PETROL, (.877*side, 0, .448), (.183, .099, .071), .017)
    if m.near:
        m.disc(BRASS, (.877*side, -.052, .448), .021, .016, "+y", 10)


def curtains(m):
    m.disc(OAK, (0, 0, 1.587), .026, 2.063, "+x", 12)
    for side in (-1, 1):
        panel(m, side)
        if m.near:
            m.oval(BRASS, (side*1.034, 0, 1.587), (.059, .048, .048), sides=9)
            m.disc(OAK, (side*.943, .074, 1.581), .021, .177, "+y", 10)
        if m.fine:
            for i in range(5):
                m.disc(BRASS, (side*(.463+i*.103), 0, 1.587), .038, .017, "+x", 12)
