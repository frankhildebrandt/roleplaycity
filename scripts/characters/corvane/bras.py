"""Bras 113–162 for every day: wire cups in fifty cuts, from the T-shirt bra to the strapless plunge."""

from corvane import bras_daily, bras_special, sewing
from corvane.bras_cups import mould
from corvane.bras_details import finish, pinned
from corvane.bras_outline import carve
from corvane.bras_thin import thin

SLOTS = {"bra": range(113, 163)}
CUTS = bras_daily.CUTS | bras_special.CUTS


def draft(cut):
    """Return the draft of one bra for the shared sewing room."""
    def cutter(piece, block):
        carve(piece, block, cut)
        finish(piece, cut)
        thin(piece, 0.003 if cut.fine else 0.0045)
        mould(piece, cut, block.model.gender == "male")
        return pinned(piece, block, cut.details)
    return cutter


def bake(room, slot, index):
    sewing.upper(room.block, index, draft(CUTS[index]))
