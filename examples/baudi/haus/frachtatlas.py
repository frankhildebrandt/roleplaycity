"""Colour, relief and surface response of one cargo model, painted into a shared atlas."""

from dataclasses import dataclass

import numpy as np
from PIL import Image

from examples.finish import Finish, normals

SIZE = 512


@dataclass(frozen=True)
class Region:
    """A pixel rectangle, addressed from its top left corner with values from 0 to 1."""
    x: int
    y: int
    w: int
    h: int

    def uv(self, u, v):
        return (self.x + np.asarray(u)*self.w)/SIZE, (self.y + np.asarray(v)*self.h)/SIZE

    def part(self, column, row, columns, rows):
        """One cell of an even grid inside this region."""
        w, h = self.w//columns, self.h//rows
        return Region(self.x + column*w, self.y + row*h, w, h)

    @property
    def grid(self):
        """Pixel centres from 0 to 1, rows first."""
        y, x = np.indices((self.h, self.w)) + .5
        return y/self.h, x/self.w

    @property
    def slices(self):
        return slice(self.y, self.y + self.h), slice(self.x, self.x + self.w)


def noise(rng, shape, step):
    """Smooth random field that repeats along both axes, with a cell size per axis in pixels."""
    cells = [max(2, round(n/s)) for n, s in zip(shape, step)]
    field = rng.normal(size=cells)
    for axis, (n, count) in enumerate(zip(shape, cells)):
        at = np.arange(n)*count/n
        i = at.astype(int)
        t = at - i
        t = (t*t*(3 - 2*t)).reshape((-1, 1) if axis == 0 else (1, -1))
        field = field.take(i, axis)*(1-t) + field.take((i+1) % count, axis)*t
    return field


class Atlas:
    def __init__(self, relief):
        self.relief = relief
        self.colour = np.zeros((SIZE, SIZE, 3))
        self.height = np.full((SIZE, SIZE), .5)
        self.response = np.zeros((SIZE, SIZE, 3)) + (1, 1, 0)

    def paint(self, region, colour, height, roughness, metal=0, open_=1):
        """Fill one region. Roughness, metal and openness accept a number or a field."""
        self.colour[region.slices] = colour
        self.height[region.slices] = height
        for channel, value in enumerate((open_, roughness, metal)):
            self.response[region.slices][..., channel] = value

    def print(self):
        """Bound the file size by the number of tones. The importer expects RGB.

        Unused pixels take the average colour, so smaller mip levels do not darken the edges.
        """
        empty = ~self.colour.any(axis=2)
        self.colour[empty] = self.colour[~empty].mean(axis=0)
        pixels = Image.fromarray(np.clip(self.colour, 0, 255).astype("uint8"))
        return pixels.quantize(80, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")

    def maps(self):
        """Occlusion, roughness and metal in one image, followed by the normal map."""
        packed = np.rint(np.clip(self.response, 0, 1)*31)*255/31
        height = Image.fromarray(np.rint(np.clip(self.height, 0, 1)*255).astype("uint8"))
        slopes = np.asarray(normals(height, Finish(1, depth=self.relief)), int)
        slopes = np.minimum(slopes//5*5 + 2, 255)
        return Image.fromarray(packed.astype("uint8")), Image.fromarray(slopes.astype("uint8"))
