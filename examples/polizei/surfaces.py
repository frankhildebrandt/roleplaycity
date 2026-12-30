"""Small material samples for the lower half of a prop's existing colour palette."""

from functools import cache

import numpy as np
from PIL import Image, ImageDraw


SAMPLES = {
    "veneer": (155, 99, 62),
    "twill": (40, 84, 99),
    "denim": (42, 69, 98),
    "linen": (225, 219, 201),
    "brushed": (137, 151, 158),
    "enamel": (50, 73, 84),
    "binder": (29, 55, 75),
}


@cache
def sample(name):
    y, x = np.indices((64, 64))
    if name == "veneer":
        grain = y + 1.7*np.sin(x*.06 + y*.13) + .6*np.sin(x*.09 + y*.47)
        tone = 9*np.sin(grain*.83) + 4*np.sin(grain*2.7) + 2*np.sin(x*.5 + y)
    elif name == "brushed":
        tone = 4*np.sin(y*2.5) + 3*np.sin(y*.6 + x*.05) + 7*np.sin(y*.12)
    elif name == "enamel":
        tone = 4*np.cos(x*.1) + 3*np.sin(y*.13) + 2*np.sin(x*3+y*2)
    else:
        tone = 5*((x+y) % 3 - 1) + 3*((y-x) % 2)
    image = Image.fromarray((SAMPLES[name] + tone[..., None]).astype("uint8"))
    if name == "binder":
        spine(image)
    return image


def spine(image):
    """Print the sleeve and index marks directly into the binder atlas."""
    draw = ImageDraw.Draw(image)
    draw.rectangle((8, 6, 55, 43), "#4d6672")
    draw.rectangle((10, 7, 53, 42), "#e8e4d8")
    draw.rectangle((10, 8, 53, 14), "#50817d")
    for y, stop in ((18, 46), (21, 37), (27, 45), (29, 34)):
        draw.line((15, y, stop, y), "#495960")
    for x in (15, 17, 18, 21, 24, 25, 29, 31, 32, 34, 37, 39, 43, 46, 47, 49):
        draw.line((x, 34, x, 39), "#48565d")
