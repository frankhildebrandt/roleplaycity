"""Re-cut the outer halves of the two released sports combinations as wearable shorts."""

import numpy as np

from bottoms import sport, street
from bottoms.cuts import CUTS
from bottoms.pattern import Pattern
from bottoms.sewing import garment, sew
from bottoms.volume import drape
from complexion import fade
from underwear.finish import skin
from underwear.panels import LEGS


def bake(block):
    """Keep the original hip block and take the inside seam down only to the outer hem."""
    pattern = Pattern(block)
    for index, length, style in ((4, 264, sport), (17, 402, street)):
        cut = CUTS[index]._replace(length=length, hem=15)
        piece = pattern.cut(cut)
        v = piece.values
        del v["split"]
        drape(pattern, piece, cut)
        ease = 0.012 * fade(303, 145, v["d"]) * fade(8, 39, np.abs(v["x"]))
        v["outer"] += ease[:, None] * v["normal"]
        shell = sew(piece, block.model, cut)
        style.decorate(shell, pattern, cut)
        garment(shell, block.model, f"shorts{index}")
        skin(piece, block.model, f"shortsLegs{index}", LEGS, gradient=True)
