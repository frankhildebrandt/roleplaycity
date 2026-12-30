"""Bake 25 suspender belts with matching tops, from the side lacer of the twenties to modern strap designs."""

from corvane import garters_belts, garters_blouses, garters_bodices, garters_briefs, garters_couture, garters_tops
from corvane.garters_layers import Layers
from corvane.garters_straps import Belt
from corvane.sewing import lower, upper

SLOTS = {"bra": range(263, 288), "briefs": range(283, 308)}
TOPS = garters_tops.TOPS | garters_blouses.BLOUSES
BELTS = garters_belts.BELTS | garters_couture.BELTS


def top(index):
    """Return the draft of a bodice with everything that is sewn onto it."""
    def draft(piece, block):
        garters_bodices.tailor(piece, block, garters_bodices.TOPS[index])
        trim = Layers(piece, block, block.shoulder, block.width / 0.175)
        TOPS[index](piece, trim)
        return trim
    return draft


def bottom(index):
    """Return the draft of plain briefs with their suspender belt."""
    def draft(piece, block):
        garters_briefs.tailor(piece, block, garters_briefs.BASES[index])
        trim = Belt(piece, block, block.hip)
        BELTS[index](piece, trim)
        return trim
    return draft


def bake(room, slot, index):
    if slot == "bra":
        upper(room.block, index, top(index))
    else:
        lower(room.block, index, bottom(index))
