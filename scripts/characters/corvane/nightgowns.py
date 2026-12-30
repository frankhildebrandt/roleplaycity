"""Fifty nightgowns and sleep shirts, from the spaghetti strap to the flannel gown."""

from functools import cache

import numpy as np

from dresses import bindings
from underwear.panels import LACE

from . import nightgowns_bodice as bodice
from .nightgowns_details import DETAILS, LINES
from .nightgowns_plan import PATTERNS
from .nightgowns_skirt import sew
from .nightgowns_trims import Rim, blur
from .nightgowns_volume import Hull
from .nightgowns_work import Work

SLOTS = {"dress": range(121, 171)}


@cache
def hull(block):
    """Every gown of one figure falls from the same bust."""
    return Hull(block)


def lines(cut, index):
    """Cut flat bands along the neck and the cuffs, then the seams of the pattern."""
    def draw(piece):
        if index in LINES:
            LINES[index](piece)
        for field, (role, width) in (("neck", cut.rim), ("arm", cut.band)):
            if width > 9 or role == LACE and width:
                piece.binding(piece.values[field], width, role)
    return draw


def bind(shell, piece, rings, role, width):
    """Roll a narrow piping over an open edge of the bodice."""
    for ring in rings:
        edge = shell.rows[0][ring, :3]
        length = np.linalg.norm(edge - np.roll(edge, 1, axis=0), axis=1).sum()
        rim = Rim(shell, piece, ring, round(length / 0.011))
        rim.rows = blur(rim.rows)
        bindings.binding(shell, rim.rows, rim.normal, min(width, 0.007), role, loft=0.03)


def still(shell, first, seam):
    """Pin the panels to the chest, so that no swinging sleeve next to them pulls them along."""
    tied = [inside for _, inside in shell.bindings]
    free = np.setdiff1d(np.arange(first, shell.count), np.concatenate(tied) if tied else [])
    shell.bindings.append((np.full(len(free), seam[0]), free))


def bake(room, slot, index):
    """Sew the bodice, hang the panels, raise the details and close the open edges."""
    block, cut = room.block, PATTERNS[index]
    shell, seam, necks, arms, piece = bodice.sew(block, cut, hull(block), lines(cut, index))
    upper = shell.count
    skirt = sew(shell, block, cut, seam)
    DETAILS[index](Work(block, shell, piece, necks, arms, skirt.hip * cut.hem))
    if cut.rim[1]:
        bind(shell, piece, necks, 2 if cut.rim[0] == LACE else cut.rim[0], 0.001 * cut.rim[1])
    if not cut.sleeve:
        bind(shell, piece, arms, 2 if cut.band[0] == LACE else cut.band[0], 0.001 * cut.band[1])
    still(shell, upper, seam)
    bodice.expose(piece, block, cut, index)
    shell.export(block.model, f"dress{index}", draped=True)
