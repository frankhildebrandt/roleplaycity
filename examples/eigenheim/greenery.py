"""Sea roses and an old, wind-bent apple tree for the cottage garden."""

from functools import cache
from math import cos, radians, sin, tau
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from finishes import BERRY, CLAY, GOLD, HONEY, MOSS, WALNUT


@cache
def leaves():
    """Seamless two-tone leaves, scattered with a slight prevailing wind."""
    rng = Random(197)
    tile = Image.new("RGB", (128, 128), "#285744")
    pen = ImageDraw.Draw(tile)
    for _ in range(510):
        x, y = rng.randrange(128), rng.randrange(128)
        a, b = rng.randrange(3, 10), rng.randrange(-8, 8)
        shade, light = rng.choice((("#415F34", "#52723D"), ("#50753E", "#638845"),
                                   ("#345B3B", "#497549"), ("#668845", "#81A258")))
        for u in (x, x-128):
            for v in (y-128, y, y+128):
                p, q = (u, v), (u+a, v+b)
                pen.polygon((p, (u+.54*a+.36*b, v+.58*b-.39*a), q), light)
                pen.polygon((p, q, (u+.61*a-.31*b, v+.49*b+.32*a)), shade)
    return tile


def crown(m, center, radii, twist, repeat=1, dense=False):
    rings, segments = (8, 15) if dense and m.fine else ((5, 4, 3)[m.lod], (9, 6, 5)[m.lod])
    shape = gw.ellipsoid(*radii, at=center, turn=(0, 0, twist), rings=rings, segments=segments)
    part = m.put(leaves, shape)
    part.uv0 *= (repeat*2, repeat)


def bloom(m, at, size, angle, shade):
    """Five fluted petals and a raised heart share one rosette."""
    n = 10 if m.fine else 6
    points = [(0, 0, 0)]
    for i in range(n):
        r = size if i % 2 else size*.69
        points.append((r*cos(tau*i/n), -.33*r, r*sin(tau*i/n)))
    faces = [(0, i+1, 1+(i+1) % n) for i in range(n)]
    m.put(shade, gw.mesh(points, faces, at=at, turn=(-angle, 0, 0)))
    if m.fine:
        core = [(.24*size*cos(tau*i/5), -.188*size, .24*size*sin(tau*i/5)) for i in range(5)]
        m.put(GOLD, gw.mesh(core, [(0, 1, 2), (0, 2, 3), (0, 3, 4)], at=at, turn=(-angle, 0, 0)))


def hedge(m, rose):
    """Three lobes produce a continuous, low border under a cottage window."""
    h = 1.13 if rose else 1.31
    m.solid("hedge", (0, 0, h*.44), (2.189, .693, h*.88))
    clusters = [(-.712, .497, .978), (.015, .538, .911), (.694, .47, 1.069)]
    for i, (x, r, high) in enumerate(clusters):
        z, height = .47*h*high, .517*h*high
        crown(m, (x, 0, z), (.574, r, height), i*6-7, dense=not rose)
        if not m.near:
            continue
        crown(m, (x+.148, -.148, z*.56), (.359, .35, .301), -24)
        if not rose:
            continue
        rng = Random(87+i)
        for j in range(20 if m.fine else 10):
            dx = rng.uniform(-.347, .347)
            angle = (j*53+23+rng.randint(-6, 6)) % 154 + 13
            t = radians(angle)
            radius = (1-(dx/.574)**2)**.5
            xyz = (x+dx, -r*radius*cos(t), z+height*radius*sin(t))
            bloom(m, xyz, rng.uniform(.066, .116), angle, rng.choice(("#FFB1BE", "#EB597A", "#FF8D9A")))


def apple(m):
    """An asymmetric fork leaves the paths clear below the spreading branches."""
    m.solid("trunk", (.104, .03, 1.17), (.49, .413, 2.34))
    m.rail(WALNUT, [(0, 0, -.025), (.058, .006, .72), (.265, .041, 1.51),
                    (.171, .134, 2.148), (-.316, .076, 2.98)], .173, sides=9)
    branches = [
        ((.265, .041, 1.51), (-.427, -.296, 2.16), (-1.33, -.46, 2.626), 1.046),
        ((.231, .07, 1.87), (.718, .654, 2.31), (1.305, .53, 2.85), .926),
        ((.202, .124, 2.08), (-.417, .755, 2.66), (-.874, 1.281, 3.014), 1.163),
        ((.223, .056, 1.687), (.684, -.432, 2.315), (.411, -1.046, 2.976), 1.214),
        ((-.248, .09, 2.869), (-.567, .103, 3.252), (-.606, .114, 3.714), 1.273),
    ]
    for i, (root, fork, tip, r) in enumerate(branches):
        m.rail(WALNUT, [root, fork, tip], .086, sides=7)
        x, y, z = tip
        crown(m, (x, y, z+.304), (1.139*r, r, .81*r), i*53, 2)
        if m.near:
            crown(m, (x+.439, y-.195, z+.181), (.833, .758, .626), i*71, 2)
            if m.fine:
                for j in range(5):
                    a = j*1.623+i
                    m.oval((BERRY, "#DB5535", "#D57A32")[j%3],
                           (x+.962*r*cos(a), y+.78*r*sin(a), z-.139), (.079, .079, .095), sides=6)
    if m.fine:
        for i in range(4):
            a = tau*i/4+.37
            m.rail(WALNUT, [(.032, 0, .344), (.216*cos(a), .216*sin(a), .094),
                           (.383*cos(a), .383*sin(a), -.022)], .069, sides=6)


def herb(m):
    """Small terracotta pot of basil with paired leaves and pale flower spikes."""
    m.lathe(CLAY, (0, 0, 0), [(0, 0), (.119, 0), (.167, .209), (.184, .212),
                              (.182, .244), (.152, .244), (.149, .207), (0, .207)], 18)
    m.disc(WALNUT, (0, 0, .223), .151, .023, sides=18)
    if not m.near:
        m.oval(MOSS, (0, 0, .343), (.174, .184, .159), sides=9)
        return
    m.disc(HONEY, (0, 0, .217), .186, .009, sides=18)
    for i in range(5 if m.fine else 3):
        a = i*2.42
        x, y = .117*cos(a), .117*sin(a)
        h = .45+.064*sin(i*1.72)
        m.rail(MOSS, [(x*.27, y*.27, .218), (x, y, h)], .008, sides=5)
        for k in range(4 if m.fine else 3):
            b = a+k*2.74
            z = .289+k*(h-.29)/3
            leaf = (x*.746+.057*cos(b), y*.746+.057*sin(b), z)
            m.oval(("#518F51", "#89A352", "#629545")[k%3], leaf, (.107, .042, .024),
                   (0, -17, b*360/tau), sides=6)
        if i%2 == 0:
            m.oval("#F4E4C9", (x, y, h+.036), (.018, .018, .052), sides=5)
