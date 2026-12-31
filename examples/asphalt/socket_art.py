"""Scuffed enamel, steel and rubber prints for the hinged socket set."""

from functools import lru_cache
from math import sqrt
from random import Random

from PIL import Image, ImageDraw

from examples.finish import MATTE
from paint import BLACK, BONE, IRON, STEEL, TEAL, ZINC, distressed, lacquer, typeface

SIZES = (10, 11, 13, 15, 17, 19, 22, 24)
ENAMEL, AQUA, ROSE = "#212134", "#52EAD2", "#FF5478"
RUBBER = "#153E46"
RIBS = (23, 38, 53, 68, 83)
ATLAS = (338, 272)


@lru_cache
def lid():
    """Keep the workshop stripes and match each size to the socket directly below it."""
    image = Image.new("RGB", (480, 202), ENAMEL)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((4, 4, 475, 197), 13, outline=STEEL, width=3)
    draw.rounded_rectangle((8, 8, 471, 193), 9, outline=BLACK, width=2)
    for left in (28, 311):
        for y in (40, 65, 90):
            draw.rounded_rectangle((left, y, left+141, y+10), 5, "#101123")
            draw.line((left+5, y+10, left+136, y+10), STEEL, 2)
    for x, ink in ((185, AQUA), (211, AQUA), (237, ROSE)):
        draw.polygon([(x, 102), (x+37, 32), (x+58, 32), (x+21, 102)], ink)
    draw.line((22, 120, 458, 120), STEEL, 2)
    for i, size in enumerate(SIZES):
        x = round(240+(i-3.5)*54)
        typeface(image, str(size), (x, 150), (30, 22), BONE)
        draw.line((x, 168, x, 179), ROSE if i == 5 else AQUA, 4)
    return distressed(image, 493, seed=121)


def rubber():
    """Print the moulded chevrons and thumb wear along the actual raised grip ribs."""
    image = Image.new("RGB", (324, 96), RUBBER)
    draw = ImageDraw.Draw(image)
    for y in range(0, 96, 6):
        for x in range(42, 279, 9):
            draw.line((x, y, x+3, y+3, x+6, y), "#22545B")
    for x in RIBS:
        draw.rectangle((3*x-6, 0, 3*x+6, 95), BLACK)
        draw.line((3*x-5, 0, 3*x-5, 95), IRON)
    for x in (20, 291):
        draw.rectangle((x-8, 0, x+8, 95), BLACK)
        draw.rectangle((x-5, 0, x+5, 95), AQUA)
    rng = Random(53)
    for _ in range(68):
        x, y = rng.choice((20, 291))+rng.randrange(-9, 10), rng.randrange(17, 49)
        draw.line((x, y, x+2, y+1), rng.choice((TEAL, IRON, ZINC)))
    return image


@lru_cache
def insert():
    """Share one print between the foam bed, the chipped front lip and the grip."""
    image = Image.new("RGB", ATLAS, "#343942")
    draw = ImageDraw.Draw(image)
    for i, size in enumerate(SIZES):
        x = 169+(i-3.5)*38
        draw.circle((x, 39), size/sqrt(3)+5.5, "#12151C", outline=STEEL)
    draw.rounded_rectangle((35, 95, 303, 114), 9, BLACK)
    draw.rounded_rectangle((30, 89, 143, 120), 13, BLACK)
    draw.circle((281, 104), 24, BLACK, outline=STEEL)
    draw.rectangle((0, 147, 337, 165), TEAL)
    draw.rounded_rectangle((104, 151, 234, 162), 5, "#102F3A", outline=STEEL)
    rng = Random(134)
    for x in (4, 57, 91, 250, 278, 329):
        for _ in range(10):
            i, y = x+rng.randint(-6, 6), rng.choice((150, 161))+rng.randint(-2, 2)
            draw.line((i, y, i+rng.randrange(1, 8), y+1), rng.choice((IRON, ZINC, STEEL)))
    image.paste(rubber(), (7, 172))
    return distressed(image, 213)


def insert_finish():
    """Keep the foam bed and rubber matte, with enamel on the front lip alone."""
    image = Image.new("RGB", ATLAS, MATTE)
    image.paste(lacquer(insert().crop((0, 147, 338, 166))), (0, 147))
    return image


def map_strip(part, top, height):
    part.uv0[:, 1] = (top+height*part.uv0[:, 1])/ATLAS[1]


def map_grip(part):
    """Use distance along the handle so each knuckle aligns with its printed band."""
    x = part.positions[:, 0]
    part.uv0[:, 1] = (172.5+95*part.uv0[:, 0])/ATLAS[1]
    part.uv0[:, 0] = (7.5+323*(x-x.min())/(x.max()-x.min()))/ATLAS[0]


def chrome():
    """Wrap the barrel, cut knurl and darkened hex bore into a single metal strip."""
    image = Image.new("RGB", (160, 96), "#ACBBC0")
    draw = ImageDraw.Draw(image)
    draw.rectangle((0, 0, 159, 21), "#354148")
    draw.rectangle((0, 22, 159, 31), "#DFE4DE")
    draw.line((0, 64, 159, 64), STEEL, 2)
    draw.line((0, 84, 159, 84), BONE, 2)
    for x in range(-20, 161, 5):
        draw.line((x, 68, x+12, 81), STEEL, 2)
        draw.line((x, 81, x+12, 68), ZINC, 2)
    return distressed(image, 193, seed=170)
