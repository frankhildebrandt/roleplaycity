"""Necklines, strap runs and hand-finished seams measured in millimetres from the shoulder."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from underwear.panels import BAND, LACE, SKIN, STITCH
from underwear.ties import strap


class Cut(NamedTuple):
    style: str
    front: int
    back: int
    strap: int
    width: int
    drop: int
    band: int
    binding: int


HALTERS = "halter", "halter_v"

CUTS = {
    2: Cut("bustier", 73, 118, 91, 47, 207, 19, 7),
    3: Cut("sport", 35, 44, 80, 68, 225, 33, 9),
    4: Cut("bralette", 111, 152, 100, 21, 206, 16, 16),
    5: Cut("wire", 75, 135, 111, 17, 194, 11, 5),
    6: Cut("longline", 64, 98, 97, 30, 259, 29, 6),
    7: Cut("bandeau", 72, 106, 0, 0, 190, 15, 8),
    8: Cut("racer", 51, 22, 79, 45, 217, 24, 9),
    9: Cut("camisole", 82, 95, 92, 24, 279, 12, 6),
    10: Cut("wrap", 105, 88, 85, 49, 233, 21, 8),
    11: Cut("halter", 45, 141, 79, 24, 210, 14, 8),
    12: Cut("balconette", 71, 123, 123, 16, 199, 14, 24),
    13: Cut("tank", 8, 0, 77, 78, 268, 25, 10),
    14: Cut("studio", 70, 0, 0, 147, 194, 0, 4),
    15: Cut("plunge", 136, 128, 104, 22, 202, 15, 9),
    16: Cut("sweetheart", 83, 109, 0, 0, 210, 19, 13),
    18: Cut("adhesive", 49, 0, 0, 155, 204, 0, 4),
    19: Cut("cross_front", 92, 113, 94, 30, 208, 17, 5),
    20: Cut("cross_back", 75, 151, 92, 26, 212, 23, 5),
    21: Cut("halter_v", 108, 157, 76, 20, 214, 21, 8),
    22: Cut("one_shoulder", 38, 63, 87, 54, 220, 21, 8),
    23: Cut("keyhole", 6, 62, 82, 43, 230, 29, 7),
}


def scoop(x, y, inside, level, radius):
    """Round the junction between a horizontal neckline and the inside of a strap."""
    dx, dy = x - inside + radius, level - y + radius
    return np.hypot(np.maximum(0, dx), np.maximum(0, dy)) + np.minimum(0, np.maximum(dx, dy)) - radius


def straps(cut, x, y, back):
    """Give each armhole its own outer edge so the narrow straps stay continuous over the shoulder."""
    style = cut.style
    if style in ("bandeau", "sweetheart"):
        front = -cut.front + 12 * np.exp(-((x - 76) / 50)**2) - 13 * np.exp(-(x / 20)**2)
        if style == "sweetheart":
            front = -cut.front + 30 * np.exp(-((x - 79) / 47)**2) - 26 * np.exp(-(x / 24)**2)
        edge = (1 - back) * front - back * cut.back - y
        return np.minimum(edge, -125 - y + 2 * (170 - x)), 179 - x

    inner = cut.strap
    outer = inner + cut.width
    neckline = scoop(x, y, inner, -cut.front, 63)
    reverse = scoop(x, y, inner, -cut.back, 52)
    if style in ("bralette", "wrap"):
        neckline = np.maximum(x - inner, (0.72 * x - cut.front - y) * 0.81)
        reverse = np.maximum(x - inner, (0.62 * x - cut.back - y) * 0.85)
    elif style == "plunge":
        line = x * (0.98 + 0.0019 * x) - cut.front
        neckline = np.maximum(x - inner, 0.65 * (line - y))
    elif style in ("wire", "longline"):
        arch = 20 * np.exp(-((x - 77) / 49)**2) - 18 * np.exp(-(x / 27)**2)
        neckline = scoop(x, y, inner, arch - cut.front, 29)
    elif style in ("balconette", "camisole"):
        neckline = scoop(x, y, inner, -cut.front + 0.07 * x, 14)
    elif style == "square":
        neckline = scoop(x, y, inner, -cut.front, 7)
        reverse = scoop(x, y, inner, -cut.back, 10)
    elif style in ("racer", "pulse"):
        reverse = scoop(x, y, inner * fade(-26, 58, y), -cut.back, 25)
        outer = outer - back * 87 * fade(47, -38, y)

    descent = np.clip((16 - y) / 159, 0, 1)
    armhole = outer + (180 - outer) * descent**2 - x
    if style == "tank":
        armhole -= 16 * fade(0, -90, y) * fade(-148, -94, y)
    if style in HALTERS:
        if style == "halter":
            neckline = scoop(x, y, inner, -cut.front, 72)
        else:
            neckline = np.maximum(x - inner, 0.57 * (1.45 * x - cut.front - y))
            armhole -= 18 * fade(5, -63, y) * fade(-148, -77, y)
        reverse, tie = strap(x, y, inner, outer)
        yoke = np.maximum(np.minimum(-cut.back - y, 179 - x), tie)
        armhole += back * (yoke - armhole)
    return neckline + back * (reverse - neckline), armhole


def crossed(piece, cut, x, y, back, neck, arm):
    """Run two diagonal straps from the shoulders and cut the window below their crossing separately."""
    if cut.style == "cross_front":
        side, line = 1 - back, 1.72 * (y + 36)
        panel = -cut.front - y + 15 * fade(0, 76, x) - 70 * fade(96, 167, x)
    else:
        side, line = back, 1.16 * (y + 62)
        panel = -cut.back - y
    half = cut.width / 2
    track = np.clip(line, -110, cut.strap + half)
    upper = np.maximum(panel, x + half - track)
    outside = np.maximum(panel, abs(track) + half - x)
    piece.values["window"] = np.maximum(panel, x + half + track) + 200 * (1 - side)
    return neck + side * (upper - neck), arm + side * (outside - arm)


def cover(piece, cut, x, y, z):
    """Keep the plain studio panel and the upswept clasped wings entirely on the front."""
    radius = (cut.drop - cut.front) / 2
    if cut.style == "studio":
        wing = np.maximum(x - cut.width + radius, 0)
        bridge = np.exp(-(x / 36)**2)
        rise = (y + cut.front + radius + 7 * bridge) / (1 - 0.25 * bridge)
        outline = radius - np.hypot(wing, rise)
        depth = 94
    else:
        centre = -cut.drop + radius + 0.17 * (x - 76)
        wing = np.hypot((x - 76) * radius / (cut.width - 76), y - centre)
        bridge = 38 - abs(y + 138) - np.maximum(0, x - 26)
        outline = np.maximum(radius - wing, bridge)
        depth = 83
    v = piece.values
    v.update(x=x, y=y, edge=np.minimum(outline, -1000 * z - depth))
    piece.cut(v["edge"], SKIN)
    piece.binding(v["edge"], cut.binding, STITCH)
    if cut.style == "adhesive":
        piece.cut(v["x"] - 10, BAND)


def tailor(piece, block, cut):
    """Shape the front and back independently and follow the contours with binding tape."""
    px, py, pz = piece.points.T
    x = px * 175 / block.width
    y = (py - block.shoulder) * 1000
    if cut.style in ("studio", "adhesive"):
        return cover(piece, cut, abs(x), y, pz)
    back = fade(-0.055, 0.005, pz)
    neck, arm = straps(cut, abs(x), y, back)
    if cut.style in ("cross_front", "cross_back"):
        neck, arm = crossed(piece, cut, abs(x), y, back, neck, arm)
    elif cut.style == "one_shoulder":
        depth = cut.front + back * (cut.back - cut.front)
        neck = np.maximum(x - cut.strap, np.maximum(-103, 0.58 * x - depth) - y)
    elif cut.style == "keyhole":
        piece.values["window"] = np.hypot(x * (1 + 0.007 * (y + 58)), 0.68 * (y + 58)) - 26 + 180 * back
    hem = y + cut.drop
    if cut.style == "wrap":
        hem = hem + 0.075 * x * (1 - back)
    elif cut.style in ("longline", "bralette"):
        hem = hem + 19 * np.exp(-(x / 60)**2) * (1 - back)
    elif cut.style == "bandeau":
        hem = hem - 17 * np.exp(-(x / 34)**2)
    elif cut.style == "plunge":
        hem -= 10 * np.exp(-(x / 37)**2) * (1 - back)
    elif cut.style == "pulse":
        hem += 0.13 * x
    v = piece.values
    v.update(x=x, y=y, back=back, hem=hem, neck=neck, arm=arm)
    piece.cut(v["arm"], SKIN)
    piece.cut(v["hem"], SKIN)
    piece.cut(v["neck"], SKIN)
    if "window" in v:
        piece.cut(v["window"], SKIN)
        piece.binding(v["window"], cut.binding, STITCH)
    lower = LACE if cut.style in ("longline", "bralette", "halter_v") else BAND
    upper = LACE if cut.style in ("bralette", "balconette", "sweetheart") else STITCH
    if cut.style == "plunge":
        upper = BAND
    piece.binding(v["hem"], cut.band, lower)
    piece.binding(v["arm"], min(cut.binding, 7), STITCH)
    piece.binding(v["neck"], cut.binding, upper)
    details(piece, cut)


def details(piece, cut):
    """Insert French seams, a curved wire casing, wrap binding or a contrast side panel."""
    v = piece.values
    x, y, rear = abs(v["x"]), v["y"], v["back"]
    if cut.style in ("wire", "balconette", "longline", "sweetheart"):
        curve = np.hypot(x - 76, np.minimum(0, y + 100)) - 70
        piece.seam(curve + 145 * rear, 5)
    elif cut.style == "plunge":
        piece.seam(v["neck"] - cut.binding - 5)
        piece.seam(abs(v["x"]) - 103 - 0.30 * (v["y"] + 135))
    elif cut.style == "wrap":
        piece.seam(y + cut.front + 0.69 * v["x"] - rear * 300, 14, BAND)
    elif cut.style == "one_shoulder":
        piece.seam(v["neck"] - 18, 7, BAND)
    elif cut.style in ("racer", "tank", "sport"):
        inset = np.interp(y, [-270, -180, -112, -45], [114, 94, 125, 164])
        piece.cut(inset - x, BAND)
    elif cut.style in ("bustier", "camisole"):
        piece.seam(x - 100 - 0.18 * (y + 140), 3)
    elif cut.style == "bandeau":
        piece.cut(x - 14 + 50 * rear, BAND)
    if cut.style == "longline":
        piece.seam(abs(v["x"]) - 81 + 0.115 * (v["y"] + 122), 4, BAND)
        piece.cut(abs(v["x"]) - 11 + 30 * v["back"], BAND)
    if cut.style in ("sport", "racer", "bustier", "halter", "tank"):
        piece.seam(v["hem"] - cut.band - 5, 3)
