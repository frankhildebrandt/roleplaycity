"""Raised Baudi lettering. The carpenter's square, roof and five letters are custom outlines."""

from math import cos, pi, sin

import greenware as gw
from examples.glow import sign


def arc(x, z, r, start, end, steps):
    angles = (pi/180*(start + (end-start)*i/steps) for i in range(steps+1))
    return [(x+r*cos(a), z+r*sin(a)) for a in angles]


def initial(n):
    outline = [(0, 0), *arc(.495, .277, .277, -90, 61, n),
               *arc(.478, .74, .26, -59, 90, n), (0, 1)]
    lower = [(.235, .204), *arc(.423, .307, .103, -90, 90, n), (.235, .41)]
    upper = [(.235, .596), *arc(.399, .696, .1, -90, 90, n), (.235, .796)]
    return outline, lower, upper


def bowl(n, ascender):
    outline = [(.533, 0), (.749, 0), (.749, ascender), (.533, ascender),
               (.533, .662), *arc(.353, .366, .365, 61, 299, n*2), (.533, .071)]
    return outline, arc(.371, .366, .164, 0, 360, n*2)[:-1]


def lower_u(n):
    return [*arc(.36, .34, .36, 180, 360, n), (.72, .72), (.49, .72),
            *arc(.36, .345, .13, 360, 180, n), (.13, .72), (0, .72)]


def schriftzug(m):
    """The bottom of the letters sits on the origin, the back on the mounting surface."""
    n = (14, 8, 5)[m.lod]

    def letter(x, *contours, paint="white", depth=.165):
        def extrude(points, inset):
            outline = [((u+x-2.42)*2.12, v*2.12) for u, v in points]
            return gw.loft([outline], depth+2*inset, axis="-y", at=(0, inset, 0))

        shape = extrude(contours[0], 0)
        if len(contours) > 1:
            shape = gw.cut(shape, *(extrude(hole, .03) for hole in contours[1:]))
        m.add(sign(paint), shape)

    letter(0, [(0, .52), (.506, 1.028), (1.014, .52), (.851, .36),
               (.506, .704), (.161, .36)][::-1], paint="gold", depth=.205)
    letter(0, [(.17, 0), (.17, .277), (.386, .495), (.386, .211), (.844, .211),
               (.844, 0)][::-1], paint="gold", depth=.205)
    letter(0, [(.502, .312), (.502, .516), (.706, .312)][::-1], paint="white")
    letter(1.245, *initial(n))
    letter(2.107, *bowl(n, .723))
    letter(2.956, lower_u(n))
    letter(3.768, *bowl(n, 1.012))
    letter(4.628, [(0, 0), (.235, 0), (.235, .722), (0, .722)])
    letter(4.628, arc(.118, .925, .136, 0, 360, 2*n)[:-1], paint="gold", depth=.205)
    if m.lod == 0:
        for i in range(4):
            m.box(sign("honey"), ((.453+.101*i-2.42)*2.12, -.207, .359), (.031, .016, .18 if i%2 else .11))
