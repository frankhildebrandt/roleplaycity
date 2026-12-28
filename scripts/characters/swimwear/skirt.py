"""Attach the short swim skirt and its opaque lining to the same leg loops as the dresses."""

import numpy as np

from dresses.cuts import Cut
from dresses.lining import hemline, shorts
from dresses.shell import loops
from dresses.skirt import Skirt
from underwear.panels import BAND
from swimwear.tailor import EDGE


def drape(shell, model, number):
    """Turn the pleated hem and keep the fitted swim shorts free of its folds."""
    cut = Cut("tennis", "vee", 0, 0.716, 0.268, 12, 0.010)
    values = np.vstack(shell.rows)
    waist = min(loops(np.vstack(shell.faces)), key=lambda ring: values[ring, 1].mean())
    skirt = Skirt(model, cut, values[waist])
    start = len(shell.trim)
    hem = skirt.sew(shell, waist)[-1]
    for i in range(start, len(shell.trim)):
        shell.trim[i] = np.where(shell.trim[i] == BAND, EDGE, shell.trim[i])
    hemline(shell, hem)
    shorts(model, shell, f"swimLegs{number}")
