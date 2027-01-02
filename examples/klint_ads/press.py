"""Artwork shared by the Klint street and rooftop print runs."""

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

FONTS = Path("/System/Library/Fonts/Supplemental")
SERIF = "Georgia"
BOLD = "Georgia Bold"
ITALIC = "Georgia Italic"
DIN = "DIN Condensed Bold"
SANS = "Arial Bold"


def type_at(d, xy, text, size, colour, face=SANS, anchor="mm"):
    font = ImageFont.truetype(str(FONTS / f"{face}.ttf"), size)
    d.text(xy, text, font=font, fill=colour, anchor=anchor)


def stock(colour, wide=False):
    image = Image.new("RGB", (1152, 504) if wide else (640, 960), colour)
    return image, ImageDraw.Draw(image)


def weather(image, seed):
    """Simulate a fine screen, uneven ink and rain-darkened edges in a limited palette."""
    rng = np.random.default_rng(seed)
    w, h = image.size
    y, x = np.indices((h, w))
    margin = np.minimum.reduce([x, y, w-x, h-y])
    stain = Image.fromarray(rng.integers(0, 20, (13, 30), dtype=np.uint8))
    rain = Image.fromarray(rng.integers(0, 28, (4, w // 3), dtype=np.uint8))
    ink = np.asarray(stain.resize(image.size, Image.Resampling.BICUBIC), float) - 8
    ink -= np.asarray(rain.resize(image.size)) * np.exp(-margin / 27)
    ink += 4 * np.sin((x+y) * 1.3) * np.sin((x-y) * 1.3)
    ink += rng.normal(0, .9, (h, w))
    ink[rng.random((h, w)) < .003] += 51
    rgb = np.asarray(image) + ink[:, :, None]
    paper = Image.fromarray(np.clip(rgb, 0, 255).astype("uint8"))
    return paper.quantize(128, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
