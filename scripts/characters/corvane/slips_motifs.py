"""Outlines of the panels, windows and seams that single briefs are known for, in millimetres."""

import numpy as np


def meet(*distances):
    """Overlap several shapes that are negative inside."""
    return np.maximum.reduce(distances)


def rounded(*distances, radius=5):
    """Overlap several shapes like meet, with soft corners."""
    return radius * np.logaddexp.reduce(np.array(distances) / radius)


def middle(v):
    return v["x"]


def tall(v):
    return v["y"]


def belly(v):
    """Measure from the centre front, far away from the back."""
    return abs(v["x"]) + 200 * v["back"]


def spine(v):
    """Measure from the centre back, far away from the front."""
    return abs(v["x"]) + 200 * (1 - v["back"])


def outside(v):
    """Leave out the seam between the legs."""
    return v["y"] > -86


def hips(v):
    """Select the cloth beside both hip seams."""
    return abs(v["x"]) - 100


def below(depth):
    """Follow the waist at a depth. The line is negative above it."""
    return lambda v: v["rise"] - depth


def beside(x, slope=0.0):
    """Lead a line down both sides of the centre."""
    return lambda v: abs(v["x"]) - x - slope * v["y"]


def lens(v):
    """Open the hip between waistband and leg in the shape of a leaf."""
    return meet(abs(v["side"]) - 27 + 0.010 * (v["y"] - 38)**2, 22 - v["rise"], 20 - v["hem"], 60 - abs(v["x"]))


def lattice(v):
    """Free the hips around the narrow bands of a Tai slip."""
    return rounded(99 - abs(v["x"]) + 0.2 * v["y"], 9 - v["rise"], 7 - v["hem"])


def keyhole(v):
    """Draw a drop below the navel that narrows towards the waistband."""
    height = v["y"] - 54
    return np.hypot(v["x"] / np.interp(height, [-25, 25], [1.0, 0.45]), 0.84 * height) - 21 + 300 * v["back"]


def slit(v):
    """Open the centre back in a narrow triangle that points down."""
    return meet(abs(v["x"]) - 0.62 * (v["y"] - 8), 15 - v["rise"], 200 * (0.5 - v["back"]))


def bib(v):
    """Run a sailor front from the waistband towards the legs."""
    return 66 + 0.10 * v["y"] - abs(v["x"])


def forked(v):
    """Lead one seam down from the waistband and fork it towards both legs."""
    return abs(v["x"]) - 0.62 * np.maximum(0, 12 - v["y"])


def fly(v):
    """Curve the edge of a side fly from the waistband to the centre."""
    return v["x"] + 34 - 62 * np.clip((14 - v["y"]) / 70, 0, 1)**1.6


def pocket(v):
    """Outline a patch pocket with round corners on one front hip."""
    x, y = abs(v["x"] - 76) - 18, abs(v["y"] - 12) - 16
    return np.hypot(np.maximum(0, x), np.maximum(0, y)) - 9 + np.minimum(0, np.maximum(x, y))


def lifted(v):
    """Curve a firm support below each half of the seat. Negative on the support."""
    return v["y"] + 62 - 0.0075 * (np.minimum(abs(v["x"]), 125) - 62)**2


def seat(v):
    """Weight the volume of the seat."""
    return np.exp(-((abs(v["x"]) - 68) / 42)**2 - (v["y"] / 44)**2) * v["back"]


def bulge(v):
    """Weight a softly shaped front panel."""
    return np.exp(-(v["x"] / 34)**2 - ((v["y"] + 30) / 38)**2) * (1 - v["back"])


def ray(angle):
    """Draw a pintuck that fans out from the middle of the waistband."""
    return lambda v: abs(v["x"]) * np.cos(angle) - (112 - v["y"]) * np.sin(angle)


def corset(v):
    """Curve a firm panel from the hip across the lower belly."""
    return np.hypot(abs(v["x"]) - 158, 0.75 * (v["y"] - 18)) - 104


def princess(v):
    """Curve a side panel from the waistband into the leg."""
    return 56 + 0.0022 * (v["y"] - 40)**2 - abs(v["x"])


def shell(v):
    """End a yoke in wide arches all around the hip. Negative above the edge."""
    return v["rise"] - 38 - 20 * abs(np.cos(9 * v["round"] / 300))


def folded(v):
    """Turn the waist down into a flap that dips towards both centres. Negative on the flap."""
    return v["rise"] - 30 - 26 * np.maximum(0, 1 - abs(v["x"]) / 150)


def wrapped(v):
    """Curve the upper half of a wrap from one hip to the other leg."""
    return 0.80 * v["x"] - v["y"] + 26 - 0.0022 * (v["x"] - 60)**2


def slanted(v):
    """Lead a placket diagonally from the hip to the centre."""
    return 0.9 * (v["x"] - 44 - 0.5 * v["y"])


def gusset(v):
    """Widen the absorbent layer from the crotch towards the seat, with a round upper end."""
    half = 42 + 0.16 * v["back"] * np.maximum(0, v["y"] + 100)
    return np.hypot(v["x"], np.maximum(0, v["y"] + 22 - 48 * v["back"])) - half
