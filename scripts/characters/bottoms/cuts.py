"""Adult trouser patterns. Lengths refer to a 440 mm pelvis-to-knee span."""

from typing import NamedTuple


class Cut(NamedTuple):
    style: str
    length: int
    rise: int
    band: int
    hem: int
    drop: int
    ease: tuple[int, int, int, int, int]
    folds: int = 0

    @property
    def cropped(self):
        return self.length < 700


# Extra radius at the upper thigh, mid-thigh, knee, calf and ankle, in millimetres.
CUTS = {
    2: Cut("sprint", 244, 67, 28, 8, 8, (14, 25, 30, 0, 0), 2),
    3: Cut("trail", 325, 73, 38, 17, 18, (17, 27, 24, 0, 0), 3),
    4: Cut("double", 372, 71, 34, 24, 4, (21, 24, 3, 0, 0), 2),
    5: Cut("runner", 836, 89, 57, 14, 0, (3, 3, 3, 3, 6)),
    6: Cut("capri", 609, 82, 45, 28, 0, (3, 4, 4, 4, 0)),
    7: Cut("cycle", 395, 96, 59, 43, 0, (4, 4, 4, 0, 0)),
    8: Cut("court", 462, 68, 37, 19, 50, (25, 36, 54, 60, 0), 5),
    9: Cut("snap", 867, 64, 34, 19, 23, (18, 26, 34, 31, 47), 4),
    10: Cut("track", 843, 73, 33, 54, 16, (15, 21, 20, 13, 14), 3),
    11: Cut("sweat", 823, 71, 36, 63, 39, (23, 32, 29, 22, 23), 6),
    12: Cut("baggy", 886, 53, 32, 16, 86, (25, 43, 56, 49, 62), 7),
    13: Cut("skate", 527, 60, 34, 43, 67, (19, 34, 43, 46, 0), 3),
    14: Cut("cargo", 848, 69, 37, 31, 33, (14, 24, 27, 22, 24), 4),
    15: Cut("chute", 819, 71, 32, 29, 66, (25, 44, 64, 69, 50), 8),
    16: Cut("scarf", 285, 58, 35, 38, 24, (12, 19, 23, 0, 0), 2),
    17: Cut("layer", 832, 61, 31, 22, 32, (22, 34, 46, 4, 6), 4),
    18: Cut("fitter", 860, 75, 38, 23, 24, (16, 23, 30, 23, 37), 3),
    19: Cut("paint", 414, 74, 34, 28, 21, (17, 22, 35, 0, 0), 3),
    20: Cut("guild", 890, 83, 35, 12, 14, (10, 12, 16, 26, 61), 2),
    21: Cut("drape", 823, 88, 52, 48, 69, (16, 27, 25, 14, 11), 4),
    22: Cut("bell", 880, 78, 40, 30, 5, (5, 6, 8, 37, 85), 5),
    23: Cut("harem", 811, 92, 63, 78, 133, (27, 54, 74, 53, 17), 9),
    24: Cut("fan", 636, 81, 46, 21, 68, (20, 40, 59, 78, 0), 12),
}
