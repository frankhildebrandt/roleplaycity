"""The chair of Tidebound: bent ash, a fan of spindles and a linen cushion. The front faces -Y."""

from functools import partial
from math import cos, pi, radians, sin

import greenware as gw
import numpy as np

from flora import Bouquet
from prints import BRASS, LINEN, ash


def grained(part, along):
    """Lay the grain of the print along the longest run of a part."""
    other = [i for i in range(3) if i != along]
    part.uv0[:, 0] = part.positions[:, along]
    part.uv0[:, 1] = part.positions[:, other[0]]+.6*part.positions[:, other[1]]
    return part


def limb(m, path, radius, tip):
    """A turned leg or spindle that tapers towards its end."""
    a, b = (np.array(p, float) for p in path)
    n = m.sides(8)
    ring = [(cos(2*pi*i/n), sin(2*pi*i/n)) for i in range(n)]
    part = m.put(ash, gw.loft([[(radius*x, radius*y) for x, y in ring], [(tip*x, tip*y) for x, y in ring]],
                              path=[tuple(a), tuple(b)], crease_deg=60))
    return grained(part, 2)


def crest(m):
    """The bent rail that carries the spindles."""
    n = (12, 6, 3)[m.lod]
    points = []
    for i in range(n+1):
        a = radians(-34+68*i/n)
        points.append((.42*sin(a)/sin(radians(34))*.56, .31-.16*(1-cos(a))*2.4, .925+.045*cos(3*a/2)))
    grained(m.put(ash, gw.sweep((.03, .075), points, up=(0, 0, 1), crease_deg=40)), 0)


def chair(m, posy=False):
    """Seat height 46 cm with the cushion. An aisle chair carries a small bunch on its outer side."""
    seat = gw.cylinder(.235, .028, at=(0, -.005, .405), sides=m.sides(28))
    grained(m.put(ash, gw.bevel(seat, .006, segments=1) if m.fine else seat), 0)
    m.put(LINEN, gw.ellipsoid(.222, .222, .034, at=(0, -.01, .437), segments=m.sides(24), rings=6 if m.fine else 4))
    for x, y in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        limb(m, ((x*.155, y*.15, .41), (x*.205, y*.205-.01*y, 0)), .018, .012)
    crest(m)
    for i in range(7 if m.near else 3):
        t = (i-3)/3 if m.near else i-1
        limb(m, ((t*.165, .175-.045*t*t, .425), (t*.215, .305-.06*t*t, .93)), .0095, .0075)
    if m.near:
        for y in (-.175, .175):
            m.rail(BRASS, [(-.178, y, .2), (.178, y, .2)], .006, sides=6)
    if posy:
        flowers = Bouquet(m, 5)
        flowers.posy((.25, .2, .8), .11, 6, 20, (.9, .2, .5))
        for i in range(8 if m.near else 2):
            flowers.leaf((.24+.01*sin(i*2), .2, .72-.045*i), (.3*sin(i*3), .2, -.9), .09)
        flowers.bind()
    m.solid("chair", (0, .05, .48), (.46, .54, .96))


aisle = partial(chair, posy=True)
