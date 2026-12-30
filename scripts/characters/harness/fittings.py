"""Set rings, buckles, studs, spikes, chains and laces onto the straps of a harness."""

from contextlib import contextmanager

import numpy as np

from harness.kit import DARK, LIGHT, METAL, SHADE, Kit, Ring
from harness.path import lengths, resample
from harness.surface import unit
from corvane.garters_layers import tube


def circle(count, radius=1):
    angle = np.arange(count) * (2 * np.pi / count)
    return radius * np.column_stack((np.cos(angle), np.sin(angle)))


def rounded(width, height, corner=0.28):
    """Outline a rounded frame around the origin."""
    cut = corner * min(width, height)
    x, y = width / 2, height / 2
    return np.array([(x - cut, y), (-x + cut, y), (-x, y - cut), (-x, -y + cut),
                     (-x + cut, -y), (x - cut, -y), (x, -y + cut), (x, y - cut)])


class Harness(Kit):
    @contextmanager
    def rigid(self):
        """Give everything added inside one number, which the engine moves as a whole. Fittings nest."""
        outer = self.assembly
        if outer is None:
            self.fittings += 1
            self.assembly = 9 + self.fittings
        yield
        self.assembly = outer

    assembly = None

    def fit(self, role, points, faces, spot):
        """Add a rigid fitting that moves like the body at one spot. The number travels in the texture coordinates."""
        with self.rigid():
            number = self.assembly
        root = self.surface.carry(np.asarray(spot)[None])
        data = {key: np.repeat(rows, len(points), axis=0) for key, rows in root.items()}
        self.patch(role, points, faces, data, np.tile([number, self.direction(spot)], (len(points), 1)))

    def direction(self, spot):
        """Pack the way out of the body into one number: whole degrees around it and the elevation as a fraction."""
        x, y, z = self.surface.settle(np.asarray(spot)[None])[1][0]
        around = np.floor(np.degrees(np.arctan2(x, -z)) % 360)
        return around + (np.degrees(np.arcsin(np.clip(y, -1, 1))) + 95) / 200

    def wire(self, line, thick, spot, *, closed=True, role=METAL, sides=6):
        """Bend a round wire along a line in metres."""
        ahead, before = np.roll(line, -1, axis=0), np.roll(line, 1, axis=0)
        if not closed:
            ahead[-1], before[0] = line[-1], line[0]
        along = unit(ahead - before)
        axis = np.eye(3)[np.argmin(abs(along).max(axis=0))]
        first = unit(np.cross(along, axis))
        second = np.cross(along, first)
        ring = circle(sides, 0.0005 * thick)
        points = line[:, None] + ring[:, :1] * first[:, None] + ring[:, 1:] * second[:, None]
        self.fit(role, points.reshape(-1, 3), tube(len(line), sides, closed=closed), spot)

    def frame(self, spot, *, along=None, lift=0.0):
        """Return the raised centre and the axes of a fitting. Without a direction it stands upright."""
        ground, normal = self.surface.settle(np.asarray(spot)[None])
        ground, normal = ground[0], normal[0]
        along = np.array([0, 1, 0]) if along is None else along
        along = unit(along - (along @ normal) * normal)
        return ground + 0.001 * lift * normal, np.array([along, np.cross(normal, along), normal])

    def ring(self, spot, radius=15, thick=3.4):
        """Lay a round ring onto the body. Straps that name it as an anchor end at its rim."""
        height = 1000 * self.surface.lifted(np.asarray(spot)[None], 0.001 * radius)[0]
        centre, axes = self.frame(spot, lift=height + 0.5 * thick)
        self.wire(centre + circle(20, 0.001 * radius) @ axes[:2], thick, spot)
        return Ring(np.asarray(spot), radius - 0.8 * thick)

    def keeper(self, path, share, *, length=7, lift=1.4, role=SHADE):
        """Slide a narrow leather loop over the strap."""
        spot, axes = path.at(share)
        half = 0.001 * (0.5 * path.width + 1.6)
        top = path.top(share) + 0.001 * lift
        profile = np.array([(-half, 0), (-half, top - 0.0008), (-half + 0.0012, top), (half - 0.0012, top),
                            (half, top - 0.0008), (half, 0)])
        rows = [spot + s * 0.0005 * length * axes[0] + profile @ axes[1:] for s in (-1, 1)]
        self.solid(role, rows, spot)

    def solid(self, role, rows, spot):
        """Loft closed outlines and cap both ends."""
        rows = np.asarray(rows)
        count = rows.shape[1]
        points = rows.reshape(-1, 3)
        faces = tube(len(rows), count)
        fan = np.array([(0, i, i + 1) for i in range(1, count - 1)])
        faces = np.vstack((faces, fan[:, ::-1], fan + (len(rows) - 1) * count))
        a, b, c = points[faces].transpose(1, 0, 2)
        if np.sum(np.cross(b - a, c - a) * (a - points.mean(axis=0))) < 0:
            faces = faces[:, ::-1]
        self.fit(role, points[faces].reshape(-1, 3), np.arange(faces.size).reshape(-1, 3), spot)

    def buckle(self, path, share, *, holes=4):
        """Close a strap with a framed buckle, a prong, a keeper and punched holes behind it."""
        spot, axes = path.at(share)
        thick, lift = 2.6, path.top(share) + 0.0012
        centre = spot + lift * axes[2]
        outline = 0.001 * rounded(17, path.width + 8)
        prong = np.array([(-0.0085, 0, 0.0004), (0, 0, 0.0014), (0.0096, 0, 0.0016)])
        with self.rigid():
            self.wire(centre + outline @ axes[:2], thick, spot)
            self.wire(centre + prong @ axes, 2.2, spot, closed=False)
        step = 1000 * path.length
        self.keeper(path, share + 19 / step)
        for i in range(holes):
            self.stud(path, share + (30 + 9 * i) / step, radius=1.5, height=0.15, role=DARK)

    def stud(self, path, share, *, radius=3.2, height=2.2, offset=0, role=METAL, point=False):
        """Rivet a dome onto the strap, or a pointed spike."""
        if not 0 <= share <= 1:
            return
        spot, axes = path.at(share)
        centre = spot + path.top(share) * axes[2] + 0.001 * offset * axes[1]
        profile = [(1, -0.4), (1, 0.12 * height), (0.72, 0.72 * height), (0.05, height)]
        if point:
            profile = [(1, -0.4), (1, 0.8), (0.62, 0.8), (0.04, height)]
        rim = circle(8, 0.001 * radius)
        rows = [centre + s * rim @ axes[:2] + 0.001 * h * axes[2] for s, h in profile]
        self.fit(role, np.vstack(rows), tube(len(rows), 8), spot)

    def studs(self, path, pitch=16, *, start=0.03, stop=0.97, skip=(), **options):
        """Repeat studs evenly. Skip lists shares near which buckles and rings need room."""
        count = max(2, round(1000 * path.length * (stop - start) / pitch) + 1)
        for share in np.linspace(start, stop, count):
            if all(abs(share - other) * path.length > 0.017 for other in skip):
                self.stud(path, share, **options)

    def bone(self, angle, top, bottom, *, width=8, role=SHADE):
        """Sew an upright channel onto a panel."""
        return self.strap(*(self.side(angle, y) for y in np.linspace(top, bottom, 4)), width=width, role=role,
                          stitch=False, thick=1.1)

    def chain(self, start, end, *, sag=30, link=9, thick=1.5):
        """Hang a chain between two spots. Its links rest on the body and turn by a quarter each."""
        start, end = (np.asarray(spot.spot if isinstance(spot, Ring) else spot) for spot in (start, end))
        share = np.linspace(0, 1, 60)[:, None]
        line = start + share * (end - start) - 0.004 * sag * share * (1 - share) * [0, 1, 0]
        ground, normal = self.surface.settle(line)
        out = np.maximum(0, np.sum((line - ground) * normal, axis=1)) + self.surface.lifted(ground, 0.003) + 0.0018
        line = ground + out[:, None] * normal
        count = max(3, round(lengths(line)[-1] / (0.00074 * link)))
        spots = resample(line, count)
        along = unit(np.gradient(spots, axis=0))
        _, normal = self.surface.settle(spots)
        for i, (spot, tangent, up) in enumerate(zip(spots, along, normal)):
            side = unit(np.cross(up, tangent))
            other = side if i % 2 else unit(0.75 * np.cross(tangent, side) + 0.6 * side)
            oval = circle(8) * [0.0005 * link, 0.00031 * link]
            self.wire(spot + oval @ np.array([tangent, other]), thick, spot, sides=4)

    def lace(self, left, right, count=6, *, start=0.06, stop=0.94, width=3.2, role=LIGHT, bow=True):
        """Cross a cord between the eyelets of two straps that run in the same direction."""
        shares = np.linspace(start, stop, count)
        spots = [[path.at(share) for share in shares] for path in (left, right)]
        for path in (left, right):
            for share in shares:
                self.stud(path, share, radius=3.4, height=0.7)
                self.stud(path, share, radius=1.6, height=0.95, role=DARK)
        rise = max(left.height.max(), right.height.max()) + 0.0016
        for a, b in ((0, 1), (1, 0)):
            for i in range(count - 1):
                self.cord(spots[a][i][0], spots[b][i + 1][0], width, rise + 0.0008 * a, role)
        self.cord(spots[0][0][0], spots[1][0][0], width, rise, role)
        if bow:
            self.bow(0.5 * (spots[0][-1][0] + spots[1][-1][0]), rise, width, role)

    def cord(self, start, end, width, rise, role):
        """Pull a flat cord straight from one eyelet to the next."""
        line = start + np.linspace(0, 1, 7)[:, None] * (end - start)
        ground, normal = self.surface.settle(line)
        along = unit(end - start)
        points = ground + rise * normal
        side = unit(np.cross(normal, along)) * 0.0005 * width
        rows = np.stack((points - side - 0.0006 * normal, points + 0.0005 * normal, points + side - 0.0006 * normal), axis=1)
        faces = np.vstack([np.array([(i * 3 + j, i * 3 + j + 1, i * 3 + j + 4), (i * 3 + j, i * 3 + j + 4, i * 3 + j + 3)])
                           for i in range(6) for j in range(2)])
        flat = rows.reshape(-1, 3)
        self.patch(role, flat, self.outward(flat, faces, np.repeat(normal, 3, axis=0)),
                   self.surface.carry(np.repeat(ground, 3, axis=0)), 0.01 * flat[:, :2])

    def bow(self, spot, rise, width, role):
        """Tie two open loops and let both ends hang."""
        ground, axes = self.frame(spot)
        up, side, out = axes
        for s in (-1, 1):
            t = np.linspace(0, 2 * np.pi, 12)
            loop = np.column_stack((0.007 * np.sin(t) - 0.004 * (1 - np.cos(t)), s * 0.014 * (1 - np.cos(t)),
                                    0.0014 + 0.0016 * (1 - np.cos(t))))
            self.wire(ground + rise * out + loop @ axes, 0.7 * width, ground, closed=False, role=role, sides=5)
            t = np.linspace(0, 1, 6)
            end = np.column_stack((-0.062 * t, s * (0.004 + 0.012 * t), 0.0014 + 0.001 * t))
            line, normal = self.surface.settle(ground + end @ axes)
            self.wire(line + (rise + 0.0008) * normal, 0.7 * width, ground, closed=False, role=role, sides=5)
