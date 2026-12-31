"""Bars, bands, sacks and boxes that map straight into a cargo atlas. Author +Z up, front -Y."""

import greenware as gw
import numpy as np


class Patches:
    """Collect faces with their own normals and texture coordinates, then hand over one mesh."""

    def __init__(self):
        self.points, self.normals, self.uv, self.faces = [], [], [], []

    def grid(self, points, normals, u, v, region):
        """Rows of points, each row running to the right of the one below it as seen from outside."""
        points = np.asarray(points, float)
        rows, columns = points.shape[:2]
        start = sum(map(len, self.points))
        self.points.append(points.reshape(-1, 3))
        self.normals.append(np.broadcast_to(normals, points.shape).reshape(-1, 3))
        u, v = region.uv(np.broadcast_to(u, (rows, columns)), np.broadcast_to(v, (rows, columns)))
        self.uv.append(np.stack((u, v), axis=-1).reshape(-1, 2))
        i = start + np.arange(rows*columns).reshape(rows, columns)
        a, b, c, d = (part.ravel() for part in (i[:-1, :-1], i[:-1, 1:], i[1:, 1:], i[1:, :-1]))
        self.faces += [np.column_stack((a, b, c)), np.column_stack((a, c, d))]

    def fan(self, points, normal, u, v, region):
        """A flat convex face, counter-clockwise from outside."""
        start, n = sum(map(len, self.points)), len(points)
        self.points.append(np.asarray(points, float))
        self.normals.append(np.broadcast_to(normal, (n, 3)))
        self.uv.append(np.column_stack(region.uv(u, v)))
        self.faces.append(np.array([(start, start+i, start+i+1) for i in range(1, n-1)]))

    def shape(self):
        points, faces = np.concatenate(self.points), np.concatenate(self.faces)
        a, b, c = points[faces].transpose(1, 0, 2)
        solid = np.linalg.norm(np.cross(b-a, c-a), axis=1) > 1e-9
        return gw.mesh(points, faces[solid], normals=np.concatenate(self.normals), uv0=np.concatenate(self.uv))


def quad(patches, corners, region, u=(0, 1), v=(0, 1)):
    """Four corners from the lower left, counter-clockwise from outside. The top edge reads v[0]."""
    a, b, c, d = np.asarray(corners, float)
    normal = np.cross(b-a, d-a)
    patches.grid([[a, b], [d, c]], normal/np.linalg.norm(normal), [u, u], [[v[1]]*2, [v[0]]*2], region)


def block(patches, low, high, sides, top=None, floor=None):
    """An axis-aligned box. Sides are (region, u, v) for the faces -Y, +X, +Y and -X, None to omit."""
    (x0, y0, z0), (x1, y1, z1) = low, high
    ring = ((x0, y0), (x1, y0), (x1, y1), (x0, y1))
    for (a, b), look in zip(zip(ring, ring[1:] + ring[:1]), sides):
        if look:
            quad(patches, ((*a, z0), (*b, z0), (*b, z1), (*a, z1)), *look)
    if top:
        quad(patches, [(*p, z1) for p in ring], *top)
    if floor:
        quad(patches, [(*p, z0) for p in ring[::-1]], *floor)


def section(low, high, cuts):
    """Eight points around a bar, counter-clockwise from +X. One cut per corner from the lower left."""
    (y0, z0), (y1, z1), (a, b, c, d) = low, high, cuts
    return np.array(((y0+a, z0), (y1-b, z0), (y1, z0+b), (y1, z1-c), (y1-c, z1), (y0+d, z1), (y0, z1-d), (y0, z0+a)))


NORMALS = np.array(((0, 0, -1), (0, 1, 0), (0, 0, 1), (0, -1, 0)), float)


def bar(patches, stations, sections, sides, ends, u):
    """A sawn piece along X. Rounded edges blend the normals of the flat faces next to them.

    Sides lists the regions of the bottom, +Y, top and -Y face. Ends holds those at -X and +X.
    """
    x = np.asarray(stations, float)
    ring = np.array([[(at, y, z) for y, z in outline] for at, outline in zip(x, sections)])
    reach = np.interp(x, x[[0, -1]], u)
    for i, region in enumerate(sides):
        a, b = 2*i, 2*i+1
        normal = NORMALS[i]
        patches.grid(ring[:, (a, b)].transpose(1, 0, 2)[::-1], normal, reach, [[0], [1]], region)
        corner = np.array([[normal]*len(x), [NORMALS[(i+1) % 4]]*len(x)])
        patches.grid(ring[:, (b, (b+1) % 8)].transpose(1, 0, 2)[::-1], corner[::-1], reach, .035, region)
    low, high = ring[..., 1:].min((0, 1)), ring[..., 1:].max((0, 1))
    for outline, region, sign in ((ring[0, ::-1], ends[0], -1), (ring[-1], ends[1], 1)):
        y, z = ((outline[:, 1:] - low)/(high-low)).T
        patches.fan(outline, (sign, 0, 0), y if sign > 0 else 1-y, 1-z, region)


def hoop(low, high, radius, steps):
    """A closed outline around a rectangle with rounded corners, counter-clockwise from +X."""
    (y0, z0), (y1, z1) = low, high
    corners = ((y0+radius, z0+radius, 180), (y1-radius, z0+radius, 270), (y1-radius, z1-radius, 0),
               (y0+radius, z1-radius, 90))
    turns = [(y, z, np.radians(start + 90*i/steps)) for y, z, start in corners for i in range(steps+1)]
    normals = np.array([(np.cos(t), np.sin(t)) for _, _, t in turns])
    return np.array([(y, z) for y, z, _ in turns]) + radius*normals, normals


def band(patches, x, width, outline, normals, thickness, region, edges=True, closed=True):
    """A flexible strap around the load. Its outer face lies on the outline.

    The region spans the full atlas width and repeats once per metre."""
    outer, out = (np.vstack((line, line[:1])) if closed else line for line in (outline, normals))
    inner = outer - out*thickness
    along = np.concatenate(((0,), np.cumsum(np.linalg.norm(np.diff(outer, axis=0), axis=1))))

    def rail(at, points):
        return np.column_stack((np.full(len(points), at), points))

    facing = np.column_stack((np.zeros(len(out)), out))
    left, right = x - width/2, x + width/2
    patches.grid([rail(left, outer), rail(right, outer)], [facing]*2, along, [[1], [0]], region)
    if edges:
        patches.grid([rail(left, inner), rail(left, outer)], (-1, 0, 0), along, 1, region)
        patches.grid([rail(right, outer), rail(right, inner)], (1, 0, 0), along, 0, region)
