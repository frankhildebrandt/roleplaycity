"""Attach the short swim skirt and its opaque lining to the same leg loops as the dresses."""

import numpy as np

from dresses.cuts import Cut
from dresses.lining import lining
from dresses.shell import loops
from dresses.skirt import Skirt
from underwear.panels import BAND
from swimwear.tailor import EDGE


def drape(shell, model, number):
    """Continue the folded waist into pleats, then close the underside directly onto both thighs."""
    cut = Cut("tennis", "vee", 0, 0.716, 0.268, 12, 0.010)
    values = np.vstack(shell.rows)
    waist = min(loops(np.vstack(shell.faces)), key=lambda ring: values[ring, 1].mean())
    skirt = Skirt(model, cut, values[waist])
    start = len(shell.trim)
    hem = skirt.sew(shell, waist)[-1]
    for i in range(start, len(shell.trim)):
        shell.trim[i] = np.where(shell.trim[i] == BAND, EDGE, shell.trim[i])
    lining(model, shell, hem, cut, number)
    for section in ("meshes", "nodes", "materials"):
        legs = model.library.document[section][-1]
        assert legs["name"] == f"dressLegs{number}"
        legs["name"] = f"swimLegs{number}"
