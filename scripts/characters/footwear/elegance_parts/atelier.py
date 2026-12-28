"""Architectural heels and open backs for the Sielmond evening shoes."""

import numpy as np

from footwear import ACCENT, GOLD, MAIN, METAL, SHADE
from footwear.extra_parts.heels import waisted
from footwear.summer_parts.dress import binding
from footwear.summer_parts.straps import band, stud
from footwear.summer_parts.uppers import toe

from .heels import carved, fan, needle, oval
from .panels import apron, cabochon, counter, instep, turn, vamp


def pleated(s):
    """Echo the fan under the heel with a narrow peep toe and swept-back edges."""
    s.sole(height=8, heel=76, width=0.985, toe=3, style="custom", rim=SHADE)
    fan(s)
    counter(s, 44, 104)
    apron(s, lambda t: 194 - 69 * t * t, lambda t: 224 + 20 * t * t)


def halo(s):
    """Cut a deep V over a continuous quarter and a hollow gold-lined oval."""
    s.sole(height=7, heel=80, width=0.97, toe=24, style="custom", rim=SHADE)
    oval(s)
    front, _ = vamp(s, 139, 212, 0.79, 1)
    binding(s, front, [(0, 76), (36, 61), (65, 36), (93, 30), (125, 29)], ACCENT, 2.4)
    line = [toe(s, t, 224 - 102 * abs(t), 0.79) for t in np.linspace(-0.56, 0.56, 23)]
    s.tube(GOLD, line, 1.4)


def mule(s):
    """Set seven evenly spaced pearls across a backless slipper on a flared heel."""
    s.sole(height=7, heel=39, toe=13, style="custom", rim=SHADE)
    waisted(s, 12, 8, role=ACCENT)
    front, _ = vamp(s, 132, 164, 0.69, 2, wing=16)
    turn(s, front, ACCENT, 2)
    for x in np.linspace(-0.75, 0.75, 7):
        t = 2 * np.arcsin(np.sign(x) * abs(x) ** (1 / 0.69)) / np.pi
        z = 172 - 34 * t * t
        cabochon(s, toe(s, t, z, 0.69), (t, 0.78, 0.62), 5.2)


def wave(s):
    """Draw a continuous S through the heel beneath one high lateral wing."""
    s.sole(height=7, heel=82, width=0.975, toe=20, style="custom", rim=SHADE)
    carved(s, (0, 37, 15, 11), (0.13, 49, 13, 11), (0.28, 55, 11, 9),
           (0.39, 54, 10, 9), (0.51, 46, 10, 10), (0.63, 35, 11, 11),
           (0.76, 30, 13, 13), (0.86, 33, 17, 18), (0.95, 39, 23, 26), role=ACCENT)
    front, _ = vamp(s, 158, 194, 0.8, 1.65, 42, wing=16)
    turn(s, front, SHADE)
    counter(s, 45, 169, 79, trim=GOLD)


def beacon(s):
    """Gather three instep rays onto one side stud of a tall two-piece stiletto."""
    s.sole(height=6.5, heel=90, width=0.965, toe=29, style="custom", rim=SHADE)
    needle(s, rake=2, radius=4, role=SHADE)
    front, seam = vamp(s, 175, 201, 0.81, 1.2, cap=ACCENT)
    turn(s, front, MAIN)
    s.tube(METAL, seam, 1.2)
    counter(s, 44, 99, 114, trim=MAIN)
    for i, start in enumerate((101, 140, 180)):
        def ray(t, d, h):
            join = min(1, (t + 1) / 1.55)
            z = start + (157 - start) * join + 15 * max(0, t - 0.55) + d
            return instep(s, t, z, 1 + h + i * join ** 5)

        end = 1 if i == 2 else 0.56
        band(s, ACCENT if i == 1 else MAIN, ray, np.linspace(-1, end, 21), 10, 3.2)
        if i == 2:
            stud(s, ray, 0.55, GOLD, 6)
