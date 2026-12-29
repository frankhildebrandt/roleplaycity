"""Public side of the laundry. The collection cubbies hold loose bundles in the game."""

from functools import cache
from math import pi, sin

from PIL import Image, ImageDraw

from paint import AQUA, BRASS, GOLD, INK, IVORY, LINEN, MINT, OAK, SEA, TEAL, WALNUT, WHITE, oak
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


def counter(m):
    m.solid("counter", (0, 0, .52), (3.77, .856, 1.04))
    m.box(INK, (0, 0, .09), (3.59, .69, .18), .025)
    m.box(TEAL, (0, 0, .545), (3.74, .763, .824), .075)
    top = m.box(OAK, (0, 0, .992), (3.88, .918, .096), .032)
    m.top(top, oak)
    m.framed(BRASS, (0, -.415, .63), (3.27, .066, .401), counter_sign, (3.2, .36), .013)
    if m.near:
        for h in (.159, .931):
            m.box(BRASS, (0, 0, h), (3.765, .806, .037), .015)
        for i in range(-18, 19, 1 if m.fine else 2):
            m.box(SEA, (i * .096, -.38, .54), (.034, .032, .728))
        for x in (-1.68, 0, 1.68):
            m.box(INK, (x, .389, .54), (.082, .037, .682))
        if m.fine:
            for x in (-1.18, -.4, .4, 1.18):
                m.box(SEA, (x, .392, .737), (.726, .044, .24), .017)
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
def docket():
    image = Image.new("RGB", (144, 192), WHITE)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 144, 42), TEAL)
    text(d, (72, 22), "WATTFEIN", 21, WHITE, weight=0)
    text(d, (72, 91), "042", 66, INK)
    for i, w in enumerate((4, 6, 3, 5, 5, 3, 4, 6, 2, 6, 2, 4)):
        x = 14 + i * 10
        d.rectangle((x, 137, x + w, 174), INK)
    return image


def parcel(m):
    """Three neatly folded towels, wrapped for collection with a paper claim check."""
    for i, colour in enumerate((AQUA, MINT, WHITE)):
        z = .046 + i * .092
        m.box(colour, (0, 0, z), (.46 - i * .008, .388, .092), .03)
        if m.near:
            m.box(TEAL, (-.139, 0, z + .039), (.024, .334, .018))
            m.box(TEAL, (-.139, -.194, z), (.024, .008, .04))
            if m.fine:
                m.box(IVORY, (0, -.193, z), (.391, .009, .007))
    m.box(TEAL, (.081, 0, .14), (.081, .403, .281), .006)
    if m.near:
        m.framed(BRASS, (.081, -.208, .153), (.119, .017, .154), docket, (.106, .143), .005)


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
