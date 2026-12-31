"""A pressing cloth folded over a table edge and a crumpled sock left for collection."""

from math import cos, radians, sin, tau

import greenware as gw
import numpy as np

from weave import knit, linen


def travel(points):
    """Measure along a curved seam, including the short intervals at tight bends."""
    steps = np.linalg.norm(np.diff(points, axis=0), axis=1)
    return np.r_[0, steps.cumsum()]


def pressing_cloth(m):
    """Run from the hanging hem onto the board. The underside rests at z=0 behind the bend."""
    path = [(-.041, -.222, 90), (-.036, -.19, 90), (-.029, -.148, 90), (-.019, -.091, 90),
            (-.009, -.039, 90), (-.005, -.008, 75), (-.002, .004, 42), (.014, .006, 12),
            (.041, 0, 0), (.087, 0, 0), (.14, 0, 0), (.21, 0, 0), (.285, 0, 0),
            (.32, 0, 0), (.365, 0, 0), (.42, 0, 0), (.452, 0, 0)]
    rows = (range(17), (0, 2, 4, 6, 8, 10, 12, 14, 16), (0, 4, 6, 8, 12, 16))[m.lod]
    n = (12, 7, 4)[m.lod]
    cloth = travel([(y, z) for y, z, _ in path])
    top, back, uv, faces = [], [], [], []
    for row, step in enumerate(rows):
        y, z, angle = path[step]
        v = step / (len(path) - 1)
        a = radians(angle)
        for i in range(n+1):
            u = i/n
            fold = sin(tau*(2.5*u + .53*v)) + .5*sin(tau*(4*u - v))
            x = .302*(u-.5)*(1-.09*sin(v*5)) + .016*sin(v*7)
            wave = max(0, fold + .15) * (.009 + .016*v)
            depth = y + .024*(u-.5)*v**3
            height = z + .025*(u-.45)*max(0, 1-step/6)**2
            for points, t in ((top, wave+.004), (back, wave)):
                points.append((x, depth - t*sin(a), height + t*cos(a)))
            uv.append((u, cloth[step]/cloth[-1]))
            if i and row:
                j = len(top)-1
                faces.extend(((j-n-2, j-n-1, j), (j-n-2, j, j-1)))
    m.put(linen, gw.mesh(top, faces, uv0=uv, crease_deg=72))
    m.put(linen, gw.mesh(back, [(a, c, b) for a, b, c in faces], uv0=uv, crease_deg=72))
    w = n+1
    rim = [*range(w), *range(2*w-1, len(top), w), *range(len(top)-2, len(top)-w-1, -1),
           *range(len(top)-2*w, 0, -w)]
    points = [p for i in rim for p in (back[i], top[i])]
    sides = []
    for i in range(0, len(points), 2):
        j = (i+2) % len(points)
        sides.extend(((i, j, j+1), (i, j+1, i+1)))
    outer = np.array(uv)[rim]
    inner = outer.clip((.012, .006), (.988, .994))
    edge = np.stack((inner, outer), axis=1).reshape(-1, 2)
    m.put(linen, gw.mesh(points, sides, uv0=edge, crease_deg=50))


def sock(m):
    """Flatten the knitted tube along the foot and roll the ribbed opening back into the cuff."""
    sections = [
        (-162, -48, -162, -30, 8), (-142, -67, -142, -12, 13), (-123, -79, -123, 1, 12),
        (-94, -79, -94, 8, 15), (-49, -80, -49, 5, 17), (0, -71, 0, 6, 21),
        (47, -75, 26, 8, 24), (88, -81, 46, 14, 31), (116, -68, 52, 25, 23),
        (131, -36, 57, 32, 20), (135, 4, 60, 53, 19), (148, 58, 67, 88, 23),
        (149, 64, 70, 93, 26), (154, 79, 74, 110, 22),
    ]
    rows = (range(14), (0, 2, 4, 6, 7, 8, 10, 12, 13), (0, 2, 6, 8, 10, 13))[m.lod]
    n = (12, 8, 4)[m.lod]
    length = travel([((x1+x2)/2, (y1+y2)/2) for x1, y1, x2, y2, _ in sections])
    points, faces, uv = [], [], []
    for row, step in enumerate(rows):
        x1, y1, x2, y2, h = sections[step]
        for i in range(n+1):
            angle = tau*(i/n - .25)
            t = (1 + cos(angle))/2
            x, y = x1 + t*(x2-x1), y1 + t*(y2-y1)
            z = h*(1+sin(angle))*.5*(1+.14*sin(3*angle + step))
            points.append((x/1000, y/1000, z/1000))
            if row and i:
                j = len(points)-1
                faces.extend(((j-n-2, j-n-1, j), (j-n-2, j, j-1)))
        around = travel(points[-n-1:])
        width = min(1, around[-1]*640/112)
        uv.extend((.01 + .92*length[step]/length[-1], .5 + width*(v/around[-1]-.5)) for v in around)
    m.put(knit, gw.mesh(points, faces, uv0=uv, crease_deg=70))
    toe = [(0, i+1, i) for i in range(1, n-1)]
    cap = [(.06 + z*640/240, .5 + (y+.039)*640/112) for _, y, z in points[:n]]
    m.put(knit, gw.mesh(points[:n], toe, uv0=cap))
    cuff = points[-n-1:-1]
    inner = [(.108 + (x-.114)*.84, .08 + (y-.0945)*.84, .006 + z*.48) for x, y, z in cuff]
    lining = []
    for i in range(n):
        j = (i+1) % n
        lining.extend(((i, j, j+n), (i, j+n, i+n)))
    lining.extend((n, n+i, n+i+1) for i in range(1, n-1))
    m.put(knit, gw.mesh(cuff+inner, lining, uv0=[(.975, .5)]*(2*n), crease_deg=42))
