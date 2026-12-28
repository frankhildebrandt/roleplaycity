"""Small folded leaves and cupped flowers with painted petals, veins and stamens."""

from functools import cache
from math import cos, sin, tau
from random import Random

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

LEAVES = ("#1A4128", "#366233", "#54803D", "#84A94B")
PINK = ("#A83054", "#E25982", "#FF91B2", "#FFC0CD", "#FFE2DF")
BLUSH = ("#BF4762", "#F98698", "#FFB9BC", "#FFE1D6", "#FFF1E3")
RED = ("#7F1535", "#B7153B", "#EA294F", "#FF566C", "#FF8391")
CORAL = ("#891E35", "#C22943", "#F64046", "#FF7156", "#FFAC6F")
SUN = ("#814126", "#DA631F", "#FF9C1D", "#FFD540", "#FFF18B")
WHITE = ("#BD9672", "#E4CDA2", "#FDE7BB", "#FFF4DD", "#FFFEFB")
LILAC = ("#5B416C", "#784D9B", "#A576C7", "#CFA4EF", "#EFE2FF")


def axes(normal, turn):
    """Make a local tangent frame with the flower cup facing away from the stem."""
    n = np.asarray(normal) / np.linalg.norm(normal)
    a = np.cross(n, (1, 0, 0) if abs(n[0]) < .94 else (0, 1, 0))
    a /= np.linalg.norm(a)
    b = np.cross(n, a)
    return a*cos(turn)+b*sin(turn), b*cos(turn)-a*sin(turn), n


@cache
def leaf_print(shade):
    image = Image.new("RGB", (48, 24), LEAVES[shade])
    d = ImageDraw.Draw(image)
    d.polygon(((0, 0), (47, 0), (47, 12), (0, 12)), LEAVES[min(3, shade+1)])
    for i in range(5, 42, 7):
        d.line((i, 12, i+9, 3), "#95AF63")
        d.line((i, 12, i+10, 21), "#71944A")
    d.line((0, 12, 47, 12), "#B1BD69")
    return image


def leaf(m, at, heading, normal, length, shade):
    """A closed elliptical fold, point to point along the stem."""
    u, v, n = axes(normal, heading)
    shape = [(-.5, 0, -.42), (0, -.237, 0), (.5, 0, .09), (0, .237, 0),
             (-.05, 0, .095), (-.05, 0, -.10)]
    points = [at + length*(x*u + y*v + z*n) for x, y, z in shape]
    faces = [(i, (i+1)%4, 4) for i in range(4)] + [((i+1)%4, i, 5) for i in range(4)]
    uv = [(x+.5, .5+y*2) for x, y, _ in shape]
    m.put(leaf_print(shade), gw.mesh(points, faces, uv0=uv, crease_deg=49))


def petals(d, x, y, radius, colours, turn):
    """Paint overlapping petal fans from the lowest ring inwards."""
    for k, count in enumerate((7, 5, 4)):
        size = radius*(1-.23*k)
        for i in range(count):
            angle = tau*i/count+turn+k*1.52
            c, s = cos(angle), sin(angle)
            rim = []
            for j in range(11):
                a = tau*j/10
                u, v = size*(.51+.45*cos(a)), size*.46*sin(a)
                rim.append((x+u*c-v*s, y+u*s+v*c))
            d.polygon(rim, colours[1+(k+i)%3])
            d.line(rim[:3]+[rim[3]], colours[4], max(1, round(.047*size)))
            d.line(rim[7:], colours[0], max(1, round(.027*size)))
    r = .17*radius
    d.ellipse((x-r, y-r, x+r, y+r), "#A64722")
    for j in range(9):
        a = turn+2.4*j
        u, v = x+r*cos(a)*(j/10), y+r*sin(a)*(j/10)
        dot = .043*radius
        d.ellipse((u-dot, v-dot, u+dot, v+dot), "#FFE266" if j%2 else "#FFAC28")


@cache
def rose_print(colours):
    image = Image.new("RGB", (96, 96), colours[1])
    petals(ImageDraw.Draw(image), 48, 48, 50, colours, .12)
    return image


def bloom(m, at, normal, radius, colours, turn):
    """The fluted rim, central cup and tapered underside share a single polar UV chart."""
    u, v, n = axes(normal, turn)
    points, uv, faces = [at-.82*radius*n, at+.14*radius*n], [(.5, .024), (.5, .5)], []
    count = 15 if m.fine else 8
    for ring in range(2 if m.fine else 1):
        for i in range(count):
            a = tau*i/count + ring*.22
            r = (.80 if i%3==0 else 1) if not ring else .49
            height = (.22 if i%3==0 else .44) if not ring else (.42 if i%3==0 else .57)
            points.append(at + radius*(r*cos(a)*u + r*sin(a)*v + height*n))
            uv.append((.5+.49*r*cos(a), .5+.49*r*sin(a)))
    for i in range(count):
        a, b = 2+i, 2+(i+1)%count
        faces.append((0, b, a))
        if m.fine:
            faces.extend(((a, b, b+count), (a, b+count, a+count)))
            a, b = a+count, b+count
        faces.append((1, a, b))
    m.put(rose_print(colours), gw.mesh(points, faces, uv0=uv, crease_deg=68))


@cache
def foliage(red, close):
    """Layer shaded sprays of leaflets under the mesh and bake flowers for the distant LOD."""
    rng = Random(53 if red else 71)
    w, h = (624, 392) if close else (320, 206)
    image = Image.new("RGB", (w, h), "#173625")
    d = ImageDraw.Draw(image)
    for i in range(940):
        x, y = rng.randrange(w), rng.randrange(h)
        a = rng.random()*tau
        length = rng.uniform(.033, .063)*w
        shade = rng.randrange(2) + int(i>610)
        d.line((x, y, x+cos(a)*length, y+sin(a)*length), LEAVES[shade])
        for j in range(5):
            f = .34 + .29*(j//2)
            angle = a + (.94 if j%2 else -.94) if j < 4 else a
            u, v = cos(angle)*length*.50, sin(angle)*length*.50
            p, q = x+cos(a)*length*f, y+sin(a)*length*f
            lift = rng.uniform(.26, .38)
            for s in (-1, 1):
                wing = ((p, q), (p+.29*u+s*lift*v, q+.29*v-s*lift*u),
                        (p+.61*u+s*lift*v, q+.61*v-s*lift*u), (p+u, q+v))
                d.polygon(wing, LEAVES[shade+int(s==1)])
    if not close:
        for _ in range(34):
            x, y = rng.randrange(w), rng.randrange(36, h-36)
            for _ in range(3):
                petals(d, x+rng.uniform(-13, 13), y+rng.uniform(-12, 12), rng.uniform(5, 9),
                       rng.choice((RED, CORAL) if red else (PINK, BLUSH)), rng.random()*tau)
    return image
