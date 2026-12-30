"""Adult patterns, in millimetres from the shoulder unless noted otherwise."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from underwear.bras import scoop
from .halters import halter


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
    15: Cut("peplum", 452, 18, 77, 104, 158, 0, 6, 10, 12),
    16: Cut("bell", 377, -7, -13, 79, 0, 1.81, 6, 10, 15),
    17: Cut("jersey", 441, 62, 16, 85, 0, 0.79, 16, 16, 15),
    18: Cut("run", 416, 12, 4, 82, 0, 0.33, 7, 9, 8),
    19: Cut("track", 459, -5, -12, 82, 0, 1.85, 19, 16, 42),
    20: Cut("vneck", 448, 44, 8, 77, 0, 0.47, 10, 12, 12),
    21: Cut("scoop", 459, 107, 37, 101, 0, 0.89, 8, 10, 8),
    22: Cut("heart", 447, 75, 53, 119, 0, 0.33, 8, 21, 17),
    23: Cut("surplice", 450, 106, 9, 94, 0, 1.83, 13, 16, 10),
    24: Cut("shirt", 462, 123, -5, 76, 0, 1.47, 17, 7, 8),
    25: Cut("lapel", 455, 111, 5, 85, 0, 1.78, 11, 10, 10),
}


FASHION = {
    27: Cut("halter_high", 435, -49, 105, 57, 82, 0, 10, 15, 16),
    28: Cut("halter_v", 456, 124, 130, 62, 84, 0, 9, 10, 9),
    29: Cut("halter_wrap", 445, 96, 112, 67, 102, 0, 11, 16, 11),
    30: Cut("halter_crop", 247, -30, 122, 65, 92, 0, 9, 8, 24),
    31: Cut("tie", 453, 26, 9, 82, 0, 1.83, 18, 17, 8),
    32: Cut("carmen", 430, 62, 57, 0, 0, 0.88, 14, 21, 26),
    33: Cut("mandarin", 460, -3, -15, 76, 0, 0.29, 11, 10, 11),
    34: Cut("diagonal", 430, 65, 72, 96, 0, 1.78, 10, 26, 16),
    35: Cut("ringer", 427, 31, 8, 77, 0, 0.56, 13, 19, 9),
    36: Cut("baseball", 462, 17, 7, 81, 0, 1.39, 23, 11, 13),
    37: Cut("fringe", 222, 73, 99, 106, 130, 0, 10, 8, 17),
    38: Cut("lace", 442, 86, 35, 122, 0, 1.14, 12, 35, 17),
    39: Cut("polo", 452, 83, -8, 76, 0, 0.71, 16, 9, 16),
    40: Cut("henley", 454, 48, 14, 89, 0, 1.86, 9, 13, 24),
    41: Cut("crochet", 435, 80, 68, 115, 151, 0, 18, 14, 24),
    42: Cut("candy", 254, 44, 19, 102, 0, 0.40, 10, 11, 9),
}


def shirt_front(x, y):
    """Open a blouse in a steep V down to the ribs. The cloth of a bandeau closes its lower part."""
    side = abs(x)
    return np.maximum(side - 88, (2.75 * side - 214 - y) / 2.93)


def torn_neck(x, y):
    """Let a wide neckline slip towards one shoulder."""
    return scoop(abs(x), y, 142, 0.20 * x - 118, 70)


def bralette(side, y, level):
    """Keep a bralette with broad straps behind a wide neckline."""
    return scoop(side, y, 94, level, 40)


def openings(cut, x, y, back):
    """Draft the inside and outside edges of the straps independently on each side."""
    side, style = abs(x), cut.style
    if style.startswith("halter_"):
        return halter(cut, x, y, back)
    if style == "carmen":
        level = -cut.front + (cut.front - cut.back) * back + 26 * fade(0, 165, side)
        return level - y, 179 - side
    if style in ("laceup", "bandeau"):
        level = -cut.front
        if style == "laceup":
            level += 28 * np.exp(-((side - 76) / 58)**2) - 16 * np.exp(-(side / 26)**2)
        else:
            level -= 22 * np.exp(-(side / 35)**2)
        underarm = 54 * fade(105, 166, side)
        return (level - underarm) * (1 - back) - cut.back * back - y, 179 - side

    radius = 15 if style in ("bodice", "blouse", "fringe") else 70
    front = scoop(side, y, cut.inside, -cut.front, radius)
    rear = scoop(side, y, cut.inside, -cut.back, radius)
    outer = cut.outside
    if style == "diagonal":
        front = np.maximum(-121, -0.75 * x - cut.front) - y
        rear = np.maximum(-116, -0.82 * x - cut.back) - y
        return np.maximum(-x - cut.inside, front + back * (rear - front)), 179 - side
    if style == "crochet":
        front = scoop(side, y, cut.inside, 0.46 * side - cut.front, 28)
    elif style == "lace":
        front = scoop(side, y, cut.inside, 24 * np.sin(side * 0.026) - cut.front, 26)
    elif style == "polo":
        front = np.maximum(side - cut.inside, (2.12 * side - cut.front - y) * 0.43)
    elif style in ("sailor", "wrap", "peplum", "jersey"):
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
    elif style == "bandeau_shirt":
        front = np.maximum(shirt_front(x, y), -cut.front - y)
    elif style == "torn":
        front = np.maximum(torn_neck(x, y), bralette(side, y, -cut.front))
        rear = np.maximum(torn_neck(x, y), bralette(side, y, -cut.back))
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
    elif cut.style == "torn":
        distance += 0.17 * x + 9 * abs(np.sin(0.06 * x + 0.6))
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
    elif cut.style in ("baseball", "halter_v", "mandarin"):
        distance -= 38 * fade(50, 165, abs(x))
    elif cut.style == "diagonal":
        distance += 0.20 * x
    elif cut.style == "halter_crop":
        distance += 33 * np.maximum(0, 1 - abs(x) / 108) * (1 - back)
    elif cut.style == "fringe":
        distance += 6 * fade(64, 0, abs(x)) * (1 - back)
    elif cut.style in ("crochet", "candy"):
        wave = 10 if cut.style == "crochet" else 7
        distance += wave * np.cos(x * 0.084)
    return np.maximum(distance, abs(x) - 227)
