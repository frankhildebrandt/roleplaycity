"""Tailor a lined raised hood from the shoulder yoke, clearing the brim of the cap."""

import numpy as np
from scipy.spatial import cKDTree

from complexion import fade
from dresses.applique import Surface
from dresses.shell import Shell, loops
from gltf import normals
from layers_mesh import boundary
from underwear.panels import BAND, BUTTON, CLOTH


# Height above the shoulder, half width, half opening, brow and nape depth in mm.
PROFILE = (
    (-18, 100, 67, -114, 88), (18, 127, 88, -132, 112), (44, 142, 104, -144, 126),
    (69, 148, 112, -153, 130), (97, 139, 111, -155, 119), (127, 132, 113, -168, 109),
    (159, 129, 109, -172, 101), (193, 128, 101, -180, 95), (218, 130, 88, -190, 90),
    (235, 131, 72, -202, 89), (250, 132, 52, -215, 88), (261, 132, 31, -222, 87),
    (272, 131, 0, -227, 86), (288, 130, 0, -221, 83), (312, 124, 0, -208, 77),
    (337, 114, 0, -190, 66), (358, 101, 0, -167, 54), (377, 79, 0, -137, 34),
    (389, 54, 0, -109, 12), (398, 26, 0, -75, -14),
)


def arc(angle, height, width, gap, brow, nape):
    """Sweep an open horseshoe below the brim and a closed oval over the crown."""
    side, front = np.sin(angle), np.maximum(0, np.cos(angle))
    x = width * side + gap * np.sign(side) * np.maximum(0, 1 - abs(side)) * (front > 0)
    x[0] = gap
    if gap:
        x[-1] = -gap
    z = 0.5 * (brow + nape - (nape - brow) * np.cos(angle))
    shoulder = fade(141, 0, height)
    y = height + shoulder * (43 * abs(side)**2 + 23 * (1 - front) - 13 * front**4)
    ripple = (3 + 6 * shoulder) * np.sin(angle * 7 + height * 0.022) * fade(400, 290, height)
    return 0.001 * np.column_stack((x + ripple * side, y, z - ripple * np.cos(angle)))


def anchor(arc, edge, shoulder, angle):
    """Seat the two open ends on the placket, blending into the shoulder folds above it."""
    for side in (-1, 1):
        half = edge[side * edge[:, 0] > 0]
        half = half[np.argsort(half[:, 1])]
        y = arc[0, 1]
        opening = np.array([np.interp(y, half[:, 1], a) for a in half.T])
        reach = fade(0.89, 1, np.cos(angle)) * (side * arc[:, 0] > 0)
        delta = opening - arc[0 if side == 1 else -1] + [side * 0.002, 0, 0.002]
        arc += fade(0.092, 0.015, y - shoulder) * reach[:, None] * delta


def crown(block, jacket):
    """Transfer the yoke weights into the head gradually, leaving the cut face completely open."""
    hood = Shell()
    rim = max(loops(jacket.faces[0]), key=lambda r: jacket.rows[0][r, 1].mean())
    edge = jacket.rows[0][rim, :3]
    edge = edge[edge[:, 2] < -0.07]
    angle = np.r_[0, 0.041, np.linspace(0.13, 2 * np.pi - 0.13, 47), 2 * np.pi - 0.041, 2 * np.pi]
    cloth = jacket.rows[0][np.unique(jacket.faces[0])]
    tree = cKDTree(cloth[:, :3])
    head = np.zeros(cloth.shape[1])
    head[list(block.model.joints).index("head") - len(block.model.joints)] = 1
    lower = None
    for height, width, gap, brow, nape in PROFILE:
        positions = arc(angle if gap else angle[:-1], height, width, gap, brow, nape)
        positions[:, 1] += block.shoulder
        if height < 110:
            anchor(positions, edge, block.shoulder, angle)
        distance, nearest = tree.query(positions, k=8)
        weight = 1 / (0.008**2 + distance**2)
        weight /= weight.sum(axis=1, keepdims=True)
        yoke = np.sum(weight[:, :, None] * cloth[nearest], axis=1)
        row = yoke + fade(21, 174, height) * (head - yoke)
        row[:, :3] = positions
        rim = hood.add(row)
        if not gap:
            rim = np.r_[rim, rim[0]]
        if lower is not None:
            hood.band(rim, lower, CLOTH, closed=False)
            if lower[0] != lower[-1]:
                hood.trim[-1] = hood.trim[-1].copy()
                hood.trim[-1][[0, 1, -2, -1]] = BUTTON
        lower = rim
    head[:3] = [0, block.shoulder + 0.405, -0.043]
    tip = hood.add(head[None])
    hood.panel(np.column_stack((rim[1:], rim[:-1], np.full_like(rim[:-1], tip[0]))))
    return hood


def badges(shell, hood, shoulder):
    """Sew an almond-shaped patch on either side of the opening above the temples."""
    face = Surface(hood)
    angle = np.linspace(0, 2 * np.pi, 16, endpoint=False)
    for side in (-1, 1):
        centre = [side * 0.098, shoulder + 0.260]
        x, y = 0.017 * np.cos(angle), 0.009 * np.sin(angle)
        outline = np.column_stack((x, y - side * 0.54 * x))
        rows = [face.pin(centre + scale * outline, lift) for scale, lift in
                ((1.12, 0.001), (1, 0.003), (0.48, 0.0035), (0.18, 0.004))]
        shell.facing(rows, [BAND, 5, CLOTH], face.pin(centre + 0.44 * outline, -0.001))


def attach(shell, block):
    """Cut the lining on matching diagonals and turn the facing around the entire aperture."""
    hood = crown(block, shell)
    points = np.vstack(hood.rows)
    faces = np.vstack(hood.faces)
    outer = shell.add(points)
    inner = points.copy()
    inner[:, :3] -= 0.004 * normals(points[:, :3], faces)
    inside = shell.add(inner)
    shell.panel(outer[faces], np.vstack(hood.trim))
    shell.panel(inside[faces[:, ::-1]], BAND)
    a, b = boundary(faces).T
    shell.panel(np.column_stack((outer[b], outer[a], inside[a])), BAND)
    shell.panel(np.column_stack((outer[b], inside[a], inside[b])), BAND)
    badges(shell, hood, block.shoulder)
