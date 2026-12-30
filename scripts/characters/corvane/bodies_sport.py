"""Bodies 306–321 for training and the locker room. Most of them follow men's one-pieces."""

import numpy as np

from complexion import fade

from corvane import bodies_details as d
from corvane import bodies_trims as t
from corvane.bodies_lines import armhole, brief, crew, racer, scoop, short, shoulder, vee
from corvane.bodies_plan import Body, back, classic, front, full, waist
from underwear.panels import BAND, STITCH


def raglan(v):
    """Seam from the throat to the armpit."""
    return (62 + 0.88 * (446 - v["h"]) - abs(v["mm"])) / 1.33


def fly(v):
    """Two curves that spread from the waistband to the legs like an inverted Y."""
    return abs(v["mm"]) - 7 - 0.0042 * np.clip(70 - v["h"], 0, 200)**2


def tab(v):
    """Slanted strip in front of one shoulder seam."""
    return (v["h"] - 470 + 0.47 * (v["mm"] - 104)) / 1.1


def chevron(level):
    """Measure from a line that falls from the middle to both sides."""
    return lambda v: (v["h"] - level + 0.55 * abs(v["mm"])) / 1.14


CUTS = {
    306: Body(  # henley with cap shoulders and a short placket
        shoulder(crew(20), crew(16), armhole(168), bind=13, role=BAND, edge=11),
        full(bind=11, role=BAND),
        upper=(d.placket(318, 540, 27),),
        collar=(t.buttons([(0, h) for h in (448, 412, 376, 340)], 1.1),)),
    307: Body(  # stand collar and zip down to the navel, contrast flanks
        shoulder(crew(9), crew(9), armhole(138, racer=30), bind=6, role=BAND),
        short(-118, -164, bind=8, role=BAND),
        both=(d.inset(lambda v: 88 + 0.0013 * (v["h"] - 215)**2 + waist(v) - abs(v["mm"])),),
        upper=(d.inset(lambda v: front(v, np.maximum(abs(v["mm"]) - 5, 205 - v["h"])), STITCH),
               d.seam(lambda v: front(v, np.maximum(abs(v["mm"]) - 11, 199 - v["h"])), 2)),
        collar=(t.stand(24, keep=lambda v: v["rear"] + (abs(v["mm"]) > 5) > 0.5), t.buttons([(0, 214)], 1.3))),
    308: Body(  # polo shirt with collar, placket and chest hoop
        shoulder(crew(12), crew(12), armhole(170), bind=6, edge=14, role=BAND),
        short(-132, -168, bind=13, role=BAND),
        upper=(d.placket(330, 540, 25), d.seam(lambda v: v["h"] - 286, 34, BAND), d.seam(lambda v: v["h"] - 286, 8)),
        collar=(t.collar(lambda v: 42 + 16 * np.exp(-(v["mm"] / 45)**2) * (v["back"] < 0.5), gap=2, lift=3.5, flare=0.16,
                         keep=lambda v: (v["back"] > 0.5) | (abs(v["mm"]) > 9)),
                t.buttons([(0, 440), (0, 400), (0, 358)], 1.0))),
    309: Body(  # cycling skinsuit with long legs and slanted flank stripes
        shoulder(scoop(70, 40, 58), racer(12, inner=66), armhole(126, racer=62), bind=7, role=BAND),
        short(-318, -324, bind=30, role=BAND),
        both=(d.seams(lambda v: abs(v["mm"]) - 74 - 46 * fade(190, -190, v["h"]) - waist(v), (0, 22), 9, BAND),)),
    310: Body(  # union suit: buttoned from the throat to the gusset, seat flap behind
        shoulder(crew(26), crew(20), armhole(158, low=172), bind=17, role=BAND),
        short(-232, -240, bind=28, role=BAND),
        both=(d.placket(-88, 540, 32),),
        lower=(d.seam(lambda v: back(v, np.maximum(abs(v["mm"]) - 116, abs(v["h"] + 4) - 96)), 6, BAND),),
        collar=(t.buttons([(0, h) for h in (454, 408, 362, 316, 270, 224, 178)], 1.25),),
        skirt=(t.buttons([(0, h) for h in (122, 76, 30, -16)], 1.25),
               t.buttons([(-96, 78), (0, 80), (96, 78)], 1.35, behind=True))),
    311: Body(  # wrestling singlet scooped to the breastbone with deep armholes
        shoulder(scoop(72, 178, 66), scoop(72, 222, 60), armhole(114, low=236, power=2.8), bind=10, role=BAND),
        short(-222, -226, bind=24, role=BAND),
        both=(d.inset(lambda v: 112 + 0.0006 * (v["h"] - 190)**2 + waist(v) - abs(v["mm"])),)),
    312: Body(  # rowing suit in two halves with a broad chest band
        shoulder(scoop(82, 68, 60), scoop(82, 70, 60), armhole(140), bind=6),
        short(-282, -290, bind=12),
        upper=(d.inset(lambda v: 300 - v["h"]), d.seam(lambda v: v["h"] - 273, 22, BAND)),
        lower=(d.seam(lambda v: back(v, np.hypot(0.8 * v["mm"], v["h"] + 25) - 84), 5),)),
    313: Body(  # men's undershirt with a deep V and square trunks
        shoulder(vee(88, 118, 1.35), scoop(88, 30, 50), armhole(164), bind=9),
        short(-86, -152, bind=20, role=BAND, power=0.7),
        lower=(d.part(lambda v: front(v, v["h"] - 92), d.seam(lambda v: abs(v["mm"]) - 34 - 0.10 * v["h"], 3)),
               d.seam(lambda v: v["h"] - 92, 4)),
        upper=(d.seam(lambda v: v["neck"] - 15, 2),)),
    314: Body(  # muscle shirt grown together with boxer shorts of another colour
        shoulder(crew(30), crew(24), armhole(148, low=176), bind=8),
        short(-206, -214, bind=12, role=STITCH),
        lower=(d.inset(lambda v: v["h"] - 98), d.seam(lambda v: v["h"] - 98, 30, STITCH)),
        skirt=(t.buttons([(0, 44), (0, 12)], 1.1),)),
    315: Body(  # stringer with cord straps, armholes down to the ribs
        shoulder(scoop(64, 134, 52), scoop(26, 20, 22), armhole(84, low=262, power=3.4, racer=34), bind=6, role=BAND),
        full(bind=6, role=BAND),
        upper=(d.seam(lambda v: v["h"] - 236, 3),)),
    316: Body(  # athletic shirt with a Y-front brief drawn by its seams
        shoulder(scoop(68, 78, 58), scoop(68, 40, 48), armhole(116), bind=9),
        brief(((-65, 58), (0, 112)), ((-65, 92), (0, 146)), 30, bind=12, role=BAND),
        lower=(d.seam(lambda v: v["h"] - 88, 24, BAND), d.part(lambda v: front(v, v["h"] - 76), d.seam(fly, 8, BAND),
                                                             d.seams(fly, (-9, 9), 2)))),
    317: Body(  # baseball raglan with a curved shirt tail over the brief
        shoulder(crew(22), crew(18), armhole(170), bind=12, role=BAND),
        classic(bind=5),
        upper=(d.inset(raglan), d.seam(raglan, 3)),
        lower=(d.seam(lambda v: (v["h"] - 28 - 0.0032 * v["mm"]**2) / 1.2, 9, BAND),)),
    318: Body(  # lifting suit: square bib, broad braces, belt
        shoulder(scoop(66, 176, 10), scoop(66, 150, 10), armhole(124, low=200, power=3), bind=8, role=BAND),
        short(-168, -190, bind=22, role=BAND),
        lower=(d.seam(lambda v: v["h"] - 92, 58, BAND), d.seams(lambda v: v["h"] - 92, (-20, 20), 3)),
        both=(d.seams(lambda v: abs(v["mm"]), (95,), 4),),),
    319: Body(  # fisherman's body buttoned on one shoulder
        shoulder(scoop(98, -14, 80), scoop(98, -26, 70), armhole(166), bind=10, role=BAND),
        brief(((-65, 66), (0, 116)), ((-65, 84), (0, 138)), 18, bind=10, role=BAND),
        upper=(d.part(lambda v: front(v, 74 - v["mm"]), d.seam(tab, 22, BAND)),),
        collar=(t.buttons([(100, 472), (122, 461), (144, 451)], 1.0),)),
    320: Body(  # thermal one-piece to the knee, quilted in chevrons
        shoulder(crew(12), crew(12), armhole(166), bind=15, role=BAND),
        short(-396, -396, bind=26, role=BAND),
        both=(d.seams(chevron(40), range(-60, 440, 44), 3),),
        lower=(d.seams(lambda v: v["h"] + 90 + 0 * v["mm"], (-160, -110), 3),)),
    321: Body(  # aerobic leotard with a leg cut to the waist, belt and flash
        shoulder(scoop(96, 70, 44), scoop(96, 96, 60), armhole(132), bind=8, role=BAND),
        brief(((-65, 44), (0, 62), (60, 92)), ((-65, 46), (0, 82), (60, 116)), 108, bind=7, role=BAND),
        upper=(d.seams(lambda v: (v["h"] - 300 - 0.8 * v["mm"]) / 1.28, (0, 26, 52), 13, BAND),
               d.seam(lambda v: v["h"] - 186, 30, BAND))),
}
