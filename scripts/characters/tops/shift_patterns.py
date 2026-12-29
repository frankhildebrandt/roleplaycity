"""Cut the Tidenbruch layers on the shared adult block. Pattern distances are millimetres."""

import numpy as np

from complexion import fade
from gltf import normals
from needlework import SEQUIN
from underwear.panels import BAND, STITCH

from .cuts import Cut
from .tailor import draft


TOPS = {
    55: Cut("docker", 450, 13, 3, 73, 0, 1.84, 13, 14, 34),
    56: Cut("polo", 465, 80, -6, 74, 0, 0.74, 13, 4, 8),
    57: Cut("bias", 446, 59, 43, 91, 109, 0, 8, 4, 6),
    58: Cut("mended", 461, 49, 17, 103, 0, 1.73, 9, 8, 17),
    59: Cut("route", 444, -6, -12, 72, 0, 1.25, 16, 11, 25),
    60: Cut("crew", 452, 24, 6, 85, 0, 0.88, 16, 10, 11),
    61: Cut("shirt", 472, 116, -6, 73, 0, 1.83, 9, 3, 6),
    62: Cut("bodice", 438, 98, 125, 101, 109, 0, 7, 2, 5),
}
VESTS = {
    8: Cut("bodice", 444, 82, 59, 97, 132, 0, 6, 6, 7),
    9: Cut("thermal", 461, 32, 11, 75, 0, 0.83, 7, 7, 10),
    10: Cut("vneck", 432, 112, 108, 94, 102, 0, 5, 3, 5),
}
CUFF = {55: 44, 56: 15, 58: 23, 59: 22, 60: 12, 61: 45, 9: 14}


def drape(piece, index):
    """Release the body below the ribs and gather the zip shirt back into its waistband."""
    v = piece.values
    x, down = v["x"], -v["y"]
    angle = np.arctan2(x * 0.001, -piece.points[:, 2] - 0.035)
    body = fade(214, 158, abs(x))
    free = body * fade(123, 292, down)
    width = {55: 6, 58: 19, 59: 18, 60: 21, 62: 10}.get(index, 0)
    if index == 59:
        free *= 0.35 + 0.65 * fade(0, 85, v["hem"])
    radius = width * free * (1 + 0.19 * np.cos(9 * angle + down * 0.004))
    outer = v["outer"]
    outer[:, 0] += 0.001 * radius * np.sin(angle)
    outer[:, 2] -= 0.001 * radius * np.cos(angle)
    if index in (58, 60, 62):
        wave = 6 * np.sin(5 * angle) if index == 58 else 3 * np.sin(6 * angle)
        slope = {58: 0.093, 60: 0, 62: -0.156}[index]
        outer[:, 1] += 0.001 * free * (wave + slope * x)
    if index == 60:
        balloon = fade(190, 259, abs(x)) * np.exp(-((v["arm"] - 66) / 57)**2)
        outer += (0.008 * balloon)[:, None] * v["clothNormal"]
    if index == 62:
        bias = down + 0.42 * x
        fold = np.sin(bias * 0.072) * fade(130, 245, bias) * fade(430, 298, bias)
        outer[:, 2] -= 0.003 * fold * body * (1 - v["back"])
    v["clothNormal"] = normals(outer, piece.faces)


def panels(piece, index):
    """Piece the yokes, piping and embroidery into the fabric without building thick ridges."""
    v = piece.values
    if index == 55:
        v["shoulder"] = np.maximum(90 - abs(v["x"]), -v["y"] + 0.34 * abs(v["x"]) - 107)
        piece.cut(v["shoulder"], BAND)
        piece.seam(v["shoulder"] - 6, 2)
        elbow = np.hypot((abs(v["x"]) - 346) * 0.78, v["y"] + 165)
        piece.cut(np.maximum(elbow - 61, 110 * (0.64 - v["back"])), BAND)
        piece.seam(v["arm"] - 52, 3)
        for edge in ("hem", "arm"):
            piece.cut(abs(v[edge] - 14) - 1.5, STITCH, BAND)
    elif index == 56:
        piece.cut(143 - abs(v["x"]) - 0.08 * v["y"], BAND)
        piece.seam(135 - abs(v["x"]) - 0.08 * v["y"], 3)
        piece.seam(np.maximum(v["y"] + 62, 180 * (0.6 - v["back"])), 3)
    elif index == 57:
        piece.seam(v["hem"] - 14, 2)
        piece.seam(v["neck"] - 11, 2)
    elif index == 58:
        piece.seam(v["arm"] - 32 + 3 * np.sin(v["x"] * 0.13), 3)
    elif index == 59:
        piece.cut(-v["y"] - 74 - 0.28 * v["x"], BAND)
        piece.seam(-v["y"] - 84 - 0.28 * v["x"], 3)
        piece.seam(v["arm"] - 32, 4, BAND)
    elif index == 60:
        piece.seam(v["arm"] - 23, 5, BAND)
        piece.cut(165 - abs(v["x"]) - 0.37 * v["y"], BAND)
    elif index == 61:
        piece.seam(v["arm"] - 52, 2)
        piece.seam(np.maximum(v["y"] + 58, 172 * (0.6 - v["back"])), 2)
    elif index == 62:
        piece.cut(-v["y"] + 0.42 * v["x"] - 182, SEQUIN)
        piece.seam(-v["y"] + 0.42 * v["x"] - 193, 4, SEQUIN)
    elif index == 9:
        v["raglan"] = 91 - 0.51 * v["y"] - abs(v["x"])
        piece.cut(v["raglan"], BAND)
        piece.seam(v["raglan"] - 7, 2.5)
    elif index == 10:
        piece.seam(v["neck"] - 8, 2)


def tailor(block, index, cut):
    """Keep the original undershirt tuck and thin folded armhole edges on the camisoles."""
    piece = draft(block, cut, free_hem=index in TOPS)
    if index in TOPS:
        drape(piece, index)
    v = piece.values
    piece.binding(v["neck"], cut.binding, BAND)
    piece.binding(v["hem"], cut.hem, BAND)
    piece.binding(v["arm"], CUFF.get(index, 3), BAND if cut.sleeve else STITCH)
    panels(piece, index)
    return piece
