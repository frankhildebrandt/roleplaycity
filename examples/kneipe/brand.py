"""Hand-drawn house mark, lettering and small printed labels for Kuttermond."""

from functools import lru_cache
from math import cos, sin, tau

from PIL import Image, ImageDraw, ImageFont

NAVY = "#132D3F"
INK = "#10242F"
GOLD = "#FEBB59"
CREAM = "#FFF0C9"
RED = "#F36843"
MINT = "#70D1C0"


@lru_cache(maxsize=48)
def font(style, size):
    mac, win, linux = {
        "slab": ("Georgia Bold", "georgiab", "DejaVuSerif-Bold"),
        "script": ("Georgia Italic", "georgiai", "DejaVuSerif-Italic"),
        "condensed": ("DIN Condensed Bold", "arialnb", "DejaVuSansCondensed-Bold"),
        "sans": ("Arial Bold", "arialbd", "DejaVuSans-Bold"),
    }[style]
    for path in (f"/System/Library/Fonts/Supplemental/{mac}.ttf", f"C:/Windows/Fonts/{win}.ttf",
                 f"/usr/share/fonts/truetype/dejavu/{linux}.ttf"):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(d, x, y, label, size, color=CREAM, style="slab", align="mm", width=None):
    f = font(style, size)
    if width and f.getlength(label) > width:
        f = font(style, int(size * width / f.getlength(label)))
    d.text((x, y), label, font=f, fill=color, anchor=align)


def star(d, x, y, r, color=GOLD):
    d.polygon([(x + sin(i * tau / 8) * r * s, y + cos(i * tau / 8) * r * s) for i in range(8)
               for s in [.29 if i % 2 else 1]], fill=color)


def waves(d, x, y, width, height, color, weight):
    d.line([(x + i * width / 160, y + height * sin(i * tau / 40)) for i in range(161)],
           fill=color, width=weight, joint="curve")


def cutter(d, x, y, r, bg=NAVY):
    """The same crescent and gaff sail appear on every Kuttermond product."""
    def polygon(color, *pairs):
        d.polygon([(x + a * r, y + b * r) for a, b in pairs], fill=color)

    def disc(a, b, size, color):
        d.ellipse((x + (a - size) * r, y + (b - size) * r,
                   x + (a + size) * r, y + (b + size) * r), fill=color)

    disc(-.08, -.12, .74, GOLD)
    disc(.14, -.29, .68, bg)
    star(d, x + .42 * r, y - .57 * r, r * .14, CREAM)
    star(d, x + .67 * r, y - .28 * r, r * .07)
    star(d, x - .32 * r, y - .61 * r, r * .07, CREAM)
    polygon(CREAM, (-.067, -.72), (-.025, -.72), (-.025, .26), (-.067, .26))
    polygon(RED, (-.02, -.72), (.315, -.67), (-.02, -.56))
    polygon(CREAM, (-.12, -.49), (-.12, .153), (-.66, .22))
    polygon(RED, (.04, -.48), (.46, -.20), (.64, .14), (.04, .14))
    polygon(CREAM, (.04, -.32), (.49, -.13), (.53, -.043), (.04, -.21))
    polygon(bg, (-.86, .24), (.97, .13), (.6, .54), (-.66, .56))
    polygon(CREAM, (-.84, .30), (.9, .18), (.59, .49), (-.64, .52))
    polygon(RED, (-.71, .42), (.72, .33), (.59, .49), (-.64, .52))
    for j, color in enumerate((MINT, CREAM)):
        size = r * (.90 - .23 * j)
        waves(d, x - size, y + r * (.61 + .17 * j), size * 2, r * .041, color, max(2, round(r * .057)))


def badge():
    image = Image.new("RGB", (480, 480), NAVY)
    d = ImageDraw.Draw(image)
    for margin, color, width in ((9, GOLD, 9), (24, CREAM, 3)):
        d.ellipse((margin, margin, 479 - margin, 479 - margin), outline=color, width=width)
    cutter(d, 240, 240, 197)
    return image


def fascia():
    image = Image.new("RGB", (1800, 256), NAVY)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((8, 8, 1791, 247), radius=20, outline=GOLD, width=5)
    d.rounded_rectangle((20, 20, 1779, 235), radius=14, outline="#92623E", width=2)
    for cx in (184, 1616):
        for j in range(3):
            start = cx - 88 + 17 * j
            waves(d, start, 120 + j * 23, 176 - 34 * j, 7, MINT if j == 1 else GOLD, 6)
        star(d, cx, 79, 22, CREAM)
    title = "KUTTERMOND"
    face = font("slab", 136)
    spacing = (1160 - sum(face.getlength(c) for c in title)) / (len(title) - 1)
    for dy, color in ((6, "#BC6837"), (0, CREAM)):
        x = 320
        for letter in title:
            d.text((x, 99 + dy), letter, font=face, fill=color, anchor="lm")
            x += face.getlength(letter) + spacing
    text(d, 900, 201, "H A F E N K N E I P E     •     L I N D E N H O L M", 36, GOLD, "sans")
    for x in (413, 1387):
        d.line((x - 81, 200, x + 81, 200), fill=MINT, width=3)
    return image


def label(flavour, bg):
    image = Image.new("RGB", (240, 288), bg)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((4, 4, 235, 283), radius=22, outline=GOLD, width=5)
    cutter(d, 120, 97, 82, bg)
    text(d, 120, 194, "KUTTERMOND", 24, width=209)
    text(d, 120, 239, flavour, 44, GOLD, "condensed", width=201)
    return image.resize((160, 192), Image.Resampling.LANCZOS)


def regulars():
    image = Image.new("RGB", (544, 144), NAVY)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((6, 6, 537, 137), radius=15, outline=GOLD, width=5)
    text(d, 272, 74, "STAMMTISCH", 67, CREAM, "condensed", width=414)
    for x in (49, 495):
        star(d, x, 72, 16)
    return image
