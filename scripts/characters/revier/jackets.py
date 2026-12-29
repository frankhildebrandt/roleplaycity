"""Outerwear blocks and centre-front half widths measured at five shoulder depths."""

from coats.cuts import Cut
from coats.open_front import layer
from underwear.block import Block

from . import field, street


CUTS = {
    114: (Cut("offshore", "stand", 1.86, 43, 31, 42, -39, 3, 21), (72, 64, 54, 51, 65),
          "loose", 1.5, field.oilskin, field.offshore),
    115: (Cut("ridge", "hood", 1.86, 37, 26, 34, -78, 2, 26), (74, 60, 53, 46, 60),
          "regular", 1.6, field.shell, field.ridge),
    116: (Cut("rounds", "shawl", 1.32, 46, 36, 44, 288, 33, 22), (77, 80, 72, 67, 83),
          "loose", 1.1, street.satin, street.rounds),
    117: (Cut("nozzle", "", 1.86, 35, 20, 12, 14, 6, 12), (91, 73, 46, 44, 64),
          "regular", 1.7, street.canvas, street.nozzle),
    118: (Cut("polarity", "lapel", 1.86, 34, 24, 14, -94, 1, 21), (74, 69, 59, 54, 62),
          "regular", 1.9, street.bias, street.polarity),
    119: (Cut("channel", "shirt", 1.86, 38, 29, 47, -11, 3, 38), field.GATE,
          "regular", 1.6, field.blouson, field.channel),
}


def bake(model):
    """Leave the work vest open at the armholes so the underlying sleeves remain visible."""
    block = Block(model)
    for index, (cut, gap, fit, thickness, pattern, finish) in CUTS.items():
        layer(block, index, cut, gap, fit=fit, thickness=thickness, paneling=pattern,
              armhole=(161, 188) if index == 117 else None, finish=finish)
