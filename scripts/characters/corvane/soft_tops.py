"""Draft the light tops 205–212 on slim straps, cords and halters."""

import numpy as np

from complexion import fade
from corvane.soft_pattern import (arm, before, blend, both, cloth, either, front, inlay, line, nape, neck, panel,
                                  shirt, strap, straps)
from corvane.soft_volume import Drape, crease, relief
from underwear.atelier import throat
from underwear.panels import BAND, LACE
from underwear.ties import bow

SIDE = (176, -140)


def slip_top(piece, block):
    """A long V-neck slip top with lace along the neckline and the side slits."""
    def draw(x, y, back):
        vee = both(neck(x, y, (0, -138), (0, -138), (52, -86), (98, -46), (200, -40)),
                   arm(x, y, (108, 40), (110, -56), (134, -112), SIDE))
        ahead = either(vee, straps(x, y, 11, (101, -52), (100, 0), (100, 130)))
        rear = either(neck(x, y, (0, -148), (200, -136)), straps(x, y, 11, (100, -150), (100, 0), (100, 130)))
        return blend(ahead, rear, back), y + 300

    cloth(piece, block, draw, rim=6, band=0, fine=11)
    v = piece.values
    v["neck"] = neck(v["x"], v["y"], (0, -138), (0, -138), (52, -86), (98, -46), (200, -40)) + front(v)
    piece.binding(v["neck"], 30, LACE)
    trim = Drape(piece, block)
    trim.tail(piece.values["y"] + 236, lambda angle: 162 - 40 * np.exp(-((abs(angle) - 1.55) / 0.16)**2), ease=16,
              fold=2,
              turns=7, edge=LACE, hem=0.2)
    return trim


def peplum(piece, block):
    """A fitted camisole with a swinging peplum from the waist."""
    def draw(x, y, back):
        body = both(neck(x, y, (0, -66), (90, -62), (200, -56)), arm(x, y, (124, 40), (126, -60), (142, -110), SIDE))
        ribbons = straps(x, y, 16, (112, -76), (110, 0), (110, 130))
        rear = either(neck(x, y, (0, -120), (200, -120)), straps(x, y, 16, (100, -130), (108, 0), (110, 130)))
        return blend(either(body, ribbons), rear, back), y + 268

    cloth(piece, block, draw, rim=9, role=BAND, band=18)
    line(piece, abs(piece.values["x"]) - 70 - 0.22 * (piece.values["y"] + 200))
    trim = Drape(piece, block)
    trim.flounce(piece.values["hem"] - 6, 100, flare=0.52, fold=9, pitch=58, rows=8, step=0.007)
    return trim


def empire(piece, block):
    """A short gathered bodice and a loose skirt that starts below the chest."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -104), (58, -100), (84, -60), (94, 0), (96, 40)),
                       neck(x, y, (0, -84), (60, -80), (88, -20), (96, 40)), back)
        sleeve = arm(x, y, (124, 40), (126, -50), (140, -108), SIDE)
        return collar, sleeve, y + 290

    shirt(piece, block, draw, rim=(6, 6), band=0)
    v = piece.values
    piece.seam(v["y"] + 184, 16, BAND)
    relief(piece, lambda v: 3 * crease(2 * np.pi * v["x"] / 34) * fade(-174, -150, v["y"]) * fade(3, 20, v["edge"])
           * (1 - v["back"]), lambda v: (v["y"] > -170) & (v["back"] < 0.3), 15)
    trim = Drape(piece, block)
    trim.tail(piece.values["y"] + 192, 196, ease=34, fold=9, turns=15, step=0.014, drop=0.0)
    trim.tie(0, -184, 1.8, ribbons=78, lift=7)
    return trim


def halter(piece, block):
    """Folds rise from the waist into a neckband, the back stays open."""
    def draw(x, y, back):
        ahead = both(throat(piece) - 10, arm(x, y, (104, 90), (96, 40), (106, -40), (142, -112), SIDE))
        rear = either(neck(x, y, (0, -210), (90, -196), (150, -150), (200, -140)), nape(x, y, 78, 102))
        return blend(ahead, rear, back), y + 290

    cloth(piece, block, draw, rim=12, role=BAND, band=12)
    v = piece.values
    v["ray"] = np.arctan2(v["x"], 130 - v["y"])
    relief(piece, lambda v: 6 * crease(2 * np.pi * v["ray"] / 0.17) * fade(14, 34, v["edge"])
           * fade(-200, -120, v["y"]) * fade(-15, -75, v["y"])
           * (1 - v["back"]), lambda v: (v["y"] > -170) & (v["back"] < 0.3), 11)
    trim = Drape(piece, block)
    bow(trim, scale=1.8, ribbons=130)
    return trim


def doubled(piece, block):
    """Two slim straps spread over each shoulder."""
    def draw(x, y, back):
        body = both(neck(x, y, (0, -92), (50, -90), (84, -68), (200, -60)),
                    arm(x, y, (146, 40), (136, -60), (146, -112), SIDE))
        pair = either(straps(x, y, 12, (92, -78), (84, 0), (82, 130)),
                      straps(x, y, 12, (124, -76), (128, 0), (130, 130)))
        rear = either(neck(x, y, (0, -156), (60, -150), (200, -122)),
                      straps(x, y, 12, (36, -160), (74, -40), (82, 40), (82, 130)),
                      straps(x, y, 12, (124, -140), (128, 0), (130, 130)))
        return blend(either(body, pair), rear, back), y + 274 + 0.0011 * x**2 * (1 - back)

    cloth(piece, block, draw, rim=6, role=BAND, band=8, fine=16)
    line(piece, piece.values["y"] + 186 + 0.0008 * piece.values["x"]**2, 4, BAND, before)
    return None


def slanted(piece, block):
    """One cord crosses the back diagonally, neckline and hem lean the other way."""
    def draw(x, y, back):
        ahead = both(-panel(x, y, (-400, 300), (-400, -132), (-150, -130), (70, -58), (120, -48), (400, -40),
                            (400, 300)),
                     arm(np.maximum(x, 0), y, (122, 40), (122, -60), (144, -112), SIDE))
        cord = strap(x, y, 12, (108, -60), (106, 0), (106, 130))
        rear = either(neck(x, y, (0, -134), (200, -134)), strap(x, y, 12, (106, 130), (106, 60), (40, -20),
                                                                (-90, -150)))
        return blend(either(ahead, cord), rear, back), y + 262 + 0.24 * x

    cloth(piece, block, draw, rim=8, role=BAND, band=16, fine=11)
    for gap in (34, 48):
        line(piece, piece.values["edge"] - gap, 3, keep=lambda v: before(v) & (v["x"] < 50))
    return None


def apron(piece, block):
    """A square bib on neck cords, bare behind apart from two ties."""
    def draw(x, y, back):
        front_panel = both(neck(x, y, (0, -36), (54, -36), (54, -36), (400, -34)),
                           arm(x, y, (58, -20), (62, -60), (96, -120), (150, -190), (178, -200)))
        cords = straps(x, y, 12, (52, -42), (76, 10), (82, 130))
        rear = either(nape(x, y, 76, 88), 9 - abs(y + 206),
                      both(0.86 * (abs(x) - 118 - 0.6 * (y + 200)), -197 - y))
        return blend(either(front_panel, cords), rear, back), y + 288

    cloth(piece, block, draw, rim=7, role=BAND, band=12, fine=11)
    inlay(piece, "pouch", lambda v: panel(v["x"], v["y"], (-52, -196), (-52, -196), (52, -196), (52, -196), (46, -262),
                                          (-46, -262)) - front(v), fill=None, fine=16)
    line(piece, piece.values["y"] + 204, 13, BAND, lambda v: v["pouch"] > -1)
    trim = Drape(piece, block)
    trim.tie(0, -206, 1.9, rear=1, ribbons=100, lift=4)
    bow(trim, scale=1.2)
    return trim


def fluted(piece, block):
    """A cropped ribbed tank whose edges end in small waves."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -56), (50, -52), (84, -10), (90, 60)),
                       neck(x, y, (0, -30), (50, -28), (84, 10), (90, 60)), back)
        sleeve = arm(x, y, (128, 60), (120, -20), (126, -100), (150, -140), SIDE)
        return collar, sleeve, y + 236

    shirt(piece, block, draw, rim=(0, 0), band=0)
    trim = Drape(piece, block)
    v = piece.values
    for key, length in (("neck", 11), ("arm", 11), ("hem", 20)):
        trim.flounce(v[key] - 3, length, out=float(key != "hem"), flare=0.8, fold=0.28 * length, pitch=20, rows=3,
                     step=0.0045)
    return trim


TOPS = {205: slip_top, 206: peplum, 207: empire, 208: halter, 209: doubled, 210: slanted, 211: apron, 212: fluted}
