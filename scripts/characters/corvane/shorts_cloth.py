"""Lay out, split and raise the cloth of one pair of shorts. All lengths are millimetres from the pelvis."""

from contextlib import contextmanager

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import boundary
from underwear.flounces import Trim
from underwear.panels import CLOTH, STITCH

KNEE = 440
ASIDE = -6


def smooth_max(a, b, radius=6):
    return radius * np.logaddexp(a / radius, b / radius)


class Cloth:
    """Read every coordinate from the current points, because each cut adds new ones."""

    def __init__(self, piece, block):
        self.piece, self.block = piece, block
        self.knee = 1000 * (block.hip - block.model.joints["calf_r"][1])
        ring = abs(self.y + 130) < 28
        side, depth = self.ax[ring], self.z[ring]
        self.thigh = np.array([side.max(), depth.min(), depth.max()])
        self.body = piece.values["outer"].copy()

    @property
    def v(self):
        return self.piece.values

    @property
    def x(self):
        return 1000 * self.piece.points[:, 0]

    @property
    def ax(self):
        return abs(self.x)

    @property
    def y(self):
        return 1000 * (self.piece.points[:, 1] - self.block.hip)

    @property
    def z(self):
        return 1000 * self.piece.points[:, 2]

    @property
    def leg(self):
        """The height scaled so that the knee of both rigs lies at -440."""
        return self.y * KNEE / self.knee

    @property
    def back(self):
        return fade(-80, 8, self.z)

    def axis(self):
        """Return the middle of the leg beside each point: across and in depth."""
        x, _, z = 1000 * self.block.model.joints["calf_r"]
        share = np.clip((self.y + 130) / (130 - self.knee), 0, 1.7)
        across = self.thigh[0] / 2
        depth = self.thigh[1:].mean()
        return across + share * (x - across), depth + share * (z + 5 - depth)

    @property
    def turn(self):
        """Degrees around the leg: 0 in front, 90 outside, 180 behind and -90 between the legs."""
        across, depth = self.axis()
        return np.degrees(np.arctan2(self.ax - across, depth - self.z))

    @property
    def girth(self):
        """Degrees around the hips from the centre front to 180 behind, the same on both sides."""
        return np.degrees(np.arctan2(self.ax, -self.z - 25))

    def away(self, degrees):
        """Millimetres around the leg from a line at the given angle, positive towards the outside and the back."""
        across, depth = self.axis()
        turn = (self.turn - degrees + 180) % 360 - 180
        return np.radians(turn) * np.hypot(self.ax - across, self.z - depth)

    def store(self, name, field):
        self.v[name] = np.broadcast_to(field, len(self.piece.points)).astype(float)
        return self.v[name]

    @contextmanager
    def only(self, inside):
        """Limit the next cuts to the cloth whose triangles have a positive mean of the given field."""
        piece = self.piece
        away = (piece.material == CLOTH) & (np.asarray(inside, float)[piece.faces].mean(axis=1) <= 0)
        piece.material[away] = ASIDE
        yield
        piece.material[piece.material == ASIDE] = CLOTH

    def seam(self, field, width=3, role=STITCH, within=None):
        with self.only(np.ones(len(self.piece.points)) if within is None else within):
            self.piece.seam(field, width, role)

    def split(self, field):
        """Put an edge along the zero line without changing any material."""
        self.store("line", field)
        for role in np.unique(self.piece.material[self.piece.material >= 0]):
            self.piece.cut(self.v["line"], role, role)

    def lap(self, field, height=2.2, role=None, lip=1.6, *, edge=0, within=None):
        """Raise the cloth on the negative side like a second layer with a turned edge."""
        def zone():
            return np.ones(len(self.piece.points)) if within is None else within(self)

        self.store("lap", field)
        with self.only(zone()):
            self.split(self.v["lap"])
            self.split(self.v["lap"] + lip)
            if edge:
                self.piece.seam(self.v["lap"] + lip + 4, edge)
            if role is not None:
                self.piece.cut(self.v["lap"], role)
        self.raise_by(height * fade(0, -lip, self.v["lap"]) * (1 if within is None else fade(0, 30, zone())))

    def raise_by(self, height):
        """Move the outer cloth along the skin normals. The skin edge below stays closed."""
        self.v["outer"] += 0.001 * np.asarray(height)[:, None] * self.v["normal"]

    def refine(self, size, near=None, *, upright=1.0):
        """Halve the longest edges of the cloth until they fit the size. A low upright allows tall triangles."""
        piece = self.piece
        for _ in range(60):
            chosen = piece.material >= 0
            if near is not None:
                chosen &= np.asarray(near(self), float)[piece.faces].max(axis=1) > 0
            if not halve(piece, chosen, 0.001 * size, upright):
                return

    def shade(self):
        """Turn the normals with the raised cloth and keep them along every edge that meets skin."""
        piece, v = self.piece, self.v
        keep = piece.material >= 0
        flat = piece.points + 0.0008 * v["normal"]
        turned = normals(v["outer"], piece.faces[keep]) - normals(flat, piece.faces[keep])
        turned[np.unique(piece.faces[~keep])] = 0
        turned[np.setdiff1d(np.arange(len(turned)), piece.faces[keep])] = 0
        total = v["normal"] + turned
        v["normal"] = total / np.linalg.norm(total, axis=1)[:, None]

    def trim(self, *, follow=False):
        return Trim(self.piece, self.block, follow=follow)


def halve(piece, chosen, size, upright):
    """Split each edge that is the longest one on both of its sides. Return whether anything changed."""
    first = piece.faces
    second = np.roll(first, -1, axis=1)
    count = len(piece.points)
    keys = np.minimum(first, second) * count + np.maximum(first, second)
    length = np.linalg.norm((piece.points[first] - piece.points[second]) * [1, upright, 1], axis=2)
    ends = np.sort(boundary(first), axis=1)
    length[np.isin(keys, ends[:, 0] * count + ends[:, 1])] = 0
    length += 1e-9 * (keys % 9973)
    longest = length.argmax(axis=1)
    rows = np.arange(len(first))
    best, peak = keys[rows, longest], length[rows, longest]
    edges, uses = np.unique(best[peak > size], return_counts=True)
    wanted = np.unique(best[chosen & (peak > size)])
    if not len(wanted):
        return False
    both = edges[uses == 2]
    split = np.intersect1d(both, spread(best, keys, peak > size, wanted))
    if not len(split):
        return False
    divide(piece, split, best, longest)
    return True


def spread(best, keys, long, wanted):
    """Follow the longest edges into the neighbours until each chain reaches one that both
    sides share."""
    while True:
        touched = long & np.isin(keys, wanted).any(axis=1)
        more = np.union1d(wanted, best[touched])
        if len(more) == len(wanted):
            return more
        wanted = more


def divide(piece, split, best, longest):
    """Insert the middle of each edge once and cut both neighbours in half."""
    count = len(piece.points)
    a, b = split // count, split % count
    for name, data in piece.values.items():
        piece.values[name] = np.concatenate((data, (data[a] + data[b]) / 2))
    rows = np.flatnonzero(np.isin(best, split))
    order = (longest[rows, None] + np.arange(3)) % 3
    p, q, r = np.take_along_axis(piece.faces[rows], order, axis=1).T
    u, v, w = np.take_along_axis(piece.uv[rows], order[:, :, None], axis=1).transpose(1, 0, 2)
    middle, centre = count + np.searchsorted(split, best[rows]), (u + v) / 2
    piece.faces[rows] = np.column_stack((p, middle, r))
    piece.uv[rows] = np.stack((u, centre, w), axis=1)
    piece.faces = np.vstack((piece.faces, np.column_stack((middle, q, r))))
    piece.uv = np.concatenate((piece.uv, np.stack((centre, v, w), axis=1)))
    piece.material = np.append(piece.material, piece.material[rows])
