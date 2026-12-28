"""Sunburst thongs, canvas wedges, scalloped slides and a set glass pendant."""

from math import copysign, cos, pi, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, SHADE, THREAD
from footwear.extra_parts.trim import stripe
from footwear.summer_parts.sandals import stays
from footwear.summer_parts.straps import ankle, band, buckle

from .bands import instep, padded, post, saddle


def sunburst(s):
    """Fan five slender rays from the toe stud to the low instep strap."""
    s.sole(height=9, heel=4, width=1.025, style="wedge", rim=GUM)
    top = post(s)
    saddle(s, 136, 19, -6, thickness=4)
    for i in range(-2, 3):
        def ray(t, d, h):
            u = -0.177 * (1 - t) + t * (0.32 * i + d / 88)
            z = 227 - 91 * t - 6 * u * t
            return instep(s, u, z, 1 + h + 3.3 * t ** 6)

        band(s, ACCENT if i % 2 else MAIN, ray, np.linspace(0.06, 1, 17), 8, 3.5)
    s.tube(GOLD, [top - [0, 3, 0], top + [0, 3, 0]], 10, 14)
    s.tube(ACCENT, [top + [0, 2, 0], top + [0, 5, 0]], 7, 12)


def counter(s):
    """Cup the heel and taper the ends of the canvas towards the cutaway sides."""
    def point(t, d, h):
        phase = min(1, abs(t)) * pi / 2
        run = max(0, abs(t) - 1) * 2
        v = d + 0.5
        z = 43 - (37 - 8 * v + h) * cos(phase) + 32 * run
        width = 34 - 4 * v + h + 4 * run
        x = 2 + copysign(width * sin(phase), t)
        height = 68 + 7 * cos(phase) - 31 * run ** 2
        return np.array([x, s.bed(z) - 1 + height * v, z])

    run = np.linspace(-1.5, 1.5, 25)
    band(s, MAIN, point, run, 1, 4, 6)
    s.tube(ACCENT, [point(t, 0.5, 2.5) for t in run], 2.7, 7)
    return point


def espadrille(s):
    """Tie an open canvas toe and a separate heel cup over a rope-edged wedge."""
    s.sole(height=21, heel=24, width=1.05, toe=3, style="wedge", role=LINING, rim=GUM)
    heel = counter(s)

    def canvas(t, d, h):
        back = 164 - 43 * t * t
        front = 232 - 8 * cos(pi * t)
        return instep(s, t, back + (front - back) * (d + 0.5), 1.3 + h)

    run = np.linspace(-1, 1, 23)
    band(s, MAIN, canvas, run, 1, 4, 9)
    for side in (-1, 1):
        s.tube(ACCENT, [canvas(t, side * 0.5, 2.5) for t in run], 2.4, 7)
        for d in (0.21, 0.43):
            start = heel(side * 1.16, d, 3.3)
            end = canvas(side * (0.73 - 0.55 * d), -0.44, 4)
            bend = [4 + side * 40, 84 + 47 * d, 97] - (start + end) / 2
            path = [(1 - t) * start + t * end + 4 * t * (1 - t) * bend for t in np.linspace(0, 1, 10)]
            s.tube(ACCENT, path, 3.2, 7)
    outer = np.r_[0, 3, np.linspace(10, 254, 47), s.length - 5, s.length]
    z = np.r_[outer, outer[-2::-1]]
    x = np.r_[s.edge(outer), s.edge(outer[-2::-1], -1)]
    for level in (6, 13):
        y = s.bed(z) - level - (np.arange(len(z)) % 2) * 2.8
        s.tube(THREAD, np.c_[x, y, z], 2.4, 5)


def scallop(s):
    """Layer three fluted shell edges with a shallow opening between each tier."""
    s.sole(height=14, heel=12, width=1.035, style="wedge", rim=LIGHT)
    run = np.linspace(-1, 1, 41)
    for i, role in enumerate((MAIN, ACCENT, MAIN)):
        def shell(t, d, h):
            wave = cos(pi * (5 * t + 0.5 * i))
            z = 144 + 32 * i + 8 * sin(pi * t) + d + (0.5 + d / 24) * (3 + 6 * wave)
            lift = (2 + 1.6 * wave) * (1 - t * t)
            return instep(s, t, z, 1 + h + lift)

        padded(s, role, shell, run, 24, 4.5)
        s.tube(THREAD, [shell(t, 11, 3.2) for t in run], 1.65, 6)
    for side in (-1, 1):
        stripe(s, side, SHADE, 4, 1.2)


def pendant(s):
    """Hang a faceted oval in a stepped bezel on a narrow ankle-to-toe bridge."""
    s.sole(height=10, heel=15, width=1.015, style="wedge", rim=LINING)
    front = saddle(s, 202, 19, -8, thickness=4)
    cuff = ankle(s, 149, 17)
    buckle(s, cuff, 1.18, 0.23, 21)
    stays(s, 149, 49, 14, SHADE)

    def bridge(z, d, h):
        x = 5 + d
        foot = np.array([x, s.skin(z, x) + 2.5 + h, z])
        t = np.clip((z - 108) / 14, 0, 1)
        return (1 - t) * cuff(d / 32, 0, 2 + h) + t * foot

    band(s, MAIN, bridge, np.linspace(108, 202, 20), 11, 3.8)
    center = bridge(165, 0, 4)
    axis = np.array([0, 0.81, 0.585])
    a = np.arange(16) * pi / 8
    oval = np.c_[16 * np.cos(a), -12 * np.sin(a), 17 * np.sin(a)]
    s.loft(GOLD, [center + r * oval + h * axis for h, r in ((-3, 0.84), (0, 1), (4, 1), (5, 0.92))])
    s.loft(ACCENT, [center + r * oval + h * axis for h, r in ((4, 0.84), (7, 0.82), (11, 0.55))])
    for side in (-1, 1):
        s.tube(GOLD, [front(side * 0.33, 0, h) for h in (2, 5)], 3.8, 9)
