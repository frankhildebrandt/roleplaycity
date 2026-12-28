"""Cross laces from the toe box to the calf with a recessed tongue underneath."""

import numpy as np

from footwear import METAL, SHADE, THREAD
from footwear.geometry import unit

from .trim import facing


def eyelet(s, center, across, normal, role):
    """Sink the eyelet centre under the lace while its bevel stays above the tongue."""
    a = np.arange(6) * np.pi / 3
    along = np.cross(normal, across)
    circle = np.cos(a)[:, None] * across + np.sin(a)[:, None] * along
    rim = center + 5.3 * circle + 0.7 * normal
    s.mesh(role, [*rim, center - 1.4 * normal], [(i, (i + 1) % 6, 6) for i in range(6)])


def lace(shaft, instep, shin, cord=THREAD, metal=METAL):
    """Keep the two diagonal cords at different depths at each crossing."""
    s = shaft.shoe
    u = np.linspace(-1, 1, 7)
    rows = [[(x, s.top(z, x), z) for x in 3 + u * 31] for z in instep]
    rows.extend([shaft.at(y, a, 0) for a in 44 * u] for y in shin)
    points = np.array(rows)
    along, across = np.gradient(points, axis=(0, 1))
    normal = unit(np.cross(across, along))
    tongue = points + normal * 2.4
    facing(s, SHADE, tongue, -3.2 * normal)
    for row, right, out in zip(tongue, unit(across), normal):
        for i in (1, 5):
            eyelet(s, row[i] + out[i] * 0.6, right[i], out[i], metal)

    knots = tongue + normal * 2.5
    s.tube(cord, knots[0, 1:6], 2.2, 4)
    for i in range(len(rows) - 1):
        for crossed in (False, True):
            path = []
            for j, t in enumerate(np.linspace(0, 1, 5)):
                column = 5 - j if crossed else 1 + j
                p = (1 - t) * knots[i, column] + t * knots[i + 1, column]
                if crossed:
                    p += 4.4 * np.sin(np.pi * t) * normal[i, column]
                path.append(p)
            s.tube(cord, path, 2.2, 4)
