"""Klint skirts, with the waist seam and seated lap weights of the separate skirt library."""

from functools import partial

import numpy as np

from bottoms.hardware import Mount
from bottoms.night_shorts import fringe
from bottoms.night_trim import chain, sample
from complexion import fade
from dresses.couture import lacing
from dresses.details import bow, placket
from dresses.shell import loops
from skirts.cuts import Cut
from skirts.details import overlap, pleats
from underwear.panels import BAND, STITCH
from workshop.saumsprung import pocket, skirts as bake
from workshop.trim import panel


# Block, hem height, half-width, fold count and depth. The last three measurements
# set the bias lift, number of scallops and scallop height in millimetres.
CUTS = {
    25: (Cut("sheath", 0.438, 0.202, 5, 0.004, 0.004), 9, 0, 0),
    26: (Cut("tulip", 0.482, 0.208, 9, 0.014), -25, 3, 10),
    27: (Cut("pleats", 0.312, 0.232, 19, 0.015), 0, 0, 0),
    28: (Cut("chiffon", 0.374, 0.248, 13, 0.022), 28, 6, 14),
    29: (Cut("heart", 0.186, 0.273, 8, 0.035), 0, 8, 22),
    30: (Cut("slit", 0.259, 0.227, 6, 0.017), 36, 0, 0),
    31: (Cut("evening", 0.155, 0.270, 11, 0.033), -18, 11, 11),
    32: (Cut("club", 0.722, 0.211, 7, 0.011), 21, 4, 9),
    33: (Cut("kilt", 0.615, 0.243, 17, 0.020), -23, 0, 0),
    34: (Cut("zip", 0.669, 0.208, 5, 0.006), 32, 0, 0),
    35: (Cut("lace", 0.492, 0.232, 10, 0.019), -36, 5, 18),
    36: (Cut("cargo", 0.566, 0.228, 5, 0.008, 0.009), 19, 0, 0),
    37: (Cut("voltage", 0.536, 0.249, 15, 0.022), -44, 3, 19),
    38: (Cut("buttons", 0.361, 0.232, 8, 0.012), 0, 4, 11),
    39: (Cut("denim", 0.683, 0.213, 6, 0.007), -12, 9, 5),
    40: (Cut("tennis", 0.662, 0.242, 20, 0.016), 0, 2, 14),
    41: (Cut("counter", 0.449, 0.220, 6, 0.011, 0.009), 0, 0, 0),
    42: (Cut("circle", 0.527, 0.283, 13, 0.030), 0, 6, 12),
    43: (Cut("swing", 0.362, 0.289, 10, 0.032), 31, 5, 19),
    44: (Cut("circle", 0.428, 0.253, 8, 0.019), -13, 8, 7),
    45: (Cut("wrap", 0.646, 0.232, 7, 0.014), 22, 3, 8),
    46: (Cut("tiered", 0.164, 0.273, 16, 0.027), 13, 8, 16),
    47: (Cut("fan", 0.436, 0.258, 11, 0.028), 106, 2, 24),
    48: (Cut("points", 0.323, 0.249, 12, 0.030), -43, 6, 29),
}


def turn(shell, waist, index):
    """Shape the free edge and its return together, leaving the fitted yoke untouched."""
    cut, bias, lobes, height = CUTS[index]
    x, y, z = shell.rows[0][:, :3].T
    angle = np.arctan2(x, -z - 0.025)
    fall = fade(0.085, waist.hip * (1 - cut.hem), waist.hip - y)
    y += fall * 0.001 * (bias * np.sin(angle) + height * np.cos(lobes * angle))
    if index == 39:
        hem = min(loops(shell.faces[0]), key=lambda edge: y[edge].mean())
        rim = shell.rows[0][hem]
        roots = sample(np.vstack((rim, rim[0])), np.arange(124) / 124)
        centre = rim[:, :3].mean(axis=0)
        for i, root in enumerate(roots):
            fringe(shell, root, centre, i)


def clasp(front, hip, x, depth, width):
    """Fold a tab through a brass frame on the hip."""
    strap = np.linspace([x, hip - depth], [x - np.sign(x) * width, hip - depth - 0.020], 13)
    front.tape(strap, 0.025, BAND, 0.005, 4)
    Mount(front, strap[7], 0.009).buckle(12, 14)
    front.button(*strap[2], 0.004, 0.007)


def finish(shell, waist, index):
    turn(shell, waist, index)
    hip = waist.hip
    with panel(shell, waist.pattern) as front:
        if index in (25, 27, 40):
            for side in (-1, 1):
                end = {25: (0.068, 0.262), 27: (0.139, 0.121), 40: (0.005, 0.089)}[index]
                dart = np.linspace([0.113 * side, hip - 0.019], [side * end[0], hip - end[1]], 19)
                front.tape(dart, 0.005 if index == 25 else 0.015, BAND)
        if index in (26, 30, 47):
            pin = {26: 0.093, 30: -0.119, 47: -0.078}[index]
            pleats(front, [pin, hip - 0.095], np.array([-pin, hip - 0.040]))
            overlap(front, [pin, hip - 0.095], [-pin, hip - 0.333], pin * 0.48)
        if index in (28, 31, 42, 44, 45, 46):
            x = {28: 0, 31: -0.072, 42: 0.087, 44: -0.063, 45: 0.098, 46: -0.094}[index]
            if index == 45:
                overlap(front, [x, hip - 0.064], [-0.137, hip - 0.287], 0.068)
            bow(front, x, hip - 0.059, 0.95 if index in (28, 42, 45) else 0.73)
        if index in (29, 32, 35, 48):
            length = {29: 0.117, 32: 0.129, 35: 0.234, 48: 0.188}[index]
            lacing(front, hip - 0.032, hip - length, 0.046, 7 if index == 35 else 4)
        if index in (33, 37, 48):
            chain(front, [-0.135, hip - 0.038], [0.025, hip - 0.062])
        if index in (25, 33, 37, 43):
            clasp(front, hip, 0.137, 0.035, 0.102)
            if index == 37:
                clasp(front, hip, 0.126, 0.094, 0.085)
        if index in (34, 36, 39):
            length = {34: 0.267, 36: 0.157, 39: 0.092}[index]
            front.zipper(np.linspace([0.081 if index == 34 else 0, hip - 0.019], [0, hip - length], 23))
        if index in (36, 38, 39, 41):
            width, depth = {36: (0.124, 0.154), 38: (0.092, 0.105),
                            39: (0.091, 0.092), 41: (0.118, 0.206)}[index]
            for side in (-1, 1):
                pocket(front, [0.107 * side, hip - 0.051], side, width, depth)
        if index in (38, 41, 44):
            placket(front, hip - 0.012, hip - (0.392 if index == 38 else 0.198), 7 if index == 38 else 4)
        if index == 41:
            for x in (0.082, 0.11):
                front.tape(np.linspace([x, hip - 0.099], [x, hip - 0.255], 13), 0.005, STITCH, 0.006)
    if index in (25, 27, 29, 31, 40, 43, 46):
        with panel(shell, waist.pattern, 180) as back:
            if index in (29, 31, 43):
                placket(back, hip - 0.017, hip - 0.217, 8)
            else:
                back.zipper(np.linspace([0, hip - 0.016], [0, hip - 0.141], 14))


def skirts(model):
    bake(model, ((i, cut, partial(finish, index=i)) for i, (cut, *_) in CUTS.items()))
