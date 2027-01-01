"""Flags from a hand's breadth up to the length of a carport."""

from math import cos, pi, sin

import greenware as gw

from colours import BLACK, GOLD, RED, WHITE
from cloth import sheet
from prints import blue_tarp, flag


def giant(m):
    """Seven metres of flag over the gutter, with a folded tarp at its end. The hem rests on the ground."""
    sheet(m, flag, (-.62, -.02, 2.86), (7.36, 2.72), None, 6, .055, .3, cells=(64, 18), sag=.03)
    sheet(m, blue_tarp, (3.76, -.03, 2.88), (1.44, 2.8), None, 2, .05, .24, cells=(18, 16), tiles=(1, 2))
    if not m.near:
        return
    # The surplus cloth lies in a loose roll on the paving.
    n = 40 if m.fine else 14
    path = [(-4.28+7.3*i/n, -.33-.035*sin(i*.9), .07+.022*sin(i*1.7)) for i in range(n+1)]
    m.rail(GOLD, path, .075, sides=10)
    m.rail("#E9B90A", [(x, y-.09, z-.03) for x, y, z in path], .052, sides=8)


def hung(m):
    """A garden flag on two corners, 1.5 by 0.9 metres. The origin lies at the middle of its upper edge."""
    sheet(m, flag, (0, 0, 0), (1.5, .9), None, 3, .022, .05, cells=(24, 10), sag=.02)
    m.box(WHITE, (-.755, -.01, -.45), (.025, .012, .9))


def small(m, at, size, tilt):
    """One printed flag of fabric, bent by its own weight."""
    w, h = size
    n = 6 if m.fine else 2
    points, uv, faces = [], [], []
    c, s = cos(tilt), sin(tilt)
    for i in range(n+1):
        u = i/n
        for v in (0, 1):
            x, z = u*w, -v*h - .22*w*u*u
            points.append((x*c, -x*s - .018*sin(pi*2*u), z))
            uv.append((u, v))
    for i in range(n):
        a = 2*i
        faces.extend(((a, a+1, a+2), (a+2, a+1, a+3)))
    m.put(flag, gw.mesh(points, faces, uv0=uv, two_sided=True, at=at))


def pole(m):
    """Six paper flags on a striped stick. It leans against a post."""
    for i in range(6):
        m.disc((BLACK, RED, GOLD)[2-i % 3], (0, 0, .36+i*.28), .008, .28, sides=8)
    for i in range(6):
        small(m, (.004, -.004, 2.06-i*.29), (.2, .13), .5 if i % 2 else .15)


def fence(m):
    """One panel of double-bar mesh, 2.5 by 1.2 metres, with a pair of posts."""
    for x in (-1.25, 1.25):
        m.box("#353B3E", (x, 0, .64), (.05, .05, 1.28), .004)
    bars = (44, 20, 8)[m.lod]
    for i in range(bars):
        m.box("#353B3E", ((i+.5)/bars*2.44-1.22, 0, .64), (.006 if m.near else .01, .006, 1.2))
    for i in range(7 if m.near else 3):
        z = .06+1.17*i/(6 if m.near else 2)
        for side in (-1, 1) if m.fine else (0,):
            m.box("#353B3E", (0, side*.007, z), (2.46, .008, .008))
    m.solid("fence", (0, 0, .64), (2.55, .06, 1.28))
