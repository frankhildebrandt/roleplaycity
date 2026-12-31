"""Small marks baked into the finish of a particular piece of tableware."""

from math import cos, sin, tau
from random import Random

import numpy as np
from PIL import Image, ImageColor, ImageDraw

import schrift


def tide(draw, x, y, radius, colour, *, start=0, stop=360, width=3):
    """Leave a broken, slightly uneven edge where a drop has dried."""
    rng = Random(x + 103 * y + radius)
    for degree in range(start, stop):
        a = degree * tau / 360
        r = radius + 0.8 * sin(5 * a) + 0.6 * cos(13 * a) + rng.uniform(-0.7, 0.7)
        if sin(3 * a) + rng.random() > -0.5:
            draw.line([(x + d * cos(a), y + d * sin(a)) for d in (r, r - rng.uniform(0, width))], colour, 2)


def dregs(draw):
    """Unwrap the dry tide lines down the inner wall to the last sip in the well."""
    for r, colour in ((89, "#E4CDA9"), (79, "#EDDABB"), (58, "#E1BB89"), (53, "#F6E2BC")):
        draw.ellipse((360 - r, 128 - r, 360 + r, 128 + r), colour)
    tide(draw, 360, 128, 89, "#B57442", start=-45, stop=226)
    tide(draw, 360, 128, 58, "#C39058", start=160, stop=437, width=5)
    for angle, length in ((1.2, 14), (3.4, 22), (3.52, 9), (4.8, 29), (5.8, 10)):
        draw.line([(360 + r * cos(angle), 128 + r * sin(angle)) for r in (87, 87 - length)], "#C39161", 3)
    draw.ellipse((329, 99, 395, 161), "#BA7640")
    draw.ellipse((334, 106, 394, 160), "#65301C")
    draw.ellipse((341, 115, 392, 156), "#44251C")
    draw.arc((341, 115, 392, 156), 24, 137, "#DE9E66", 2)
    rng = Random(31)
    for _ in range(64):
        a, radius = rng.uniform(0, tau), rng.uniform(22, 52)
        x, y = 360 + radius * cos(a), 128 + radius * sin(a)
        draw.ellipse((x - 1, y - 1, x + 1, y + 1), rng.choice(("#FFDC96", "#B57339", "#945931")))


def foam(draw):
    """Carry the shop's existing linden leaf through the milk rosette."""
    draw.ellipse((261, 29, 459, 227), "#AE5F2A")
    draw.ellipse((268, 36, 452, 220), "#D99658", outline="#E7B97C", width=5)
    rng = Random(87)
    for _ in range(165):
        a, radius = rng.uniform(0, tau), rng.uniform(77, 95)
        x, y = 360 + radius * cos(a), 128 + radius * sin(a)
        draw.ellipse((x - 1, y - 1, x + 1, y + 1), rng.choice(("#FFDF9F", "#AF652E")))
    for i in range(4):
        r = 72 - i * 15
        draw.arc((360 - r, 120 - r, 360 + r, 120 + r), -10, 190, fill="#FFF2D3", width=7)
    schrift.leaf(draw, 360, 105, 37, "#FFF4E0", "#FFF4E0")


def porcelain(empty):
    """One print for the saucer, cup interior and vertical strip of exterior glaze."""
    image = Image.new("RGB", (512, 256), "#FFF6DC")
    d = ImageDraw.Draw(image)
    for r, colour, width in ((108, schrift.PINE, 4), (100, schrift.GOLD, 2), (60, "#E2C79F", 3)):
        d.ellipse((120 - r, 128 - r, 120 + r, 128 + r), outline=colour, width=width)
    for x in (31, 209):
        schrift.leaf(d, x, 128, 8, schrift.PINE, schrift.IVORY)
    if empty:
        tide(d, 131, 140, 34, "#C3905E", start=-70, stop=206, width=5)
        tide(d, 131, 140, 35, "#935131", start=-12, stop=84, width=2)
        d.ellipse((161, 155, 169, 163), "#A56334")
        d.ellipse((168, 167, 171, 170), "#BD8A52")
        dregs(d)
    else:
        foam(d)
    for row, colour in ((19, "#246451"), (132, "#205847"), (165, "#174A3C"),
                        (174, schrift.GOLD), (181, schrift.PINE), (220, "#D5A361"), (239, "#F3CC86")):
        d.rectangle((480, row, 511, 255), fill=colour)
    return image


def response(image, empty):
    """Keep dry residue, wet coffee, glazed china and the brass spoon on one ORM atlas."""
    pixels = np.asarray(image)
    red, green, blue = pixels.transpose(2, 0, 1)
    y, x = np.indices(red.shape)
    finish = np.full((*red.shape, 3), (255, 58, 0), dtype="uint8")
    if empty:
        stain = (red > green) & (green > blue) & (red < 242) & (x < 480)
        finish[stain] = (244, 157, 0)
        finish[stain & (red < 110)] = (236, 40, 0)
    else:
        finish[(x - 360)**2 + (y - 128)**2 < 100**2] = (255, 201, 0)
    cx, cy = (107, 119) if empty else (120, 128)
    finish[(x - cx)**2 + (y - cy)**2 < 36**2, 0] = 217
    finish[(pixels == ImageColor.getrgb(schrift.GOLD)).all(axis=2)] = (255, 79, 159)
    finish[220:, 480:] = (255, 71, 204)
    return finish
