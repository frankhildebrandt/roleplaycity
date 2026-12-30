"""Hang ruffles, fringes and bows from any line of a finished pattern. They form a part of their own, which the
wardrobe leaves out below shirts and jackets."""

from copy import deepcopy

import numpy as np
from scipy.spatial import cKDTree

import layers_drape
from complexion import fade
from dresses.shell import loops
from gltf import normals
from underwear import finish
from underwear.notions import anchor, fastener
from underwear.panels import BAND, CLOTH, LACE

PLY = 0.0009


def unit(vectors):
    return vectors / np.maximum(1e-9, np.linalg.norm(vectors, axis=-1, keepdims=True))


def trace(piece, distance, keep=None):
    """Yield the ordered points where a distance in millimetres is zero, as an index run and whether it is closed."""
    side = deepcopy(piece)
    side.values["trace"] = distance
    side.values["keep"] = np.ones(len(distance)) if keep is None else keep.astype(float)
    side.material[:] = np.where(side.material >= 0, CLOTH, side.material)
    side.cut(side.values["trace"], -9)
    for ring in loops(side.faces[side.material == CLOTH]):
        on = (abs(side.values["trace"][ring]) < 0.36) & (side.values["keep"][ring] > 0.5)
        if on.all():
            yield side.values, ring, True
        elif on.any():
            start = np.flatnonzero(~on)[0]
            ring, on = np.roll(ring, -start), np.roll(on, -start)
            breaks = np.flatnonzero(np.diff(on.astype(int))) + 1
            for run in np.split(ring, breaks)[1::2]:
                if len(run) > 2:
                    yield side.values, run, False


class Line:
    """Walk a run of the pattern at even steps and carry every value of the cloth along."""

    def __init__(self, values, run, closed, step):
        points = values["points"][run]
        if closed:
            points = np.vstack((points, points[:1]))
        along = np.append(0, np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1)))
        count = max(4, round(along[-1] / step))
        self.steps = np.linspace(0, along[-1], count, endpoint=not closed)
        self.closed, self.length = closed, along[-1]
        first = np.clip(np.searchsorted(along, self.steps, side="right") - 1, 0, len(points) - 2)
        share = (self.steps - along[first]) / np.maximum(1e-9, along[first + 1] - along[first])
        self.values = {}
        for key, data in values.items():
            a, b = data[run[first]], data[run[(first + 1) % len(run)]]
            self.values[key] = a + (share if data.ndim == 1 else share[:, None]) * (b - a)
        self.points = self.values["outer"]
        self.up = unit(self.values["normal"])
        if closed:
            tangent = np.roll(self.points, -1, axis=0) - np.roll(self.points, 1, axis=0)
        else:
            tangent = np.gradient(self.points, axis=0)
        self.along = unit(tangent)

    def down(self):
        """Point down the cloth, following its slope."""
        fall = np.array([0, -1.0, 0])
        return unit(fall - (self.up @ fall)[:, None] * self.up)

    def waves(self, pitch):
        """Return the phase of folds every pitch millimetres, with a whole number of them on a closed line."""
        turns = 1000 * self.length / pitch
        return 2 * np.pi * (max(1, round(turns)) if self.closed else turns) * self.steps / self.length

    def ends(self, reach):
        """Taper an open flounce towards both ends."""
        if self.closed:
            return np.ones(len(self.steps))
        return 0.25 + 0.75 * fade(0, reach, np.minimum(self.steps, self.length - self.steps))


class Trim:
    """Collect loose cloth on a garment. Its free parts follow the nearest skin, its seams the cloth they hang from."""

    def __init__(self, piece, block, *, follow=True):
        self.piece, self.block, self.follow = piece, block, follow
        self.keys = [key for key in finish.targets(piece, block.model)]
        self.tree = cKDTree(block.values["points"])
        self.points, self.faces, self.roles, self.lace, self.fall = [], [], [], [], []
        self.data = {key: [] for key in ("weights", *self.keys)}
        self.count = 0

    def add(self, points, faces, roles, root, free, *, lace=0, swing=0):
        """Blend from the seam values at free = 0 to the surface below at free = 1. The cloth follows it early on, so
        that a raised thigh lifts a skirt instead of cutting through it."""
        follow = np.sqrt(free)[:, None] if self.follow else 0
        distance, near = self.tree.query(points, k=16)
        share = 1 / (0.015**2 + distance**2)**2
        share /= share.sum(axis=1, keepdims=True)
        size = len(points)
        for key, rows in self.data.items():
            data = self.block.values.get(key)
            below = root[key] if data is None else np.sum(share[:, :, None] * data[near], axis=1)
            rows.append(root[key] + follow * (below - root[key]))
        self.points.append(points)
        self.faces.append(faces + self.count)
        self.roles.append(np.broadcast_to(roles, len(faces)))
        self.lace.append(np.broadcast_to(lace, size))
        fall = np.zeros((size, 3))
        fall[:, 1] = -swing * free
        self.fall.append(fall)
        self.count += size

    def sheet(self, line, grid, free, role, lace, swing):
        """Give an open or closed strip of cloth two plies and seal its rim."""
        rows, columns = grid.shape[:2]
        flat = grid.reshape(-1, 3)
        index = np.arange(rows * columns).reshape(rows, columns)
        a, b = index[:-1], index[1:]
        c, d = np.roll(b, -1, axis=1), np.roll(a, -1, axis=1)
        faces = np.stack((a, b, c, a, c, d), axis=-1)
        faces = (faces if line.closed else faces[:, :-1]).reshape(-1, 3)
        turned = normals(flat, faces)
        if np.sum(turned.reshape(grid.shape) * line.up) < 0:
            faces, turned = faces[:, ::-1], -turned
        plies = np.vstack((flat, flat - PLY * turned))
        both = np.vstack((faces, faces[:, ::-1] + len(flat)))
        root = {key: np.tile(line.values[key], (2 * rows, 1)) for key in self.data}
        free = np.tile(np.repeat(free, columns), 2)
        self.add(plies, both, role, root, free, lace=np.tile(np.repeat(lace, columns), 2), swing=swing)

    def flounce(self, distance, length, *, keep=None, flare=0.35, fold=5, pitch=34, role=CLOTH, out=0,
                step=0.0045, rows=5, taper=0.05, swing=0.010):
        """Gather a strip along a line. Length and fold depth are millimetres, flare tilts it off the body, and out
        turns it from hanging down to standing off its own edge."""
        t = np.linspace(0, 1, rows)
        for values, run, closed in trace(self.piece, distance, keep):
            line = Line(values, run, closed, step)
            phase, ends = line.waves(pitch), line.ends(taper)
            edge = unit(np.cross(line.along, line.up))
            fall = unit((1 - out) * line.down() + out * edge)
            reach = 0.001 * length * ends
            grid = []
            for s in t:
                lift = 0.0012 + flare * reach * s + 0.001 * fold * ends * s**0.7 * (1 + np.cos(phase))
                sway = 0.0006 * fold * ends * s * np.sin(phase)
                grid.append(line.points + lift[:, None] * line.up + (reach * s)[:, None] * fall
                            + sway[:, None] * line.along)
            lace = 1 - t if role == LACE else np.zeros(rows)
            self.sheet(line, np.array(grid), t, role, lace, swing)

    def fringe(self, distance, length, *, keep=None, gap=0.0085, width=0.0052, role=BAND, swing=0.022):
        """Hang separate cords of slightly different lengths side by side."""
        t = np.linspace(0, 1, 5)
        for values, run, closed in trace(self.piece, distance, keep):
            line = Line(values, run, closed, gap)
            down, half = line.down(), 0.5 * width * line.along
            for i, start in enumerate(line.points):
                reach = 0.001 * length * (0.93 + 0.07 * np.sin(2.4 * i))
                spine = start + np.outer(0.0016 + 0.10 * reach * t, line.up[i]) + np.outer(reach * t, down[i])
                grid = np.stack((spine - half[i], spine + half[i]), axis=1)
                strand = Strand(line, i)
                self.sheet(strand, grid, t, role, np.zeros(5), swing)

    def bow(self, x, height, scale, *, ribbons=0, depth=1, back=False):
        """Tie a ribbon onto the front, the side or the back of the cloth, with two loose ends of the given length. A low depth
        presses the loops of a wide ribbon flat."""
        face, mix = anchor(self.piece, height, x, back=back)
        values = self.piece.values
        centre, normal = mix @ values["outer"][face], unit(mix @ values["normal"][face])
        across = unit(np.cross([0, 1, 0], normal))
        frame = np.array([across, np.cross(normal, across), normal])
        root = {key: mix @ values[key][face] for key in self.data}
        for local, faces, role in fastener(True):
            points = centre + (local * [1, 1, depth]) @ frame * 0.001 * scale
            self.add(points, faces, role, spread(root, len(points)), np.zeros(len(points)))
        t = np.linspace(0, 1, 6)
        for side in (-1, 1) if ribbons else ():
            spine = centre + np.outer(0.002 * scale * depth + 0.014 * t, normal) - np.outer(0.001 * ribbons * t, frame[1])
            spine += np.outer(side * (0.003 * scale + 0.00014 * ribbons * np.sin(1.7 * t)), across)
            half = 0.0028 * scale * across
            strand = Strand.at(root, normal)
            self.sheet(strand, np.stack((spine - half, spine + half), axis=1), t, BAND, np.zeros(6), 0.02)

    def export(self, name):
        points, faces = np.vstack(self.points), np.vstack(self.faces)
        data = {key: np.vstack(rows) for key, rows in self.data.items()}
        weights = data.pop("weights")
        deltas = {key: rows for key, rows in data.items() if np.any(abs(rows) > 1e-7)}
        finish.export(self.block.model, name, faces, np.concatenate(self.roles), points, weights, deltas,
                      normals(points, faces), np.concatenate(self.lace),
                      drape=layers_drape.encode(np.vstack(self.fall)))


def spread(root, count):
    return {key: np.broadcast_to(data, (count, len(data))) for key, data in root.items()}


class Strand:
    """Anchor both edges of one narrow ribbon to a single point of the pattern."""

    closed = False

    def __init__(self, line, i):
        self.values = {key: np.repeat(data[i:i + 1], 2, axis=0) for key, data in line.values.items()}
        self.up = np.repeat(line.up[i:i + 1], 2, axis=0)

    @classmethod
    def at(cls, root, normal):
        strand = cls.__new__(cls)
        strand.values, strand.up = spread(root, 2), np.stack((normal, normal))
        return strand
