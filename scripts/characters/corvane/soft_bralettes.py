"""Draft the bralettes 163–174. Each one has its own way from the cups to the shoulders and across the back."""

import numpy as np

from complexion import fade
from corvane.soft_pattern import (arm, before, blend, both, cloth, either, front, line, nape, neck, panel, shirt,
                                  strap, straps)
from corvane.soft_volume import Drape, crease, relief, wander
from underwear.atelier import throat
from underwear.panels import BAND, CLOTH, LACE
from underwear.ties import bow

SIDE = (176, -140)


def ribbon(y, level, width):
    """Lay an elastic around the chest."""
    return width / 2 - abs(y - level)


def triangle(piece, block):
    """Two separate triangles on a cord, tied at the nape and behind the back."""
    def draw(x, y, back):
        cups = panel(abs(x), y, (14, -206), (148, -206), (150, -196), (112, -128), (76, -44), (68, -44), (40, -120),
                     (12, -196))
        cord = either(straps(x, y, 12, (72, -52), (80, 0), (82, 130)), ribbon(y, -203, 13))
        rear = either(nape(x, y, 76, 88), ribbon(y, -203, 13))
        return blend(either(cups, cord), rear, back), y + 230

    cloth(piece, block, draw, rim=6, fine=11)
    line(piece, abs(piece.values["x"]) - 74, keep=lambda v: before(v) & (v["y"] < -62))
    trim = Drape(piece, block)
    bow(trim, scale=1.1, ribbons=80)
    trim.tie(0, -203, 1.5, rear=1, ribbons=85, lift=5)
    return trim


def stem(piece, block):
    """A plunging front on a wide lace band, held by a single stem between the shoulder blades."""
    def draw(x, y, back):
        cups = both(neck(x, y, (0, -158), (0, -158), (44, -112), (84, -40), (92, -20)),
                    arm(x, y, (106, -20), (110, -50), (128, -110), SIDE))
        ahead = either(cups, straps(x, y, 13, (99, -44), (99, 0), (99, 130)))
        rear = either(neck(x, y, (0, -160), (90, -160), (200, -150)), strap(x, y, 20, (0, -170), (0, 8)),
                      straps(x, y, 13, (0, 2), (44, 26), (99, 70), (99, 130)))
        return blend(ahead, rear, back), y + 236 - 5 * abs(np.cos(x * np.pi / 26))

    cloth(piece, block, draw, rim=7, band=40, lower=LACE, fine=14, wave=12)
    trim = Drape(piece, block)
    trim.tie(0, -158, 1.1, ribbons=0)
    return trim


def surplice(piece, block):
    """One half laps over the other and is tied on the hip side of a wide sash."""
    def draw(x, y, back):
        over = neck(x, y, (0, -146), (0, -146), (60, -66), (86, 0), (88, 40))
        ahead = both(over, arm(x, y, (134, 40), (134, -30), (146, -100), SIDE))
        rear = both(neck(x, y, (0, -70), (50, -66), (86, 0), (88, 40)),
                    arm(x, y, (134, 40), (134, -30), (146, -100), SIDE))
        return blend(ahead, rear, back), y + 262

    cloth(piece, block, draw, rim=9, role=BAND, band=0)
    piece.seam(piece.values["y"] + 208, 3)
    piece.cut(piece.values["y"] + 208, BAND)
    v = piece.values
    v["lap"] = 0.80 * v["x"] + 0.60 * (v["y"] + 146) + front(v)
    line(piece, v["lap"], 10, BAND, lambda v: v["y"] < -140)
    relief(piece, lambda v: 2.2 * fade(4, -3, v["lap"]) * fade(0, 14, v["edge"]) * fade(-212, -200, v["y"])
           * (v["y"] < -120))
    trim = Drape(piece, block)
    trim.tie(104, -236, 2.0, ribbons=90)
    return trim


def shell(piece, block):
    """A round soft top with a deep U behind and scalloped edges."""
    def draw(x, y, back):
        wave = 7 * abs(np.sin(x * np.pi / 28))
        collar = blend(neck(x, y, (0, -96), (52, -94), (80, -56), (84, 0), (84, 40)),
                       neck(x, y, (0, -172), (46, -168), (78, -110), (84, 0), (84, 40)), back)
        sleeve = arm(x, y, (126, 40), (128, -40), (140, -104), SIDE)
        return collar, sleeve, y + 226 - wave

    shirt(piece, block, draw, rim=(13, 6), role=LACE, band=22, lower=LACE, wave=9)
    line(piece, piece.values["x"], 3, keep=before)
    line(piece, abs(piece.values["x"]) - 92 - 0.32 * (piece.values["y"] + 200), keep=before)
    return None


def teardrop(piece, block):
    """High at the throat with a drop below the collar, narrow between the shoulder blades."""
    def draw(x, y, back):
        collar = throat(piece) - 12
        drop = -panel(x, y, (0, 14), (0, 14), (18, -44), (30, -84), (0, -108), (-30, -84), (-18, -44))
        sleeve = blend(arm(x, y, (96, 60), (96, 0), (112, -66), (150, -128), SIDE),
                       arm(x, y, (96, 60), (56, 10), (38, -50), (66, -124), SIDE), back)
        ahead = blend(drop, np.full(len(x), 90.0), back)
        return both(collar, ahead), sleeve, y + 230

    shirt(piece, block, draw, rim=(9, 6), role=BAND, band=26, fine=11)
    trim = Drape(piece, block)
    trim.button(0, 24, 1.1)
    return trim


def mock(piece, block):
    """A standing collar over bare shoulders and a closed back."""
    def draw(x, y, back):
        sleeve = arm(x, y, (84, 80), (82, 40), (96, -30), (138, -112), SIDE)
        return throat(piece) - 5, sleeve, y + 248 - 0.10 * abs(x)

    shirt(piece, block, draw, rim=(5, 9), role=BAND, side=BAND, band=14)
    line(piece, piece.values["y"] + 60 - 0.42 * abs(piece.values["x"]), 3)
    trim = Drape(piece, block)
    trim.stand(piece.values["neck"] - 1, 34, lean=-0.06, role=CLOTH)
    return trim


def knot(piece, block):
    """Both halves meet in a knot over a small window."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -128), (8, -126), (50, -84), (82, -30), (88, 40)),
                       neck(x, y, (0, -96), (60, -92), (86, -40), (88, 40)), back)
        sleeve = arm(x, y, (116, 40), (118, -40), (136, -106), SIDE)
        hole = -panel(x, y, (0, -168), (0, -168), (44, -214), (0, -216), (-44, -214)) + 300 * back
        return both(collar, hole), sleeve, y + 240

    shirt(piece, block, draw, band=18, rim=(6, 6))
    around = lambda v: both(v["y"] + 215, 95 - abs(v["x"]), 40 - 200 * v["back"]) > 0

    def folds(v):
        gap = np.hypot(v["x"], v["y"] + 148)
        angle = np.arctan2(v["y"] + 148, abs(v["x"]) + 6)
        rays = 5 * crease(11 * angle) * fade(8, 34, gap) * fade(96, 44, gap)
        ball = 13 * np.sqrt(np.clip(1 - (v["x"] / 15)**2 - ((v["y"] + 148) / 21)**2, 0, 1))
        return either(rays * fade(1, 16, v["edge"]), ball) * (1 - v["back"])

    relief(piece, folds, around, 11)
    return None


def crossing(piece, block):
    """A straight top edge in front, two ribbons that cross over an open back."""
    def draw(x, y, back):
        ahead = either(both(neck(x, y, (0, -72), (70, -70), (104, -62), (200, -62)),
                            arm(x, y, (112, 40), (114, -60), (136, -110), SIDE)),
                       straps(x, y, 17, (104, -70), (104, 0), (104, 130)))
        lines = either(*(strap(side * x, y, 17, (104, 130), (104, 74), (40, -20), (-70, -140), (-104, -200))
                         for side in (-1, 1)))
        rear = either(neck(x, y, (0, -186), (80, -182), (200, -140)), lines)
        return blend(ahead, rear, back), y + 226

    cloth(piece, block, draw, rim=9, role=BAND, band=20, fine=16)
    for level in (-108, -142):
        line(piece, piece.values["y"] - level - 10 * np.cos(piece.values["x"] / 34), keep=before)
    return None


def single(piece, block):
    """A broad gathered shoulder on one side, bare on the other."""
    def draw(x, y, back):
        ahead = -panel(x, y, (-400, 300), (-400, -128), (-150, -128), (-40, -92), (50, -34), (74, 30), (76, 300))
        rear = -panel(x, y, (-400, 300), (-400, -128), (-150, -132), (-30, -104), (52, -30), (74, 30), (76, 300))
        sleeve = arm(np.maximum(x, 0), y, (150, 40), (148, -30), (152, -100), SIDE)
        sleeve = both(sleeve, arm(np.minimum(x, 0), y, (176, 0), (176, -90), SIDE))
        return blend(ahead, rear, back), sleeve, y + 232 + 0.08 * x

    shirt(piece, block, draw, rim=(7, 7), band=24)
    piece.values["ray"] = np.arctan2(piece.values["x"] + 40, piece.values["y"] + 330)
    relief(piece, lambda v: 5 * crease(64 * v["ray"]) * fade(2, 18, v["edge"]) * fade(-150, -60, v["y"])
           * fade(20, 60, v["x"]),
           lambda v: both(v["y"] + 150, v["x"] - 20) > 0, 11)
    return None


def drawstring(piece, block):
    """A cord gathers the centre of the front and ends in a bow."""
    def draw(x, y, back):
        ahead = either(both(neck(x, y, (0, -118), (26, -104), (72, -76), (94, -60), (200, -50)),
                            arm(x, y, (106, 40), (108, -60), (132, -112), SIDE)),
                       straps(x, y, 12, (99, -66), (98, 0), (98, 130)))
        rear = either(neck(x, y, (0, -150), (90, -140), (200, -130)), straps(x, y, 12, (98, -150), (98, 0), (98, 130)))
        return blend(ahead, rear, back), y + 222 - 16 * np.exp(-(x / 26)**2) * (1 - back)

    cloth(piece, block, draw, rim=6, band=8, fine=13)

    def ruche(v):
        depth = fade(100, 8, abs(v["x"])) * (1 - v["back"]) * fade(1, 14, both(v["edge"], v["hem"]))
        return 7 * depth * crease(2 * np.pi * (v["y"] + 0.15 * abs(v["x"])) / 24 + wander(v, 0.6)) \
            * (1 - 0.8 * np.exp(-(v["x"] / 5)**2))

    relief(piece, ruche, lambda v: (abs(v["x"]) < 90) & (v["back"] < 0.3), 12)
    trim = Drape(piece, block)
    trim.tie(0, -124, 1.6, ribbons=95, lift=5)
    return trim


def butterfly(piece, block):
    """Wings that narrow to a slim bridge in the middle of the back."""
    def draw(x, y, back):
        ahead = neck(x, y, (0, -112), (0, -112), (56, -68), (88, -14), (92, 40))
        over = neck(x, y, (0, -84), (10, -82), (52, -34), (88, 20), (92, 40))
        under = -panel(x, y, (0, -108), (14, -114), (74, -192), (0, -198), (-74, -192), (-14, -114))
        sleeve = blend(arm(x, y, (120, 40), (122, -40), (138, -108), SIDE),
                       arm(x, y, (120, 40), (86, -20), (66, -84), (110, -136), SIDE), back)
        return blend(ahead, both(over, under), back), sleeve, y + 232

    shirt(piece, block, draw, rim=(8, 8), role=BAND, side=BAND, band=22, fine=14)
    line(piece, piece.values["y"] + 176 - 0.0035 * (abs(piece.values["x"]) - 74)**2, 3, keep=before)
    return None


def shoulder_bows(piece, block):
    """A square front that is tied on top of both shoulders."""
    def draw(x, y, back):
        ahead = both(neck(x, y, (0, -76), (74, -76), (74, -76), (92, 30), (104, 72), (106, 130)),
                     arm(x, y, (118, 130), (120, 72), (132, 20), (138, -60), (146, -110), SIDE))
        rear = both(neck(x, y, (0, -96), (78, -96), (78, -96), (92, 30), (104, 72), (106, 130)),
                    arm(x, y, (118, 130), (120, 72), (132, 20), (138, -60), (146, -110), SIDE))
        return blend(ahead, rear, back), y + 244 + 14 * fade(40, 0, abs(x)) * (1 - back)

    cloth(piece, block, draw, rim=7, band=6)
    piece.seam(piece.values["y"] + 196, 11, BAND)
    relief(piece, lambda v: 4 * crease(2 * np.pi * v["x"] / 25) * fade(-190, -178, v["y"]) * fade(-120, -170, v["y"])
           * fade(3, 16, v["edge"]), lambda v: (v["y"] < -118) & (v["y"] > -196) & (v["back"] < 0.4), 11)
    trim = Drape(piece, block)
    for side in (-1, 1):
        trim.tie(side * 112, 50, 1.6, ribbons=62)
    return trim


BRALETTES = {
    163: triangle, 164: stem, 165: surplice, 166: shell, 167: teardrop, 168: mock,
    169: knot, 170: crossing, 171: single, 172: drawstring, 173: butterfly, 174: shoulder_bows,
}
