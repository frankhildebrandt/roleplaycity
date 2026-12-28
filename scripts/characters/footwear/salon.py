"""Fleetleder flats, ordered by their permanent wardrobe IDs."""

from .salon_parts import flats, laceups, leather, loafers, weave
from .salon_parts.finish import fit_collar, smooth_upper

CUTS = {
    116: laceups.blucher,
    117: laceups.haferl,
    118: leather.jodhpur,
    119: laceups.norwegian,
    120: loafers.albert,
    121: loafers.bit,
    122: loafers.tassels,
    123: weave.huarache,
    124: flats.dorsay,
    125: flats.t_bar,
    126: flats.square,
    127: flats.ghillie,
    128: laceups.saddle,
    129: leather.gores,
    130: loafers.gathered,
    131: leather.latchet,
}

OPEN = {120, 122, 123, 124, 125, 126, 127, 130}


def build(s, cut):
    """Keep the full foot wherever the instep or heel is exposed."""
    s.open = cut in OPEN
    CUTS[cut](s)
    if not s.open:
        fit_collar(s)
    smooth_upper(s)
