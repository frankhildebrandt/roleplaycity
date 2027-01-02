"""Original screen prints for the backlit cases at Ironhook Field."""

from math import cos, pi, sin, tau
from random import Random

import numpy as np
from PIL import Image, ImageDraw, ImageFont

PAPER, INK, GOLD, RED = "#FFE5B3", "#142735", "#F8B448", "#C74831"
BOLD, DISPLAY, SERIF = "Arial Bold", "DIN Condensed Bold", "Georgia Bold"


def type_at(d, pos, text, size, colour, face=BOLD, anchor="mm"):
    font = ImageFont.truetype(face + ".ttf", size)
    d.text(pos, text, fill=colour, font=font, anchor=anchor)


def stock(image):
    """Repeatable paper tooth and faded ink, quantised to keep the prints small."""
    rng = np.random.default_rng(42)
    grain = rng.choice([-9, 0, 8], (*image.size[::-1], 1), p=(.07, .86, .07))
    rgb = np.clip(np.asarray(image) + grain, 0, 255).astype("uint8")
    return Image.fromarray(rgb).quantize(96, method=Image.Quantize.MEDIANCUT).convert("RGB")


def harbor():
    """Sunset behind the stepped skyline, a riveted suspension bridge and a departing tug."""
    image = Image.new("RGB", (1536, 512), "#E37A4B")
    d = ImageDraw.Draw(image)
    rng = Random(82)
    d.ellipse((853, 33, 1181, 361), GOLD)
    for i in range(10):
        y = 114 + i * 22
        d.rectangle((0, y, 1536, y + i), "#F19A56")
    for colour, low in [("#AF5150", 174), ("#553949", 210), ("#273242", 267)]:
        x = -4
        while x < 1536:
            w = rng.randint(27, 85)
            y = rng.randint(low, 354)
            if 560 < x < 880:
                y -= rng.randint(41, 96)
            d.rectangle((x, y, x + w, 394), colour)
            d.rectangle((x + 6, y - 10, x + w - 9, y), colour)
            for u in range(x + 6, x + w - 5, 9):
                for v in range(y + 7, 384, 13):
                    if rng.random() < 0.26:
                        d.rectangle((u, v, u + 3, v + 5), GOLD)
            x += w + rng.randint(0, 9)
    for x, y in [(710, 89), (787, 137), (1210, 163)]:
        for i in range(4):
            w = 36 - 8 * i
            d.rectangle((x - w, y - i * 17, x + w, 374), INK)
            d.line((x - w, y - i * 17, x - w, 342), GOLD, 3)
        d.line((x, y - 86, x, y), INK, 4)
    d.rectangle((0, 390, 1536, 512), "#275261")
    for i in range(440):
        x, y = rng.randrange(1536), rng.randrange(390, 512)
        d.line((x, y, x + rng.randint(4, 60), y), GOLD if abs(x - 1018) < 112 else INK, 2)
    for left, right in [(0, 535), (535, 1345), (1345, 2155)]:
        for x in range(left, right, 4):
            t = (x - left) / (right - left)
            y = 102 + 715 * t * (1 - t)
            d.line((x, y, x + 5, y + 715 * (1 - 2*t)*5/(right-left)), INK, 8)
            if (x - left) % 32 == 0:
                d.line((x, y, x, 319), INK, 3)
        d.rectangle((right - 22, 86, right + 22, 413), INK)
        for y in (90, 119, 365):
            d.rectangle((right - 31, y, right + 31, y + 13), INK)
    d.rectangle((0, 315, 1536, 337), INK)
    for x in range(0, 1536, 24):
        d.polygon([(x, 319), (x + 18, 319), (x + 9, 332)], "#AC6346")
    d.polygon([(992, 423), (1189, 423), (1162, 448), (1010, 448)], INK)
    d.rectangle((1070, 397, 1146, 424), PAPER)
    d.rectangle((1088, 376, 1128, 398), INK)
    d.rectangle((1034, 382, 1053, 425), RED)
    for x in range(1075, 1144, 13):
        d.rectangle((x, 402, x + 8, 411), INK)
    d.polygon([(0, 0), (469, 0), (297, 512), (0, 512)], INK)
    d.line((460, 0, 288, 512), GOLD, 4)
    type_at(d, (43, 82), "T H E   I S L A N D   O F", 21, GOLD, anchor="lm")
    type_at(d, (35, 217), "KLINT", 177, PAPER, DISPLAY, "lm")
    type_at(d, (42, 352), "Ironhook Field", 31, PAPER, SERIF, "lm")
    type_at(d, (43, 402), "A R R I V A L S", 20, GOLD, anchor="lm")
    return stock(image)


def signal():
    image = Image.new("RGB", (512, 768), "#D85636")
    d = ImageDraw.Draw(image)
    d.ellipse((29, 169, 595, 735), "#171A25")
    for i in range(12, 176, 6):
        d.ellipse((29+i, 169+i, 595-i, 735-i), outline="#525061", width=2)
    d.ellipse((208, 348, 416, 556), GOLD)
    d.ellipse((302, 442, 322, 462), INK)
    for i, h in enumerate([52, 126, 201, 111, 158, 84]):
        d.rectangle((21+i*29, 478-h/2, 40+i*29, 478+h/2), PAPER)
    type_at(d, (20, 87), "SIGNAL", 138, PAPER, DISPLAY, "lm")
    type_at(d, (359, 102), "RECORDS", 38, PAPER, DISPLAY, "lm")
    type_at(d, (313, 411), "SIDE  A", 17, INK)
    d.rectangle((0, 680, 512, 768), "#191B27")
    type_at(d, (256, 724), "USED VINYL   /   NEW SOUNDS", 26, "#C4D2BA")
    return stock(image)


def pier():
    image = Image.new("RGB", (512, 768), "#164442")
    d = ImageDraw.Draw(image)
    peach = "#F5C1A1"
    type_at(d, (256, 74), "Pier Coffee", 72, peach, SERIF)
    type_at(d, (256, 146), "R O A S T E D   O N   K L I N T", 18, PAPER)
    d.ellipse((44, 203, 468, 627), "#DF6844")
    for x in (179, 229, 279):
        d.line([(x + sin(i/24)*12, i+220) for i in range(151)], PAPER, 8)
    d.ellipse((303, 403, 450, 537), outline=PAPER, width=23)
    d.ellipse((47, 537, 466, 619), INK)
    d.ellipse((54, 530, 453, 600), peach)
    d.pieslice((81, 255, 380, 569), 0, 180, PAPER)
    d.ellipse((81, 366, 380, 459), PAPER)
    d.ellipse((97, 381, 364, 446), "#452233")
    d.arc((135, 393, 335, 434), 180, 352, GOLD, 5)
    type_at(d, (256, 692), "FIRST CUP AT DAWN", 44, PAPER, DISPLAY)
    return stock(image)


def sterling():
    image = Image.new("RGB", (512, 768), "#1C3936")
    d = ImageDraw.Draw(image)
    d.rectangle((18, 18, 493, 749), outline="#D4AB67", width=3)
    for x, y, r, colour in [(113, 293, 69, GOLD), (382, 234, 84, "#F6A880"), (233, 170, 110, "#D95D4E")]:
        d.line((x, y, 244, 512), "#A5B487", 9)
        for i in range(10):
            a = tau * i / 10
            u, v = x+r*cos(a)*0.66, y+r*sin(a)*0.66
            d.ellipse((u-r/3, v-r/3, u+r/3, v+r/3), colour)
        d.ellipse((x-r/2, y-r/2, x+r/2, y+r/2), "#753934")
        for i in range(61):
            a, radius = i*pi*0.764, r*0.05*i**0.5
            u, v = x+radius*cos(a), y+radius*sin(a)
            d.ellipse((u-3, v-3, u+3, v+3), PAPER)
    for x, y in [(62, 388), (441, 355), (364, 439)]:
        d.polygon([(x, y), ((x+243)/2, y+5), (244, 507), ((x+243)/2, 482)], "#79A080")
    type_at(d, (256, 570), "Sterling", 87, PAPER, SERIF)
    type_at(d, (256, 648), "F L O R I S T", 34, "#F2D5A5")
    type_at(d, (256, 710), "FRESH CUTS  /  DAILY", 18, "#E4AE8C")
    return stock(image)
