"""An open detergent box with a ripped spout, punched logo and loose granules."""

from math import cos, sin, tau

import greenware as gw

from carton_print import wrapper
from paint import AQUA, GOLD, LINEN, MINT, WHITE


def shell(m):
    """Fold a single printed strip around mitred corners. Return the torn lip down to the fill."""
    tear = [(.022, .288), (.032, .269), (.045, .271), (.058, .249), (.072, .255), (.096, .252)]
    if not m.fine:
        tear = [tear[0], tear[3]]
    r = .003 if m.fine else 0
    edge = [(-.104, .06-r, .288, r), (-.104, -.06+r, .288, .12-r)]
    if m.fine:
        edge.append((-.101, -.06, .288, .123))
    edge.extend((x, -.06, h, x+.224) for x, h in tear)
    if m.fine:
        edge.extend([(.101, -.06, .259, .325), (.104, -.057, .26, .331), (.104, -.024, .274, .364),
                     (.104, .057, .288, .445), (.101, .06, .288, .451), (-.101, .06, .288, .653)])
    else:
        edge.extend([(.104, -.06, .26, .328), (.104, .06, .288, .448)])
    edge.append((*edge[0][:3], .656))

    outside, inside, uv, faces = [], [], [], []
    for i, (x, y, h, length) in enumerate(edge):
        u = length/.656
        uv.extend(((u, 432/512), (u, (432-1500*h)/512)))
        outside.extend(((x, y, 0), (x, y, h)))
        inside.extend(((x*.982, y*.968, .221), (x*.982, y*.968, h)))
        if i:
            j = 2*i
            faces.extend(((j-2, j, j+1), (j-2, j+1, j-1)))
    m.put(wrapper, gw.mesh(outside, faces, uv0=uv, crease_deg=38))
    m.put("#b18b5f", gw.mesh(inside, [(a, c, b) for a, b, c in faces], crease_deg=38))
    lip = [p for pair in zip(outside[1::2], inside[1::2]) for p in pair]
    m.put(LINEN, gw.mesh(lip, faces))
    floor = [(0, 0, 0)] + outside[::2]
    fill = [(-.028, -.002, .239)] + inside[::2]
    fan = [(0, i, i+1) for i in range(1, len(fill)-1)]
    m.put(LINEN, gw.mesh(floor, [(a, c, b) for a, b, c in fan]))
    grains = [((96+x*850)/984, (472-y*600)/512) for x, y, _ in fill]
    m.put(wrapper, gw.mesh(fill, fan, uv0=grains))


def emboss(m):
    """Raise a narrow annulus from the front around the printed shirt, leaving the image visible."""
    n = 32 if m.fine else 16
    points, faces = [], []
    for i in range(n):
        angle = tau*i/n
        for radius, depth in ((.051, 0), (.053, .0018), (.055, 0)):
            points.append((radius*cos(angle), -.06-depth, .18267+radius*sin(angle)))
        for j in (3*i, 3*i+1):
            k = (j+3) % (3*n)
            faces.extend(((j, j+1, k), (k, j+1, k+1)))
    m.put(GOLD, gw.mesh(points, faces, crease_deg=38))


def carton(m):
    """The back flap is open. The ragged front and the bent side reveal the powder inside."""
    shell(m)
    flap = [(-.1, 0), (.1, 0), (.1, .037), (.085, .032), (.071, .049),
            (.062, .045), (.054, .061), (-.095, .061), (-.1, .051)]
    if not m.fine:
        flap = [flap[i] for i in (0, 1, 2, 6, 8)]
    m.put(LINEN, gw.loft([flap], .002, turn=(64, 0, 0), at=(0, .06, .288)))
    flap = [(-.1, 0), (.022, 0), (.035, .017), (.011, .031), (.016, .041), (-.099, .046)]
    m.put(MINT, gw.loft([flap], .002, turn=(13, 0, 0), at=(0, -.06, .288)))
    if m.near:
        emboss(m)


def spill(m):
    """A pinch of different-sized clumps, each standing on a flat triangular base."""
    grains = [(0, 0, 2.8), (44, -16, 1.5), (-40, 4, 1.2), (-28, 11, 1.4), (29, -7, 1.6),
              (-4, -5, 2.3), (6, 3, 1.3), (17, -3, 1.7), (9, -5, 1.9), (-11, 6, 2.2),
              (-15, 14, 1.2), (4, 11, 1.7), (-21, -2, 1.1), (2, 5, 1.1), (-8, 1, 1.4)]
    for i, (x, y, radius) in enumerate(grains[:(15, 7, 3)[m.lod]]):
        r = radius / 1000
        colour = AQUA if i in (1, 6, 12) else WHITE if i % 3 else "#ede8d3"
        base = [(r*cos(a+i), r*sin(a+i)) for a in (0, tau/3, 2*tau/3)]
        cap = [(u*.56, v*.56) for u, v in base]
        m.put(colour, gw.loft([base, cap], r*1.35, at=(x/1000, y/1000, 0)))
