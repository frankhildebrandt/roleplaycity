"""Colour and material wear for the small counter props."""

from math import tau
from random import Random

import numpy as np
from PIL import Image, ImageDraw

from brand import GOLD, MINT, NAVY, cutter, text, waves

PLATE = (176, 23, 505, 137)


def enamel_mask():
    """Keep paint chips in register between the colour and metal maps."""
    mask = Image.new("L", (640, 160))
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle(PLATE, 35, 255)
    rng = Random(486)
    for _ in range(230):
        x = rng.randrange(174, 502)
        y = rng.choice((24, 136)) + rng.randint(-7, 7)
        d.ellipse((x, y, x + rng.randrange(1, 21), y + rng.randrange(1, 8)), 0)
    for _ in range(43):
        x, y = rng.randrange(175, 504), rng.randrange(35, 122)
        d.line((x, y, x + rng.randint(8, 39), y - 12), rng.randint(54, 190), rng.choice((1, 2)))
    return mask


def opener_finish(atlas):
    """Pack roughness into green and exposed steel into blue, sharing the colour UVs."""
    finish = Image.new("RGB", atlas.image.size, (255, 92, 255))
    x, y, w, h = atlas.rects["enamel"]
    finish.paste((255, 138, 0), (x, y, x + w, y + h), enamel_mask())
    x, y, w, h = atlas.rects["pearl"]
    finish.paste((255, 56, 255), (x, y, x + w, y + h))
    return finish.reduce(2)


def enamel():
    """Expose the brushed steel at the tool end and where fingers rub through the enamel."""
    y, x = np.indices((160, 640))
    grain = .77 + .25 * np.sin(.053 * y + .009 * x) ** 2 + .07 * np.cos(3.2 * y)
    steel = Image.fromarray((grain[..., None] * (203, 217, 220)).astype("uint8"))
    rng = Random(226)
    d = ImageDraw.Draw(steel)
    for _ in range(139):
        x, y = rng.randrange(640), rng.randrange(160)
        d.line((x, y, x + rng.randrange(6, 61), y + rng.randrange(-2, 3)), rng.choice(("#7F9298", "#E1E9E8")))
    for _ in range(38):
        x, y = rng.randrange(119, 144), rng.randrange(55, 106)
        d.line((x, y, x + rng.randrange(5, 23), y - 6), rng.choice(("#595A52", "#F8E8CF")), 2)

    image = steel.copy()
    d = ImageDraw.Draw(image)
    d.rounded_rectangle(PLATE, 35, NAVY, "#49666F", 5)
    d.rounded_rectangle((187, 34, 494, 126), 25, outline=GOLD, width=3)
    cutter(d, 341, 79, 49)
    for x in (205, 401):
        for y in (70, 87):
            waves(d, x, y, 76, 4, MINT, 3)
    return Image.composite(image, steel, enamel_mask())


def receipt():
    """Match the drinks board prices. A wet glass has left part of a ring on the thermal paper."""
    image = Image.new("RGB", (304, 420), "#F5EDD8")
    d = ImageDraw.Draw(image, "RGBA")
    ink = "#453D39"
    text(d, 152, 42, "KUTTERMOND", 32, ink, width=268)
    text(d, 152, 79, "Westhafen   ·   Nr. 082", 21, ink, "sans")
    for y in (105, 212, 337):
        for x in range(20, 282, 14):
            d.line((x, y, x + 7, y), ink, 2)
    for y, name, price, size in ((138, "1  Kaigold", "3,80", 26), (180, "1  Sanddorn", "3,20", 26),
                                 (243, "SUMME EUR", "7,00", 29), (280, "BAR", "10,00", 20),
                                 (309, "ZURÜCK", "3,00", 20)):
        text(d, 20, y, name, size, ink, "sans", "lm", 182)
        text(d, 284, y, price, size, ink, "sans", "rm")
    text(d, 152, 372, "Bis bald am Kai!", 24, ink, "script")
    for r, width in ((126, 8), (134, 2), (121, 3)):
        d.arc((336 - r, 391 - r, 336 + r, 391 + r), 139, 253, (174, 96, 29, 68), width)
    d.line([(98, 287), (119, 310), (126, 299), (192, 230)], fill=(37, 89, 128, 195), width=5, joint="curve")
    for y in (111, 130, 170, 179, 253, 294, 337):
        d.line((0, y, 303, y), fill=(248, 243, 217, 127))
    return image


def glass(inside=False):
    """Join the lipstick across the top rim and leave a broken salt tide line on the outside."""
    y, x = np.indices((192, 512))
    a = tau * x / 512
    shine = .91 + .1 * np.cos(2 * a) + .27 * np.cos(3 * a + .66) ** 28 + .24 * np.cos(5 * a) ** 80
    base = (91, 137, 147) if inside else (148, 199, 203)
    color = shine[..., None] * base
    if not inside:
        edge = 123 + 6 * np.sin(3 * a) + 2 * np.sin(17 * a) + np.cos(41 * a)
        distance = y - edge
        crust = np.exp(-(distance / (2.3 + np.cos(13 * a))) ** 2) * (.79 + .2 * np.sin(9 * a))
        crust += .5 * np.exp(-((distance - 8) / 1.5) ** 2) * np.maximum(0, np.cos(7 * a))
        color += (13 * (distance > 0) - 36 * np.exp(-((distance + 3) / 2) ** 2))[..., None]
        color += crust[..., None] * ((255, 249, 221) - color)
    color[y < 4] = (230, 239, 223)
    lip = (x - 267) / 36
    depth = (8 if inside else 18) * (1 - lip ** 2) * (.89 + .11 * np.sin(6 * lip) + .08 * np.cos(22 * lip))
    pickup = .77 + .15 * np.sin(.47 * x + .06 * y) + .08 * np.cos(1.63 * x - .35 * y)
    pickup -= .38 * np.exp(-((x - 253 - .31 * y) / 2) ** 2)
    stain = np.clip((depth - y) / 2, 0, 1) * pickup
    color += stain[..., None] * ((152, 43, 52) - color)
    image = Image.fromarray(color.clip(0, 255).astype("uint8"))
    if inside:
        return image.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    d = ImageDraw.Draw(image, "RGBA")
    rng = Random(471)
    for _ in range(185):
        x = rng.randrange(512)
        y = int(edge[0, x] + rng.gauss(3, 5))
        d.ellipse((x, y, x + 1, y + 2), (251, 250, 229, 156))
    return image
