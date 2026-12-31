"""A continuous four-sided print and part of the powder surface share one texture."""

from functools import cache
from math import pi, sin
from random import Random

from PIL import Image, ImageDraw

from paint import AQUA, CLAY, CORAL, GOLD, INK, IVORY, MINT, OIL, SEA, TEAL, WHITE
from signs import seal, text


@cache
def wrapper():
    """Lay out the sleeves at 1.5 pixels per millimetre. The centre stamp follows the embossing die."""
    paper = Image.new("RGB", (984, 512), IVORY)
    d = ImageDraw.Draw(paper)
    d.rectangle((0, 0, 983, 61), TEAL)
    d.rectangle((0, 58, 983, 63), GOLD)
    for y, colour in ((285, MINT), (300, AQUA), (311, SEA), (328, TEAL)):
        edge = [(x, y + 16*sin(x*pi/147) + 7*sin((x+y)*pi/93)) for x in range(984)]
        d.polygon(edge + [(983, 431), (0, 431)], colour)
    text(d, (288, 30), "W A T T F E I N", 26, WHITE)
    for x, y, r in ((211, 142, 10), (233, 124, 6), (442, 183, 15), (464, 154, 7), (215, 212, 4)):
        d.circle((x, y), r, outline=AQUA, width=3)
    stamp = seal().resize((154, 154), Image.Resampling.LANCZOS)
    mask = Image.new("L", stamp.size)
    ImageDraw.Draw(mask).circle((77, 77), 76, fill=255)
    paper.paste(stamp, (259, 81), mask)
    text(d, (336, 265), "VOLLWASCHPULVER", 26, INK, limit=268)
    d.circle((423, 353), 47, CORAL, IVORY, 4)
    text(d, (423, 344), "24", 45, WHITE)
    text(d, (423, 374), "WÄSCHEN", 13, WHITE, weight=0)
    text(d, (267, 378), "1,5 kg", 32, WHITE)
    text(d, (582, 106), "DOSIERUNG", 20, TEAL)
    for j, (load, dose) in enumerate((("3 kg", "45 g"), ("5 kg", "62 g"), ("7 kg", "85 g"))):
        y = 149 + 45*j
        d.line((518, y-21, 646, y-21), MINT, 3)
        text(d, (547, y), load, 19, OIL, weight=0)
        text(d, (614, y), dose, 19, INK)
    d.rectangle((524, 356, 640, 408), WHITE)
    for i, width in enumerate((5, 2, 1, 4, 3, 5, 1, 2, 3, 1, 5, 4, 3, 5, 1, 3)):
        d.line((533+i*6, 362, 533+i*6, 402), INK, width)
    text(d, (90, 212), "WEISS", 25, INK)
    d.line([(37, 100), (48, 168), (132, 168), (143, 100)], TEAL, 7)
    d.line([(x, 118 + 4*sin(x*pi/18)) for x in range(39, 142)], AQUA, 7)
    d.line([(x, 105 + 25*sin((x-700)*pi/250)) for x in range(700, 957)], INK, 4)
    for x, y, colour in ((747, 117, CORAL), (824, 130, WHITE), (905, 118, AQUA)):
        d.rectangle((x-30, y, x+30, y+107), colour, MINT, 2)
        d.line((x-29, y+91, x+29, y+91), TEAL, 7)
        for offset in (-19, 19):
            d.line((x+offset, y-10, x+offset, y+13), GOLD, 7)
    text(d, (826, 267), "WATTFEIN", 30, TEAL)
    text(d, (828, 381), "30  ·  40  ·  60  ·  90 °C", 23, WHITE)
    rng = Random(42)
    for x in (5, 180, 492, 672, 979):
        for _ in range(58):
            y = rng.randrange(425)
            d.line((x, y, x + rng.randrange(-4, 5), y + rng.randrange(1, 8)), rng.choice((IVORY, MINT, CLAY)))
    d.rectangle((0, 432, 192, 511), WHITE)
    for _ in range(580):
        x, y = rng.randrange(192), rng.randrange(432, 512)
        d.line((x, y, x+1, y+1), rng.choice((IVORY, MINT, IVORY, AQUA)))
    return paper
