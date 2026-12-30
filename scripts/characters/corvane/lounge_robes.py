"""Ten robes and dressing gowns with an open front. Lengths in mm, the front opening is a half width."""

from collections.abc import Callable
from functools import partial
from typing import NamedTuple

import numpy as np

from coats.baltic_parts.panels import reshape
from coats.cuts import Cut
from coats.open_front import layer
from complexion import fade
from nordsteg.pattern import tailor

from . import lounge_belts as belts, lounge_folds as folds


class Robe(NamedTuple):
    """The gap is measured at shoulder, upper chest, bust, waist and hip."""

    cut: Cut
    gap: tuple
    fold: Callable
    trim: Callable
    fastening: tuple
    finish: str = ""
    armhole: tuple = ()
    thickness: float = 1.8

    def fields(self):
        """Describe the robe for games/linden/character/corvane/lounge.lua."""
        cut, zipped = self.cut, ", zip = true" if self.fold is folds.quilted else ""
        parts = [f"sleeve = {-1 if self.armhole else cut.sleeve}"] if self.armhole or cut.sleeve != 1.86 else []
        if cut.collar in ("hood", "stand", "shawl"):
            parts.append("hood = true" if cut.collar == "hood" else "raised = true")
        if cut.drop < 0:
            parts.append("short = true")
        if self.finish:
            parts.append(f'finish = "{self.finish}"')
        if self.fastening:
            parts.append(f"fastening = {{{self.fastening[0]}, {self.fastening[-1]}{zipped}}}")
        return "".join(", " + part for part in parts)


# Style, collar, sleeve, room at chest and arm, cuff, length below the hip, sweep, hem.
ROBES = {
    226: Robe(Cut("terry", "shawl", 1.86, 42, 34, 58, 236, 26, 24), (80, 72, 62, 54, 62),
              folds.terry, belts.terry, (190, 330), thickness=3),
    227: Robe(Cut("kimono", "rib", 1.32, 39, 36, 34, 360, 32, 26), (76, 84, 78, 70, 82),
              folds.kimono, belts.kimono, (180, 330), "satin"),
    228: Robe(Cut("smoking", "shawl", 1.86, 33, 24, 66, 78, 5, 9), (82, 70, 54, 44, 60),
              folds.smoking, belts.smoking, (214, 344), "velvet"),
    229: Robe(Cut("hooded", "hood", 1.86, 44, 38, 30, 176, 22, 18), (76, 66, 58, 52, 60),
              folds.hooded, belts.hooded, (200, 330), thickness=3),
    230: Robe(Cut("quilt", "stand", 1.62, 38, 30, 24, 290, 30, 22), (68, 56, 48, 46, 56),
              folds.quilted, belts.quilted, (45, 520), thickness=3),
    231: Robe(Cut("happi", "rib", 0.96, 40, 40, 26, -6, 8, 20), (74, 80, 70, 62, 70),
              folds.happi, belts.happi, (240, 320)),
    232: Robe(Cut("library", "lapel", 1.86, 37, 28, 62, 420, 24, 12), (84, 72, 56, 46, 58),
              folds.library, belts.library, (212, 330)),
    233: Robe(Cut("liseuse", "rib", 1.42, 36, 28, 9, -170, 14, 10), (76, 78, 82, 92, 104),
              folds.liseuse, belts.liseuse, (30, 60)),
    234: Robe(Cut("sauna", "rib", 1.86, 38, 26, 16, 250, 26, 18), (84, 90, 78, 62, 66),
              folds.sauna, belts.sauna, (250, 330), armhole=(168, 196)),
    235: Robe(Cut("diva", "shawl", 1.50, 34, 30, 12, 380, 40, 10), (84, 80, 70, 60, 76),
              folds.diva, belts.diva, (220, 330), "satin"),
}


def lower(piece, cut, *, fold, block):
    """Win back most of the front length that the tailoring gives up for sitting down, then sew the pieces."""
    lap = 248 if block.model.gender == "male" else 200
    if cut.drop > lap:
        v = piece.values
        drop, front = cut.drop - v["hem"], fade(-0.015, -0.105, v["outer"][:, 2])
        reshape(piece, (-0.0007 * (cut.drop - lap) * fade(80, cut.drop, drop) * front)[:, None] * np.array([0, 1, 0]))
    fold(piece, cut)


def bake(room, index):
    """Hang the open shell from the shoulders and pin collar, belt and pockets to it."""
    robe, block = ROBES[index], room.block
    layer(block, index, robe.cut, robe.gap, armhole=robe.armhole or None, thickness=robe.thickness, fit="loose",
          paneling=partial(tailor, panels=partial(lower, fold=robe.fold, block=block), block=block), finish=partial(robe.trim, gap=robe.gap))
