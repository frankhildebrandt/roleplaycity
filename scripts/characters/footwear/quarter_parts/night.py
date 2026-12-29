"""A heavy creeper for the stage and a slim fringed loafer for the private room."""

import numpy as np

from footwear import ACCENT, GOLD, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.salon_parts.finish import fit_collar, smooth_upper, stacked, welt
from footwear.street_parts.leather import apron
from footwear.street_parts.trim import arch, binding, instep, patch
from footwear.track_parts.upper import Upper


def corrugation(s):
    """Sink the roots of the ribs into a deep, continuous crepe sidewall."""
    for side in (-1, 1):
        for z in range(14, 260, 8):
            rings = []
            for h, lift in ((5, 0), (8, 2.8), (34, 2.8), (38, 0)):
                rings.append([(s.edge(z + d, side) + side * x, s.bed(z + d) - h, z + d)
                              for d, x in ((-3, -3), (-2, lift), (2, lift), (3, -3))])
            s.loft(SOLE, rings)


def creeper(s):
    """Pass two broad cords through D-rings and weave a contrasting checker across the plug."""
    s.sole(height=43, width=1.09, toe=10, rim=SOLE)
    corrugation(s)
    welt(s, THREAD, 2)
    u = Upper(s, 118, 125, 43, back=5, scoop=10)
    u.roll(SHADE, 4)
    apron(s, ACCENT, MAIN, 3.4)
    u.panel(SHADE, [(69, 46, 60), (104, 7, 42), (125, 22, 38), (161, 21, 41), (180, 34, 42)])
    for z in (138, 161):
        for side in (-1, 1):
            loop = [(31, -9), (24, -9), (18, -6), (16, 0), (18, 6), (24, 9), (31, 9), (31, -9)]
            s.tube(METAL, [instep(s, z + d, side * x, 7) for x, d in loop], 2.1)
            flap = [[instep(s, z + d, side * x, h) for d in (-6, 6)]
                    for x, h in ((29, 4), (30, 10), (34, 10), (38, 3))]
            patch(s, MAIN, flap, [0, -3, 0])
    for side in (-1, 1):
        s.tube(SOLE, [instep(s, 138 + 23*t, side * (18 - 36*t), 7 + (5 + 3*side)*np.sin(np.pi*t))
                      for t in np.linspace(0, 1, 9)], 3.2)
    for row in range(3):
        for column in range(-3, 4):
            z = 187 + 13*row + 1.25*column**2
            x = 9*column
            if (column + row) % 2:
                continue
            loop = [[instep(s, z + d, x + offset, lift) for offset in (-4, 4)]
                    for d, lift in ((-6, 1), (-4, 5), (4, 5), (6, 1))]
            patch(s, MAIN, loop, [0, -3, 0])


def kiltie(s):
    """Cut nine separate leather teeth and suspend alternating brass links above the fold."""
    stacked(s, 8, 17, 0.975, 25, LINING)
    s.upper(collar=94, throat=127, toe=38)
    binding(s, ACCENT, 2.3)
    welt(s, SHADE, 1.5)
    for i in range(-4, 5):
        rows = []
        for z, width, lift in ((128, 7.3, 1.3), (143, 8.6, 4.2), (160, 9, 5),
                               (181 - abs(i)*2, 9.6, 4), (192 - abs(i)*2, 9.5, 2.5)):
            row = [arch(s, z - (5 if z > 170 and d else 0), width * (i + d), lift)
                   for d in (-0.46, 0, 0.46)]
            rows.append(row)
        patch(s, ACCENT, rows, [0, -4.5, 0])
    for side in (-1, 1):
        tab = [[arch(s, 149 + d, side * a, h) for d in (-9, 0, 9)]
               for a, h in ((32, 4), (36, 11), (45, 10), (54, 4), (70, 1))]
        patch(s, SHADE, tab, [0, -6, 0])
    for i in range(-2, 3):
        a = np.linspace(0, 2 * np.pi, 17)
        tilt = 0.98 if i % 2 else -0.5
        loop = [arch(s, 149 + 6*np.cos(tilt)*np.sin(t), i*14 + 10*np.cos(t),
                     10 + 6*np.sin(tilt)*np.sin(t)) for t in a]
        s.tube(GOLD, loop, 2.25, 7)
    fit_collar(s)
    smooth_upper(s)
