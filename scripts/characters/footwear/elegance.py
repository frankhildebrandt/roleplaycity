"""Sielmond dress shoes in permanent wardrobe order."""

from .elegance_parts import atelier, court, sandals


CUTS = {
    68: court.dorsay,
    69: court.t_bar,
    70: court.crosswind,
    71: court.double_bar,
    72: atelier.pleated,
    73: atelier.halo,
    74: sandals.sail,
    75: sandals.ghillie,
    76: atelier.mule,
    77: sandals.quay,
    78: court.loafer,
    79: sandals.knot,
    80: atelier.wave,
    81: sandals.buoy,
    82: atelier.beacon,
}


def build(s, cut):
    """Keep the fitted instep, heel pad and toes under every low-cut upper."""
    s.open = True
    CUTS[cut](s)
