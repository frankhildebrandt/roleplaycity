"""Kimmnaht over-the-knee boots in permanent wardrobe order."""

from .overknees_parts import drape, evening, harbour

CUTS = {
    58: harbour.wattgang,
    59: harbour.reetbogen,
    60: drape.schlickfalte,
    61: drape.schothorn,
    62: harbour.lotsenstieg,
    63: drape.brandungsrand,
    64: evening.segelliek,
    65: harbour.prickenweg,
    66: drape.flutknick,
    67: evening.nachtfaehre,
    148: evening.stillwasser,
}


def build(s, cut):
    """Build one closed boot, including its continuous articulated shaft."""
    CUTS[cut](s)
