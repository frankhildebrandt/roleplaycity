"""Visible legs, barefoot soles and seamless sock toes for the adult rigs."""

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import Patch, boundary, relax


def taper(points, pivot, amount):
    """Narrow each side about its own bone while preserving the joint height."""
    centre = np.tile(pivot, (len(points), 1))
    centre[:, 0] *= np.sign(points[:, 0])
    return (centre - points) * amount[:, None] * [1, 0, 1]


def toe_cap(piece, model):
    """Replace the separate toes with one rounded fabric envelope on each foot."""
    start = len(piece.points)
    points = model.points[np.unique(model.faces)]
    tip = model.joints["ball_r"]
    toe = points[points[:, 1] < 0.06, 2].min() - 0.003

    def section(xyz, uv, loop):
        curve = xyz.copy()
        a, b = loop.T
        prev, following = a[np.argsort(b)], b[np.argsort(a)]
        for _ in range(5):
            curve = (2 * curve + curve[following] + curve[prev]) * 0.25
        middle = (curve.min(axis=0) + curve.max(axis=0)) / 2
        middle[1] = curve[:, 1].min() + 0.020
        for reach, width, depth in ((0.35, 1, 0.88), (0.72, 0.91, 0.73), (0.93, 0.68, 0.55), (1, 0.40, 0.25)):
            target = middle + (curve - middle) * [width, depth, 0]
            target[:, 0] -= np.sign(middle[0]) * (reach**2 * 0.017)
            target[:, 2] += reach * (toe - middle[2]) + (abs(curve[:, 0]) - abs(middle[0])) * 0.25 * reach
            target[:, 1] = np.maximum(0, target[:, 1])
            yield target, uv

    edges = boundary(piece.faces)
    for sign, side in ((-1, "l"), (1, "r")):
        x, y, _ = piece.points[edges[:, 0]].T
        rim = piece.extend(edges[(x * sign > 0) & (y < 0.12)], section)
        piece.close(rim)
        ids = np.arange(start, len(piece.points))
        weight = fade(tip[2] + 0.032, tip[2] - 0.018, piece.points[ids, 2])
        piece.weights[ids] *= 1 - weight[:, None]
        piece.weights[ids, list(model.joints).index("ball_" + side)] += weight
        start = len(piece.points)
    seam = abs(piece.points[:, 2] - tip[2] - 0.021) < 0.029
    piece.points[seam] = relax(piece.points, piece.faces, 3)[seam]
    piece.points[:, 1] *= 1 - 0.72 * fade(0.018, 0.002, piece.points[:, 1])


def sock_cuff(ring, uv, _):
    """Raise a ribbed welt at the shin and fold its top back inside."""
    centre = np.zeros_like(ring)
    for sign in (-1, 1):
        side = sign * ring[:, 0] > 0
        centre[side] = ring[side].mean(axis=0)
    centre[:, 1] = ring[:, 1]
    for rise, width in ((0.003, 1.07), (0.019, 1.09), (0.021, 1.04), (0.019, 0.77)):
        yield centre + (ring - centre) * width + [0, rise, 0], uv + [0, rise]


def feet(model, inside, foot, points, smooth):
    """Use the same ankle ring for exposed feet, socks and the section above a shoe."""
    ankle = model.joints["foot_r"]
    pivot = model.joints["ball_r"]
    for sock in (False, True):
        base, faces = points, foot
        if sock:
            base = points + 0.002 * smooth
            base[:, 1] = np.maximum(0, base[:, 1])
            if not inside:
                # Cut across the last common metatarsal ring in the pinned base OBJ.
                faces = foot[model.source[foot, 2].mean(axis=1) < 0.978]
        piece = Patch(faces, base, model.weights, model.deltas)
        if sock:
            if not inside:
                toe_cap(piece, model)
            edges = boundary(piece.faces)
            top = edges[piece.points[edges[:, 0], 1] > 0.175]
            assert len(top) == 40
            piece.uv[:, 1] = piece.points[:, 1] - 0.2
            piece.uv[top, 1] = 0
            piece.extend(top, sock_cuff)
            piece.uv[:, 0] = piece.points[:, 2] - pivot[2]
        piece.shapes["tucked"] = taper(piece.points, ankle, 0.38 * fade(0.103, 0.188, piece.points[:, 1]))
        name = ("ankles" if inside else "feet") + ("Sock" if sock else "")
        piece.export(model, name, skin=not sock, smooth=None if sock else smooth)


def legs(model, hem):
    """Stop the skin underneath the shorts. Do not retain any hidden torso or pelvic faces."""
    points, faces = model.points.copy(), model.faces
    y = points[:, 1]
    shins = y[faces].mean(axis=1) >= 0.20
    lower = y[faces].max(axis=1) < hem + 0.084
    hip = model.joints["thigh_r"].copy()
    hip[0] += 0.015
    hip[2] -= 0.043
    points += taper(points, hip, 0.31 * fade(hem, hem + 0.045, y))
    smooth = normals(points, faces)
    legs = Patch(faces[lower & shins], points, model.weights, model.deltas)
    legs.export(model, "legs", skin=True, smooth=smooth)

    # The bind pose includes the shoe sole. Lower the exposed foot to the same contact plane.
    ankle = model.joints["foot_r"]
    bare = points.copy()
    bare[:, 1] -= y[np.unique(faces)].min() * fade(0.165, 0.069, y)
    heel = fade(ankle[2] - 0.032, ankle[2] + 0.022, bare[:, 2]) * fade(0.042, 0.006, bare[:, 1])
    bare[:, 2] += 0.010 * heel
    bare[:, 1] = np.maximum(0, bare[:, 1] - 0.004 * heel)
    feet(model, False, faces[~shins], bare, normals(bare, faces))

    points += taper(points, ankle, 0.35 * fade(0.123, 0.068, y))
    opening = (y[faces].mean(axis=1) > 0.067) & (points[faces, 2].mean(axis=1) > -0.115)
    feet(model, True, faces[~shins & opening], points, normals(points, faces))
