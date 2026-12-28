"""Separate skirt blocks in the order of the saved Lua choices."""

from dataclasses import dataclass


@dataclass(frozen=True)
class Cut:
    style: str
    hem: float      # height above the sole, relative to the hip pivot
    width: float    # resting half-width before pleating and fitting, in metres
    folds: int
    ripple: float   # half-depth of each fold, in metres
    ease: float = 0.006


CUTS = {
    2: Cut("club", 0.768, 0.197, 5, 0.004),
    3: Cut("kilt", 0.674, 0.224, 14, 0.017),
    4: Cut("zip", 0.714, 0.201, 6, 0.005),
    5: Cut("wrap", 0.685, 0.210, 6, 0.010),
    6: Cut("denim", 0.633, 0.208, 5, 0.005),
    7: Cut("circle", 0.596, 0.245, 10, 0.028),
    8: Cut("lace", 0.564, 0.215, 7, 0.016),
    9: Cut("cargo", 0.514, 0.213, 6, 0.007),
    10: Cut("sheath", 0.481, 0.195, 6, 0.005, 0.003),
    11: Cut("tennis", 0.708, 0.224, 16, 0.018),
    12: Cut("tulip", 0.529, 0.199, 7, 0.012),
    13: Cut("buttons", 0.415, 0.213, 6, 0.014),
    14: Cut("pleats", 0.354, 0.216, 22, 0.018),
    15: Cut("fan", 0.395, 0.224, 8, 0.022),
    16: Cut("chiffon", 0.466, 0.220, 12, 0.021),
    17: Cut("heart", 0.237, 0.242, 8, 0.028),
    18: Cut("slit", 0.213, 0.217, 7, 0.014),
    19: Cut("evening", 0.128, 0.238, 9, 0.024),
    20: Cut("tiered", 0.126, 0.244, 14, 0.025),
    21: Cut("points", 0.337, 0.217, 8, 0.024),
}
