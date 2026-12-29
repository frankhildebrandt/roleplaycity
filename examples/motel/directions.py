"""Coastal enamel signs with printed directions and a symbol for kitchenette rooms."""

from functools import partial

from PIL import Image, ImageDraw

import art
import paint
from palette import BRASS, CORAL, GOLD, INK, NAVY, PETROL, SEA, SHELL, WHITE


def route(west):
    image = Image.new("RGB", (872, 320), SHELL)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((5, 5, 865, 313), radius=17, outline=PETROL, width=5)
    x = 686 if west else 186
    d.rounded_rectangle((x-161, 17, x+161, 302), radius=14, fill=PETROL)
    d.ellipse((x-91, 69, x+91, 251), fill=GOLD)
    delta = 1 if west else -1
    arrow = [(-67, -16), (10, -16), (-12, -43), (18, -57), (68, 0), (18, 57),
             (-12, 43), (10, 16), (-67, 16)]
    d.polygon([(x+a*delta, y+160) for a, y in arrow], fill=INK)
    x = 268 if west else 604
    art.lettering(d, (x, 54), "W E S T F L Ü G E L" if west else "O S T F L Ü G E L", 43, CORAL, width=423)
    d.line((x-208, 95, x+208, 95), fill=BRASS, width=4)
    for i, rooms in enumerate(("01 – 03", "11 – 13") if west else ("08 – 10", "18 – 20")):
        y = 144+i*94
        art.lettering(d, (x-140, y+5), ("EG", "1. OG")[i], 49, PETROL, width=121)
        art.lettering(d, (x+77, y), rooms, 86, NAVY, width=284)
    return image


def panel(m, artwork, width, height):
    paint.panel(m, artwork, INK, (0, -.01, 0), (width, .128, height), .046,
                ((7, BRASS), (5, INK)))
    for s in (-1, 1):
        m.disk(BRASS, (s*(width/2-.024), -.061, 0), .017, .023, "y", 8, 0)


def wing(m, west):
    panel(m, partial(route, west), 3.8, 1.45)


def landing():
    image = Image.new("RGB", (512, 96), NAVY)
    d = ImageDraw.Draw(image)
    art.lettering(d, (115, 46), "1. OG", 57, GOLD, width=147)
    d.line((212, 19, 212, 77), fill=SEA, width=4)
    art.lettering(d, (362, 46), "11 – 20", 71, WHITE, width=241)
    return image


def upstairs(m):
    panel(m, landing, 2.172, .481)
    for x in (-.875, .875):
        m.box(BRASS, (x, .016, .264), (.043, .048, .233), last=1)


def coffee():
    image = Image.new("RGB", (216, 119), PETROL)
    d = ImageDraw.Draw(image)
    d.ellipse((67, 35, 91, 75), outline=WHITE, width=6)
    d.rounded_rectangle((21, 33, 75, 82), 14, WHITE)
    d.rectangle((21, 33, 75, 53), WHITE)
    d.rounded_rectangle((13, 87, 87, 93), 3, GOLD)
    for x in (38, 57):
        d.line([(x, 24), (x-4, 17), (x, 9)], GOLD, width=4)
    art.lettering(d, (152, 55), "Küche", 38, WHITE, width=99)
    return image


def kitchen(m):
    paint.panel(m, coffee, BRASS, (0, -.005, 0), (.351, .043, .191), .017, ((4, BRASS),))
    m.disk(GOLD, (-.163, -.023, 0), .008, .016, "y", 8, 0)
