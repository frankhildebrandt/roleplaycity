"""Upholstery codes, cut samples and their woven relief for the Küstenwagen."""

from functools import lru_cache
from random import Random
from typing import NamedTuple

import numpy as np
from PIL import Image, ImageDraw

from examples.finish import Finish, normals, packed
from grafik import GOLD, INK, SEA, text, wings
from muster import FINISHES


class Sample(NamedTuple):
    colour: str
    distant: str
    weave: str
    ground: tuple[int, int, int]
    accent: tuple[int, int, int]


SAMPLES = (
    Sample("lagoon", "lagoon", "twill", (6, 85, 88), (48, 157, 150)),
    Sample("cream", "sand", "rib", (224, 206, 173), (163, 138, 106)),
    Sample("coral", "wine", "check", (176, 52, 33), (75, 43, 42)),
    Sample("navy", "glass", "check", (24, 55, 76), (67, 109, 124)),
    Sample("honey", "cedar", "twill", (167, 83, 36), (217, 143, 73)),
    Sample("graphite", "graphite", "rib", (65, 74, 83), (45, 50, 59)),
)
ROWS = (.074, -.003, -.080)


def label(index, separator):
    """Use the same upholstery code on the order form and under its sample."""
    return f"{index+1:02}{separator}{FINISHES[SAMPLES[index].colour]}"


def margins(d, page):
    """Shade the punched margin and wear the two corners that people turn."""
    outer, top, side = 387*page, page*540, 1-2*page
    for i in range(15):
        x = 387-outer-i*side
        d.line((x, top, x, top+539), (63, 47, 31, 45-3*i))
    rng = Random(82+page)
    for _ in range(58):
        x = outer+side*rng.randrange(6)
        y = top+rng.choice((rng.randrange(65), rng.randrange(478, 534)))
        d.line((x, y, x+side, y+rng.randrange(6)), (194, 162, 119, 106))
    d.line((outer, top+516, outer+23*side, top+539), (163, 129, 83, 87), 2)


@lru_cache
def cards():
    """Keep the ink and cast shadows on the paper, clear of the fabric relief."""
    sheet = Image.new("RGB", (388, 1080), "#faf2dc")
    d = ImageDraw.Draw(sheet, "RGBA")
    for page, title in enumerate(("KÜSTENWAGEN", "INNENRAUM")):
        top, centre = page*540, 182+page*24
        d.rectangle((0, top, 387, top+51), INK)
        d.rectangle((0, top+49, 387, top+52), GOLD)
        text(d, centre, top+24, title, 24, width=208)
        for side in (-1, 1):
            wings(d, centre+side*111, top+23, 48, side)
        margins(d, page)
        for y in (70, 270, 470):
            for r, col in ((11, "#cabda4"), (9, GOLD), (6, INK)):
                d.circle((364-page*340, top+y), r, fill=col)
        for row, y in enumerate(ROWS):
            i = page*3+row
            mid = top+270-round(y*2000)
            d.rectangle((centre-146, mid-54, centre+147, mid+60), "#ccbfa8")
            d.rectangle((centre-143, mid-52, centre+144, mid+57), "#ac9e88")
            text(d, centre, mid+76, label(i, "   /   "), 18, INK)
            for s in (-1, 1):
                d.line((centre+s*80, mid+76, centre+s*142, mid+76), SEA, 2)
    return sheet


def threads(sample, x, y):
    """A broken twill, a rib and a two-tone check, each woven in two colourways."""
    warp = (x//3+y//3) % 2 == 0
    yarn = np.choose(np.where(warp, x, y) % 3, [-14, 11, 3])
    if sample.weave == "twill":
        bias = np.where(x//15 % 2, x, -x)
        pattern = (y+bias) % 12 < 6
        yarn += np.where(pattern, 13, -10)
    elif sample.weave == "rib":
        pattern = x % 12 < 3
        yarn += np.choose(x % 6, [-12, -6, 5, 10, 4, 0])
    else:
        pattern = np.where(warp, x, y) % 48 < 21
    dye = np.where(pattern[..., None], sample.accent, sample.ground)
    if sample.weave == "check":
        dye[(x % 48 < 2) | (y % 48 < 2)] = (245, 196, 128)
    return dye, yarn


@lru_cache
def cloth():
    """Derive normals from thread height, independently of the dye under each stitch."""
    colour = Image.new("RGB", (192, 80*len(SAMPLES)))
    pile = Image.new("L", colour.size)
    y, x = np.indices((80, 192))
    for i, sample in enumerate(SAMPLES):
        dye, yarn = threads(sample, x, y)
        stitch = ((x == 8) | (x == 13)) & (y % 7 < 5)
        dye[stitch], yarn[stitch] = (220, 186, 128), 27
        colour.paste(Image.fromarray((dye+yarn[..., None]).clip(0, 255).astype("uint8")), (0, i*80))
        pile.paste(Image.fromarray((125+yarn*4).astype("uint8")), (0, i*80))
    finish = Finish(.84, depth=1.1)
    return colour, (packed(pile, finish), normals(pile, finish))
