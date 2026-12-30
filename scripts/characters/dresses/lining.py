"""An open skirt with a narrow turned hem, independent of the opaque dance shorts."""

import numpy as np

from complexion import fade
from underwear import finish, weights
from underwear.block import Block
from underwear.panels import CLOTH, LEGS, SKIN

from .shell import Shell, packed


def undershorts(model):
    """Cut one continuous underlayer at the natural upper thigh, retaining the ankle UVs."""
    block = Block(model)
    piece = block.piece(block.legs)
    weights.stride(piece, block)
    x, y, z = piece.points.T
    drop = block.hip - y
    taper = fade(0.276, 0.091, drop)
    x *= 1 - 0.216 * taper
    z -= (z + 0.028) * 0.282 * taper
    z += 0.024 * fade(0, 0.081, -z) * fade(0.149, 0.057, drop)
    piece.cut(1000 * (drop + 0.106), SKIN)
    piece.cut(1000 * (0.180 - (block.hip - piece.points[:, 1])), LEGS)
    return piece


def hemline(shell, hem, *, support_lap=False):
    """Turn the last few millimetres and optionally mark a free edge ending above both knees."""
    edge = np.vstack(shell.rows)[hem]
    if support_lap:
        shell.lap_hem = edge[:, 1].mean()
    turn = edge.copy()
    turn[:, 0] *= 0.989
    turn[:, 2] -= 0.015 * (turn[:, 2] + 0.016)
    turn[:, 1] += 0.002
    shell.band(hem, shell.add(turn), 7)


def shorts(model, shell, legs):
    """Every skirt rests on the same pair of opaque stretch shorts and legs."""
    piece = undershorts(model)
    finish.skin(piece, model, legs, LEGS)
    values = piece.values
    cloth = piece.faces[piece.material == CLOTH]
    ids, corners = np.unique(cloth, return_inverse=True)
    data = packed(piece.points, {key: values[key] for key in model.deltas}, values["weights"])
    rows = shell.add(data[ids])
    shell.panel(rows[corners.reshape(-1, 3)], 6)


def underlayer(model):
    shell = Shell()
    shorts(model, shell, "dressLegs")
    shell.export(model, "danceShorts")
