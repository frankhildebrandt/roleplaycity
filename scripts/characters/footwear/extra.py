"""Additional pairs, in the same permanent order as Footwear.names."""

from .extra_parts import boots, daily, evening, sport, stage

CUTS = {
    32: daily.mary_jane,
    33: daily.monk,
    34: daily.clog,
    35: daily.slipper,
    36: sport.climbing,
    37: sport.trainer,
    38: sport.platform,
    39: boots.high_top,
    40: boots.biker,
    41: boots.spats,
    42: evening.heart,
    43: evening.bow,
    44: evening.dance,
    45: stage.fan,
    46: stage.laced,
    47: stage.flower,
}


def build(s, cut):
    """Keep the full foot on open cuts and tuck tall trims like boot shafts."""
    s.open = cut in (32, 34) or cut >= 42
    s.shaft = cut in (39, 40, 41, 45, 46)
    CUTS[cut](s)
