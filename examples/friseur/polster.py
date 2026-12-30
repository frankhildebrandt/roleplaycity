"""Soft leather pads shared by the salon chairs and fitting room bench."""

from functools import cache

import greenware as gw
import numpy as np
from greenware.geom import profile_rounded_rect
from PIL import Image, ImageColor, ImageDraw


@cache
def hide(colour):
    """Reuse one pebbled hide with a double seam on each pad of the same colour."""
    base = np.array(ImageColor.getrgb(colour))
    grain = np.random.default_rng(38).integers(-2, 3, (96, 96, 1))
    image = Image.fromarray(np.clip(base + grain * 3, 0, 255).astype("uint8"))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((4, 4, 91, 91), 12, outline=tuple(base * 2 // 3))
    draw.rounded_rectangle((5, 5, 90, 90), 11, outline=tuple(base + 22))
    return lambda: image


def pad(m, colour, at, size, radius, turn=None):
    """Keep the contact plane fixed while rounding the shoulder below the stitched face."""
    w, d, h = size
    steps = 2 if min(w, d) < .16 else 4
    outline = profile_rounded_rect(w, d, radius, corner_steps=steps if m.fine else 1)
    profiles = [outline]
    if m.fine:
        profiles = [outline*.93, outline, outline*.985, outline*.88]
    paint = hide(colour) if m.fine else colour
    m.put(paint, gw.loft(profiles, h, axis="-y" if turn else "+z", at=at, turn=turn, crease_deg=58))
