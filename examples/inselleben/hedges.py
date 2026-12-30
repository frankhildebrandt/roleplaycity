"""Two metres forty of fieldstone bank planted with a dense, untrimmed rose hedge."""

from math import cos, pi, sin, tau
from random import Random

import greenware as gw
import numpy as np
from greenware.geom import profile_circle

from .flowers import BLUSH, CORAL, PINK, RED, axes, bloom, foliage, leaf, rose_print
from .stonework import wall


def surface(x, a, phase):
    """Return a point and growth direction on the same broad crown for all LODs."""
    end = max(0, (abs(x)-.99)*4.6)
    ripple = .029*sin(12*x+3*a+phase) + .018*cos(18*x-5*a)
    depth = .273 + ripple - .13*end
    height = .321 + .066*cos(7*x+phase) + ripple - .076*end
    centre = .019*sin(8*x+phase)
    point = np.array([x, centre-depth*cos(a), .576 + (height if sin(a)>0 else .389)*sin(a)])
    normal = np.array([.22*sin(7*x+phase), -cos(a), sin(a)])
    return point, normal / np.linalg.norm(normal)


def crown(m, red, phase):
    cols, rows = ((30, 14), (16, 8), (8, 5))[m.lod]
    points, uv, faces = [], [], []
    for i in range(cols+1):
        x = (i/cols-.5)*2.304
        for j in range(rows+1):
            a = -.94+(pi+1.88)*j/rows
            p, _ = surface(x, a, phase)
            points.append(p)
            uv.append((i/cols, j/rows))
            if i and j:
                k = len(points)-1
                faces.extend(((k-rows-2, k-1, k), (k-rows-2, k, k-rows-1)))
    for start, step in ((0, 1), (len(points)-1, -1)):
        tip = len(points)
        points.append((-step*1.198, 0, .54))
        uv.append((.5, .5))
        for j in range(rows+1):
            p = points[start+j*step]
            points.append(p)
            uv.append((.5+.47*p[1], .5+.72*(p[2]-.54)))
            if j:
                faces.append((tip, tip+j, tip+j+1))
    m.put(foliage(red, m.fine), gw.mesh(points, faces, uv0=uv, crease_deg=48))


def bud(m, at, normal, radius, colours, turn):
    """Fold a younger flower around a narrow, tilted tip, with a green calyx below."""
    u, v, n = axes(normal, turn)
    points = [at-.82*radius*n, at+radius*(.68*n+.08*u)]
    uv = [(.5, .03), (.5, .5)]
    for i in range(10):
        a = tau*i/10
        x, y = cos(a), sin(a)
        points.append(at+radius*(.56*(x*u+y*v)+(.16 if i%2 else -.13)*n))
        uv.append((.5+.47*x, .5+.47*y))
    rim = [(i+2, (i+1)%10+2) for i in range(10)]
    m.put(rose_print(colours), gw.mesh(points, [(1, a, b) for a, b in rim], uv0=uv, crease_deg=65))
    m.put("#668539", gw.mesh(points, [(0, b, a) for a, b in rim], crease_deg=65))


def sprays(m, red, phase, rng):
    """Mix solitary buds with loose sprays at different depths and stages of flowering."""
    colours = (RED, CORAL) if red else (PINK, BLUSH)
    for i in range(49):
        x = rng.uniform(-1.04, 1.04)
        a = rng.uniform(-.21, pi+.21)
        for j in range(rng.choice((1, 2, 2, 3))):
            p, n = surface(x+.082*(j-1), a+rng.uniform(-.19, .19), phase)
            at = p + n*rng.uniform(.033, .082)
            turn, radius = rng.uniform(0, tau), rng.uniform(.04, .069)
            colour = rng.choice(colours)
            if not m.fine and (j or i%2):
                continue
            flower = bud if j and (i+j)%2 else bloom
            flower(m, at, n, radius, colour, turn)
            stem = profile_circle(.003 if m.fine else .008, sides=3)
            m.put("#567130", gw.sweep(stem, [p-.114*n, at]))
            if m.fine:
                for angle in (turn+1.5, turn-1.5):
                    leaf(m, p+n*.03, angle, n, .11, i%3)
    if m.fine:
        for i in range(296):
            x = rng.uniform(-1.119, 1.119)
            p, n = surface(x, rng.uniform(-.72, pi+.72), phase)
            n[0] += rng.uniform(-.59, .59)
            leaf(m, p+n*rng.uniform(.009, .031), rng.uniform(0, tau), n,
                 rng.uniform(.084, .145), rng.randrange(3))
        for s in (-1, 1):
            for i in range(24):
                p = np.array([s*1.169, rng.uniform(-.133, .133), rng.uniform(.425, .72)])
                leaf(m, p, rng.uniform(0, tau), (s, .12, .28), rng.uniform(.079, .123), i%3)
            for i in range(38):
                x = rng.uniform(-1.12, 1.12)
                p = np.array([x, s*rng.uniform(.23, .315), rng.uniform(.32, .415)])
                leaf(m, p, rng.uniform(0, tau), (0, s, .61), rng.uniform(.085, .143), i%3)

            for i, (y, z) in enumerate(((-.123, .616), (-.09, .687), (.099, .54), (.038, .755))):
                n = (s, y*2.7, .26)
                bloom(m, np.array((s*1.157, y, z)), n, .044, colours[i%2], i*1.3)


def hedge(m, red):
    m.solid("wall", (0, 0, .413), (2.39, .741, .826))
    phase = 2.4 if red else .56
    wall(m, Random(21 if red else 31))
    crown(m, red, phase)
    if m.near:
        sprays(m, red, phase, Random(179 if red else 53))
