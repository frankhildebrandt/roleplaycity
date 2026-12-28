"""Low stacked heels, shaped toe boxes and curved leather overlays."""

import numpy as np

from footwear import LINING, MAIN, SOLE
from footwear.shoe import ease
from footwear.street_parts.trim import arch


def stacked(s, height, heel, width, toe, rim=LINING):
    """Round the back of a low heel but cut a straight breast facing the arch."""
    s.sole(height=height, heel=heel, width=width, toe=toe, style="custom", rim=rim)
    outline = np.array([(25, 82), (31, 81), (35, 77), (36, 68), (36, 49), (34, 33),
                        (30, 22), (24, 15), (16, 10), (8, 8), (0, 7)])
    x, z = np.vstack((outline, outline[-2::-1] * [-1, 1])).T

    def ring(y, scale):
        return np.c_[1 + x * width * scale, np.full(len(x), y), 44 + (z - 44) * scale]

    tip = min(4, heel * 0.45)
    edge = ring(tip, 0.92)
    s.loft(SOLE, [ring(0, 0.88), ring(tip * 0.4, 0.92), edge])
    s.loft(rim, [edge, ring(heel + 1, 1)], caps=False)


def broaden(s, fullness):
    """Shape the sole, leather and trim together, leaving the ball joint untouched."""
    for _, points, _ in s.patches:
        x, _, z = points.T
        x += (x + 5) * fullness * ease((z - 231) / (s.length - 231))


def fit_collar(s):
    """Cover the cropped ankle at the front while keeping the sides low over the malleoli."""
    lift = 103 + 0.47 * (s.height + s.heel) - s.rise
    for _, points, _ in s.patches:
        x, y, z = points.T
        top = ease((y - s.rise + 56) / 56)
        rear = top * ease((s.throat - z) / 60)
        front = top * ease((z - 24) / (s.throat - 24)) * ease((188 - z) / (188 - s.throat))
        x += (3 - x) * rear * 0.095
        y += lift * front - 4 * rear * ease((z - 14) / 30)
        z += (122 - s.throat) * front + 6 * rear * ease((69 - z) / 55)


def smooth_upper(s):
    """Share normals across the two quarters, vamp and toe cap at their common vertices."""
    panels = [(points, faces) for role, points, faces in s.patches if role == MAIN]
    s.patches = [patch for patch in s.patches if patch[0] != MAIN]
    points = np.vstack([p for p, _ in panels])
    start = np.cumsum([0] + [len(p) for p, _ in panels[:-1]])
    faces = np.vstack([f + offset for (_, f), offset in zip(panels, start)])
    _, ids, weld = np.unique(points.round(6), axis=0, return_index=True, return_inverse=True)
    s.mesh(MAIN, points[ids], weld[faces])


def overlay(s, role, sections, lift=2.3):
    """Cut the panel in angular coordinates and sink the entire rim into the vamp."""
    def panel(h):
        return np.array([[arch(s, z, a, h) for a in np.linspace(left, right, 7)]
                         for z, left, right in sections])

    def border(grid):
        return np.vstack((grid[0], grid[1:-1, -1], grid[-1, ::-1], grid[-2:0:-1, 0]))

    top = panel(lift)
    s.grid(role, top)
    s.loft(role, [border(top), border(panel(-1.5))], caps=False)
    return top


def welt(s, role, radius):
    """Lay the cord on the ledge where the upper turns under the insole."""
    stations = [0, 3, 10, 25, 43, 61, 80, 105, 127, 150, 169, 190, 213, 230,
                230 + (s.length - 230) * 0.62, s.length - 5, s.length]
    z = np.array(stations + stations[-2::-1])
    x = np.r_[s.edge(stations), s.edge(stations[-2::-1], -1)]
    s.tube(role, np.c_[x * 0.968, s.bed(z), 135 + (z - 135) * 0.993], radius)
