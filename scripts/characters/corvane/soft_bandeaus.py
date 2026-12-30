"""Draft the bandeaus 184–189, which stay up without shoulder straps."""

import numpy as np

from complexion import fade
from corvane.soft_pattern import before, blend, both, cloth, either, line, nape, neck, panel, placket, straps
from corvane.soft_volume import Drape, crease, relief, wander
from underwear.panels import BAND, STITCH
from underwear.ties import tie


def tube(x, y, back, level=-78, rear=-112, dip=0):
    """Free the shoulders above a line below both arms."""
    ahead = neck(x, y, (0, level - dip), (40, level - 0.3 * dip), (86, level + 4), (134, -104), (168, -142),
                 (200, -150))
    behind = neck(x, y, (0, rear), (90, rear), (150, -132), (200, -150))
    return blend(ahead, behind, back)


def twist(piece, block):
    """Both halves turn once around each other in the centre."""
    def draw(x, y, back):
        waisted = 26 * np.exp(-(x / 26)**2) * (1 - back)
        return tube(x, y, back, -76) - waisted, y + 206 - waisted

    cloth(piece, block, draw, rim=5, band=5, lower=STITCH, fine=14)
    def turned(v):
        height = v["y"] + 141
        spread = np.arctan2(height, abs(v["x"]) + 4)
        rays = 6 * crease(9 * spread) * fade(110, 24, abs(v["x"])) * fade(6, 22, abs(v["x"]))
        roll = np.clip(1 - ((height - 0.9 * v["x"]) / 24)**2, 0, 1) * np.clip(1 - (v["x"] / 24)**2, 0, 1)
        return either(rays, 13 * np.sqrt(roll)) * fade(1, 12, both(v["edge"], v["hem"])) * (1 - v["back"])

    relief(piece, turned, lambda v: (abs(v["x"]) < 112) & (v["back"] < 0.2), 11)
    return None


def ruched(piece, block):
    """Cords draw the cloth together in the centre and at both sides."""
    def draw(x, y, back):
        drawn = 16 * np.exp(-(x / 30)**2) * (1 - back)
        return tube(x, y, back, -70) - 1.4 * drawn, y + 222 - 1.6 * drawn

    cloth(piece, block, draw, rim=6, role=BAND, band=6, fine=11)
    def gathers(v):
        near = either(fade(64, 6, abs(v["x"])), fade(84, 128, abs(v["x"])))
        depth = near * fade(1, 12, both(v["edge"], v["hem"])) * fade(0.75, 0.2, v["back"])
        return 6.5 * depth * crease(2 * np.pi * v["y"] / 24 + wander(v, 0.8)) * fade(1, 6, abs(v["x"]))

    relief(piece, gathers, lambda v: v["back"] < 0.4, 11)
    line(piece, piece.values["x"], 6, BAND, before)
    trim = Drape(piece, block)
    trim.tie(0, -194, 1.3, ribbons=80, lift=6)
    return trim


def pointed(piece, block):
    """A notched top edge, buttons and a hem that runs to a point."""
    def draw(x, y, back):
        notch = 24 * np.clip(1 - abs(x) / 22, 0, 1) * (1 - back)
        low = -216 - 52 * np.clip(1 - abs(x) / 92, 0, 1) * (1 - back)
        return tube(x, y, back, -70) - notch, y - low

    cloth(piece, block, draw, rim=9, role=BAND, band=5, lower=STITCH)
    placket(piece, 0, -400, -96, 10)
    line(piece, abs(piece.values["x"]) - 62 - 0.35 * (piece.values["y"] + 200), 3, keep=before)
    trim = Drape(piece, block)
    trim.buttons([(0, height) for height in (-112, -140, -168, -196, -224)])
    return trim


def wavy(piece, block):
    """Fluted edges stand off a short plain band."""
    def draw(x, y, back):
        return tube(x, y, back, -86, -120, dip=8), y + 190

    cloth(piece, block, draw, rim=0, band=0)
    trim = Drape(piece, block)
    v = piece.values
    trim.flounce(v["edge"] - 3, 17, out=1, flare=0.75, fold=5, pitch=17, rows=4, step=0.0035)
    trim.flounce(v["hem"] - 3, 20, flare=0.75, fold=6, pitch=18, rows=4, step=0.0035)
    return trim


def long_tube(piece, block):
    """A long loose tube below a shirred elastic top."""
    def draw(x, y, back):
        return tube(x, y, back, -72, -104), y + 300

    cloth(piece, block, draw, rim=5, role=BAND, band=4)
    for depth in (18, 34, 50):
        piece.seam(piece.values["edge"] - depth, 3)

    def shirring(v):
        rows = abs(np.sin(np.pi * (v["edge"] - 2) / 16))
        return 3.4 * rows * (0.4 + 0.6 * crease(2 * np.pi * v["x"] / 21)) * fade(1, 5, v["edge"]) * fade(54, 48,
                                                                                                         v["edge"])

    relief(piece, shirring, lambda v: (v["edge"] < 54) & (v["back"] < 0.5), 11)
    trim = Drape(piece, block)
    trim.tail(piece.values["y"] + 142, 158, ease=20, fold=5, turns=17)
    return trim


def loop(piece, block):
    """A band with a keyhole in the centre, held by one loop around the neck."""
    def draw(x, y, back):
        band = both(tube(x, y, back, -84), -panel(x, y, (0, -96), (13, -118), (0, -152), (-13, -118)) + 200 * back)
        yoke = either(straps(x, y, 12, (4, -90), (36, -40), (78, 20), (82, 130)),
                      panel(x, y, (-22, -70), (22, -70), (20, -98), (-20, -98)))
        edge = blend(either(band, yoke), either(band, nape(x, y, 76, 89)), back)
        return edge, y + 216 - 0.09 * abs(x) * (1 - back)

    cloth(piece, block, draw, rim=7, role=BAND, band=16, fine=11)
    line(piece, abs(piece.values["x"]) - 92 - 0.25 * (piece.values["y"] + 160), 3, keep=before)
    return tie(piece, block)


BANDEAUS = {184: twist, 185: ruched, 186: pointed, 187: wavy, 188: long_tube, 189: loop}
