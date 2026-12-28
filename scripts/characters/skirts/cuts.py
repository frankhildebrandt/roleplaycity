"""Separate skirt blocks in the order of the saved Lua choices."""

from dataclasses import dataclass


@dataclass(frozen=True)
class Cut:
    style: str
    hem: float      # height above the sole, relative to the hip pivot
    width: float    # half-width of the unfolded hem on the smaller rig, in metres
    folds: int
    ripple: float   # half-depth of each fold, in metres
    ease: float = 0.006


CUTS = {
    2: Cut("club", 0.768, 0.197, 5, 0.004),
    3: Cut("kilt", 0.674, 0.261, 14, 0.017),
    4: Cut("zip", 0.714, 0.201, 6, 0.005),
    5: Cut("wrap", 0.685, 0.235, 6, 0.010),
    6: Cut("denim", 0.633, 0.217, 5, 0.005),
    7: Cut("circle", 0.596, 0.321, 10, 0.028),
    8: Cut("lace", 0.564, 0.244, 7, 0.015),
    9: Cut("cargo", 0.514, 0.237, 6, 0.007),
    10: Cut("sheath", 0.481, 0.195, 6, 0.005, 0.003),
    11: Cut("tennis", 0.708, 0.262, 16, 0.018),
    12: Cut("tulip", 0.529, 0.199, 7, 0.012),
    13: Cut("buttons", 0.415, 0.273, 6, 0.012),
    14: Cut("pleats", 0.354, 0.302, 22, 0.018),
    15: Cut("fan", 0.395, 0.316, 8, 0.025),
    16: Cut("chiffon", 0.466, 0.307, 12, 0.023),
    17: Cut("heart", 0.237, 0.352, 8, 0.030),
    18: Cut("slit", 0.213, 0.265, 7, 0.013),
    19: Cut("evening", 0.128, 0.328, 9, 0.024),
    20: Cut("tiered", 0.126, 0.387, 14, 0.027),
    21: Cut("points", 0.337, 0.327, 8, 0.023),
}
