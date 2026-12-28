"""Fit the open layers over a shirt and turn their edges without exporting another skin."""

from types import SimpleNamespace

import numpy as np

from complexion import fade
from dresses.stride import weights
from gltf import normals
from separates.jackets import ease
from tops.sewing import garment, sew
from underwear.panels import LEGS

from . import casual, classics, metal, outdoor, riders, tailored
from .cuts import ARMHOLES
from .facings import collar
from .notions import Panel
from .tailor import draft
from .trims import bindings, panels


FINISH = {
    "denim": casual.denim, "racer": casual.racer, "knit": casual.knit, "zip": casual.hoodie,
    "western": casual.western, "rally": casual.rally, "safari": outdoor.safari, "parka": outdoor.parka,
    "fleece": outdoor.fleece, "watch": outdoor.watch, "short": tailored.blazer, "tux": tailored.tux,
    "hussar": tailored.hussar, "kimono": tailored.kimono, "sailor": tailored.sailor, "wings": tailored.wings,
    "diagonal": tailored.diagonal, "wheel": riders.wheel, "gear": riders.gear, "compass": riders.compass,
    "flame": riders.flame, "visor": riders.visor, "riff": metal.riff, "glass": metal.glass,
    "ram": metal.ram, "storm": metal.storm, "raven": metal.raven, "felt": classics.felt,
    "puffer": classics.puffer, "flight": classics.flight, "trucker": classics.trucker,
}


def coat_skirt(v, block, cut):
    """Release the felt below the hips and share the front panels between the moving thighs."""
    model = block.model
    points = v["outer"]
    drop = block.hip - points[:, 1]
    points[:, 0] *= 1 + 0.12 * fade(0.055, 0.256, drop)
    pivots = points.copy()
    pivots[:, 1] -= 0.060 * fade(0.020, -0.110, pivots[:, 2]) * fade(0, 0.19, drop)
    hem = (block.hip - cut.drop * 0.001) / model.joints["thigh_r"][1]
    stride = weights(model, pivots, SimpleNamespace(hem=hem, style=cut.style))
    v["weights"] += (stride - v["weights"]) * fade(0.002, 0.125, drop)[:, None]


def front_room(x, z, down, body):
    """Leave a rounded channel for draped necklines and loose shirts behind the two open edges."""
    front = body * fade(-0.025, 0.120, down) * fade(0.585, 0.465, down) * fade(-0.066, -0.128, z)
    depth = 0.198 + 0.027 * fade(0.265, 0.192, down) - 0.020 * (abs(x) / 0.100)**3
    z -= np.maximum(0, z + depth) * front


def drape(piece, block, cut):
    """Take in tailored waists and let loose panels fall in shallow folds over the hips."""
    ease(piece, block, cut)
    v = piece.values
    v["outer"] += 0.012 * fade(80, 8, v["neck"])[:, None] * v["clothNormal"]
    x, y, z = v["outer"].T
    down = block.shoulder - y
    body = fade(0.35, 0.06, v["arm"])
    waist = fade(0.125, 0.288, down) * fade(0.472, 0.316, down) * body
    if cut.style in ("racer", "short", "tux", "hussar", "wheel", "flame", "storm", "raven"):
        x *= 1 - 0.125 * waist
        z -= 0.078 * waist * (z + 0.029)
    if cut.style in ("knit", "kimono", "parka", "zip", "fleece", "glass", "puffer", "flight", "trucker"):
        angle = np.arctan2(x, -1.42 * (z + 0.029))
        loose = 0.085 * waist + 0.024 * np.cos(12 * angle) * body * fade(0.140, 0.362, down)
        x *= 1 + loose
        z += 0.62 * loose * (z + 0.029)
    hands = body * fade(0.250, 0.398, down)
    side = 0.173 if cut.style == "gear" else 0.192
    x -= np.sign(x) * 0.70 * np.maximum(0, abs(x) - side) * hands
    front_room(x, z, down, body)
    if cut.style == "felt":
        coat_skirt(v, block, cut)
    v["clothNormal"] = normals(v["outer"], piece.faces)


def crop(piece, block, cut):
    """Cut above the hips without shortening the sleeves that hang below the waist."""
    v = piece.values
    x, y, _ = v["outer"].T * 1000
    hem = y - block.hip * 1000 + cut.drop
    if cut.style == "short":
        hem += 32 * (1 - v["back"]) * fade(158, 70, abs(x))
    if cut.style == "sailor":
        hem += 22 * fade(165, 70, abs(x))
    if cut.style == "hussar":
        hem += 36 * fade(115, 48, abs(x)) * (1 - v["back"])
    if cut.style == "wings":
        hem += 44 * v["back"] - 47 * fade(148, 87, abs(x)) * (1 - v["back"])
    if cut.style == "diagonal":
        hem += 0.47 * x
    if cut.style == "flame":
        hem += (1 - v["back"]) * 71 * fade(149, 51, abs(x))
    if cut.style == "ram":
        hem += 19 * np.cos(0.096 * x)
    if cut.style == "storm":
        hem -= 0.18 * x
    if cut.style == "visor":
        hem += 38 * v["back"] - 21 * fade(91, 150, abs(x))
    v["hem"] = np.maximum(hem, 1000 * (v["arm"] - 0.35))
    piece.cut(v["hem"], LEGS)


def opening(piece, block, cut, profile):
    """Measure the opening in the finished cloth so the lapels meet the same line on both rigs."""
    v = piece.values
    x, y, z = v["outer"].T * 1000
    down = 1000 * block.shoulder - y
    width = np.interp(down, [0, 100, 220, 340, 500], profile)
    if cut.style == "racer":
        width += np.sign(x) * np.interp(down, [10, 162, 323], [-12, 14, 0])
    if cut.style == "diagonal":
        width += np.sign(x) * np.interp(down, [10, 148, 245, 376], [0, -23, 21, -19])
    if cut.style in ("visor", "storm"):
        width += np.sign(x) * np.interp(down, [0, 140, 320, 480], [0, -15, 9, -5])
    if cut.style == "felt":
        width += 47 * fade(509, 695, down)
    v["gap"] = np.maximum(abs(x) - width, z + 50)
    piece.cut(v["gap"], LEGS)
    if cut.drop < 0:
        crop(piece, block, cut)
    if cut.style in ARMHOLES:
        side, depth = ARMHOLES[cut.style]
        edge = side + np.clip(v["y"] * 0.07, 0, 21) - abs(v["x"])
        v["wrist"] = np.maximum(edge, np.minimum(v["y"] - depth, 212 - abs(v["x"])))
        piece.cut(v["wrist"], LEGS)


def layer(block, index, cut, profile):
    """Use the uncut neckline as a collar guide. Only the open shell becomes a mesh."""
    piece = draft(block, cut._replace(drop=max(8, cut.drop)), drape)
    guide = sew(piece, block.model)
    opening(piece, block, cut, profile)
    bindings(piece, cut)
    panels(piece, cut.style, block.shoulder)
    v = piece.values
    thickness = {"watch": 10, "knit": 8, "parka": 8, "fleece": 9, "wings": 3, "kimono": 3,
                 "felt": 9, "puffer": 14, "flight": 10, "wheel": 7, "raven": 7}
    piece.points[:] = v["outer"] - thickness.get(cut.style, 5) * 0.001 * v["clothNormal"]
    shell = sew(piece, block.model)
    FINISH[cut.style](Panel(shell, block.shoulder), Panel(shell, block.shoulder, back=True))
    collar(shell, guide, block.shoulder, cut)
    garment(block.model, f"openCoat{index}", shell, piece)
