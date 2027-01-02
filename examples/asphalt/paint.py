"""Seeded, tileable finishes and worn screen prints. No system fonts or external artwork."""

from functools import lru_cache
from random import Random

import numpy as np
from PIL import Image, ImageColor, ImageDraw, ImageFont

from examples.finish import Finish
from examples.gaengeviertel.surfaces import grain, tile

INK, BLACK, IRON, STEEL, ZINC = "#192535", "#17191D", "#33454A", "#516A70", "#A3B4B5"
BONE, SAND, OAK, RUST, BRASS = "#F5E9C9", "#C9B294", "#8C5432", "#A54F33", "#DFA149"
RED, BLUE, ORANGE, GOLD = "#BC352A", "#244DA2", "#E96125", "#FFB832"
TEAL, SEA, MINT, PINK = "#133F4A", "#147C81", "#7EE2C8", "#EF4980"
LACQUER = Finish(.43, .06)

finishes = {
    IRON: Finish(.57, .54), STEEL: Finish(.49, .62), ZINC: Finish(.38, .68),
    BRASS: Finish(.34, .68), BLACK: Finish(.72), SEA: Finish(.41, .18),
}


def lacquer(image):
    """Expose the underlying zinc and steel only where the enamel print has chips."""
    rgb = np.asarray(image.convert("RGB"), dtype=int)
    packed = np.full(rgb.shape, LACQUER.packed, dtype="uint8")
    for metal in (STEEL, ZINC):
        diff = np.abs(rgb-ImageColor.getrgb(metal))
        packed[diff.max(axis=2) < 9] = finishes[metal].packed
    return Image.fromarray(packed)


@lru_cache
def concrete():
    rng = np.random.default_rng(413)
    y, x = np.indices((256, 256))
    stones = rng.normal(0, 3.2, (2, 2))[y//128, x//128]
    tone = stones + grain(rng, y.shape, 32)*5 + grain(rng, y.shape, 4)*3
    tone += rng.normal(0, 3.4, y.shape)
    tone[(y%128 == 0) | (x%128 == 0)] -= 41
    tone[(y%128 == 1) | (x%128 == 1)] += 8
    for a in (9, 119):
        for b in (9, 119):
            tone[(x%128-a)**2 + (y%128-b)**2 <= 3] -= 27
    return tile([162, 162, 151] + tone[..., None])


@lru_cache
def tarmac():
    rng = np.random.default_rng(529)
    shape = (192, 192)
    tone = grain(rng, shape, 32)*4 + rng.normal(0, 6, shape)
    tone += (rng.random(shape) > .973)*22
    return tile([74, 81, 85] + tone[..., None])


def typeface(image, name, center, size, colour, *, slant=0, stroke=3):
    """Fit the same bold ink coverage to enamel, stickers and fabric banners."""
    font = ImageFont.load_default(size=110)
    upper = name.replace("Ü", "U")
    l, t, r, b = font.getbbox(upper, stroke_width=stroke)
    dots = 18 if "Ü" in name else 0
    mask = Image.new("L", (r-l, b-t+dots))
    draw = ImageDraw.Draw(mask)
    draw.text((-l, dots-t), upper, 255, font=font, stroke_width=stroke)
    for i, char in enumerate(name):
        if char == "Ü":
            x = font.getlength(upper[:i]) + font.getlength("U")/2 - l
            for side in (-1, 1):
                draw.circle((x+side*13, 6), 6, 255)
    w, h = size
    mask = mask.resize((w, h), Image.Resampling.LANCZOS)
    if slant:
        mask = mask.transform((w+slant, h), Image.Transform.AFFINE,
                              (1, slant/h, -slant, 0, 1, 0), Image.Resampling.BICUBIC)
    x, y = center
    image.paste(colour, (x-mask.width//2, y-mask.height//2, x-mask.width//2+mask.width,
                         y-mask.height//2+mask.height), mask)


def distressed(image, count, seed=13):
    """A few scratches, dry paint flecks and small white chips survive the mip chain."""
    rng = Random(seed)
    draw = ImageDraw.Draw(image, "RGBA")
    for i in range(count):
        x, y = rng.randrange(image.width), rng.randrange(image.height)
        shade = (226, 217, 197, 80) if i%3 else (25, 30, 45, 70)
        draw.line((x, y, x+rng.randrange(1, 12), y+rng.randint(-1, 1)), shade)
    return image.quantize(128, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
