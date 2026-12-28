"""Sielkant ankle boots, raised sandals and platforms for both adult lasts."""

from .platforms_parts import ankle, boots, club, folds, sandals

CUTS = {
    83: ankle.slant,
    84: ankle.porthole,
    85: ankle.tide,
    86: boots.piles,
    87: boots.gable,
    88: boots.puffer,
    89: sandals.sandbar,
    90: sandals.port,
    91: sandals.gate,
    92: sandals.beacon,
    93: folds.storm,
    94: club.ferry,
    95: club.lock,
    96: folds.spiral,
    97: club.spotlight,
}


def build(s, cut):
    """Keep skin through the open uppers and fold tall collars under trousers."""
    s.open = cut in (89, 90, 91, 92, 94, 95, 97)
    s.shaft = cut not in (89, 92, 94, 95)
    CUTS[cut](s)
