"""Nightlife patterns. The first four dimensions are millimetres from the shoulder."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from underwear.bras import scoop


class Cut(NamedTuple):
    style: str
    front: int
    back: int
    inside: int
    outside: int
    sleeve: float   # shoulder to elbow, then elbow to wrist
    hem: float      # fraction of hip height above the floor
    width: float    # half-width of the skirt in metres
    folds: int
    ripple: float
    ease: float = 0.005


CUTS = {
    25: Cut("concert", 35, 7, 85, 0, 0.79, 0.657, 0.237, 7, 0.005, 0.025),
    38: Cut("zip", 73, 4, 76, 158, 0, 0.722, 0.222, 4, 0.002, 0.003),
    39: Cut("chain", 128, 274, 92, 116, 0, 0.161, 0.348, 9, 0.017),
    40: Cut("orbit", 54, 72, 81, 149, 1.73, 0.608, 0.283, 7, 0.010),
    41: Cut("corset", 112, 119, 0, 179, 0, 0.513, 0.229, 4, 0.002, 0.003),
    42: Cut("cowl", 139, 154, 106, 129, 0, 0.361, 0.333, 8, 0.016, 0.008),
    43: Cut("tails", 139, 3, 73, 0, 1.55, 0.537, 0.298, 6, 0.007, 0.010),
    44: Cut("studs", 89, 84, 99, 131, 0, 0.692, 0.299, 12, 0.013),
    45: Cut("fringe", 109, 162, 107, 125, 0, 0.572, 0.249, 7, 0.006, 0.011),
    46: Cut("slit", 146, 81, 78, 140, 0, 0.193, 0.376, 8, 0.012, 0.004),
    47: Cut("prism", 3, 26, 77, 0, 0.26, 0.639, 0.361, 10, 0.024),
}


def openings(cut, x, drop, back):
    """Draft each neckline and shoulder independently of arm length and skirt size."""
    side, style = abs(x), cut.style
    descent = np.clip((drop + 25) / 164, 0, 1)
    arm = cut.outside + (182 - cut.outside) * descent**2 - side
    radius = 13 if style == "studs" else 69
    front = scoop(side, -drop, cut.inside, -cut.front, radius)
    rear = scoop(side, -drop, cut.inside, -cut.back, radius)
    if style == "zip":
        opening = 0.35 * (3.4 * side + drop - cut.front)
        front = np.maximum(np.minimum(opening, 0.70 * (drop + 0.84 * side - 16)), side - cut.inside)
        arm -= 26 * fade(-25, 82, drop) * fade(154, 93, drop)
    elif style == "chain":
        front = np.maximum(0.66 * (1.25 * side + drop - cut.front), side - cut.inside)
        rear = scoop(side, -drop, cut.inside + 14 * descent, -cut.back, 102)
    elif style == "orbit":
        front = np.maximum(x - cut.inside, drop + np.maximum(-121, 0.74 * x - cut.front))
        rear = np.maximum(x - cut.inside, drop + np.maximum(-134, 0.78 * x - cut.back))
    elif style == "corset":
        arch = 44 * np.exp(-((side - 78) / 52)**2)
        front = drop - cut.front + arch - 24 * fade(112, 170, side)
        rear = drop - cut.back - 18 * fade(96, 166, side)
    elif style == "cowl":
        front = scoop(side, -drop, cut.inside, -cut.front, cut.inside)
    elif style in ("tails", "slit"):
        slope = 1.89 if style == "tails" else 1.58
        front = np.maximum((slope * side + drop - cut.front) / np.hypot(slope, 1), side - cut.inside)
    elif style == "fringe":
        front = scoop(side, -drop, cut.inside, -cut.front + 0.39 * side, 22)
        rear = np.maximum(side - cut.inside, drop - cut.back + 0.67 * side)
    return front + back * (rear - front), np.maximum(arm, np.minimum(drop - 165, 214 - side))
