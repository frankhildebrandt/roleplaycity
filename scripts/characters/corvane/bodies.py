"""Bodies 288–337. The tables name the drafts of each cut, this module sews them together."""

from corvane import sewing
from corvane.bodies_daily import CUTS as DAILY
from corvane.bodies_playful import CUTS as PLAYFUL
from corvane.bodies_sport import CUTS as SPORT
from corvane.bodies_trims import Finery

SLOTS = {"bra": range(288, 338)}
CUTS = DAILY | SPORT | PLAYFUL


def half(draft, details, trims):
    """Cut the outline, then the panels inside it, and pin the loose trim last."""
    def work(piece, block):
        draft(piece, block)
        for detail in details:
            detail(piece, block)
        trim = Finery(piece, block)
        for add in trims:
            add(piece, trim, block)
        return trim
    return work


def bake(room, slot, index):
    """Bake one cut. All of them share the slot of the bras."""
    cut = CUTS[index]
    sewing.bodysuit(room.block, index, half(cut.top, cut.both + cut.upper, cut.collar),
                    half(cut.bottom, cut.both + cut.lower, cut.skirt))
