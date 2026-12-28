"""Sample periodic dye fields at the resolution of a full-size fabric repeat."""

import numpy as np
from PIL import Image

from tile import SIZE, Tile


Y, X = np.mgrid[:SIZE, :SIZE] + .5


def noise(seed, columns, rows=None):
    """Interpolate to the opposite edge so the weave has no visible straight seam."""
    def stretch(lines):
        at = (np.arange(SIZE)+.5)*len(lines)/SIZE
        index = at.astype(int)
        t = (at-index)[:, None]
        fade = t*t*(3-2*t)
        return lines[index]*(1-fade) + lines[(index+1)%len(lines)]*fade

    rng = np.random.default_rng(seed)
    knots = rng.uniform(-1, 1, (rows or columns, columns))
    return stretch(stretch(knots).T).T


def cloth(first, second=0, relief=128):
    """Mix the two inks on a dyed ground, keeping the total coverage within one layer."""
    red = np.clip(first, 0, 255)
    green = np.clip(second, 0, 255-red)
    channels = np.broadcast_arrays(red, green, np.clip(relief, 0, 255))
    image = Image.fromarray(np.rint(np.stack(channels, axis=2)).astype(np.uint8))
    tile = Tile()
    tile.image.paste(image.resize(tile.image.size, Image.Resampling.NEAREST))
    return tile
