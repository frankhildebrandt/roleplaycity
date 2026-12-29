"""Cut the boot quarters and shaft in one piece, from the welt to the thigh."""

import numpy as np

from footwear import MAIN
from footwear.boots_parts.trim import facing
from footwear.geometry import strips
from footwear.shoe import ease


def opening(shoe, angles):
    """Blend the oval ankle into a rounded throat above the instep."""
    cx = shoe.section(shoe.throat)[0]
    front, rear = shoe.throat, 4
    z = rear + (front - rear) * (1 + np.cos(angles)) / 2
    centre = 3 + (cx - 3) * np.maximum(0, np.cos(angles)) ** 4
    x = centre + shoe.width * 42 * np.sin(angles)
    return np.c_[x, np.full_like(x, shoe.rise), z]


def side(shoe, arc, sign):
    """Turn the vertical heel counter into the toe box over the arch."""
    t = np.linspace(0, 1, 7)[:, None]
    inward = 1 - np.cos(t * np.pi / 2) ** (1 / 1.3)
    upward = np.sin(t * np.pi / 2) ** (1 / 1.3)
    panel = []
    for i, top in enumerate(arc):
        z = shoe.throat * (1 - np.cos(i * np.pi / (len(arc) - 1))) / 2
        x, rx, _, _ = shoe.section(z)
        edge = np.array([x + sign * rx if i else 0, shoe.bed(z), z])
        curve = max(0, 2 * z / shoe.throat - 1) ** 2
        blend = t + curve * (np.hstack((inward, upward, inward)) - t)
        panel.append(edge + blend * (top - edge))
    for z in [*np.linspace(shoe.throat, shoe.length - 18, 12)[1:], shoe.length - 8, shoe.length - 2]:
        cx, rx, lift, _ = shoe.section(z)
        if shoe.length >= 290:
            lift *= 1 - 0.64 * ease((z - shoe.length + 26) / 27)
        panel.append(np.c_[cx + sign * rx * (1 - inward), shoe.bed(z) + lift * upward,
                           np.full_like(t, z)])
    points = np.array(panel)
    points[:, 0, 1] -= 1
    return points


def upper(shoe, rings, role):
    """Share the collar vertices for a smooth ankle even under a pitched pose."""
    half = len(shoe.collar) // 2
    outer = side(shoe, shoe.collar[half::-1], 1)
    inner = side(shoe, shoe.collar[np.r_[half:2 * half, 0]], -1)
    rows, cols = outer.shape[:2]
    offset = rows * cols
    panels = np.vstack((outer.reshape(-1, 3), inner.reshape(-1, 3)))
    right = np.arange(offset).reshape(rows, cols)
    left = right + offset
    left[0] = right[0]
    left[half:, -1] = right[half:, -1]
    faces = strips(rows, cols, False)
    faces = np.vstack((faces, left.ravel()[faces[:, ::-1]]))
    tip = np.r_[right[-1], left[-1, -2::-1]]
    centre = panels[tip].mean(axis=0) + [0, 0, 1]
    faces = np.vstack((faces, np.c_[tip, np.roll(tip, -1), np.full(len(tip), len(panels))]))
    panels = np.vstack((panels, centre))
    if role != MAIN:
        shoe.mesh(role, panels, faces)
        shoe.loft(MAIN, rings, caps=False)
    else:
        collar = np.r_[right[half::-1, -1], left[1:half, -1]]
        points = np.vstack((panels, *rings[1:]))
        ids = np.r_[collar, np.arange(len(panels), len(points))]
        shaft = ids[strips(len(rings), len(collar), True)]
        shoe.mesh(role, points, np.vstack((faces, shaft)))
    return outer, inner


def counter(boot, role, heights):
    """Raise a continuous heel facing from the actual quarter panels."""
    for sign, panel in zip((1, -1), boot.quarters):
        steps = np.arange(len(heights))
        angle = np.minimum(steps / 5, 1) * np.pi / 2
        outward = np.c_[sign * np.sin(angle), np.zeros_like(steps), -np.cos(angle)][:, None]
        u = np.linspace(0.02, heights, 5).T * (panel.shape[1] - 1)
        i, t = u.astype(int), (u % 1)[:, :, None]
        a = panel[steps[:, None], i]
        b = panel[steps[:, None], i + 1]
        facing(boot.shoe, role, a + t * (b - a) + 2.4 * outward, -3 * outward)
