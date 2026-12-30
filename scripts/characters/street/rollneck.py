"""A rib-knit roll neck laid on the actual neck, sharing its weights so that it turns along with the head."""

import numpy as np

from dresses.bindings import shifted
from dresses.shell import loops, packed, unit
from gltf import normals
from underwear.finish import targets
from underwear.panels import BAND


# The cross-section as (share of the height, distance from the skin in metres), from the shirt up the lining,
# over the top and down to the folded edge.
LINING = ((0.00, 0.0010), (0.25, 0.0020), (0.60, 0.0020), (0.92, 0.0024))
FOLD = ((1.00, 0.0052), (0.96, 0.0086), (0.80, 0.0100), (0.55, 0.0104), (0.30, 0.0098), (0.12, 0.0078))
# The folded edge rests on the shirt below its seam, as (distance down the shirt, distance from it) in metres.
HEM = ((0.004, 0.0052), (0.009, 0.0038), (0.008, 0.0010))
COLUMNS = 96
# The rim rises towards the nape and below both ears, in metres above the shoulder joint.
FRONT, NAPE, SIDE = 0.104, 0.136, 0.010


class Neck:
    """Look up the bare neck by direction and height, along with every offset and weight."""

    def __init__(self, block, piece):
        model = block.model
        low, high = block.shoulder - 0.03, block.shoulder + 0.17
        corners = model.points[model.faces]
        near = (corners[:, :, 1].max(axis=1) > low) & (corners[:, :, 1].min(axis=1) < high)
        near &= abs(corners[:, :, 0]).max(axis=1) < 0.19
        self.faces = model.faces[near]
        deltas = {key: model.deltas.get(key, np.zeros_like(model.points)) for key in targets(piece, model)}
        smooth = normals(model.points, model.faces)
        self.values = np.column_stack((packed(model.points, deltas, model.weights), smooth))
        self.foot, self.head = model.joints["neck_01"], model.joints["head"]

    def axis(self, height):
        """Follow the forward lean of the neck bone."""
        t = (height - self.foot[1]) / (self.head[1] - self.foot[1])
        return self.foot + t[..., None] * (self.head - self.foot)

    def at(self, angle, height):
        """Cast a level ray outwards and return the skin row and its normal."""
        centre = self.axis(np.asarray(height))
        a, b, c = self.values[self.faces, :3].transpose(1, 0, 2)
        ray = np.array([np.sin(angle), 0, -np.cos(angle)])
        u, v = b - a, c - a
        p = np.cross(ray, v)
        scale = (u * p).sum(axis=1)
        scale = np.where(abs(scale) < 1e-14, np.inf, scale)
        q = centre - a
        s = (q * p).sum(axis=1) / scale
        w = np.cross(q, u)
        t = w @ ray / scale
        reach = (v * w).sum(axis=1) / scale
        hit = np.flatnonzero((s >= -1e-6) & (t >= -1e-6) & (s + t <= 1 + 1e-6) & (reach > 0.02))
        face = hit[reach[hit].argmin()]
        return np.array([1 - s[face] - t[face], s[face], t[face]]) @ self.values[self.faces[face]]


def even(row):
    """Settle small steps between neighbouring columns of a closed ring."""
    for _ in range(4):
        row = (np.roll(row, 1, axis=0) + 2 * row + np.roll(row, -1, axis=0)) / 4
    return row


def roll(shell, block, piece):
    """Start on the neckline of the shirt and turn the upper half of the knit outwards."""
    shirt = shell.rows[0]
    seam = max(loops(shell.faces[0]), key=lambda edge: shirt[edge, 1].mean())
    neck = Neck(block, piece)
    line = shirt[seam]
    centre = neck.axis(line[:, 1])
    around = np.arctan2(line[:, 0] - centre[:, 0], centre[:, 2] - line[:, 2])
    angles = np.linspace(0, 2 * np.pi, COLUMNS, endpoint=False)
    line = even(np.column_stack([np.interp(angles, around, v, period=2 * np.pi) for v in line.T]))
    top = block.shoulder + FRONT + (NAPE - FRONT) * (1 - np.cos(angles)) / 2 + SIDE * np.sin(angles)**2

    def layer(share, distance):
        row = even(np.array([neck.at(a, h) for a, h in zip(angles, line[:, 1] + share * (top - line[:, 1]))]))
        normal = unit(row[:, -3:])
        row[:, :3] += distance * normal
        return row[:, :-3], normal

    rows = [layer(*step)[0] for step in (*LINING, *FOLD)]
    above, normal = layer(0.15, 0)
    down = line[:, :3] - above[:, :3]
    down = unit(down - (down * normal).sum(axis=1, keepdims=True) * normal)
    rows += [shifted(line, along * down + away * normal) for along, away in HEM]
    shell.facing(rows[1:], [BAND] * (len(rows) - 1), rows[0])
