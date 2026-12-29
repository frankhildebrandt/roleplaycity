"""An asymmetric laundry tunic and a short-sleeve double-breasted chef's coat."""

import numpy as np

from coats.baltic_parts.panels import hemline
from coats.collars import neckline
from coats.cuts import Cut
from coats.notions import Panel
from coats.tailor import draft
from complexion import fade
from dresses.bindings import shifted
from gltf import normals
from needlework import FACING, piping, pocket
from source import BONES
from tops.sewing import garment, sew
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import BAND, CLOTH, STITCH
from underwear.weights import blend

from . import waistcoat
from .trim import gull, linen, snap


def fall(piece, block, cut):
    """Gather the tunic behind its half belt and soften the chest above the chef's waist."""
    v = piece.values
    x, _, z = v["outer"].T
    angle = np.arctan2(x, -z - 0.024)
    waist = fade(144, 278, v["y"]) * fade(456, 316, v["y"]) * fade(0.35, 0.06, v["arm"])
    if cut.style == "linen":
        ease = -7 - 3 * v["back"] + 4 * np.cos(13 * angle + v["y"] * 0.004)
    else:
        ease = 5 + 2.8 * np.cos(9 * angle - v["y"] * 0.012)
    x += 0.001 * waist * ease * np.sin(angle)
    z -= 0.001 * waist * ease * np.cos(angle)
    skirt = fade(124 + cut.drop, 0, v["hem"]) * fade(0.35, 0.06, v["arm"])
    room = 0.041 if cut.style == "linen" else 0.011
    z -= room * skirt * (np.cos(angle) + 0.25 * np.sin(2 * angle)**2)
    x += 0.009 * skirt * np.sin(angle)
    puff = fade(0.10, 0.84, v["arm"]) * np.exp(-((v["wrist"] - cut.cuff - 26) / 28)**2)
    v["outer"] += (0.005 * puff)[:, None] * v["clothNormal"]
    v["clothNormal"] = normals(v["outer"], piece.faces)


def lap(piece, cut):
    """Share the closed front across both thighs so a long stride cannot tear the centre fold."""
    v = piece.values
    x, _, z = v["outer"].T
    width = fade(-0.122, 0.122, x)
    front = fade(0.018, -0.115, z) * fade(0.30, 0.06, v["arm"])
    release = fade(106, -59, v["hem"] - cut.drop)
    lift = 0.80 * fade(0, 130, cut.drop) * release
    blend(v["weights"], BONES, front * lift, thigh_l=1 - width, thigh_r=width)


def stand(shell, shoulder, chef):
    """Follow the shoulder rise and overlap the top of the placket at the throat."""
    edge, angle = neckline(shell, 56)
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    height = 0.041 if chef else 0.018
    top = shifted(edge, -(0.002 + 0.011 * np.sin(angle)**2)[:, None] * radial)
    top[:, 1] += height * (1 - 0.54 * fade(0.010, 0.090, edge[:, 1] - shoulder))
    if chef:
        top[:, 1] += 0.016 * fade(0.30, 0.95, radial[:, 2])
    edge = shifted(edge, 0.012 * radial + [0, -0.005, 0])
    edge[:, 1] -= 0.011 * fade(-0.74, -1, radial[:, 2])
    lip = shifted(top, 0.002 * radial + [0, -0.0034, 0])
    rise = lip[:, 1] - edge[:, 1]
    assert rise.min() > 0.008, "Collar folds into the shoulder seam"
    turn = edge + (lip - edge) * (0.0026 / rise)[:, None]
    inside = shifted(0.45 * top + 0.55 * edge, -0.0024 * radial)
    trim = [FACING, CLOTH, FACING] if chef else [STITCH, BAND, STITCH]
    shell.facing([top, lip, turn, edge], trim, inside)


def laundry(front, back, end):
    """Sweep the placket from the throat to the side and divide one pocket for claim tickets."""
    path = [(0, 0), (0, 9), (-26, 29), (-58, 50), (-79, 74), (-91, 101), (-95, 131), (-95, end)]
    piping(front, path, 21, BAND, 2.3)
    piping(front, np.add(path, [-9, 1]), 2.3, FACING, 3.8)
    for x, y in [(-45, 42), (-91, 101), *((-95, y) for y in np.linspace(181, end - 45, 5))]:
        snap(front, x, y, 6.7, 4.1, CLOTH, 2.7)
    pocket(front, -38, 330, 73, 110, -9)
    pocket(front, 84, 321, 99, 119, 12)
    piping(front, [(61, 321), (61, 434)], 2, STITCH, 4)
    linen(front, 87, 130)
    piping(back, [(-98, 287), (0, 295), (98, 287)], 23, BAND, 2.8)
    piping(back, [(-27, 294), (27, 294)], 25, BAND, 4.3)
    for side in (-1, 1):
        piping(back, [(side * 94, 30), (side * 68, 274), (side * 112, end - 12)], 2.3)
        snap(back, side * 15, 294, 5.3, 5.7)


def oven(front, back, end):
    """Bracket the overlap with two tapered button rows and a short thermometer welt."""
    for side in (-1, 1):
        for y in np.linspace(64, end - 71, 5):
            snap(front, side * (77 - y * 0.059), y, 7.4, 2.7, FACING, 3.6)
    path = [(0, 0), (51, 19), (84, 32), (98, 56), (84, 235), (73, 365), (77, end)]
    piping(front, path, 9, CLOTH, 2.6)
    piping(front, path, 3.1, FACING, 3.9)
    piping(front, [(-135, 125), (-91, 133)], 10, BAND, 2.1)
    piping(front, [(-112, 132), (-107, 98)], 5, STITCH, 3.6)
    snap(front, -107, 99, 4, 4.3)
    gull(back, 0, 115, 0.48)
    for side in (-1, 1):
        piping(back, [(side * 103, 70), (side * 92, 175), (side * 84, 294)], 3, STITCH)


def closed(block, number, cut, detail):
    """Keep the original neck and wrists. Let the extended hem move with the nearer thigh."""
    piece = draft(block, cut, fall)
    v = piece.values
    lap(piece, cut)
    hemline(piece, 9 * v["back"] - 25 * fade(137, 182, abs(v["x"])))
    if cut.style == "linen":
        piece.binding(v["neck"], 8, BAND)
    piece.binding(v["wrist"], cut.cuff, BAND)
    piece.binding(v["hem"], cut.hem, BAND)
    piece.seam(v["wrist"] - cut.cuff - 6, 2.2, FACING)
    piece.seam(v["hem"] - cut.hem - 6, 1.8)
    piece.seam(np.maximum(v["y"] - 57, 110 - v["back"] * 175), 2)
    shell = sew(piece, block.model)
    front, back = (Panel(shell, block.shoulder, rear) for rear in (False, True))
    stand(shell, block.shoulder, cut.style == "oven")
    detail(front, back, 1000 * (block.shoulder - block.hip) + cut.drop - 8)
    garment(block.model, f"coat{number}", shell, piece, flat_trim=True)
    skin(piece, block.model, f"coatTrim{number}")


def bake(model):
    """Only the closed cuts supply their own skin. The waistcoat uses the shirt below it."""
    block = Block(model)
    closed(block, 111, Cut("linen", "stand", 0.62, 18, 15, 16, 115, 18, 6), laundry)
    closed(block, 112, Cut("oven", "stand", 0.84, 22, 18, 28, 33, 5, 8), oven)
    waistcoat.bake(block)
