"""Finished jacket measurements in millimetres. Cut numbers are stable wardrobe IDs."""

from typing import NamedTuple


class Cut(NamedTuple):
    style: str
    collar: str
    sleeve: float   # 0 at the shoulder, 1 at the elbow, 2 at the wrist
    chest: int      # extra room over the fitting block
    arm: int
    cuff: int       # length of the turned sleeve end
    drop: int       # below the pelvis pivot, excluding tails
    sweep: int      # extra room at the bottom edge
    hem: int


CUTS = {
    2: Cut("varsity", "rib", 1.86, 24, 26, 47, 21, 4, 42),
    3: Cut("moth", "lapel", 0.64, 18, 12, 14, 17, 0, 27),
    4: Cut("record", "hood", 1.86, 35, 29, 52, 53, 12, 54),
    5: Cut("fox", "stand", 1.86, 13, 12, 31, 16, 0, 22),
    6: Cut("bomber", "rib", 1.86, 47, 46, 61, 29, 6, 65),
    7: Cut("baseball", "rib", 1.86, 26, 12, 29, 73, 21, 12),
    8: Cut("skate", "shirt", 1.32, 29, 24, 58, 76, 19, 9),
    9: Cut("down", "hood", 1.86, 48, 18, 40, 35, 21, 23),
    10: Cut("wind", "hood", 1.78, 40, 36, 24, 13, 11, 19),
    11: Cut("garage", "shirt", 1.78, 21, 19, 43, 46, 12, 34),
    12: Cut("signal", "stand", 1.86, 28, 23, 55, 37, 10, 45),
    13: Cut("rain", "storm", 1.86, 29, 25, 30, 101, 34, 15),
    14: Cut("bib", "rib", 1.32, 13, 14, 39, 43, 5, 37),
    15: Cut("fishing", "stand", 0.82, 29, 15, 21, 22, 4, 27),
    16: Cut("guild", "lapel", 1.86, 12, 15, 57, 14, 0, 24),
    17: Cut("fan", "fan", 1.78, 11, 12, 81, 35, 14, 30),
    18: Cut("studio", "shawl", 1.32, 27, 38, 60, 92, 27, 22),
    19: Cut("tails", "lapel", 1.86, 14, 18, 65, 17, 2, 24),
    20: Cut("cape", "stand", 1.78, 23, 12, 43, 29, 8, 29),
    21: Cut("nova", "shawl", 1.86, 11, 13, 87, 20, 1, 21),
}

# Separate from CUTS, which is also the input for the two released separates libraries.
# Each profile is the half opening at 0, 100, 220, 340 and 500 mm below the shoulder.
OPEN = {
    23: (Cut("denim", "shirt", 1.86, 34, 30, 43, -116, 5, 39), (73, 71, 66, 75, 75)),
    24: (Cut("racer", "stand", 1.86, 31, 19, 34, 8, 3, 25), (67, 63, 53, 48, 62)),
    25: (Cut("short", "lapel", 1.32, 32, 25, 55, -78, 4, 9), (74, 81, 57, 48, 118)),
    26: (Cut("knit", "shawl", 1.86, 42, 43, 69, 84, 30, 56), (71, 83, 76, 64, 86)),
    27: (Cut("zip", "hood", 1.86, 46, 52, 65, -177, 6, 43), (72, 81, 76, 87, 87)),
    28: (Cut("safari", "shirt", 1.86, 36, 22, 16, 36, 12, 14), (74, 71, 60, 53, 78)),
    29: (Cut("parka", "storm", 1.86, 47, 39, 39, 89, 39, 20), (71, 67, 54, 46, 75)),
    30: (Cut("tux", "shawl", 1.86, 31, 17, 21, 64, 16, 9), (72, 87, 70, 43, 69)),
    31: (Cut("kimono", "rib", 1.32, 39, 34, 62, 70, 50, 37), (74, 93, 92, 83, 103)),
    32: (Cut("western", "shirt", 1.86, 34, 28, 73, 17, 7, 18), (73, 68, 61, 58, 65)),
    33: (Cut("rally", "rib", 1.86, 38, 34, 44, 13, 3, 43), (70, 83, 71, 63, 68)),
    34: (Cut("fleece", "stand", 1.86, 52, 46, 22, 32, 16, 14), (68, 66, 54, 55, 66)),
    35: (Cut("sailor", "rib", 0.68, 37, 28, 27, -114, 7, 30), (74, 84, 64, 70, 70)),
    36: (Cut("hussar", "stand", 1.86, 31, 20, 84, -50, 3, 28), (65, 53, 45, 46, 81)),
    37: (Cut("wings", "shawl", 0.82, 32, 27, 44, -243, 0, 23), (75, 89, 120, 132, 132)),
    38: (Cut("diagonal", "hood", 1.86, 41, 40, 50, -104, 7, 24), (72, 86, 74, 68, 84)),
    39: (Cut("watch", "stand", 1.86, 53, 23, 19, -20, 7, 45), (67, 61, 53, 48, 55)),
    40: (Cut("wheel", "lapel", 1.86, 33, 18, 12, 21, 5, 28), (75, 64, 47, 42, 59)),
    41: (Cut("gear", "shirt", 1.86, 37, 21, 9, -77, 5, 39), (73, 79, 68, 61, 69)),
    42: (Cut("compass", "stand", 1.86, 41, 22, 23, 60, 11, 12), (66, 54, 46, 45, 70)),
    43: (Cut("flame", "rib", 1.86, 32, 18, 10, -87, 2, 14), (75, 87, 54, 48, 85)),
    44: (Cut("visor", "rib", 1.86, 36, 20, 27, -18, 4, 25), (72, 64, 59, 57, 91)),
    45: (Cut("riff", "shirt", 1.86, 38, 21, 14, 11, 4, 45), (74, 72, 74, 66, 60)),
    46: (Cut("glass", "stand", 1.86, 37, 22, 25, 82, 29, 13), (66, 55, 51, 47, 87)),
    47: (Cut("ram", "rib", 1.86, 35, 18, 8, -103, 6, 12), (74, 84, 74, 67, 96)),
    48: (Cut("storm", "lapel", 1.86, 33, 19, 13, -32, 3, 32), (73, 58, 46, 49, 72)),
    49: (Cut("raven", "stand", 1.86, 34, 20, 18, 27, 16, 11), (69, 71, 61, 43, 74)),
    50: (Cut("felt", "lapel", 1.86, 41, 31, 16, 267, 24, 17), (74, 82, 61, 43, 68)),
    51: (Cut("puffer", "hood", 1.86, 55, 47, 53, 14, 22, 40), (70, 61, 53, 49, 66)),
    52: (Cut("flight", "shawl", 1.86, 43, 40, 62, -23, 6, 55), (73, 80, 57, 55, 65)),
    53: (Cut("trucker", "shirt", 1.86, 44, 44, 57, 73, 21, 49), (73, 76, 80, 71, 95)),
}

# Shoulder width and depth of the cutout in the block's 175 mm shoulder scale.
ARMHOLES = {
    "safari": (160, 177), "watch": (173, 177), "wheel": (167, 174), "gear": (182, 152),
    "compass": (177, 182), "flame": (148, 202), "visor": (169, 169), "riff": (170, 192),
    "glass": (154, 209), "ram": (178, 181), "storm": (159, 192), "raven": (149, 183),
}
