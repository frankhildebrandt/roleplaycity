"""Calf and knee boots for both adult lasts, in wardrobe order."""

from .harbour_parts import city, dock, saddlery


CUTS = {
    48: dock.turnover,
    49: dock.pull_on,
    50: dock.sailing,
    51: saddlery.harness,
    52: city.lace_up,
    53: city.bias,
    54: saddlery.field,
    55: dock.trekking,
    56: city.platform,
    57: saddlery.moccasin,
}


def build(s, cut):
    """Use cropped shins and tuck the entire closed shaft under long trousers."""
    s.open, s.shaft = False, True
    CUTS[cut](s)
