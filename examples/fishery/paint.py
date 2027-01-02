"""Hand-lettered enamel colours, pier marks and working displays for the west coast."""

from functools import lru_cache
from math import cos, pi, sin
from random import Random

from PIL import Image, ImageDraw, ImageFont

from dock import BONE, BRASS, INK, RED, TEAL


def lettering(draw, x, y, label, size, ink=BONE, weight=1):
    font = ImageFont.load_default(size=size)
    plain = label.translate(str.maketrans("ÄÖÜ", "AOU"))
    left, top, right, bottom = font.getbbox(plain)
    ox, oy = x-(right+left)/2, y-(top+bottom)/2
    draw.text((ox, oy), plain, fill=ink, font=font, stroke_width=weight)
    for i, glyph in enumerate(label):
        if glyph in "ÄÖÜ":
            mid = ox + font.getlength(plain[:i]) + font.getlength(plain[i])/2
            for sign in (-1, 1):
                draw.circle((mid+sign*size*.111, oy+top-size*.117), size*.052, ink)


def weather(image):
    rng = Random(573)
    draw = ImageDraw.Draw(image, "RGBA")
    w, h = image.size
    for _ in range(w):
        x, y = rng.randrange(w), rng.randrange(h)
        draw.line((x, y, x+rng.randrange(1, 13), y+rng.randrange(-1, 2)), (207, 183, 142, 65))
    return image.quantize(64, method=Image.Quantize.MEDIANCUT)


def fish(d, x, y):
    d.ellipse((x-40, y-21, x+57, y+21), BONE)
    d.polygon([(x-26, y), (x-57, y-25), (x-54, y), (x-57, y+25)], BONE)
    d.ellipse((x+30, y-8, x+39, y+1), INK)
    d.arc((x+8, y-21, x+42, y+21), 95, 235, INK, 3)


def ring(d, x, y):
    d.ellipse((x-49, y-49, x+49, y+49), outline=BONE, width=19)
    for a in range(0, 360, 90):
        d.arc((x-49, y-49, x+49, y+49), a+30, a+60, RED, 19)


def signal(d, x, y):
    d.ellipse((x-9, y-9, x+9, y+9), BRASS)
    for r in (24, 42, 60):
        for a in (0, 180):
            d.arc((x-r, y-r, x+r, y+r), a-44, a+44, BONE, 7)


def wreck(d, x, y):
    d.polygon([(x-54, y-4), (x+50, y+30), (x-44, y+20)], BRASS)
    d.line((x-10, y+16, x+13, y-48), BONE, 5)
    d.polygon([(x+20, y-39), (x+6, y+3), (x+44, y+16)], BONE)


def enamel(icon, title, foot, colour):
    image = Image.new("RGB", (768, 192), colour)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 760, 184), 13, outline=BONE, width=4)
    d.line((171, 32, 171, 160), BRASS, 3)
    icon(d, 90, 92)
    lettering(d, 466, 74, title, min(76, 860//len(title)), BONE, 2)
    lettering(d, 466, 143, foot, min(32, 810//len(foot)), BRASS)
    return weather(image)


@lru_cache
def auction():
    return enamel(fish, "LOSFLUT", "F I S C H A U K T I O N", TEAL)


@lru_cache
def watch():
    return enamel(ring, "WESTGRUND", "S E E N O T R E T T U N G", "#173447")


@lru_cache
def smoke():
    return enamel(fish, "KIELRAUCH", "H E R I N G   /   B U C H E", "#73382C")


@lru_cache
def radio():
    return enamel(signal, "NULLWELLE", "P I R A T E N F U N K   9 1 , 8", INK)


@lru_cache
def camp():
    return enamel(wreck, "KIELBRUCH", "A B W R A C K P L A T Z", "#284348")


@lru_cache
def watch_path():
    return enamel(ring, "WACHWEG", "S E E N O T R E T T U N G", "#173447")


@lru_cache
def bunker_path():
    return enamel(signal, "BATTERIE  03", "9 1 , 8    M H z", "#494D40")


@lru_cache
def wreck_path():
    return enamel(wreck, "WRACKGANG", "K I E L B R U C H", "#70452D")


@lru_cache
def dial():
    image = Image.new("RGB", (256, 256), BONE)
    d = ImageDraw.Draw(image)
    for i in range(51):
        a = (i-25)*pi/30
        def point(r):
            return 128+r*sin(a), 128-r*cos(a)
        d.line((point(118), point(102 if i % 5 == 0 else 109)), RED if i > 42 else INK, 3)
        if i % 10 == 0:
            lettering(d, *point(83), str(i), 22, INK, 0)
    lettering(d, 128, 183, "kg", 27, TEAL)
    d.line((128, 128, 158, 33), RED, 5)
    d.ellipse((118, 118, 138, 138), INK)
    return image.quantize(32, method=Image.Quantize.MEDIANCUT)


@lru_cache
def lot():
    image = Image.new("RGB", (640, 256), INK)
    d = ImageDraw.Draw(image)
    d.rectangle((8, 8, 631, 247), outline=BRASS, width=3)
    for x, label, value in ((111, "LOS", "07"), (320, "KUTTER", "WH 14"), (529, "KILO", "28")):
        lettering(d, x, 47, label, 32, BRASS)
        lettering(d, x, 124, value, 61)
    d.line((20, 178, 620, 178), BRASS, 3)
    lettering(d, 320, 212, "D O R S C H     /     M O R G E N F A N G", 23)
    return weather(image)
