"""Twenty-five lingerie sets. Bra 238 + i and briefs 258 + i share one ornamental idea."""

from corvane import lace_bottoms, lace_camisoles, lace_shirts, lace_tops, lace_trunks, sewing
from corvane.lace_edges import fine
from corvane.lace_needles import smooth

SLOTS = {"bra": range(238, 263), "briefs": range(258, 283)}
TOPS = (*lace_tops.DRAFTS, *lace_camisoles.DRAFTS, *lace_shirts.DRAFTS)
BOTTOMS = (*lace_bottoms.DRAFTS, *lace_trunks.DRAFTS)


def finished(draft):
    """Tidy the triangles of a draft before the seams are closed."""
    def sewn(piece, block):
        trim = draft(piece, block)
        smooth(piece)
        return trim
    return sewn


def bake(room, slot, index):
    """Bake one half of a set. The loose shorts name their ease in millimetres."""
    number = index - SLOTS[slot].start
    with fine():
        if slot == "bra":
            sewing.upper(room.block, index, finished(TOPS[number]))
        else:
            draft = BOTTOMS[number]
            sewing.lower(room.block, index, finished(draft), ease=getattr(draft, "ease", 0))
