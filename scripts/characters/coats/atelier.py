"""Priel & Paspel. Open, fitted jackets for the promenade and the ballroom."""

from .atelier_parts import city, evening, short
from .atelier_parts.folds import hemline
from .cuts import Cut


OPEN = {
    54: (Cut("atelier_quay", "lapel", 1.86, 31, 18, 19, -136, 2, 9), (72, 81, 49, 83, 110)),
    55: (Cut("atelier_sluice", "lapel", 1.32, 34, 24, 48, -74, 4, 17), (71, 66, 45, 43, 62)),
    56: (Cut("atelier_spencer", "stand", 1.86, 30, 17, 74, -190, 0, 29), (68, 51, 56, 76, 80)),
    57: (Cut("atelier_chalk", "lapel", 1.86, 31, 19, 13, 30, 5, 8), (72, 93, 72, 43, 96)),
    58: (Cut("atelier_premiere", "lapel", 1.86, 33, 20, 32, 53, 14, 10), (72, 78, 62, 40, 67)),
    59: (Cut("atelier_box", "shawl", 0.82, 32, 22, 38, -36, 3, 10), (74, 90, 81, 54, 105)),
    60: (Cut("atelier_pearl", "rib", 0.68, 32, 24, 19, -246, 0, 12), (74, 91, 116, 126, 128)),
    61: (Cut("atelier_windward", "shawl", 1.32, 31, 20, 21, -161, 0, 14), (74, 85, 67, 133, 140)),
    62: (Cut("atelier_foyer", "rib", 1.32, 34, 25, 34, -95, 4, 32), (72, 62, 59, 62, 64)),
    63: (Cut("atelier_pleats", "stand", 0.82, 31, 21, 12, -117, 0, 20), (67, 61, 49, 45, 96)),
    64: (Cut("atelier_light", "shawl", 1.32, 32, 23, 58, -18, 6, 9), (74, 97, 77, 52, 118)),
    65: (Cut("atelier_barometer", "stand", 1.86, 32, 18, 65, 152, 15, 14), (66, 54, 47, 42, 116)),
    66: (Cut("atelier_steamer", "shawl", 1.86, 34, 21, 42, 207, 17, 23), (73, 86, 68, 46, 89)),
}

OPTIONS = {index: {"fit": "fitted"} for index in OPEN}
for index in (54, 56, 59, 61, 64, 65, 66):
    OPTIONS[index]["paneling"] = hemline
OPTIONS[60]["thickness"] = 1.5
OPTIONS[61]["thickness"] = 2
OPTIONS[66]["thickness"] = 3.5

FINISH = {
    "atelier_quay": city.quay, "atelier_sluice": city.sluice, "atelier_spencer": short.spencer,
    "atelier_chalk": city.chalk, "atelier_premiere": evening.premiere, "atelier_box": evening.box,
    "atelier_pearl": short.pearl, "atelier_windward": short.windward, "atelier_foyer": city.foyer,
    "atelier_pleats": short.pleats, "atelier_light": evening.light, "atelier_barometer": evening.barometer,
    "atelier_steamer": evening.steamer,
}
