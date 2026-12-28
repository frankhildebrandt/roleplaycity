"""Small fittings pinned to the finished fabric, including rear fasteners and the pocket."""

import numpy as np

from dresses.applique import Surface
from dresses.bindings import shifted
from dresses.details import bow, line, pocket
from dresses.shell import loops, unit
from tops.hardware import eyelet
from underwear.panels import BAND, BUTTON, CLOTH, STITCH
from swimwear.cords import lacing, tie
from swimwear.tailor import EDGE


def collar(shell, shoulder):
    """Turn a short, tapered neoprene seal around the base of the neck."""
    values = shell.rows[0]
    neck = max(loops(shell.faces[0]), key=lambda ring: values[ring, 1].mean())
    edge = values[neck]
    for _ in range(3):
        edge = (np.roll(edge, 1, axis=0) + 2 * edge + np.roll(edge, -1, axis=0)) / 4
    x, y, z = edge[:, :3].T
    radial = unit(np.column_stack((x, np.zeros_like(y), z + 0.021)))
    rim = shifted(edge, -0.006 * radial)
    rim[:, 1] = shoulder + 0.052 + 0.22 * (y - shoulder)
    roll = shifted(rim, 0.003 * radial + [0, -0.006, 0])
    seam = shifted(edge, 0.009 * radial + [0, -0.004, 0])
    shell.facing([rim, roll, seam], [EDGE, CLOTH], shifted(edge, -0.006 * radial))


def sunrise(front, x, y, span):
    """Embroider a rising sun and two offset waves in the contrast yarn."""
    front.button(x - span * 0.19, y + span * 0.29, span * 0.18)
    for shift in (0, 0.27):
        t = np.linspace(-1 + shift, 1 - shift, 14)
        wave = 0.12 * np.sin(3.4 * t + shift) - shift
        front.tape(np.column_stack((x + span * t, y + span * wave)), span * 0.13, EDGE)


def zip_tape(surface, top, length):
    """Follow the body along the zip, with a folded tape, contrasting teeth and pull."""
    path = line([0, top], [0, top - length], round(95 * length))
    surface.tape(path, 0.021, STITCH)
    surface.tape(path, 0.005, EDGE, 0.006)
    surface.tape(line([0, top - 0.006], [0.009, top - 0.034], 4), 0.009, BUTTON, 0.010)
    eyelet(surface, 0.010, top - 0.041, 0.008, 0.012)


def drawcord(front, y):
    """Tie both ends around the centre of the waistband, with a crimp on each tip."""
    for side in (-1, 1):
        eyelet(front, side * 0.022, y, 0.006)
        front.tape(line([0, y - 0.009], [side * 0.023, y], 4), 0.006, BAND, 0.009)
        t = np.linspace(0, 1, 9)
        x = side * (0.008 * t + 0.009 * np.sin(4 * t))
        cord = np.column_stack((x, y - 0.009 - (0.065 + 0.009 * side) * t))
        front.tape(cord, 0.005, EDGE, 0.009)
        front.tape(cord[-2:], 0.007, BUTTON, 0.012)
    front.button(0, y - 0.009, 0.006, 0.011)


def decorate(shell, block, cut, *, top=True, bottom=True):
    """Project hardware only onto the half being sewn. Preserve the order of the original sets."""
    front = Surface(shell)
    hip, style = block.hip, cut.style
    if top:
        upper_details(front, shell, block, style)
    if not bottom:
        return
    if style == "race":
        sunrise(front, -0.101, hip - 0.187, 0.034)
    elif style == "square":
        for side in (-1, 1):
            for height in (0.047, 0.081, 0.121):
                front.button(side * 0.082, hip + height, 0.008)
    elif style == "board":
        drawcord(front, hip + 0.059)
        pocket(Surface(shell, back=True), 0.083, hip - 0.036, 0.091)
    elif style in ("laced", "string"):
        x, rise, size = (0.125, 0.047, 0.84) if style == "laced" else (0.130, 0.061, 0.92)
        for side in (-1, 1):
            tie(front, side * x, hip + rise, size)


def upper_details(front, shell, block, style):
    shoulder, hip = block.shoulder, block.hip
    if style == "pool":
        sunrise(front, 0.072, shoulder - 0.147, 0.033)
    elif style == "bias":
        eyelet(front, 0.100, shoulder - 0.008, 0.018)
    elif style == "triangle":
        eyelet(front, 0, shoulder - 0.184, 0.010)
        back = Surface(shell, back=True)
        for x in (-0.010, 0.010):
            back.tape(line([x, shoulder - 0.169], [x, shoulder - 0.198], 5), 0.007, BUTTON)
    elif style == "bandeau":
        eyelet(front, 0, shoulder - 0.145, 0.025)
    elif style == "racer":
        sunrise(front, 0, shoulder - 0.087, 0.034)
    elif style == "retro":
        bow(front, 0, shoulder - 0.124, 0.58)
    elif style == "tank":
        sunrise(front, 0, shoulder - 0.160, 0.055)
    elif style == "dress":
        bow(front, -0.083, hip + 0.151, 0.65)
    elif style == "brief":
        sunrise(front, 0.078, shoulder - 0.176, 0.027)
    elif style == "boxer":
        zip_tape(front, shoulder - 0.040, 0.134)
    elif style == "board":
        sunrise(front, 0, shoulder - 0.157, 0.068)
    elif style == "guard":
        zip_tape(front, shoulder - 0.009, 0.158)
        sunrise(front, -0.068, shoulder - 0.124, 0.032)
    elif style == "shorty":
        zip_tape(front, shoulder - 0.012, 0.372)
    elif style == "surf":
        sunrise(front, 0.066, shoulder - 0.187, 0.035)
        zip_tape(Surface(shell, back=True), shoulder + 0.006, 0.382)
    elif style == "laced":
        lacing(front, shoulder)
    elif style == "slim":
        tie(front, 0, shoulder - 0.136, 0.68)
