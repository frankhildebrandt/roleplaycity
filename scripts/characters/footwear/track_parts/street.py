"""Street fastenings from elastic gores to a quick release and oversized skate laces."""

from math import cos, radians

import numpy as np

from footwear import ACCENT, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.trim import facing
from footwear.street_parts.trim import arch, instep, patch, stud
from footwear.summer_parts.platforms import inlay
from footwear.summer_parts.straps import band

from .soles import sole
from .trim import pull
from .upper import Upper


def harness(s):
    """Lock a broad bias strap in a raised frame over a split neoprene tongue."""
    sole(s, 22, 8, 1.055, 4, [(0, 7), (13, 0), (64, 0), (81, 8), (135, 8), (154, 0),
                             (198, 0), (204, 5), (211, 0)], rim=SOLE, rubber=SHADE, flare=4)
    u = Upper(s, 105, 117, 41, back=5, scoop=7)
    u.roll(SHADE, 6)
    pull(s, 110, LINING, 18, back=10)
    u.panel(SHADE, [(8, 3, 85), (17, 0, 90), (42, 18, 90), (78, 35, 90), (108, 6, 90),
                    (126, 16, 86), (147, 30, 82), (172, 44, 90), (201, 72, 90)])
    u.seam(ACCENT, [(14, 35), (31, 51), (55, 62), (76, 63), (97, 51), (113, 32),
                   (121, 21)], 3.2, 3)
    for side in (-1, 1):
        rail = [instep(s, z, side * w, lift) for z, w, lift in
                ((117, 9, 3), (128, 11, 3), (149, 13, 2), (175, 14, 2), (197, 15, 2), (214, 9, 0.6))]
        s.tube(LINING, rail, 2.4, 6)

    def belt(a, d, h):
        taper = np.interp(a, (69, 78, 84), (1, 0.92, 0.62))
        return arch(s, 159 + d * taper - 19 * a / 90, a, h - 0.5)

    band(s, ACCENT, belt, [*np.linspace(-88, 69, 15), 78, 84], 46, 5.5)
    for d in (-17, 17):
        s.tube(MAIN, [belt(a, d, 5.7) for a in range(-75, 76, 10)], 1.4, 5)
    frame = [(-7, -21), (-3, -26), (31, -26), (36, -21), (36, 21), (31, 26),
             (-3, 26), (-7, 21), (-7, -21)]
    s.tube(SOLE, [belt(a, d, 7) for a, d in frame], 3.5, 7)
    for a in (4, 22):
        s.tube(METAL, [belt(a, d, 8.5) for d in (-25, 0, 25)], 3.1, 7)
    for a in (49, 56, 63):
        s.tube(SOLE, [belt(a, d, 6) for d in (-11, 0, 11)], 1.5, 5)


def slip_on(s):
    """Join a single long canvas vamp to inset elastic gores on a striped foxing."""
    sole(s, 17, 0, 1.005, 0, [(0, 2), (3, 0)], rubber=GUM, belt=SHADE)
    u = Upper(s, 93, 122, 37, scoop=12, back=3)
    u.roll(ACCENT, 3)
    u.panel(ACCENT, [(7, 2, 89), (12, 0, 89), (22, 0, 89), (33, 15, 89), (43, 74, 89)])
    u.seam(THREAD, [(21, 0), (29, 22), (32, 46), (35, 71), (38, 89)], 1)
    u.panel(SHADE, [(79, 0, 87), (94, 0, 88), (108, 11, 89), (122, 34, 89), (134, 71, 89)])
    u.panel(LIGHT, [(89, 0, 5), (99, 0, 26), (109, 0, 42), (116, 17, 52),
                    (122, 21, 44), (127, 24, 30)], 2.9)
    u.seam(THREAD, [(86, 0), (96, 24), (108, 48), (119, 68), (127, 89)], 1.25, 3.2)
    u.seam(ACCENT, [(118, 0), (126, 16), (133, 31), (137, 52), (138, 72), (138, 89)], 1.9, 2.4)
    arch = [[u.arch(z + 7 * cos(radians(a)), a, d) for a in range(-36, 37, 6)]
            for z, d in ((117, 1.5), (121, 4), (129, 3), (138, -0.5))]
    patch(s, MAIN, arch, [0, -4, 0])


def skate(s):
    """Bury four wide flat bars in a padded tongue above the reinforced ollie patch."""
    s.sole(height=28, width=1.12, toe=4, role=SOLE, rim=GUM)
    u = Upper(s, 116, 112, 48, back=4, scoop=15)
    u.roll(SHADE, 8)
    u.cap(SHADE, 222, 38, thread=LIGHT)
    shape = [(109, 28, 10), (113, 32, 23), (120, 35, 24), (132, 35, 16),
             (144, 34, 8), (162, 33, 8), (182, 30, 7), (202, 25, 5), (208, 21, 1)]
    tongue = []
    for z, width, rise in shape:
        across = np.linspace(-1, 1, 9)
        row = np.array([instep(s, max(z, s.throat), width * t, -2) for t in across])
        row[:, 2] = z
        top = row + np.c_[np.zeros(9), 4 + rise * (1 - 0.84 * across**2), np.zeros(9)]
        tongue.append(np.vstack((top, row[::-1])))
    s.loft(ACCENT, tongue)
    for z, w, rise in ((124, 31, 21), (143, 30, 9), (163, 28, 8), (183, 25, 7)):
        webbing = [[instep(s, z + d, w * t, 7 + rise * (1 - 0.9 * t**2)) for t in np.linspace(-1, 1, 9)]
                   for d in (-5.8, 0, 5.8)]
        facing(s, LIGHT, webbing, [0, -4.5, 0])
        for side in (-1, 1):
            stud(s, LINING, z, side * w, 5.4, 4)
    u.panel(ACCENT, [(9, 4, 84), (18, 5, 79), (36, 5, 60), (54, 6, 39), (73, 7, 29), (97, 9, 16)])
    u.panel(SHADE, [(48, 77, 89), (75, 63, 90), (99, 34, 90), (117, 16, 90),
                    (133, 23, 90), (157, 41, 90), (171, 75, 90)])
    u.panel(MAIN, [(79, 83, 87), (96, 63, 87), (116, 51, 84), (134, 54, 75), (151, 64, 69)], 3.8)
    u.seam(THREAD, [(78, 78), (95, 55), (114, 43), (133, 46), (147, 54)], 1.3, 2.4)
    for side in (-1, 1):
        run = (9, 14, 25, 50, 80, 105, 135, 165, 190, 213, 230, 257)
        inlay(s, side, LINING, run, lambda z, t: s.bed(z) - 8 + 2.2 * t)
