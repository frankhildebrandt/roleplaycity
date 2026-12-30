"""Raise folds out of the cloth and hang shirt tails, collars, bows and buttons from it."""

import numpy as np
from scipy.spatial import ConvexHull

import layers_drape
from complexion import fade
from corvane.soft_pattern import densify
from gltf import normals
from layers_mesh import boundary
from underwear import finish
from underwear.flounces import Line, Strand, Trim, spread, trace, unit
from underwear.notions import anchor, fastener
from underwear.panels import BAND, BUTTON, CLOTH

ANGLES = np.linspace(-np.pi, np.pi, 97)


def relief(piece, height, near=None, fine=8):
    """Raise the cloth by height(values) in millimetres and turn the normals of the folds."""
    if near is not None:
        densify(piece, lambda: np.where(near(piece.values), 0, np.inf), fine)
    v = piece.values
    faces = piece.faces[piece.material >= CLOTH]
    lift = np.maximum(0, height(v))
    v["outer"] += 0.001 * lift[:, None] * v["normal"]
    raised = faces[(lift[faces] > 0.02).any(axis=1)]
    inner = np.setdiff1d(raised, boundary(faces))
    v["normal"][inner] = normals(v["outer"], faces)[inner]


def crease(phase):
    """Return round folds between 0 and 1 with narrow valleys."""
    return abs(np.cos(0.5 * phase))**0.7


def wander(v, scale=1):
    """Vary gathers so that neighbouring folds do not run in parallel."""
    return scale * (np.sin(0.061 * v["x"] + 0.043 * v["y"]) + 0.6 * np.sin(0.027 * v["x"] - 0.083 * v["y"] + 1))


def contour(block, height, centre):
    """Return the radius of the body at one height for every angle, without its hollows."""
    points = block.values["points"]
    triangles = points[block.faces[block.torso | block.legs]]
    above = triangles[:, :, 1] > height
    crossing = above != np.roll(above, 1, axis=1)
    a, b = triangles[crossing], np.roll(triangles, 1, axis=1)[crossing]
    ring = a + ((height - a[:, 1]) / (b[:, 1] - a[:, 1]))[:, None] * (b - a)
    ring = ring[abs(ring[:, 0]) < 0.24][:, [0, 2]] - [0, centre]
    planes = ConvexHull(ring).equations
    rays = np.stack((np.sin(ANGLES), -np.cos(ANGLES)))
    reach = planes[:, :2] @ rays
    return np.where(reach > 1e-6, -planes[:, 2:] / np.maximum(reach, 1e-6), np.inf).min(axis=0)


class Drape(Trim):
    """Loose cloth of a soft top."""

    def __init__(self, piece, block):
        super().__init__(piece, block)
        self.shading = []

    def tail(self, distance, length, *, ease=6, fold=0, turns=9, step=0.013, rows=8, drop=0.022, edge=BAND, hem=0.12):
        """Hang a shirt tail around the whole body. It falls straight from the widest place above, ease widens it
        towards the hem, and length may depend on the angle from the breastbone."""
        centre = -0.035
        for values, run, closed in trace(self.piece, distance):
            line = Line(values, run, closed, step)
            x, top, z = line.points.T
            angle = np.arctan2(x, centre - z)
            own = np.hypot(x, z - centre)
            reach = 0.001 * (length(angle) if callable(length) else np.full(len(angle), float(length)))
            t = np.append(np.linspace(0, 1 - hem, rows - 1), 1)
            levels = np.linspace(top.min() - reach.max() - 0.01, top.max(), 14)[::-1]
            shape = np.array([contour(self.block, level, centre) for level in levels])
            slack = np.linspace(0, drop, len(shape))[:, None]
            shape = np.maximum.accumulate(shape + slack) - slack
            around = np.array([np.interp(angle, ANGLES, row) for row in shape])
            columns = np.arange(len(angle))
            grid = []
            for s in t:
                y = top - s * reach
                place = np.interp(y, levels[::-1], np.arange(len(levels))[::-1])
                low = np.minimum(place.astype(int), len(levels) - 2)
                body = around[low, columns] + (place - low) * (around[low + 1, columns] - around[low, columns])
                wave = 0.001 * fold * s**0.8 * (1 + np.cos(turns * angle + 0.7 * np.sin(2 * angle)))
                loose = body + 0.0012 + 0.001 * ease * fade(-0.2, 1, s) + wave
                radius = own + fade(0, 0.3, s) * (np.maximum(loose, own + 0.0004 * ease * s) - own)
                grid.append(np.column_stack((radius * np.sin(angle), y, centre - radius * np.cos(angle))))
            roles = np.full((rows - 1, 2 * len(angle)), CLOTH)
            roles[-1] = edge
            self.shading.append((self.count, line.up, fade(0.6, 0, t)))
            self.sheet(line, np.array(grid), t, np.tile(roles.ravel(), 2),
                       (np.arange(rows) == rows - 2).astype(float), 0.012)

    def stand(self, distance, height, *, lean=0.0, role=BAND, keep=None):
        """Raise a collar from a line around the neck. It leans forward below the chin."""
        t = np.linspace(0, 1, 4)
        for values, run, closed in trace(self.piece, distance, keep):
            line = Line(values, run, closed, 0.009)
            away = unit(line.points * [1, 0, 1] + [0, 0, 0.02])
            rise = 0.001 * height * line.ends(0.02)
            tilt = lean + 0.45 * np.maximum(0, -away[:, 2])
            grid = [line.points + 0.0008 * line.up + (rise * s)[:, None] * [0, 1, 0]
                    + (tilt * rise * s + 0.0015 * np.sin(np.pi * s))[:, None] * away for s in t]
            self.sheet(line, np.array(grid), np.zeros(4), role, np.zeros(4), 0)

    def spot(self, x, y, rear=0):
        """Find the corner of the cloth next to a place of the pattern and its frame."""
        v = self.piece.values
        used = np.unique(self.piece.faces[self.piece.material >= CLOTH])
        gap = np.hypot(v["x"][used] - x, v["y"][used] - y) + 200 * abs(v["back"][used] - rear)
        i = used[gap.argmin()]
        skin = np.unique(self.block.faces)
        below = skin[np.linalg.norm(self.block.values["points"][skin] - v["points"][i], axis=1).argmin()]
        normal = unit(self.block.values["normal"][below])
        across = unit(np.cross([0, 1, 0], normal)) if abs(normal[1]) < 0.9 else np.array([1.0, 0, 0])
        frame = np.array([across, np.cross(normal, across), normal])
        return v["outer"][i], frame, {key: v[key][i] for key in self.data}

    def tie(self, x, y, scale, *, rear=0, ribbons=60, depth=0.7, spread_out=0.18, turn=0, lift=0):
        """Knot two ribbon ends into a bow anywhere on the cloth, with a knot of the same ribbon. Lift clears folds."""
        centre, frame, root = self.spot(x, y, rear)
        centre = centre + 0.001 * lift * frame[2]
        c, s = np.cos(turn), np.sin(turn)
        frame = np.array([[c, s, 0], [-s, c, 0], [0, 0, 1]]) @ frame
        for local, faces, role in fastener(True):
            size = [0.8, 0.8, 0.6] if role == BUTTON else [1, 1, depth]
            points = centre + (local * size) @ frame * 0.001 * scale
            self.add(points, faces, BAND, spread(root, len(points)), np.zeros(len(points)))
        t, down = np.linspace(0, 1, 6), unit(np.array([0, -1.0, 0]) + frame[2, 1] * frame[2])
        for side in (-1, 1) if ribbons else ():
            reach = 0.001 * ribbons * (1 if side > 0 else 0.86)
            spine = centre + np.outer(0.0025 * scale * depth + 0.012 * t, frame[2]) + np.outer(reach * t, down)
            spine += np.outer(side * (0.003 * scale * (1 - t) + spread_out * reach * t**0.8), frame[0])
            half = 0.0024 * scale * frame[0]
            self.sheet(Strand.at(root, frame[2]), np.stack((spine - half, spine + half), axis=1), t, BAND,
                       np.zeros(6), 0.02)

    def button(self, x, y, scale=1):
        """Sew a flat button onto the front."""
        face, mix = anchor(self.piece, y, x)
        v = self.piece.values
        normal = unit(mix @ v["normal"][face])
        across = unit(np.cross([0, 1, 0], normal))
        frame = np.array([across, np.cross(normal, across), normal])
        root = {key: mix @ v[key][face] for key in self.data}
        for local, faces, role in fastener(False):
            points = mix @ v["outer"][face] + (local * [1, 1, 0.6]) @ frame * 0.001 * scale
            self.add(points, faces, role, spread(root, len(points)), np.zeros(len(points)))

    def buttons(self, spots, scale=1):
        for x, y in spots:
            self.button(x, y, scale)

    def turned(self, points, faces):
        """Let the upper part of a tail take the light like the cloth it grows out of."""
        result = normals(points, faces)
        for first, up, share in self.shading:
            size = len(share) * len(up)
            goal = np.tile(up, (len(share), 1))
            weight = np.repeat(share, len(up))[:, None]
            outer = slice(first, first + size)
            result[outer] = unit(weight * goal + (1 - weight) * result[outer])
        return result

    def export(self, name):
        points, faces = np.vstack(self.points), np.vstack(self.faces)
        data = {key: np.vstack(rows) for key, rows in self.data.items()}
        weights = data.pop("weights")
        deltas = {key: rows for key, rows in data.items() if np.any(abs(rows) > 1e-7)}
        finish.export(self.block.model, name, faces, np.concatenate(self.roles), points, weights, deltas,
                      self.turned(points, faces), np.concatenate(self.lace),
                      drape=layers_drape.encode(np.vstack(self.fall)))
