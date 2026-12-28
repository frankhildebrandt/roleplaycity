"""Sculpted running foam, separated rubber contacts and field studs."""

import numpy as np

from footwear import LIGHT, SOLE
from footwear.geometry import strips
from footwear.shoe import ease


def spring(s, z):
    """Match the rise of the forefoot in Shoe.bed without including heel pitch."""
    return 7 * ease((z - 218) / (s.length - 218))


def sole(s, height, heel, width, toe, profile, *, flare=0, rubber=SOLE, rim=LIGHT, belt=None):
    """Trace a continuous midsole above the specified (depth, clearance) stations."""
    s.height, s.heel, s.width, s.length = height, heel, width, 270 + toe
    s.style = "wedge"
    run, clearance = np.array(profile).T
    stations = np.unique([0, 3, 10, 25, 50, 80, 105, 135, 165, 190, 213, 218, 230,
                          230 + (s.length - 230) * 0.62, s.length - 5, s.length, *run])
    z = np.r_[stations, stations[-2:0:-1]]
    x = np.r_[s.edge(stations), s.edge(stations[-2:0:-1], -1)]
    bed = s.bed(z)
    ground = np.interp(z, run, clearance) + spring(s, z)
    tread = ground + np.minimum(4, (bed - ground) * 0.32)

    def ring(y, scale, bow=0):
        """Kick out the heel and open the toe a little less towards the front."""
        spread = bow * flare
        return np.c_[x * (scale + spread / 50), y,
                     z + spread * (0.36 * ease((z - 214) / 55) - 1.65 * ease((60 - z) / 60))]

    base = ring(ground, 0.91, 0.45)
    lap = ring(tread, 0.99, 0.88)
    s.loft(rubber, [base, ring(ground * 0.4 + tread * 0.6, 0.985, 0.86), lap], caps=False)
    waist = lap
    if belt is not None:
        line = tread + (bed - tread) * (0.27 + 0.25 * ease((144 - z) / 82))
        low = ring(line, 1, 1)
        waist = ring(line + np.minimum(3.2, (bed - line) * 0.4), 1, 0.88)
        s.loft(rim, [lap, low], caps=False)
        s.loft(belt, [low, waist], caps=False)
    top = ring(bed, 0.985)
    edge = ring(bed * 0.78 + waist[:, 1] * 0.22, 1.012, 0.48)
    s.loft(rim, [waist, edge, top], caps=False)
    pairs = np.arange(len(stations))
    indices = np.c_[pairs, -pairs % len(z)].ravel()[strips(len(pairs), 2, False)]
    faces = indices[(indices != np.roll(indices, 1, axis=1)).all(axis=1)]
    s.mesh(rubber, base, faces[:, ::-1])
    s.mesh(rim, top, faces)


def lugs(s, stations, span, depth, *, rake=5, role=SOLE):
    """Carry the diagonal shoulder blocks under the sole, leaving a central groove."""
    for side in (-1, 1):
        for z in stations:
            angle = rake if z < 115 else -rake
            rings = []
            for y, bevel, reach in ((0, 2, -1), (2, 0, 2), (depth, 0, 3), (depth + 4, 2, -4)):
                ring = []
                for lateral, sign in ((0, -1), (1, -1), (1, 1), (0, 1)):
                    d = z + sign * (span / 2 - bevel) + angle * (1 - lateral)
                    x = s.edge(d, side) + side * reach if lateral else side * (3 + bevel)
                    ring.append((x, spring(s, d) + y, d))
                rings.append(ring)
            s.loft(role, rings)


def studs(s, stations, depth, radius, role):
    """Mould opposed pairs of tapered studs into the field plate."""
    a = np.arange(8) * (np.pi / 4)
    oval = np.c_[np.sin(a), np.zeros_like(a), 1.4 * np.cos(a)]
    for z in stations:
        for side in (-1, 1):
            x = s.edge(z, side) - side * (radius + 4)
            hub = [x, spring(s, z), z]
            s.loft(role, [hub + oval * (r * radius) + [0, y, 0]
                          for y, r in ((0, 0.58), (1, 0.75), (depth - 2, 1), (depth + 2, 1.35))])
