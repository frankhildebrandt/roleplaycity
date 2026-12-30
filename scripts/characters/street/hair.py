"""Fit long hair below a full-face helmet or inside a raised hood without a second scalp."""

from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from packs import library
from salon.braids import bound
from salon.mesh import Groom
from salon.skull import Skull
from salon.tails import tail


def design(skull, name, number):
    """Keep the roots under the shell. Let the lengths follow the shoulders and upper chest."""
    g = Groom(skull, seed=5000 + number)
    for sign in (-1, 1):
        if name == "helmetBraids":
            knots = [(68, -64, 18), (77, -109, -16), (87, -156, -58), (93, -223, -107),
                     (99, -289, -143), (100, -358, -158), (102, -411, -156), (111, -478, -143)]
            bound(g, np.multiply(knots, [sign, 1, 1]), 21., hint=[sign*.4, 0, -1.], chest=1., tips=147.)
        else:
            knots = [(69, 29, 0), (78, -30, -10), (82, -101, -32), (78, -156, -66),
                     (74, -229, -114), (68, -304, -164), (72, -382, -180), (65, -488, -169)]
            tail(g, np.multiply(knots, [sign, 1, 1]), 23., tip=78., locks=17, chest=1., swirl=.17)
    return g.bake()


if __name__ == "__main__":
    for body in ("male", "female"):
        print(library("street-hair", [(1, "helmetBraids"), (2, "hoodLocks")], Skull, design, body, 0))
