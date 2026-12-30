"""Small ceramic panorama of the fictional Lindenholm breakwater."""

from functools import lru_cache

from PIL import Image, ImageDraw

from printshop import MINT, NAVY, SNOW


@lru_cache
def mole():
    image = Image.new("RGB", (864, 288), "#c6e2de")
    d = ImageDraw.Draw(image)
    d.ellipse((498, 35, 665, 202), "#ffd07a")
    for x, y, w in ((357, 91, 94), (680, 53, 134), (72, 39, 101)):
        d.rounded_rectangle((x, y, x+w, y+8), 4, SNOW)
        d.rounded_rectangle((x+21, y-13, x+w-25, y+5), 10, SNOW)
    for x, y, s in ((294, 51, 24), (336, 31, 16), (247, 76, 11)):
        d.line([(x-s, y), (x-s*.35, y+2), (x, y+11), (x+s*.37, y+2), (x+s, y-3)], NAVY, 4)
    d.polygon([(0, 170), (70, 139), (120, 144), (185, 133), (300, 146), (362, 163),
               (590, 167), (793, 137), (864, 140), (864, 204), (0, 204)], "#79b5b3")
    d.rectangle((0, 169, 864, 288), "#39899b")
    d.polygon([(0, 154), (140, 156), (208, 164), (259, 185), (349, 199), (0, 206)], NAVY)
    d.polygon([(120, 164), (134, 64), (171, 64), (185, 164)], SNOW)
    for y, dx in ((76, 19), (121, 26)):
        d.polygon([(153-dx, y), (153+dx, y), (156+dx, y+18), (150-dx, y+18)], "#d97049")
    d.rectangle((131, 41, 174, 66), NAVY)
    d.rectangle((141, 45, 164, 58), "#ffde8c")
    d.polygon([(123, 41), (153, 21), (182, 41)], NAVY)
    d.rectangle((123, 64, 182, 70), NAVY)
    d.rectangle((145, 138, 158, 164), NAVY)
    d.polygon([(564, 203), (699, 203), (679, 226), (582, 226)], NAVY)
    d.polygon([(631, 82), (631, 195), (569, 195)], SNOW)
    d.polygon([(638, 113), (695, 195), (638, 195)], "#f1a86e")
    d.line((634, 78, 634, 204), NAVY, 4)
    for y in range(182, 284, 18):
        for x in range(y % 43, 864, 103):
            if 451 < x < 684 and y < 230:
                continue
            d.rounded_rectangle((x, y, x+66, y+4), 2, MINT if y % 4 else SNOW)
    for x in range(0, 865, 72):
        d.line((x, 0, x, 288), "#d8d8c6", 3)
    for y in range(0, 289, 72):
        d.line((0, y, 864, y), "#d8d8c6", 3)
    return image


def fliesenbild(m):
    m.box("enamel", (0, -.013, .361), (2.169, .026, .729), .009)
    if m.lod < 2:
        m.box("ivory", (0, -.026, .361), (2.158, .009, .718))
        m.panel(mole(), (0, -.032, .361), 2.152, .714)
