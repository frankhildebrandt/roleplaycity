"""Hanging cloth with its own folds. Both sides are visible, the front faces the guest."""

from math import pi, sin

import greenware as gw


def sheet(m, paint, at, size, turn=None, folds=5, depth=.03, flare=0, cells=(40, 14), tiles=(1, 1), sag=0):
    """Hang a sheet from its upper edge. Folds grow towards the free hem, which may stand out by `flare`."""
    w, h = size
    nx, nz = ((c if m.fine else max(2, c//(3 if m.near else 10))) for c in cells)
    points, uv, faces = [], [], []
    for j in range(nz+1):
        v = j/nz
        for i in range(nx+1):
            u = i/nx
            wave = sin(2*pi*folds*u + .9*sin(5*u+2*v)) + .35*sin(2*pi*folds*2.3*u + 4*v)
            y = -flare*v*v - depth*(.15+.85*v)*wave
            points.append(((u-.5)*w, y, -v*h - sag*sin(pi*u)*(1-v) + .25*depth*v*sin(2*pi*folds*.7*u)))
            uv.append((u*tiles[0], v*tiles[1]))
    for j in range(nz):
        for i in range(nx):
            a = j*(nx+1)+i
            b = a+nx+1
            faces.extend(((a, b, a+1), (a+1, b, b+1)))
    m.put(paint, gw.mesh(points, faces, uv0=uv, two_sided=True, at=at, turn=turn))
