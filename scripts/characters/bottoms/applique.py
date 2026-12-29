"""Project pockets and fasteners onto any side of the finished trouser shell."""

from contextlib import contextmanager

import numpy as np

from dresses.applique import Surface
from dresses.shell import Shell
from layers_trim import Facing
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


class Panel(Surface):
    """Work in a rotated view of the cloth. Bone weights and morphs stay in model space."""

    def __init__(self, shell, pattern, angle):
        self.pattern = pattern
        turn = np.radians(angle)
        c, s = np.cos(turn), np.sin(turn)
        self.axes = np.array([[c, 0, -s], [0, 1, 0], [s, 0, c]])
        local = Shell()
        cloth = shell.rows[0].copy()
        cloth[:, :3] = cloth[:, :3] @ self.axes
        local.add(cloth)
        local.panel(shell.faces[0])
        super().__init__(local)

    def attach(self, shell):
        """Return the attachments to model space, leaving the temporary cloth copy behind."""
        offset = shell.count - len(self.shell.rows[0])
        for rows in self.shell.rows[1:]:
            rows[:, :3] = rows[:, :3] @ self.axes.T
            shell.add(rows)
        for faces, trim in zip(self.shell.faces[1:], self.shell.trim[1:]):
            shell.panel(faces + offset, trim)

    def leg(self, side, depth, across=0):
        """Locate a point relative to the measured leg axis, with offsets in millimetres."""
        cx, cz = self.pattern.axis(depth)
        u = cx * side * self.axes[0, 0] + cz * self.axes[2, 0]
        return np.array([u + 0.001 * across, self.pattern.hip - self.pattern.scale * depth])

    def pad(self, centre, width, height, lift, trim=CLOTH, edge=STITCH, point=0, follow=0):
        """Round two corners of a raised panel and lower its middle into a pocket point."""
        x, y = centre
        u = np.linspace(-1, 1, 9)
        rows = []
        for t, w, z in ((0, 0.91, 0.26), (0.08, 1, 0.91), (0.48, 1, 1), (0.90, 0.98, 0.92), (1, 0.84, 0.36)):
            down = height * (t - 0.5) + point * (1 - abs(u)) * t**2
            curve = np.column_stack((x + w * width * 0.5 * u, y - down))
            if follow:
                depth = (self.pattern.hip - y) / self.pattern.scale
                curve[:, 0] += self.leg(follow, depth + down / self.pattern.scale)[0] - self.leg(follow, depth)[0]
            row = self.pin(curve, 0.001 + z * lift)
            row[:, 2] += 0.15 * z * lift * u**4
            rows.append(row)
        inside = (rows[0] + rows[-1]) / 2
        inside[:, 2] += lift + 0.008
        self.shell.facing(rows, [edge, trim, trim, edge], inside, closed=False)

    def pocket(self, centre, width=0.112, height=0.131, lift=0.022):
        """Cover the bellows with a contrasting flap and two raised snaps."""
        self.pad(centre, width, height, lift)
        top = centre + [0, height / 2 - 0.012]
        self.pad(top, width + 0.004, 0.038, lift + 0.008, BAND, point=0.009)
        for side in (-1, 1):
            self.button(top[0] + side * width * 0.31, top[1] - 0.005, 0.006, lift + 0.011)

    def zipper(self, path, lift=0.005):
        """Inset the teeth into a wider placket and hang a short pull from the first end."""
        self.tape(path, 0.016, BAND, lift)
        teeth = (path[:-1] + path[1:]) / 2
        self.tape(teeth, 0.005, BUTTON, lift + 0.003)
        self.button(*path[0], 0.006, lift + 0.006)
        self.tape(np.linspace(path[0], path[0] + [0.006, -0.025], 4), 0.008, BUTTON, lift + 0.009)


class FittedPanel(Panel, Facing):
    """Allow a little more relief for doubled trouser cloth than for a light top."""

    relief = 0.35

    def patch(self, left, right, trim, lift=0.004, columns=3):
        """Subdivide broad or long spans before pinning so the thigh cannot cut through a tape."""
        left, right = np.asarray(left), np.asarray(right)
        width = np.linalg.norm(right - left, axis=1).max()
        columns = max(columns, 1 + int(np.ceil(width / 0.013)))
        spans = np.linalg.norm(np.diff([left, right], axis=1), axis=2).max(axis=0)
        knots = np.r_[0, np.cumsum(np.maximum(1, np.ceil(spans / 0.012)))]
        t = np.arange(knots[-1] + 1)
        rows = [np.column_stack([np.interp(t, knots, coord) for coord in edge.T]) for edge in (left, right)]
        super().patch(*rows, trim, lift, columns)


@contextmanager
def panel(shell, pattern, angle=0, *, fitted=False):
    """Project a group of details onto one side without reusing earlier details as anchors."""
    view = (FittedPanel if fitted else Panel)(shell, pattern, angle)
    yield view
    view.attach(shell)
