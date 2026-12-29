"""Sielkante cutting table, measured on the 440 mm men's thigh block."""

from bottoms.cuts import Cut
from bottoms.night_patterns import hip_room
from bottoms.pattern import Pattern
from bottoms.sewing import garment, sew
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import LEGS
from workshop.trousers import overshort_room

from . import leisure, street, tailoring, trade
from .fit import shape


# Length, rise, waistband, facing, crotch drop, five leg allowances and fold depth in mm.
CUTS = {
    71: (Cut("ledger", 869, 81, 35, 10, 12, (12, 16, 20, 20, 37), 1), tailoring.ledger),
    72: (Cut("type", 850, 93, 41, 46, 34, (26, 34, 36, 28, 37), 2), tailoring.typecase),
    73: (Cut("gurkha", 827, 102, 62, 33, 24, (21, 28, 26, 16, 24), 2), tailoring.gurkha),
    74: (Cut("gala", 883, 84, 40, 13, 16, (15, 20, 24, 28, 46), 1), tailoring.gala),
    75: (Cut("fishtail", 880, 87, 47, 21, 41, (24, 39, 43, 46, 63), 2), tailoring.fishtail),
    76: (Cut("travel", 816, 76, 33, 17, 15, (14, 21, 17, 10, 18), 2), tailoring.travel),

    77: (Cut("clasp", 812, 66, 32, 23, 8, (6, 8, 8, 6, 13), 1), street.clasp),
    78: (Cut("rider", 848, 74, 42, 24, 14, (11, 17, 14, 11, 20), 2), street.rider),
    79: (Cut("mend", 882, 73, 35, 18, 19, (13, 13, 12, 39, 79), 3), street.mend),
    80: (Cut("sling", 824, 71, 36, 54, 72, (24, 41, 51, 35, 27), 6), street.sling),
    81: (Cut("grind", 887, 63, 38, 17, 94, (33, 54, 70, 72, 84), 6), street.grind),
    82: (Cut("crank", 820, 79, 37, 37, 13, (16, 29, 22, 12, 13), 2), street.crank),
    83: (Cut("pool", 839, 80, 36, 49, 42, (25, 36, 46, 49, 60), 3), street.pool),
    84: (Cut("bowl", 810, 85, 39, 25, 60, (28, 48, 64, 51, 25), 5), street.bowl),

    85: (Cut("sheet", 844, 86, 40, 22, 21, (17, 23, 24, 18, 27), 3), trade.sheet),
    86: (Cut("shore", 876, 98, 46, 15, 18, (12, 18, 27, 47, 68), 2), trade.shore),
    87: (Cut("spark", 866, 82, 43, 28, 32, (21, 35, 48, 43, 69), 3), trade.spark),
    88: (Cut("gable", 887, 91, 46, 12, 13, (11, 16, 18, 33, 71), 2), trade.gable),
    89: (Cut("enamel", 835, 78, 40, 18, 26, (19, 31, 25, 22, 22), 4), trade.enamel),
    90: (Cut("lock", 857, 91, 44, 58, 52, (28, 42, 49, 44, 42), 5), trade.lock),

    91: (Cut("avenue", 828, 84, 34, 43, 22, (16, 23, 24, 21, 33), 2), leisure.avenue),
    92: (Cut("flax", 869, 81, 34, 9, 43, (22, 35, 44, 53, 78), 5), leisure.flax),
    93: (Cut("crag", 813, 85, 44, 21, 38, (21, 38, 33, 26, 19), 4), leisure.crag),
    94: (Cut("switch", 843, 77, 43, 80, 55, (32, 45, 33, 19, 21), 7), leisure.switchback),
    95: (Cut("gust", 846, 80, 38, 30, 43, (21, 32, 43, 40, 30), 6), leisure.gust),
    96: (Cut("saddle", 890, 78, 39, 16, 9, (8, 11, 15, 24, 52), 2), leisure.saddle),

    10: (Cut("garden", 369, 108, 48, 34, 22, (23, 31, 40, 0, 0), 2), tailoring.garden),
    11: (Cut("concrete", 511, 102, 39, 19, 65, (32, 49, 67, 70, 0), 5), street.concrete),
    12: (Cut("jetty", 411, 104, 45, 28, 38, (27, 38, 44, 0, 0), 3), trade.jetty),
    13: (Cut("boulder", 315, 107, 50, 23, 33, (24, 37, 48, 0, 0), 4), leisure.boulder),
    14: (Cut("race", 233, 103, 54, 9, 12, (22, 30, 38, 0, 0), 3), leisure.race),
    15: (Cut("gate", 276, 105, 41, 14, 21, (20, 28, 34, 0, 0), 2), street.gate),
}


# Reuse the curved hem knives and turned edge thicknesses of the wardrobe.
OPENING = {"concrete": "skate", "jetty": "linen", "boulder": "trail", "race": "sprint", "gate": "galley"}
LIGHT = {"ledger", "type", "gurkha", "gala", "travel", "flax", "gust", "garden", "race", "boulder"}


def bake(model):
    """Drape each block separately. High overshorts must also clear the cycling shorts."""
    pattern = Pattern(Block(model))
    for index, (cut, details) in CUTS.items():
        piece = pattern.cut(cut._replace(style=OPENING.get(cut.style, cut.style)))
        shape(pattern, piece, cut)
        if cut.cropped:
            overshort_room(piece, "deck", model.gender)
        else:
            hip_room(pattern, piece)
        folded = cut._replace(style="linen") if cut.style in LIGHT else cut
        shell = sew(piece, model, folded, folded=True)
        details(shell, pattern)
        prefix = "overShorts" if cut.cropped else "bottom"
        garment(shell, model, f"{prefix}{index}", piece.values.get("smooth"))
        if cut.cropped:
            skin(piece, model, f"{prefix}Legs{index}", LEGS)
