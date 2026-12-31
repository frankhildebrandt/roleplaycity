"""Metric UVs on the original Greenware faces, including the seams of tiled strips."""

import greenware as gw
import numpy as np


def mapped(mesh, uv, mask=slice(None), *, at=None, turn=None):
    """Split only the UV seams. The GLB batch reuses equal position, normal and UV tuples."""
    vertices = mesh.indices[mask].ravel()
    faces = np.arange(len(vertices)).reshape(-1, 3)
    return gw.mesh(mesh.positions[vertices], faces, normals=mesh.normals[vertices],
                   uv0=uv[mask].reshape(-1, 2), at=at, turn=turn)


def size(m, finish):
    """Read the actual swatch dimensions before the atlas adds padding."""
    m.atlas.add(finish)
    return m.atlas.images[finish].size


def projected(m, finish, shape, density, *, level=0, vertical=False):
    """Use the longest axis for the grain and project small end faces across the cut."""
    mesh = gw.draw(shape, level=level)
    p = mesh.positions
    xyz = (p - (p.max(0)+p.min(0))/2)[mesh.indices]
    if vertical:
        xyz = xyz[:, :, [2, 0, 1]]
    a, b, c = xyz.transpose(1, 0, 2)
    facing = np.abs(np.cross(b-a, c-a)).argmax(axis=1)
    u = np.where(facing[:, None] == 0, xyz[:, :, 1], xyz[:, :, 0])
    v = np.where(facing[:, None] == 2, xyz[:, :, 1], xyz[:, :, 2])
    uv = .5 + np.stack((u, v), axis=2)*density/size(m, finish)
    assert uv.min() > -1e-6 and uv.max() < 1+1e-6
    m.put(finish, mapped(mesh, uv), first=level, last=level)


def strip(xyz, order, repeats, width, height):
    """Average corresponding edge lengths across rings to keep the threads aligned at corners."""
    z = xyz[:, :, 2]
    levels = np.unique(z)
    rings = []
    column = np.empty(z.shape, dtype=int)
    for level in levels:
        row = z == level
        _, first, indices = np.unique(order[row], return_index=True, return_inverse=True)
        rings.append(xyz[row][first])
        column[row] = indices

    rings = np.asarray(rings)
    lengths = np.linalg.norm(np.diff(rings, axis=1), axis=2).mean(0)
    steps = np.linalg.norm(np.diff(rings[:, :-1], axis=0), axis=2).mean(1)
    arc = np.r_[0, lengths.cumsum()]
    slope = np.r_[0, steps.cumsum()]
    density = repeats*width/arc[-1]
    u = arc[column]*density/width
    u -= np.floor(u.mean(axis=1, keepdims=True))
    v = .5 + (np.interp(z, levels, slope)-slope[-1]/2)*density/height
    return np.stack((u, v), axis=2)


def band(m, shape, finish, top, bottom, level, repeats, *, at=None, turn=None):
    """Unroll only the mantle of a loft or turned profile. Preserve both planar caps."""
    mesh = gw.draw(shape)
    xyz = mesh.positions[mesh.indices]
    z = xyz[:, :, 2]
    front, back = (z == z.max()).all(1), (z == z.min()).all(1)
    side = ~(front | back)
    uv = mesh.uv0[mesh.indices]
    uv[side] = strip(xyz[side], uv[side, :, 0], repeats, *size(m, finish))
    assert uv.min() > -1e-6 and uv.max() < 1+1e-6
    for mask, paint in ((front, top), (back, bottom), (side, finish)):
        m.put(paint, mapped(mesh, uv, mask, at=at, turn=turn), first=level, last=level)


def tiled_cap(shape, level, height):
    """Tile the top four times, sharing each cut with the bevel so the slab stays closed."""
    mesh = gw.draw(shape, level=level)
    p = mesh.positions
    z = p[:, 2].max()
    low, high = p[p[:, 2] == z].min(0), p[p[:, 2] == z].max(0)
    vertices = np.column_stack((p, mesh.normals, mesh.uv0))
    triangles = []
    for face in mesh.indices:
        on_top = p[face, 2] == z
        if on_top.all():
            continue
        if on_top.sum() == 2 and np.ptp(p[face[on_top], 0]) > 0:
            anchor, a, b = vertices[np.roll(face, -on_top.argmin())]
            cuts = np.linspace(a, b, 5)
            triangles.extend((anchor, u, v) for u, v in zip(cuts, cuts[1:]))
        else:
            triangles.append(vertices[face])

    xs = np.linspace(low[0], high[0], 5)
    offsets = (8, 2, 13, 4, 8)
    for i in range(4):
        corners = [(xs[i+u], (low[1], high[1])[v], z, 0, 0, 1, u, (offsets[i+u]+(height-16)*v)/height)
                   for u, v in ((0, 0), (1, 0), (1, 1), (0, 1))]
        a, b, c, d = corners
        triangles.extend(((a, b, c), (a, c, d)))
    rows = np.asarray(triangles).reshape(-1, 8)
    faces = np.arange(len(rows)).reshape(-1, 3)
    return gw.mesh(rows[:, :3], faces, normals=rows[:, 3:6], uv0=rows[:, 6:])
