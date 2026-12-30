"""Carve the underside of a thick sole independently of the pitched footbed."""

from itertools import groupby
from operator import itemgetter

import numpy as np

from footwear import SHADE, SOLE
from footwear.geometry import strips


def platform(s, height, heel, width, toe, profile, layers, *, footbed=SHADE):
    """Sweep coloured layers along the last, from the ground up to its welt."""
    s.height, s.heel, s.width, s.length, s.style = height, heel, width, 270 + toe, "custom"
    run, rise = zip(*profile)
    stations = np.unique([0, 3, 10, 25, 50, 60, 80, 105, 135, 165, 190, 213, 218, 230,
                          230 + (s.length - 230) * 0.62, s.length - 5, s.length, *run])
    n = len(stations)
    z = np.r_[stations, stations[-2:0:-1]]
    x = np.r_[s.edge(stations), s.edge(stations[-2:0:-1], -1)]
    top = s.bed(z)
    floor = np.interp(z, run, rise) + np.maximum(0, top - height) * (z > 218)

    def ring(fraction, scale):
        y = floor + fraction * (top - floor)
        return np.c_[x * scale, y, z]

    ids = np.arange(n)
    pairs = np.c_[ids, -ids % len(z)]
    faces = pairs.ravel()[strips(n, 2, False)]
    faces = faces[np.all(faces != np.roll(faces, 1, axis=1), axis=1)]
    edge = ring(0, 0.92)
    s.mesh(SOLE, edge, faces[:, ::-1])
    bands = [(SOLE, 0.06, 1), *layers, (footbed, 1, 0.97)]
    for role, group in groupby(bands, key=itemgetter(0)):
        rings = [edge, *(ring(fraction, scale) for _, fraction, scale in group)]
        s.loft(role, rings, caps=False)
        edge = rings[-1]
    s.mesh(footbed, edge, faces)
