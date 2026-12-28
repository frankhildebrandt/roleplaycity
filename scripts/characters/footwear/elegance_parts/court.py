"""Low-cut, closed toes with five different treatments of the waist."""

import numpy as np

from footwear import ACCENT, GOLD, MAIN, METAL, SHADE
from footwear.summer_parts.dress import binding
from footwear.summer_parts.straps import band, buckle, sling, stud
from footwear.summer_parts.uppers import toe

from .heels import carved, needle
from .panels import counter, instep, sash, turn, vamp


def dorsay(s):
    """Leave a wide open arch between a crescent-shaped toe and matching heel cup."""
    s.sole(height=6.5, heel=84, width=0.97, toe=27, style="custom", rim=SHADE)
    needle(s, rake=6, role=ACCENT)
    front, _ = vamp(s, 172, 206, 0.8, 2.3, -38, wing=19)
    turn(s, front, ACCENT, 2.1)
    counter(s, 45, 93, 73)


def t_bar(s):
    """Connect a round toe to a high buckled instep strap on a Louis heel."""
    s.sole(height=8, heel=52, width=0.99, toe=9, style="custom", rim=SHADE)
    carved(s, (0, 49, 18, 19), (0.13, 47, 17, 16), (0.38, 42, 13, 13),
           (0.57, 40, 13, 14), (0.79, 40, 17, 19), (0.93, 42, 22, 27), power=0.73)
    front, _ = vamp(s, 154, 185, 0.68, 1.5)
    binding(s, front, [(0, 69), (38, 64), (73, 35), (114, 13), (143, 17)], SHADE)
    cross = sash(s, 128, 13, -8, ACCENT, inset=True)
    buckle(s, cross, 0.55, 0.115, 16)

    def stem(z, d, h):
        lift = np.interp(z, (126, 138, 169, 185, 190), (4.1, 0, 0, 4.7, 1))
        return instep(s, d / 85, z, 1 + h + lift)

    band(s, ACCENT, stem, np.linspace(126, 190, 13), 12, 3.2)
    stud(s, stem, 128, GOLD, 4)


def crosswind(s):
    """Split the outer sling behind the bias-cut vamp on a swept kitten heel."""
    s.sole(height=7, heel=35, width=0.98, toe=21, style="custom", rim=SHADE)
    needle(s, rake=16, radius=6)
    front, seam = vamp(s, 148, 183, 0.78, 2.1, -62, ACCENT, wing=18)
    turn(s, front, SHADE)
    s.tube(GOLD, seam, 1.1, 5)
    strap = sling(s, 58, 156, 12, ACCENT)
    buckle(s, strap, 1.24, 0.085, 15, METAL)

    def fork(t, d, h):
        x, y, z = strap(1.33 + 0.67 * t, d, 0.5 + h)
        end = z - 53 * t
        x += 0.91 * (s.edge(end) - s.edge(z))
        return x, y + s.bed(end) - s.bed(z), end

    band(s, ACCENT, fork, np.linspace(0, 1, 13), 10, 3)


def double_bar(s):
    """Buckle two curved instep bars over a low, squared court shoe."""
    s.sole(height=8, heel=58, toe=7, style="custom", rim=SHADE)
    carved(s, (0, 49, 21, 11), (0.28, 47, 20, 12), (0.64, 42, 20, 16),
           (0.89, 42, 24, 23), power=0.55, role=ACCENT)
    front, _ = vamp(s, 163, 194, 0.53, 3.8, cap=ACCENT)
    binding(s, front, [(0, 74), (41, 58), (78, 35), (110, 31), (146, 25)], MAIN, 2.1)
    for z, bias in ((125, -10), (154, -7)):
        belt = sash(s, z, 13, bias, ACCENT, inset=True)
        buckle(s, belt, 0.51, 0.115, 17, METAL)


def loafer(s):
    """Set a rolled apron and articulated brass bit on a high loafer vamp."""
    s.sole(height=9, heel=46, toe=10, style="custom", rim=SHADE)
    carved(s, (0, 50, 23, 16), (0.42, 46, 22, 18), (0.8, 43, 24, 24), power=0.62, role=SHADE)
    front, _ = vamp(s, 145, 145, 0.75)
    binding(s, front, [(0, 69), (40, 66), (81, 49), (114, 41), (134, 37)], ACCENT)

    def apron(t):
        return toe(s, 0.43 * np.sin(t), 145 + 109 * np.cos(t), 0.75)

    s.tube(ACCENT, [apron(t) for t in np.linspace(-np.pi / 2, np.pi / 2, 33)], 2.2)

    def bit(t, z):
        return toe(s, t, z, 0.75) + [0, 3, 0]

    for side in (-1, 1):
        loop = [bit(side * 0.23 + 0.085 * np.sin(a), 173 + 8 * np.cos(a))
                for a in np.linspace(0, 2 * np.pi, 17)]
        s.tube(GOLD, loop, 2.1)
        s.tube(ACCENT, [bit(side * t, 173) for t in np.linspace(0.3, 0.46, 6)], 3.6)
    s.tube(GOLD, [bit(t, 173) for t in np.linspace(-0.15, 0.15, 9)], 2.6)
