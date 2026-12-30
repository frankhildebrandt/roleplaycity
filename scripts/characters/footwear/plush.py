"""Pull-on sheepskin ankle boot with a deep turned cuff, cut from a single printed hide."""

import numpy as np

from footwear import ACCENT, SOLE
from footwear.boots_parts.shaft import Shaft


def cuff(boot):
    """Turn the hide over the top edge. The lower rim stands off with a shallow wave."""
    rings = []
    for y, lift, wave in ((140, 0, 0), (139, 6, 2), (145, 10, 2), (160, 11, 1), (178, 11, 0),
                          (188, 8, 0), (193, 2, 0), (192, -3, 0)):
        ring = boot.ring(y, lift)
        ring[:, 1] += wave * np.cos(3 * boot.angles + 0.5)
        rings.append(ring)
    boot.shoe.loft(ACCENT, rings, caps=False)


def lined(s):
    s.shaft = True
    s.sole(height=21, width=1.10, toe=2, rim=SOLE)
    s.upper(collar=112, throat=128, toe=54)
    boot = Shaft(s, [(124, 11), (138, 12), (152, 9), (170, 9), (193, 10)])
    cuff(boot)


CUTS = {258: lined}


def build(shoe, cut):
    CUTS[cut](shoe)
