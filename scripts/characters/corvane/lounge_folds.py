"""Belts, borders, quilting and swinging hems cut into the shell of each robe. Distances in millimetres."""

import numpy as np

from coats.baltic_parts.panels import hemline, reshape, zip_track
from complexion import fade
from layers_mesh import relax
from nordsteg.pattern import gather
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

WAIST = 302


def belt(piece, width, *, level=WAIST, tight=9, role=BAND):
    """Draw the waist in under a continuous sash that runs through both side seams."""
    v = piece.values
    body = fade(0.30, 0.05, v["arm"])
    v["sash"] = np.where(v["arm"] > 0.3, -1000, v["y"] - level)
    pull = np.exp(-((v["y"] - level) / 62)**2) * body
    reshape(piece, -0.001 * tight * pull[:, None] * v["clothNormal"])
    for edge in (width / 2 + 0.6, -width / 2 - 0.6):
        rim = piece.values["sash"] - edge
        piece.cut(rim, CLOTH + 90)
        piece.material[piece.material == CLOTH + 90] = CLOTH
    piece.seam(piece.values["sash"], width, role)
    raised = abs(piece.values["sash"]) < width / 2 + 0.1
    reshape(piece, 0.0026 * raised[:, None] * piece.values["clothNormal"])


def cuffs(piece, cut, room=5):
    """Turn the sleeve end back so that it stands off the arm."""
    v = piece.values
    lift = fade(cut.cuff + 4, cut.cuff - 4, v["wrist"]) * fade(0.3, 0.9, v["arm"])
    reshape(piece, 0.001 * room * lift[:, None] * v["clothNormal"])


def bell(piece, depth, room, waves=0):
    """Widen the sleeve towards its end."""
    v = piece.values
    area = fade(depth, 0, v["wrist"]) * fade(0.26, 0.9, v["arm"])
    ripple = 1 + (0.3 * np.cos(waves * piece.points[:, 2] * 100) if waves else 0)
    reshape(piece, (0.001 * room * ripple * area)[:, None] * relax(v["clothNormal"], piece.faces, 30))


def terry(piece, cut):
    cuffs(piece, cut, 7)
    belt(piece, 42)


def kimono(piece, cut):
    """Hold the long kimono with a broad obi and a slim cord on top of it."""
    belt(piece, 86, level=288, tight=12)
    piece.cut(abs(piece.values["sash"]) - 5, BUTTON, BAND)
    hemline(piece, 12 * piece.values["back"])
    piece.seam(piece.values["hem"] - cut.hem - 10, 5, BAND)


def smoking(piece, cut):
    v = piece.values
    corners = fade(83, 0, v["gap"]) * (1 - v["back"]) * fade(0.35, 0.06, v["arm"])
    hemline(piece, -34 * corners)
    cuffs(piece, cut, 5)
    for offset in (12, 24, 36, 48):
        inside = np.where(piece.values["arm"] > 0.4, piece.values["wrist"] - offset, 1000)
        piece.cut(abs(inside) - 1.2, STITCH, BAND)
    piece.seam(piece.values["wrist"] - cut.cuff - 3, 5, BUTTON)


def hooded(piece, cut):
    gather(piece, cut, 0, 8)
    belt(piece, 34, tight=6)


def quilted(piece, cut):
    """Pad the coat in broad rounded channels that run around body and sleeves."""
    zip_track(piece)
    v = piece.values
    arm = fade(0.14, 0.82, v["arm"])
    level = v["y"] + 1000 * (piece.points[:, 1] - v["outer"][:, 1])
    v["channel"] = (1 - arm) * level + arm * (v["along"] + 40)
    first, pitch = 64, 73
    for down in range(first, 790, pitch):
        piece.seam(piece.values["channel"] - down, 3.5, STITCH)
    v = piece.values
    loft = np.sin(np.pi * (v["channel"] - first) / pitch)**2 * fade(10, 60, v["channel"])
    loft *= fade(35, 95, np.hypot(abs(v["x"]) - 175, v["y"] - 102)) * fade(14, 46, v["gap"])
    loft *= fade(cut.cuff, cut.cuff + 30, v["wrist"]) * fade(cut.hem, cut.hem + 30, v["hem"])
    reshape(piece, (0.001 * (7 - 2 * v["arm"]) * loft)[:, None] * v["clothNormal"])


def happi(piece, cut):
    """Cut the festival jacket square and border it with a woven stripe."""
    bell(piece, 190, 16)
    belt(piece, 22, level=318, tight=5)
    for offset, width in ((8, 5), (20, 11)):
        piece.seam(piece.values["hem"] - cut.hem - offset, width, BAND)


def library(piece, cut):
    cuffs(piece, cut, 5)
    piece.seam(piece.values["wrist"] - cut.cuff - 3, 5, BUTTON)
    belt(piece, 15, tight=8, role=BUTTON)
    hemline(piece, -60 * piece.values["back"] * fade(34, 0, abs(piece.values["x"])))


def liseuse(piece, cut):
    """Flute the hem and both sleeves of the short bed jacket."""
    v = piece.values
    bell(piece, 170, 30)
    x, _, z = piece.values["outer"].T
    angle = np.arctan2(x, -z - 0.02)
    flare = fade(130, 0, piece.values["hem"]) * fade(0.35, 0.06, piece.values["arm"])
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    reshape(piece, (0.001 * flare * (14 + 9 * np.cos(9 * angle)))[:, None] * radial)
    hemline(piece, 5 * np.cos(9 * angle))
    piece.seam(piece.values["wrist"] - 20, 4, BUTTON)
    piece.seam(piece.values["hem"] - 22, 4, BUTTON)


def sauna(piece, cut):
    belt(piece, 30, tight=7)
    piece.seam(piece.values["hem"] - cut.hem - 9, 5)


def diva(piece, cut):
    """Let the satin trail behind and open the sleeves like bells."""
    bell(piece, 230, 46)
    belt(piece, 58, level=292, tight=13)
    v = piece.values
    hemline(piece, 48 * v["back"] - 40 * fade(83, 0, v["gap"]) * (1 - v["back"]))
