"""Kurzschluss wrap kilt with a straight apron over knife pleats."""

import numpy as np

from bottoms.hardware import Mount
from skirts.cuts import Cut
from skirts.panels import LACQUER
from underwear.panels import STITCH
from workshop.saumsprung import skirts
from workshop.trim import panel


def apron(shell, waist):
    """Pin the diagonal overlap, a zip pull and two offset pronged tabs to the front."""
    with panel(shell, waist.pattern) as front:
        t = np.linspace(0, 1, 26)
        edge = np.column_stack((0.101 + 0.047 * t, waist.hip - 0.012 - 0.362 * t * waist.hip))
        front.tape(edge, 0.014, LACQUER, 0.0028, 4)
        front.tape(edge - [0.009, 0], 0.002, STITCH, 0.004)
        for drop, width in ((0.048, 0.104), (0.105, 0.090)):
            u = np.linspace(0, 1, 13)
            path = np.column_stack((0.157 - width * u, waist.hip - drop - 0.018 * u))
            front.tape(path, 0.026, LACQUER, 0.0055, 4)
            Mount(front, path[8], 0.008).buckle(13, 15)
            front.button(*path[2], 0.004, 0.0065)
        line = np.linspace([-0.124, waist.hip - 0.095], [-0.023, waist.hip - 0.147], 14)
        front.zipper(line, 0.003)
        Mount(front, line[0] + [0.004, -0.024], 0.007).ring((0, 1), 14, 11, 2)


def bake(model):
    """Hang a heavier apron from the same waist and lap pivots as the other skirts."""
    skirts(model, ((24, Cut("voltage", 0.608, 0.231, 18, 0.019, 0.008), apron),))
