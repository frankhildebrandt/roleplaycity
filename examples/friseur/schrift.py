"""Original Küstenschnitt lettering, scissors and tide lines. No bundled font files."""

from functools import lru_cache
from math import sin, tau

from PIL import Image, ImageDraw, ImageFont

from material import BRASS, CREAM, DEEP, GOLD, INK, LINEN, MINT, TEAL


@lru_cache(maxsize=48)
def font(size, serif):
    """Use a local face on each platform and centre on its actual ink bounds."""
    paths = (
        ("/System/Library/Fonts/Supplemental/Baskerville.ttc", 1),
        ("C:/Windows/Fonts/georgiab.ttf", 0),
        ("/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf", 0),
    ) if serif else (
        ("/System/Library/Fonts/Avenir Next.ttc", 2),
        ("C:/Windows/Fonts/arialbd.ttf", 0),
        ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 0),
    )
    for path, index in paths:
        try:
            return ImageFont.truetype(path, size, index)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(d, x, y, words, size, colour=LINEN, serif=False, width=None):
    face = font(size, serif)
    if width and face.getlength(words) > width:
        face = font(round(size*width/face.getlength(words)), serif)
    a, b, c, e = face.getbbox(words)
    d.text((round(x-(a+c)/2), round(y-(b+e)/2)), words, colour, font=face)


def scissors(d, x, y, r, colour=GOLD):
    """Two tapered blades, a pivot pin and open finger bows."""
    def p(a, b):
        return x+r*a, y+r*b

    for s in (-1, 1):
        d.polygon([p(s*.24, .38), p(-s*.36, -.72), p(-s*.18, -.56),
                   p(s*.07, -.04), p(s*.32, .32)], colour)
        d.ellipse((p(s*.35-.206, .275), p(s*.35+.206, .687)), outline=colour, width=round(r*.064))
    d.ellipse((p(-.066, -.098), p(.066, .034)), INK)
    d.ellipse((p(-.037, -.069), p(.037, .005)), LINEN)


def tide(d, x, y, width, colour, stroke):
    points = [(x+width*(i/120-.5), y+.049*width*sin(tau*i/60)) for i in range(121)]
    d.line(points, colour, stroke, joint="curve")


@lru_cache
def seal():
    image = Image.new("RGB", (512, 512), DEEP)
    d = ImageDraw.Draw(image)
    for inset, line, colour in ((15, 8, GOLD), (32, 3, BRASS)):
        d.ellipse((inset, inset, 511-inset, 511-inset), outline=colour, width=line)
    scissors(d, 256, 221, 193)
    for i, size in enumerate((220, 159)):
        tide(d, 256, 385+23*i, size, MINT, 7)
    for x in (93, 419):
        d.polygon([(x-11, 219), (x, 199), (x+11, 219), (x, 239)], CREAM)
    return image


@lru_cache
def fascia():
    image = Image.new("RGB", (2048, 264), DEEP)
    d = ImageDraw.Draw(image)
    text(d, 1024, 101, "KÜSTENSCHNITT", 208, LINEN, True, 1800)
    text(d, 1024, 217, "F R I S E U R     ·     L I N D E N H O L M", 49, GOLD, width=1080)
    for s in (-1, 1):
        for i in range(3):
            y = 206 + i*11
            d.line((1024+s*550, y, 1024+s*(919-59*i), y), BRASS if i != 1 else GOLD, 4)
    return image


@lru_cache
def label(words):
    image = Image.new("RGB", (576, 128), DEEP)
    d = ImageDraw.Draw(image)
    d.rectangle((9, 9, 566, 118), outline=BRASS, width=4)
    text(d, 288, 63, words, 68, LINEN, width=480)
    for x in (33, 543):
        d.ellipse((x-5, 59, x+5, 69), GOLD)
    return image


@lru_cache
def services():
    image = Image.new("RGB", (384, 640), LINEN)
    d = ImageDraw.Draw(image)
    d.rectangle((10, 10, 373, 629), outline=BRASS, width=5)
    scissors(d, 192, 109, 84, TEAL)
    d.line((57, 193, 327, 193), BRASS, 4)
    for i, service in enumerate(("SCHNITT", "FARBE", "BART", "PFLEGE")):
        text(d, 192, 250 + i*79, service, 53, DEEP, True, 272)
    tide(d, 192, 563, 192, TEAL, 6)
    return image
