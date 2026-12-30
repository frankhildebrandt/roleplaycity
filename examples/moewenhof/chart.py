"""A folded chart and brass compass on the writer's desk in Weitblick."""

from functools import cache
from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from finishes import BRASS, CHESTNUT, DARK, INK, MILK, ROSE, RUST, SAND, SUN, TEAL, WHITE
from identity import gull, text


@cache
def chart():
    """Draw a small sketch of the island's ferry basins and a voyage down its eastern coast."""
    image = Image.new("RGB", (660, 404), MILK)
    draw = ImageDraw.Draw(image)
    draw.rectangle((8, 8, 651, 395), "#A0CFCA", TEAL, 4)
    for x in range(41, 648, 33):
        draw.line((x, 12, x, 391), "#82B4B1", 1)
    for y in range(41, 382, 33):
        draw.line((12, y, 647, y), "#82B4B1", 1)
    island = [(183, 38), (206, 29), (224, 52), (282, 46), (274, 58), (324, 76),
              (310, 101), (343, 113), (334, 137), (348, 168), (369, 206),
              (338, 213), (325, 234), (333, 250), (363, 247), (344, 292),
              (300, 309), (292, 342), (262, 361), (202, 357), (177, 323),
              (142, 309), (159, 288), (117, 286), (132, 244), (144, 234),
              (115, 214), (126, 181), (122, 134), (112, 95), (162, 46), (181, 62)]
    draw.line(island+[island[0]], "#D4E6C7", 15)
    draw.polygon(island, SAND, TEAL, 3)
    draw.ellipse((285, 163, 311, 189), "#79B4B6", TEAL, 2)
    draw.line((195, 40, 181, 113, 231, 173, 235, 248, 254, 352), CHESTNUT, 3)
    draw.line((121, 218, 234, 248, 344, 173), CHESTNUT, 3)
    draw.line((243, 26, 353, 62, 383, 175, 408, 297, 279, 383), RUST, 4)
    for x, y, label, offset in ((199, 39, "Nordkap", -67), (344, 172, "Oststrand", 61),
                                (119, 218, "Westhafen", -55), (256, 352, "Südhafen", -56)):
        draw.ellipse((x-6, y-6, x+6, y+6), RUST, WHITE, 2)
        text(draw, (x+offset, y-4), label, 19, INK, 92)
    draw.rectangle((440, 12, 647, 391), MILK)
    draw.rectangle((440, 12, 647, 98), TEAL)
    gull(draw, 544, 56, 32)
    text(draw, (544, 138), "LINDENHOLM", 26, TEAL, 182, "bold")
    text(draw, (544, 185), "Küstenfahrt", 28, INK, 184, "bold")
    for i, stop in enumerate(("Nordkap", "Oststrand", "Südhafen")):
        y = 247+48*i
        draw.line((461, y-24, 626, y-24), BRASS, 2)
        text(draw, (473, y), f"0{i+1}", 20, RUST, 24)
        text(draw, (558, y), stop, 20, TEAL, 125)
    for x in (220, 440):
        draw.line((x, 1, x, 402), "#8A9585", 2)
        draw.line((x+2, 1, x+2, 402), WHITE, 2)
    return image


def desk_chart(m):
    sheet = m.box(MILK, (0, 0, .002), (.66, .404, .004))
    m.top(sheet, chart)
    if not m.near:
        return
    m.disc(DARK, (.428, -.06, .012), .077, .024, sides=32 if m.fine else 18)
    m.disc(BRASS, (.428, -.06, .031), .079, .014, sides=36 if m.fine else 24)
    m.disc(INK, (.428, -.06, .04), .066, .004, sides=36 if m.fine else 24)
    if m.fine:
        for i in range(32):
            a = i*tau/32
            m.panel(WHITE, (.428+.062*cos(a), -.06+.062*sin(a), .043), .005, .001,
                    turn=(-90, 0, i*360/32))
        for i in range(8):
            c, s = cos(tau*i/8), sin(tau*i/8)
            shade = ROSE if i == 2 else WHITE
            tri = [(c*u-s*v, s*u+c*v, .043) for u, v in ((.014, -.005), (.06, 0), (.014, .005))]
            m.put(shade, gw.mesh(tri, [(0, 1, 2)], at=(.428, -.06, 0)))
        m.disc(BRASS, (.428, -.06, .045), .014, .009, sides=16)
        m.rail(SUN, [(-.288, -.168, .011), (-.143, -.102, .011)], .007, sides=6)
        m.rail(INK, [(-.143, -.102, .011), (-.127, -.095, .011)], .004, sides=6)
