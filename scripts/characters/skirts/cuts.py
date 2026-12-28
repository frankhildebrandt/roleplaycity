"""Separate skirt blocks in the order of the saved Lua choices."""

from dataclasses import dataclass


@dataclass(frozen=True)
class Cut:
    style: str
    hem: float      # height above the sole, relative to the hip pivot
    width: float    # half-width at the hem, in metres
    folds: int
    ripple: float   # half-depth of each fold, in metres
    ease: float = 0.006


CUTS = {
    2: Cut("club", 0.768, 0.221, 4, 0.002),
    3: Cut("kilt", 0.674, 0.285, 14, 0.016),
    4: Cut("zip", 0.714, 0.233, 6, 0.003),
    5: Cut("wrap", 0.685, 0.266, 5, 0.005),
    6: Cut("denim", 0.633, 0.243, 4, 0.003),
    7: Cut("circle", 0.596, 0.367, 10, 0.023),
    8: Cut("lace", 0.564, 0.274, 7, 0.010),
    9: Cut("cargo", 0.514, 0.271, 5, 0.004),
    10: Cut("sheath", 0.481, 0.233, 4, 0.002, 0.003),
    11: Cut("tennis", 0.708, 0.306, 16, 0.017),
    12: Cut("tulip", 0.529, 0.247, 6, 0.007),
    13: Cut("buttons", 0.415, 0.320, 6, 0.006),
    14: Cut("pleats", 0.354, 0.343, 22, 0.019),
    15: Cut("fan", 0.395, 0.356, 8, 0.021),
    16: Cut("chiffon", 0.466, 0.369, 12, 0.020),
    17: Cut("heart", 0.237, 0.401, 8, 0.028),
    18: Cut("slit", 0.213, 0.304, 5, 0.006),
    19: Cut("evening", 0.128, 0.347, 9, 0.019),
    20: Cut("tiered", 0.126, 0.435, 14, 0.025),
    21: Cut("points", 0.337, 0.382, 8, 0.016),
}
