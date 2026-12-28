"""A stitched cotton canopy with a slight sag, bound edges and a scalloped valance."""

from functools import cache
from math import pi, sin

import greenware as gw
import numpy as np
from PIL import Image, ImageColor, ImageDraw

from examples.tontechnik.finishes import front
from .finishes import CREAM, WHITE

STRIPES = 13


@cache
def cloth(colour):
    y, x = np.indices((144, 40*STRIPES))
    weave = (x%3==0)*3 - (y%2==0)*4
    warp = 3*np.sin(x*.31) + 2.4*np.sin(y*.08+x*.23)
    fabric = np.where(((x//40)%2)[..., None], ImageColor.getrgb(CREAM), ImageColor.getrgb(colour))
    image = Image.fromarray((fabric+(weave+warp).round()[..., None]).clip(0, 255).astype("uint8"))
    d = ImageDraw.Draw(image)
    for i in range(STRIPES):
        ink = WHITE if i%2 == 0 else colour
        for offset in (3, 36):
            u = 40*i+offset
            d.line((u, 0, u, 143), ink)
            for v in range(1, 142, 7):
                d.line((u+2, v, u+2, v+2), ink)
    return image


def roof(m, colour):
    """Use one continuous UV chart across the ridge. Keep both sides of the cloth visible."""
    steps = (5, 2, 1)[m.lod]
    points, uv, faces = [], [], []
    for layer in (0, 1):
        for j in range(2*steps+1):
            t = (j-steps)/steps
            height = 2.653-.369*abs(t)-.047*sin(pi*abs(t))-.019*layer
            for x in (-1.305, 1.305):
                k = len(points)
                points.append((x, .86*t, height))
                uv.append((int(x>0), (1+t)/2))
                if j and x > 0:
                    if layer == 0:
                        faces.extend(((k-3, k-2, k), (k-3, k, k-1)))
                    else:
                        faces.extend(((k-3, k, k-2), (k-3, k-1, k)))
    half = len(points)//2
    for i in range(0, half-2, 2):
        a, b = i, i+1
        faces.extend(((a, a+2, a+half+2), (a, a+half+2, a+half),
                      (b, b+half, b+half+2), (b, b+half+2, b+2)))
    a = half-2
    faces.extend(((0, half, half+1), (0, half+1, 1),
                  (a, a+1, a+half+1), (a, a+half+1, a+half)))
    m.put(cloth(colour), gw.mesh(points, faces, uv0=uv, crease_deg=36))


def valance(m, colour):
    steps = (8, 3, 1)[m.lod]
    hem = [(-1.3, 2.271), (-1.3, 2.16)]
    for i in range(STRIPES):
        for j in range(1, steps+1):
            t = j/steps
            hem.append((-1.3+.2*(i+t), 2.16-.062*sin(pi*t)))
    hem.append((1.3, 2.271))
    for s in (-1, 1):
        y = s*.843
        if not m.near:
            board = m.box(CREAM, (0, y, 2.195), (2.60, .021, .162))
        else:
            board = m.put(CREAM, gw.loft([hem], .02, axis="-y", at=(0, y+.01, 0)))
        front(m, board, cloth(colour))
        front(m, board, cloth(colour), rear=True)
        if m.fine:
            m.rail(CREAM, [(x, y-s*.005, z) for x, z in hem[1:-1]], .006, sides=5)


def canopy(m, colour):
    roof(m, colour)
    valance(m, colour)
