"""KAITAKT street jackets. Widths measure each open front from the centre line in millimetres."""

from .cuts import Cut
from .metro_parts import court, panels, transit, yard


OPEN = {
    79: (Cut("metro_track", "stand", 1.86, 31, 18, 30, 13, 2, 26), (65, 53, 46, 44, 60)),
    80: (Cut("metro_college", "rib", 1.86, 38, 29, 55, 24, 4, 57), (72, 81, 67, 55, 65)),
    81: (Cut("metro_deck", "rib", 0.68, 33, 23, 35, -149, 2, 37), (75, 89, 72, 54, 54)),
    82: (Cut("metro_denim", "shirt", 1.32, 34, 24, 59, -35, 3, 32), (74, 66, 54, 49, 73)),
    83: (Cut("metro_shift", "shirt", 0.82, 41, 32, 28, 73, 16, 10), (73, 64, 59, 62, 84)),
    84: (Cut("metro_transfer", "rib", 1.86, 36, 25, 45, -19, 3, 63), (71, 66, 59, 61, 79)),
    85: (Cut("metro_sprint", "stand", 1.32, 30, 17, 18, -207, 0, 20), (66, 72, 94, 115, 115)),
    86: (Cut("metro_coach", "shirt", 1.86, 46, 34, 23, 94, 27, 16), (74, 72, 69, 73, 89)),
    87: (Cut("metro_cardigan", "shawl", 1.32, 39, 27, 70, 52, 13, 47), (74, 98, 79, 45, 70)),
    88: (Cut("metro_ball", "rib", 0.82, 37, 26, 19, 42, 14, 14), (73, 86, 68, 53, 58)),
    89: (Cut("metro_cycle", "stand", 1.86, 32, 19, 16, 9, 3, 12), (66, 58, 49, 43, 53)),
    90: (Cut("metro_crop", "lapel", 1.86, 40, 31, 68, -112, 7, 42), (74, 83, 61, 93, 93)),
    91: (Cut("metro_skate", "hood", 1.86, 44, 31, 49, 38, 11, 44), (71, 80, 74, 66, 81)),
}

FINISH = {
    "metro_track": court.track, "metro_college": court.college, "metro_deck": transit.deck,
    "metro_denim": yard.denim, "metro_shift": yard.shift, "metro_transfer": transit.transfer,
    "metro_sprint": court.sprint, "metro_coach": yard.coach, "metro_cardigan": transit.cardigan,
    "metro_ball": court.ball, "metro_cycle": court.cycle, "metro_crop": yard.crop,
    "metro_skate": transit.skate,
}

OPTIONS = {
    79: dict(paneling=panels.track, thickness=3),
    80: dict(paneling=panels.college, thickness=7),
    81: dict(paneling=panels.deck),
    82: dict(paneling=panels.denim, thickness=6),
    83: dict(paneling=panels.shift, thickness=4),
    84: dict(paneling=panels.transfer),
    85: dict(paneling=panels.sprint, thickness=3),
    86: dict(paneling=panels.coach, fit="loose", thickness=4),
    87: dict(paneling=panels.cardigan, thickness=8),
    88: dict(paneling=panels.ball, thickness=3),
    89: dict(paneling=panels.cycle, thickness=3),
    90: dict(paneling=panels.crop, thickness=6),
    91: dict(paneling=panels.skate, fit="regular", thickness=7),
}
