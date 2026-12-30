"""Negligees 171–220: bias slips, evening gowns, babydolls, robes and show pieces with trains and flounces."""

from corvane import negligees_book, negligees_gown, negligees_lounge

SLOTS = {"dress": range(171, 221)}
PATTERNS = negligees_book.PATTERNS | negligees_lounge.PATTERNS


def bake(room, slot, index):
    negligees_gown.make(room.block, index, PATTERNS[index])
