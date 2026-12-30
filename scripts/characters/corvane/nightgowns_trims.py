"""Raise collars, yokes, frills and rolled necks from the finished bodice of a nightgown."""

from copy import deepcopy

import numpy as np
from scipy.spatial import cKDTree

from complexion import fade
from dresses.applique import Surface
from dresses.shell import loops, packed, unit
from klint_dresses.notions import BodicePanel
from underwear.panels import BAND, CLOTH, STITCH


def blur(rows):
    """Average each row of a closed ring with its neighbours."""
    return (np.roll(rows, 1, axis=0) + 2 * rows + np.roll(rows, -1, axis=0)) / 4


class Rim:
    """Walk an open edge at even steps. The cloth lies to its left, as in every winding of the shell."""

    def __init__(self, shell, piece, ring, count):
        rows, normal = shell.rows[0][ring], unit(piece.values["clothNormal"][ring])
        points = np.vstack((rows[:, :3], rows[:1, :3]))
        along = np.append(0, np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1)))
        steps = np.linspace(0, along[-1], count, endpoint=False)
        first = np.searchsorted(along, steps, side="right") - 1
        after = (first + 1) % len(ring)
        share = ((steps - along[first]) / np.maximum(1e-9, along[first + 1] - along[first]))[:, None]
        self.rows = rows[first] + share * (rows[after] - rows[first])
        self.normal = unit(normal[first] + share * (normal[after] - normal[first]))
        for _ in range(3):
            self.normal = unit(blur(self.normal))
            self.rows[:, 3:15] = blur(self.rows[:, 3:15])
        points = self.rows[:, :3]
        along = unit(np.roll(points, -2, axis=0) - np.roll(points, 2, axis=0))
        self.away = unit(np.cross(along, self.normal))
        self.root = ring[np.where(share[:, 0] < 0.5, first, after)]
        self.turn = 2 * np.pi * np.arange(count) / count

    def lift(self, outward, onward):
        """Shift the edge along the normal of the cloth and away from it, in metres."""
        values = self.rows.copy()
        values[:, :3] += np.asarray(outward)[..., None] * self.normal + np.asarray(onward)[..., None] * self.away
        return values

    def sew(self, shell, rows, roles, inside, away=True):
        """Close the raised strip and keep it on the motion of the edge below."""
        turn = slice(None, None, -1) if away else slice(None)
        rings = shell.facing([row[turn] for row in rows], roles, inside[turn])
        shell.bindings.extend((self.root[turn], ring) for ring in rings)


def frill(shell, piece, ring, length, folds, depth, *, role=CLOTH, tip=None, stand=1, lift=0.002):
    """Gather a strip into an edge. It stands off the edge or lies back over the cloth, measured in metres."""
    rim = Rim(shell, piece, ring, 6 * folds)
    wave = np.cos(folds * rim.turn)
    rows = []
    for t in (0, 0.3, 0.65, 0.93, 1):
        out = lift + 0.003 * min(1, 4 * t) + 0.012 * (1 - stand) * t**2 + depth * t**0.8 * (0.5 + 0.5 * wave + 0.25 * (1 - stand) * t)
        rows.append(rim.lift(out, stand * length * t if stand > 0 else -length * t))
    inside = rows[2].copy()
    inside[:, :3] -= (0.004 + 0.004 * (1 - stand)) * rim.normal
    rim.sew(shell, rows, [role, role, role, role if tip is None else tip], inside, away=stand > 0)


def roll(shell, piece, ring, height, girth, *, rear=1, fall=0.6, role=CLOTH, edge=BAND, count=48):
    """Turn a tube of cloth outwards over the neckline. Rear scales it at the nape, for a hood or a cowl."""
    rim = Rim(shell, piece, ring, count)
    back = fade(-0.055, 0.02, rim.rows[:, 2])
    scale = 1 + (rear - 1) * back
    up = unit(rim.away + [0, 1.2, 0])
    out = unit(rim.normal * [1, 0.35, 1])

    def at(outward, onward):
        values = rim.rows.copy()
        values[:, :3] += (outward * scale)[:, None] * out + (onward * scale)[:, None] * up
        return values

    rows = [at(0.001, 0), at(0.004, 0.62 * height), at(0.35 * girth, height), at(0.85 * girth, 0.78 * height),
            at(girth, (0.40 - 0.4 * fall) * height), at(0.80 * girth, -fall * height)]
    rim.sew(shell, rows, [role, role, role, role, edge], at(0.003, -0.2 * fall * height), away=False)


def collar(shell, piece, distance, lift=0.004, role=BAND, *, hem=STITCH, border=3.5):
    """Cut a raised layer along a distance in millimetres and turn its edges down onto the cloth."""
    side = deepcopy(piece)
    side.values["layer"] = distance
    side.material[:] = np.where(side.material >= 0, CLOTH, side.material)
    side.cut(side.values["layer"], -9)
    if border:
        side.cut(side.values["layer"] - border, 1 if hem == CLOTH else hem)
    v = side.values
    chosen = side.material >= 0
    ids, faces = np.unique(side.faces[chosen], return_inverse=True)
    faces = faces.reshape(-1, 3)
    normal = unit(v["clothNormal"][ids])
    height = np.broadcast_to(lift(v)[ids] if callable(lift) else lift, len(ids))[:, None]
    keys = [key for key in v if key.startswith(("build", "fitness"))]
    base = packed(v["outer"][ids], {key: v[key][ids] for key in keys}, v["weights"][ids])
    top, under = base.copy(), base.copy()
    top[:, :3] += height * normal
    under[:, :3] -= (0.001 + 0.1 * height) * normal
    roles = np.where(side.material[chosen] == CLOTH, role, side.material[chosen])
    upper = shell.add(top)
    shell.panel(upper[faces], roles[:, None])
    shell.outside.append(shell.faces[-1])
    lower = shell.add(under)
    shell.panel(lower[faces[:, ::-1]], role)
    for ring in loops(faces):
        shell.band(lower[ring], upper[ring], hem if border else role)


class Cloth(Surface):
    """Let a bow or a collar reach a little beyond the edge that it is sewn to."""

    def pin(self, xy, lift):
        """Pin inside the garment as usual, else to the nearest point of its edge."""
        if not hasattr(self, "nearest"):
            ids = np.unique(self.faces)
            self.nearest = cKDTree(self.values[ids, :2]), ids
        tree, ids = self.nearest
        rows = []
        for point in np.asarray(xy, dtype=float):
            try:
                rows.append(super().pin([point], 0)[0])
            except AssertionError:
                near = tree.query(point, k=6, distance_upper_bound=0.045)[1]
                near = self.values[ids[near[near < len(ids)]]]
                assert len(near), ("Pin outside the garment", point)
                row = near[(near[:, 2] * self.outward).argmax()].copy()
                row[:2] = point
                rows.append(row)
        return self.raise_by(np.array(rows), lift)


class NightPanel(BodicePanel):
    """Raised details on the falling front or back, in millimetres below the shoulder."""

    def __init__(self, shell, shoulder, back=False):
        super().__init__(shell, shoulder, back)
        self.surface = Cloth(shell, back)

    def ruffle(self, path, width, pitch=24, role=CLOTH, edge=STITCH, height=10):
        """Lay a gathered strip with alternating height along a line."""
        coords = self.xy(path)
        length = np.append(0, np.cumsum(np.linalg.norm(np.diff(coords, axis=0), axis=1)))
        steps = np.linspace(0, length[-1], max(5, round(length[-1] / (0.00025 * pitch)) + 1))
        line = np.column_stack([np.interp(steps, length, axis) for axis in coords.T])
        across = unit(np.gradient(line, axis=0))[:, ::-1] * [-1, 1]
        wave = 0.5 + 0.5 * np.cos(2 * np.pi * steps / (0.001 * pitch))
        high = 0.001 * height
        rows = [(-0.5, 0.004 + high * wave), (-0.42, 0.004 + 0.8 * high * wave), (-0.10, 0.004), (0.10, 0.004),
                (0.42, 0.004 + 0.8 * high * (1 - wave)), (0.5, 0.004 + high * (1 - wave))]
        raised = [self.surface.pin(line + 0.001 * width * at * across, 0) for at, _ in rows]
        for row, (_, lift) in zip(raised, rows):
            row[:, 2] += self.surface.outward * lift
        step, side = line[-1] - line[0], across.mean(axis=0)
        if (step[0] * side[1] - step[1] * side[0]) * self.surface.outward < 0:
            raised.reverse()
        inside = self.surface.raise_by(self.surface.pin(line, 0), -0.002)
        self.shell.facing(raised, [edge, role, role, role, edge], inside, closed=False)

    def tucks(self, xs, top, bottom, width=4, role=CLOTH, lift=5):
        """Press narrow vertical folds into the cloth."""
        for x in xs:
            self.tape([(x, top), (x, bottom)], width, role, lift)

    def ribbon(self, points, width, role=BAND, lift=6):
        """Smooth a tape through a few points."""
        points = np.asarray(points, dtype=float)
        t, fine = np.arange(len(points)), np.linspace(0, len(points) - 1, 6 * len(points))
        path = np.column_stack([np.interp(fine, t, axis) for axis in points.T])
        for _ in range(4):
            path[1:-1] = (path[:-2] + 2 * path[1:-1] + path[2:]) / 4
        self.tape(path, width, role, lift)

    def patch_pocket(self, x, y, width, height, point=0, role=CLOTH, cuff=BAND):
        """A flat pocket with a turned opening, square or pointed at its lower edge."""
        half = width / 2
        xs = np.linspace(-half, half, 7)
        low = y + height - point * abs(xs / half)
        self.patch(np.column_stack((x + xs, np.full(7, y))), np.column_stack((x + xs, low)), role, 5, 6)
        self.tape([(x - half, y + 2), (x - half, y + height - point)], 4, STITCH, 8)
        self.tape([(x + half, y + 2), (x + half, y + height - point)], 4, STITCH, 8)
        self.tape(np.column_stack((x + xs, low)), 4, STITCH, 8)
        self.tape([(x - half - 2, y + 5), (x + half + 2, y + 5)], 13, cuff, 9)
