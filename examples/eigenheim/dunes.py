"""Windswept pines and low mixed drifts of marram grass and flowering sea thrift."""

from functools import cache
from math import cos, sin, tau
from random import Random

import greenware as gw
from greenware.geom import profile_circle
from PIL import Image, ImageDraw

from finishes import GOLD, HONEY, MOSS, WALNUT


@cache
def needles():
    rng = Random(31)
    tile = Image.new("RGB", (96, 96), "#215344")
    pen = ImageDraw.Draw(tile)
    for _ in range(430):
        x, y = rng.randrange(96), rng.randrange(96)
        shade = rng.choice(("#47755E", "#416957", "#2B574A", "#608663", "#315646"))
        for i in range(-2, 3):
            pen.line((x+i, y, x+i*2+2, y-rng.randrange(3, 10)), shade)
    return tile


def cluster(m, at, size, angle):
    shape = gw.ellipsoid(*size, at=at, turn=(0, 0, angle),
                         segments=(9, 6, 5)[m.lod], rings=(5, 4, 3)[m.lod])
    part = m.put(needles, shape)
    part.uv0 *= (5, 2)


def pine(m):
    """The first crook stays above the walkway even on the smallest specimen."""
    m.solid("trunk", (0, -.047, 1.383), (.448, .458, 2.766))
    trunk = [(0, 0, -.121), (.04, -.11, 2.815), (-.397, .041, 4.12), (-.247, .145, 5.039),
             (.226, .073, 5.684), (.126, .099, 6.449)]
    m.rail(WALNUT, trunk, .176, sides=8)
    for i, (start, x, y, z, radius) in enumerate((
        (1, -1.443, -.311, 3.809, 1.294),
        (2, .942, .994, 4.486, 1.238),
        (2, -.157, -1.442, 4.931, 1.304),
        (3, -1.172, .769, 5.614, 1.363),
        (4, 1.327, -.325, 6.109, 1.302),
        (5, -.194, -.024, 6.81, 1.618),
    )):
        root = trunk[start]
        fork = (x*.732, y*.739, z-.424)
        if m.near:
            m.rail(WALNUT, [root, fork, (x, y, z)], .088, sides=6)
        else:
            m.put(WALNUT, gw.sweep(profile_circle(.116, sides=3), [root, (x, y, z)]))
        cluster(m, (x, y, z+.109), (radius, radius*.91, .491*radius), i*61)
        if m.fine:
            cluster(m, (x+.285, y-.425, z+.187), (.875, .681, .445), i*43)
            m.rail("#825139", [fork, (x-.52, y+.305, z+.146)], .038, sides=5)


def blade(m, x, y, h, reach, width, angle, shade):
    """A closed six-triangle leaf with a central crease. The tip leans over its neighbours."""
    points = [(0, 0, -.032), (.32*reach, -width, h*.49), (.32*reach+.013, 0, h*.46),
              (.32*reach, width, h*.49), (reach, 0, h)]
    faces = [(0, 2, 1), (0, 3, 2), (0, 1, 3), (4, 1, 2), (4, 2, 3), (4, 3, 1)]
    m.put(shade, gw.mesh(points, faces, at=(x, y, 0), turn=(0, 0, angle), crease_deg=35))


def grasses(m):
    """One planted drift fits the soil bed and can be turned independently of its stone frame."""
    shades = (MOSS, "#789055", "#A2AA63", "#467264", "#517546", "#648C6E")
    for i, (x, y, h) in enumerate(((-1.37, .094, .471), (-.984, -.074, .57), (-.428, .146, .438),
                                 (.043, -.013, .683), (.565, -.127, .349), (1.016, .093, .608),
                                 (1.429, -.077, .337))):
        rng = Random(i+835)
        for j in range((14, 5, 2)[m.lod]):
            length = rng.uniform(.68, 1.13)
            blade(m, x, y, h*length, rng.uniform(.117, .347), (.042, .057, .082)[m.lod],
                  i*38+j*137.5, rng.choice(shades))
        if not m.near:
            continue
        for j in range(2 if m.fine else 1):
            dx = .075 if j else -.061
            height = h*(1.12+.128*j)
            if m.fine:
                blade(m, x+dx, y, height, .026, .012, i*91, HONEY)
            blade(m, x+dx, y, height+.103, .052, .017, i*91, GOLD)
    if not m.near:
        return
    for i, (x, y) in enumerate(((-.715, -.083), (.568, .105), (1.311, -.076))):
        for j in range(5 if m.fine else 1):
            a = tau*j/5
            px, py = x+.113*cos(a), y+.093*sin(a)
            h = .327+.061*j+.058*sin(i*3.145+j*1.14)
            if m.fine:
                m.rail("#3D6F4A", [(px, py, -.01), (px, py, h)], .008, sides=5)
            else:
                blade(m, px, py, h, .009, .021, 0, MOSS)
            tint = ("#AB76A1", "#D2829B", "#BF9ABC")[(i+j)%3]
            m.oval(tint, (px, py, h), (.067, .067, .081), sides=5)
