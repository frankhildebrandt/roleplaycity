"""Klint shell alterations before the lining and hardware are fitted."""

import numpy as np

from coats.baltic_parts.panels import hemline, quilt, reshape
from coats.rider_parts.panels import hem, stripes
from coats.shift_parts.panels import zip_track
from complexion import fade
from needlework import FACING
from nordsteg.formal import waist
from nordsteg.pattern import bevel, fold_line, gather
from underwear.panels import BAND, BUTTON, STITCH


BIAS = [(-43, 0), (76, 12), (201, 0), (305, -8), (437, 0)]


def outline(piece, cut, *, design):
    """Sculpt torso, sleeve volume and bottom edge in the local coordinates of each rig."""
    v = piece.values
    shape = design.outline
    if design.zip_end and shape != "quilt":
        zip_track(piece)
    x, _, z = v["outer"].T
    rear = v["back"]
    front = (1 - rear) * fade(0.35, 0.06, v["arm"])
    corners = fade(83, 0, v["gap"]) * front
    if shape in ("darts", "quarters", "scoop", "vents", "tails", "peplum"):
        waist(piece, 4 if shape != "vents" else 2)
        if shape == "tails":
            fork = 173 * fade(0.061, 0, abs(x)) * fade(0, 0.086, z)
            hem(piece, cut, fork + (317 + 26 * fade(0.10, 0.17, abs(x))) * fade(0.122, -0.035, z))
        elif shape == "vents":
            hem(piece, cut, 72 * rear * fade(46, 0, abs(abs(v["x"]) - 87)))
        elif shape == "peplum":
            flare = fade(267, 413, v["y"]) * fade(0.33, 0.04, v["arm"])
            folds = np.cos(14 * np.arctan2(x, z + 0.028))
            reshape(piece, np.column_stack((x, np.zeros_like(x), z + 0.028)) * (flare * (0.066 + 0.022 * folds))[:, None])
            hemline(piece, 9 * rear)
        else:
            lift = {"quarters": 46, "scoop": 66, "darts": 21}[shape]
            hemline(piece, -lift * corners - 29 * rear * fade(34, 0, abs(v["x"])))
        piece.seam(v["wrist"] - cut.cuff - 6, 2.4, FACING)
    elif shape == "border":
        hemline(piece, -13 * corners)
        for edge in ("gap", "hem", "wrist"):
            piece.seam(v[edge] - 23, 6, FACING)
    elif shape in ("shield", "shirt", "western"):
        line = {"shield": 154 - 0.0028 * v["x"]**2,
                "shirt": 61 + 0.0016 * v["x"]**2,
                "western": 81 + 36 * np.cos(0.025 * v["x"])}[shape]
        fold_line(piece, v["y"] - line + (0 if shape == "western" else 50 * front), 4, 4)
        hemline(piece, (27 if shape == "shirt" else 15) * v["back"] - 32 * fade(113, 179, abs(v["x"])))
        piece.seam(v["wrist"] - cut.cuff - 9, 3)
    elif shape == "raglan":
        hemline(piece, 16 * rear - 31 * corners)
        slope = abs(v["x"]) - 106 - 0.45 * np.minimum(168, v["y"])
        piece.seam(slope, 5)
        piece.seam(abs(v["x"]) - 118 - 0.45 * np.minimum(168, v["y"]), 3, FACING)
    elif shape in ("petals", "bell", "pleats"):
        bloom = fade(133, 0, v["wrist"]) * fade(0.26, 0.9, v["arm"])
        folds = np.cos(108 * z)
        puff = (0.009 + 0.003 * folds) * bloom
        reshape(piece, puff[:, None] * v["clothNormal"])
        hemline(piece, 7 * np.cos(v["x"] * 0.055) - 19 * corners + 16 * rear)
        piece.seam(v["wrist"] - cut.cuff - 9, 4, BUTTON)
        if shape == "pleats":
            piece.seam(abs(v["x"]) - 132 + 0.17 * v["y"], 9, BAND)
    elif shape == "bias":
        bevel(piece, BIAS)
        hemline(piece, -(0.15 * v["x"]) + 8 * rear)
        piece.seam(v["gap"] - 19, 3, BUTTON)
    elif shape == "points":
        hemline(piece, 44 * corners + 21 * rear - 18 * fade(125, 172, abs(v["x"])))
        piece.seam(v["hem"] - cut.hem - 6, 3)
    elif shape == "harness":
        waist(piece, 3)
        for level in (132, 219, 308):
            piece.seam(v["y"] - level + 0.18 * abs(v["x"]), 12, FACING)
    elif shape in ("flash", "chevron", "bolt"):
        sign = 1 if shape == "flash" else -1
        slope = 0.41 * (abs(v["x"]) if shape == "chevron" else v["x"])
        depth = np.where(v["arm"] > 0.5, np.minimum(v["y"], 190), v["y"])
        v["sash"] = depth - 135 - sign * slope
        piece.seam(v["sash"], 38, BAND)
        piece.seam(v["sash"] - 34, 8, BUTTON)
        stripes(piece, (120, 19, BAND), (145, 7, STITCH))
        hemline(piece, 12 * v["back"])
    elif shape in ("balloon", "varsity"):
        gather(piece, cut, 0 if cut.drop < -100 else 9, 10)
        if shape == "varsity":
            piece.cut(100 * (0.58 - v["arm"]), BAND)
        for distance in (12, 25):
            piece.seam(np.minimum(v["wrist"], v["hem"]) - distance, 5, STITCH)
    elif shape == "fork":
        tails = np.interp(abs(v["x"]), [0, 72, 179], [-58, 42, -25])
        hemline(piece, tails * rear - 49 * front)
        piece.seam(v["y"] - 302 - 190 * v["arm"], 17, BAND)
    elif shape == "dungaree":
        yoke = 86 if cut.style == "indigo" else 88
        fold_line(piece, v["y"] - yoke + 0.12 * abs(v["x"]), 3, 3)
        for offset in (99, 108):
            piece.seam(abs(v["x"]) - offset + 0.036 * v["y"], 3)
    elif shape == "quilt":
        quilt(piece, cut)
        piece.seam(v["wrist"] - 58, 4)
    elif shape == "cycle":
        hemline(piece, 66 * rear - 15 * front)
        piece.seam(v["wrist"] - 44, 9, BUTTON)
        piece.seam(v["y"] - 65 - 0.0026 * v["x"]**2, 14, BAND)
    elif shape == "track":
        piece.seam(v["hem"] - cut.hem - 8, 6, BAND)
        if not design.armhole:
            stripes(piece, (94, 15, BAND), (122, 15, BAND))
        else:
            piece.cut(134 - abs(v["x"]) + 0.13 * v["y"], BAND)
            piece.seam(v["wrist"] - cut.cuff - 8, 7)
    elif shape == "robe":
        bell = fade(151, 0, v["wrist"]) * fade(0.28, 0.89, v["arm"])
        reshape(piece, (0.005 * bell)[:, None] * v["clothNormal"])
        hemline(piece, 21 * rear - 27 * corners)
        piece.seam(v["gap"] - 29, 19, FACING)
        piece.seam(v["wrist"] - cut.cuff - 12, 8)
    elif shape == "reflectors":
        for level in (232, 352):
            piece.seam(v["y"] - level, 31, BUTTON)
        stripes(piece, (125, 29, BUTTON), (179, 29, BUTTON))
    elif shape == "fringe":
        hemline(piece, 17 * np.cos(0.12 * v["x"]))
        piece.seam(v["hem"] - 22, 6, BUTTON)
    else:
        raise ValueError(shape)
