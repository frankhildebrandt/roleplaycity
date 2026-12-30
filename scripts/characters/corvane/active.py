"""Bake 25 matching sets of sportswear: tops 213–237 with briefs, shorts and base layers 233–257."""

from corvane import active_shirts as shirts, active_shorts as shorts, active_tights as tights, active_tops as tops
from corvane.active_canvas import Canvas
from corvane.sewing import lower, upper

# Top, bottom and the ease of the legs in millimetres.
SETS = (
    (tops.racerback, shorts.sprinter, 0),
    (tops.crossover, tights.yoga, 0),
    (shirts.spine, tights.climbing, 0),
    (tops.boxing, shorts.boxing, 28),
    (shirts.raglan, shorts.cycling, 0),
    (shirts.singlet, shorts.rowing, 0),
    (shirts.padded, shorts.padded, 0),
    (tops.relaxed, shorts.dance, 0),
    (shirts.polo, shorts.skort, 0),
    (shirts.boat, shorts.sailor, 18),
    (shirts.zipped, tights.touring, 0),
    (shirts.henley, tights.long_johns, 0),
    (shirts.taped, tights.taped, 0),
    (shirts.stringer, shorts.track, 20),
    (shirts.wrapped, shorts.corded, 0),
    (tops.crossed_straps, shorts.swimming, 0),
    (tops.ladder, shorts.ladder, 0),
    (tops.zip_front, shorts.zipped, 0),
    (tops.one_shoulder, shorts.uneven, 0),
    (tops.pilates, shorts.petals, 0),
    (tops.keyhole, shorts.gymnast, 0),
    (tops.halter, shorts.belted, 0),
    (tops.clasped, tights.riding, 0),
    (shirts.fencing, tights.fencing, 0),
    (tops.twisted, shorts.gathered, 0),
)
SLOTS = {"bra": range(213, 238), "briefs": range(233, 258)}


def bake(room, slot, index):
    """Bake one half of a set."""
    top, bottom, ease = SETS[index - SLOTS[slot].start]

    def draft(piece, block):
        canvas = Canvas(piece, block, lower=slot == "briefs")
        (bottom if canvas.lower else top)(canvas)
        return canvas.finish()

    if slot == "bra":
        upper(room.block, index, draft)
    else:
        lower(room.block, index, draft, ease=ease)
