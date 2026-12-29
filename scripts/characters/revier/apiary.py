"""A single closed beekeeping suit. The veil remains a separately wearable mask."""

import numpy as np

from bottoms.pattern import Pattern
from complexion import fade
from costumes.block import Block, openings
from costumes.cuts import Cut
from costumes.fabric import ACCENT, BAND, PEARL, STITCH
from costumes.pack import fabric_uvs
from dresses.bindings import shifted
from dresses.shell import unit
from underwear.block import Block as LegBlock
from underwear.panels import SKIN
from workshop.coveralls import assemble, foundation, leg_shape
from workshop.trim import panel


def collar(shell, shoulder):
    """Raise a gathered, double-turned neck seal under the separate hat's lower veil."""
    rows = shell.rows[0]
    edge = rows[openings(rows[:, :3], shell.faces[0])[0]]
    x, y, z = edge[:, :3].T
    radial = unit(np.column_stack((x, np.zeros_like(y), z + 0.020)))
    gathers = 0.0016 * np.cos(14 * np.arctan2(x, -z - 0.020))
    top = shifted(edge, (0.008 + gathers)[:, None] * radial)
    top[:, 1] = shoulder + 0.093 + 0.32 * (y - shoulder - 0.029)
    lip = shifted(top, 0.005 * radial + [0, -0.003, 0])
    band = shifted(lip, [0, -0.008, 0])
    base = shifted(edge, 0.012 * radial + [0, -0.009, 0])
    inside = shifted(0.5 * (top + edge), -0.002 * radial)
    shell.facing([top, lip, band, base], [STITCH, ACCENT, BAND], inside)


def comb(view, centre, radius):
    """Link the three hexagonal cells around one common corner without doubling the edges."""
    for turn in (0, 2 * np.pi / 3, 4 * np.pi / 3):
        angles = turn + np.arange(-2, 4) * np.pi / 3
        start = np.array([np.cos(turn), np.sin(turn)])
        cells = start + np.column_stack((np.cos(angles), np.sin(angles)))
        path = centre + radius * cells
        for a, b in zip(path, path[1:]):
            view.tape(np.linspace(a, b, 5), radius * 0.18, ACCENT, 0.0024)


def apiary(shell, pattern, block):
    """Bring a storm flap up to the collar and bind a narrow hive-tool sleeve into the leg pocket."""
    with panel(shell, pattern) as front:
        path = np.linspace([0, block.shoulder + 0.021], [0, block.hip + 0.011], 53)
        front.zipper(path)
        front.tape(path + [0.014, 0], 0.016, STITCH, 0.003)
        for side in (-1, 1):
            slit = np.linspace([side * 0.087, block.waist - 0.043], [side * 0.135, block.hip - 0.039], 14)
            front.tape(slit, 0.014, BAND, 0.0028)
        comb(front, np.array([-0.081, block.shoulder - 0.132]), 0.022)
        pocket = [0.083, block.shoulder - 0.162]
        front.pad(pocket, 0.093, 0.118, 0.004, point=0.012)
        front.pad(np.add(pocket, [0, 0.045]), 0.097, 0.032, 0.006, ACCENT, point=0.010)
        front.button(*np.add(pocket, [0, 0.034]), 0.0062, 0.007)
    with panel(shell, pattern, 180) as back:
        comb(back, np.array([0, block.shoulder - 0.140]), 0.048)
    with panel(shell, pattern, 48) as view:
        at = view.leg(1, 211)
        view.pad(at, 0.121, 0.155, 0.005, point=0.014, follow=1)
        slot = np.linspace(at + [0.018, 0.074], at + [0.014, -0.082], 19)
        view.tape(slot, 0.004, BAND, 0.007)
        blade = np.linspace(at + [0.042, 0.129], at + [0.038, 0.068], 8)
        view.tape(blade, 0.017, PEARL, 0.005)
        view.tape(np.linspace(blade[0] - [0.023, 0], blade[0] + [0.011, 0], 5), 0.010, PEARL, 0.006)
        view.tape(np.linspace(at + [-0.054, 0.074], at + [0.055, 0.074], 12), 0.015, ACCENT, 0.008)
    collar(shell, block.shoulder)


def gather(piece, block, pattern):
    """Let the jacket blouse over the elastic and taper trouser folds into a narrow ankle cuff."""
    v = piece.values
    x, y, z = piece.points.T
    height = y - block.waist
    angle = np.arctan2(x, -z - 0.024)
    pleats = 0.015 * np.exp(-((height - 0.063) / 0.042)**2) * (1 + 0.36 * np.sin(angle * 15))
    elastic = 0.009 * np.exp(-(height / 0.030)**2)
    ease = (pleats - elastic) * fade(0.223, 0.161, abs(x)) * fade(0.158, 0.117, abs(height))
    x += ease * np.sin(angle)
    z -= ease * np.cos(angle)
    cx, cz = pattern.axis(v["depth"])
    fold = 0.19 * np.exp(-((v["hem"] - 88) / 48)**2) * (1 + 0.31 * np.cos(8 * v["arc"]))
    x += fold * (x - np.sign(x) * cx)
    z += fold * (z - cz)
    v["waist"] = 1000 * height


def bake(model):
    """Allow for the last whole row of skin triangles to place the finished wrist seam at 1.82."""
    block, pattern = Block(model), Pattern(LegBlock(model))
    cut = Cut(apiary, "high", 1.77, 0.106, 0.019, 0.014, 0)
    piece = foundation(block, cut, 25)
    leg_shape(piece, pattern, (106, 99, 88, 81, 61), cut.style)
    v = piece.values
    v["hem"] = 1000 * (piece.points[:, 1] - block.hip * cut.hem)
    gather(piece, block, pattern)
    piece.cut(v["hem"], SKIN)
    piece.binding(v["hem"], 31, BAND)
    piece.binding(v["neck"], 12, STITCH)
    piece.binding(v["arm"], 40, ACCENT)
    piece.seam(v["arm"] - 47, 3)
    piece.seam(v["waist"], 26, BAND)
    for side in (-1, 1):
        piece.seam(v["waist"] + side * 16, 2)
    piece.seam(v["hem"] - 38, 6, ACCENT)
    assemble(piece, pattern, block, cut, 25)
    fabric_uvs(model.library)
