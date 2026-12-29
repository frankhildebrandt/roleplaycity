"""A belted laundry coverall with gathered waist, rolled sleeves and a bag of claim checks."""

import numpy as np

from bottoms.pattern import Pattern
from complexion import fade
from costumes.block import Block
from costumes.cuts import Cut
from costumes.fabric import ACCENT, BAND, PEARL, STITCH
from costumes.pack import fabric_uvs
from underwear.block import Block as LegBlock
from underwear.panels import SKIN
from workshop.coveralls import assemble, foundation, leg_shape
from workshop.trim import panel


def buckle(front, waist):
    """Double the waist belt through a rectangular slider just to the side of the zip."""
    for side in (-1, 1):
        x, y = 0.045 + side * 0.022, waist + side * 0.019
        front.tape(np.linspace([x, waist - 0.02], [x, waist + 0.02], 6), 0.004, PEARL, 0.004)
        front.tape(np.linspace([0.023, y], [0.067, y], 7), 0.004, PEARL, 0.0045)
        front.tape(np.linspace([side * 0.10, waist - 0.028], [side * 0.10, waist + 0.028], 7),
                   0.015, STITCH, 0.003)
    tail = np.linspace([0.04, waist], [-0.074, waist - 0.012], 13)
    front.tape(tail, 0.029, ACCENT, 0.005, 4)
    front.tape(np.linspace([0.043, waist - 0.019], [0.043, waist + 0.019], 6), 0.004, PEARL, 0.0065)
    front.button(*tail[-2], 0.005, 0.006)


def tickets(side):
    """Slip two staggered paper tags under the folded lip of the thigh pocket."""
    centre = side.leg(-1, 193)
    side.pad(centre, 0.123, 0.145, 0.005, STITCH, point=0.012)
    for i, tilt in enumerate((-0.013, 0.007)):
        top = centre + [0.033 - i * 0.04, 0.103 - i * 0.014]
        tag = np.linspace(top, top + [tilt, -0.049], 7)
        side.tape(tag, 0.033, ACCENT, 0.007, 5)
        side.tape(np.linspace(tag[1] - [0.011, 0], tag[1] + [0.011, 0], 4), 0.003, STITCH, 0.008)
    side.tape(np.linspace(centre + [-0.059, 0.058], centre + [0.059, 0.058], 14), 0.017, BAND, 0.009, 3)


def breast_pockets(front, shoulder):
    """Keep one flap buttoned and divide the opposite breast pocket for a laundry marker."""
    for side in (-1, 1):
        x, y = side * 0.083, shoulder - 0.176
        front.pad([x, y], 0.084, 0.111, 0.004, STITCH, point=0.012)
        if side < 0:
            front.pad([x, y + 0.039], 0.089, 0.034, 0.007, BAND, point=0.009)
            front.button(x, y + 0.028, 0.0058, 0.009)
        else:
            front.tape(np.linspace([x - 0.012, y + 0.055], [x - 0.012, y - 0.061], 10), 0.002, BAND, 0.006)
            pen = np.linspace([x - 0.029, y + 0.086], [x - 0.026, y + 0.050], 6)
            front.tape(pen, 0.012, BAND, 0.004)
            front.tape(pen[:2], 0.012, PEARL, 0.005)
            front.tape(np.linspace([x - 0.041, y + 0.053], [x + 0.041, y + 0.053], 10), 0.012, ACCENT, 0.006)


def sorting(shell, pattern, block):
    """Run the zip beneath the belt and rake each hip opening towards the side seam."""
    with panel(shell, pattern) as front:
        front.zipper(np.linspace([0, block.shoulder - 0.052], [0, block.waist + 0.023], 35))
        buckle(front, block.waist)
        breast_pockets(front, block.shoulder)
        for side in (-1, 1):
            hip = [side * 0.078, block.waist - 0.055]
            front.tape(np.linspace(hip, [side * 0.139, block.hip - 0.036], 11), 0.012, BAND, 0.003)
    with panel(shell, pattern, -48) as side:
        tickets(side)
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            path = np.linspace([0.072 * side, block.shoulder - 0.083], [0.035 * side, block.waist + 0.022], 25)
            back.tape(path, 0.003, STITCH)
        back.pad(back.leg(1, 110), 0.115, 0.132, 0.005, BAND, point=0.013)


def bake(model):
    """Gather shallow folds above a fitted belt and roll the sleeves up to the forearm."""
    block, pattern = Block(model), Pattern(LegBlock(model))
    cut = Cut(sorting, "shirt", 1.23, 0.114, 0.015, 0.016, 0)
    piece = foundation(block, cut, 24)
    leg_shape(piece, pattern, (102, 99, 86, 74, 69), cut.style)
    x, y, z = piece.points.T
    height = y - block.waist
    angle = np.arctan2(x, -z - 0.024)
    ruffle = 0.012 * np.exp(-((height - 0.058) / 0.043)**2) * (1 + 0.32 * np.sin(angle * 13))
    belt = 0.008 * np.exp(-(height / 0.035)**2)
    ease = (ruffle - belt) * fade(0.223, 0.161, abs(x)) * fade(0.167, 0.110, abs(height))
    x += ease * np.sin(angle)
    z -= ease * np.cos(angle)
    v = piece.values
    v.update(hem=1000 * (y - block.hip * cut.hem), waist=1000 * height)
    piece.cut(v["hem"], SKIN)
    piece.binding(v["hem"], 31, BAND)
    piece.binding(v["neck"], 11, STITCH)
    piece.binding(v["arm"], 45, ACCENT)
    piece.seam(v["arm"] - 50, 2.7)
    piece.seam(v["waist"], 36, ACCENT)
    piece.seam(v["hem"] - 38, 2.7)
    assemble(piece, pattern, block, cut, 24)
    fabric_uvs(model.library)
