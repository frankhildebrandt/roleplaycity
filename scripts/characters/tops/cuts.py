"""Adult patterns, in millimetres from the shoulder unless noted otherwise."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from underwear.bras import scoop


class Cut(NamedTuple):
    """Measure sleeve length along the arm, from shoulder (0) through elbow (1) to wrist (2)."""

    style: str
    drop: int
    front: int
    back: int
    inside: int
    outside: int
    sleeve: float
    ease: int
    binding: int
    hem: int


CUTS = {
    2: Cut("laceup", 330, 72, 112, 0, 0, 0, 5, 24, 10),
    3: Cut("bodice", 389, 64, 56, 103, 140, 0, 6, 12, 21),
    4: Cut("gothic", 356, 6, 25, 82, 121, 0, 5, 9, 29),
    5: Cut("sailor", 262, 42, 17, 99, 0, 0.53, 17, 8, 18),
    6: Cut("wrap", 291, 75, 43, 89, 0, 1.65, 7, 14, 33),
    7: Cut("bias", 260, 37, 68, 87, 152, 0, 5, 12, 9),
    8: Cut("bandeau", 213, 59, 115, 0, 0, 0, 7, 10, 22),
    9: Cut("loop", 316, 29, 130, 80, 110, 0, 10, 9, 15),
    10: Cut("muscle", 445, 83, 54, 95, 137, 0, 14, 14, 11),
    11: Cut("racer", 382, 15, 3, 83, 153, 0, 5, 9, 25),
    12: Cut("fisher", 452, -4, -15, 80, 0, 1.80, 20, 12, 15),
    13: Cut("hood", 422, 20, 5, 90, 177, 0, 23, 18, 38),
    14: Cut("blouse", 371, 49, 28, 110, 0, 0.67, 13, 21, 33),
    15: Cut("peplum", 400, 18, 77, 104, 158, 0, 6, 10, 14),
    16: Cut("bell", 377, -7, -13, 79, 0, 1.81, 6, 10, 15),
    17: Cut("jersey", 441, 62, 16, 85, 0, 0.79, 16, 16, 15),
    18: Cut("run", 416, 12, 4, 82, 0, 0.33, 7, 9, 8),
    19: Cut("track", 459, -5, -12, 82, 0, 1.85, 19, 16, 42),
    20: Cut("vneck", 448, 44, 8, 77, 0, 0.47, 10, 12, 12),
    21: Cut("scoop", 459, 107, 37, 101, 0, 0.89, 8, 10, 8),
    22: Cut("heart", 447, 75, 53, 119, 0, 0.33, 7, 21, 17),
    23: Cut("surplice", 450, 106, 9, 94, 0, 1.83, 13, 16, 10),
    24: Cut("shirt", 462, 123, -5, 76, 0, 1.47, 17, 7, 8),
    25: Cut("lapel", 455, 111, 5, 85, 0, 1.78, 11, 10, 10),
}


def openings(cut, x, y, back):
    """Draft the inside and outside edges of the straps independently on each side."""
    side, style = abs(x), cut.style
    if style in ("laceup", "bandeau"):
        level = -cut.front
        if style == "laceup":
            level += 28 * np.exp(-((side - 76) / 58)**2) - 16 * np.exp(-(side / 26)**2)
        else:
            level -= 22 * np.exp(-(side / 35)**2)
        underarm = 54 * fade(105, 166, side)
        return (level - underarm) * (1 - back) - cut.back * back - y, 179 - side

    radius = 15 if style in ("bodice", "blouse") else 70
    front = scoop(side, y, cut.inside, -cut.front, radius)
    rear = scoop(side, y, cut.inside, -cut.back, radius)
    outer = cut.outside
    if style in ("sailor", "wrap", "peplum", "jersey"):
        vee = (0.75 * side - cut.front - y) * 0.8
        front = np.maximum(vee, side - cut.inside)
    elif style in ("vneck", "surplice", "shirt", "lapel"):
        slope = {"vneck": 1.08, "surplice": 1.02, "shirt": 1.91, "lapel": 1.39}[style]
        run = abs(x + 13) if style == "surplice" else side
        vee = (slope * run - cut.front - y) / np.hypot(slope, 1)
        front = np.maximum(vee, side - cut.inside)
    elif style == "scoop":
        front = scoop(side, y, cut.inside, -cut.front, cut.inside)
    elif style == "heart":
        peak = 37 * np.exp(-((side - 66) / 57)**2) - 47 * np.exp(-(side / 36)**2)
        front = scoop(side, y, cut.inside, peak - cut.front, 36)
    elif style == "bias":
        front = np.maximum(x - cut.inside, np.maximum(-121, 0.62 * x - cut.front) - y)
        rear = np.maximum(x - cut.inside, np.maximum(-112, 0.76 * x - cut.back) - y)
    elif style == "racer":
        rear = scoop(side, y, cut.inside * fade(-39, 49, y), -cut.back, 26)
        outer -= 94 * back * fade(47, -58, y)
    elif style == "loop":
        rear = scoop(side, y, cut.inside, 41, 28)
    neck = front + back * (rear - front)
    descent = np.clip((25 - y) / (191 if style == "muscle" else 164), 0, 1)
    arm = outer + (182 - outer) * descent**2 - side
    if style == "loop":
        yoke = np.maximum(np.minimum(-cut.back - y, 179 - side), np.minimum(outer - side, y - 12))
        arm += back * (yoke - arm)
    return neck, arm


def hemline(cut, x, y, back):
    """Shape the lower edge without clipping a long sleeve in the bind pose."""
    distance = y + cut.drop
    if cut.style in ("laceup", "gothic"):
        point = np.maximum(0, 1 - abs(x) / 122)
        distance += (1 - back) * point * (74 if cut.style == "gothic" else 58)
    elif cut.style == "bias":
        distance -= 0.23 * x
    elif cut.style == "wrap":
        distance += (1 - back) * 0.10 * x
    elif cut.style == "bandeau":
        distance -= 15 * np.exp(-(x / 39)**2)
    elif cut.style == "muscle":
        distance -= 46 * fade(84, 175, abs(x))
    elif cut.style == "run":
        distance += 29 * back - 12 * fade(118, 176, abs(x))
    elif cut.style in ("shirt", "scoop"):
        lift = 39 if cut.style == "shirt" else 21
        distance -= lift * fade(41, 171, abs(x))
    elif cut.style == "surplice":
        distance += 0.09 * x * (1 - back)
    return np.maximum(distance, abs(x) - 227)
