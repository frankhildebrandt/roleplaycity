"""Two personal details. Firewood from the orchard and a paddle board stored by the deck."""

from dataclasses import replace
from functools import cache
from math import sin

import greenware as gw
from PIL import Image, ImageDraw

from examples.restaurant.model import take_face
from finishes import BERRY, BRASS, CHALK, CLAY, GOLD, HONEY, INK, OAK, ONYX, TIDE, WALNUT, WOOD


def wheel(m, x, y):
    if not m.near:
        m.disc(ONYX, (x, y, .207), .209, .083, "+y", 28)
        return
    m.lathe(ONYX, (x, y, .207), [(.146, -.018), (.162, -.042), (.198, -.042),
                                (.209, -.016), (.209, .022), (.186, .041), (.15, .041),
                                (.146, -.018)], 16, (90, 0, 0))
    m.disc(CHALK, (x, y, .207), .148, .048, "+y", 16)
    if m.fine:
        m.disc(BERRY, (x, y, .207), .113, .058, "+y", 14)
    m.disc(BRASS, (x, y, .207), .054, .112, "+y", 10)


def cart(m):
    """A red timber Bollerwagen on four rubber wheels with a hinged drawbar."""
    m.solid("box", (0, 0, .35), (1.116, .714, .70))
    m.solid("handle", (.744, 0, .52), (.346, .197, 1.04))
    for x in (-.37, .37):
        m.disc(INK, (x, 0, .207), .033, .741, "+y", 10)
        for side in (-1, 1):
            wheel(m, x, side*.342)
    m.box(WALNUT, (0, 0, .386), (1.123, .59, .081), .01)
    for side in (-1, 1):
        for i in range(3 if m.near else 1):
            h = .074 if m.near else .212
            z = .478+i*.092 if m.near else .572
            m.box(BERRY, (0, side*.278, z), (1.048, .035, h))
            m.box(CLAY, (side*.543, 0, z), (.038, .591, h))
        for x in (-.433, .433):
            m.box(OAK, (x, side*.244, .59), (.055, .033, .328))
            if m.fine:
                m.box(BRASS, (x, side*.296, .539), (.047, .013, .258))
                for z in (.46, .628):
                    m.disc(INK, (x, side*.309, z), .012, .018, "+y", 8)
    m.rail(INK, [(.371, 0, .248), (.571, 0, .251), (.928, 0, 1.042)], .024)
    m.disc(WALNUT, (.928, 0, 1.042), .033, .379, "+y", 12)
    if m.near:
        for i, (x, z) in enumerate(((-.372, .523), (-.148, .538), (.081, .528), (.309, .537),
                                   (-.276, .72), (-.054, .736), (.184, .725), (.069, .91))):
            r, y = (.107 if i%2 else .113), .015*sin(i*1.41)
            m.disc((WALNUT, WOOD)[i%2], (x, y, z), r, .438, "+y", 9)
            if m.fine:
                m.disc(HONEY, (x, y, z), r*.813, .442, "+y", 9)
                m.disc(OAK, (x+.014, y, z+.01), .036, .445, "+y", 8)
    else:
        m.box(WOOD, (.017, 0, .632), (.836, .42, .385))


@cache
def waves():
    image = Image.new("RGB", (512, 96), CHALK)
    pen = ImageDraw.Draw(image)
    for band in (6, 14, 81, 89):
        pen.line((0, band, 511, band), HONEY if band in (14, 81) else INK, 4)
    for i, tone in enumerate((INK, TIDE, GOLD)):
        left = 37+i*22
        pen.polygon(((left, 22), (left+14, 22), (left+43, 74), (left+29, 74)), tone)
    pen.rounded_rectangle((176, 21, 343, 74), 11, TIDE)
    for x in range(180, 328, 14):
        pen.line((x, 48, x+11, 24), INK, 2)
        pen.line((x, 48, x+11, 72), INK, 2)
    pen.rounded_rectangle((244, 44, 272, 52), 4, INK)
    pen.ellipse((392, 19, 449, 76), "#EB8750")
    for j in range(3):
        y = 52+j*8
        pen.line([(378+i, y+3*sin(i*.225)) for i in range(91)], (TIDE, INK, TIDE)[j], 4)
    pen.line(((385, 29), (397, 31), (405, 38), (410, 31), (419, 26)), INK, 3)
    return image


def board(m):
    """A shaped nose and a separate paddle share two wooden wall cradles."""
    outline = [(-1.781, -.208), (-1.64, -.288), (-.983, -.354), (.216, -.365),
               (1.016, -.316), (1.556, -.199), (1.821, -.055), (1.849, 0)]
    points = outline + [(x, -z) for x, z in reversed(outline[:-1])]
    body = m.put(TIDE, gw.loft([points], .132, at=(0, -.081, 1.539), turn=(90, 0, 0)))
    if m.near:
        face = take_face(body, 1, -1)
        uv = body.positions[:, (0, 2)] / (3.63, -.73) + (.493, 2.608)
        m.parts.append((waves, replace(body, indices=face, uv0=uv)))
    m.solid("rack", (0, -.148, 1.332), (3.624, .29, 1.221))
    for x in (-1.093, .873):
        m.box(WALNUT, (x, -.04, 1.37), (.113, .08, 1.445), .009)
        m.box(OAK, (x, -.224, 1.149), (.102, .288, .072), .012)
        if m.near:
            m.box(HONEY, (x, -.332, 1.249), (.066, .053, .128), .012)
            m.box(OAK, (x+.213, -.114, .711), (.036, .228, .089), .014)
    m.disc(INK, (0, -.126, .783), .033, 2.192, "+x", 12)
    m.disc(HONEY, (-1.097, -.126, .783), .037, .182, sides=12)
    blade = [(.821, -.034), (1.08, -.133), (1.373, -.122), (1.432, -.057),
             (1.432, .063), (1.367, .121), (1.083, .133), (.821, .034)]
    m.put(OAK, gw.loft([blade], .048, at=(0, -.102, .783), turn=(90, 0, 0)))
    if m.fine:
        m.box(BRASS, (1.321, -.153, .783), (.023, .008, .22))
