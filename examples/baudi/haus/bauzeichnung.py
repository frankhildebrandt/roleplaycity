"""An original project drawing for the sales hall, repeated at print size in the office."""

from functools import lru_cache

from PIL import Image, ImageDraw

from grafik import text
from wegweiser import GOLD, NAVY, PAPER, TEAL

BLUE = "#b5deda"
GRID = "#296863"


def measure(d, x, y, width, value):
    d.line((x-7, y, x+width+7, y), fill=GOLD, width=3)
    for u in (x, x+width):
        d.line((u, y-18, u, y+15), fill=GOLD, width=2)
        d.line((u-7, y+7, u+7, y-7), fill=GOLD, width=3)
    text(d, x+width/2, y+18, value, 20, GOLD)


def elevation(d, x):
    """Front elevation with a boarded door, window, rafters and dimension string."""
    for y in range(147, 288, 14):
        d.line((x, y, x+363, y), BLUE, 2)
    d.rectangle((x, 134, x+363, 292), outline=PAPER, width=5)
    d.polygon(((x-21, 135), (x+181, 41), (x+384, 135)), fill=GRID, outline=PAPER, width=5)
    d.line((x-21, 119, x+181, 25, x+384, 119), GOLD, 6)
    d.line((x+181, 44, x+181, 132), PAPER, 4)
    d.rectangle((x+45, 154, x+147, 294), fill=TEAL, outline=PAPER, width=5)
    d.line((x+57, 162, x+131, 224, x+57, 284), BLUE, 4)
    d.ellipse((x+127, 214, x+138, 225), fill=GOLD)
    d.rectangle((x+199, 157, x+322, 243), fill=TEAL, outline=PAPER, width=5)
    d.line((x+260, 157, x+260, 242), PAPER, 3)
    d.line((x+199, 196, x+322, 196), PAPER, 3)
    measure(d, x, 319, 363, "3 600")


def side(d, x):
    d.rectangle((x, 134, x+282, 293), outline=PAPER, width=5)
    d.rectangle((x-19, 40, x+301, 136), outline=GOLD, width=5)
    for i in range(12):
        d.line((x-8+i*26, 43, x-8+i*26, 131), BLUE, 2)
    for i in range(3):
        a = x+94*i
        d.line((a, 135, a, 293), PAPER, 5)
        d.line((a+2, 290, a+92, 136), BLUE, 3)
    measure(d, x, 319, 282, "2 800")


def detail(d, x):
    """Magnified corner joint with two peg holes and an exploded tenon."""
    d.ellipse((x-135, 47, x+135, 317), outline=BLUE, width=3)
    d.line((x-142, 135, x+145, 135), PAPER, 4)
    d.polygon(((x-105, 135), (x-105, 64), (x-28, 64), (x-28, 91), (x+86, 91),
               (x+86, 126), (x-28, 126), (x-28, 135)), outline=GOLD, width=5)
    d.rectangle((x-29, 162, x+47, 283), outline=PAPER, width=5)
    d.line((x-5, 162, x-5, 111, x+22, 111, x+22, 162), PAPER, 3)
    for y in (190, 251):
        d.ellipse((x-4, y-10, x+18, y+12), outline=GOLD, width=4)
    d.line((x+59, 227, x+136, 227, x+152, 206), BLUE, 3)


@lru_cache
def drawing():
    image = Image.new("RGB", (1920, 360), TEAL)
    d = ImageDraw.Draw(image)
    for x in range(28, 1920, 32):
        d.line((x, 0, x, 359), GRID, 1)
    for y in range(10, 360, 32):
        d.line((0, y, 1919, y), GRID, 1)
    d.rectangle((0, 0, 407, 359), NAVY)
    d.rectangle((394, 0, 407, 359), GOLD)
    text(d, 197, 91, "Baudi", 74, GOLD)
    text(d, 197, 183, "Gartenhaus", 49)
    text(d, 197, 245, "ENTWURF   /   01", 24, BLUE)
    elevation(d, 531)
    side(d, 1073)
    detail(d, 1651)
    return image


def bauzeichnung(m):
    m.images["plan"] = drawing()
    m.box("navy", (0, -.046, 1.745), (18.254, .092, 3.49))
    m.panel("plan", (0, -.098, 1.745), 18.18, 3.41)
    if m.lod < 2:
        for z in (.018, 3.472):
            m.box("ash", (0, -.093, z), (18.317, .064, .059))
    if m.lod == 0:
        for i in range(-4, 5):
            for z in (.019, 3.471):
                m.disc("slate", (i*2.186, -.127, z), .019, .025, "+y", 8)
