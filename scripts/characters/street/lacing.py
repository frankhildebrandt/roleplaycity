"""Punch the eight eyelets before threading a pair of broad knitted ties through the V."""

import numpy as np

from dresses.couture import eyelet
from dresses.shell import Shell, unit
from underwear.panels import CLOTH, SKIN


def width(t):
    """Half the neckline in pattern millimetres, from the shoulder to the bottom crossing."""
    return np.interp(t, [0, 0.24, 0.42, 0.62, 0.79, 0.96], [93, 79, 66, 59, 39, 5])


def punch(piece, centre):
    """Clip an octagon out of the cloth even when it lies entirely inside one large triangle."""
    candidate = -4
    v = piece.values
    panel = v["outer"][piece.faces]
    nearby = np.max(panel[:, :, :2], axis=1) > centre - 0.006
    nearby &= np.min(panel[:, :, :2], axis=1) < centre + 0.006
    keep = nearby.all(axis=1) & (panel[:, :, 2].mean(axis=1) < -0.07)
    piece.material[keep & (piece.material == CLOTH)] = candidate
    for angle in np.arange(8) * (np.pi / 4):
        offset = 1000 * (v["outer"][:, :2] - centre)
        piece.cut(4.8 - offset @ [np.cos(angle), np.sin(angle)], CLOTH, candidate)
    piece.material[piece.material == candidate] = SKIN


def eyelets(piece, block, drop, guide):
    """Pin each turned brass grommet to the fitted surface over its matching hole."""
    t = np.array([0.36, 0.555, 0.755, 0.939])
    span = width(t) * block.width / 175 + 0.015
    anchors = np.column_stack((span, block.shoulder - t * drop / 1000))
    guide.shell = Shell()
    for side in (-1, 1):
        for centre in anchors * [side, 1]:
            punch(piece, centre)
            eyelet(guide, *centre, radius=0.0105)
    guide.shell.trim = [np.zeros_like(t) for t in guide.shell.trim]
    guide.shell.export(block.model, "streetLaceEyelets")
    return anchors


def ribbon(shell, path, loose=False):
    """Use a closed oval tape. Its free end hangs from the first eyelet under gravity."""
    tangent = unit(np.gradient(path[:, :3], axis=0))
    side = unit(np.cross(tangent, [0, 0, 1]))
    normal = np.cross(tangent, side)
    angle = np.arange(8) * (np.pi / 4)
    rows = np.repeat(path[:, None], len(angle), axis=1)
    rows[:, :, :3] += 0.0048 * side[:, None] * np.cos(angle)[None, :, None]
    rows[:, :, :3] += 0.0016 * normal[:, None] * np.sin(angle)[None, :, None]
    rims = np.stack([shell.add(row) for row in rows])
    for start, end in zip(rims, rims[1:]):
        shell.band(start, end)
    for i, rim in ((0, rims[0, ::-1]), (-1, rims[-1])):
        hub = shell.add(path[[i]])
        shell.panel(np.column_stack((rim, np.roll(rim, -1), np.full_like(rim, hub[0]))))
        shell.bindings.append((rim[:1], hub))
    if loose:
        shell.flounces.append((rims[:, :4], rims[:, 4:]))


def weave(shell, guide, anchors, hem):
    """Alternate the overpass at each crossing, then leave both loose ends outside the lacing."""
    t = np.linspace(0, 1, 17)
    for side in (-1, 1):
        for start, end in zip(anchors, anchors[1:]):
            xy = np.linspace(start * [side, 1], end * [-side, 1], len(t))
            rise = np.sin(np.pi * t)
            xy[:, 1] -= 0.003 * rise
            ribbon(shell, guide.pin(xy, 0.001 + (0.005 + side * 0.0026) * rise))
        tail = np.linspace(anchors[0], [0.094, hem - 0.008], len(t))
        tail[:, 0] += 0.017 * np.sin(np.pi * t)
        ribbon(shell, guide.pin(tail * [side, 1], 0.002 + 0.018 * t), loose=True)
    foot = np.linspace(anchors[-1] * [-1, 1], anchors[-1], 7)
    ribbon(shell, guide.pin(foot, 0.004))
