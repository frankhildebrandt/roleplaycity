"""Public side of the laundry. The collection cubbies hold loose bundles in the game."""

from functools import cache
from math import cos, pi, sin

import greenware as gw
from PIL import Image, ImageDraw

from examples.restaurant.model import take_face
from paint import AQUA, BRASS, GOLD, INK, IVORY, LINEN, MINT, OAK, SEA, TEAL, WALNUT, WHITE, worn_oak
from repair import patch
from signs import text


@cache
def counter_sign():
    image = Image.new("RGB", (1280, 144), INK)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 1272, 136), 12, outline=GOLD, width=3)
    for x, name in ((325, "ANNAHME"), (955, "AUSGABE")):
        text(d, (x, 73), name, 76, IVORY, limit=500, weight=1)
    for y, paint in ((57, AQUA), (85, MINT)):
        d.line([(x, y + 9 * sin((x - 640) * pi / 27)) for x in range(588, 693)], paint, 9)
    return image


def worktop(m):
    """Repeat the oak across the slab, reserving the last two boards for the area above the repair."""
    slab = m.box(OAK, (0, 0, .992), (3.88, .918, .096), .032)
    cap = take_face(slab, 2, 1)
    x, y, h = slab.positions[cap].max(axis=(0, 1))
    points, uv, faces = [], [], []

    def boards(left, right, row, count, v):
        bottom, top = y*(row/5-1), y*((row+count)/5-1)
        i = len(points)
        for u, t in ((left, bottom), (right, bottom), (right, top), (left, top)):
            points.append((x*u/3, t, h))
            uv.append((u, v if t == bottom else v-count/4))
        faces.extend(((i, i+1, i+2), (i, i+2, i+3)))

    for row in (1, 4, 7):
        boards(-3, 3, row, 3, .75)
    boards(-3, 0, 0, 1, .75)
    boards(0, 1, 0, 1, 1)
    boards(1, 3, 0, 1, .75)
    m.put(worn_oak, gw.mesh(points, faces, uv0=uv))


def fluting(m):
    """Round the lacquered reeds from the cabinet face out to the back of the sign."""
    n = 6 if m.fine else 2
    arc = [(-.018*cos(pi*i/n), -.018*sin(pi*i/n)) for i in range(n+1)]
    for i in range(-18, 19, 1 if m.fine else 2):
        m.put(SEA, gw.loft([arc], .73, at=(i*.096, -.3815, .177), crease_deg=38))


def counter(m):
    """Seat the cabinet between two brass ledges and keep the original 1.04 m working height."""
    m.solid("counter", (0, 0, .52), (3.77, .856, 1.04))
    m.box(INK, (0, 0, .07), (3.59, .69, .14), .025)
    worktop(m)
    patch(m)
    back = .3995 if m.near else .3815
    m.framed(BRASS, (0, -back-.026, .63), (3.27, .052, .401), counter_sign, (3.2, .36), .013)
    if not m.near:
        m.box(TEAL, (0, 0, .542), (3.74, .763, .804))
        return
    m.box(TEAL, (0, 0, .542), (3.74, .763, .73), .045)
    for h in (.1585, .9255):
        m.box(BRASS, (0, 0, h), (3.765, .806, .037), .009)
    fluting(m)
    for x in (-1.68, 0, 1.68):
        m.box(INK, (x, .3935, .54), (.082, .024, .682), .005)
    if m.fine:
        for x in (-1.18, -.4, .4, 1.18):
            m.box(SEA, (x, .3945, .737), (.704, .026, .24), .009)
            m.box(BRASS, (x, .428, .744), (.206, .041, .026), .01)


def cubbies(m):
    """Three columns by four shelves. Each ledge is 48 cm above the previous one."""
    m.solid("case", (0, 0, 1.065), (1.72, .568, 2.13))
    m.box(INK, (0, 0, .074), (1.61, .49, .148))
    m.box(WALNUT, (0, .251, 1.086), (1.68, .052, 1.924))
    for x in (-.81, -.27, .27, .81):
        m.box(TEAL, (x, 0, 1.09), (.054, .539, 1.94))
    for row in range(5):
        z = .15 + row * .48
        m.box(OAK, (0, -.008, z), (1.71, .565, .052), .009)
        if m.near:
            for x in (-.54, 0, .54):
                m.box(BRASS, (x, -.296, z), (.176, .02, .049))
                if m.fine:
                    m.box(LINEN, (x, -.31, z), (.134, .009, .032))
    m.box(TEAL, (0, 0, 2.109), (1.773, .608, .056), .014)


@cache
def services():
    image = Image.new("RGB", (512, 640), INK)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((10, 10, 501, 629), 15, outline=GOLD, width=4)
    d.rounded_rectangle((22, 22, 489, 617), 10, outline=MINT, width=2)
    text(d, (256, 91), "WATTFEIN", 69, GOLD, limit=390, weight=2)
    text(d, (256, 165), "TEXTILPFLEGE", 39, MINT)
    for i, name in enumerate(("Waschen", "Trocknen", "Mangeln", "Hemdenservice")):
        y = 257 + i * 84
        text(d, (256, y), name, 48, WHITE, limit=404, weight=0)
        if i < 3:
            d.line((109, y + 45, 403, y + 45), AQUA, 3)
    d.line([(x, 569 + 7 * sin((x - 256) * pi / 40)) for x in range(97, 416)], MINT, 8)
    return image


def menu(m):
    m.framed(OAK, (0, -.035, .802), (1.322, .07, 1.604), services, (1.22, 1.525), .017)
    if m.near:
        for z in (.022, 1.582):
            m.box(BRASS, (0, -.077, z), (1.358, .043, .033), .006)
