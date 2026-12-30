"""Lay belts, collars and braces over a finished garment and hang suspender straps from them."""

from contextlib import contextmanager
from copy import deepcopy

import numpy as np

from layers_mesh import boundary
from underwear.elastic import sew
from underwear.flounces import Strand, Trim, spread, unit
from underwear.notions import fastener, sweep
from underwear.panels import BAND, BUTTON, CLOTH

AWAY = -9
# Rounded frame of a slider or clip in parts of its width and height.
FRAME = np.array([(-0.5, -0.36), (-0.36, -0.5), (0.36, -0.5), (0.5, -0.36),
                  (0.5, 0.36), (0.36, 0.5), (-0.36, 0.5), (-0.5, 0.36)])


def tube(rows, columns, closed=False):
    """Join rows of a closed cross-section. A closed tube also joins its last row to the first."""
    grid = np.arange(rows * columns).reshape(rows, columns)
    following = np.roll(grid, -1, axis=0)
    a, d = (grid, following) if closed else (grid[:-1], following[:-1])
    b, c = np.roll(a, -1, axis=1), np.roll(d, -1, axis=1)
    return np.stack((a, b, c, a, c, d), axis=-1).reshape(-1, 3)


class Layers(Trim):
    """Collect raised panels, straps and metal parts beside the loose cloth of a trim."""

    def __init__(self, piece, block, origin, scale=1):
        """Heights start at the origin in metres. The scale turns the pattern width into that of the figure."""
        super().__init__(piece, block)
        self.origin, self.scale = origin, scale
        self.slice = (None,)

    def lay(self, points, faces, roles, data):
        """Add finished geometry that moves exactly like the cloth or skin below it."""
        for key, rows in self.data.items():
            rows.append(data[key])
        self.points.append(points)
        self.faces.append(faces + self.count)
        self.roles.append(np.broadcast_to(roles, len(faces)))
        self.lace.append(np.zeros(len(points)))
        self.fall.append(np.zeros((len(points), 3)))
        self.count += len(points)

    @contextmanager
    def covering(self):
        """Let ruffles and fringes run on across bare skin."""
        piece = self.piece
        self.piece = deepcopy(piece)
        self.piece.material.fill(CLOTH)
        yield
        self.piece = piece

    def flounce(self, *line, **options):
        with self.covering():
            super().flounce(*line, **options)

    def fringe(self, *line, **options):
        with self.covering():
            super().fringe(*line, **options)

    @staticmethod
    def refine(side, low, high):
        """Split the triangles between two heights evenly around the body."""
        v = side.values
        side.cut(np.minimum(v["y"] - low, high - v["y"]), AWAY)
        for level in np.arange(low + 10, high, 10):
            side.cut(side.values["y"] - level, CLOTH)
        for turn in np.arange(7.5, 180, 7.5):
            side.cut(3 * (side.values["turn"] - turn), CLOTH)
        side.material.fill(CLOTH)

    def panel(self, *fields, lift=2.4, role=BAND, details=None, elastic=0.0021, fine=()):
        """Raise the area in which every field is positive and return the fields, so that straps can start there.
        A field maps the pattern values to millimetres. Curved edges need fine triangles between two heights."""
        side = deepcopy(self.piece)
        side.material.fill(CLOTH)
        if fine:
            self.refine(side, *fine)
        for field in fields:
            side.cut(field(side.values), AWAY)
        if details:
            details(side)
        side.material[side.material == CLOTH] = role
        v = side.values
        v["normal"] = unit(v["normal"])
        base, v["points"] = v["outer"], v["outer"] + 0.001 * lift * v["normal"]
        faces = side.faces[side.material >= 0]
        assert len(faces), "empty panel"
        edges = boundary(faces)
        rim, inverse = np.unique(edges, return_inverse=True)
        (a, b), (c, d) = edges.T, inverse.reshape(-1, 2).T + len(base)
        tubes, trim, points, _, repeat = sew(side, faces, len(base) + len(rim), height=elastic)
        shell = np.vstack((faces, np.column_stack((b, a, c)), np.column_stack((b, c, d)), tubes))
        roles = np.concatenate((side.material[side.material >= 0], np.full(2 * len(edges), role), trim))
        used, shell = np.unique(shell, return_inverse=True)
        points = np.vstack((v["points"], base[rim] - 0.0003 * v["normal"][rim], points))
        data = {key: np.concatenate((v[key], v[key][rim], repeat(v[key], key)))[used] for key in self.data}
        self.lay(points[used], shell.reshape(-1, 3), roles, data)
        return fields

    def band(self, centre, width, *fields, **options):
        """Raise a strip of constant width around the line where the first field is zero."""
        return self.panel(lambda v: width / 2 - centre(v), lambda v: width / 2 + centre(v), *fields, **options)

    def section(self, height):
        """Slice the surface at one height into segments of vertex pairs, their shares and end points."""
        if self.slice[0] != height:
            points, faces = self.piece.points, self.piece.faces
            level = points[:, 1] - self.origin - 0.001 * height
            level = np.where(abs(level) < 1e-7, 1e-7, level)
            a, b = faces, np.roll(faces, -1, axis=1)
            crossing = level[a] * level[b] < 0
            rows = crossing.any(axis=1)
            a, b = (side[rows][crossing[rows]].reshape(-1, 2) for side in (a, b))
            share = level[a] / (level[a] - level[b])
            ends = points[a] + share[..., None] * (points[b] - points[a])
            self.slice = height, a, b, share, ends[:, :, [0, 2]]
        return self.slice[1:]

    def spot(self, height, x, z, angle):
        """Hit the surface from an upright axis. The angle runs from the front over the outside to the back."""
        a, b, share, ends = self.section(height)
        ends = ends - [x, z]
        turn = np.radians(angle)
        out = np.array([np.sin(turn) * (-1 if x < 0 else 1), -np.cos(turn)])
        beside = ends @ [out[1], -out[0]]
        hit = (beside[:, 0] <= 0) != (beside[:, 1] <= 0)
        along = beside[:, 0] / np.where(hit, beside[:, 0] - beside[:, 1], 1)
        reach = np.where(hit, (ends @ out) @ [1, 0] * (1 - along) + (ends @ out) @ [0, 1] * along, -1)
        row = reach.argmax()
        assert reach[row] > 0, (height, x, angle)
        mix = np.outer([1 - along[row], along[row]], [1, 1])
        mix *= np.column_stack((1 - share[row], share[row]))
        ids = np.column_stack((a[row], b[row])).ravel()
        data = {key: mix.ravel() @ rows[ids] for key, rows in self.piece.values.items()}
        return reach[row], np.array([out[0], 0, out[1]]), data

    def metal(self, centre, axes, root, size, *, knob=False):
        """Bend a wire into a rounded frame, with a knob in the middle of a clip."""
        path = FRAME * size
        inward = unit(-path)
        wire = [np.column_stack((path + 1.3 * a * inward, np.full(8, 0.9 + 1.3 * b)))
                for a, b in ((1, 0), (0, 1), (-1, 0), (0, -1))]
        points = centre + np.stack(wire, axis=1).reshape(-1, 3) @ axes * 0.001
        self.lay(points, tube(8, 4, closed=True), BUTTON, spread(root, 32))
        if knob:
            self.button(centre, axes, root, 0.62)

    def button(self, centre, axes, root, scale):
        points, faces = sweep([(-1, 5, 5), (2.4, 6.3, 6.3), (4.2, 4.2, 4.2)], 9)
        self.lay(centre + points @ axes * 0.001 * scale, faces, BUTTON, spread(root, len(points)))

    def place(self, x, y, back, lift):
        """Return the centre, axes and motion of a detail beside the middle of the front or the back."""
        x *= self.scale
        reach, out, data = self.spot(y, 0.001 * x, -0.03, 180 if back else 0)
        off = unit(data["normal"])
        across = unit(np.cross([0, 1, 0], off))
        centre = np.array([0.001 * x, self.origin + 0.001 * y, -0.03]) + reach * out + 0.001 * lift * off
        return centre, np.array([across, np.cross(off, across), off]), {key: data[key] for key in self.data}

    def buttons(self, *spots, scale=0.8, back=False, lift=2.4):
        for x, y in spots:
            self.button(*self.place(x, y, back, lift), scale)

    def ring(self, x, y, size, *, back=False, lift=2.4):
        """Join straps with a small metal frame."""
        self.metal(*self.place(x, y, back, lift), (size, size))

    def tie(self, x, y, scale, *, ribbons=0, back=False, depth=0.6, lift=2.4):
        """Tie a flat bow whose two ends hang down freely."""
        centre, axes, root = self.place(x, y, back, lift)
        for local, faces, role in fastener(True):
            self.lay(centre + (local * [1, 1, depth]) @ axes * 0.001 * scale, faces, role, spread(root, len(local)))
        t = np.linspace(0, 1, 6)
        for side in (-1, 1) if ribbons else ():
            spine = centre + np.outer(0.002 + 0.012 * t, axes[2]) - np.outer(0.001 * ribbons * t, axes[1])
            spine += np.outer(side * (0.003 * scale + 0.00016 * ribbons * np.sin(1.7 * t)), axes[0])
            half = 0.0028 * scale * axes[0]
            self.sheet(Strand.at(root, axes[2]), np.stack((spine - half, spine + half), axis=1), t, BAND, np.zeros(6), 0.02)
