"""Bodies 322–337 with loose trim, historic models and cutouts."""

import numpy as np

from corvane import bodies_details as d
from corvane import bodies_trims as t
from corvane.bodies_lines import (armhole, bare, crew, heart, nape, neckholder, scoop, short, shoulder, straight, uneven,
                                  vee)
from corvane.bodies_plan import Body, classic, front, full, high
from underwear.panels import BAND, CLOTH, LACE, STITCH


def slanted(depth, slope):
    """Neckline of a single shoulder."""
    return lambda piece, x, y: (slope * x - depth - y) / np.hypot(1, slope)


def crescent(v):
    """Half-moon at each side of the waist."""
    return np.hypot(abs(v["mm"]) - 150, 0.95 * (v["h"] - 236)) - 56


CUTS = {
    322: Body(  # step-in of the twenties: straight top, ribbon straps, dropped waist, frilled legs
        shoulder(scoop(86, 100, 5), scoop(86, 108, 5), armhole(99, power=1.4), bind=17, role=LACE, edge=4),
        short(-104, -150, bind=5),
        lower=(d.seam(lambda v: v["h"] - 66, 15, BAND),),
        skirt=(t.frill(lambda v: v["hem"] - 3, 62, flare=0.42, fold=5, pitch=38),
               t.bow(-72, 66, 2.0, ribbons=84))),
    323: Body(  # sailor collar with a knotted scarf
        shoulder(vee(74, 82, 1.2), scoop(74, 4, 40), armhole(160), bind=6, edge=13, role=BAND),
        short(-74, -146, bind=16, role=BAND, power=0.8),
        collar=(t.collar(t.sailor, lift=4.5, taper=0.05), t.bow(0, 368, 2.6, ribbons=88, depth=0.5)),
        skirt=(t.buttons([(x, h) for x in (-48, 48) for h in (84, 50, 16)], 1.1),)),
    324: Body(  # dungarees: bib, buttoned straps, crossed behind
        shoulder(scoop(56, 98, 6), scoop(66, 26, 20), armhole(92, low=196, power=3.2), bind=5),
        short(-150, -178, bind=24, role=BAND),
        upper=(d.pocket(0, 330, 92, 74, point=12),
               d.bridges(lambda v: np.maximum(218 - v["h"], 26 - v["arm"]) + 400 * (1 - v["rear"]),
                         [(lambda v: (v["mm"] - 0.62 * (v["h"] - 300)) / 1.18, 30),
                          (lambda v: (v["mm"] + 0.62 * (v["h"] - 300)) / 1.18, 30)])),
        lower=(d.seam(lambda v: v["h"] - 112, 30, BAND), d.pocket(-92, 74, 66, 84), d.pocket(92, 74, 66, 84)),
        collar=(t.buttons([(-72, 362), (72, 362)], 2.0),),
        skirt=(t.buttons([(-128, 104), (128, 104)], 1.4),)),
    325: Body(  # half-moons cut out of the waist
        shoulder(scoop(72, 50, 60), scoop(72, 84, 60), armhole(122), bind=7),
        high(bind=7),
        upper=(d.window(crescent, width=10),)),
    326: Body(  # one frilled shoulder, one short leg
        shoulder(slanted(60, 0.62), slanted(66, 0.62), armhole(150), bind=6),
        uneven(((-65, 50), (0, 82), (50, 120)), ((-65, 64), (0, 110)), 74, -190, -204, bind=9, role=BAND),
        collar=(t.frill(lambda v: v["neck"] - 4, 62, flare=0.30, fold=6, pitch=42, rows=6),)),
    327: Body(  # strapless with a turned-down cuff
        shoulder(straight(66, 6), straight(92), bare, bind=5),
        short(-60, -142, bind=7, power=0.75),
        both=(d.gathers(150, 60, 300, reach=126, pitch=32, slope=0.12, depth=2.2, mirrored=True),),
        collar=(t.collar(lambda v: 58 + 0 * v["mm"], flare=0.05, lift=6),)),
    328: Body(  # flutter sleeves and a round yoke of lace
        shoulder(crew(26), crew(22), armhole(150), bind=6),
        classic(bind=14, role=LACE),
        upper=(d.inset(lambda v: v["neck"] - 62, LACE), d.seam(lambda v: v["neck"] - 62, 4, BAND)),
        collar=(t.frill(lambda v: v["arm"] - 4, 64, keep=lambda v: v["y"] > -92, out=0.75, flare=0.35, fold=6, pitch=36),)),
    329: Body(  # peplum below a tied belt
        shoulder(vee(66, 74, 1.3), vee(66, 40, 0.8), armhole(156), bind=7),
        full(),
        lower=(d.seam(lambda v: v["h"] - 118, 24, BAND),),
        skirt=(t.frill(lambda v: v["h"] - 108, 92, flare=0.55, fold=8, pitch=62, rows=6), t.bow(0, 118, 2.3, ribbons=70))),
    330: Body(  # tennis dress: pleated skirt on the hip
        shoulder(scoop(74, 66, 14), scoop(60, 34, 24), armhole(126, racer=44), bind=12, role=BAND),
        short(-120, -158, bind=6),
        lower=(d.seam(lambda v: v["h"] - 72, 18, BAND),),
        skirt=(t.pleats(lambda v: v["h"] - 64, 158),)),
    331: Body(  # hanging cowl
        shoulder(scoop(112, 34, 90), scoop(112, 60, 60), armhole(136), bind=4),
        high(),
        upper=(d.cowl((296, 332, 366)),)),
    332: Body(  # fifties swimsuit shape: sweetheart, wide straps, buttoned front panel
        shoulder(heart(82, 26, 98), scoop(98, 104, 30), armhole(142), bind=6),
        short(-66, -140, bind=10, power=0.8),
        both=(d.seams(lambda v: front(v, abs(v["mm"]) - 0.12 * (v["h"] - 190)), (54,), 5, BAND),
              d.gathers(0, -40, 300, reach=50, pitch=20, slope=0.15, depth=2.4)),
        collar=(t.buttons([(s * (54 + 0.12 * (h - 190)), h) for s in (-1, 1) for h in (300, 262, 224, 186)], 1.1),),
        skirt=(t.buttons([(s * (54 + 0.12 * (h - 190)), h) for s in (-1, 1) for h in (110, 72)], 1.1),)),
    333: Body(  # round collar, tucked bib and bloomers
        shoulder(crew(12), crew(12), armhole(160), bind=6, edge=12, role=BAND),
        short(-186, -196, bind=16, role=BAND),
        upper=(d.part(lambda v: front(v, 276 - v["h"]), d.seams(lambda v: abs(v["mm"]), (28, 42), 2)),
               d.seam(lambda v: front(v, np.maximum(abs(v["mm"]) - 60, 256 - v["h"])), 4, BAND)),
        lower=(d.puff(), d.seam(lambda v: v["h"] - 112, 12, BAND)),
        collar=(t.collar(lambda v: 52 * np.sqrt(np.clip((abs(v["mm"]) - 3) / 22, 0.05, 1)) * (v["back"] < 0.5)
                         + 52 * (v["back"] >= 0.5), gap=2, lift=3, flare=0.12, keep=lambda v: (v["back"] > 0.5) | (abs(v["mm"]) > 3)),
                t.buttons([(0, h) for h in (396, 358, 320, 282)], 0.9))),
    334: Body(  # playsuit with drawstring, pockets and wide legs
        shoulder(vee(98, 92, 0.9), vee(98, 110, 0.8), armhole(118), bind=12, role=BAND, edge=6),
        short(-92, -150, bind=5),
        lower=(d.seam(lambda v: v["h"] - 104, 10, BAND), d.pocket(-88, 70, 62, 70, point=10),
               d.pocket(88, 70, 62, 70, point=10)),
        skirt=(t.frill(lambda v: v["hem"] - 3, 104, flare=0.24, fold=4, pitch=70, rows=6),
               t.bow(0, 104, 1.7, ribbons=92))),
    335: Body(  # dress shirt front with wing collar and bow tie
        shoulder(crew(12), crew(12), armhole(150, cutaway=6), bind=6),
        full(bind=6),
        upper=(d.inset(lambda v: front(v, np.hypot(v["mm"], np.minimum(0, v["h"] - 290)) - 66), STITCH),
               d.seam(lambda v: front(v, np.hypot(v["mm"], np.minimum(0, v["h"] - 290)) - 66), 4, BAND)),
        collar=(t.stand(20, role=CLOTH), t.bow(0, 436, 3.2, depth=0.7, ribbons=0),
                t.buttons([(0, h) for h in (386, 342, 298, 254)], 1.0))),
    336: Body(  # halter tied at the nape, bare back
        shoulder(vee(64, 122, 1.75), nape(64, 98), neckholder(64, 98, 214), bind=9, role=BAND),
        classic(),
        upper=(d.gathers(0, 236, 318, reach=88, pitch=17, slope=-0.7, depth=2.6),
               d.seam(lambda v: v["h"] - 214, 12, BAND)),
        collar=(t.tied,)),
    337: Body(  # bathing suit of the twenties: long tunic line, belt, striped hem
        shoulder(scoop(80, 88, 50), scoop(80, 70, 44), armhole(134, low=170), bind=14, role=BAND),
        short(-182, -196, bind=8, role=BAND),
        lower=(d.seam(lambda v: v["h"] - 96, 32, BAND), d.seams(lambda v: v["h"] + 62, (0, 22), 9, BAND)),
        skirt=(t.frill(lambda v: v["h"] - 76, 92, flare=0.10, fold=1.5, pitch=90, rows=5),)),
}
