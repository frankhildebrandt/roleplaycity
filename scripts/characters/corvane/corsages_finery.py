"""Cords, laces, studs, ribbons and shaped flounces that lie on a corsage as a loose part of their own."""

import numpy as np
from scipy.ndimage import uniform_filter1d
from scipy.spatial import cKDTree

from complexion import fade
from corvane.corsages_lines import Path, Round, level, runs, smoothed
from gltf import normals
from underwear import ties
from underwear.flounces import Line, Strand, Trim, spread, unit
from underwear.notions import fastener
from underwear.panels import BAND, BUTTON, CLOTH, LACE

# Half of a round cord in the cross-section, across and above the cloth.
ROUND = np.array([(-1, -0.15), (-0.62, 0.78), (0.62, 0.78), (1, -0.15)])


class Finery(Trim):
    """Extend the loose trim by everything that follows the pattern coordinates of a corsage."""

    def __init__(self, form):
        super().__init__(form.piece, form.block)
        used = np.unique(form.block.faces[~form.block.arms])
        self.skin, self.bare = form.block.values["points"][used], form.block.values["normal"][used]
        self.body = cKDTree(self.skin)

    def hidden(self, points):
        """Measure how deep loose cloth sits below the skin, averaged over the nearest corners of the body."""
        distance, near = self.body.query(points, k=4)
        share = 1 / (0.004 + distance)**2
        depth = np.sum((points[:, None] - self.skin[near]) * self.bare[near], axis=2)
        return -np.sum(share * depth, axis=1) / share.sum(axis=1)

    def clear(self, rows, out, room):
        """Move the columns of a hanging strip outwards until every row clears the body. What the cloth has gained at the
        seat it keeps below it."""
        gained = np.zeros(rows.shape[1])
        for i in range(1, len(rows)):
            gained = 0.93 * gained
            for _ in range(3):
                missing = np.maximum(0, self.hidden(rows[i] + gained[:, None] * out) + room[i])
                gained = gained + smoothed(missing)
            rows[i] += gained[:, None] * out
        return rows

    def pin(self, x, y, back=0):
        """Find the outermost cloth at one point of the pattern, on the front or the back."""
        piece = self.piece
        faces = piece.faces[piece.material >= 0]
        ax, bx, cx = (piece.values["x"] - x)[faces].T
        ay, by, cy = (piece.values["y"] - y)[faces].T
        areas = np.column_stack((bx * cy - cx * by, cx * ay - ax * cy, ax * by - bx * ay))
        total = areas.sum(axis=1)
        hits = (abs(total) > 1e-9) & (areas * np.sign(total[:, None]) >= -1e-8).all(axis=1)
        depth = piece.values["outer"][faces, 2].mean(axis=1) * (-1 if back else 1)
        row = np.argmin(np.where(hits, depth, np.inf))
        if not hits[row] or depth[row] > (0.02 if back else 0):
            raise ValueError(f"No cloth at {x:.0f}, {y:.0f}")
        return faces[row], areas[row] / total[row]

    def tube(self, line, half, height, role):
        """Lay one rounded cord along a line. It is open towards the cloth."""
        across = np.cross(line.along, line.up)
        grid = np.array([line.points + 0.001 * (half * a * across + (height * b + 0.1) * line.up) for a, b in ROUND])
        rows, columns = grid.shape[:2]
        index = np.arange(rows * columns).reshape(rows, columns)
        a, b = index[:-1], index[1:]
        c, d = np.roll(b, -1, axis=1), np.roll(a, -1, axis=1)
        faces = np.stack((a, b, c, a, c, d), axis=-1)
        faces = (faces if line.closed else faces[:, :-1]).reshape(-1, 3)
        points = grid.reshape(-1, 3)
        if np.sum(normals(points, faces).reshape(grid.shape)[1:3] * line.up) < 0:
            faces = faces[:, ::-1]
        root = {key: np.tile(line.values[key], (rows, 1)) for key in self.data}
        self.add(points, faces, role, root, np.zeros(len(points)))

    def cord(self, distance, width=4, height=2, role=BAND, *, keep=None, step=0.011):
        """Raise a cord where a distance of the pattern is zero."""
        for values, run, closed in runs(self.piece, distance, keep):
            self.tube(Line(values, run, closed, step), width / 2, height, role)

    def draw(self, points, width=4, height=2, role=BAND, *, back=0, step=9):
        """Lay a cord through free points (x, y) of the pattern."""
        self.tube(Path(self, [(*point, back) for point in points], step), width / 2, height, role)

    def frame(self, x, y, back=0):
        """Return the position, the axes and every value of the cloth at one point."""
        face, mix = self.pin(x, y, back)
        values = self.piece.values
        centre, normal = mix @ values["outer"][face], unit(mix @ values["normal"][face])
        across = unit(np.cross([0, 1, 0], normal))
        axes = np.array([across, np.cross(normal, across), normal])
        return centre, axes, {key: mix @ values[key][face] for key in self.data}

    def stud(self, x, y, scale=0.8, *, back=0, role=BUTTON):
        centre, axes, root = self.frame(x, y, back)
        (local, faces, _), = fastener(False)
        points = centre + local @ axes * 0.001 * scale
        self.add(points, faces, role, spread(root, len(points)), np.zeros(len(points)))

    def tie(self, x, y, scale, *, ribbons=0, back=0, depth=0.6, tilt=0.0, width=1.0):
        """Tie a ribbon onto any point of the front or the back."""
        centre, axes, root = self.frame(x, y, back)
        turn = np.array([[np.cos(tilt), np.sin(tilt), 0], [-np.sin(tilt), np.cos(tilt), 0], [0, 0, 1]])
        for local, faces, role in fastener(True):
            role = role if role == BUTTON and scale < 1.6 else BAND
            points = centre + (local * [1, width, depth]) @ turn @ axes * 0.001 * scale
            self.add(points, faces, role, spread(root, len(points)), np.zeros(len(points)))
        t = np.linspace(0, 1, 7)
        for sign in (-1, 1) if ribbons else ():
            spine = centre + np.outer(0.0025 * scale * depth + 0.010 * t, axes[2]) - np.outer(0.001 * ribbons * t, [0, 1, 0])
            spine += np.outer(sign * (0.0025 * scale + 0.00020 * ribbons * np.sin(1.7 * t)), axes[0])
            half = 0.0030 * scale * width * axes[0]
            self.sheet(Strand.at(root, axes[2]), np.stack((spine - half, spine + half), axis=1), t, BAND, np.zeros(7), 0.02)

    def lacing(self, top, bottom, half, *, back=0, pitch=24, width=3.2, role=BUTTON, slope=0.0):
        """Cross two laces between rows of eyelets. A slope narrows the gap towards the bottom."""
        count = max(2, round((top - bottom) / pitch))
        heights = np.linspace(top, bottom, count + 1)
        reach = half * (1 - slope * np.linspace(0, 1, count + 1))
        for sign in (-1, 1):
            swap = sign * (-1.0)**np.arange(count + 1)
            self.draw(np.column_stack((swap * reach, heights)), width, 1.6, role, back=back)
            for x, y in zip(sign * reach, heights):
                self.stud(x, y, 0.45, back=back)

    def rose(self, x, y, radius, *, back=0, role=CLOTH):
        """Roll three waved rounds of cloth into a blossom."""
        centre, axes, root = self.frame(x, y, back)
        angle = np.linspace(0, 2 * np.pi, 20, endpoint=False)
        for share, lift, petals in ((1.0, 0.10, 5), (0.68, 0.42, 4), (0.36, 0.62, 3)):
            wave = 1 + 0.13 * np.cos(petals * angle + 4 * share)
            rings = [(0.12, 0.05), (0.62 * share, 0.10 + 0.5 * lift), (share, 0.12 + lift)]
            grid = np.array([np.column_stack((r * wave * np.cos(angle), r * wave * np.sin(angle),
                                              h + 0.10 * r * np.sin(petals * angle))) for r, h in rings])
            line = Round(root, axes[2], len(angle))
            self.sheet(line, centre + 0.001 * radius * grid @ axes, np.zeros(3), role, np.zeros(3), 0)

    def hang(self, distance, length, *, keep=None, flare=0.3, fold=5, pitch=36, role=CLOTH, rows=6, step=0.006,
             swing=0.010, taper=0.03, knife=False):
        """Gather a strip whose length in millimetres may change with every value of the pattern."""
        for values, run, closed in runs(self.piece, distance, keep):
            self.gather(Line(values, run, closed, step), length, flare, fold, pitch, role, rows, swing, taper, knife)

    def frill(self, points, length, *, flare=0.34, fold=6, pitch=25, role=CLOTH, rows=5, step=5, swing=0.006, taper=0.02):
        """Gather a short strip between free points (x, y) on the front."""
        self.gather(Path(self, [(*point, 0) for point in points], step), length, flare, fold, pitch, role, rows, swing, taper,
                    False)

    def gather(self, line, length, flare, fold, pitch, role, rows, swing, taper, knife):
        """Hang the cloth from one line, keep it off the body and close both plies."""
        t = np.linspace(0, 1, rows)
        own = length(line.values) if callable(length) else np.full(len(line.steps), float(length))
        phase, ends = line.waves(pitch), line.ends(taper) if taper else 1
        reach = 0.001 * own * ends
        wave = 2 * (phase / (2 * np.pi) % 1) if knife else 1 + np.cos(phase)
        grid = np.array([line.points + (0.0012 + flare * reach * s + 0.001 * fold * ends * s**0.7 * wave)[:, None] * line.up
                         + (reach * s)[:, None] * line.down() for s in t])
        waved = 0.001 * (2.5 + 0.35 * fold * wave)
        grid = self.clear(grid, level(line.up), np.minimum(1, 3 * t)[:, None] * waved)
        self.sheet(line, grid, t, role, 1 - t if role == LACE else np.zeros(rows), swing)

    def swag(self, left, right, sag, width, *, back=0, role=CLOTH, bulge=0.010, columns=15, rows=5):
        """Hang a fold of cloth between two points of the pattern."""
        (first, frame, start), (last, _, end) = (self.frame(*point, back) for point in (left, right))
        t = np.linspace(0, 1, columns)
        hollow = 4 * t * (1 - t)
        strand = Strand.at(start, frame[2])
        strand.values = {key: start[key] + t[:, None] * (end[key] - start[key]) for key in self.data}
        strand.up = np.tile(frame[2], (columns, 1))
        grid = []
        for s in np.linspace(0, 1, rows):
            drop = 0.001 * (sag * hollow + width * s * (0.35 + 0.65 * hollow))
            out = 0.002 + bulge * np.sqrt(hollow) * np.sin(np.pi * (0.10 + 0.85 * s))
            points = first + t[:, None] * (last - first) - np.outer(drop, [0, 1, 0]) + np.outer(out, frame[2])
            inside = np.maximum(0, self.hidden(points) + out)
            grid.append(points + np.outer(uniform_filter1d(inside, 3), frame[2]))
        self.sheet(strand, np.array(grid), np.zeros(rows), role, np.zeros(rows), 0)

    def plume(self, distance, length, *, keep=None, gap=0.007, width=9, lift=0.35, role=CLOTH, rise=0.0, swing=0.012):
        """Sew on pointed feathers that curl away from the body at different angles."""
        t = np.linspace(0, 1, 4)
        shape = np.array([0.35, 1.0, 0.75, 0.06])
        for values, run, closed in runs(self.piece, distance, keep):
            line = Line(values, run, closed, gap)
            down = line.down()
            for i, start in enumerate(line.points):
                reach = 0.001 * length * (0.80 + 0.20 * np.sin(2.4 * i))
                lean = 0.35 * np.sin(5.1 * i)
                fall = unit((1 - 2 * rise) * down[i] + lean * line.along[i] + lift * (1 + 0.4 * np.sin(3.7 * i)) * line.up[i])
                spine = start + 0.0012 * line.up[i] + np.outer(reach * t, fall) + np.outer(0.18 * reach * t**2, line.up[i])
                half = np.outer(0.0005 * width * shape, line.along[i])
                self.sheet(Strand(line, i), np.stack((spine - half, spine + half), axis=1), t, role, np.zeros(4), swing)


def nape(t, f):
    """Tie the straps of a halter behind the neck."""
    ties.bow(t)


def pointed(short, long, count=4, turn=0.0):
    """Vary a length between short and long, with even points around the body."""
    def length(values):
        x, _, z = values["outer"].T
        angle = np.arctan2(x, -z - 0.03) + turn
        return short + (long - short) * abs(np.cos(count * angle / 2))**1.6
    return length


def trailing(front, back):
    """Lengthen a flounce from the front towards the back."""
    return lambda values: front + (back - front) * fade(0.02, 0.98, values["back"])
