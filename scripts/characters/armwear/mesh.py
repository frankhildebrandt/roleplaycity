"""Cut flared panels, open-work bands and narrow ties on a shared cylindrical pattern."""

import numpy as np

import layers_drape
from complexion import fade
from gltf import normals
from layers_mesh import boundary
from underwear.finish import export
from underwear.panels import BUTTON, CLOTH, STITCH

WRIST = 1.94


def ring(count=24):
    return np.linspace(-np.pi, np.pi, count, endpoint=False)


def ease(length):
    """Allow room for the flexed elbow and the turned edge of either glove."""
    return 4.8 + 3.2 * fade(0.28, 0.04, abs(length - 1)) + 2.4 * fade(1.69, 1.81, length)


class Sleeve:
    def __init__(self, arm):
        self.arm = arm
        self.patterns = []
        self.faces = []
        self.roles = []
        self.count = 0

    def panel(self, length, angle, height, role=CLOTH, *, closed=True, lace=0, thickness=None, fall=0):
        """Join adjacent rows. Fall measures the free length along the forearm in millimetres."""
        length, angle, height, lace, fall = np.broadcast_arrays(length, angle, height, lace, fall)
        rows, columns = length.shape
        inside = np.full_like(height, -1) if thickness is None else height - thickness
        self.patterns.append(np.column_stack([v.ravel() for v in (length, angle, height, lace, inside, fall)]))
        ids = np.arange(self.count, self.count + length.size).reshape(rows, columns)
        self.count += length.size
        start = ids[:-1] if closed else ids[:-1, :-1]
        other = np.roll(ids[:-1], -1, axis=1) if closed else ids[:-1, 1:]
        role = np.broadcast_to(role, start.shape)
        a, b = start[role >= 0], other[role >= 0]
        faces = np.column_stack((a, a + columns, b, b, a + columns, b + columns)).reshape(-1, 3)
        if self.arm.sign < 0:
            faces = faces[:, ::-1]
        self.faces.append(faces)
        self.roles.append(np.repeat(role[role >= 0], 2))
        return ids

    def band(self, start, end, role=CLOTH, *, rise=0, rows=2, angle=None):
        """A narrow annular band with optional scalloped or diagonal ends."""
        angle = ring() if angle is None else angle
        length = np.linspace(*np.broadcast_arrays(start, end, angle)[:2], rows)
        self.panel(length, angle, ease(length) + rise, role, lace=np.linspace(0, 1, rows)[:, None])

    def stud(self, length, angle, radius=5, height=5, *, base=ease):
        """Bevel a small clasp around its own centre on the fabric."""
        phi = ring(8)
        size = np.array([[1], [0.83], [0.34]]) * radius
        h = length + size * np.sin(phi) / 250
        a = angle + size * np.cos(phi) / 41
        lift = np.array([[-1], [height * 0.72], [height]])
        rim = self.panel(h, a, base(h) + lift, BUTTON)[-1]
        if self.arm.sign < 0:
            rim = rim[::-1]
        cap = np.column_stack((rim[2:], rim[1:-1], np.full(len(rim) - 2, rim[0])))
        self.faces.append(cap)
        self.roles.append(np.full(len(cap), BUTTON))

    def save(self, name, *, grain=None):
        """Close fitted edges against the skin. Free hems and tapes keep a narrow turned edge."""
        length, angle, height, lace, inside, fall = np.vstack(self.patterns).T
        p, n, weights, deltas = self.arm.sample(length, angle)
        outer = p + height[:, None] * n * 0.001
        faces = np.vstack(self.faces)
        a, b = boundary(faces).T
        ids, inverse = np.unique((a, b), return_inverse=True)
        c, d = inverse.reshape(2, -1) + len(p)
        shell = np.vstack((faces, np.column_stack((b, a, c)), np.column_stack((b, c, d))))
        trim = np.concatenate((*self.roles, np.full(2 * len(a), STITCH)))

        def extend(data):
            return np.concatenate((data, data[ids]))

        points = np.vstack((outer, p[ids] + 0.001 * inside[ids, None] * n[ids]))
        smooth = normals(outer, faces)
        smooth = np.vstack((smooth, normals(points, shell)[len(p):]))
        uv = extend(grain(length, angle)) if grain else None
        drape = layers_drape.encode(0.001 * extend(fall)[:, None] * self.arm.forearm) if fall.any() else None
        export(self.arm.model, name, shell, trim, points, extend(weights),
               {k: extend(v) for k, v in deltas.items()}, smooth, extend(lace), fabric_uv=uv, drape=drape)
