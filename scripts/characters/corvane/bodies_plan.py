"""The entry of one body in the tables of cuts and the leg lines that several of them share."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from corvane.bodies_lines import brief


class Body(NamedTuple):
    """Two drafts, then steps for both halves, the upper and the lower one, and loose trim for each half."""

    top: object
    bottom: object
    both: tuple = ()
    upper: tuple = ()
    lower: tuple = ()
    collar: tuple = ()
    skirt: tuple = ()


def classic(**finish):
    """Cut a leg line of medium height."""
    return brief(((-65, 60), (0, 104)), ((-65, 74), (0, 128)), 42, **finish)


def high(**finish):
    """Cut a leg line that rises over the hip."""
    return brief(((-65, 48), (0, 74), (60, 118)), ((-65, 52), (0, 94), (60, 134)), 92, **finish)


def full(**finish):
    """Cut a low leg line with a wide seat."""
    return brief(((-65, 72), (-30, 118)), ((-65, 100), (-30, 148)), -8, **finish)


def behind(v):
    """Grow from the side seam towards the back, to keep a detail on the front."""
    return 400 * fade(0.35, 0.85, v["rear"])


def ahead(v):
    """Region in front of both side seams."""
    return 200 * (v["rear"] - 0.30)


def waist(v):
    """Push the edge of a side panel round the flank at the waist. Trousers only continue the main cloth there."""
    return 0.02 * np.maximum(0, 90 - abs(v["h"] - 150))**2


def front(v, distance):
    """Keep a detail in front of the side seams."""
    return distance + behind(v)


def back(v, distance):
    """Keep a detail behind the side seams."""
    return distance + 400 * fade(0.65, 0.15, v["rear"])
