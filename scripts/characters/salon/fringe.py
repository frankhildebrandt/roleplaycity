"""Comb a fringe forwards from the top of the head over the forehead."""

import numpy as np

from .geometry import heading, strands
from .mesh import Sheet


def fringe(skull, height, half, sweep=0., *, lift=11., back=.34, drop=14., root=.55, columns=30, rows=24):
    """Return a sheet that ends at the given height above the skull centre and grows longer at the temples.

    Without a lift at the root it rises out of combed hair."""
    a = np.linspace(-half, half, columns)
    side = abs(a / half) ** 2.2
    knots = []
    for f, rise in ((0., root), (.3, .95), (.6, 1.1), (.85, 1.05)):
        turn = a * (.45 + .55 * f) - sweep * (1 - f)
        knots.append(skull.surface(heading(turn, back + (1.02 - back) * f), lift * rise))
    low = height - drop * side
    for f, rise in ((.45, .85), (1., .62)):
        y = 52 + (low - 52) * f
        ray = heading(a + sweep * f, np.arccos(np.clip(y / 104., -1, 1)))
        p = skull.surface(ray, lift * rise)
        p[:, 1] = y
        knots.append(p)
    return Sheet(strands(np.stack(knots), rows))
