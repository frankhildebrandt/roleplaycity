"""Original sign and package artwork, rasterised from local fonts."""

from functools import lru_cache
from math import pi, sin

from PIL import Image, ImageDraw, ImageFont

from model import BLUE, CREAM, GOLD, NAVY, RED, SEA

FONTS = {
    "sans": ("Arial Rounded Bold", "arialbd", "DejaVuSans-Bold"),
    "serif": ("Georgia Bold", "georgiab", "DejaVuSerif-Bold"),
    "italic": ("Georgia Bold Italic", "georgiaz", "DejaVuSerif-BoldItalic"),
}


@lru_cache(maxsize=128)
def font(face, size):
    mac, win, linux = FONTS[face]
    for path in (f"/System/Library/Fonts/Supplemental/{mac}.ttf", f"C:/Windows/Fonts/{win}.ttf",
                 f"/usr/share/fonts/truetype/dejavu/{linux}.ttf"):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(draw, x, y, words, size, colour=CREAM, face="sans", width=None):
    f = font(face, size)
    if width and f.getlength(words) > width:
        f = font(face, max(1, int(size * width / f.getlength(words))))
    left, top, right, bottom = f.getbbox(words)
    draw.text((round(x - (left + right) / 2), round(y - (top + bottom) / 2)), words, colour, f)


def gull(d, x, y, r, colour=NAVY):
    p = [(x + r * i / 20, y - .33 * r * sin(abs(i) * pi / 26)) for i in range(-20, 21)]
    d.line(p, colour, max(2, round(.12 * r)), joint="curve")


def waves(d, x, y, length, colour, r=8, width=5):
    d.line([(x + i, y + sin(i * pi / (4 * r)) * r) for i in range(length + 1)],
           colour, width, joint="curve")


def sailboat(d, x, y, r, hull, sail, jib):
    def polygon(colour, *points):
        d.polygon([(x + u * r, y + v * r) for u, v in points], fill=colour)

    polygon(hull, (-1, -.17), (1, -.17), (.66, .16), (-.8, .16))
    polygon(sail, (.01, -1.84), (.01, -.27), (-.92, -.27))
    polygon(jib, (.1, -1.49), (.88, -.27), (.1, -.27))
    polygon(hull, (.1, -1.88), (.52, -1.75), (.1, -1.65))


def emblem():
    image = Image.new("RGB", (512, 512), NAVY)
    d = ImageDraw.Draw(image)
    d.ellipse((18, 18, 494, 494), fill=CREAM, outline=GOLD, width=8)
    d.ellipse((144, 82, 404, 342), fill=GOLD)
    gull(d, 147, 147, 37)
    gull(d, 191, 102, 22)
    sailboat(d, 259, 328, 114, NAVY, RED, SEA)
    for y, length, colour in ((365, 328, SEA), (402, 256, BLUE), (438, 170, SEA)):
        waves(d, 256 - length / 2, y, length, colour, 10, 14)
    return image


def ear(d, x, y, size, colour):
    d.line((x, y + size, x, y - size * .85), colour, max(2, round(size * .07)))
    for i in range(4):
        h = y + size * (.51 - .31 * i)
        for side in (-1, 1):
            w = side * size
            d.polygon([(x, h), (x + .28 * w, h - .11 * size), (x + .36 * w, h - .39 * size),
                       (x + .1 * w, h - .28 * size)], fill=colour)
    d.polygon([(x, y - size * .48), (x - .1 * size, y - size * .74),
               (x, y - size), (x + .1 * size, y - size * .74)], fill=colour)
