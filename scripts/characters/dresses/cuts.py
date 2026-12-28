"""Pattern measurements for the two adult rigs. Indices correspond to Dresses.names."""

from dataclasses import dataclass


@dataclass(frozen=True)
class Cut:
    style: str
    neck: str
    sleeve: float   # 0 at the shoulder, 1 at the elbow, 2 at the wrist
    hem: float      # height above the shoe sole, relative to the hip joint
    width: float    # half the finished hem width in metres
    folds: int
    ripple: float   # peak-to-mean depth of a fold in metres
    ease: float = 0.006
    support: float = 0   # fraction of hip motion shared by the front thigh edge


CUTS = {
    2: Cut("aline", "round", 0.49, 0.525, 0.304, 8, 0.011),
    3: Cut("sheath", "boat", 0, 0.548, 0.239, 4, 0.003, ease=0.003),
    4: Cut("wrap", "vee", 1.48, 0.402, 0.296, 7, 0.012),
    5: Cut("sundress", "scoop", 0, 0.455, 0.346, 12, 0.019),
    6: Cut("shirt", "shirt", 0.83, 0.534, 0.281, 6, 0.009, ease=0.012),
    7: Cut("tennis", "round", 0, 0.705, 0.287, 16, 0.014, support=0.08),
    8: Cut("tiered", "square", 0.72, 0.218, 0.411, 14, 0.021, ease=0.013),
    9: Cut("evening", "boat", 0, 0.165, 0.328, 9, 0.015, ease=0.003),
    10: Cut("knit", "high", 1.78, 0.383, 0.260, 6, 0.005, ease=0.013),
    11: Cut("sailor", "vee", 0.58, 0.610, 0.327, 12, 0.018, support=0.11),
    12: Cut("cocktail", "bias", 0, 0.631, 0.292, 7, 0.017, support=0.11),
    13: Cut("pinafore", "square", 0, 0.511, 0.272, 6, 0.008, ease=0.011),
    14: Cut("kaftan", "vee", 1.36, 0.251, 0.358, 8, 0.015, ease=0.035),
    15: Cut("ball", "scoop", 0, 0.138, 0.463, 12, 0.029, ease=0.003),
    16: Cut("polo", "shirt", 0.56, 0.655, 0.250, 4, 0.005, ease=0.009, support=0.11),
    17: Cut("gothic", "high", 1.63, 0.278, 0.376, 10, 0.023, ease=0.005),
    18: Cut("punk", "bias", 0.53, 0.668, 0.266, 10, 0.012, support=0.08),
    19: Cut("dirndl", "square", 0.61, 0.426, 0.347, 12, 0.017, ease=0.004),
    20: Cut("fan", "bias", 0, 0.382, 0.369, 8, 0.027),
    21: Cut("heart", "scoop", 0, 0.153, 0.396, 8, 0.024, ease=0.004),
    22: Cut("cabana", "square", 0.39, 0.648, 0.318, 8, 0.013, ease=0.008, support=0.11),
    23: Cut("ruche", "square", 0, 0.334, 0.339, 13, 0.014, ease=0.004),
    24: Cut("revers", "square", 1.18, 0.483, 0.279, 5, 0.006, ease=0.011),
}
