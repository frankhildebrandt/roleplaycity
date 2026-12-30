"""Cut a white bandeau and cross its two straps below the throat."""

import numpy as np
from scipy.spatial import ConvexHull

from dresses.shell import packed, unit
from gltf import normals
from layers_mesh import boundary, relax
from tops.sewing import join_skin, surface
from underwear.panels import CLOTH, SKIN, STITCH


def bandeau(shell, piece, model):
    """Stretch one layer over the chest and end it unseen below the collar of the pullover."""
    v = piece.values
    piece.material[:] = CLOTH
    piece.cut(np.minimum(v["halter"], 48 - v["neck"]), SKIN)
    v["outer"] = piece.points + 0.004 * relax(v["normal"], piece.faces, 4)
    layer = surface(piece, model)
    join_skin(layer, piece, edge(layer.faces[0], v["halter"]))
    start = shell.count
    for row in layer.rows:
        shell.add(row)
    for faces in layer.faces:
        shell.panel(faces + start, STITCH)


def edge(faces, distance):
    """Find the visible upper border without the hidden one behind the knit."""
    rim = boundary(faces)
    return rim[(abs(distance[rim]) < 1).all(axis=1)]


def straps(shell, block):
    """Lead each strap from behind the bandeau across the chest and round the opposite side of the neck."""
    model, w = block.model, block.width / 0.163
    fitted = block.values
    values = np.vstack((packed(model.points, model.deltas, model.weights),
                        packed(fitted["points"], {key: fitted[key] for key in model.deltas}, fitted["weights"])))
    faces = np.vstack((model.faces, block.faces + len(model.points)))
    x, y, _ = values[faces, :3].mean(axis=1).T
    faces = faces[(abs(x) < 0.16 * w) & (y < block.shoulder + 0.13) & (y > block.shoulder - 0.20)]
    front = values[np.unique(faces[faces[:, 0] >= len(model.points)])]
    front = front[front[:, 2] < -0.06]
    for sign in (-1, 1):
        xy = np.array([sign * 0.098 * w, block.shoulder - 0.092])
        chest = front[((front[:, :2] - xy)**2).sum(axis=1).argmin()]
        throat = np.array([-sign * 0.058, block.shoulder + 0.060, -0.02])
        nape = np.array([0.006 * sign, block.shoulder + 0.092, 0.05])
        path, normal = taut(values, faces, chest[:3], throat, nape)
        chest[:3] -= 0.004 * normal[0]
        clear = path[:, 1] > block.shoulder - 0.074
        rows = resample(np.vstack((np.r_[chest, normal[0]], np.column_stack((path, normal))[clear])))
        cord(shell, rows[:, :-3], unit(rows[:, -3:]), 0.009, 0.0045 + 0.001 * sign, STITCH)


def taut(values, faces, start, via, end):
    """Pull a string through three points, spanning every hollow of the surface in their plane.

    Return its rows from the start to the end, and the surface normals below it."""
    across = unit(np.cross(via - start, end - start))
    height = (values[:, :3] - start) @ across
    edges = np.unique(np.sort(np.vstack((faces[:, :2], faces[:, 1:], faces[:, ::2])), axis=1), axis=0)
    a, b = edges[height[edges[:, 0]] * height[edges[:, 1]] < 0].T
    t = (height[a] / (height[a] - height[b]))[:, None]
    rows = np.column_stack((values, normals(values[:, :3], faces)))
    ring = rows[a] + t * (rows[b] - rows[a])
    right = unit(end - start)
    plane = np.column_stack((right, np.cross(across, right)))
    ring = ring[ConvexHull(ring[:, :3] @ plane).vertices]
    ring = resample(np.vstack((ring, ring[:1])))[:-1]

    def nearest(point):
        return ((ring[:, :3] - point)**2).sum(axis=1).argmin()

    ring = np.roll(ring, -nearest(start), axis=0)
    if nearest(via) > nearest(end):
        ring = np.roll(ring[::-1], 1, axis=0)
    path = ring[:nearest(end) + 1]
    return path[:, :-3], unit(path[:, -3:])


def resample(path, step=0.010):
    """Place even points along a path, interpolating its weights and body offsets."""
    length = np.r_[0, np.linalg.norm(np.diff(path[:, :3], axis=0), axis=1).cumsum()]
    at = np.linspace(0, length[-1], max(3, round(length[-1] / step) + 1))
    return np.column_stack([np.interp(at, length, column) for column in path.T])


def cord(shell, path, normal, width, thickness, role):
    """Sweep a flat or round cord whose lower side rests on the path."""
    along = unit(np.gradient(path[:, :3], axis=0))
    across = unit(np.cross(along, normal))
    outward = np.cross(across, along)
    sweep = []
    for a in np.arange(6) * np.pi / 3:
        row = path.copy()
        row[:, :3] += width / 2 * np.cos(a) * across + thickness / 2 * (1 + np.sin(a)) * outward
        sweep.append(shell.add(row))
    for a, b in zip(sweep, sweep[1:] + sweep[:1]):
        shell.band(a, b, role, closed=False)
    sweep = np.array(sweep)
    for rim in (sweep[:, 0], sweep[::-1, -1]):
        shell.panel(np.column_stack((np.repeat(rim[0], 4), rim[1:-1], rim[2:])), role)
