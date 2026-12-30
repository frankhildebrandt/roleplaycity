"""Briefs 133–182: everyday slips from the hipster to the shaping brief, for both rigs."""

from typing import Callable, NamedTuple

from corvane import sewing
from corvane.slips_details import crossed, front, gather, panel, ply, puff, rear, seam, stripes, window
from corvane.slips_lines import leg, level, notched, scalloped, slope, sweetheart, vee, waist, wavy
from corvane.slips_motifs import (belly, below, beside, bib, bulge, corset, fly, folded, forked, gusset, hips, keyhole,
                                  lattice, lens, lifted, meet, middle, outside, pocket, princess, ray, seat, shell,
                                  slanted, slit, spine, tall, wrapped)
from corvane.slips_pattern import FINE, PLAIN, tailor
from corvane.slips_trims import bow, bows, buckle, buttons, frame, frill, sides
from underwear.flounces import Trim
from underwear.panels import BAND, LACE, STITCH


class Cut(NamedTuple):
    """Waist line, width of its band, leg line and width of its edge. Details in "over" may cross the leg opening."""

    waist: Callable
    band: float
    leg: Callable
    edge: float
    details: tuple = ()
    trims: tuple = ()
    over: tuple = ()
    grain: int = FINE
    trim: int = BAND
    binding: int = BAND


CUTS = {
    133: Cut(waist(52, 47, 52), 30, leg(-44, 0.9, 0.35), 7,
             (seam(below(35), 1.6), seam(middle, 2, where=rear, size=PLAIN))),
    134: Cut(waist(46, 27, 36), 8, leg(16, 1.1, 0.55), 5,
             (gather(tall, belly, 2.6, 17, 36),), (bows((0, 21), scale=0.9),), binding=LACE),
    135: Cut(waist(120, 110, 116), 27, leg(99, 1.4, 0.6), 5, (seam(lambda v: v["hem"] - 14, 6, BAND),),
             binding=STITCH),
    136: Cut(waist(98, 92, 97), 12, leg(2, 1.0, 0.4), 5, (panel(princess, BAND, 3),)),
    137: Cut(waist(133, 130, 132), 11, leg(-66, 0.72, 0.25), 24,
             (stripes(lambda v: abs(v["x"]), (17, 30, 43), 2, where=front),), (bows((0, 119), scale=0.8),),
             binding=LACE),
    138: Cut(vee(112, 34, 68), 13, leg(50, 1.25, 0.55), 5, (seam(below(24), 5, BAND),)),
    139: Cut(sweetheart(98, 92, 95), 7, leg(22, 1.1, 0.5), 5, (seam(middle, 2.2, where=front),),
             (buttons((0, 44), (0, 24), size=0.8),)),
    140: Cut(scalloped(waist(108, 104, 107), 9, 24), 60, leg(8, 1.0, 0.45), 4, trim=LACE, binding=STITCH, grain=9),
    141: Cut(waist(92, 84, 90), 14, leg(6, 1.0, 0.45), 11, (window(lens, 4),)),
    142: Cut(waist(92, 80, 90), 9, leg(36, 1.1, 0.5), 5, (ply(wrapped, 2.4, front, 9, BAND),),
             (buttons((74, 66), size=1.3),)),
    143: Cut(slope(62, -0.13), 9, leg(30, 1.0, 0.6), 6,
             (gather(tall, lambda v: 96 - v["x"] + 0.35 * v["side"], 3.4, 18, 70),),
             (sides(lambda trim, place: bow(trim, place, 1.9, 92), 34, signs=(1,)),)),
    144: Cut(waist(120, 114, 118), 8, leg(-4, 1.0, 0.4), 5, (ply(bib, 1.8, front, 4),),
             (buttons(*((s * x, y) for s in (-1, 1) for x, y in ((55, 88), (51, 56), (48, 24))), size=1.15),)),
    145: Cut(waist(72, 66, 70), 20, leg(-32, 0.9, 0.35), 8,
             (panel(lambda v: meet(abs(v["x"]) - 12, -10 - v["y"]), BAND, 2, front),
              seam(lambda v: v["y"] - 24 + 0.16 * abs(v["x"]), 2.5, where=rear)),
             (buttons((0, 36), (0, 18), (0, 0), size=0.85),)),
    146: Cut(waist(102, 94, 100), 10, leg(44, 1.2, 0.5), 5,
             (seam(middle, 4, BAND, front), gather(tall, belly, 3.8, 21, 76))),
    147: Cut(waist(60, 50, 54), 12, leg(26, 1.1, 0.75), 5,
             (seam(middle, 2, where=rear), gather(tall, spine, 4.0, 19, 62))),
    148: Cut(waist(92, 86, 90), 14, leg(30, 1.1, 0.5), 6, (stripes(tall, range(-78, 72, 19), 8),)),
    149: Cut(waist(108, 104, 107), 18, leg(10, 1.0, 0.45), 6, (window(keyhole, 5),),
             (bows((0, 92), scale=1.0),)),
    150: Cut(waist(80, 76, 79), 19, leg(-36, 0.88, 0.32), 9,
             (seam(below(36), 21, BAND),)),
    151: Cut(waist(122, 122, 116), 0, leg(24, 1.0, 0.5), 6, over=(crossed,)),
    152: Cut(waist(106, 100, 106), 22, leg(-26, 0.8, 0.25), 10, (panel(gusset, BAND, 3),)),
    153: Cut(waist(96, 18, 94, 128), 20, leg(-16, 0.95, 0.35), 6,
             (ply(lambda v: v["y"] + 34 - 0.55 * abs(v["x"]), 1.5, front, 3),)),
    154: Cut(waist(124, 122, 124), 44, leg(-72, 0.75, 0.25), 17,
             (stripes(lambda v: v["rise"], (11, 22, 33), 2),)),
    155: Cut(waist(80, 76, 79), 28, leg(-24, 0.95, 0.35), 13,
             (seam(forked, 9, BAND, front), seam(forked, 2, STITCH, front))),
    156: Cut(waist(112, 108, 111), 33, leg(-52, 0.8, 0.3), 12,
             (ply(fly, 1.8, front, 5), seam(lambda v: abs(v["x"]) - 62 - 0.12 * v["y"], 2, where=front))),
    157: Cut(waist(52, 48, 52), 34, leg(-6, 1.0, 0.4), 6,
             (panel(lambda v: 96 + 0.004 * (v["y"] + 10)**2 - abs(v["x"]), BAND, 4),)),
    158: Cut(waist(66, 62, 66), 31, leg(-40, 0.9, 0.3), 8,
             (seam(lambda v: abs(v["x"]) - 38 - 0.30 * (v["y"] + 60), 3, where=front),
              seam(lambda v: v["y"] - 34 + 0.004 * v["x"]**2, 3, where=lambda v: 60 - abs(v["x"]) - 400 * v["back"]),
              puff(5, bulge))),
    159: Cut(waist(42, 36, 42), 21, leg(-8, 0.95, 0.35), 5,
             (panel(lambda v: abs(v["x"] - 92 - 0.45 * v["y"]) - 13, BAND),),
             (bows((0, 26), scale=0.9, ribbons=74),)),
    160: Cut(waist(60, 30, 42), 7, leg(43, 1.0, 0.8), 5, (gather(tall, spine, 3, 16, 34),),
             (sides(lambda trim, place: frame(trim, place, 14, 14), 52),)),
    161: Cut(waist(88, 60, 76), 8, leg(20, 1.0, 0.8), 6, (window(lattice, 0, size=16),),
             over=(seam(below(22), 8, BAND), seam(below(40), 8, BAND))),
    162: Cut(waist(64, 48, 56), 9, wavy(leg(18, 1.0, 0.9), 5, 28), 24, binding=LACE, grain=13),
    163: Cut(waist(118, 112, 116), 10, leg(72, 1.15, 1.0), 5,
             (panel(lambda v: 62 + 0.42 * abs(v["x"]) - v["y"], BAND, 3, rear),)),
    164: Cut(waist(76, 58, 70), 44, leg(36, 1.1, 2.0), 5, trim=LACE, binding=STITCH),
    165: Cut(waist(48, 34, 42), 0, leg(24, 1.25, 1.8), 0),
    166: Cut(waist(122, 116, 122), 42, leg(76, 1.3, 2.2), 7, (seam(middle, 7, BAND, rear),)),
    167: Cut(waist(131, 128, 130), 17, leg(-34, 0.8, 0.28), 6,
             (panel(lambda v: -corset(v), BAND, 3, front), seam(beside(70, 0.2), 3, where=rear))),
    168: Cut(waist(94, 90, 94), 24, leg(-46, 0.85, 0.25), 5,
             (panel(lifted, BAND, 3, rear), seam(middle, 3, BAND, rear), puff(3, seat))),
    169: Cut(scalloped(waist(86, 82, 85), 11, 18), 0, wavy(leg(-16, 0.9, 0.35), 7, 40), 0, grain=12),
    170: Cut(waist(90, 84, 90), 0, leg(-20, 0.95, 0.35), 0,
             (panel(folded, BAND), ply(lambda v: -folded(v), 2.6, None, 2))),
    171: Cut(waist(74, 68, 73), 16, leg(-14, 0.95, 0.4), 7, (panel(lambda v: v["y"] - 0.72 * v["x"] + 8, BAND, 5),)),
    172: Cut(waist(76, 72, 75), 20, leg(-40, 0.9, 0.32), 7,
             (ply(lambda v: -pocket(v), 1.8, front, 3), panel(pocket, BAND, 0, front)),
             (buttons((76, 22), size=0.9),)),
    173: Cut(waist(102, 97, 101), 9, leg(-16, 0.95, 0.4), 6,
             (panel(lambda v: abs(slanted(v)) - 11, BAND, 2.5, front),),
             (buttons(*((44 + 0.5 * y, y) for y in range(78, -40, -22)), size=1.05),)),
    174: Cut(waist(126, 122, 125), 6, leg(28, 1.1, 0.45), 5, (seam(below(38), 24, BAND),), (buckle(0, 84, 19, 17),)),
    175: Cut(waist(96, 92, 95), 11, leg(4, 1.0, 0.45), 6, (),
             (frill(below(2), 21, out=1, flare=0.2, fold=3, pitch=17),)),
    176: Cut(waist(68, 60, 66), 15, leg(12, 1.05, 0.5), 5, (),
             (frill(lambda v: v["hem"] - 3, 22, keep=outside, flare=0.35, fold=3, pitch=20),)),
    177: Cut(waist(98, 92, 96), 13, leg(20, 1.1, 0.45), 5,
             tuple(seam(ray(angle), 2.4, size=PLAIN) for angle in (0.0, 0.24, 0.50, 0.80, 1.10)),
             (bows((0, 85), scale=0.8),)),
    178: Cut(waist(80, 76, 80), 25, notched(level(-62, -130), 38, 24), 9,
             (seam(lambda v: v["side"], 15, BAND, hips),)),
    179: Cut(waist(98, 90, 97), 10, leg(0, 1.0, 0.45), 6,
             (ply(lambda v: -shell(v), 2.2, None, 4), panel(lambda v: -shell(v), BAND))),
    180: Cut(waist(46, 42, 46), 17, level(-66, -128), 5,
             (seam(beside(58, 0.12), 2.5, where=front), seam(middle, 2.5, where=rear))),
    181: Cut(waist(92, 84, 88), 11, leg(8, 1.0, 0.5), 6, (window(slit, 5),),
             (bows((0, 82), scale=1.5, ribbons=60, behind=True),)),
    182: Cut(waist(88, 84, 87), 30, leg(-34, 0.88, 0.32), 9,
             (seam(beside(56, 0.10), 3, where=front),
              ply(lambda v: v["y"] - 18, 1.8, lambda v: 56 + 0.10 * v["y"] - abs(v["x"]) - 400 * v["back"], 4))),
}

SLOTS = {"briefs": range(133, 183)}


def draft(cut):
    """Sew the cloth first and pin the loose trim to the finished pattern."""
    def sew(piece, block):
        tailor(piece, block, cut)
        trim = Trim(piece, block)
        for pinned in cut.trims:
            pinned(trim)
        return trim
    return sew


def bake(room, slot, index):
    sewing.lower(room.block, index, draft(CUTS[index]))
