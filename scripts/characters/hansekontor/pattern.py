"""Ease the men's block over the ribs and turn each hem back onto its own weighted skin."""

from collections.abc import Callable
from typing import NamedTuple

import numpy as np

from coats.notions import Panel
from complexion import fade
from gltf import normals
from tops.cuts import Cut
from tops.halters import nape
from tops.sewing import garment, sew
from tops.tucks import recess, tail
from underwear.finish import skin
from underwear.panels import BAND, STITCH

from .base import fitted, shoulder_fold


class Shirt(NamedTuple):
    """Cuff width, added fullness at the waist and gathering above the cuff are in mm."""

    cut: Cut
    cuff: int
    fullness: int
    detail: Callable
    insert: Callable | None = None
    gather: int = 0
    tucked: bool = False


def fall(piece, shirt, hip):
    """Let vertical folds open below the ribs and compress them into diagonal side creases."""
    v = piece.values
    x, down = v["x"], -v["y"]
    angle = np.arctan2(piece.points[:, 0], -piece.points[:, 2] - 0.032)
    cloth = v["outer"]
    side = fade(42, 127, abs(x))
    body = fade(208, 155, abs(x)) * fade(102, 248, down)
    amplitude = min(1, shirt.fullness / 11)
    flutes = np.cos(10 * angle + 0.005 * down + 0.45 * np.sin(angle))
    drag = np.sin((down - 0.41 * abs(x)) * 0.076 + 2.4 * np.sin(2 * angle))
    waist = np.exp(-((down - 324) / 78)**2)
    extra = shirt.fullness + amplitude * (3.4 * flutes + side * waist * 4.7 * drag)
    radius = 0.001 * body * extra
    cloth[:, 0] += radius * np.sin(angle)
    cloth[:, 2] -= radius * np.cos(angle)
    cloth[:, 1] += 0.004 * amplitude * body * np.sin(5 * angle + 0.6)
    if shirt.tucked:
        tuck = fade(0.154, 0.066, v["untucked"][:, 1] - hip) * fade(239, 191, abs(x))
        v["underShirt"] = tuck[:, None] * (cloth - tail(piece, hip, tuck))
        cloth -= v["underShirt"]
        length = max(0, 469 - shirt.cut.drop)
        v["underShirt"][:, 1] -= 0.001 * length * tuck * fade(129, 8, v["hem"])
    if shirt.gather:
        reach = v["arm"] - shirt.cuff
        sleeve = fade(191, 251, abs(x)) * np.exp(-((reach - 43) / 52)**2)
        ridge = 1 + 0.24 * np.cos(0.095 * reach + 34 * piece.points[:, 2])
        cloth += (0.001 * shirt.gather * ridge * sleeve)[:, None] * v["clothNormal"]
    v["clothNormal"] = normals(cloth, piece.faces)


def arm_lining(v, sleeve):
    """Follow a layered armhole but leave the shared neck seam above the jacket's shoulder roll.

    The arm gives way evenly towards the front. The far side stays inside its sleeve."""
    fold = shoulder_fold(v) if sleeve else np.zeros_like(v["untucked"])
    x, z = abs(v["untucked"][:, 0]), v["untucked"][:, 2]
    fold *= np.clip(z / -0.12, 0, 1)[:, None]
    ridge = np.clip((x - 0.067) / 0.036, 0, 1)
    fold[:, 1] += 0.008 * ridge * fade(0.103, 0.078, x) * fade(35, 76, v["y"])
    return fold


def make(block, index, shirt):
    """Keep the original neck, wrist and waist seams when overlaying the outer panels.

    Letting a tucked shirt out returns its covered skin to the body."""
    model, cut = block.model, shirt.cut
    piece = fitted(block, cut, free_hem=True)
    fall(piece, shirt, block.hip)
    v = piece.values
    if cut.binding:
        piece.binding(v["neck"], cut.binding, BAND)
    piece.binding(v["arm"], shirt.cuff, BAND)
    if cut.hem:
        piece.binding(v["hem"], cut.hem, STITCH)
    if shirt.insert:
        shirt.insert(piece)
    shell = sew(piece, model, cut)
    shirt.detail(Panel(shell, block.shoulder), Panel(shell, block.shoulder, back=True))
    if cut.style.startswith("halter_"):
        nape(shell, piece, block.shoulder)
    garment(model, f"top{index}", shell, piece, flat_trim=True)
    v["backEase"] = arm_lining(v, cut.sleeve)
    if shirt.tucked:
        v["underShirt"] = recess(piece)
    skin(piece, model, f"topTrim{index}")
