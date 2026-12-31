"""Throw pillows tucked between the seat pad, sloping back and armrest."""

from math import radians, tan

import greenware as gw
import numpy as np

from upholstery import STITCH, WELT, folds


def panel(fine):
    """Keep the contact row at arm height and run the corner diagonals into the filling."""
    knots = [.35, .63, .85, STITCH, WELT, 1] if fine else [.63, 1]
    grid = np.r_[-np.flip(knots), 0, knots]
    heights = np.sort(np.append(grid, -.16))
    u, v = np.meshgrid(grid, heights)
    n = len(grid)
    faces = []
    for j in range(len(heights)-1):
        for i in range(n-1):
            a = j*n+i
            b, c, d = a+1, a+n, a+n+1
            if (grid[i] < 0) == (heights[j] < 0):
                faces.extend(((a, b, d), (a, d, c)))
            else:
                faces.extend(((a, b, c), (b, d, c)))
    return u.ravel(), v.ravel(), np.array(faces)


def filling(u, v, side):
    """Pinch the cloth along the stitching and join both panels at the perimeter."""
    loft = np.sqrt((1-u**4)*(1-v**4))
    rim = np.maximum(abs(u), abs(v))
    loft[rim == STITCH] *= .40
    loft[rim == WELT] *= .47
    return loft*(1 + .18*folds(u, v, side))


def throw_pillow(m, cloth, edge, side, pitch):
    """Compress the foot onto the seat and let the rear seam follow the raked back."""
    u, v, faces = panel(m.fine)
    uv = np.column_stack(((1+u)/2, (1-v)/2))
    foot = np.maximum(0, -v)**3
    rise = ((v+1)/2)**2
    h = .687 + .182*v - .0365*v*v + (.008*u + side*.005*v - .014*u*u)*rise
    back = .054 - tan(radians(12))*h + .013*(v+.35)**2
    forward = back + (.128+.005*side-.034*foot)*(1+u) - .010*u*(u*v)**2
    x = -.023 + .041*u - .034*u*u + (.077+.053*u-.006*u*u)*rise
    x = x*(1-foot) + (-.045+.023*u-.022*u*u)*foot

    loft = filling(u, v, side)
    stop = .009 + 2.2*np.maximum(0, h-.661)
    inside = pitch/2 - .395 + .077*rise + .011*(1-v*v)**2
    outside = np.minimum(.078, stop-x)
    for thickness, offset, sign in ((-inside, .012, -1), (outside, -.010, 1)):
        width = x + thickness*loft
        depth = forward + offset*np.maximum(0, u+.65)*loft
        points = np.column_stack((side*(edge+width), -depth, h))
        winding = faces if side*sign < 0 else faces[:, ::-1]
        m.put(cloth, gw.mesh(points, winding, uv0=uv, crease_deg=65))
