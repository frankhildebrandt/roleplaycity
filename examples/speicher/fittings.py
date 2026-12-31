"""Small indexed surfaces in mounting coordinates (+Y up, +Z out from the wall)."""

import greenware as gw
import numpy as np


def mesh(m, points, faces, uv=None, paint=None, normals=None):
    """Express a fitting in Greenware axes only at the modelling boundary."""
    def local(rows):
        return np.asarray(rows)[:, (0, 2, 1)] * (1, -1, 1)

    n = None if normals is None else local(normals)
    m.put(paint, gw.mesh(local(points), faces, uv0=uv, normals=n))


def quad(m, points, uv=None, paint=None):
    mesh(m, points, [(0, 1, 2), (0, 2, 3)], uv, paint)


def corners(w, h, z, x, y):
    """Start at the lower left and go counterclockwise around a board."""
    return np.array([(x+a*w/2, y+b*h/2, z) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))])


def edge(back, front, i):
    j = (i+1) % 4
    return np.array([back[i], back[j], front[j], front[i]])
