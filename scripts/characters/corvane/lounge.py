"""Sleepwear for the bedroom and the sofa: pyjama tops with matching bottoms, then robes over both."""

from . import lounge_bottoms, lounge_robes, lounge_tops

SLOTS = {"top": range(230, 250), "bottom": range(178, 198), "coat": range(226, 236)}
SEWN = {"top": lounge_tops.bake, "bottom": lounge_bottoms.bake, "coat": lounge_robes.bake}


def bake(room, slot, index):
    SEWN[slot](room, index)
