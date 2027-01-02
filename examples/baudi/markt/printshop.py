"""Baudi's enamel colours, custom print plates and repeatable finishes."""

from functools import lru_cache
from random import Random

from PIL import Image, ImageDraw, ImageFont

from examples.baudi.hof.druck import AMBER, GOLD, PETROL, brand as imprint

DEEP, MINT, INK = "#073d40", "#56c7a1", "#172f32"
PAPER, WHITE = "#fff4d8", "#fffbed"
BLACK, DARK, STEEL, SILVER, ICE = "#1c282d", "#35474c", "#759095", "#b8ceca", "#e3ece5"
OAK, BIRCH, CEDAR, WALNUT = "#d99752", "#f0c480", "#b46939", "#673e2f"
RED, BLUE, SKY, LIME, PLUM = "#e25036", "#2972a6", "#65bfce", "#accd59", "#8d4772"


@lru_cache(maxsize=128)
def font(size, style=0):
    for path, index in (
        ("/System/Library/Fonts/Avenir Next.ttc", style),
        ("C:/Windows/Fonts/arialbd.ttf", 0),
        ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 0),
    ):
        try:
            return ImageFont.truetype(path, size, index=index)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(draw, xy, words, size, color=WHITE, width=None, style=0):
    """Align the optical centre of uppercase and mixed-case lettering alike."""
    face = font(size, style)
    if width and face.getlength(words) > width:
        face = font(max(1, int(size * width / face.getlength(words))), style)
    a, b, c, d = face.getbbox(words)
    x, y = xy
    draw.text((round(x - (a + c) / 2), round(y - (b + d) / 2)), words, font=face, fill=color)


def canvas(w, h, color):
    image = Image.new("RGB", (w, h), color)
    return image, ImageDraw.Draw(image)


@lru_cache
def label(words, bg=PETROL, ink=WHITE, size=(256, 64)):
    w, h = size
    image, draw = canvas(w, h, bg)
    text(draw, (w / 2, h / 2), words, int(h * .83), ink, .91 * w, 8)
    return image


@lru_cache
def brand():
    """Scale the actual raised facade artwork for packaging, counters and receipts."""
    image = Image.new("RGB", (384, 112), PETROL)
    imprint(image, 16, 17, 352)
    return image


@lru_cache
def wood(tone=BIRCH, vertical=False):
    """Saw-cut grain with intermittent growth rings and a knot."""
    rng = Random(87)
    image, draw = canvas(256, 96, tone)
    base = image.getpixel((0, 0))
    for _ in range(145):
        x, y = rng.randrange(-128, 249), rng.randrange(96)
        diff = rng.randrange(-20, 15)
        color = tuple(max(0, min(255, v + diff)) for v in base)
        draw.line((x, y, x + 38, y + rng.randrange(-1, 2), x + rng.randrange(40, 145), y), color)
    for i in (8, 5, 2):
        draw.ellipse((87 - 2 * i, 64 - i, 87 + 2 * i, 64 + i), outline=tuple(max(0, v - 27) for v in base))
    return image.transpose(Image.Transpose.ROTATE_90) if vertical else image


@lru_cache
def pegboard(color=ICE):
    image, draw = canvas(384, 288, color)
    for y in range(7, 288, 14):
        for x in range(7, 384, 14):
            draw.ellipse((x - 2, y - 2, x + 2, y + 2), fill=STEEL if color == ICE else DARK)
    return image


@lru_cache
def price(name, amount, promo=False, currency="{} €"):
    """White shelf-edge ticket with a GTIN-style bar strip and a large decimal price."""
    image, draw = canvas(176, 76, GOLD if promo else WHITE)
    text(draw, (88, 14), name, 18, INK, 161)
    text(draw, (113, 48), currency.format(amount), 34, INK, 116, 8)
    for x in (8, 12, 14, 17, 22, 24, 28, 33, 37, 39, 43):
        draw.line((x, 35, x, 58), INK, 1 + x % 2)
    return image


@lru_cache
def band(words, background, ink, height=56):
    """Limit lettering to the front third of a cylindrical label."""
    image, d = canvas(384, height, background)
    d.rectangle((0, 0, 383, 5), GOLD)
    d.rectangle((0, height - 6, 383, height - 1), GOLD)
    text(d, (192, height / 2), words, 32, ink, 116, 8)
    return image


@lru_cache
def ruler(length):
    image, draw = canvas(1024, 36, GOLD)
    for cm in range(0, round(length * 100), 2):
        x = round(cm * 10.24 / length)
        h = 16 if cm % 20 == 0 else (11 if cm % 10 == 0 else 6)
        draw.line((x, 0, x, h), INK, 2)
        if cm % 20 == 0 and x < 992:
            text(draw, (x + 14, 25), str(cm), 13, INK)
    return image


@lru_cache
def striped():
    image, d = canvas(128, 32, GOLD)
    for x in range(-32, 128, 32):
        d.polygon(((x, 32), (x + 16, 32), (x + 48, 0), (x + 32, 0)), DARK)
    return image
