"""Fit the opaque preview outfit to the MakeHuman clothing helper, with no skin underneath."""

import numpy as np

from bake import OUTFITS
from gltf import normals
from layers_mesh import Patch, boundary, relax
from source import DATA, Garment, Mesh


def openings(faces):
    """Follow the winding around the neck, arms, waist and legs."""
    edges = boundary(faces)
    following = dict(edges)
    assert len(following) == len(edges)
    rings = []
    while following:
        start = point = next(iter(following))
        ring = []
        while point in following:
            ring.append(point)
            point = following.pop(point)
        assert start == point
        rings.append(np.array(ring))
    assert len(rings) == 7
    return rings


def stitch(points, cloth, edge):
    """Minimise the total stitch length between two closed loops with different vertex counts."""
    distance = np.linalg.norm(points[cloth, None] - points[edge], axis=2)
    a, b = np.unravel_index(distance.argmin(), distance.shape)
    i, j = distance.shape
    cloth = np.roll(cloth, -a)[np.arange(i + 1) % i]
    edge = np.roll(edge, -b)[np.arange(j + 1) % j]
    cost = np.linalg.norm(points[cloth, None] - points[edge], axis=2)
    cost[0] = cost[0].cumsum()
    cost[:, 0] = cost[:, 0].cumsum()
    for row in range(1, i + 1):
        for col in range(1, j + 1):
            cost[row, col] += min(cost[row - 1, col], cost[row, col - 1])
    while i or j:
        if not j or i and cost[i - 1, j] < cost[i, j - 1]:
            yield cloth[i], cloth[i - 1], edge[j]
            i -= 1
        else:
            yield cloth[i], edge[j - 1], edge[j]
            j -= 1


def straps(x, height, z, width):
    """Round the neckline and open the back between the shoulder blades."""
    back = np.clip((z + 0.022) / 0.064, 0, 1)
    radius = 0.055
    dx = x - width * (0.475 + 0.145 * back) + radius
    dy = -height - (0.056 + 0.114 * back) + radius
    corner = np.hypot(np.maximum(dx, 0), np.maximum(dy, 0))
    scoop = corner + np.minimum(np.maximum(dx, dy), 0) - radius
    armhole = width * (0.84 + 0.04 * back + 0.325 * np.clip((0.025 - height) / 0.17, 0, 1)**1.5)
    return np.minimum(scoop, armhole - x)


def cut(model, points):
    """Measure the signed distances to both garment cuts in metres."""
    x, y, z = points.T
    width, shoulder, _ = model.joints["upperarm_r"]
    hip = model.joints["pelvis"][1]
    neck = straps(abs(x), y - shoulder, z, width)
    waist = np.minimum(hip + 0.063 - y, 0.28 - abs(x))
    upper = y > (shoulder - 0.215 + hip + 0.063) / 2
    rise = np.where(upper, neck, waist)
    hem = np.where(upper, y - shoulder + 0.215, y - hip + 0.191)
    return rise, hem


def tape(model, piece):
    """Follow the finished collar, armholes and waistband with the two lines in shortsColor."""
    rise, hem = cut(model, piece.points)
    edges = boundary(piece.faces)
    a, b = edges[rise[edges[:, 0]] < hem[edges[:, 0]]].T
    along = piece.points[b] - piece.points[a]
    offset = piece.points[:, None] - piece.points[a]
    t = np.einsum("ijk,jk->ij", offset, along) / np.sum(along**2, axis=1)
    radial = offset - np.clip(t, 0, 1)[:, :, None] * along
    distance = np.linalg.norm(radial, axis=2).min(axis=1)
    upper = piece.points[:, 1] > model.joints["spine_02"][1]
    piece.uv[:, 0] = 0.031 - distance * np.where(upper, 1.8, 1)
    piece.uv[:, 1] = hem - 0.004


def available(model, shins):
    """Leave the shared head, hands and independent feet to their original meshes."""
    faces = model.faces
    shared = model.source[faces, 1].mean(axis=1) > -1
    for name in OUTFITS:
        hidden = sorted(Garment("clothes/" + name).hidden)
        shared &= ~np.isin(faces, hidden).all(axis=1)
    return shins & ~shared


def sew(points, panels, edges):
    """Match the seven fabric openings to the corresponding cut edges on the body."""
    stitches = []
    for ring in openings(panels):
        center = points[ring].mean(axis=0)
        nearest = min(edges, key=lambda ids: np.linalg.norm(points[ids].mean(axis=0) - center))
        edges = [ids for ids in edges if ids is not nearest]
        stitches.extend(stitch(points, ring, nearest))
    return np.vstack((panels, stitches))


def tailor(values, joined, cloth, rings, *, level_y=True):
    """Fair the panels across each seam and round the cut edges independently."""
    fitted = relax(values, joined, 5, cloth)
    for ring, level in rings:
        strip = fitted[ring]
        for _ in range(1 if level else 4):
            strip = (np.roll(strip, 1, axis=0) + 2 * strip + np.roll(strip, -1, axis=0)) / 4
        if level and level_y:
            strip[:, 1] = strip[:, 1].mean()
        fitted[ring] = strip
    return fitted


def cover(faces, region, distance):
    """Preserve the neck seam and absorb skin triangles that would collapse into a straight hem."""
    covered = region & (distance[faces].mean(axis=1) > -0.010)
    covered &= ~np.isin(faces, boundary(faces[region])).any(axis=1)
    covered |= region & np.isin(faces, boundary(faces[covered])).all(axis=1)
    return covered


def sport(model, shins):
    """Sew the fabric to the exposed skin so every edge shares its rig weights and body morphs."""
    distance = np.minimum(*cut(model, model.points))
    region = available(model, shins)
    covered = cover(model.faces, region, distance)
    exposed = region & ~covered
    helper = Mesh(DATA / "3dobjs/base.obj", "helper-tights").triangles[:, :, 0]
    panels = helper[distance[helper].mean(axis=1) > 0.008]
    points = model.points.copy()
    ids = np.unique(panels)
    points[ids] += 0.003 * normals(points, helper)[ids]
    edges = openings(model.faces[covered])
    cloth = sew(points, panels, edges)
    joined = np.vstack((model.faces[exposed], cloth))
    ids = np.unique(cloth)
    rings = [(edge, np.ptp(points[edge, 1]) < 0.08) for edge in edges]
    points = tailor(points, joined, ids, rings)
    weights = tailor(model.weights, joined, ids, rings, level_y=False)
    shapes = {key: tailor(delta, joined, ids, rings) for key, delta in model.deltas.items()}
    smooth = normals(points, np.vstack((model.faces[~covered], cloth)))
    model.skin("sportSkin", exposed, points, smooth, weights=weights, **shapes)
    piece = Patch(cloth, points, weights, shapes)
    tape(model, piece)
    piece.export(model, "sport")
