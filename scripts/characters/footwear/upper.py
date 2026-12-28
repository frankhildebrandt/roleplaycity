"""A round toe box, quarters and a turned collar shared by the closed cuts."""

import numpy as np

from .surface import LINING


def vamp(shoe, role):
    """Build both sides from the welt to the opening, preserving the rim for a shaft."""
    phases = np.linspace(0, np.pi, 13)
    throat = 13 + (shoe.throat - 13) * (1 + np.cos(phases)) / 2
    toe = np.linspace(shoe.throat, shoe.length - 12, 10)[1:]
    stations = [2, 5, 9, *throat[::-1], *toe, shoe.length - 5, shoe.length - 2]
    panels = []
    for sign in (1, -1):
        panel = []
        for z in stations:
            cx, rx, lift, gap = shoe.section(z)
            q = np.linspace(np.arcsin(gap ** 1.3), np.pi / 2, 7)
            x = cx + sign * rx * np.sin(q) ** (1 / 1.3)
            y = shoe.bed(z) + lift * np.cos(q) ** (1 / 1.3)
            y[-1] -= 1
            panel.append(np.c_[x, y, np.full_like(x, z)])
        shoe.grid(role, panel)
        panels.append(np.asarray(panel))
    outer, inner = panels
    for i in (0, -1):
        cap = np.vstack((outer[i, ::-1], inner[i, 1:]))
        center = cap.mean(axis=0)
        center[2] += -1 if i == 0 else 1
        ids = np.arange(len(cap))
        faces = np.c_[ids, np.roll(ids, -1), np.full_like(ids, len(cap))]
        shoe.mesh(role, np.vstack((cap, center)), faces[:, ::-1] if i == 0 else faces)
    collar = np.vstack((outer[3:16, 0][::-1], inner[4:15, 0]))
    middle = collar.mean(axis=0)
    folded = middle + (collar - middle) * [0.87, 1, 0.88]
    bottom = folded - [0, 15, 0]
    shoe.loft(LINING, [collar, folded + [0, 1, 0], bottom], caps=False)
    edge = np.arange(len(bottom))
    floor = np.c_[edge, np.roll(edge, -1), np.full_like(edge, len(bottom))]
    shoe.mesh(LINING, np.vstack((bottom, middle - [0, 20, 0])), floor)
    return collar
