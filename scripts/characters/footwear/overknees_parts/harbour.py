"""Shore, riding and deck boots with broad welts and working closures."""

from math import cos, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.boots_parts.trim import buckle, tab, toe_arc, toe_cap, treads

from .shaft import Overknee, button, seam
from .upper import counter


def wattgang(s):
    """Turn a waterproof overshoe into a flared wader with two woven pull loops."""
    s.sole(height=24, width=1.09, toe=3, rim=GUM)
    boot = Overknee(s, [(126, 4), (143, 6), (175, 12), (210, 15), (240, 16), (290, 13),
                        (410, 5), (540, 5), (602, 8), (634, 11)],
                    lambda a: 9 * cos(a) + 20 + 4 * sin(a) ** 2,
                    collar=109, throat=127, toe=48, role=SHADE)
    boot.band(SHADE, (109, 1), (126, 2), (143, 3), (150, 0))
    boot.band(ACCENT, (150, 0), (154, 3), (162, 3), (165, 0))
    boot.band(ACCENT, (608, 0), (611, 3), (630, 3), (634, 0))
    boot.band(LIGHT, (616, 4), (619, 4))
    for angle in (84, 276):
        tab(boot, angle, SHADE)
        boot.panel(SHADE, [(y, angle - 7, angle + 7) for y in boot.levels if 165 <= y <= 610], 3, 2)
    button(boot, 598, 84, 2, METAL, 4)
    counter(boot, MAIN, [0.52, 0.52, 0.51, 0.50, 0.47, 0.43, 0.36, 0.31, 0.27, 0.21,
                         0.17, 0.14, 0.12, 0.11, 0.12, 0.20, 0.29, 0.42, 0.63])
    toe_cap(s, 212, MAIN)
    treads(s, (24, 54, 84, 121, 152, 183, 214, 241), 10)


def reetbogen(s):
    """Raise the outside of a close riding cuff above a curved, piped side seam."""
    s.sole(height=12, heel=23, width=0.985, toe=15, style="block", rim=GUM)
    boot = Overknee(s, [(131, 2), (160, 3), (204, 6), (240, 7), (290, 5), (395, 0),
                        (485, 3), (625, 2), (660, 2), (682, 3)],
                    lambda a: 25 * sin(a) + 18 * cos(a) - 21 * max(0, -cos(a)) ** 4,
                    collar=113, throat=117, toe=38)
    boot.band(ACCENT, (625, 0), (629, 3), (677, 3), (682, 0))
    boot.band(GOLD, (634, 4), (637, 4))
    button(boot, 657, 89, size=8)
    for d, role in ((-3, SHADE), (3, ACCENT)):
        seam(boot, role, 142, 628, lambda y: 103 + d - 20 * sin((y - 128) / 181), 1.6)
    seam(boot, SHADE, 129, 626, lambda y: 180, 2)
    buckle(boot, 148, GOLD)
    s.grid(SHADE, [toe_arc(s, z, 1.4, 17) for z in (198, 208)])
    s.tube(THREAD, toe_arc(s, 211, 1.6, 17), 1.2, 4)


def lotsenstieg(s):
    """Lace a split tongue up to the calf and anchor the padded top with webbing."""
    s.sole(height=33, heel=15, width=1.08, toe=6, style="block", rim=SOLE)
    boot = Overknee(s, [(135, 4), (160, 6), (191, 8), (220, 11), (290, 8), (420, 4),
                        (560, 2), (625, 3), (648, 11), (673, 10), (682, 3)],
                    lambda a: 18 * cos(a) + 7 * cos(2 * a),
                    collar=121, throat=122, toe=47)
    boot.band(SHADE, (625, 0), (633, 3), (648, 4), (673, 3), (682, 0))
    boot.band(ACCENT, (652, 5), (664, 5))
    tab(boot, 165, SHADE)
    boot.panel(SHADE, [(y, 155, 205) for y in boot.levels if y <= 625], 5)
    lace(boot, (181, 156, 135), (128, 158, 191, 225, 264, 306, 350, 394, 435), ACCENT, METAL)
    buckle(boot, 457, METAL, ACCENT)
    boot.panel(SHADE, [(y, 90, 127) for y in boot.levels if 135 <= y <= 625], 4, 2)
    seam(boot, ACCENT, 136, 627, lambda y: 98, 1.6, 3.5)
    toe_cap(s, 193, SHADE)
    treads(s, (23, 49, 77, 117, 145, 172, 199, 224, 248), 18, SHADE)


def prickenweg(s):
    """Wind three oblique bridle straps around the calf above a cork wedge."""
    s.sole(height=21, heel=51, width=1.01, toe=11, style="wedge", rim=GUM)
    boot = Overknee(s, [(155, 3), (180, 5), (211, 6), (320, 3), (485, 2),
                        (605, 2), (639, 4), (665, 4)],
                    lambda a: 18 * cos(a) + 7 * sin(2 * a),
                    collar=134, throat=120, toe=40)
    boot.band(SHADE, (651, 0), (656, 2), (665, 0))
    buckle(boot, 628, GOLD, ACCENT)
    for y in (211, 327, 440):
        for side, role, lift in ((1, SHADE, 3.5), (-1, ACCENT, 7)):
            rings = []
            for h, extra in ((-10, 0), (-8, lift), (8, lift), (10, 0)):
                rings.append([boot.at(y + h + side * 35 * cos(a), np.degrees(a), extra)
                              for a in boot.angles])
            s.loft(role, rings, caps=False)
        button(boot, y, 90, 7, GOLD, 6)
    buckle(boot, 156, GOLD, SHADE)
    counter(boot, SHADE, [0.71, 0.71, 0.69, 0.66, 0.58, 0.47, 0.35, 0.23, 0.13, 0.07])
    s.tube(ACCENT, toe_arc(s, 184, 2, 36), 2.8, 5)
