"""Chain hardware, articulated platforms and radiating ankle straps."""

from math import cos, pi, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, MAIN, METAL, SHADE, SOLE
from footwear.geometry import unit
from footwear.shoe import ease
from footwear.summer_parts.dress import binding
from footwear.summer_parts.straps import ankle, band, cuff_point
from footwear.summer_parts.uppers import bind, vamp

from .heels import block
from .last import anchor, instep, settle
from .soles import platform


def chain(s, strap):
    """Space interleaved oval links by the arc length of the leather saddle."""
    steps = np.linspace(-0.66, 0.66, 41)
    points = np.array([strap(t, 0, 10) for t in steps])
    length = np.r_[0, np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1))]
    angles = np.linspace(0, 2 * pi, 13)
    for i, t in enumerate(np.interp(np.linspace(0, length[-1], 9), length, steps)):
        center = strap(t, 0, 10)
        axis = unit(strap(t + 0.01, 0, 10) - strap(t - 0.01, 0, 10))
        normal = unit(center - strap(t, 0, 0))
        across = unit(np.cross(axis, normal))
        spin = across + (-1) ** i * np.cross(across, axis)
        loop = center + np.outer(np.cos(angles), axis * length[-1] * 0.095)
        loop += np.outer(np.sin(angles), 4.7 * spin)
        s.tube(METAL, loop, 2.4, 5)
        if i in (0, 8):
            s.tube(METAL, [strap(t, 0, h) for h in (2, 13)], 4.5, 8)


def ferry(s):
    """Set a chained low-cut shoe on a square heel and a stepped forefoot."""
    profile = [(0, 6), (9, 0), (65, 0), (72, 4), (77, 47), (86, 51), (107, 44),
               (123, 32), (135, 4), (145, 0), (166, 0), (173, 9), (181, 0), (218, 0)]
    platform(s, 43, 38, 1.055, 9, profile, [(SOLE, 0.69, 1.02), (ACCENT, 0.79, 1.02),
                                             (SOLE, 0.92, 1.02)])
    front, _ = vamp(s, 148, 181, 0.54, 2.8, cap=SHADE)
    binding(s, front, [(0, 75), (37, 64), (73, 36), (106, 28), (132, 32)], ACCENT, 3.2)
    settle(s)

    def strap(t, d, h):
        p = instep(s, t, 149 + d, 1.2 + h)
        p[0] *= 1 - 0.10 * ease((abs(t) - 0.65) / 0.2)
        return p

    band(s, ACCENT, strap, np.linspace(-0.85, 0.85, 21), 31, 4.8, 5)
    chain(s, strap)


def lock(s):
    """Cut deep flex slots through a wooden platform under three folded flaps."""
    slots = [(0, 9), (10, 0), (48, 0), (52, 60), (60, 59), (64, 0), (101, 0),
             (105, 46), (113, 43), (117, 0), (150, 0), (154, 30), (162, 28),
             (166, 0), (200, 0), (204, 27), (212, 27), (216, 0), (218, 0)]
    platform(s, 46, 34, 1.04, 5, slots, [(SOLE, 0.12, 0.995), (GUM, 0.78, 1),
                                          (ACCENT, 0.91, 1.02)])
    for i, z in enumerate((134, 168, 201)):
        def flap(t, d, h):
            edge = d * (0.85 + 0.16 * cos(pi * t))
            pad = (1 - (d / 15) ** 2) * (1 - t * t)
            return instep(s, t, z + edge - 6 * t, 0.8 + h * (1 + 0.48 * pad))

        steps = np.linspace(-1, 1, 17)
        band(s, MAIN if i != 1 else ACCENT, flap, steps, 30, 5, 5)
        s.tube(GOLD, [flap(t, -12, 5.5) for t in steps], 1.45, 5)
        s.tube(GOLD, [flap(0.69, 0, h) for h in (4, 9)], 4.7, 9)


def spotlight(s):
    """Fan three braces from a cast ankle disc above a high, flaring club sole."""
    arch = [(0, 52), (61, 52), (88, 51), (110, 48), (125, 43), (136, 35),
            (141, 19), (148, 2), (156, 0), (218, 0)]
    platform(s, 43, 53, 1.065, 6, arch, [(SOLE, 0.14, 1.045), (ACCENT, 0.28, 1.05),
                                         (MAIN, 0.82, 1.025), (LIGHT, 0.91, 1.01)])
    block(s, SOLE, (0, 44, 31, 30), (6, 44, 34, 32))
    block(s, ACCENT, (6, 44, 34, 32), (11, 44, 34, 32), (27, 46, 19, 17))
    block(s, MAIN, (25, 46, 19, 17), (50, 44, 34, 35), (54, 44, 34, 35))
    block(s, LIGHT, (23, 46, 23, 22), (27, 46, 20, 19), (31, 46, 23, 22))
    front, seam = vamp(s, 146, 174, 0.68, 2.2, -17, wing=13, cap=ACCENT)
    bind(s, front, ACCENT, 3)
    s.tube(LIGHT, seam, 2.2, 6)
    cuff = ankle(s, 164, 30, MAIN)
    for sign in (-1, 1):
        for i, z in enumerate((27, 69, None)):
            def spoke(t, d, h):
                angle = sign * (pi / 2 - (i - 1) * 0.22 - d / 62)
                if z is None:
                    edge = front if sign > 0 else front[::-1]
                    base = edge[2] + d / 18 * (edge[3] - edge[1]) + [sign * (h - 2), 0, 0]
                else:
                    base = anchor(s, sign, z + d, h)
                head = cuff_point(s, 164, angle, h + 2)
                return (1 - t) * base + t * head + [sign * 7 * sin(pi * t), 0, 0]

            band(s, MAIN if i == 1 else ACCENT, spoke, np.linspace(0, 1, 8), 18, 5, 4)
        for radius, role, start in ((14, METAL, 4), (10, ACCENT, 9), (5, LIGHT, 12)):
            s.tube(role, [cuff(sign * pi / 2, 0, h) for h in (start, start + 4)], radius, 14)
    settle(s)
