"""The stock label for cartons and mortar sacks in the colours of Baudi."""

from functools import lru_cache

from PIL import Image, ImageDraw

from grafik import text
from wegweiser import GOLD, NAVY, PAPER, TEAL


@lru_cache
def label(name):
    """A two-colour stencil, a roof icon and a short run of stock-control bars."""
    image = Image.new("RGB", (320, 152), PAPER)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 320, 73), TEAL)
    d.line(((18, 49), (44, 21), (72, 49)), fill=GOLD, width=13, joint="curve")
    text(d, 171, 37, "Baudi", 57, PAPER)
    text(d, 99, 112, name, 39, NAVY, width=167)
    for i, w in enumerate((3, 1, 4, 2, 2, 4, 1, 3, 1, 2, 4, 2, 3, 2, 1)):
        d.rectangle((205+7*i, 91, 205+7*i+w, 131), NAVY)
    return image
