"""Boot patterns for the adult footwear catalogue."""

from .boots_parts import leather, utility
from .boots_parts.polar import polar

NAMES = {
    12: "Friesenstiefel",
    13: "Arbeitsschuh",
    14: "Wanderstiefel",
    15: "Chelsea-Boot",
    16: "Westernstiefel",
    17: "Reitstiefel",
    18: "Schnürstiefel",
    19: "Stiefelette",
    20: "Polarstiefel",
}

CUTS = {
    12: utility.rain,
    13: utility.safety,
    14: utility.hiking,
    15: leather.chelsea,
    16: leather.western,
    17: leather.riding,
    18: utility.combat,
    19: leather.ankle,
    20: polar,
}


def build(s, cut):
    """Make one boot. The wardrobe baker fits, mirrors and rigs the pair."""
    CUTS[cut](s)
