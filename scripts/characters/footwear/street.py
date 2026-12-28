"""Sport, street and dress patterns for the two adult rigs."""

from .street_parts import casual, dress, leather, sport

NAMES = {
    2: "Laufschuh",
    3: "Hallenschuh",
    4: "Basketballschuh",
    5: "Skateschuh",
    6: "Stadtsneaker",
    7: "Mokassin",
    8: "Bootsschuh",
    9: "Pennyloafer",
    10: "Oxford",
    11: "Budapester",
}

CUTS = {
    2: sport.runner,
    3: sport.indoor,
    4: sport.basketball,
    5: casual.skate,
    6: casual.city,
    7: leather.moccasin,
    8: leather.boat,
    9: leather.penny,
    10: dress.oxford,
    11: dress.budapest,
}


def build(s, cut):
    """Build the outward-facing foot. The baker mirrors and skins the pair."""
    CUTS[cut](s)
