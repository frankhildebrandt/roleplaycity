"""Pantile roof, white wind boards, brick stack and a narrow Frisian gable over the porch."""

from math import atan, cos, degrees, hypot, pi, sin

import greenware as gw

from finishes import CHALK, CLAY, GOLD, GREEN, HONEY, INK, LINEN, WALNUT, ZINC, pantiles
from walls import COTTAGE


def triangle(m, colour, a, b, c):
    m.put(colour, gw.mesh([a, b, c], [(0, 1, 2)]))


def slope(m, points, uv):
    m.put(pantiles, gw.mesh(points, [(0, 1, 2), (0, 2, 3)], uv0=uv))


def dormer(m):
    """The short ridge meets the main pitch. Give the open porch a lined underside."""
    gable = [(0, -1.286, 4.93), (-1.84, -1.286, 2.92), (1.84, -1.286, 2.92)]
    triangle(m, GREEN, *gable)
    m.box(CHALK, (0, -.643, 2.884), (3.462, 1.286, .068))
    for side in (-1, 1):
        a = 1.91*side
        pts = [(0, -1.445, 5.025), (a, -1.445, 2.925), (a, -.56, 2.925), (0, 2.78, 5.025)]
        uv = [(0, 0), (0, 1.95), (.55, 1.95), (2.64, 0)]
        slope(m, pts[::side], uv[::side])
        m.box(CHALK, (.99*side, -1.48, 3.88), (.124, .132, 2.78), turn=(0, -side*42.29, 0))
        m.box(GREEN, (side*1.789, -.689, 2.88), (.116, 1.378, .102))
        if m.near:
            m.box(HONEY, (side*.932, -1.553, 3.941), (.029, .014, 2.72), turn=(0, -side*42.29, 0))
            m.box(WALNUT, (side*.936, -1.295, 3.828), (.114, .14, 2.646), turn=(0, -side*42.29, 0))
    m.box(CHALK, (0, -1.492, 4.91), (.116, .14, .654))
    m.disc(CHALK, (0, -1.358, 3.642), .514, .14, "+y", 40)
    m.disc(INK, (0, -1.441, 3.642), .43, .033, "+y", 40)
    if m.near:
        m.disc(GOLD, (0, -1.474, 3.642), .125, .042, "+y", 20)
        for i in range(8):
            angle = pi*i/4
            m.box(CHALK, (.276*sin(angle), -1.474, 3.642+.276*cos(angle)),
                  (.033, .031, .313), turn=(0, degrees(angle), 0))
    if m.fine:
        m.oval(GOLD, (0, -1.492, 5.273), (.104, .104, .121))
        for i in range(8):
            m.box(CHALK, ((i-3.5)*.406, -1.327, 2.949), (.109, .114, .136))


def stack(m):
    """Centre the stack over the cast iron stove in the sitting room."""
    m.box(CLAY, (2.17, 5.43, 6.79), (.71, .66, 1.35))
    m.box(INK, (2.17, 5.43, 7.437), (.846, .798, .128))
    if m.near:
        m.box(WALNUT, (2.17, 5.43, 7.32), (.786, .716, .074))
        for x in (2, 2.34):
            m.disc(CLAY, (x, 5.43, 7.658), .123, .314, sides=14)
            m.disc(INK, (x, 5.43, 7.802), .146, .056, sides=14)
    if m.fine:
        for i in range(7):
            m.box("#BC7655", (2.17, 5.43, 6.561+.105*i), (.718, .669, .015))


def roof(m):
    at, size = (0, 5.2, 2.97), (13.2, 10.4, .10)
    m.panel(LINEN, (0, 5.2, COTTAGE), 14.08, 11.52, (90, 0, 0))
    m.solid("ceiling", at, size)
    length = hypot(5.76, 3.63)
    pitch = degrees(atan(3.63/5.76))
    for side in (-1, 1):
        y = 5.2 + side*5.76
        start, end = 7.04*side, -7.04*side
        slope(m, [(start, y, 2.92), (end, y, 2.92), (end, 5.2, 6.55), (start, 5.2, 6.55)],
              [(0, 4.4), (7.8, 4.4), (7.8, 0), (0, 0)])
        m.box(GREEN, (0, y, 2.828), (14.085, .108, .184))
        x = side*6.6
        triangle(m, GREEN, (x, 5.2+5.76*side, COTTAGE), (x, 5.2, 6.55), (x, 5.2-5.76*side, COTTAGE))
        for sky in (-1, 1):
            m.box(CHALK, (side*7.04, 5.2+sky*2.93, 4.634), (.16, length-.035, .194),
                  turn=(-sky*pitch, 0, 0))
        if m.near:
            m.disc(ZINC, (0, y+side*.084, 2.855), .079, 14.14, "+x", 12)
            m.box(CHALK, (x+side*.029, 5.2, 3.026), (.058, 10.424, .139))
            m.disc(CHALK, (side*6.631, 5.2, 4.43), .601, .064, "+x", 36)
            m.disc(INK, (side*6.686, 5.2, 4.43), .514, .049, "+x", 36)
            for i in range(7):
                m.box(ZINC, (side*6.738, 5.2, 4.04+.13*i), (.056, 1.015-.041*(i-3)**2, .049))
        if m.fine:
            for i in range(21):
                h = 3.23-abs(i-10)*.291
                m.box("#326559", (x+side*.015, .58+.462*i, 3.101+h/2), (.033, .029, h))
    m.disc(INK, (0, 5.2, 6.547), .107, 14.208, "+x", 16)
    dormer(m)
    stack(m)
