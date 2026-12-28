"""Layered soles with a sprung toe, bevelled tread and optional separate heel."""

import numpy as np

from .geometry import strips
from .surface import MAIN, SOLE


def heel(shoe):
    """Seat a stacked heel or tapered pin below the raised rear of the sole."""
    h = shoe.heel
    tip = min(4, h / 4)
    if shoe.style == "stiletto":
        sections = [(0, 5, 6), (tip, 5, 6), (h * 0.53, 6, 8), (h * 0.84, 11, 16), (h + 1, 25, 30)]
    else:
        sections = [(0, 27, 32), (tip, 29, 34), (h + 1, 32, 38)]
    a = np.arange(14) * (np.pi / 7)
    shape = np.c_[np.sin(a), np.zeros_like(a), np.cos(a)]
    rings = [shape * [rx * shoe.width, 1, rz] + [1, y, 44] for y, rx, rz in sections]
    shoe.loft(SOLE, rings[:2])
    shoe.loft(MAIN, rings[1:])


def outsole(shoe, role, rim):
    """Loft the two side walls and close each end along the arch, without a flat fan."""
    z = [0, 3, 10, 25, 43, 61, 80, 105, 127, 150, 169, 190, 213, 230,
         230 + (shoe.length - 230) * 0.62, shoe.length - 5, shoe.length]
    z = np.asarray(z)
    x = np.r_[shoe.edge(z), shoe.edge(z[-2:0:-1], -1)]
    depth = np.r_[z, z[-2:0:-1]]
    bed = shoe.bed(depth)
    bottom = bed - shoe.height
    if shoe.style == "wedge":
        bottom = np.maximum(0, bottom - shoe.heel * (depth < 190))
    middle = bottom + np.minimum((bed - bottom) * 0.42, 6)

    def ring(y, scale):
        return np.c_[x * scale, y, 135 + (depth - 135) * (1 - 0.36 * (1 - scale))]

    base = ring(bottom, 0.945)
    waist = ring(middle, 1)
    top = ring(bed, 0.965)
    shoe.loft(role, [base, ring(bottom * 0.55 + middle * 0.45, 1), waist], caps=False)
    band = role if rim is None else rim
    shoe.loft(band, [waist, ring(bed * 0.72 + middle * 0.28, 1.005), top], caps=False)
    n = len(z)
    edges = np.c_[np.arange(n - 1), np.arange(n - 1, 0, -1) + n - 1]
    edges[0, 1] = 0
    ends = np.vstack((edges, [n - 1, n - 1]))
    caps = ends.ravel()[strips(n, 2, False)]
    caps = caps[np.all(caps != np.roll(caps, 1, axis=1), axis=1)]
    shoe.mesh(role, base, caps[:, ::-1])
    shoe.mesh(band, top, caps)
    if shoe.heel and shoe.style in ("block", "stiletto"):
        heel(shoe)
