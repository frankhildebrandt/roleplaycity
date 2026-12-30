"""Bake the soft tops 163–212 without wire, from bralettes to undershirts."""

from corvane import sewing
from corvane.soft_bandeaus import BANDEAUS
from corvane.soft_bralettes import BRALETTES
from corvane.soft_bustiers import BUSTIERS
from corvane.soft_shirts import SHIRTS
from corvane.soft_tops import TOPS

DRAFTS = BRALETTES | BUSTIERS | BANDEAUS | SHIRTS | TOPS
SLOTS = {"bra": range(163, 213)}


def bake(room, slot, index):
    sewing.upper(room.block, index, DRAFTS[index])
