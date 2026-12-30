"""Low-slung belts and the exposed elastic of the layered jeans."""

import numpy as np

from bottoms.applique import FittedPanel, panel
from bottoms.hardware import FlushMount
from bottoms.sewing import garment
from bottoms.volume import pooling
from complexion import fade
from dresses.shell import unit
from street.distress import doubled
from underwear.finish import fit_back
from tops.sewing import surface
from underwear.panels import BAND, CLOTH, SKIN


ELASTIC = 0.083


def crease(pattern, v):
    """Compress denim against the side of each knee and break once over the instep."""
    x, d = v["along"] * 1000, v["d"]
    px, py, pz = v["points"].T
    cx, cz = pattern.axis(d)
    radial = unit(np.column_stack((px - np.sign(px) * cx, np.zeros_like(py), pz - cz)))
    side = np.sign(px)
    angle = np.arctan2(side * radial[:, 0], -radial[:, 2])
    upper = d + 0.29 * x + 6 * side - 15 * v["rear"]
    lower = d - 0.21 * x + 18 * v["rear"]
    roll = 5 * np.exp(-((upper - 422) / 17)**2) + 5 * np.exp(-((lower - 483) / 17)**2)
    tuck = -4 * np.exp(-((upper - 449) / 13)**2)
    instep = 4 * np.sin(0.094 * upper) * fade(632, 753, d) * fade(855, 807, d)
    fold = roll + tuck + instep - 0.32 * pooling(d, angle, side)
    v["outer"] += 0.001 * fold[:, None] * radial


def boxers(pattern, cut):
    """Overlap the sagging top edge without replacing the torso beneath it."""
    piece = pattern.blank(cut)
    v = piece.values
    fit_back(piece, pattern)
    v["elastic"] = 1000 * (pattern.hip + ELASTIC - piece.points[:, 1])
    piece.cut(v["elastic"], SKIN)
    piece.cut(29 - v["rise"], SKIN)
    piece.binding(v["elastic"], 19, BAND)
    radial = unit((piece.points + [0, 0, 0.026]) * [1, 0, 1])
    width = 0.008 + 0.0015 * fade(22, 18, v["elastic"])
    v["outer"] = piece.points + width[:, None] * radial
    shell = doubled(piece, pattern.model, 0.0014, BAND)
    garment(shell, pattern.model, "streetLowBoxers", rise=ELASTIC)


def buckle(view, line, mini):
    """Pin the prong, keeper and three rows of rivets to the same curved belt."""
    x = -0.037 if mini else 0
    point = [x, line(x)]
    mount = FlushMount(view, point, 0.012)
    if mini:
        mount.ring([1, 0.03], 29, 24, 4)
        mount.bar((-25, 0, 0), (12, 0, -2), 2)
    else:
        mount.buckle(28, 19)
    for side in (-1, 1):
        for centre in (0.068, 0.122):
            for u in (-1, 0, 1):
                at = side * (centre + 0.011 * u)
                for dy in (-0.010, 0, 0.010):
                    view.button(at, line(at) + dy, 0.0036, 0.008)
        at = side * 0.095
        FlushMount(view, [at, line(at)], 0.007).ring([1, 0], 4.3, 4.3, 1.4)


def tie(shell, pattern, piece, height):
    """Feed the end through a leather loop and fold it diagonally down the left hip."""
    view = FittedPanel(surface(piece, pattern.model), pattern, 0)
    t = np.linspace(0, 1, 16)
    x = 0.039 + 0.060 * t + 0.010 * np.sin(np.pi * t)
    y = height + 0.011 - 0.084 * t + 0.012 * np.sin(2.8 * t)
    path = np.column_stack((x, y))
    view.tape(path, 0.031, BAND, 0.036)
    for xy in path[5:-1:3]:
        view.button(*xy, 0.0038, 0.043)
    view.pad([0.039, height + 0.001], 0.039, 0.054, 0.042, BAND, CLOTH)
    view.attach(shell)


def waist(pattern, cut, piece):
    """Trace the finished denim instead of approximating the belt by a cylinder."""
    mini = cut.style == "mini"
    if not mini:
        boxers(pattern, cut)
    belt = pattern.blank(cut)
    fit_back(belt, pattern)
    v = belt.values
    v["outer"] = piece.values["outer"][:len(belt.points)].copy()
    width = 46 if mini else 35
    v["strap"] = v["rise"] - (32 + 185 * belt.points[:, 0] if mini else 3)
    belt.cut(v["strap"], SKIN)
    belt.cut(width - v["strap"], SKIN)
    for at in (3, width - 3):
        belt.seam(v["strap"] - at, 1.6, BAND)
    v["outer"] += 0.005 * unit(v["normal"])
    shell = doubled(belt, pattern.model, 0.0032, BAND)

    def front(x):
        dip = np.exp(-(x / 0.089)**2)
        return pattern.hip + (0.001 - 0.060 * x - 0.014 * dip if mini else -0.0065 - 0.007 * dip)

    with panel(shell, pattern, fitted=True) as view:
        buckle(view, front, mini)
    if mini:
        tie(shell, pattern, piece, front(0.039))
    else:
        with panel(shell, pattern, 180, fitted=True) as back:
            for x in (-0.115, -0.063, 0.063, 0.115):
                for i in (-1, 0, 1):
                    for j in (-1, 0, 1):
                        back.button(x + 0.011 * i, pattern.hip - 0.0065 + 0.010 * j, 0.0037, 0.009)
    name = "streetMiniBelt" if mini else "streetLowBelt"
    garment(shell, pattern.model, name, rise=0.078 if mini else ELASTIC)
