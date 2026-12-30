"""Seams, inlays and hems cut into the pyjama tops before the trimmings go on. Distances in millimetres."""

import numpy as np

from complexion import fade
from gltf import normals
from underwear.panels import BAND, CLOTH, STITCH
from underwear.shifts import INSERT, WAFFLE


def drop(piece, amount, reach=150):
    """Lengthen the hem by a drafted curve, leaving sleeves and waist in place."""
    v = piece.values
    body = fade(reach, 0, v["hem"]) * fade(228, 172, abs(v["x"]))
    v["outer"][:, 1] -= 0.001 * amount * body
    v["clothNormal"] = normals(v["outer"], piece.faces)


def swell(piece, amount):
    """Lift the cloth off the body by a drafted height."""
    v = piece.values
    v["outer"] += (0.001 * amount)[:, None] * v["clothNormal"]


def swing(piece, waves, room, start):
    """Open the body below a height into even bells."""
    v = piece.values
    x, _, z = piece.points.T
    angle = np.arctan2(x, -z - 0.032)
    area = fade(start, start + 190, -v["y"]) * fade(228, 170, abs(v["x"]))
    offset = 0.001 * room * area * (1 + 0.42 * np.cos(waves * angle))
    v["outer"][:, 0] += offset * np.sin(angle)
    v["outer"][:, 2] -= offset * np.cos(angle)
    v["clothNormal"] = normals(v["outer"], piece.faces)


def front(v, limit=0.4):
    """Positive on the back, for panels that must not run over the shoulder."""
    return 150 * (v["back"] - limit)


def piped(piece):
    v = piece.values
    piece.seam(v["arm"] - 52, 3, CLOTH)
    drop(piece, -16 * fade(118, 176, abs(v["x"])))


def bib(piece):
    """Set a rounded shirt front with pintucks and let the tails fall well below the waistband."""
    v = piece.values
    plate = np.hypot(v["x"], np.maximum(0, -v["y"] - 142)) - 66
    v["plate"] = np.maximum(plate, front(v))
    piece.seam(v["plate"], 4)
    for x in (25, 36, 47):
        tuck = np.maximum(abs(abs(piece.values["x"]) - x) - 1.3, piece.values["plate"] + 7)
        piece.cut(tuck, STITCH)
    v = piece.values
    drop(piece, 84 + 24 * v["back"] - 88 * fade(82, 170, abs(v["x"])))


def thermal(piece):
    v = piece.values
    piece.seam(abs(v["x"]) - 139 + 0.05 * v["y"], 5)
    piece.seam(v["arm"] - 86, 5)
    piece.seam(piece.values["hem"] - 42, 5)


def raglan(piece):
    v = piece.values
    v["raglan"] = 104 - abs(v["x"]) - 0.46 * v["y"]
    piece.seam(v["raglan"], 5)
    piece.cut(piece.values["raglan"], BAND)


def lumber(piece):
    v = piece.values
    piece.seam(-v["y"] - 74 + 24 * v["back"], 4)
    drop(piece, 14 - 34 * fade(104, 172, abs(piece.values["x"])))


def crossed(piece):
    """Curve the overlap from the collar to the right side seam."""
    v = piece.values
    down = np.clip(-v["y"], 0, 500)
    v["lap"] = v["x"] - np.interp(down, [0, 40, 95, 150, 260, 500], [0, 34, 82, 101, 108, 108])
    piece.seam(np.maximum(v["lap"], -400) + 900 * (v["back"] > 0.4), 6, BAND)
    piece.seam(piece.values["hem"] - 25, 3, BAND)


def sash(piece):
    v = piece.values
    piece.seam(np.where(abs(v["x"]) < 205, -v["y"] - 268, 1000), 46, BAND)
    drop(piece, 18)
    swing(piece, 9, 10, 270)


def flounced(piece):
    v = piece.values
    lift = 21 * np.exp(-((abs(v["x"]) - 70) / 34)**2)
    piece.seam(-v["y"] - 176 + lift, 6, STITCH)
    swing(piece, 11, 17, 176)


def blocks(piece):
    v = piece.values
    v["break"] = -v["y"] - 168
    body = np.where(abs(v["x"]) < 205, v["break"], 1000)
    piece.seam(body, 4)
    piece.cut(-np.where(abs(piece.values["x"]) < 212, piece.values["break"], -1000), INSERT)
    swell(piece, 5 * fade(120, 30, piece.values["hem"]))


def vest(piece):
    v = piece.values
    stripe = np.where(abs(v["x"]) < 205, -v["y"] - 208, 1000)
    piece.seam(stripe, 30, BAND)
    piece.seam(np.where(abs(piece.values["x"]) < 205, -piece.values["y"] - 236, 1000), 7, BAND)
    drop(piece, 12 - 30 * fade(110, 172, abs(piece.values["x"])))


def sweater(piece):
    """Drop the shoulder and set the classic knitted wedge below the collar."""
    v = piece.values
    wedge = np.maximum(1.2 * abs(v["x"]) - 72 - v["y"] - 20, front(v))
    piece.cut(wedge, WAFFLE)
    v = piece.values
    for offset in (84, 108):
        piece.seam(piece.values["arm"] - offset, 13, BAND)


def panels(piece):
    v = piece.values
    piece.seam(abs(v["x"]) - 116 + 0.05 * v["y"], 4)
    piece.seam(-piece.values["y"] - 96, 4)


def bowling(piece):
    v = piece.values
    piece.seam(abs(v["x"]) - 74, 34, INSERT)
    piece.seam(piece.values["arm"] - 17, 3)
    drop(piece, 6)


def tiered(piece):
    v = piece.values
    for level in (252, 366):
        piece.seam(np.where(abs(piece.values["x"]) < 205, -piece.values["y"] - level, 1000), 4)
    v = piece.values
    down = -v["y"]
    ripple = 1 + 0.35 * np.cos(26 * np.arctan2(piece.points[:, 0], -piece.points[:, 2] - 0.032))
    body = fade(222, 172, abs(v["x"]))
    swell(piece, body * ripple * (5 * fade(250, 276, down) * fade(364, 330, down) + 9 * fade(366, 396, down)))


def empire(piece):
    """Gather the skirt of the blouse into a high seam."""
    v = piece.values
    seam = np.where(abs(v["x"]) < 200, -v["y"] - 188, 1000)
    piece.seam(seam, 7, BAND)
    v = piece.values
    ripple = 1 + 0.5 * np.cos(30 * np.arctan2(piece.points[:, 0], -piece.points[:, 2] - 0.032))
    swell(piece, 5 * ripple * fade(222, 172, abs(v["x"])) * fade(188, 210, -v["y"]) * fade(330, 240, -v["y"]))
    swing(piece, 6, 15, 200)


def vents(piece):
    """Open short slits in both side seams, with a longer back."""
    v = piece.values
    piece.seam(piece.values["hem"] - 13, 3)
    v = piece.values
    drop(piece, 6 + 19 * v["back"] - 32 * fade(146, 180, abs(v["x"])))


def slanted(piece):
    """Let soft folds fan out from the covered shoulder across the breast."""
    v = piece.values
    spread = np.arctan2(-v["y"] - 40, v["x"] + 190)
    away = np.hypot(v["x"] + 190, v["y"] + 40)
    area = fade(60, 120, away) * fade(330, 220, away) * fade(0.5, 0.2, v["back"]) * fade(195, 160, abs(v["x"]))
    swell(piece, 4.5 * area * (1 + np.cos(15 * spread)))
    drop(piece, 0.16 * piece.values["x"])


def racer(piece):
    v = piece.values
    side = np.interp(-v["y"], [40, 170, 290, 450], [176, 116, 101, 128])
    piece.seam(side - abs(v["x"]), 4)
    v = piece.values
    mesh = np.maximum(-v["y"] - 176, 170 * (0.55 - v["back"]))
    piece.cut(mesh, WAFFLE)


def fleece(piece):
    v = piece.values
    v["yoke"] = -v["y"] - 139 + 0.22 * abs(v["x"])
    piece.seam(v["yoke"], 5, STITCH)
    piece.cut(piece.values["yoke"], BAND)


def tunic(piece):
    """Hang the kaftan below the hip, bordered twice and open at the sides."""
    v = piece.values
    piece.seam(v["neck"] - 27, 4, BAND)
    v = piece.values
    drop(piece, 116 + 14 * v["back"] - 88 * fade(140, 190, abs(v["x"])), 190)
    for offset, width in ((11, 6), (24, 12), (37, 4)):
        piece.seam(piece.values["hem"] - offset, width, BAND)
    for offset, width in ((38, 5), (50, 4)):
        piece.seam(piece.values["arm"] - offset, width, BAND)
