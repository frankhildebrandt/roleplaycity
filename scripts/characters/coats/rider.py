"""KAIKERBE open leather jackets, cut-offs and clubwear on the two adult blocks."""

from .cuts import Cut
from .rider_parts import club, night, panels, road


OPEN = {
    67: (Cut("rider_countersteer", "lapel", 1.86, 32, 19, 38, -66, 3, 32), (75, 78, 56, 44, 58)),
    68: (Cut("rider_hairpin", "stand", 1.86, 31, 17, 61, -12, 2, 18), (66, 55, 45, 43, 62)),
    69: (Cut("rider_taillight", "rib", 1.32, 33, 24, 67, -168, 0, 27), (74, 83, 106, 125, 125)),
    70: (Cut("rider_dock", "rib", 1.86, 30, 18, 12, -68, 2, 18), (78, 88, 59, 48, 74)),
    71: (Cut("rider_rotunda", "shawl", 0.68, 32, 24, 34, -149, 2, 13), (73, 91, 87, 67, 82)),
    72: (Cut("rider_flank", "stand", 1.86, 39, 28, 47, 64, 15, 21), (67, 63, 54, 51, 82)),
    73: (Cut("rider_bass", "rib", 1.86, 44, 35, 72, -21, 5, 58), (74, 81, 75, 71, 66)),
    74: (Cut("rider_crescent", "rib", 0.82, 31, 20, 16, -153, 0, 9), (74, 94, 103, 116, 116)),
    75: (Cut("rider_cross", "stand", 1.32, 30, 18, 46, -34, 3, 20), (67, 59, 69, 48, 93)),
    76: (Cut("rider_chain", "shirt", 1.86, 36, 25, 16, 23, 8, 24), (74, 80, 68, 59, 71)),
    77: (Cut("rider_wake", "lapel", 1.86, 33, 20, 83, 149, 26, 13), (75, 87, 64, 45, 104)),
    78: (Cut("rider_blade", "lapel", 1.86, 31, 18, 27, -66, 2, 16), (75, 72, 53, 61, 93)),
}

OPTIONS = {
    67: {"thickness": 3},
    68: {"paneling": panels.hairpin},
    69: {"paneling": panels.taillight},
    70: {"armhole": (153, 193), "paneling": panels.dock},
    71: {"paneling": panels.rotunda},
    72: {"thickness": 3.5, "paneling": panels.flank},
    73: {"fit": "regular", "thickness": 4, "paneling": panels.bass},
    74: {"thickness": 1.5, "paneling": panels.crescent},
    76: {"armhole": (170, 172), "thickness": 3},
    77: {"paneling": panels.wake},
    78: {"paneling": panels.blade},
}

FINISH = {
    "rider_countersteer": road.countersteer,
    "rider_hairpin": road.hairpin,
    "rider_taillight": road.taillight,
    "rider_dock": club.dock,
    "rider_rotunda": club.rotunda,
    "rider_flank": road.flank,
    "rider_bass": club.bass,
    "rider_crescent": club.crescent,
    "rider_cross": night.cross,
    "rider_chain": night.chain,
    "rider_wake": night.wake,
    "rider_blade": night.blade,
}
