"""Combine cutout shirts and bras in the same five libraries per rig."""

from corvane import cutout_bras, cutout_tops

SLOTS = {"top": tuple(cutout_tops.CUTS), "bra": tuple(cutout_bras.BRAS)}


def bake(room, slot, index):
    patterns = cutout_tops if slot == "top" else cutout_bras
    patterns.bake(room, index)
