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
