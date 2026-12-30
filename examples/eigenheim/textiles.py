"""Folds with a distinct reverse, tie and weighted hem, plus a small maritime greeting."""

from functools import cache
from math import cos, tau

import greenware as gw
from PIL import Image, ImageDraw

from finishes import BERRY, BRASS, CHALK, GOLD, HONEY, INK, OAK, TIDE, WALNUT


def drape(m, villa):
    """Anchor a pair of independent panels on opposite edges of a sash."""
    h, main, hem = (2.876, "#E4CCAA", WALNUT) if villa else (1.944, CHALK, TIDE)
    m.disc(BRASS, (0, -.113, h+.036), .018, .467, "+x", 10)
    if not m.near:
        m.box(main, (0, -.107, h/2), (.361, .086, h))
        return
    n = (32 if villa else 8) if m.fine else 4
    middle = .156 if villa else .092
    levels = [(0, .212), (.045, .211), (.35, middle), (.39, middle), (1, .201)]
    for i, ((a, start), (b, end)) in enumerate(zip(levels, levels[1:])):
        points, sides = [], []
        for u, r in ((a, start), (b, end)):
            for j in range(n+1):
                fold = cos(tau*4*j/n) if villa and m.fine else (-1)**j
                y = -.129 + fold*r*.198
                x = (2*j/n-1)*r
                points.extend(((x, y, h*u), (x, y+.018, h*u)))
        width = 2*(n+1)
        for j in range(0, n*2, 2):
            k = j+width
            sides.extend(((j, j+2, k), (k, j+2, k+2), (j+1, k+1, j+3), (k+1, k+3, j+3)))
            if i == 0:
                sides.extend(((j, j+1, j+2), (j+2, j+1, j+3)))
            if i == 3:
                sides.extend(((k, k+2, k+1), (k+2, k+3, k+1)))
        v = n*2
        sides.extend(((0, width, 1), (1, width, width+1),
                      (v, v+1, v+width), (v+1, v+width+1, v+width)))
        m.put((hem, main, HONEY, main)[i], gw.mesh(points, sides, crease_deg=88 if villa else 28))
    m.box(BRASS, (0, -.053, h+.036), (.039, .106, .043))
    for j in range(4 if m.fine else 2):
        x = -.157+j*(.104 if m.fine else .314)
        m.box(main, (x, -.127, h+.015), (.039, .026, .057))


@cache
def greeting():
    """Hand-drawn block letters in a single four-panel atlas."""
    image = Image.new("RGB", (512, 128))
    pen = ImageDraw.Draw(image)
    for i, colour in enumerate((INK, BERRY, TIDE, "#C37B3F")):
        x = i*128
        pen.rectangle((x, 0, x+127, 127), colour)
        pen.line((x+4, 9, x+123, 9), GOLD, 3)
        pen.line((x+5, 116, x+121, 116), GOLD, 3)
    pen.line(((30, 95), (30, 31), (64, 69), (98, 31), (98, 95)), CHALK, 14)
    pen.ellipse((157, 26, 227, 98), outline=CHALK, width=14)
    pen.line((320, 31, 320, 96), CHALK, 15)
    for y in (33, 92):
        pen.line((293, y, 347, y), CHALK, 13)
    pen.line(((420, 97), (420, 30), (476, 95), (476, 27)), CHALK, 14)
    return image


def pennants(m):
    """Hang individual swallow-tail flags on a drooping cord above the berth."""
    def drop(x):
        return .269*x*x
    count = (18, 8, 4)[m.lod]
    cord = [(-.972+1.944*i/count, -.075, drop(-.972+1.944*i/count)) for i in range(count+1)]
    m.rail(WALNUT, cord, .012, sides=6)
    for i in range(4):
        x = (i-1.5)*.436
        corners = [(x-.192, -.072, drop(x-.192)), (x+.192, -.072, drop(x+.192)),
                   (x+.192, -.092, drop(x+.192)-.446), (x, -.079, drop(x)-.362),
                   (x-.192, -.092, drop(x-.192)-.446)]
        uv = [((i+u)/4, v) for u, v in ((.02, 0), (.98, 0), (.98, 1), (.5, .82), (.02, 1))]
        m.put(greeting, gw.mesh(corners, [(0, 3, 1), (1, 3, 2), (0, 4, 3)], uv0=uv))
    if m.near:
        for x in (-.972, .972):
            m.disc(OAK, (x, -.052, drop(x)), .036, .104, "+y", 10)
            if m.fine:
                m.disc(GOLD, (x, -.108, drop(x)), .019, .008, "+y", 10)
