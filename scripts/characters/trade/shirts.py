"""Two service shirts and two fitted undershirts for the Faltensteg collection."""

import numpy as np

from coats.notions import Panel
from complexion import fade
from gltf import normals
from needlework import FACING, applique, piping, pocket
from separates.underwear_layers import vest
from tops.collars import collar
from tops.cuts import Cut
from tops.sewing import garment, sew
from tops.tailor import draft
from underwear.mannequin import shirt_block
from underwear.finish import skin
from underwear.panels import BAND, CLOTH, STITCH

from .trim import gull, snap


def cuffs(piece, width, stripe, role):
    """Keep the perpendicular sleeve cuts off the flared side seams near the hip."""
    v = piece.values
    torso = np.minimum(-v["y"] - 255, 260 - abs(v["x"]))
    v["arm"] = np.maximum(v["arm"], torso)
    piece.binding(v["arm"], width, BAND)
    piece.seam(v["arm"] - stripe, 2.8, role)


def soft_folds(piece, width):
    """Ease the shirt below the ribs and gather diagonal creases above both side vents."""
    v = piece.values
    x, y = v["x"], -v["y"]
    angle = np.arctan2(x * 0.001, -piece.points[:, 2] - 0.035)
    drop = fade(121, 299, y) * fade(215, 164, abs(x))
    fan = np.cos(10 * angle + y * 0.007)
    bias = np.sin((y - 0.36 * abs(x)) * 0.079 + np.sin(3 * angle))
    ease = drop * (width + 2.4 * fan + 3 * bias * fade(49, 132, abs(x)))
    v["outer"][:, 0] += 0.001 * ease * np.sin(angle)
    v["outer"][:, 2] -= 0.001 * ease * np.cos(angle)
    v["outer"][:, 1] += 0.004 * drop * np.sin(5 * angle)
    v["clothNormal"] = normals(v["outer"], piece.faces)


def bowling(piece):
    """Insert a broad bowling stripe and a parallel hairline up to the shoulder fold."""
    v = piece.values
    v["stripe"] = np.maximum(abs(v["x"] + 85) - 33, 155 * (v["back"] - 0.65))
    piece.cut(v["stripe"], BAND)
    piece.seam(v["stripe"] - 8, 3.5, BAND)
    piece.seam(v["hem"] - 13, 1.8)


def western(piece):
    """Meet two front yoke points at a single deeper chevron across the shoulder blades."""
    v = piece.values
    side = abs(v["x"])
    front = 104 - 0.63 * abs(side - 92)
    back = 138 - 0.42 * side
    v["yoke"] = np.maximum(-v["y"] - front - v["back"] * (back - front), side - 189)
    piece.cut(v["yoke"], BAND)
    piece.seam(v["yoke"] - 6, 2.4)
    piece.seam(v["hem"] - 10, 1.8)


def flap(front, x):
    """Cut two distinct sawteeth into a denim pocket flap and pin both tips."""
    t = np.linspace(-1, 1, 9)
    seam = np.column_stack((x + 39 * t, 122 - np.sign(x) * 2 * t))
    edge = seam.copy()
    edge[:, 1] += 13 + 19 * (1 - abs(2 * abs(t) - 1))
    pocket(front, x, 125, 76, 80, -np.sign(x) * 4)
    applique(front, seam, edge, BAND, 5.2, 4)
    piping(front, edge, 1.8, STITCH, 6.5)
    for offset in (-19, 19):
        snap(front, x + offset, 143, 4.1, 6.2)


def shirt(block, index, cut, pattern):
    """Wrap the collar round the real neckline and keep the two front edges close to the placket."""
    casual = index == 63
    piece = draft(block, cut, free_hem=True)
    soft_folds(piece, 9 if casual else 3)
    v = piece.values
    piece.binding(v["neck"], cut.binding, BAND)
    piece.binding(v["hem"], cut.hem, BAND)
    if casual:
        cuffs(piece, 20, 32, BAND)
    else:
        cuffs(piece, 44, 51, STITCH)
    pattern(piece)
    shell = sew(piece, block.model, cut)
    front, back = (Panel(shell, block.shoulder, rear) for rear in (False, True))
    collar(shell, block.shoulder, "lapel" if casual else "shirt")
    piping(front, [(0, cut.front + 2), (0, cut.drop - 8)], 17, CLOTH, 1.9)
    piping(front, [(-8, cut.front + 3), (-8, cut.drop - 8)], 1.8, STITCH, 3.1)
    for y in np.linspace(cut.front + 19, cut.drop - 38, 5 if casual else 6):
        snap(front, 0, y, 5.5 if casual else 4.8, 3)
    if casual:
        pocket(front, 81, 122, 76, 80, 5)
        gull(back, 0, 159, 1)
    else:
        for x in (-81, 81):
            flap(front, x)
    garment(block.model, f"top{index}", shell, piece, flat_trim=True)
    skin(piece, block.model, f"topTrim{index}")


def henley(shell, shoulder):
    """Keep the knit facing and its three snaps flat enough to tuck under a second shirt."""
    front = Panel(shell, shoulder)
    piping(front, [(0, 98), (0, 192)], 17, BAND, 1.15)
    for y in (114, 145, 176):
        snap(front, 0, y, 3.9, 1.45, FACING, 0.9)


def bake(model):
    """Preserve the two independent undershirt morphs and the original waist seam."""
    block = shirt_block(model)
    shirt(block, 63, Cut("lapel", 453, 102, -9, 74, 0, 0.65, 12, 5, 6), bowling)
    shirt(block, 64, Cut("shirt", 470, 86, -7, 74, 0, 1.82, 10, 4, 5), western)
    tank = draft(block, Cut("scoop", 448, 98, 34, 85, 125, 0, 6, 9, 8))
    v = tank.values
    for edge, width in (("neck", 9), ("arm", 7), ("hem", 8)):
        tank.binding(v[edge], width, BAND)
        tank.seam(v[edge] - width - 4, 1.7)
    vest(block, 11, tank, decorate=henley)
    boat = draft(block, Cut("boat", 436, 31, 26, 113, 0, 0.32, 7, 7, 5))
    v = boat.values
    boat.binding(v["neck"], 7, BAND)
    cuffs(boat, 9, 17, BAND)
    boat.binding(v["hem"], 5, STITCH)
    for down, width in ((80, 3), (92, 10)):
        boat.seam(v["y"] + down + 0.00072 * v["x"]**2, width, BAND)
    vest(block, 12, boat)
