"""Cut one welded surface into skin, cloth and trim, keeping the UV seams per corner."""

import numpy as np


SKIN, LEGS = -1, -2
CLOTH, BAND, STITCH, LACE, BUTTON = range(5)


class Panels:
    """Split both sides of a cut edge once, including neighbours with another material."""

    def __init__(self, faces, corners, values):
        ids, indices = np.unique(faces, return_inverse=True)
        self.faces = indices.reshape(-1, 3)
        self.uv = corners
        self.values = {name: data[ids] for name, data in values.items()}
        self.material = np.full(len(faces), CLOTH)
        self.legs = None

    @property
    def points(self):
        return self.values["points"]

    def cut(self, distance, outside, inside=CLOTH):
        """Assign the negative half of a millimetre pattern to its new material."""
        d = np.where(abs(distance) < 0.35, 0, distance)
        a = self.faces[self.material == inside]
        b = np.roll(a, -1, axis=1)
        cross = d[a] * d[b] < 0
        edges = np.column_stack((a[cross], b[cross]))
        if len(edges):
            unique = np.unique(np.sort(edges, axis=1), axis=0)
            self._split(unique, d)
            d = np.append(d, np.zeros(len(unique)))
        self.material[(self.material == inside) & (d[self.faces].sum(axis=1) < 0)] = outside

    def binding(self, distance, width, material):
        """Measure lace from its free edge to the join with the opaque main panel."""
        self.values["across"] = distance / width
        self.cut(distance - width, material)
        if material == LACE:
            across = np.clip(self.values["across"], 0, 1)
            self.values["lace"] = np.minimum(self.values.get("lace", 1), across)

    def seam(self, distance, width=3, material=STITCH):
        """Insert a continuous strip between two parallel cuts, even on a coarse triangle."""
        temporary = -3
        self.values["guide"] = distance
        self.cut(distance - width * 0.5, temporary)
        self.cut(self.values["guide"] + width * 0.5, CLOTH, temporary)
        self.material[self.material == temporary] = material

    def _split(self, edges, d):
        """Interpolate shape deltas and joint weights with the same fraction as the position."""
        size = len(self.points)
        a, b = edges.T
        t = d[a] / (d[a] - d[b])
        for key, data in self.values.items():
            mix = t if data.ndim == 1 else t[:, None]
            self.values[key] = np.concatenate((data, data[a] + mix * (data[b] - data[a])))

        lookup = {int(i) * size + int(j): n for n, (i, j) in enumerate(edges, size)}
        first = self.faces
        second = np.roll(first, -1, axis=1)
        keys = np.minimum(first, second) * size + np.maximum(first, second)
        split = np.isin(keys, list(lookup))
        keep = ~split.any(axis=1)
        faces, coords, labels = [], [], []
        for row in np.flatnonzero(~keep):
            sides = split[row]
            start = next(i for i in range(3) if sides[i] and not sides[(i + 1) % 3])
            i, j, k = start, (start + 1) % 3, (start + 2) % 3
            a, b, c = first[row, [i, j, k]]
            u, v, w = self.uv[row, [i, j, k]]
            ab = lookup[keys[row, i]]
            uv = u + (v - u) * d[a] / (d[a] - d[b])
            if sides[k]:
                ca = lookup[keys[row, k]]
                wu = u + (w - u) * d[a] / (d[a] - d[c])
                faces.extend(((a, ab, ca), (ab, b, c), (ab, c, ca)))
                coords.extend(((u, uv, wu), (uv, v, w), (uv, w, wu)))
                labels.extend([self.material[row]] * 3)
            else:
                faces.extend(((a, ab, c), (ab, b, c)))
                coords.extend(((u, uv, w), (uv, v, w)))
                labels.extend([self.material[row]] * 2)

        self.faces = np.vstack((first[keep], faces))
        self.uv = np.concatenate((self.uv[keep], coords))
        self.material = np.concatenate((self.material[keep], labels))
