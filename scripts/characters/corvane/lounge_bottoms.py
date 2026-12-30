"""Twenty pyjama bottoms in the order of the tops. Lengths refer to a 440 mm pelvis-to-knee span."""

from collections.abc import Callable
from typing import NamedTuple

from bottoms.cuts import Cut
from bottoms.night_patterns import hip_room
from bottoms.pattern import Pattern
from bottoms.sewing import garment, sew
from bottoms.volume import drape
from underwear.finish import skin
from underwear.panels import LEGS

from . import lounge_legs as legs, lounge_waists as waists


class Trousers(NamedTuple):
    """Seams are cut before the cloth hangs, folds are laid afterwards, closures come last."""

    cut: Cut
    seams: Callable
    folds: Callable
    trim: Callable


# Style, length, rise, waistband, hem, crotch drop, ease at five leg stations, fold depth.
BOTTOMS = {
    178: Trousers(Cut("galley", 868, 80, 34, 12, 24, (19, 27, 32, 35, 46), 3), legs.piped, legs.gathered, waists.piped),
    179: Trousers(Cut("night", 836, 92, 52, 38, 40, (26, 42, 52, 56, 62), 5), legs.plain, legs.gathered, waists.sleeper),
    180: Trousers(Cut("johns", 848, 84, 40, 74, 12, (8, 10, 10, 9, 9), 1), legs.johns, legs.flat, waists.johns),
    181: Trousers(Cut("track", 822, 77, 42, 45, 34, (20, 31, 24, 20, 20), 3), legs.striped, legs.gathered, waists.cord),
    182: Trousers(Cut("flannel", 842, 88, 40, 47, 28, (20, 28, 29, 28, 34), 3), legs.lumber, legs.turned, waists.lumber),
    183: Trousers(Cut("palazzo", 872, 94, 58, 9, 38, (25, 47, 74, 93, 112), 12), legs.bordered, legs.flat, waists.tassels),
    184: Trousers(Cut("culotte", 639, 97, 48, 19, 43, (24, 42, 66, 90, 0), 4), legs.wrapped, legs.flat, waists.wrapped),
    185: Trousers(Cut("tap", 212, 82, 30, 8, 12, (24, 40, 0, 0, 0), 2), legs.petals, legs.fluttered, waists.petals),
    186: Trousers(Cut("hot", 262, 104, 74, 14, 0, (6, 7, 8, 0, 0)), legs.contour, legs.flat, waists.contour),
    187: Trousers(Cut("court", 466, 72, 44, 21, 48, (24, 42, 56, 61, 0), 4), legs.court, legs.gathered, waists.cord),
    188: Trousers(Cut("fleece", 858, 84, 50, 24, 50, (32, 50, 60, 68, 78), 5), legs.pressed, legs.gathered, waists.patched),
    189: Trousers(Cut("harem", 806, 96, 66, 62, 122, (30, 56, 73, 56, 22), 8), legs.plain, legs.gathered, waists.dropped),
    190: Trousers(Cut("sprint", 262, 80, 36, 11, 14, (19, 33, 41, 0, 0), 3), legs.boxer, legs.gathered, waists.boxer),
    191: Trousers(Cut("tiers", 566, 84, 36, 14, 26, (18, 30, 40, 48, 0), 4), legs.plain, legs.gathered, waists.tiered),
    192: Trousers(Cut("sweat", 372, 86, 34, 21, 40, (34, 58, 52, 0, 0), 8), legs.plain, legs.bloomed, waists.bloomers),
    193: Trousers(Cut("pedal", 604, 82, 30, 11, 6, (8, 10, 12, 13, 0), 1), legs.breton, legs.flat, waists.breton),
    194: Trousers(Cut("flare", 884, 66, 26, 10, 6, (7, 9, 13, 50, 98), 4), legs.plain, legs.folded, waists.folded),
    195: Trousers(Cut("yoga", 838, 98, 64, 10, 0, (4, 5, 5, 4, 7)), legs.meshed, legs.flat, waists.meshed),
    196: Trousers(Cut("city", 402, 90, 42, 44, 22, (22, 32, 42, 0, 0), 2), legs.plain, legs.turned, waists.bermuda),
    197: Trousers(Cut("kurta", 806, 86, 40, 7, 30, (21, 27, 22, 14, 13), 3), legs.embroidered, legs.flat, waists.kaftan),
}


def bake(room, index):
    """Cut both layers of the leg, hang the cloth from the hips and add the closures."""
    model, pattern, trousers = room.model, Pattern(room.block), BOTTOMS[index]
    cut = trousers.cut
    piece = pattern.cut(cut)
    trousers.seams(piece, cut)
    drape(pattern, piece, cut)
    hip_room(pattern, piece)
    trousers.folds(piece, cut)
    shell = sew(piece, model, cut, folded=True)
    trousers.trim(shell, pattern, cut)
    garment(shell, model, f"bottom{index}", piece.values.get("smooth"))
    if cut.cropped:
        skin(piece, model, f"bottomLegs{index}", LEGS)
