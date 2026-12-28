"""Open and low-cut shoes for both adult rigs, in the common millimetre last."""

from .summer_parts import dress, platforms, sandals

NAMES = {
    21: "Sandalen",
    22: "Flipflops",
    23: "Pantoletten",
    24: "Römersandalen",
    25: "Ballerinas",
    26: "Espadrilles",
    27: "Slingbacks",
    28: "Pumps",
    29: "Stilettos",
    30: "Keilsandalen",
    31: "Plateausandalen",
}

CUTS = {
    21: sandals.sandal,
    22: sandals.flipflop,
    23: sandals.slide,
    24: sandals.roman,
    25: dress.ballet,
    26: dress.espadrille,
    27: dress.slingback,
    28: dress.pump,
    29: dress.stiletto,
    30: platforms.wedge,
    31: platforms.platform,
}


def build(s, cut):
    """Keep the original toes and instep visible through the openings."""
    s.open = True
    CUTS[cut](s)
