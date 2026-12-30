"""Small repeatable finishes for upholstery, powder coating and the showroom rug."""

from math import cos, sin, tau

import numpy as np
from PIL import Image, ImageDraw


def fabric(rgb):
    """Two threads cross in alternating pairs, with a darker valley between rows."""
    y, x = np.indices((96, 96))
    warp = (x//4 + y//4) % 2 == 0
    shade = np.choose(np.where(warp, x, y) % 4, [-9, 3, 7, -1])
    shade += np.random.default_rng(16).integers(-3, 4, shade.shape)
    return Image.fromarray(np.clip(rgb + shade[..., None], 0, 255).astype("uint8"))


def spun():
    """A satin metal sleeve with a darker rolled edge at either end."""
    y, x = np.indices((96, 128))
    grain = np.random.default_rng(4).integers(-4, 5, (96, 1))
    value = grain + 5*np.cos(x*tau/32) - 25*np.exp(-np.minimum(y, 95-y)/4)
    return Image.fromarray(np.clip([220, 234, 232] + value[..., None], 0, 255).astype("uint8"))


def compass():
    """Bake the compass and stitching into one surface without stacked decals."""
    image = Image.new("RGB", (512, 512), "#06858a")
    d = ImageDraw.Draw(image)
    for r, colour, width in ((245, "#f6e8cd", 5), (206, "#9cddd1", 2), (106, "#9cddd1", 2)):
        d.circle((256, 256), r, outline=colour, width=width)
    for i in range(48):
        t = i*tau/48

        def point(r, offset=0):
            return 256+sin(t)*r+cos(t)*offset, 256+cos(t)*r-sin(t)*offset

        major = i % 4 == 0
        d.line((point(214 if major else 222), point(235)), "#ffb43b" if major else "#9cddd1", 4)
        if i % 6 == 0:
            tip = point(178 if i % 12 == 0 else 99)
            d.polygon((point(0), point(47, 19), tip), "#f6e8cd")
            d.polygon((point(0), point(47, -19), tip), "#163f50")
    d.circle((256, 256), 15, "#ffb43b")
    threads = ImageDraw.Draw(image, "RGBA")
    for row in range(2, 512, 4):
        threads.line((0, row, 511, row), (7, 61, 69, 34))
    return image
