"""Moulded rubber, leather tabs and fittings shared between boot patterns."""

import numpy as np

from footwear import ACCENT, METAL, SHADE, SOLE, THREAD
from footwear.geometry import unit


def facing(s, role, points, inset):
    """Turn exposed edges of a raised panel back into the underlying boot."""
    rows = np.asarray(points)
    s.grid(role, rows)

    def rim(grid):
        return np.vstack((grid[0], grid[1:, -1], grid[-1, -2::-1], grid[-2:0:-1, 0]))

    s.loft(role, [rim(rows + inset), rim(rows)], caps=False)


def quarter(s, role, profile, lift=1.6):
    """Reinforce both sides between the sole and the throat."""
    steps = 2 if max(high - low for _, low, high in profile) <= 16 else 4
    for side in (-1, 1):
        rows = []
        for z, low, high in profile:
            heights = s.bed(z) + np.linspace(low, high, steps)
            rows.append([(s.side(z, y, side) + side * lift, y, z) for y in heights])
        facing(s, role, rows, [-side * (lift + 0.6), 0, 0])


def toe_arc(s, z, extra, sweep=0):
    """Follow a cross section from one edge of the welt to the other."""
    a = np.linspace(-np.pi / 2, np.pi / 2, 13)
    depth = z - sweep * np.sin(a) ** 2
    if sweep:
        cx, rx, height, _ = np.array([s.section(d) for d in depth]).T
    else:
        cx, rx, height, _ = s.section(z)
    x = cx + (rx + extra) * np.sign(a) * abs(np.sin(a)) ** (1 / 1.3)
    y = s.bed(depth) + (height + extra) * np.cos(a) ** (1 / 1.3)
    return np.c_[x, y, depth]


def toe_cap(s, start, role=SOLE):
    """Round the cap over the nose and turn the back edge under a line of stitching."""
    rows = [toe_arc(s, start - 2, 0), toe_arc(s, start, 2.4)]
    rows.extend(toe_arc(s, z, 2.4) for z in np.linspace(start + 6, s.length - 12, 5))
    rows.append(toe_arc(s, s.length - 5, 2.4) + [0, 0, 0.8])
    front = toe_arc(s, s.length - 2, 2.4) + [0, 0, 1.4]
    s.grid(role, [*rows, front])
    hub = [front[:, 0].mean(), s.bed(s.length), s.length]
    i = np.arange(len(front) - 1)
    s.mesh(role, np.vstack((front, hub)), np.c_[i + 1, i, np.full(len(i), len(front))])
    s.grid(THREAD, [toe_arc(s, start + dz, 3.2) for dz in (3, 5)])


def treads(s, stations, height, role=SOLE):
    """Wrap staggered rubber teeth around the outer edges of a sprung sole."""
    for side in (-1, 1):
        for z in stations:
            corners = [(z - 9, -5), (z + 9, -5), (z + 6, 3), (z - 8, 3)]
            ring = [(s.edge(d, side) + side * x, s.bed(d) - s.height + 0.3, d) for d, x in corners]
            s.loft(role, [ring, np.array(ring) + [-side, height, -2]])


def tab(shaft, angle, role=ACCENT):
    """Fold a finger loop over the collar, with the loose end hidden inside."""
    fold = [(-30, 0), (-24, 2), (-4, 5), (13, 7), (20, 4), (21, -3), (17, -9), (-4, -10)]
    rings, tape = [], []
    for (dy, lift), (up, out) in zip(fold, unit(np.gradient(fold, axis=0))):
        def corner(a, thick):
            height = dy - thick * out
            y = shaft.top + min(0, height)
            return shaft.at(y, angle + a, lift + thick * up) + [0, max(0, height), 0]

        rings.append([corner(-9, -1.4), corner(9, -1.4), corner(9, 1.4), corner(-9, 1.4)])
        tape.append([corner(-2, 2), corner(2, 2)])
    shaft.shoe.loft(role, rings)
    shaft.shoe.grid(THREAD, tape[:5])


def buckle(shaft, y, metal=METAL, role=SHADE):
    """Fasten a raised ankle belt through a rounded frame and a separate prong."""
    shaft.band(role, (y - 10, 0), (y - 8, 3.5), (y + 8, 3.5), (y + 10, 0))
    corner = [(72, -7), (76, -11), (102, -11), (106, -7), (106, 7),
              (102, 11), (76, 11), (72, 7), (72, -7)]
    shaft.shoe.tube(metal, [shaft.at(y + dy, a, 6) for a, dy in corner], 2.3, 5)
    shaft.shoe.tube(metal, [shaft.at(y, a, 6.5) for a in (86, 96, 106)], 1.8, 5)
    shaft.panel(role, [(y - 6, 44, 71), (y, 40, 71), (y + 6, 44, 71)], 4, 5)
