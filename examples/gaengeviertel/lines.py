"""Wire spans with draped linen and enamel pendant lights. Origin is between the hooks."""

from functools import lru_cache
from math import sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from surfaces import BLUE, BRASS, CREAM, GLOW, HEMP, IRON, OXIDE, SEA, TAR


def sag(x):
    return .318*((x/3)**2-1)


def wire(m, paint):
    n = (16, 8, 4)[m.lod]
    path = [(x, 0, sag(x)) for x in (-3+6*i/n for i in range(n+1))]
    m.rail(paint, path, .014, sides=6)


def festoon(m):
    wire(m, TAR)
    for i in range(-4, 5):
        x = i*.632
        z = sag(x)
        if m.near:
            m.disc(IRON, (x, 0, z-.065), .031, .126, sides=8)
        bulb = GLOW if i % 2 else BRASS
        if m.near:
            m.oval(bulb, (x, 0, z-.174), (.066, .066, .082), sides=7)
        else:
            m.box(bulb, (x, 0, z-.103), (.113, .113, .196))
        if m.fine:
            m.disc(SEA, (x, 0, z-.109), .105, .021, sides=12)


@lru_cache
def stripes():
    image = Image.new("RGB", (48, 96), CREAM)
    draw = ImageDraw.Draw(image)
    for i in range(4):
        draw.rectangle((0, 7+22*i, 47, 17+22*i), BLUE)
    draw.rectangle((0, 81, 47, 85), OXIDE)
    return image


def linen(m, x, w, h, paint, shirt=False):
    """Model the folds on both sides, with the bottom edge blowing towards the rear lane."""
    cols = (12, 6, 4)[m.lod]
    rows = (5, 3, 2)[m.lod]
    for side in (-1, 1):
        points, uv, faces = [], [], []
        for j in range(rows+1):
            t = j/rows
            half = w*(.76 if shirt and t < .32 else .5)
            for i in range(cols+1):
                u = i/cols
                a = x+(2*u-1)*half
                y = .126*t*t+.052*t*sin(3*tau*u+x)+side*.006
                b = sag(a)-h*t
                points.append((a, y, b))
                uv.append((u, t))
                if i and j:
                    v = len(points)-1
                    p, q = v-cols-2, v-cols-1
                    faces.extend([(p, v-1, v), (p, v, q)])
        if side > 0:
            faces = [f[::-1] for f in faces]
        m.put(paint, gw.mesh(points, faces, uv0=uv))
    if m.fine:
        for i in (-1, 1):
            u = x+i*w*.414
            m.box(HEMP, (u, -.013, sag(u)-.017), (.026, .033, .117), turn=(0, i*9, 0))


def laundry(m):
    wire(m, IRON)
    linen(m, -2.153, .671, .92, CREAM)
    linen(m, -1.05, .638, .701, stripes, True)
    linen(m, -.118, .516, .628, SEA)
    linen(m, 1.078, 1.44, .981, CREAM)
    linen(m, 2.446, .571, .699, OXIDE, True)
