"""Small reusable finishes for the exposed machinery in the recovery yard."""

from functools import partial
from random import Random

from PIL import Image, ImageDraw

from examples.stories.paint import GOLD, INK, ORANGE, RUST, STEEL, ZINC


def sheet(colour, size=(128, 64)):
    """Scuff the lower hem and chip the paint around the folded edges."""
    image = Image.new("RGB", size, colour)
    d, rng = ImageDraw.Draw(image), Random(77)
    w, h = size
    d.rectangle((0, 0, w-1, h-1), outline="#643F32")
    for _ in range(w):
        x = rng.randrange(w)
        y = int((1-rng.random()**3)*(h-1))
        d.line((x, y, x+rng.randrange(6), y-1), rng.choice((RUST, "#714335", STEEL, "#BB8053")))
    for x in range(7, w, 24):
        d.line((x, 3, x+1, rng.randint(4, h//3)), "#874631")
        d.ellipse((x-1, 2, x+1, 4), ZINC)
    return image


OXIDE = partial(sheet, RUST)
PAINT = partial(sheet, ORANGE, (256, 96))
STEEL_PLATE = partial(sheet, STEEL)


def checks():
    """Raised alternating lozenges pressed into a steel tread plate."""
    image = Image.new("RGB", (192, 64), "#536167")
    d = ImageDraw.Draw(image)
    for y in range(4, 64, 8):
        for x in range(4, 192, 8):
            slope = 2 if (x+y)%16 else -2
            d.line((x-2, y+slope+1, x+2, y-slope+1), INK, 2)
            d.line((x-2, y+slope, x+2, y-slope), ZINC, 2)
    return image


def warning():
    image = Image.new("RGB", (760, 28), GOLD)
    d = ImageDraw.Draw(image)
    for x in range(-40, 760, 40):
        d.polygon([(x, 0), (x+20, 0), (x+32, 27), (x+12, 27)], INK)
        d.ellipse((x+12, 4, x+14, 6), ZINC)
    d.line((0, 26, 759, 26), RUST, 2)
    return image


def tread():
    """One circumference, including the raised shoulders and recessed sidewall beads."""
    image = Image.new("RGB", (512, 96), "#282A2D")
    d = ImageDraw.Draw(image)
    for y in (6, 12, 20, 53, 61, 68):
        d.line((0, y, 511, y), "#494747", 2)
    for x in range(-16, 512, 16):
        for y, dy in ((24, 11), (49, -10)):
            d.line((x, y, x+9, y+dy), "#14161A", 4)
            d.line((x+3, y, x+12, y+dy), "#56534E", 2)
    for y in (25, 36, 47):
        d.line((0, y, 511, y), "#101317", 2)
    d.rectangle((0, 74, 511, 95), "#16191C")
    return image.transpose(Image.Transpose.FLIP_TOP_BOTTOM)


def shavings():
    """Layer torn metal offcuts and curled strips in the gaps between large pieces."""
    image = Image.new("RGB", (192, 192), "#413D39")
    d, rng = ImageDraw.Draw(image), Random(81)
    colours = ("#4F4740", "#78665A", "#504740", "#765042", "#54595A", "#615348")
    for i in range(1100):
        x, y = rng.randrange(192), rng.randrange(192)
        w, h = rng.randrange(4, 17), rng.randrange(3, 10)
        colour = rng.choice(colours)
        if i%5:
            d.polygon([(x, y), (x+w, y-3), (x+w-2, y+h), (x+3, y+h+1)], colour)
            d.line((x, y, x+w, y-3), "#877B68")
        else:
            d.arc((x, y, x+w, y+h), 30, 260, colour, 2)
    return image
