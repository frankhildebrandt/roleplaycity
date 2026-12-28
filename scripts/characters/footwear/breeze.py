"""Prielklee sandals, in permanent wardrobe order for both adult rigs."""

from .breeze_parts import beach, craft, shore, trail

CUTS = {
    132: beach.plait,
    133: beach.toe_ring,
    134: beach.bias_mule,
    135: beach.wood,
    136: trail.trek,
    137: trail.fisherman,
    138: trail.water,
    139: trail.runner,
    140: craft.knot,
    141: craft.foam,
    142: craft.basket,
    143: craft.wings,
    144: shore.sunburst,
    145: shore.espadrille,
    146: shore.scallop,
    147: shore.pendant,
}


def build(s, cut):
    """Keep the complete foot and draw the high ankle straps inside fitted trousers."""
    s.open = True
    s.shaft = cut in (143, 147)
    CUTS[cut](s)
