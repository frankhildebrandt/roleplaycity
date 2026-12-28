"""Sheltered island chart and four enamel pointers on a turned maritime post."""

from functools import cache

import greenware as gw
from PIL import Image, ImageDraw

from examples.tontechnik.finishes import front
from .chart import chart
from .finishes import BRASS, CREAM, GOLD, IRON, NAVY, SEA, TEAL, WHITE, lettering, wood


def mapboard(m):
    m.solid("frame", (0, 0, 1.039), (1.536, .154, 2.078))
    for x in (-.726, .726):
        m.box(wood(TEAL, 1, True), (x, 0, 1.044), (.112, .126, 2.088), .012)
        if m.near:
            m.box(IRON, (x, 0, .084), (.122, .138, .166), .007)
            for z in (.19, 1.994):
                m.box(BRASS, (x, 0, z), (.118, .132, .027), .004)
            m.box(wood(SEA), (x, 0, 2.041), (.149, .202, .067), .008)
        if m.fine:
            for z in (.081, .923, 1.893):
                m.disc(BRASS, (x, 0, z), .014, .148, "+y", 8)
            m.put(wood(TEAL), gw.sweep((.049, .064), [(x, 0, .56), (x*.604, 0, .873)]))
    board = m.box(wood(TEAL), (0, 0, 1.437), (1.351, .071, 1.009), .007)
    front(m, board, chart())
    if not m.near:
        m.box(TEAL, (0, 0, 2.003), (1.365, .081, .147))
        m.box(TEAL, (0, 0, .897), (1.365, .088, .09))
    if m.near:
        for z in (.893, 1.981):
            m.box(wood(TEAL), (0, 0, z), (1.365, .096, .083), .007)
            m.box(BRASS, (0, -.048, z), (1.35, .009, .011), .002)
        for x in (-.664, .664):
            m.box(wood(SEA, 2, True), (x, -.043, 1.436), (.019, .026, 1.016), .004)
        m.box(wood(SEA), (0, -.015, .841), (1.372, .169, .035), .006)
    if m.fine:
        for j in range(10):
            m.box(wood(TEAL, j%3, True), ((j-4.5)*.134, .04, 1.434),
                  (.132, .022, 1.026), .004)
        for z in (1.018, 1.872):
            m.box(wood(SEA), (0, .063, z), (1.458, .042, .076), .006)
            for x in (-.657, .657):
                m.disc(BRASS, (x, .085, z), .012, .012, "+y", 8)
    with m.frame((0, 0, 0), yaw=90):
        cap = [(-.18, 2.06), (.18, 2.06), (.18, 2.094), (0, 2.18), (-.18, 2.094)]
        m.put(IRON, gw.loft([cap], 1.65, at=(0, .825, 0), axis="-y"))
    if m.near:
        for s in (-1, 1):
            m.box(SEA, (0, s*.151, 2.053), (1.638, .043, .027), .004)
        m.box(wood(TEAL), (0, 0, 2.036), (1.37, .13, .067), .005)


@cache
def enamel(text, paint, direction):
    """The back of the arrow needs a reversed outline and normal reading order."""
    image = Image.new("RGB", (480, 86), paint)
    d = ImageDraw.Draw(image)

    def xy(x, y):
        return (x if direction > 0 else 479-x, y)

    d.line([xy(x, y) for x, y in ((7, 7), (422, 7), (467, 43), (422, 78), (7, 78), (7, 7))],
           CREAM, 3, joint="curve")
    d.line([xy(x, y) for x, y in ((409, 23), (436, 43), (409, 63))], GOLD, 5)
    lettering(d, xy(251, 43), text, 43, WHITE, 290)
    return image


def pointer(m, name, colour, side, elevation):
    outline = [(-.117, -.084), (.717, -.084), (.825, 0), (.717, .084), (-.117, .084)]
    if side < 0:
        outline = [(-x, z) for x, z in reversed(outline)]
    board = m.put(colour, gw.loft([outline], .048, axis="-y", at=(0, .024, elevation)))
    for rear in (False, True):
        front(m, board, enamel(name, colour, -side if rear else side), rear=rear)
    if m.near:
        m.disc(BRASS, (0, 0, elevation-.081), .067, .026, sides=18)
    if m.fine:
        for s in (-1, 1):
            m.box(IRON, (0, s*.036, elevation), (.177, .025, .078), .005)
            for x in (-.073, .073):
                m.disc(BRASS, (x, s*.049, elevation), .009, .01, "+y", 8)


def wayfinder(m):
    m.solid("post", (0, 0, 1.143), (.19, .19, 2.286))
    m.solid("arrows", (0, 0, 1.933), (1.535, .096, .75))
    m.disc(WHITE, (0, 0, 1.185), .054, 2.37, sides=24)
    if m.near:
        m.lathe(TEAL, (0, 0, .001), [(.14, 0), (.14, .046), (.115, .072), (.112, .209),
                                    (.09, .24), (.069, .442), (.079, .474), (.063, .484)])
        m.disc(BRASS, (0, 0, .489), .073, .021, sides=20)
        for z in (.591, 1.424, 2.339):
            m.disc(SEA, (0, 0, z), .061, .089, sides=20)
        m.disc(TEAL, (0, 0, 2.385), .079, .028, sides=24)
        m.oval(BRASS, (0, 0, 2.457), (.066, .066, .073), sides=24)
    else:
        m.disc(TEAL, (0, 0, .219), .109, .436, sides=22)
        m.disc(BRASS, (0, 0, 2.422), .078, .132, sides=22)
    for i, (name, colour, side) in enumerate((("Silbersee", SEA, 1), ("Tannenpass", "#8B3330", -1),
                                              ("Oststrand", NAVY, 1), ("Westhafen", TEAL, -1))):
        pointer(m, name, colour, side, 1.633+i*.19)
