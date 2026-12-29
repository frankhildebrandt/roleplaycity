"""Small fixed patches of escaped garden plants, with a folded leaf and a solid distant core."""

from math import cos, sin, tau
from random import Random

import greenware as gw

from examples.woodland.materials import CREAM, GOLD

GREEN = ("#335032", "#546832", "#647F40", "#7A9945", "#89A243")


def leaf(m, colour, start, end, width):
    """Two inclined sides catch different light, even at grazing angles."""
    x, y, z = start
    u, v, w = end
    a, b, h = (x+u)/2, (y+v)/2, (z+w)/2
    pts = [start, (a+width, b, h+width*.22), end, (a-width, b, h-width*.22),
           (a, b-width*.62, h)]
    faces = [(4, i, (i+1) % 4) for i in range(4)]
    m.put(colour, gw.mesh(pts, faces + [(0, 3, 2), (0, 2, 1)], crease_deg=49))


def vine(m, path, width, colour):
    """A triangular core follows every bend without a stack of intersecting spheres."""
    points, faces = [], []
    for i, (x, y, z) in enumerate(path):
        w = width*(.76+.225*sin(2.2*i))
        points.extend([(x-w, y, z), (x, y-w*.8, z), (x+w, y, z)])
        if i:
            for j in range(3):
                a, b = 3*(i-1)+j, 3*(i-1)+(j+1)%3
                faces.extend(((a, b, a+3), (b, b+3, a+3)))
    if path[0][2] > path[-1][2]:
        faces = [f[::-1] for f in faces]
    m.put(colour, gw.mesh(points, faces, crease_deg=44))


def ivy(m):
    """Three stems share an anchor and spread out above the post."""
    for j in range(3):
        size = (19, 13, 17)[j] // (1, 2, 4)[m.lod] + 1
        path = []
        for i in range(size):
            f = i/(size-1)
            x = (j-1)*f*.63 + .12*sin(12*f+j) + max(0, f-.6)*.71
            z = (3.17, 2.24, 2.832)[j]*f
            path.append((x, -.114-.052*sin(8*f), z))
        vine(m, path, (.168, .225, .343)[m.lod], GREEN[j])
        if m.near:
            for i, (x, y, z) in enumerate(path[1:]):
                for s in (-1, 1):
                    at = (x+s*(.241+.064*cos(i+3*s)), y-.162+.09*cos(i+j),
                          z-(.297 if m.fine else .486)+.106*sin(3*i+s))
                    leaf(m, GREEN[1+(i+2*j+s)%4], (x, y, z), at, .145 if m.fine else .192)


def bloom(m, colour, x, y, z):
    """Five folded petals meet a raised centre, with only fifteen triangles per flower."""
    rim = []
    for i in range(10):
        a = i*tau/10
        radius = .045 if i%2 else .104
        rim.append((x+radius*cos(a), y+radius*sin(a), z+radius*(.37+.53*sin(a))))
    m.put(colour, gw.mesh([(x, y, z)] + rim, [(0, i+1, 1+(i+1)%10) for i in range(10)],
                          two_sided=True, crease_deg=52))
    if m.fine:
        m.put(GOLD, gw.mesh([(x, y-.011, z+.037)] + rim[1::2],
                            [(0, i+1, 1+(i+1)%5) for i in range(5)], crease_deg=55))


def meadow(m):
    """Flower spires and bent leaves stay low enough to see the hive entrances behind them."""
    rng = Random(749)
    for i in range(8):
        x, y = -.854+i*.242, rng.uniform(-.135, .134)
        m.oval(GREEN[i%3], (x, y, .122), (.283, .247, .16), sides=5)
        if not m.near:
            continue
        for j in range(2 if m.fine else 1):
            t = i+tau*j/2
            a, b = .21*sin(t), .188*cos(t)
            u, v, h = x+a, y+b, rng.uniform(.32, .655)
            colour = ("#BF93CE", CREAM, "#EBB244", "#CC7191")[(i+j)%4]
            if m.fine:
                vine(m, [(x, y, .125), (u, v, h)], .022, GREEN[i%3])
                for k in (-1, 1):
                    leaf(m, GREEN[(i+j+k)%5], (x, y, .087), (x+a+.168*k, y+b, h*.712), .08)
            else:
                leaf(m, GREEN[(i+j)%5], (x, y, .084), (u, v, h), .098)
            bloom(m, colour, u, v, h)
    if not m.near:
        for i in range(3):
            m.oval((CREAM, GOLD, "#CC7191")[i], ((i-1)*.52, -.1, .32), (.18, .144, .118), sides=5)


models = {"wald_efeu": ivy, "wald_blumen": meadow}
