"""Klinkertritt footwear from the working harbour to the club district."""

from .quarter_parts import night, street, yard

CUTS = {
    149: yard.deck,
    150: yard.welder,
    151: night.creeper,
    152: street.mended,
    153: street.court,
    154: night.kiltie,
}


def build(s, cut):
    """Crop the sock inside the three raised shafts and keep every collar tuckable."""
    s.shaft = cut in (149, 150, 153)
    CUTS[cut](s)
