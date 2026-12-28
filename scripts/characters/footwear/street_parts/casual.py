"""Vulcanized skate shoes and low city sneakers with three hook-and-loop straps."""

import numpy as np

from footwear import ACCENT, GUM, LIGHT, MAIN, METAL, SHADE, THREAD

from .trim import arch, binding, flank, instep, panel, patch, stud, toecap, tongue


def foxing(s, role):
    """Run a narrow pinstripe continuously around the rubber sidewall."""
    stations = [0, 3, 10, 25, 50, 80, 105, 135, 165, 190, 213, 230, 255, 265, 270]
    z = np.array(stations + stations[-2:0:-1])
    x = np.r_[s.edge(stations), s.edge(stations[-2:0:-1], -1)]
    line = np.c_[x * 1.02, s.bed(z) - 6, 135 + (z - 135) * 1.007]
    s.loft(role, [line - [0, 3, 0], line], caps=False)


def skate(s):
    s.sole(height=24, width=1.09, role=GUM)
    s.upper(collar=110, throat=123, toe=49)
    foxing(s, SHADE)
    binding(s, SHADE, 6)
    tongue(s, ACCENT, [(123, 32, 13), (143, 32, 8), (165, 29, 7), (185, 26, 5), (198, 22, 1)])
    for z, width, height in ((135, 27, 12), (152, 26, 10), (169, 24, 9), (186, 21, 7)):
        tape = [[instep(s, z + d, width * t, 3 + height * (1 - t * t)) for t in np.linspace(-1, 1, 7)]
                for d in (-4.5, 4.5)]
        patch(s, LIGHT, tape, [0, -4, 0])
        for side in (-1, 1):
            stud(s, METAL, z, width * side, 5.5, 3.5)
    seam = [(a, 216 - 26 * (abs(a) / 90) ** 2) for a in range(-90, 91, 15)]
    toecap(s, SHADE, seam)
    for d in (3, 8):
        s.tube(THREAD, [arch(s, z + d, a, 3) for a, z in seam], 1, sides=4)
    for side in (-1, 1):
        panel(s, side, ACCENT, [(11, 64, 87), (24, 60, 94), (49, 57, 91),
                                (74, 57, 78), (102, 62, 70)])
    panel(s, 1, SHADE, [(86, 24, 35), (109, 24, 67), (130, 24, 72),
                        (156, 24, 57), (177, 24, 37), (182, 24, 28)])
    for z in (109, 125, 141, 157):
        s.tube(GUM, [flank(s, 1, z + i, 31 + i * 1.3, 3) for i in (-4, 3, 10)], 2.4, sides=4)


def fastener(s, z, role):
    """Wrap one broad strap over the instep and round off its pull end."""
    rings = []
    for a in (-58, -45, -30, -15, 0, 15, 30, 43, 51, 56):
        width = 10 if a <= 43 else 8 if a == 51 else 4
        rings.append([arch(s, z + d, a, lift) for d, lift in
                      ((-width, -1), (-width, 5), (width, 5), (width, -1))])
    s.loft(role, rings)
    for d in (-7, 7):
        s.tube(THREAD, [arch(s, z + d, a, 5.3) for a in (13, 26, 37, 46)], 0.95, sides=4)


def city(s):
    s.sole(height=19, width=0.98, toe=4, role=LIGHT)
    s.upper(collar=96, throat=114, toe=39)
    binding(s, LIGHT, 3)
    for z in (128, 154, 180):
        fastener(s, z, ACCENT if z == 128 else MAIN)
    for side in (-1, 1):
        panel(s, side, ACCENT, [(9, 52, 73), (20, 55, 87), (37, 61, 87),
                                (55, 69, 84), (78, 76, 80)])
        path = [(14, 43), (33, 38), (53, 38), (74, 45), (88, 59), (99, 78)]
        s.tube(SHADE, [flank(s, side, z, y, 1) for z, y in path], 1.4, sides=4)
    for z, count in ((205, 5), (215, 4)):
        for i in range(count):
            x = (i - (count - 1) / 2) * 12
            stud(s, SHADE, z + 0.015 * x * x, x, 2.3)
