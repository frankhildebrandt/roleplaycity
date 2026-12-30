"""Draft the sleeveless undershirts 190–204 for everybody, from fine rib to a laced smock."""

import numpy as np

from complexion import fade
from corvane.soft_pattern import arm, before, blend, both, front, inlay, line, neck, panel, placket, shirt
from corvane.soft_volume import Drape, crease, relief
from underwear.atelier import lacing, throat
from underwear.panels import BAND, STITCH

SIDE = (176, -146)
WAIST = 300
# The tail starts above the cut hem, so that both overlap.
TAIL = -238


def crew(x, y, depth=30, width=84):
    return neck(x, y, (0, -depth), (0.55 * width, -0.93 * depth), (0.92 * width, 0.35 * -depth), (width, 26),
                (width + 4, 60))


def broad(x, y, shoulder=158):
    """Cut the armhole at the end of the shoulder."""
    return arm(x, y, (shoulder, 60), (shoulder - 4, 0), (shoulder - 6, -80), SIDE)


def tail(piece, block, length, **folds):
    """Let the shirt fall over the hips."""
    trim = Drape(piece, block)
    trim.tail(piece.values["y"] - TAIL, length, **folds)
    return trim


def fine_rib(piece, block):
    """The classic with a deep scoop and broad straps, long enough to tuck in."""
    def draw(x, y, back):
        collar = blend(crew(x, y, 78, 82), crew(x, y, 34, 82), back)
        return collar, arm(x, y, (128, 60), (126, -20), (134, -96), SIDE), y + WAIST

    shirt(piece, block, draw, rim=(9, 9), role=BAND, side=BAND, band=0)
    return tail(piece, block, 206, ease=9)


def athletic(piece, block):
    """Deep armholes and a slim back between the shoulder blades, bound in contrast."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -112), (38, -108), (66, -50), (74, 10), (80, 60)),
                       neck(x, y, (0, -4), (40, 0), (66, 30), (80, 60)), back)
        deep = (174, -178)
        sleeve = blend(arm(x, y, (112, 60), (106, 0), (106, -80), (136, -160), deep),
                       arm(x, y, (112, 60), (102, 24), (50, -40), (62, -130), (130, -180), deep), back)
        return collar, sleeve, y + WAIST

    shirt(piece, block, draw, rim=(11, 11), role=BAND, side=BAND, band=0)
    return tail(piece, block, 158, ease=11)


def broad_vee(piece, block):
    """A V-neck between full shoulders."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -92), (0, -92), (40, -30), (74, 24), (84, 60)), crew(x, y, 14, 82), back)
        return collar, broad(x, y), y + WAIST

    shirt(piece, block, draw, rim=(13, 7), role=BAND, side=STITCH, band=0)
    v = piece.values
    piece.seam(v["neck"] - 18, 2)
    piece.seam(piece.values["y"] - 34 - piece.values["back"] * 30, 2.5)
    return tail(piece, block, 180, ease=10)


def henley(piece, block):
    """A round neck with a long button placket and a band across the hips."""
    def draw(x, y, back):
        collar = blend(crew(x, y, 20, 80), crew(x, y, 0, 80), back)
        return collar, arm(x, y, (148, 60), (140, -10), (142, -90), SIDE), y + 296

    shirt(piece, block, draw, rim=(12, 9), role=BAND, side=BAND, band=42)
    placket(piece, 0, -152, -20, 13)
    trim = Drape(piece, block)
    trim.buttons([(0, height) for height in (-40, -70, -100, -130)], 1.1)
    return trim


def boxy(piece, block):
    """A cropped shirt that hangs from the chest without touching the waist."""
    def draw(x, y, back):
        collar = blend(crew(x, y, 16, 86), crew(x, y, -8, 86), back)
        return collar, broad(x, y, 166), y + 206

    shirt(piece, block, draw, rim=(14, 8), role=BAND, side=BAND, band=0)
    piece.seam(piece.values["y"] + 160, 12, BAND)
    trim = Drape(piece, block)
    trim.tail(piece.values["y"] + 166, 96, ease=17, fold=2.5, turns=7, drop=0.004)
    return trim


def square_rib(piece, block):
    """Square necklines and raised ribs from the straps to the hem."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -52), (62, -52), (62, -52), (70, 20), (74, 60)),
                       neck(x, y, (0, -40), (62, -40), (62, -40), (70, 20), (74, 60)), back)
        sleeve = arm(x, y, (118, 60), (116, -20), (120, -100), (150, -140), SIDE)
        return collar, sleeve, y + WAIST

    shirt(piece, block, draw, rim=(6, 6), band=30)
    for middle in (0, 27, 54, 81, 108):
        v = piece.values
        piece.seam(abs(v["x"]) - middle - 0.05 * middle * fade(-250, -120, v["y"]), 6 if middle else 8, BAND)
    return None


def trawler(piece, block):
    """A standing collar over a short front opening."""
    def draw(x, y, back):
        return throat(piece) - 5, broad(x, y, 154), y + 298

    shirt(piece, block, draw, rim=(6, 8), role=BAND, side=BAND, band=34)
    placket(piece, 0, -88, 80, 9)
    line(piece, piece.values["y"] - 8 - 0.12 * abs(piece.values["x"]), 3, keep=before)
    trim = Drape(piece, block)
    trim.stand(piece.values["neck"] - 1, 40, lean=0.10)
    trim.buttons([(0, height) for height in (46, 8, -30, -68)])
    return trim


def sailor(piece, block):
    """A wide boat neck that is buttoned on one shoulder."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, 0), (70, 6), (112, 34), (122, 80)),
                       neck(x, y, (0, 26), (76, 34), (112, 50), (122, 80)), back)
        return collar, broad(x, y, 168), y + WAIST

    shirt(piece, block, draw, rim=(10, 7), role=BAND, side=BAND, band=12)
    inlay(piece, "flap", lambda v: both(v["x"] - 60, 26 - abs(v["y"] + 0.35 * (v["x"] - 140) - 18)) - front(v), fine=14)
    trim = Drape(piece, block)
    trim.buttons([(118, 24), (136, 18), (152, 12)], 1.1)
    return trim


def bib(piece, block):
    """A buttoned bib on the chest, as on old work shirts."""
    def draw(x, y, back):
        collar = blend(crew(x, y, 8, 80), crew(x, y, -12, 80), back)
        return collar, broad(x, y, 150), y + WAIST

    shirt(piece, block, draw, rim=(10, 8), role=BAND, side=STITCH, band=0)
    inlay(piece, "bib", lambda v: panel(v["x"], v["y"], (-78, 40), (78, 40), (84, -40), (74, -190), (0, -214),
                                        (-74, -190), (-84, -40)) - front(v))
    relief(piece, lambda v: 2.0 * fade(-1, 5, v["bib"]) * fade(1, 9, v["neck"]))
    trim = tail(piece, block, 138, ease=10)
    trim.buttons([(side * across, height) for side in (-1, 1)
                  for across, height in ((60, -30), (64, -82), (62, -134), (52, -180))], 1.15)
    return trim


def pocket(piece, block):
    """A breast pocket and a hem that rises at the sides."""
    def draw(x, y, back):
        collar = blend(crew(x, y, 34, 86), crew(x, y, 4, 86), back)
        return collar, broad(x, y, 152), y + 286

    shirt(piece, block, draw, rim=(12, 6), role=BAND, side=STITCH, band=0)
    inlay(piece, "pocket", lambda v: panel(v["x"], v["y"], (42, -74), (42, -74), (106, -74), (106, -74), (106, -134),
                                           (74, -148), (42, -134)) - front(v), fill=None)
    line(piece, piece.values["y"] + 80, 12, BAND, lambda v: v["pocket"] > -1)
    relief(piece, lambda v: 2.4 * fade(0, 5, v["pocket"]), lambda v: abs(v["pocket"]) < 6, 10)
    return tail(piece, block, lambda angle: 124 + 70 * np.cos(angle)**2, ease=13, fold=1.5, turns=6)


def kimono(piece, block):
    """A wrapped undershirt with a broad band along the crossed front, tied at the side."""
    def draw(x, y, back):
        opening = -panel(x, y, (-84, 300), (-84, 40), (-46, -40), (18, -136), (18, -136), (66, -40), (84, 40),
                         (84, 300))
        collar = blend(opening, crew(x, y, -4, 84), back)
        return collar, broad(x, y, 170), y + WAIST

    shirt(piece, block, draw, rim=(20, 14), role=BAND, side=BAND, band=0)
    v = piece.values
    v["wrap"] = 0.87 * (v["x"] - 18) + 0.50 * (v["y"] + 136) + front(v)
    line(piece, v["wrap"] + 9, 22, BAND, lambda v: v["y"] < -128)
    relief(piece, lambda v: 2.4 * fade(2, -3, v["wrap"]) * fade(1, 9, v["neck"]) * (v["y"] < -110))
    trim = tail(piece, block, 84, ease=12, fold=2, turns=5)
    trim.tie(112, -214, 1.9, ribbons=100, turn=0.3)
    return trim


def gym(piece, block):
    """Raglan seams, a small triangle at the neck and a dark yoke."""
    def draw(x, y, back):
        collar = blend(crew(x, y, 26, 82), crew(x, y, -4, 82), back)
        return collar, arm(x, y, (164, 60), (150, 0), (132, -70), (150, -130), SIDE), y + 298

    shirt(piece, block, draw, rim=(12, 12), role=BAND, side=BAND, band=26)
    inlay(piece, "insert", lambda v: panel(v["x"], v["y"], (-34, -26), (-34, -26), (34, -26), (34, -26), (0, -76),
                                           (0, -76)) - front(v))
    inlay(piece, "yoke", lambda v: 0.74 * (v["y"] - 6 + 0.9 * abs(v["x"])))
    return None


def blouson(piece, block):
    """Loose cloth gathers into a high ribbed waistband."""
    def draw(x, y, back):
        collar = blend(crew(x, y, 60, 96), crew(x, y, 20, 96), back)
        return collar, arm(x, y, (140, 60), (134, -30), (138, -96), SIDE), y + WAIST

    shirt(piece, block, draw, rim=(10, 10), role=BAND, side=BAND, band=0)
    for depth in (16, 32, 48, 64):
        piece.seam(piece.values["hem"] - depth, 2.8)
    piece.binding(piece.values["hem"], 78, BAND)

    def puff(v):
        swell = np.exp(-((v["y"] + 194) / 26)**2)
        return swell * (10 + 5 * crease(2 * np.pi * v["x"] / 24)) * fade(80, 92, v["hem"]) * fade(4, 26, v["edge"])

    relief(piece, puff, lambda v: (v["y"] < -150) & (v["y"] > -226), 11)
    return None


def laced(piece, block):
    """A smock with a laced slit below the round neck."""
    def draw(x, y, back):
        collar = blend(crew(x, y, 12, 92), crew(x, y, 0, 92), back)
        return collar, broad(x, y, 164), y + WAIST

    shirt(piece, block, draw, rim=(8, 8), role=STITCH, side=STITCH, band=0)
    lacing(piece, "y", "x", -142, -24, 17, piece.values["back"])
    trim = tail(piece, block, 166, ease=24, fold=3, turns=11)
    trim.tie(0, -20, 1.1, ribbons=88, depth=0.5)
    return trim


def fencing(piece, block):
    """A slanted button front from the collar to the side seam."""
    def draw(x, y, back):
        return throat(piece) - 5, arm(x, y, (150, 60), (142, -20), (144, -100), SIDE), y + 296

    shirt(piece, block, draw, rim=(6, 8), role=BAND, side=BAND, band=18)
    v = piece.values
    v["flap"] = 0.95 * (v["x"] - 58 - 0.18 * (v["y"] - 40)) + front(v)
    line(piece, v["flap"] + 9, 20, BAND, before)
    piece.seam(piece.values["flap"], 2.5)
    relief(piece, lambda v: 2.4 * fade(2, -3, v["flap"]) * fade(1, 12, v["neck"]) * fade(1, 12, v["hem"]))
    trim = Drape(piece, block)
    trim.stand(piece.values["neck"] - 1, 26, lean=-0.04)
    trim.buttons([(58 + 0.18 * (height - 40) - 9, height) for height in (24, -36, -96, -156, -216, -268)], 1.1)
    return trim


SHIRTS = {
    190: fine_rib, 191: athletic, 192: broad_vee, 193: henley, 194: boxy, 195: square_rib, 196: trawler,
    197: sailor, 198: bib, 199: pocket, 200: kimono, 201: gym, 202: blouson, 203: laced, 204: fencing,
}
