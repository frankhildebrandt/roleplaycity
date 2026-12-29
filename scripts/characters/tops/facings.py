"""Double-sided woven ribbons and knotted ties."""

from types import SimpleNamespace

import numpy as np

from dresses.applique import Surface
from dresses.bindings import shifted
from dresses.shell import unit
from underwear.panels import BAND


def support(shell, piece, back=False, *, skin=False):
    """Keep weights across the bare skin where a knot or chain hangs off its garment."""
    rows = shell.rows[0].copy()
    if skin:
        rows[:, :3] = piece.points
    guide = SimpleNamespace(rows=[rows], faces=[piece.faces])
    surface = Surface(guide, back)
    surface.shell = shell
    return surface


def ribbon(shell, left, right, thickness, role=BAND, *, ridge=0):
    """Turn a strip back on itself, keeping both faces on the same weights and morphs."""
    along = np.gradient((left + right)[:, :3], axis=0)
    inward = unit(np.cross((right - left)[:, :3], along))
    inner = thickness * inward
    rows = [left, right, shifted(right, inner)]
    if ridge:
        rows.insert(1, shifted((left + right) / 2, -ridge * inward))
    shell.facing(rows, [role] * (len(rows) - 1), shifted(left, inner), closed=False)


def knot(surface, centre, scale, base):
    """Gather the horizontal tie into a rounded crossing, then roll one end over the other."""
    turn = np.linspace(-1.48, 1.48, 11)
    t, arch = np.sin(turn), np.cos(turn)
    for angle, rise, width in ((0.29, 0.0038, 0.0045), (-0.87, 0.008, 0.0032)):
        along = np.array([np.cos(angle), np.sin(angle)])
        across = along[::-1] * [-1, 1] * surface.outward
        path = centre + scale * (0.012 * t[:, None] * along + 0.002 * arch[:, None] * across)
        edge = scale * (width + 0.003 * arch[:, None]) * across
        lift = base + rise * arch - 0.0012 * t**2
        twist = 0.002 * t * arch
        ribbon(surface.shell, surface.pin(path - edge, lift + twist), surface.pin(path + edge, lift - twist),
               0.0009, ridge=0.0012)
