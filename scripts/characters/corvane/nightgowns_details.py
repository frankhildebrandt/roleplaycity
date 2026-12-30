"""Look up the trims of each nightgown and the seams that are cut into its bodice."""

import numpy as np

from underwear.panels import BAND

from .nightgowns_classic import TRIMS as CLASSIC
from .nightgowns_playful import TRIMS as PLAYFUL
from .nightgowns_romantic import TRIMS as ROMANTIC

DETAILS = dict(enumerate((*CLASSIC, *PLAYFUL, *ROMANTIC), 121))


def raglan_lines(piece):
    """Separate the sleeves from the neck down."""
    v = piece.values
    piece.cut(74 + 0.73 * (v["drop"] + 10) - abs(v["x"]), BAND)


def chest_lines(piece):
    """Set one stripe across the chest."""
    piece.seam(piece.values["drop"] - 145, 34, BAND)


def quilt_lines(piece):
    """Continue the patches of the skirt over the bodice."""
    v = piece.values
    distance = 40 * np.sin((v["x"] + 36) * np.pi / 72) * np.sin((v["drop"] + 26) * np.pi / 72)
    distance[abs(distance) < 3] = 0
    piece.cut(distance, BAND)


LINES = {132: raglan_lines, 145: chest_lines, 159: chest_lines, 169: quilt_lines}
