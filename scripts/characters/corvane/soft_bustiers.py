"""Draft the bustiers 175–183, longer tops whose panels, plackets and folds shape the front."""

import numpy as np

from complexion import fade
from corvane.soft_pattern import (FAR, arm, before, blend, both, cloth, either, front, line, neck, panel, placket,
                                  shirt, strap, straps)
from corvane.soft_volume import Drape, crease, relief
from underwear.panels import BAND, STITCH

SIDE = (176, -140)


def square(piece, block):
    """Broad straps and a square neckline on both sides, with leaning seams."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -64), (76, -64), (76, -64), (82, 0), (84, 40)),
                       neck(x, y, (0, -84), (76, -84), (76, -84), (82, 0), (84, 40)), back)
        sleeve = arm(x, y, (130, 40), (132, -56), (138, -112), SIDE)
        return collar, sleeve, y + 284

    shirt(piece, block, draw, rim=(12, 6), role=BAND, band=16)
    for start, slope in ((62, 0.20), (112, 0.10)):
        line(piece, abs(piece.values["x"]) - start - slope * (piece.values["y"] + 200))
    return None


def buttoned(piece, block):
    """A cardigan front with a full row of buttons."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -122), (0, -122), (48, -62), (80, 0), (86, 40)),
                       neck(x, y, (0, -40), (44, -36), (78, 0), (86, 40)), back)
        sleeve = arm(x, y, (142, 40), (138, -30), (146, -104), SIDE)
        return collar, sleeve, y + 268

    shirt(piece, block, draw, rim=(15, 8), role=BAND, side=BAND, band=20)
    placket(piece, 0, -262, -122, 11)
    trim = Drape(piece, block)
    trim.buttons([(0, height) for height in (-136, -164, -192, -220, -248)], 1.05)
    return trim


def sweetheart(piece, block):
    """A heart-shaped top edge with straps set far out and gathers between both halves."""
    def draw(x, y, back):
        heart = neck(x, y, (0, -122), (0, -122), (18, -78), (62, -56), (106, -66), (124, -60), (200, -60))
        side = arm(x, y, (134, 40), (134, -56), (146, -106), SIDE)
        ahead = either(both(heart, side), straps(x, y, 14, (122, -76), (118, 0), (112, 130)))
        rear = either(neck(x, y, (0, -128), (200, -128)), straps(x, y, 14, (88, -140), (102, 0), (112, 130)))
        return blend(ahead, rear, back), y + 250

    cloth(piece, block, draw, rim=7, role=BAND, band=10, fine=13)
    line(piece, piece.values["y"] + 196 - 14 * np.exp(-(piece.values["x"] / 40)**2), 3, keep=before)

    def gathers(v):
        narrow = fade(38, 4, abs(v["x"])) * fade(-194, -180, v["y"]) * fade(1, 12, v["edge"]) * (1 - v["back"])
        return 6 * narrow * crease(2 * np.pi * v["y"] / 23 + 0.03 * v["x"])

    relief(piece, gathers, lambda v: (abs(v["x"]) < 40) & (v["y"] > -196) & (v["back"] < 0.3), 11)
    return None


def smock(piece, block):
    """Rows of smocking from the frilled top edge to the hem."""
    def draw(x, y, back):
        top = blend(neck(x, y, (0, -74), (110, -70), (150, -100), (200, -150)), neck(x, y, (0, -112), (200, -112)),
                    back)
        ribbons = straps(x, y, 24, (106, -140), (106, 0), (106, 130))
        return either(both(top, arm(x, y, (150, -60), (156, -110), SIDE)), ribbons), y + 262

    cloth(piece, block, draw, rim=4, band=0)
    for level in range(-106, -256, -36):
        piece.seam(piece.values["y"] - level, 2.5)

    def puffs(v):
        row = abs(np.sin(np.pi * (v["y"] + 106) / 36))
        pleats = 0.45 + 0.55 * crease(2 * np.pi * v["x"] / 32)
        return 3.8 * row**0.7 * pleats * fade(1, 9, both(v["edge"], v["hem"])) * fade(-104, -110, v["y"])

    relief(piece, puffs, lambda v: (v["y"] < -84) & (v["y"] > -262) & (v["back"] < 0.55), 16)
    trim = Drape(piece, block)
    v = piece.values
    trim.flounce(both(v["edge"], FAR + v["y"]) - 3, 22, keep=v["y"] < -72, out=1, flare=0.35, fold=3, pitch=30,
                 rows=3, step=0.0085)
    trim.flounce(v["hem"] - 3, 24, flare=0.3, fold=3, pitch=30, rows=3, step=0.0085)
    return trim


def flutter(piece, block):
    """Wide wing sleeves fall from the armholes of a deep scoop."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -108), (44, -104), (78, -52), (90, 0), (92, 40)),
                       neck(x, y, (0, -60), (50, -56), (84, 0), (92, 40)), back)
        sleeve = arm(x, y, (134, 40), (136, -30), (146, -100), SIDE)
        return collar, sleeve, y + 246

    shirt(piece, block, draw, rim=(8, 5), role=BAND, band=34)
    piece.seam(piece.values["hem"] - 46, 3)
    trim = Drape(piece, block)
    v = piece.values
    trim.flounce(v["arm"] - 4, 62, keep=v["y"] > -98, out=0.75, flare=0.35, fold=6, pitch=38, rows=6, taper=0.09)
    return trim


def barred(piece, block):
    """Closed up to the collarbones, with two bars and a bow across the open back."""
    def draw(x, y, back):
        collar = neck(x, y, (0, 14), (56, 20), (92, 42), (102, 70))
        sleeve = arm(x, y, (142, 60), (138, -20), (148, -100), SIDE)
        gap = -panel(x, y, (0, 300), (-86, 300), (-86, 40), (-94, -60), (-88, -190), (0, -206), (88, -190), (94, -60),
                     (86, 40), (86, 300))
        bars = either(*(8 - abs(y - level + 0.0006 * x**2) for level in (-34, -100)))
        rear = both(either(gap, bars), sleeve)
        return blend(both(collar, sleeve), rear, back), y + 252

    cloth(piece, block, draw, rim=7, role=BAND, band=14)
    line(piece, piece.values["y"] + 60 + 0.25 * abs(piece.values["x"]), 3, keep=before)
    trim = Drape(piece, block)
    trim.tie(0, -34, 1.9, rear=1, ribbons=110)
    return trim


def waistcoat(piece, block):
    """A waistcoat front with two points below a deep neckline."""
    def draw(x, y, back):
        collar = blend(neck(x, y, (0, -168), (0, -168), (52, -70), (84, 0), (88, 40)),
                       neck(x, y, (0, -30), (46, -28), (80, 0), (88, 40)), back)
        sleeve = arm(x, y, (138, 40), (126, -40), (138, -110), SIDE)
        points = np.interp(abs(x), [0, 44, 120, 200], [-252, -300, -250, -246])
        return collar, sleeve, y - blend(points, np.full(len(x), -246.0), back)

    shirt(piece, block, draw, rim=(6, 6), band=5, lower=STITCH)
    v = piece.values
    line(piece, abs(v["x"]) - 74 - 0.12 * (v["y"] + 200), keep=lambda v: v["y"] < -110)
    line(piece, piece.values["x"], 3, keep=before)
    v = piece.values
    v["lapel"] = v["neck"] - 28 * fade(-168, -120, v["y"]) * fade(40, -10, v["y"]) + front(v)
    piece.cut(v["lapel"], BAND)
    piece.seam(piece.values["lapel"], 2.5)
    relief(piece, lambda v: 2.0 * fade(1, -3, v["lapel"]) * fade(1, 5, v["neck"]))
    trim = Drape(piece, block)
    trim.buttons([(7, height) for height in (-182, -209, -236)], 1.1)
    return trim


def colour_block(piece, block):
    """A slanted top edge with one broad and one slim strap over a contrasting half."""
    def draw(x, y, back):
        line = -panel(x, y, (-400, 300), (-400, -106), (-140, -108), (60, -52), (76, 10), (80, 300))
        sleeve = both(arm(np.maximum(x, 0), y, (146, 40), (142, -40), (148, -104), SIDE),
                      arm(np.minimum(x, 0), y, (140, 40), (140, -60), (152, -110), SIDE))
        edge = either(both(line, sleeve), strap(x, y, 12, (-98, -110), (-98, 0), (-98, 130)))
        return edge, y + 276

    cloth(piece, block, draw, rim=5, band=10, fine=11)
    v = piece.values
    v["half"] = v["x"] + 0.55 * (v["y"] + 170)
    piece.seam(v["half"], 3)
    piece.cut(piece.values["half"], BAND)
    piece.seam(piece.values["x"] - 96 - 0.12 * (piece.values["y"] + 200), 3)
    return None


def cowl(piece, block):
    """Soft folds fall from the shoulders into a draped neckline."""
    def draw(x, y, back):
        ahead = both(neck(x, y, (0, -98), (40, -92), (92, -44), (108, 20), (108, 60)),
                     arm(x, y, (122, 60), (124, 0), (142, -90), SIDE))
        rear = either(neck(x, y, (0, -178), (70, -172), (150, -138), (200, -130)),
                      straps(x, y, 14, (110, -160), (115, 0), (115, 130)))
        return blend(ahead, rear, back), y + 272

    cloth(piece, block, draw, rim=3, band=6, fine=14)
    def folds(v):
        depth = v["edge"] - 0.10 * v["y"] - 10
        hang = fade(130, 20, abs(v["x"])) * (1 - v["back"]) * fade(100, 20, v["edge"]) * fade(0, 5, v["edge"])
        return hang * (5 + 9 * crease(2 * np.pi * depth / 27)) * fade(-230, -190, v["y"])

    relief(piece, folds, lambda v: (abs(v["x"]) < 132) & (v["y"] > -212) & (v["back"] < 0.3), 11)
    return None


BUSTIERS = {
    175: square, 176: buttoned, 177: sweetheart, 178: smock, 179: flutter,
    180: barred, 181: waistcoat, 182: colour_block, 183: cowl,
}
