"""Sturmspule, twelve open coastal jackets for the two adult fitting blocks."""

from .baltic_parts import deck, panels, town, weather
from .cuts import Cut


OPEN = {
    92: (Cut("baltic_reefer", "lapel", 1.86, 34, 23, 24, 58, 9, 14), (74, 77, 54, 46, 61)),
    93: (Cut("baltic_drizzle", "stand", 1.86, 31, 19, 34, 149, 24, 9), (67, 61, 49, 44, 87)),
    94: (Cut("baltic_regatta", "stand", 1.86, 37, 28, 43, -68, 3, 35), (70, 67, 58, 56, 70)),
    95: (Cut("baltic_shipyard", "shirt", 1.32, 35, 25, 55, 24, 5, 16), (74, 72, 65, 63, 81)),
    96: (Cut("baltic_fishtail", "storm", 1.86, 44, 31, 31, 137, 21, 17), (71, 66, 54, 49, 75)),
    97: (Cut("baltic_loft", "rib", 1.86, 40, 27, 46, -54, 4, 44), (72, 66, 59, 53, 58)),
    98: (Cut("baltic_trench", "lapel", 1.86, 32, 21, 56, 210, 19, 11), (73, 84, 61, 43, 95)),
    99: (Cut("baltic_cutter", "stand", 1.86, 33, 22, 16, -93, 2, 26), (69, 62, 53, 52, 59)),
    100: (Cut("baltic_duffle", "hood", 1.86, 40, 29, 21, 109, 16, 15), (72, 69, 61, 57, 68)),
    101: (Cut("baltic_shell", "shawl", 0.82, 30, 18, 33, -146, 0, 12), (74, 88, 63, 66, 94)),
    102: (Cut("baltic_pontoon", "rib", 0.68, 36, 25, 27, -8, 8, 39), (73, 80, 71, 58, 86)),
    103: (Cut("baltic_marsh", "shirt", 1.86, 39, 29, 47, 76, 14, 20), (74, 70, 62, 55, 72)),
}

FINISH = {
    "baltic_reefer": town.reefer, "baltic_drizzle": town.drizzle,
    "baltic_regatta": deck.regatta, "baltic_shipyard": deck.shipyard,
    "baltic_fishtail": weather.fishtail, "baltic_loft": weather.loft,
    "baltic_trench": town.trench, "baltic_cutter": deck.cutter,
    "baltic_duffle": weather.duffle, "baltic_shell": town.shell,
    "baltic_pontoon": deck.pontoon, "baltic_marsh": weather.marsh,
}

OPTIONS = {
    92: {"fit": "fitted", "thickness": 4, "paneling": panels.lap},
    93: {"fit": "fitted", "thickness": 2, "paneling": panels.rain},
    94: {"fit": "regular", "paneling": panels.regatta},
    95: {"fit": "regular", "thickness": 2, "paneling": panels.shipyard},
    96: {"fit": "regular", "thickness": 3.5, "paneling": panels.fishtail},
    97: {"fit": "regular", "thickness": 4.5, "paneling": panels.quilt},
    98: {"fit": "fitted", "paneling": panels.trench},
    99: {"fit": "fitted", "armhole": (162, 185), "thickness": 3, "paneling": panels.cutter},
    100: {"fit": "regular", "thickness": 4.5, "paneling": panels.duffle},
    101: {"fit": "fitted", "thickness": 2, "paneling": panels.shell},
    102: {"fit": "regular", "thickness": 3, "paneling": panels.pontoon},
    103: {"fit": "regular", "thickness": 3, "paneling": panels.marsh},
}
