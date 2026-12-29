"""Loose cotton with a striped hem, draped over the basket or the drum rim."""

from math import sin, tau

import greenware as gw


def towel(m, center, width, path, paint, stripe):
    """Trace the cloth from the pile to the free edge. A pair of narrow bands follows the folds."""
    columns = 12 if m.fine else 6
    points = []
    for row, (y, z) in enumerate(path):
        t = row / (len(path) - 1)
        for i in range(columns + 1):
            u = i / columns
            ripple = sin(2 * tau * u + .5 * t) + .42 * sin(3 * tau * u)
            x = center + width * (u - .5) * (1 - .09 * t) + .009 * sin(4 * t)
            points.append((x, y + .013 * ripple, z + .009 * ripple - .025 * u * t))
    cloth, bands = [], []
    for row in range(len(path) - 1):
        faces = bands if row in (len(path) - 3, len(path) - 5) else cloth
        for i in range(columns):
            j = row * (columns + 1) + i
            k = j + columns + 1
            faces.extend([(j, k, j+1), (j+1, k, k+1)])
    m.put(paint, gw.mesh(points, cloth))
    m.put(stripe, gw.mesh(points, bands))
