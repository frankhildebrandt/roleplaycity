"""Twenty pyjama tops. Sleeve ends measure from shoulder (0) through elbow (1) to wrist (2), the rest is in mm."""

from collections.abc import Callable
from typing import NamedTuple

from coats.notions import Panel
from complexion import fade
from hansekontor.base import fitted
from hansekontor.pattern import arm_lining, fall
from layers_mesh import relax
from tops.cuts import Cut
from tops.halters import nape
from tops.sewing import garment, sew
from tops.tailor import folds
from underwear.finish import skin
from underwear.panels import BAND, STITCH

from . import lounge_fronts as fronts, lounge_shapes as shapes


class Shirt(NamedTuple):
    """A flare of (depth, room) opens the sleeve. Without one the cuff hugs the arm."""

    cut: Cut
    cuff: int
    fullness: int
    detail: Callable
    shape: Callable | None = None
    flare: tuple = ()
    gather: int = 0
    tucked: bool = False


# Style, length, neckline front and back, neck and shoulder width, sleeve, ease, neck binding, hem band.
SHIRTS = {
    230: Shirt(Cut("lapel", 464, 112, -8, 84, 0, 1.84, 15, 5, 14), 44, 12, fronts.piped, shapes.piped, (150, 13)),
    231: Shirt(Cut("grandad", 452, 4, -16, 78, 0, 1.86, 16, 7, 7), 20, 15, fronts.grandad, shapes.bib, (150, 11)),
    232: Shirt(Cut("henley", 456, 34, 6, 86, 0, 1.88, 7, 12, 34), 78, 3, fronts.thermal, shapes.thermal),
    233: Shirt(Cut("baseball", 458, 22, 2, 86, 0, 1.36, 14, 15, 9), 16, 10, fronts.dreamer, shapes.raglan),
    234: Shirt(Cut("shirt", 466, 54, -10, 78, 0, 1.86, 17, 7, 10), 58, 14, fronts.lumber, shapes.lumber, gather=11),
    235: Shirt(Cut("bell", 448, -2, -16, 75, 0, 1.62, 11, 5, 17), 22, 9, fronts.frogs, shapes.crossed),
    236: Shirt(Cut("surplice", 450, 98, -9, 90, 0, 1.24, 10, 25, 12), 34, 5, fronts.wrap, shapes.sash, (300, 19)),
    237: Shirt(Cut("camisole", 436, 69, 78, 113, 137, 0, 8, 6, 9), 6, 7, fronts.camisole, shapes.flounced),
    238: Shirt(Cut("box", 440, 14, -2, 88, 0, 0.62, 19, 17, 11), 15, 13, fronts.box, shapes.blocks),
    239: Shirt(Cut("muscle", 462, 86, 38, 97, 134, 0, 13, 15, 13), 15, 15, fronts.vest, shapes.vest),
    240: Shirt(Cut("crew", 462, 6, -9, 82, 0, 1.86, 24, 19, 52), 62, 21, fronts.sweater, shapes.sweater, gather=16),
    241: Shirt(Cut("hood", 456, 30, -2, 92, 0, 1.86, 21, 9, 26), 30, 16, fronts.hoodie, shapes.panels, gather=9),
    242: Shirt(Cut("lapel", 452, 92, -10, 86, 0, 0.74, 17, 4, 9), 13, 21, fronts.bowling, shapes.bowling),
    243: Shirt(Cut("carmen", 438, 57, 62, 0, 0, 0.92, 12, 9, 13), 19, 13, fronts.carmen, shapes.tiered),
    244: Shirt(Cut("crew", 442, 27, 6, 84, 0, 0.60, 7, 8, 14), 21, 6, fronts.collar, shapes.empire, gather=14),
    245: Shirt(Cut("boat", 452, 30, 24, 121, 0, 1.86, 10, 9, 8), 12, 8, fronts.breton, shapes.vents),
    246: Shirt(Cut("diagonal", 458, 58, 66, 99, 0, 0.52, 7, 15, 18), 17, 10, fronts.drape, shapes.slanted),
    247: Shirt(Cut("racer", 448, 48, 16, 84, 152, 0, 8, 11, 19), 13, 11, fronts.racer, shapes.racer),
    248: Shirt(Cut("funnel", 460, -14, -26, 77, 0, 1.84, 22, 0, 30), 41, 18, fronts.fleece, shapes.fleece, gather=10),
    249: Shirt(Cut("vneck", 456, 96, 0, 88, 0, 1.42, 13, 13, 0), 26, 12, fronts.kaftan, shapes.tunic, (260, 23)),
}


def widen(piece, model, shirt):
    """Open the sleeve into soft flutes and mark it as free from the arm below."""
    v = piece.values
    depth, room = shirt.flare
    arms = [i for i, name in enumerate(model.joints) if name.startswith(("upperarm", "lowerarm", "hand"))]
    v["sleeve"] = v["weights"][:, arms].sum(axis=1)
    reach = fade(depth, 0, v["arm"]) * fade(172, 240, abs(v["x"])) * fade(0.20, 0.84, v["sleeve"])
    wave = folds(piece.points, model, shirt.cut.sleeve, v["arm"])
    v["outer"] += (0.001 * room * reach * (1 + 0.16 * reach * wave))[:, None] * relax(v["normal"], piece.faces, 30)


def make(room, index, shirt):
    """Sew the drafted cloth, pin its trimmings and leave the matching skin in the openings."""
    block, model = room.block, room.model
    cut = shirt.cut
    piece = fitted(block, cut, free_hem=True)
    v = piece.values
    if shirt.flare:
        widen(piece, model, shirt)
        cut = cut._replace(style="bell")
    fall(piece, shirt, block.hip)
    for edge, width, role in (("neck", cut.binding, BAND), ("arm", shirt.cuff, BAND), ("hem", cut.hem, STITCH)):
        if width:
            piece.binding(v[edge], width, role)
    if shirt.shape:
        shirt.shape(piece)
    shell = sew(piece, model, cut)
    shirt.detail(Panel(shell, block.shoulder), Panel(shell, block.shoulder, back=True))
    if cut.style.startswith("halter_"):
        nape(shell, piece, block.shoulder)
    garment(model, f"top{index}", shell, piece, flat_trim=True)
    v["backEase"] = arm_lining(v, cut.sleeve)
    skin(piece, model, f"topTrim{index}")
    return piece


def bake(room, index):
    make(room, index, SHIRTS[index])
