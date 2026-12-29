"""Tidenbruch outerwear. Each profile measures one open front from neck to hem."""

from .cuts import Cut
from .shift_parts import evening, panels, street, work


OPEN = {
    104: (Cut("quay", "hood", 1.86, 38, 27, 38, 113, 15, 11), (71, 65, 53, 47, 66)),
    105: (Cut("static", "lapel", 1.86, 33, 22, 8, -82, 2, 16), (74, 81, 60, 54, 68)),
    106: (Cut("heirloom", "shirt", 1.32, 38, 25, 50, 37, 6, 13), (73, 65, 60, 54, 70)),
    107: (Cut("detour", "stand", 1.86, 41, 32, 38, -40, 4, 33), (71, 62, 54, 49, 62)),
    108: (Cut("crows", "rib", 1.86, 38, 29, 49, -19, 3, 43), (71, 66, 54, 51, 61)),
    109: (Cut("house", "lapel", 1.86, 34, 24, 11, 72, 10, 7), (75, 78, 55, 42, 69)),
    110: (Cut("encore", "shawl", 0.82, 32, 19, 19, -156, 0, 7), (75, 81, 56, 70, 91)),
}

FINISH = {
    "quay": work.quay, "static": street.static, "heirloom": work.heirloom,
    "detour": street.detour, "crows": street.crows, "house": evening.house, "encore": evening.encore,
}

OPTIONS = {
    104: {"fit": "regular", "thickness": 3, "paneling": panels.quay},
    105: {"fit": "fitted", "armhole": (161, 181), "thickness": 3, "paneling": panels.static},
    106: {"fit": "regular", "thickness": 3, "paneling": panels.heirloom},
    107: {"fit": "loose", "thickness": 2, "paneling": panels.detour},
    108: {"fit": "regular", "thickness": 3, "paneling": panels.crows},
    109: {"fit": "fitted", "thickness": 4, "paneling": panels.house},
    110: {"fit": "fitted", "thickness": 2, "paneling": panels.encore},
}
