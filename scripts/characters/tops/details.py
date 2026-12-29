"""Attach the individual trims after the shared fit and before exporting the skin."""

import numpy as np

from dresses.applique import Surface
from dresses.details import bow, line, placket, pocket
from layers_trim import Facing
from underwear.panels import BAND, CLOTH, STITCH

from . import fashion, halters, shirts, sport
from .hardware import brooch, eyelet, lacing, sail, stays
from .volume import collar, peplum


def sailor(front, y):
    """Fold a broad sailor collar into a narrow tie, with a second stripe down each side."""
    for side in (-1, 1):
        inside = line([side * 0.089, y - 0.002], [side * 0.003, y - 0.072])
        outside = line([side * 0.139, y + 0.003], [side * 0.004, y - 0.157])
        front.patch(inside, outside, BAND, 0.007, 6)
        front.tape(0.20 * inside + 0.80 * outside, 0.006, STITCH, 0.010)
        front.tape(line([side * 0.003, y - 0.137], [side * 0.026, y - 0.219]), 0.016, BAND, 0.012)
    front.button(0, y - 0.137, 0.014, 0.016)


def wrap(front, y):
    """Cross the V with a single overlapping panel and gather the waist at a side clasp."""
    t = np.linspace(0, 1, 24)
    edge = np.column_stack((0.102 * t, y - 0.083 - 0.165 * t + 0.011 * np.sin(t * np.pi)))
    fold = edge - np.column_stack((0.016 + 0.024 * np.sin(t * np.pi), 0.015 * (1 - t)))
    front.patch(fold, edge, CLOTH, 0.006, 5)
    front.tape(edge, 0.014, BAND, 0.009)
    front.tape(fold, 0.004, STITCH, 0.007)
    sash = line([-0.122, y - 0.242], [0.102, y - 0.248], 24)
    sash[:, 1] += 0.014 * np.sin(np.pi * t)
    front.tape(sash, 0.013, BAND, 0.008)
    brooch(front, 0.098, y - 0.244, 0.027)


def folds(front, y, style):
    """Gather the bandeau into a centre clasp or drape a pair of scoops across the loop."""
    if style == "bandeau":
        for side in (-1, 1):
            for sign in (-1, 1):
                inner = line([side * 0.007, y - 0.135], [side * 0.112, y - 0.14 + sign * 0.033])
                outer = inner + [0, sign * 0.017]
                front.patch(inner, outer, BAND, 0.006)
        eyelet(front, 0, y - 0.136, 0.022, 0.012)
        front.tape(line([0, y - 0.087], [0, y - 0.184]), 0.015, STITCH, 0.010)
        return
    t = np.linspace(-1, 1, 25)
    for i in range(2):
        edge = np.column_stack((0.093 * t, y - 0.044 - (0.074 + i * 0.063) * (1 - t**2)))
        front.patch(edge, edge + [0, -0.026], CLOTH, 0.009 + i * 0.004, 4)
        front.tape(edge + [0, -0.025], 0.006, BAND, 0.012 + i * 0.004)


def hoodie(front, y):
    """Sew a trapezoid pouch and two individual drawstrings to the hooded vest."""
    edge = line([0, y - 0.244], [0, y - 0.371], 14)
    edge[:, 0] = np.interp(np.arange(14), [0, 9, 13], [0.063, 0.121, 0.121])
    front.patch(edge * [-1, 1], edge, CLOTH, 0.009, 17)
    for side in (-1, 1):
        outer = edge * [side, 1]
        front.tape(outer, 0.011, BAND, 0.012)
        x = side * 0.044
        end = [side * 0.061, y - 0.162 + 0.018 * side]
        front.tape(line([x, y - 0.037], end), 0.006, BAND, 0.012)
        eyelet(front, x, y - 0.037, 0.006, 0.013)
        front.button(*end, 0.005, 0.012)
    front.tape(line([-0.065, y - 0.244], [0.065, y - 0.244]), 0.008, STITCH, 0.013)


def decorate(shell, block, cut, piece):
    """Use the same measurements for both rigs and project them onto their own cloth."""
    style, y = cut.style, block.shoulder
    front = Surface(shell) if style == "hood" else Facing(shell)
    if style == "laceup":
        lacing(front, y)
    elif style == "bodice":
        placket(front, y - 0.075, y - 0.354, 7)
        for side in (-1, 1):
            front.tape(line([side * 0.106, y - 0.074], [side * 0.042, y - 0.347], 21), 0.010, BAND)
            front.button(side * 0.106, y - 0.075, 0.010, 0.009)
    elif style == "gothic":
        stays(front, y)
    elif style == "sailor":
        sailor(front, y)
    elif style == "wrap":
        wrap(front, y)
    elif style == "bias":
        for offset in (0.019, 0.051, 0.083):
            path = line([0.097, y - 0.018], [-0.112, y - 0.105 - offset], 21)
            front.tape(path, 0.006, BAND, 0.007)
        brooch(front, 0.100, y - 0.021, 0.025)
    elif style in ("bandeau", "loop"):
        folds(front, y, style)
    elif style == "muscle":
        sail(front, 0.075, y - 0.126)
    elif style == "racer":
        front.tape(line([0, y - 0.024], [0, y - 0.098]), 0.012, STITCH)
        eyelet(front, 0, y - 0.049, 0.009)
    elif style == "fisher":
        placket(front, y - 0.013, y - 0.185, 4)
        pocket(front, 0.088, y - 0.116, 0.075)
        sail(front, 0.088, y - 0.162)
    elif style == "hood":
        hoodie(front, y)
    elif style == "blouse":
        placket(front, y - 0.076, y - 0.330, 6)
        bow(front, 0, y - 0.101, 1.17)
    elif style == "peplum":
        peplum(shell, y)
        brooch(front, -0.081, y - 0.299, 0.030)
    elif style == "bell":
        for a in range(5):
            x = 0.023 + 0.019 * a
            front.button(x, y - 0.014 - 0.011 * a, 0.007)
    elif style in ("jersey", "run", "track"):
        sport.decorate(front, y, style)
    elif style in ("scoop", "heart", "surplice", "shirt", "lapel"):
        shirts.decorate(front, y, style)
    elif style.startswith("halter_"):
        halters.decorate(front, y, style, piece)
    else:
        fashion.decorate(front, y, style, piece)
    if style in ("fisher", "hood", "bell", "track"):
        collar(shell, style, y)
