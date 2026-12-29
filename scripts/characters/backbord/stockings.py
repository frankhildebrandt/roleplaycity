"""Peilrippe. Cut raised welts, flashes and pads on the same triangles as the knitted leg."""

import numpy as np

from complexion import fade
from underwear import finish, weights
from underwear.block import Block
from underwear.panels import BAND, CLOTH, SKIN, STITCH
from underwear.shifts import DARN, INSERT, WAFFLE


def shield(piece):
    """Round the toe of the shield and hinge its three flutes above the ankle."""
    v = piece.values
    y, arc = v["y"], abs(v["arc"])
    side = arc - 34 - 0.083 * (y - 254)
    v["edge"] = np.maximum.reduce((side, 253 - y + 0.64 * arc, y - 436 + 0.28 * arc))
    piece.cut(-v["edge"], SKIN)
    piece.seam(v["edge"] + 6, 4)
    piece.seam(v["arc"] - 16, 5, BAND)
    piece.seam(v["arc"] + 16, 5, BAND)
    piece.cut(-v["edge"] - 9, INSERT)
    return 3 + 5 * fade(-2, -17, v["edge"])


def turnover(piece, top, depth, roll, *, stripes=False):
    """Roll both edges back under the welt and let the middle bulge away from the calf."""
    v = piece.values
    v["drop"] = top - v["y"]
    piece.cut(v["drop"], SKIN)
    piece.cut(depth - v["drop"], SKIN)
    for distance in (4, depth - 4):
        piece.seam(v["drop"] - distance, 5, BAND)
    if stripes:
        for distance in (16, 31):
            piece.seam(v["drop"] - distance, 8, BAND)
    else:
        piece.material[piece.material == CLOTH] = WAFFLE
    t = np.clip(v["drop"] / depth, 0, 1)
    return 3 + roll * (4 * t * (1 - t))**0.5


def clock(piece):
    """Run a narrow dress clock down the outer calf from the double welt."""
    v = piece.values
    v["drop"] = 508 - v["y"]
    piece.cut(v["drop"], SKIN)
    piece.cut(138 - v["drop"], SKIN)
    piece.cut(v["drop"] - 17, BAND)
    piece.cut(v["drop"] - 5, STITCH, BAND)
    piece.cut(v["outside"], SKIN)
    piece.cut(12 - v["side"], SKIN)
    piece.cut(12 + v["side"], SKIN)
    piece.seam(v["side"], 3)
    piece.seam(v["drop"] - 38 - v["side"], 4, BAND)
    piece.seam(v["drop"] - 106 + v["side"], 4, BAND)
    return 1.5 + 0.7 * fade(12, 0, abs(v["side"]))


def brace(piece):
    """Two tapered side panels brace the calf while the ankle stays open."""
    v = piece.values
    y = v["y"]
    v["sling"] = abs(v["arc"]) - 56 - (y - 249) * 0.26
    v["margin"] = 12 + 23 * fade(253, 399, y) - abs(v["sling"])
    piece.cut(v["margin"], SKIN)
    piece.cut(458 - v["y"], SKIN)
    piece.cut(v["y"] - 248, SKIN)
    piece.seam(v["sling"], 5)
    piece.binding(v["margin"], 6, INSERT)
    return 2 + 3 * fade(2, 20, v["margin"])


def instep(piece):
    """Anchor a V-shaped garter to the outside of each stirrup shaft."""
    v = piece.values
    v["drop"] = 510 - v["y"] - 0.52 * abs(v["arc"])
    piece.cut(v["drop"], SKIN)
    piece.cut(38 - v["drop"], SKIN)
    piece.seam(v["drop"] - 5, 6, BAND)
    piece.seam(v["drop"] - 31, 4)
    return 2 + 2.5 * np.sin(np.clip(v["drop"] / 38, 0, 1) * np.pi)


def flashes(piece):
    """Cut two separate flashes under a folded cuff, one longer than the other."""
    v = piece.values
    v["drop"] = 459 - v["y"]
    v["tab"] = v["side"] + 16
    piece.cut(v["drop"], SKIN)
    piece.cut(170 - v["drop"], SKIN)
    piece.cut(66 - v["drop"], INSERT)
    piece.seam(v["drop"] - 9, 6, BAND)
    piece.seam(v["drop"] - 55, 6, STITCH)
    piece.cut(v["outside"], SKIN, INSERT)
    piece.cut(27 - v["tab"], SKIN, INSERT)
    piece.cut(27 + v["tab"], SKIN, INSERT)
    piece.cut(v["tab"] - 3, DARN, INSERT)
    piece.cut(-v["tab"] - 3, SKIN, DARN)
    piece.cut(135 - v["drop"] - 0.66 * v["tab"], SKIN, INSERT)
    piece.cut(155 - v["drop"] + 0.66 * v["tab"], SKIN, DARN)
    return 5 + 9 * fade(42, 154, v["drop"])


def kneepad(piece):
    """Round three articulated cushions over the patella without bridging the back of the knee."""
    v = piece.values
    x, y = abs(v["arc"]), abs(v["y"] - 543)
    v["edge"] = 35 - np.hypot(np.maximum(x - 48, 0), np.maximum(y - 42, 0))
    piece.cut(v["edge"], SKIN)
    piece.binding(v["edge"], 6, BAND)
    piece.seam(v["y"] - 510, 5, INSERT)
    piece.seam(v["y"] - 576, 5, INSERT)
    piece.seam(v["edge"] - 12, 3)
    fold = abs(abs(v["y"] - 543) - 33)
    return 4 + fade(0, 23, v["edge"]) * (7 + 7 * fade(0, 12, fold))


def bake(model):
    """Measure millimetres on the taller rig, matching the calf axes in stockingRadial."""
    block = Block(model)
    scale = 0.903 if model.gender == "female" else 1
    cuts = {28: shield, 29: lambda p: turnover(p, 318, 53, 8),
            30: lambda p: turnover(p, 563, 71, 5, stripes=True), 31: clock,
            32: brace, 33: instep, 34: flashes, 35: kneepad}
    for index, tailor in cuts.items():
        piece = block.piece(block.legs)
        weights.stride(piece, block)
        v = piece.values
        x, y, z = (piece.points * (1000 / scale)).T
        bend = fade(440, 600, y)
        cx = 218 - 0.1 * y + 5 * fade(220, 400, y) - 20 * bend
        cz = -14 + 14 * fade(110, 350, y) - 36 * bend
        if model.gender == "female":
            cz -= 19 + 10 * bend
        arc = np.arctan2(abs(x) - cx, cz - z)
        v.update(y=y, arc=58 * arc, outside=abs(x) - cx, side=58 * np.arctan2(z - cz, abs(x) - cx))
        lift = tailor(piece)
        normal = finish.unit(v["normal"])
        v["outer"] = piece.points + (lift * 0.001 * scale)[:, None] * normal
        piece.points[:] -= 0.001 * normal
        finish.garment(piece, model, f"stockingBand{index}")
