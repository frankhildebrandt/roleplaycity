"""Bodies 288–305 for every day. Each one takes its shape from another neckline, back or seam."""

import numpy as np

from corvane import bodies_details as d
from corvane import bodies_trims as t
from corvane.bodies_lines import armhole, brief, crew, heart, racer, scoop, short, shoulder, vee
from corvane.bodies_plan import Body, ahead, back, behind, classic, front, full, high, waist
from underwear.panels import BAND, STITCH


def princess(v):
    """Curve a seam from the armhole over the bust to the hip."""
    return abs(v["mm"]) - 62 - 0.0011 * (v["h"] - 215)**2


def wrapped(v):
    """Edge of the upper front panel, falling from the left shoulder to the right hip."""
    return (v["h"] - 262 + 1.05 * v["mm"]) / 1.45


def shaped(v):
    """Side of the firm panel, narrow at the waist and wide at the hip."""
    return abs(v["mm"]) - 58 - 0.0016 * (v["h"] - 190)**2


CUTS = {
    288: Body(  # wide-strapped tank with deep contrast bindings
        shoulder(scoop(76, 72, 58), scoop(76, 44, 52), armhole(128), bind=13, role=BAND),
        classic(bind=13, role=BAND)),
    289: Body(  # camisole on hair-thin straps, darts below a straight top
        shoulder(heart(84, 13, 95), scoop(95, 132, 30), armhole(104, power=1.7), bind=4),
        high(),
        upper=(d.part(lambda v: front(v, v["h"] - 342), d.seam(lambda v: abs(v["mm"]) - 78 + 0.10 * (v["h"] - 260), 2.5)),
               d.seam(lambda v: v["neck"] - 15, 3)),
        collar=(t.bow(0, 358, 0.8, ribbons=0),)),
    290: Body(  # racer back with contrast sides
        shoulder(scoop(64, 58, 50), racer(24), armhole(118, racer=80), bind=9, role=BAND),
        high(bind=6, role=BAND),
        upper=(d.inset(lambda v: 104 + 0.0009 * (v["h"] - 170)**2 + waist(v) - abs(v["mm"])),)),
    291: Body(  # leotard scooped to the shoulder blades, princess seams into a pointed waist
        shoulder(scoop(98, 118, 88), scoop(98, 205, 90), armhole(124), bind=5),
        high(),
        both=(d.seam(princess, 3),),
        lower=(d.seam(lambda v: (v["h"] - 62 - 0.42 * abs(v["mm"])) / 1.08, 4, BAND),)),
    292: Body(  # square neckline, yoke seam, waist seam
        shoulder(scoop(92, 96, 4), scoop(92, 96, 4), armhole(134, power=2.6), bind=16, role=BAND, edge=5),
        full(bind=8),
        upper=(d.seam(lambda v: v["h"] - 292, 3), d.part(lambda v: front(v, 214 - v["h"]), d.seams(lambda v: abs(v["mm"]), (20, 46), 3))),
        lower=(d.seam(lambda v: v["h"] - 100, 14, BAND),)),
    293: Body(  # roll neck with American armholes
        shoulder(crew(10), crew(10), armhole(112, cutaway=8, racer=22), bind=4),
        high(bind=5),
        both=(d.seam(lambda v: back(v, abs(v["mm"])), 3),),
        collar=(t.stand(40, fold=0.85),)),
    294: Body(  # crossed fronts, the upper one gathered into the hip
        shoulder(vee(86, 132, 1.5), vee(86, 60, 0.7), armhole(142), bind=8, role=BAND),
        classic(),
        both=(d.part(ahead, d.seam(wrapped, 9, BAND)),),
        upper=(d.gathers(148, 176, 330, reach=200, pitch=22, slope=0.30),)),
    295: Body(  # cardigan front, buttoned from the V down to the gusset
        shoulder(vee(74, 98, 1.4), scoop(74, 22, 40), armhole(146), bind=15, role=BAND, edge=9),
        full(bind=11, role=BAND),
        both=(d.placket(-92, 540, 24),),
        lower=(d.pocket(-78, 78, 58, 54), d.pocket(78, 78, 58, 54)),
        collar=(t.buttons([(0, h) for h in (350, 304, 258, 212, 168)], 1.15),),
        skirt=(t.buttons([(0, h) for h in (122, 76, 30, -16)], 1.15),)),
    296: Body(  # one shoulder with a broad band
        shoulder(lambda piece, x, y: np.maximum(x - 84, np.maximum(-108, 0.62 * x - 62) - y) * 0.85,
                 lambda piece, x, y: np.maximum(x - 84, np.maximum(-124, 0.66 * x - 74) - y) * 0.84,
                 armhole(146), bind=24, role=BAND, edge=7),
        high(),
        both=(d.seam(lambda v: (v["h"] - 150 - 0.62 * v["mm"]) / 1.18, 3),)),
    297: Body(  # boat neck in front, a drop-shaped opening behind
        shoulder(scoop(116, 12, 70), scoop(116, -8, 70), armhole(150), bind=6),
        classic(),
        upper=(d.window(lambda v: np.hypot(v["mm"] * (1.05 - 0.0022 * (v["h"] - 340)), 0.72 * (v["h"] - 340)) - 62
                        + 400 * (1 - v["rear"]), width=9, fine=14),),
        collar=(t.buttons([(0, 440)], 1.4, behind=True),)),
    298: Body(  # low back held by one cross band
        shoulder(scoop(100, 26, 84), scoop(88, 40, 40), armhole(121), bind=7, role=BAND),
        classic(),
        upper=(d.bridges(lambda v: np.maximum(np.hypot(np.maximum(0, abs(v["mm"]) - 20), np.maximum(0, 262 - v["h"])) - 60,
                                              202 - v["h"]) + 400 * (1 - v["rear"]),
                         [(lambda v: v["h"] - 384, 20)], bind=7),)),
    299: Body(  # shapewear: firm panels above and below a soft waist, wide straps, legs with grip bands
        shoulder(scoop(82, 92, 40), scoop(82, 78, 40), armhole(136), bind=7, edge=7),
        short(-196, -200, bind=26, role=BAND),
        both=(d.inset(lambda v: front(v, np.maximum(shaped(v), 34 - abs(v["h"] - 150)))), d.seam(lambda v: back(v, abs(v["mm"]) - 60), 4)),
        upper=(d.seam(lambda v: front(v, np.hypot(abs(v["mm"]) - 74, np.minimum(0, v["h"] - 352)) - 66), 5, BAND),),
        lower=(d.seam(lambda v: back(v, np.hypot(abs(v["mm"]) - 78, np.maximum(0, v["h"] - 4)) - 74), 4),)),
    300: Body(  # corded knit with a small round neckline and a ribbed waist
        shoulder(scoop(60, 46, 50), scoop(60, 30, 44), armhole(104, racer=20), bind=10),
        full(bind=10),
        upper=(d.seam(lambda v: v["h"] - 224, 74, BAND),)),
    301: Body(  # three fields of colour around an off-centre cross
        shoulder(crew(24), crew(24), armhole(158), bind=5),
        classic(bind=5),
        upper=(d.grid_at(34, 238), d.inset(lambda v: np.maximum(34 - v["mm"], 238 - v["h"])),
               d.inset(lambda v: np.maximum(v["mm"] - 34, 238 - v["h"]), STITCH))),
    302: Body(  # gathered along a drawstring from the neckline to the belly
        shoulder(vee(90, 104, 0.95), vee(90, 100, 0.8), armhole(122), bind=5),
        high(),
        both=(d.placket(48, 540, 12, role=STITCH), d.gathers(0, 40, 352, reach=115, pitch=26, depth=3.2)),
        skirt=(t.bow(0, 44, 1.4, ribbons=74),)),
    303: Body(  # stand collar with a keyhole below it
        shoulder(crew(9), crew(9), armhole(120, cutaway=10), bind=5),
        classic(),
        upper=(d.window(lambda v: np.hypot(v["mm"] * (1 + 0.006 * (v["h"] - 385)), 0.62 * (v["h"] - 385)) - 27
                        + behind(v), width=7, fine=11),),
        collar=(t.stand(17), t.bow(0, 442, 1.5, ribbons=80))),
    304: Body(  # straps crossed over an open back
        shoulder(scoop(78, 28, 72), scoop(82, 24, 30), armhole(110, power=2.4), bind=6),
        high(),
        upper=(d.bridges(lambda v: np.maximum(196 - v["h"], 34 - v["arm"]) + 400 * (1 - v["rear"]),
                         [(lambda v: (v["mm"] - 0.72 * (v["h"] - 330)) / 1.23, 17),
                          (lambda v: (v["mm"] + 0.72 * (v["h"] - 330)) / 1.23, 17)]),)),
    305: Body(  # ladder of five bars down the back
        shoulder(scoop(70, 34, 60), scoop(70, 18, 40), armhole(136), bind=6),
        brief(((-65, 56), (0, 92)), ((-65, 64), (0, 112)), 64),
        upper=(d.bridges(lambda v: np.maximum(abs(v["mm"]) - 46, abs(v["h"] - 305) - 118) + 400 * (1 - v["rear"]),
                         [(lambda v, h=h: v["h"] - h, 14) for h in (214, 259, 304, 349, 394)], bind=5, role=STITCH),)),
}
