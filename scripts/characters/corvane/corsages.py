"""Corsages and dressed bodies, cuts 338–387. Four collections list the patterns, this module sews them."""

import numpy as np

from corvane import corsages_boned, corsages_draped, corsages_festive, corsages_skirted, corsages_tailored
from corvane.corsages_finery import Finery
from corvane.corsages_form import Form
from corvane.sewing import bodysuit
from underwear import tangas
from underwear.atelier import throat
from underwear.panels import LEGS, SKIN

SLOTS = {"bra": range(338, 388)}
DESIGNS = {}
for collection in (corsages_boned, corsages_skirted, corsages_tailored, corsages_draped, corsages_festive):
    DESIGNS |= collection.DESIGNS


def adorn(form, steps):
    """Pin the loose parts onto the finished cloth."""
    finery = Finery(form)
    for step in steps:
        step(finery, form)
    return finery


def bodice(design):
    def draft(piece, block):
        form = Form(piece, block)
        neck, arm = design.neck(form)
        clear = np.minimum(throat(piece) - 6, 179 - form.side)
        piece.values.update(neck=np.minimum(neck, clear), arm=arm)
        piece.cut(clear, SKIN)
        form.trim([name for name in ("arm", "neck", "window") if name in piece.values], design.binding)
        for step in design.seams:
            step(form)
        return adorn(form, design.top)
    return draft


def seat(design):
    def draft(piece, block):
        tangas.fit_waist(piece, block.hip)
        form = Form(piece, block)
        piece.values["hem"] = design.leg(form)
        form.trim(["hem"], design.binding, away=LEGS)
        for step in design.seams:
            step(form)
        return adorn(form, design.bottom)
    return draft


def bake(room, slot, index):
    design = DESIGNS[index]
    bodysuit(room.block, index, bodice(design), seat(design))
