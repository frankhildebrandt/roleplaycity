"""Piece the opaque inlays before adding any raised attachments to the fitted surface."""

import numpy as np

from complexion import fade
from dresses.shell import unit
from underwear.panels import BAND, CLOTH, STITCH

from .volume import drape


HELD = -4


def knee(piece):
    """Continue the curved knee guards over the bend with ribs sewn into the shell."""
    v = piece.values
    v["bend"] = v["d"] + 0.32 * np.abs(v["along"] * 1000)
    v["shield"] = np.maximum(90 * (v["rear"] - 0.36), abs(v["bend"] - 434) - 106)
    piece.seam(v["shield"], 9)
    outside = v["shield"][piece.faces].mean(axis=1) > 0
    piece.material[outside & (piece.material == CLOTH)] = HELD
    for d in (358, 386, 414, 442, 470):
        piece.seam(v["bend"] - d, 8, STITCH)
    piece.material[piece.material == CLOTH] = BAND
    piece.material[piece.material == HELD] = CLOTH


def sides(piece, style):
    """Keep side bindings and hip windows on the outseam as the two legs converge."""
    v = piece.values
    inner = v["along"][piece.faces].mean(axis=1) < 0
    piece.material[inner & (piece.material == CLOTH)] = HELD
    if style == "rocker":
        piece.seam(v["side"] + 28, 16, BAND)
        piece.seam(v["side"] - 16, 8)
    elif style == "cutout":
        width = 87 - 0.33 * v["d"]
        v["window"] = np.maximum(abs(v["side"] + 20) - width, v["d"] - 208)
        piece.seam(v["window"], 8)
        piece.cut(v["window"], BAND)
    elif style == "biker":
        piece.seam(v["side"], 10, BAND)
    elif style == "tuxedo":
        piece.seam(v["side"], 26, BAND)
        for side in (-1, 1):
            piece.seam(v["side"] + side * 19, 4)
    piece.material[piece.material == HELD] = CLOTH


def hip_room(pattern, piece):
    """Clear the front hip bones when a sprint twists the waist against the lifted thigh."""
    relative = piece.points - pattern.model.joints["pelvis"]
    radial = unit(relative * [1, 0, 1])
    flank = fade(0.25, 0.62, abs(radial[:, 0])) * fade(0.10, 0.46, -radial[:, 2])
    lift = 0.005 * flank * fade(0.012, 0.043, relative[:, 1])
    piece.values["outer"] += lift[:, None] * radial


def shape(pattern, piece, cut):
    """Reuse the relaxed lap and pressed front profiles after cutting the new panels."""
    v = piece.values
    if cut.style in ("rocker", "cutout", "biker", "tuxedo"):
        sides(piece, cut.style)
    if cut.style == "rave":
        for depth, width in ((429, 48), (481, 9), (707, 20)):
            slope = 0.53 if depth < 500 else -0.65
            piece.seam(v["d"] - depth + slope * v["along"] * 1000, width, STITCH if width == 9 else BAND)
        cut = cut._replace(style="patchwork")
    elif cut.style == "biker":
        knee(piece)
    elif cut.style == "tuxedo":
        cut = cut._replace(style="pleated")
    elif cut.style == "chain":
        piece.seam(v["hem"] - cut.hem - 9, 6, BAND)
    elif cut.style == "flounce":
        piece.seam(v["d"] - 486, 17, BAND)
    drape(pattern, piece, cut)
    hip_room(pattern, piece)
