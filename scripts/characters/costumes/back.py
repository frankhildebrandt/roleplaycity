"""Square sailor flap, baldric and braces fitted to the back panel."""

import numpy as np

from complexion import fade
from dresses.applique import Surface

from .fabric import ACCENT, BAND, PEARL, PRINT


def decorate(shell, block, style):
    """Project the three harness patterns onto the back of the fitted garment."""
    if style not in ("sailor", "pirate", "clock"):
        return
    back = Surface(shell, back=True)
    shoulder, waist = block.shoulder, block.waist
    if style == "sailor":
        x = np.linspace(-0.129, 0.129, 17)
        top = shoulder - 0.043 + 0.069 * fade(0.035, 0.091, abs(x))
        bottom = np.full_like(x, shoulder - 0.170)
        back.patch(np.column_stack((x, top)), np.column_stack((x, bottom)), ACCENT, 0.008, 9)
        for side in (-1, 1):
            path = np.linspace([0.118 * side, shoulder + 0.021], [0.118 * side, shoulder - 0.160], 9)
            back.tape(path, 0.006, PRINT, 0.011)
        back.tape(np.column_stack((x * 0.93, bottom + 0.010)), 0.006, PRINT, 0.011)
    elif style == "pirate":
        path = np.linspace([0.102, shoulder], [-0.111, waist + 0.020], 18)
        back.tape(path, 0.050, ACCENT, 0.010)
        back.tape(path + [0.017, 0], 0.006, BAND, 0.013)
    elif style == "clock":
        for side in (-1, 1):
            path = np.linspace([side * 0.111, shoulder + 0.018], [-side * 0.082, waist + 0.016], 17)
            back.tape(path, 0.034, ACCENT, 0.010 + side * 0.002)
        h = waist + (shoulder - waist) * 0.45
        back.tape(np.linspace([-0.032, h], [0.032, h], 5), 0.042, PEARL, 0.016)
