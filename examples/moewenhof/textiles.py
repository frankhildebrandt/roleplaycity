"""A woven rug and a linocut of a sailing boat in the tidal channel."""

from functools import cache
from math import cos, sin
from random import Random

import numpy as np
from PIL import Image, ImageDraw

from finishes import ASH, BLUE, CHESTNUT, DARK, GREEN, INK, MILK, REED, RUST, SAGE, SAND, SUN, TEAL, WHITE


@cache
def weave():
    image = Image.new("RGB", (576, 384), RUST)
    d = ImageDraw.Draw(image)

    def diamond(x, y, r, colour):
        d.polygon([(x-r, y), (x, y-r), (x+r, y), (x, y+r)], colour)

    for i, colour in enumerate((INK, SAND, RUST, MILK, TEAL)):
        margin = 4+i*8
        d.rectangle((margin, margin, 575-margin, 383-margin), outline=colour, width=6)
    for x in range(48, 575, 32):
        for y in (58, 326):
            diamond(x, y, 13, MILK)
            diamond(x, y, 6, TEAL)
    for x in (136, 288, 440):
        for size, colour in ((96, SAND), (84, BLUE), (66, MILK), (56, TEAL), (34, SUN), (19, RUST)):
            diamond(x, 192, size, colour)
        for i in (-1, 1):
            for j in (-1, 1):
                diamond(x+62*i, 192+74*j, 18, MILK)
    y, x = np.indices((384, 576))
    thread = np.where((x//3+y//2) % 2, x, y)
    tone = np.where(thread % 3, 1.025, .86)
    return Image.fromarray((np.asarray(image)*tone[..., None]).clip(0, 255).astype("uint8"))


def rug(m):
    base = m.box(DARK, (0, 0, .0045), (2.46, 1.64, .009))
    m.top(base, weave)
    if m.near:
        for side in (-1, 1):
            m.box(MILK, (side*1.245, 0, .004), (.03, 1.625, .008))
            if m.fine:
                for i in range(68):
                    length = .052 + .011*sin(1.43*i)
                    m.panel(SAND, (side*(1.259+length/2), -.798+i*.0238, .004), length, .013, (-90, 0, 0))


@cache
def printwork():
    image = Image.new("RGB", (768, 384), SAND)
    d = ImageDraw.Draw(image)
    rng = Random(221)
    d.ellipse((432, 35, 645, 248), SUN)
    for x, y in ((130, 73), (224, 120), (283, 55)):
        d.line([(x-41, y-15), (x-19, y-12), (x, y), (x+24, y-17), (x+48, y-22)], INK, 5)
    d.polygon([(0, 147), (130, 169), (196, 159), (340, 181), (768, 170), (768, 384), (0, 384)], GREEN)
    d.rectangle((0, 186, 768, 384), TEAL)
    for i in range(126):
        x, y = rng.randrange(768), rng.randrange(191, 379)
        d.line((x, y, x+rng.randrange(12, 80), y), rng.choice((SAGE, BLUE, GREEN)), rng.randrange(1, 5))
    d.polygon([(278, 234), (436, 234), (412, 257), (302, 257)], INK)
    d.polygon([(290, 223), (351, 223), (351, 63)], MILK)
    d.polygon([(365, 223), (425, 223), (365, 104)], RUST)
    d.line((358, 58, 358, 238), CHESTNUT, 5)
    d.polygon([(0, 222), (193, 322), (336, 354), (768, 290), (768, 384), (0, 384)], INK)
    for i in range(88):
        x = rng.choice((rng.randrange(140), rng.randrange(603, 768)))
        y = rng.randrange(292, 401)
        a = rng.uniform(-.42, .39)
        length = rng.randrange(72, 179)
        u, v = x + sin(a)*length, y - cos(a)*length
        d.line((x, y, u, v), rng.choice((GREEN, REED, INK)), 5)
        d.line((u, v, u+sin(a)*28, v-cos(a)*28), rng.choice((RUST, MILK, ASH)), 8)
    return image


def print_frame(m):
    m.framed(CHESTNUT, (0, -.036, .546), (2.088, .072, 1.092), printwork, (1.998, .999), .012)
    if m.near:
        if m.fine:
            for x in (-1.007, 1.007):
                m.box(WHITE, (x, -.075, .546), (.015, .006, 1.007))
        for z in (.035, 1.057):
            m.box(WHITE, (0, -.075, z), (2.017, .006, .015))
