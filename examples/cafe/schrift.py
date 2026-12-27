"""Print artwork for the signs. Use the same system fonts as the game, never embed them."""

from functools import lru_cache
from math import cos, sin, tau

from PIL import Image, ImageDraw, ImageFont

PINE = "#113932"
INK = "#203535"
IVORY = "#FFF0CB"
GOLD = "#E7B568"
ROSE = "#E88B67"


@lru_cache(maxsize=60)
def font(size, style):
    files = {
        "roman": ("Georgia", "georgia", "DejaVuSerif"),
        "bold": ("Georgia Bold", "georgiab", "DejaVuSerif-Bold"),
        "italic": ("Georgia Italic", "georgiai", "DejaVuSerif-Italic"),
        "sans": ("Arial Bold", "arialbd", "DejaVuSans-Bold"),
    }
    mac, win, linux = files[style]
    for path in (
        f"/System/Library/Fonts/Supplemental/{mac}.ttf",
        f"C:/Windows/Fonts/{win}.ttf",
        f"/usr/share/fonts/truetype/dejavu/{linux}.ttf",
    ):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(d, xy, words, size, colour=IVORY, style="roman", anchor="mm"):
    d.text(xy, words, fill=colour, font=font(size, style), anchor=anchor)


def leaf(d, x, y, r, colour=GOLD, ink=PINE):
    def point(dx, dy):
        return x + r * dx, y + r * dy

    path = [
        (sin(t) ** 3, -0.75 * cos(t) + 0.32 * cos(2 * t) + 0.13 * cos(3 * t) + 0.065 * cos(4 * t))
        for t in (tau * i / 120 for i in range(120))
    ]
    d.polygon([point(px, py) for px, py in path], fill=colour)
    width = max(2, round(0.048 * r))
    d.line([point(-0.19, -1.12), point(0, -0.15)], fill=colour, width=width + 2)
    d.line([point(0, -0.22), point(0, 0.91)], fill=ink, width=width)
    for side in (-1, 1):
        for i in range(3):
            d.line(
                [point(0, 0.13 + i * 0.268), point(side * (0.63 - i * 0.115), -0.285 + i * 0.31)],
                fill=ink,
                width=width,
            )


def coffee(d, x, y, r):
    def line(points, colour=IVORY, pen=0.04):
        d.line(
            [(x + r * px, y + r * py) for px, py in points], fill=colour, width=round(r * pen), joint="curve"
        )

    line([(0.71, -0.26), (1.05, -0.27), (1.2, -0.18), (1.19, 0.04), (1.02, 0.16), (0.61, 0.20)], GOLD, 0.08)
    line(
        [
            (-0.8, -0.4),
            (0.8, -0.4),
            (0.76, -0.07),
            (0.61, 0.23),
            (0.36, 0.44),
            (-0.36, 0.44),
            (-0.61, 0.23),
            (-0.76, -0.07),
            (-0.8, -0.4),
        ],
        IVORY,
        0.07,
    )
    line([(-1.11, 0.59), (1.11, 0.59)], GOLD, 0.07)
    line([(-0.83, 0.72), (0.83, 0.72)], IVORY, 0.046)
    for k in (-0.35, 0, 0.35):
        line([(k + 0.07 * sin(i * 0.36), -0.54 - i * 0.034) for i in range(16)], GOLD)
    leaf(d, x, y, 0.245)


def title():
    image = Image.new("RGB", (1536, 192), PINE)
    d = ImageDraw.Draw(image)
    for x in (136, 1400):
        leaf(d, x, 98, 52)
        d.line((x - 91, 98, x - 70, 98), fill=GOLD, width=5)
        d.line((x + 70, 98, x + 91, 98), fill=GOLD, width=5)
    text(d, (768, 107), "C A F É    L I N D E", 114, style="bold")
    return image


def menu():
    image = Image.new("RGB", (1280, 640), INK)
    d = ImageDraw.Draw(image)
    d.rectangle((15, 15, 1264, 624), outline=GOLD, width=3)
    text(d, (640, 104), "Café Linde", 109, style="italic")
    for x in (219, 1061):
        d.line((x - 119, 107, x + 119, 107), fill=GOLD, width=3)
        leaf(d, x, 91, 36, GOLD, INK)
    d.line((640, 227, 640, 553), fill=GOLD, width=3)
    for x, name, items in (
        (
            80,
            "K A F F E E",
            (("Espresso", "2,40"), ("Flat White", "3,80"), ("Cappuccino", "3,60"), ("Filterkaffee", "2,90")),
        ),
        (
            701,
            "K O N D I T O R E I",
            (
                ("Croissant", "2,50"),
                ("Beeren-Tarte", "4,80"),
                ("Butterkuchen", "3,20"),
                ("Tageskuchen", "4,20"),
            ),
        ),
    ):
        text(d, (x, 217), name, 35, GOLD, "sans", "lm")
        for i, (label, price) in enumerate(items):
            y = 299 + i * 78
            text(d, (x, y), label, 48, anchor="lm")
            text(d, (x + 496, y), price, 49, IVORY, "italic", "rm")
    return image


def daily():
    image = Image.new("RGB", (512, 704), INK)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((12, 12, 499, 691), radius=29, outline=GOLD, width=4)
    text(d, (256, 93), "Heute", 84, style="italic")
    coffee(d, 246, 265, 117)
    text(d, (256, 419), "Flat White", 64, style="bold")
    text(d, (256, 500), "+ Croissant", 61, style="italic")
    d.line((91, 562, 421, 562), fill=GOLD, width=4)
    text(d, (256, 619), "5,90 €", 68, GOLD, "bold")
    return image
