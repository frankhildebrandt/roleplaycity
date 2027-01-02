"""An original travel print for the showroom, also used on the brochure cover."""

from functools import lru_cache
from random import Random

from PIL import Image, ImageDraw

from grafik import CREAM, GOLD, INK, RED, SEA, car, text


def lighthouse(d):
    d.polygon([(193, 364), (218, 111), (266, 111), (292, 364)], fill=CREAM)
    for x, y, w in ((213, 158, 58), (204, 247, 76)):
        d.polygon([(x, y), (x+w, y), (x+w+5, y+45), (x-5, y+45)], fill=RED)
    d.polygon([(250, 111), (266, 111), (292, 364), (261, 364)], fill="#be7750")
    for x, y in ((226, 130), (221, 216), (216, 302)):
        d.rounded_rectangle((x, y, x+12, y+18), radius=4, fill=INK)
    d.rectangle((217, 74, 265, 109), fill=INK)
    for x in (221, 236, 251):
        d.rectangle((x, 81, x+9, 104), fill=GOLD)
    d.polygon([(206, 75), (241, 53), (277, 75)], fill=INK)
    d.line((241, 59, 241, 32), fill=INK, width=5)
    d.rectangle((198, 108, 284, 118), fill=INK)
    d.rectangle((201, 88, 281, 107), outline=INK, width=4)


def harbour(d, rng):
    for x in range(843, 1330, 37):
        y = rng.randrange(205, 244)
        d.rectangle((x, y, x+39, 261), fill=rng.choice((CREAM, "#ffcb91", "#ed9e64")))
        d.polygon([(x-2, y), (x+19, y-18), (x+40, y)], fill=rng.choice((INK, RED, "#c8533a")))
        for dx in (6, 19, 30):
            d.rectangle((x+dx, y+5, x+dx+5, y+13), fill=INK)
    d.rectangle((1085, 147, 1125, 249), fill=CREAM)
    d.polygon([(1078, 151), (1105, 42), (1132, 151)], fill=INK)
    d.ellipse((1094, 160, 1116, 182), fill=SEA)
    for x, y, r in ((633, 296, 51), (909, 337, 84), (1191, 287, 36)):
        d.polygon([(x-r, y-6), (x+r, y-6), (x+.63*r, y+8), (x-.72*r, y+8)], INK)
        d.polygon([(x-.04*r, y-.16*r), (x-.04*r, y-1.6*r), (x-.94*r, y-.16*r)], CREAM)
        d.polygon([(x+.06*r, y-.16*r), (x+.06*r, y-1.31*r), (x+.71*r, y-.16*r)], GOLD)


@lru_cache
def panorama():
    rng = Random(82)
    image = Image.new("RGB", (1344, 480), "#8fdbda")
    d = ImageDraw.Draw(image)
    d.ellipse((286, 51, 573, 339), fill="#ffcc58")
    for x, y, w in ((26, 108, 132), (464, 92, 176), (750, 145, 92), (1154, 79, 284)):
        d.rounded_rectangle((x, y, x+w, y+9), radius=4, fill=CREAM)
        d.rounded_rectangle((x+w*.15, y-11, x+w*.76, y+3), radius=8, fill=CREAM)
    for x, y, r in ((340, 71, 16), (406, 108, 28), (474, 61, 17), (822, 80, 19), (783, 51, 11)):
        d.line((x-r, y, x-r*.45, y+2, x, y+.4*r, x+.45*r, y-1, x+r, y-4), fill=INK, width=5)
    d.polygon([(0, 191), (140, 212), (260, 182), (451, 230), (652, 187), (810, 214),
               (996, 167), (1199, 192), (1344, 109), (1344, 264), (0, 264)], "#48a9a8")
    d.rectangle((0, 253, 1344, 480), fill=SEA)
    for _ in range(113):
        x, y = rng.randrange(1344), rng.randrange(261, 441)
        d.line((x, y, x+rng.randrange(7, 76), y), fill=rng.choice(("#4fc2c0", "#18989e", "#8fd7cd")), width=3)
    harbour(d, rng)
    lighthouse(d)
    d.polygon([(0, 217), (85, 251), (138, 330), (230, 315), (354, 339), (489, 368),
               (696, 372), (936, 348), (1220, 338), (1344, 312), (1344, 480), (0, 480)], "#ffc677")
    d.polygon([(0, 329), (165, 365), (209, 328), (302, 345), (532, 394),
               (874, 366), (1125, 373), (1344, 344), (1344, 480), (0, 480)], INK)
    for x in (70, 142, 267, 1093, 1255, 1298):
        for _ in range(11):
            a, b = rng.randrange(-51, 51), rng.randrange(286, 372)
            d.polygon([(x-12, 439), (x+a, b), (x+a+6, b+31), (x+6, 441)], INK)
    text(d, 672, 434, "L I N D E N H O L M", 54, CREAM)
    for s in (-1, 1):
        d.line((672+286*s, 434, 672+377*s, 434), fill=GOLD, width=5)
    return image


@lru_cache
def brochure(title="KÜSTENWEGE", line="UNTERWEGS AM MEER"):
    image = Image.new("RGB", (240, 344), INK)
    d = ImageDraw.Draw(image)
    text(d, 120, 35, title, 27, CREAM, 216)
    image.paste(panorama().resize((240, 86), Image.Resampling.LANCZOS), (0, 67))
    d.rectangle((0, 154, 240, 287), fill="#e1ead6")
    car(d, 120, 239, .62)
    text(d, 120, 316, line, 16, GOLD)
    return image
