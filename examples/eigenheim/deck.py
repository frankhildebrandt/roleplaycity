"""Island paving, a suspended shade sail and low slatted teak furniture."""

from functools import cache
from math import sin
from random import Random

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

from finishes import BRASS, CHALK, FOG, HONEY, INK, LINEN, OAK, ONYX, SAND, WALNUT, WOOD
from walls import paving


@cache
def pavers():
    """Weathered basket-weave paving. Each square alternates the pair of clinkers."""
    rng = Random(21)
    image = Image.new("RGB", (256, 256), "#877466")
    pen = ImageDraw.Draw(image)
    for i in range(8):
        for j in range(8):
            w, h = (32, 16) if (i+j)%2 else (16, 32)
            for k in (0, 1):
                x = 32*i+k*(32-w)
                y = 32*j+k*(32-h)
                brick = rng.choice(("#BB7251", "#AB6347", "#A45B48", "#CC875F", "#A46551", "#BC7D56"))
                pen.rounded_rectangle((x+1, y+1, x+w-1, y+h-1), radius=2, fill=brick)
                pen.line((x+2, y+h-2, x+w-3, y+h-2), "#814933")
                pen.line((x+2, y+1, x+w-3, y+1), "#D39B7B")
    return image


def court(m):
    """Continuous brick bond through the eastern side path and the breakfast court."""
    for west, east, street, garden in (
        (-3.66, 5.84, 10.4, 14.96),
        (5.84, 7.07, 11.83, 13.36),
        (7.07, 8.6, -1.62, 13.36),
    ):
        paving(m, pavers, west, east, street, garden, (1.84, 1.84))
    for j in range(6):
        m.box(SAND, (-7.68, .68+1.31*j, -.021), (1.19, 1.109, .063), .023)
    if m.near:
        for x in (-3.71, 5.89):
            m.box(WALNUT, (x, 11.109, -.009), (.1, 1.418, .052))
        m.box(WALNUT, (1.09, 15.011, -.009), (9.5, .102, .052))
        if m.fine:
            for i in range(12):
                m.box(FOG, (.624*i-3.405, 15.011, .02), (.079, .095, .006))


def stepping_stones(m):
    """Follow the sun deck round to a small lookout over the orchard."""
    for i in range(9):
        x = .09*sin(i*1.63)
        y = 1.212*i-4.848
        m.box(SAND, (x, y, -.022), (1.478, 1.097, .068), .025)
        if m.near:
            m.box(FOG, (x+.896, y, -.027), (.167, 1.096, .075), .019)
            if m.fine:
                m.box(INK, (x+.913, y-.329, .013), (.066, .244, .006))


def canvas(m, corners):
    """Barycentric cloth with concave hems, a curved centre and a closed thin edge."""
    count = (12, 6, 3)[m.lod]
    centre = np.mean(corners, axis=0)
    vertices, faces, index = [], [], {}
    for i in range(count+1):
        for j in range(count+1-i):
            a, b = i/count, j/count
            c = 1-a-b
            p = np.array([a, b, c]) @ corners
            p += (centre-p)*(.64*(a*b+b*c+c*a))
            p[2] -= .58*(a*b+b*c+c*a)+2.36*a*b*c
            index[i, j] = len(vertices)
            vertices.append(p)
    for i in range(count):
        for j in range(count-i):
            faces.append((index[i, j], index[i+1, j], index[i, j+1]))
            if i+j < count-1:
                faces.append((index[i+1, j], index[i+1, j+1], index[i, j+1]))
    outer = np.array(vertices)
    inside = outer-[0, 0, .018]
    m.put(CHALK, gw.mesh(outer, faces))
    m.put(LINEN, gw.mesh(inside, [f[::-1] for f in faces]))
    ring = [(i, 0) for i in range(count)] + [(count-i, i) for i in range(count)] + [(0, count-i) for i in range(count)]
    hem = [index[v] for v in ring]
    offset = len(outer)
    rim = []
    for a, b in zip(hem, hem[1:]+hem[:1]):
        rim.extend(((a, a+offset, b), (a+offset, b+offset, b)))
    m.put(HONEY, gw.mesh(np.vstack((outer, inside)), rim))
    if m.near:
        for i in range(3):
            strip = hem[i*count:(i+1)*count] + [hem[(i+1)*count % len(hem)]]
            m.rail(OAK, outer[strip]-[0, 0, .009], .019, sides=6)


def sail(m):
    """Keep the back stays clear of the main living room windows."""
    corners = []
    for i, (x, y, h) in enumerate(((-2.817, -2.482, 3.19), (2.841, -2.518, 2.71), (.712, 2.507, 3.295))):
        m.solid(f"mast_{i}", (x, y, h/2), (.164, .164, h))
        m.disc(INK, (x, y, h/2+.056), .071, h-.112, sides=14)
        m.disc(BRASS, (x, y, .056), .122, .112, sides=14)
        tip = (x*.901, y*.91, h-.159)
        corners.append(tip)
        if m.near:
            m.rail(ONYX, [(x, y, h-.104), tip], .014, sides=6)
            m.disc(BRASS, (x, y, h-.106), .083, .098, sides=12)
            if m.fine:
                m.oval(OAK, (x, y, h+.036), (.073, .073, .076), sides=9)
                m.disc(WOOD, (x, y, .404), .082, .586, sides=12)
    canvas(m, np.array(corners))


def low_table(m):
    m.solid("tray", (0, 0, .211), (1.926, .861, .422))
    m.box(INK, (0, 0, .305), (1.803, .802, .086), .027)
    if m.near:
        for i in range(11):
            m.box((OAK, WOOD, OAK)[i%3], ((i-5)*.177, 0, .385), (.168, .891, .074), .011)
    else:
        m.box(OAK, (0, 0, .385), (1.927, .891, .074))
    for side in (-1, 1):
        m.box(WALNUT, (.723*side, 0, .131), (.111, .711, .262), .019)
        if m.fine:
            m.box(HONEY, (.791*side, 0, .144), (.029, .629, .123), .009)
