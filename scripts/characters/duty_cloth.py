"""Small print and stitching primitives for the uniform atlases. Coordinates are in millimetres."""

from functools import lru_cache

import numpy as np
from PIL import Image, ImageColor, ImageDraw, ImageFont

from source import OUTPUT

SCALE = 3
WHITE = "#f4f8f6"
INK = "#101c2c"
STEEL = "#a9bec9"


def shade(color, factor):
    return tuple(min(255, round(channel * factor)) for channel in ImageColor.getrgb(color))


@lru_cache(maxsize=32)
def lettering(text):
    """Space bold capitals individually and add the umlaut missing from Pillow's embedded typeface."""
    font = ImageFont.load_default(size=100)
    mask = Image.new("L", (110 * len(text), 150))
    draw = ImageDraw.Draw(mask)
    x = 5
    for letter in text:
        glyph = letter.replace("Ä", "A")
        width = round(font.getlength(glyph))
        draw.text((x, 30), glyph, 255, font=font, stroke_width=3)
        if letter == "Ä":
            for center in (x + width//2 - 13, x + width//2 + 13):
                draw.ellipse((center-7, 24, center+7, 38), 255)
        x += width + 10
    return mask.crop(mask.getbbox())


def millimetres(*values):
    return tuple(round(v*SCALE) for v in values)


class Cloth:
    def __init__(self, base, size=(1536, 768)):
        self.size = size
        self.image = Image.new("RGB", millimetres(*size), base)
        self.draw = ImageDraw.Draw(self.image)

    def panel(self, x, y, w, h, color, radius=0, edge=None, width=1):
        self.draw.rounded_rectangle(millimetres(x, y, x+w, y+h), round(radius*SCALE),
                                    color, edge, round(width*SCALE))

    def line(self, points, color, width=1):
        self.draw.line([millimetres(*p) for p in points], color, round(width*SCALE), joint="curve")

    def polygon(self, points, color):
        self.draw.polygon([millimetres(*p) for p in points], color)

    def dot(self, x, y, r, color):
        self.draw.ellipse(millimetres(x-r, y-r, x+r, y+r), color)

    def label(self, x, y, w, h, text, color=WHITE):
        mask = lettering(text).resize(millimetres(w, h), Image.Resampling.LANCZOS)
        left, top = millimetres(x-w/2, y-h/2)
        self.image.paste(color, (left, top, left+mask.width, top+mask.height), mask)

    def snap(self, x, y, color=STEEL, radius=6):
        self.dot(x, y+1, radius+1, INK)
        self.dot(x, y, radius, color)
        self.dot(x, y+.5, radius*.77, shade(color, .55))
        self.dot(x, y-1, radius*.60, color)
        self.dot(x-1, y-2, radius*.2, WHITE)

    def seam(self, x, y, length, color):
        self.line([(x, y+1), (x+length, y+1)], shade(color, .55), 2)
        for i in range(0, length-3, 5):
            self.line([(x+i, y), (x+i+3, y)], shade(color, 1.35), 1)

    def save(self, name):
        """Bake the weave, dyed threads and low-contrast ripples with a fixed seed."""
        w, h = (n*4//3 for n in self.size)
        image = self.image.resize((w, h), Image.Resampling.LANCZOS)
        x, y = np.arange(w, dtype="f"), np.arange(h, dtype="f")[:, None]
        rng = np.random.default_rng(42)
        twill = np.sin(2.2*x + 1.7*y) + .6*np.cos(2.8*x - .85*y)
        grain = rng.standard_normal((h, w), dtype="f") + .75 * twill
        folds = np.sin(.053*y + 2.8*np.sin(x*.018) + 1.5*np.cos(.023*y + x*.04))
        ripple = np.sin(.114*x + 1.1*np.cos(.026*y)) * np.sin(y*.038 + np.cos(x*.013))
        fabric = 1 + .021*folds + .019*ripple + .014*grain
        rgb = np.asarray(image) * fabric[..., None]
        data = np.clip(rgb + grain[..., None]*1.3, 0, 255).astype("u1")
        Image.fromarray(data).save(OUTPUT / f"duty-{name}.jpg", quality=94, subsampling=0, optimize=True)
