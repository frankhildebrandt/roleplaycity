"""Lightweight back frames that turn with the upper spine and keep both hands free."""

import numpy as np

from dresses.bindings import shifted

from .fabric import ACCENT, BAND, PEARL, PRINT
from .ornaments import plate, rigid


class Wing:
    """Map a half-pattern in centimetres to a swept plane behind the shoulder."""

    def __init__(self, shell, block, side, offset=0):
        self.shell, self.block, self.side = shell, block, side
        self.offset = offset

    def panel(self, xy, lift=0):
        x, y = np.array(xy).T / 100
        z = 0.053 + self.offset + 0.48 * x - lift
        points = np.column_stack((self.side * x, self.block.shoulder + y, z))
        return rigid(self.block.model, "spine_03", points)

    def membrane(self, outline, centre, trim):
        """Draw the main face, a contrasting stripe and the darker outer binding."""
        tip = self.panel([centre])
        edge = self.panel(outline)
        hub = 0.75 * edge + 0.25 * tip
        plate(self.shell, hub, tip, PRINT)
        end = self.shell.add(edge)
        rim = self.shell.add(0.90 * edge + 0.10 * tip)
        self.shell.band(self.shell.add(hub), rim, trim)
        self.shell.band(rim, end, PRINT)

    def rib(self, start, end, width, material):
        """Raise a narrow spar on both sides of the fabric."""
        axis = np.subtract(end, start)
        normal = axis[::-1] * [-1, 1] / np.linalg.norm(axis)
        path = self.panel([start + normal * width, end + normal * 0.2 * width,
                           end - normal * 0.2 * width, start - normal * width])
        centre = path.mean(axis=0, keepdims=True)
        for side in (-1, 1):
            plate(self.shell, path, shifted(centre, [0, 0, side * 0.009]), material)

    def spot(self, x, y, radius):
        """Lay concentric eyespots on the front and back of a moth wing."""
        a = np.linspace(0, 2 * np.pi, 16, endpoint=False)
        rim = np.column_stack((np.sin(a), np.cos(a))) * radius
        for direction in (-1, 1):
            for i, role in enumerate((ACCENT, PRINT, PEARL)):
                centre = np.array([x + i * 0.46, y + i * 0.75])
                depth = direction * (0.002 + 0.002 * i)
                outline = self.panel(centre + rim * (1 - 0.37 * i), depth)
                plate(self.shell, outline, self.panel([centre], depth), role)


def rounded(points):
    """Cut the corners twice to round the leading edges of a soft wing."""
    ring = np.array(points, float)
    for _ in range(2):
        next_point = np.roll(ring, -1, axis=0)
        ring = np.stack((0.75 * ring + 0.25 * next_point, 0.25 * ring + 0.75 * next_point), axis=1).reshape(-1, 2)
    return ring


def moth(wing):
    """Stagger the hindwing behind the forewing so their overlapping rims stay distinct."""
    hind = Wing(wing.shell, wing.block, wing.side, 0.005)
    upper = [(0, -11), (7, 0), (19, 13), (38, 21), (50, 20), (49, 9),
             (44, -3), (38, -7), (29, -11), (17, -14), (3, -17)]
    lower = [(0, -11), (20, -8), (37, -10), (40, -19), (37, -26), (31, -32),
             (28, -40), (25, -44), (21, -32), (9, -23), (1, -18)]
    hind.membrane(rounded(lower), [23, -19], BAND)
    wing.membrane(rounded(upper), [23, 3], ACCENT)
    for tip in ([29, 15], [44, 1], [29, -11]):
        wing.rib([3, -13], tip, 0.74, BAND)
    for tip in ([36, -22], [28, -38]):
        hind.rib([3, -13], tip, 0.74, BAND)
    wing.spot(36, 10, 5.7)
    hind.spot(30, -18, 5.2)


def dragon(wing):
    root, joint = [1, -14], [31, 16]
    edge = [root, [14, -3], joint, [45, 6], [54, -13], [56, -23],
            [47, -17], [42, -17], [38, -20], [33, -29], [29, -23],
            [24, -23], [19, -25], [14, -34], [9, -24]]
    wing.membrane(edge, [30, 5], ACCENT)
    wing.rib(root, joint, 2.1, ACCENT)
    wing.rib(joint, [39, 26], 1.5, PEARL)
    for tip in ([56, -23], [33, -29], [14, -34], root):
        wing.rib(joint, tip, 1.1, ACCENT)


def aurora(wing):
    """Frame the head in a spray of folded ice crystals."""
    for i, (x, y) in enumerate(((12, 24), (20, 20), (29, 15), (37, 7), (41, -4), (38, -17))):
        root = [2, -11 - i * 2]
        tip = np.array([x, y])
        ridge = root + 0.74 * (tip - root)
        cross = (tip - root)[::-1] * [-1, 1]
        normal = 3.9 * cross / np.linalg.norm(cross)
        rim = wing.panel([root, ridge - normal, tip, ridge + normal])
        centre = wing.panel([ridge], 0.027)
        plate(wing.shell, rim, centre, ACCENT if i % 2 else PRINT)
        wing.rib(root, tip, 0.46, PEARL)


def frame(shell, block, style):
    design = {"moth": moth, "dragon": dragon, "aurora": aurora}.get(style)
    if design:
        for side in (-1, 1):
            design(Wing(shell, block, side))
