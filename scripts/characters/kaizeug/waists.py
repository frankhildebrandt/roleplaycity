"""Measure the front fasteners that stand proud of the standard fly."""

from copy import copy

import numpy as np
from scipy.ndimage import gaussian_filter1d, maximum_filter1d

from belts.waist import Clothing, LEVELS, RAYS, Waist


def fittings(body, hip, block, cycle):
    """Measure built-in sashes, ties and buckles on the same block as the base belts."""
    extra = Clothing("bottoms-extra-" + body)
    night = Clothing("bottoms-night-" + body)
    kaje = Clothing("bottoms-kaje-" + body)

    def allowance(rise, inset, *groups):
        """Bridge loops and pleats between the strap edges while preserving the original skin weights."""
        levels = (LEVELS >= rise - 25) & (LEVELS <= rise + 26)
        lift = np.zeros(len(RAYS))
        for pack, cuts in groups:
            for cut in cuts:
                name = "bottom" + str(cut) if isinstance(cut, int) else cut
                waist = Waist(hip, pack.cloth(name), block)
                delta = (waist.rows - cycle.rows)[levels][:, :, [0, 2]]
                lift = np.maximum(lift, (delta * RAYS).sum(axis=-1).max(axis=0))
        fit = copy(cycle)
        fit.rows = cycle.rows.copy()
        lift = np.maximum(0, maximum_filter1d(lift, 7, mode="wrap") - inset / 1000)
        fit.rows[:, :, [0, 2]] += gaussian_filter1d(lift, 2.4, mode="wrap")[:, None] * RAYS
        return fit, rise

    return {
        "overLoops": allowance(36, 2.55, (extra, (25, 26, 29, 30, 42, 46)), (night, (52, 57, 60))),
        "overSash": allowance(36, 3, (extra, (33,)), (night, (58,))),
        "overChain": allowance(36, -0.85, (night, (59,))),
        "overDrape": allowance(64, -0.8, (night, (56,))),
        "lowLoops": allowance(23, 2.4, (night, (54, 55))),
        "overBoxers": allowance(49, 1, (kaje, ("overShorts9",))),
    }
