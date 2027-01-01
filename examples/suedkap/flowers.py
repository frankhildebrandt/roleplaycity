"""A hanging basket of yellow petunias on the downpipe."""

from math import cos, sin, sqrt, tau
from random import Random

import greenware as gw

from banners import small
from colours import LEAF, LEAFDARK, PETAL, SOOT, WHITE


def blossom(m, at, normal, radius):
    """Five joined lobes open like a funnel towards their normal."""
    x, y, z = normal
    side = (-y, x, 0) if abs(z) < .9 else (1, 0, 0)
    size = sqrt(sum(v*v for v in side)) or 1
    u = tuple(v/size for v in side)
    w = (y*u[2]-z*u[1], z*u[0]-x*u[2], x*u[1]-y*u[0])
    n = 10 if m.fine else 5
    points = [tuple(a-.35*radius*b for a, b in zip(at, normal))]
    for i in range(n):
        a = tau*i/n
        r = radius*(1 if i % 2 == 0 or not m.fine else .8)
        points.append(tuple(p + r*(cos(a)*b+sin(a)*c) for p, b, c in zip(at, u, w)))
    faces = [(0, 1+i, 1+(i+1) % n) for i in range(n)]
    m.put(PETAL, gw.mesh(points, faces, two_sided=True, crease_deg=70))


def basket(m):
    """Foliage falls over the rim of a small pot. The bracket meets the pipe at the origin."""
    cx, cy, cz = 0, -.3, -.12
    m.rail(SOOT, [(0, 0, .12), (0, -.3, .16), (0, -.3, .1)], .008, .03, 6)
    m.lathe(SOOT, (cx, cy, cz-.1), [(0, 0), (.09, 0), (.13, .15), (.12, .15)], 18)
    count = (34, 14, 5)[m.lod]
    for i in range(count):
        t = (i+.5)/count
        a, h = i*2.39996, 1-1.72*t
        r = sqrt(max(0, 1-h*h))
        reach = .22+.03*sin(i*3.1)
        at = (cx+reach*r*cos(a), cy+reach*r*sin(a), cz+.03+.24*h)
        size = (.075, .1, .2)[m.lod]
        m.oval(LEAF if i % 3 else LEAFDARK, at, (size, size, size*.62), (30*sin(i), 30*cos(i), 50*i), 7)
    flowers = (88, 34, 10)[m.lod]
    chance = Random(7)
    for i in range(flowers):
        a, h = chance.uniform(0, tau), chance.uniform(-.85, 1)
        r = sqrt(max(0, 1-h*h))
        normal = (r*cos(a), r*sin(a), h)
        tilt = tuple(v+chance.uniform(-.35, .35) for v in normal)
        size = sqrt(sum(v*v for v in tilt))
        reach = chance.uniform(.25, .31)
        blossom(m, (cx+reach*normal[0], cy+reach*normal[1], cz+.03+reach*1.02*h), tuple(v/size for v in tilt), (.047, .07, .12)[m.lod]*chance.uniform(.72, 1.12))
    if m.near:
        m.disc(WHITE, (.03, cy, cz+.36), .004, .3, sides=6)
        small(m, (.034, cy, cz+.5), (.17, .11), .3)
