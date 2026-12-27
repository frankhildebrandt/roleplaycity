"""Original Lindenholm harbour mark, lettering and wayfinding prints."""

from functools import lru_cache
from math import cos, sin, tau

from PIL import Image, ImageDraw, ImageFont

from finishes import PAINT

BLUE, NAVY, INK = "#16588a", "#113754", "#112e46"
SEA, MINT, SNOW, GOLD = "#228ba1", "#98e2da", "#fffdf2", "#ffc655"


@lru_cache(maxsize=60)
def font(size):
    for path in ("/System/Library/Fonts/Supplemental/DIN Alternate Bold.ttf",
                 "C:/Windows/Fonts/arialbd.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def label(d, xy, words, size, colour=SNOW, anchor="mm", width=None):
    if width:
        size = min(size, int(size * width / font(size).getlength(words)))
    d.text(xy, words, font=font(size), fill=colour, anchor=anchor)


def mark(d, x, y, r):
    """The light over two waves belongs to the fictional local service."""
    def points(*coords):
        return [(x+u*r, y+v*r) for u, v in coords]

    d.ellipse(points((-1, -1), (1, 1)), NAVY, outline=GOLD, width=max(2, round(.044*r)))
    d.ellipse(points((-.33, -.77), (.33, -.11)), GOLD)
    for sign in (-1, 1):
        d.polygon(points((sign*.22, -.31), (sign*.8, -.46), (sign*.8, -.2)), GOLD)
    d.rectangle(points((-.15, -.41), (.15, -.18)), fill=NAVY)
    d.rectangle(points((-.079, -.365), (.079, -.24)), fill=SNOW)
    d.polygon(points((-.25, -.42), (0, -.62), (.25, -.42)), NAVY)
    d.polygon(points((-.16, -.18), (.16, -.18), (.26, .30), (-.26, .30)), SNOW)
    d.polygon(points((-.20, .02), (.18, -.12), (.21, -.005), (-.22, .14)), SEA)
    for h, span, c in ((.32, .76, MINT), (.55, .565, SNOW)):
        d.line(points(*[(i*span/60, h+.062*sin(i*tau/69)) for i in range(-60, 61)]),
               fill=c, width=max(2, round(.09*r)))


@lru_cache
def station(title, location):
    image = Image.new("RGB", (1280, 256), BLUE)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 286, 255), NAVY)
    d.polygon(((285, 0), (316, 0), (286, 256), (255, 256)), SEA)
    d.rectangle((0, 243, 1280, 256), GOLD)
    mark(d, 136, 122, 105)
    label(d, (777, 84), "P O L I Z E I", 160, width=891)
    label(d, (783, 200), title + "   /   " + location, 52, width=898)
    return image


@lru_cache
def plaque(words, code):
    image = Image.new("RGB", (640, 144), NAVY)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 132, 144), SEA)
    d.rectangle((0, 132, 639, 144), GOLD)
    label(d, (66, 66), code, 78)
    label(d, (380, 65), words, 77, width=452)
    return image


@lru_cache
def dial():
    image = Image.new("RGB", (512, 512), SNOW)
    d = ImageDraw.Draw(image)
    d.ellipse((4, 4, 508, 508), outline=NAVY, width=9)
    for i in range(60):
        a = i*tau/60
        r = 226 if i % 5 else 198
        d.line((256+r*cos(a), 256+r*sin(a), 256+238*cos(a), 256+238*sin(a)),
               fill=NAVY, width=5 if i % 5 else 15)
    for i, t in enumerate(("3", "6", "9", "12")):
        label(d, (256+165*cos(i*tau/4), 256+165*sin(i*tau/4)), t, 52, NAVY)
    label(d, (256, 350), "LINDENHOLM", 22, SEA)
    d.line((142, 191, 256, 256, 402, 124), fill=NAVY, width=21, joint="curve")
    d.line((222, 209, 364, 409), fill=PAINT["red"], width=6)
    d.ellipse((240, 240, 272, 272), GOLD, outline=INK, width=4)
    return image


@lru_cache
def directory():
    image = Image.new("RGB", (480, 672), SNOW)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 480, 178), NAVY)
    mark(d, 87, 90, 67)
    label(d, (299, 68), "POLIZEI", 76)
    label(d, (298, 130), "L I N D E N H O L M", 31, GOLD)
    label(d, (240, 240), "Willkommen", 65, NAVY)
    for i, (name, hint) in enumerate((("Anliegen melden", "Am Empfang"),
                                      ("Fundsachen", "Abgabe & Abholung"),
                                      ("Gespräch", "Bitte kurz anmelden"))):
        y = 302+108*i
        d.line((35, y, 444, y), fill=MINT, width=4)
        d.ellipse((37, y+25, 99, y+87), SEA)
        label(d, (68, y+56), str(i+1), 40)
        label(d, (121, y+36), name, 41, NAVY, "lm", width=325)
        label(d, (121, y+77), hint, 31, BLUE, "lm", width=320)
    d.rectangle((0, 640, 480, 672), GOLD)
    return image


@lru_cache
def mat():
    image = Image.new("RGB", (512, 256), NAVY)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((14, 14, 497, 241), 12, outline=MINT, width=5)
    for x in range(50, 481, 24):
        d.line((x, 43, x, 213), fill="#1e4863", width=6)
    mark(d, 256, 110, 67)
    label(d, (256, 202), "L I N D E N H O L M", 34)
    return image
