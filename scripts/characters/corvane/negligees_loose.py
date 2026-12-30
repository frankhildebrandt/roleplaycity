"""Closed two-ply cloth that lies over a finished gown: bands, flounces, capes, ribbons and fluffy edges."""

from types import SimpleNamespace

import numpy as np
from scipy.spatial import cKDTree

from complexion import fade
from corvane.negligees_rows import even, resampled
from dresses.applique import Surface
from dresses.shell import unit
from gltf import normals
from underwear.flounces import trace
from underwear.notions import fastener
from underwear.panels import BAND, CLOTH, LACE
from underwear.ties import NAPE

PLY = 0.0016


class Loose:
    """Collect loose cloth and append it to the shell of the gown."""

    def __init__(self, shell, piece, body, model, hull, breadth):
        self.shell, self.piece, self.model, self.hull = shell, piece, model, hull
        self.breadth = breadth   # Metres across the body for each mm of the pattern.
        self.body, self.tree = body, cKDTree(body[:, :3])
        rows = [np.column_stack((piece.values["outer"], body[:, 3:])), *shell.rows]
        faces = [piece.faces, *(part + len(body) for part in shell.faces)]
        whole = SimpleNamespace(rows=rows, faces=faces)
        self.front, self.back = Surface(whole), Surface(whole, back=True)

    def near(self, points):
        """Blend weights and body shapes of the closest skin."""
        distance, ids = self.tree.query(points, k=12)
        share = 1 / (0.015**2 + distance**2)**2
        share /= share.sum(axis=1, keepdims=True)
        return np.sum(share[:, :, None] * self.body[ids, 3:], axis=1)

    def sheet(self, grid, roles, *, closed=False, ply=PLY):
        """Give a grid of packed rows two plies and seal all its edges. Roles run from row to row."""
        rows, columns, size = grid.shape
        flat = grid.reshape(-1, size)
        index = np.arange(rows * columns).reshape(rows, columns)
        a, c = index[:-1], index[1:]
        b, d = np.roll(a, -1, axis=1), np.roll(c, -1, axis=1)
        quads = np.stack((a, b, c, b, d, c), axis=-1)
        quads = quads if closed else quads[:, :-1]
        faces = quads.reshape(-1, 3)
        turned = normals(flat[:, :3], faces)
        inner = flat.copy()
        inner[:, :3] -= ply * turned
        ids = np.concatenate((self.shell.add(flat), self.shell.add(inner)))
        shift = len(flat)
        roles = np.repeat(np.broadcast_to(roles, rows - 1), faces.size // 3 // (rows - 1))
        rims = [(index[0], roles[0], False), (index[-1], roles[-1], True)]
        everything, kinds = [faces, faces[:, ::-1] + shift], [roles, roles]
        for edge, role, flip in rims:
            start, end = (edge, np.roll(edge, -1)) if closed else (edge[:-1], edge[1:])
            self.rim(everything, kinds, start, end, shift, role, flip)
        if not closed:
            strip = roles.reshape(rows - 1, -1)[:, 0]
            for column, flip in ((index[:, 0], True), (index[:, -1], False)):
                self.rim(everything, kinds, column[:-1], column[1:], shift, strip, flip)
        faces, kinds = np.vstack(everything), np.concatenate(kinds)
        trim = np.repeat(kinds[:, None], 3, axis=1)
        seam = np.isin(faces % shift, index[:-1])
        trim = np.where((trim == LACE) & seam, 5, trim)
        self.shell.panel(ids[faces], trim)

    @staticmethod
    def rim(faces, kinds, start, end, shift, role, flip):
        """Join both plies along one edge."""
        quads = np.vstack((np.column_stack((end, start, start + shift)), np.column_stack((end, start + shift, end + shift))))
        faces.append(quads[:, ::-1] if flip else quads)
        kinds.append(np.tile(np.broadcast_to(role, len(start)), 2))

    def band(self, path, width, lift, role=BAND, *, closed=False, arch=0.0015, step=0.016):
        """Lay a ribbon along directions and depths in mm. Closed paths run once around the body."""
        angle, down = np.asarray(path, float).T
        rows, _, _ = resampled(np.column_stack((self.hull.at(angle, self.hull.down(down))[:, :3], angle, down)), step)
        angle, down = rows[:, 3], rows[:, 4]
        if closed:
            angle, down = angle[:-1], down[:-1]
        length = np.gradient(angle) * 165
        tilt = np.arctan2(np.gradient(down), length)
        grid = []
        for t in np.linspace(-0.5, 0.5, 5 if width > 40 else 3):
            offset = t * width
            grid.append(self.hull.at(angle - offset * np.sin(tilt) / 165, self.hull.down(down + offset * np.cos(tilt)),
                                     lift + arch * (1 - 4 * t * t)))
        self.sheet(np.array(grid), role, closed=closed)

    def flounce(self, top, length, *, flare=0.3, fold=6, count=30, role=CLOTH, border=(), span=None, lift=0.002,
                rows=5, columns=None):
        """Gather a ruffle along a line on the hull. Top gives the depth in mm for every direction, span its ends."""
        columns = columns or 4 * count
        start, end = span or (0, 2 * np.pi)
        angle = np.linspace(start, end, columns, endpoint=span is not None)
        top = np.broadcast_to(top(angle) if callable(top) else top, angle.shape)
        length = np.broadcast_to(length(angle) if callable(length) else length, angle.shape)
        taper = 1 if span is None else 0.25 + 0.75 * fade(0, 0.35, np.minimum(angle - start, end - angle))
        marks = [*np.linspace(0, 1 - sum(share for share, _ in border), rows)]
        for share, _ in border:
            marks.append(marks[-1] + share)
        grid = []
        for t in marks:
            wave = 0.001 * fold * t**0.7 * (1 + np.cos(count * angle + 0.6 * np.sin(4 * angle)))
            swing = lift + 0.001 * flare * length * t + wave
            grid.append(self.hull.at(angle, self.hull.down(top + length * t), swing * taper + (1 - taper) * 0.002))
        self.sheet(np.array(grid), [role] * (rows - 1) + [kind for _, kind in border], closed=span is None)

    def cape(self, field, length, *, keep=None, fold=7, pitch=60, flare=0.2, role=CLOTH, border=LACE, gap=0.006, rows=9, out=-0.3):
        """Let cloth fall from a line of the pattern over shoulders and arms, each thread pulled down by its weight.
        A positive out leads it across the edge, a negative one back over the cloth."""
        v = self.piece.values
        cloth = v["outer"]
        surface = cKDTree(cloth)
        for values, run, closed in trace(self.piece, field, keep):
            start = np.column_stack((values["outer"][run], values["normal"][run]))
            start, along, total = resampled(start, 0.011, closed)
            points, up = start[:, :3].copy(), unit(start[:, 3:])
            turns = 1000 * total / pitch
            phase = 2 * np.pi * (max(1, round(turns)) if closed else turns) * along / total
            ends = 1 if closed else 0.2 + 0.8 * fade(0, 0.05, np.minimum(along, total - along))
            tangent = np.roll(points, -1, axis=0) - np.roll(points, 1, axis=0) if closed else np.gradient(points, axis=0)
            pull = unit((1 - abs(out)) * np.array([0, -1.0, 0]) + out * unit(np.cross(tangent, up)))
            points += 0.002 * up
            step = (0.001 * length * ends / (rows - 1))[:, None] if not closed else 0.001 * length / (rows - 1)
            heading, grid = unit(0.5 * up + 0.5 * pull), []
            folds = []
            for i in range(rows):
                t = i / (rows - 1)
                fan = 0.001 * fold * t * (1 + np.cos(phase)) * ends
                grid.append(points)
                folds.append(fan[:, None] * up)
                distance, ids = surface.query(points, k=6)
                share = 1 / (0.012**2 + distance**2)
                share /= share.sum(axis=1, keepdims=True)
                near = np.sum(share[:, :, None] * cloth[ids], axis=1)
                up = unit(np.sum(share[:, :, None] * v["normal"][ids], axis=1))
                heading = unit(0.45 * heading + 0.55 * unit(pull + flare * up * [1, 0, 1]))
                above = np.sum((points + step * heading - near) * up, axis=1)
                push = np.maximum(0, gap - above)[:, None] * up
                points = points + step * unit(step * heading + push)
            smooth = even(np.array(grid), closed, 4)
            smooth[0] = grid[0]
            grid = smooth + folds
            packed = np.dstack((grid, even(np.array([self.near(row) for row in grid]), closed, 40)))
            if np.sum(np.cross(np.diff(grid, axis=1)[0, :], (grid[1] - grid[0])[:-1]) * start[:-1, 3:]) < 0:
                packed = packed[:, ::-1]
            self.sheet(packed, [role] * (rows - 2) + [border], closed=closed)

    def fur(self, path, radius, *, role=LACE, closed=True, step=0.010):
        """Set a fluffy roll of tufts along packed points."""
        rows, along, _ = resampled(path, step, closed)
        points = rows[:, :3]
        tangent = unit(np.roll(points, -1, axis=0) - np.roll(points, 1, axis=0)) if closed else unit(np.gradient(points, axis=0))
        side = unit(np.cross(tangent, [0, 1, 0]) + 1e-6)
        up = np.cross(side, tangent)
        tufts = np.random.default_rng(len(points)).uniform(0.6, 1.25, (10, len(points)))
        grid = []
        for k in range(10):
            turn = 2 * np.pi * k / 10
            size = 0.001 * radius * tufts[k]
            if not closed:
                size = size * (0.15 + 0.85 * fade(0, 0.02, np.minimum(along, along[-1] - along)))
            row = rows.copy()
            row[:, :3] += size[:, None] * (np.cos(turn) * side + np.sin(turn) * up)
            grid.append(row)
        self.tube(np.array(grid), role, closed)

    def tube(self, grid, role, closed):
        """Close a grid whose rows run around a soft core. Open tubes end in a point."""
        rows, columns, size = grid.shape
        ids = self.shell.add(grid.reshape(-1, size)).reshape(rows, columns)
        a, b = ids, np.roll(ids, -1, axis=1)
        c, d = np.roll(ids, -1, axis=0), np.roll(b, -1, axis=0)
        quads = np.stack((a, c, b, b, c, d), axis=-1)
        faces = [(quads if closed else quads[:, :-1]).reshape(-1, 3)]
        if not closed:
            for column, flip in ((0, False), (-1, True)):
                hub, = self.shell.add(grid[:, column].mean(axis=0)[None])
                ring = np.column_stack((np.roll(ids[:, column], -1), ids[:, column], np.full(rows, hub)))
                faces.append(ring[:, ::-1] if flip else ring)
        faces = np.vstack(faces)
        a, b, c = np.vstack(self.shell.rows)[faces, :3].transpose(1, 0, 2)
        middle = grid[:, :, :3].mean(axis=(0, 1))
        inside_out = np.sum((a - middle) * np.cross(b - a, c - a)) < 0
        self.shell.panel(faces[:, ::-1] if inside_out else faces, role)

    def pinned(self, path, lift, back=False):
        """Project points of the pattern onto the body, seen from the front or the back."""
        side = self.back if back else self.front
        x, down = np.asarray(path, float).T
        return side.pin(np.column_stack((self.breadth * x, self.hull.down(down))), 0.001 * lift)

    def tape(self, path, width, *, back=False, role=BAND, lift=2.5, step=14):
        """Lay a narrow ribbon over skin and cloth along points in mm."""
        path = np.asarray(path, float)
        rows = [np.linspace(a, b, max(2, round(np.linalg.norm(b - a) / step)), endpoint=False) for a, b in zip(path, path[1:])]
        path = np.vstack((*rows, path[-1:]))
        across = unit(np.gradient(path, axis=0))[:, ::-1] * [-1, 1] * width / 2
        grid = np.array([self.pinned(path + t * across, lift, back) for t in (-1, 0, 1)])
        self.sheet(self.facing(grid, back), role)

    @staticmethod
    def facing(grid, back):
        """Turn a grid so that its outside looks away from the body."""
        a, b, c = grid[0, 0, :3], grid[0, -1, :3], grid[-1, 0, :3]
        outside = np.cross(b - a, c - a)[2] * (1 if back else -1)
        return grid if outside > 0 else grid[:, ::-1]

    def patch(self, grid, relief, *, back=False, role=CLOTH, edge=None):
        """Lay shaped cloth over front or back. The grid holds points in mm, relief its height above the body."""
        rows = np.array([self.pinned(line, 0, back) for line in grid])
        rows[:, :, 2] += 0.001 * np.broadcast_to(relief, rows.shape[:2]) * (1 if back else -1)
        roles = np.full(len(rows) - 1, role)
        if edge is not None:
            roles[-1] = edge
        self.sheet(self.facing(rows, back), roles)

    def button(self, x, down, radius=6, *, back=False, lift=2):
        """Sew a domed button onto front or back."""
        root = self.pinned([(x, down)], lift, back)[0]
        side = 1 if back else -1
        for local, faces, role in fastener(False):
            rows = np.repeat(root[None], len(local), axis=0)
            rows[:, :3] += 0.001 * radius / 6.5 * local * [-side, 1, side]
            self.shell.panel(self.shell.add(rows)[faces], role)

    def edge(self, field, keep=None):
        """Yield packed points of the outer cloth along a line of the pattern."""
        for values, run, closed in trace(self.piece, field, keep):
            shapes = [values[key] for key in self.model.deltas]
            yield np.column_stack((values["outer"][run], *(data[run] for data in shapes), values["weights"][run])), closed

    def fringe(self, top, length, *, count=96, width=0.0075, role=BAND, lift=0.004):
        """Hang separate cords of slightly different lengths around the gown."""
        angle = np.linspace(0, 2 * np.pi, count, endpoint=False)
        half = 0.5 * width / 0.19
        t = np.linspace(0, 1, 4)
        for i, turn in enumerate(angle):
            depth = self.hull.down(top + length * (0.94 + 0.06 * np.sin(2.4 * i)) * t)
            grid = [self.hull.at(np.full(4, turn + k * half), depth, lift + 0.006 * t) for k in (1, -1)]
            self.sheet(np.array(grid), role)

    def bow(self, angle, down, scale, *, tails=0, role=BAND, lift=0.004, flat=0.55, spread=16):
        """Tie two loops at a point of the hull and let the ends fall along the skirt."""
        root = self.hull.at([angle], [self.hull.down(down)], lift)[0]
        self.loops(root, np.array([np.sin(angle), 0, -np.cos(angle)]), scale, role, flat)
        for side in (-1, 1) if tails else ():
            self.tail(angle, down, side * spread, tails * (1 + 0.08 * side), 5 * scale, role)

    def loops(self, root, out, scale, role=BAND, flat=0.55):
        """Tie two loops around a knot at a packed point, facing outwards."""
        frame = np.array([np.cross([0, 1, 0], out), [0, 1, 0], out])
        for local, faces, kind in fastener(True):
            rows = np.repeat(root[None], len(local), axis=0)
            rows[:, :3] += 0.001 * scale * (local * [1, 1, flat]) @ frame
            self.shell.panel(self.shell.add(rows)[faces], role if kind == BAND else kind)

    def nape(self, scale, ends, width):
        """Tie the straps of a halter behind the neck and let two ends fall between the shoulder blades."""
        for side in (-1, 1):
            path = [(side * 3, -NAPE), (side * 15, 6 - NAPE + 0.4 * ends), (side * (17 + 5 * side), ends * (1 + 0.1 * side) - NAPE)]
            self.tape(path, width, back=True, lift=3)
        self.loops(self.pinned([(0, -NAPE)], 5, back=True)[0], np.array([0, 0, 1.0]), scale, flat=0.7)

    def tail(self, angle, down, spread, length, width, role=BAND, lift=0.005):
        """Hang one loose end from a knot, swinging out by a spread in mm."""
        t = np.linspace(0, 1, max(4, round(length / 30)))
        centre = angle + spread * (0.15 + 0.85 * np.sqrt(t)) / 190
        half = 0.5 * max(9, width) * (0.7 + 0.3 * fade(0, 0.25, t)) / 190
        depth = self.hull.down(down + length * t)
        grid = [self.hull.at(centre + k * half, depth, lift + 0.001 * (1 - abs(k)) + 0.004 * np.sin(5 * t)) for k in (-1, 0, 1)]
        self.sheet(np.array(grid)[::-1], role)
