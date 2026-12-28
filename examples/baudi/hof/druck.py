"""Outdoor finishes and the raised shop sign projected onto printed stock."""

from functools import lru_cache

import numpy as np
from PIL import Image, ImageDraw, ImageFont

from examples.autohaus.formen import Model, PAINT
from examples.baudi.haus.marke import schriftzug

PETROL, DARK, TEAL = "#09645F", "#073D40", "#14857B"
GOLD, AMBER, CREAM = "#FFB336", "#ED8426", "#FFFBED"
INK, STEEL, ALU = "#23363B", "#647E82", "#BACBC5"
OAK, ASH, CLAY = "#C88C50", "#F0BF80", "#C9613B"
MINT, LIME, LEAF = "#AFF0C9", "#A9CE55", "#428555"


@lru_cache(maxsize=64)
def font(size, compact):
    family = "Avenir Next Condensed" if compact else "Avenir Next"
    for path, index in (
        (f"/System/Library/Fonts/{family}.ttc", 8),
        ("C:/Windows/Fonts/arialbd.ttf", 0),
        ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 0),
    ):
        try:
            return ImageFont.truetype(path, size, index=index)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(draw, at, words, size, colour, width=None, compact=False, left=False):
    """Align the visible ink, including ascenders and umlauts."""
    face = font(size, compact)
    if width and face.getlength(words) > width:
        face = font(int(size * width / face.getlength(words)), compact)
    a, b, c, d = face.getbbox(words)
    x, y = at
    draw.text((x - (a if left else (a+c)/2), y - (b+d)/2), words, font=face, fill=colour)


@lru_cache
def logo():
    """Reuse the actual facade geometry so the print and store always agree."""
    model = Model(0)
    schriftzug(model)
    points = np.concatenate([p[:, (0, 2)] for _, p, *_ in model.parts])
    start = points.min(axis=0)
    w, h = points.max(axis=0) - start
    image = Image.new("RGBA", (2048, round(2048*h/w)))
    draw = ImageDraw.Draw(image)
    for glow, positions, triangles, *_ in model.parts:
        xy = (positions[:, (0, 2)] - start) * (2047/w)
        xy[:, 1] = image.height - 1 - xy[:, 1]
        for face in triangles:
            draw.polygon([tuple(p) for p in xy[face]], fill=PAINT[glow.paint])
    return image


def brand(image, left, top, width):
    original = logo()
    mark = original.resize((width, round(width * original.height / original.width)), Image.Resampling.LANCZOS)
    image.paste(mark, (left, top), mark)
