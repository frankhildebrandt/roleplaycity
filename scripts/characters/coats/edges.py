"""Support the shoulders and release the free edges of open and closed jackets."""

import numpy as np

import layers_drape
from complexion import fade
from dresses.shell import loops
from tops.edges import open_rim
from tops.sewing import surface
from underwear.panels import STITCH


def lower_edges(shell, piece, thickness, lining):
    """Spend horizontal clearance only. A long tail or a shifted hem alone adds no room."""
    v = piece.values
    outer, body = v["outer"], v["untucked"]
    top = v["y"].argmin()
    shoulder = body[top, 1] + 0.001 * v["y"][top]
    drop = shoulder - outer[:, 1]
    length = fade(0.16, 0.24, drop) * (0.38 + 0.62 * fade(0.24, 0.65, drop))
    free = fade(78 + 159 * length, 0, v["hem"])
    if "gap" in v:
        facing = fade(76, 0, v["gap"]) * fade(0.18, 0.38, drop)
        free = np.maximum(free, facing)
    free *= fade(0.35, 0.06, v["arm"])
    radius = np.hypot(outer[:, 0], outer[:, 2] + 0.029)
    gap = radius - np.hypot(body[:, 0], body[:, 2] + 0.029)
    stiffness = np.sqrt(max(1, thickness / 2))
    travel = np.clip(gap - lining, 0, 0.056) * free * length * (0.54 / stiffness)
    if shell.fall is None:
        shell.fall = np.zeros_like(outer)
    torso = ~shell.fall.any(axis=1)
    shell.fall[torso, 1] = -travel[torso]


def release(shell, piece, *, armhole=False, thickness=2):
    """Let loose sleeves and the two free plackets fall independently over a shirt."""
    v = piece.values
    if not armhole:
        for rim in loops(shell.faces[0]):
            if np.median(v["wrist"][rim]) < 1 and np.median(v["arm"][rim]) > 0.72:
                axis = layers_drape.inward_axis(v["outer"][rim])
                layers_drape.release(shell, piece, rim, axis, lining=0.012, stiffness=max(1, thickness / 2))
    lower_edges(shell, piece, thickness, 0.012)


def jacket(piece, model, *, thickness=2.5):
    """Keep snug cuffs and collars attached. Turn wide edges back into the cloth itself."""
    shell = surface(piece, model)
    v = piece.values
    overlap = 0
    for rim in loops(shell.faces[0]):
        gap = np.median(np.linalg.norm(v["outer"][rim] - piece.points[rim], axis=1))
        if gap <= 0.008:
            inside = shell.rows[0][rim]
            inside[:, :3] = piece.points[rim]
            shell.band(shell.add(inside), rim, STITCH)
        else:
            sleeve = np.median(v["wrist"][rim]) < 1
            open_rim(shell, piece, rim, 0.0025, movable=sleeve)
            if sleeve:
                overlap = max(overlap, min(95, 28 + 1300 * gap))
    if overlap:
        shell.underlap = v["wrist"] - overlap
    lower_edges(shell, piece, thickness, 0.008)
    return shell
