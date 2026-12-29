"""Smooth elliptical stations for the Ironhook commuter. Y up, nose along +Z."""

from dataclasses import replace
from functools import lru_cache
from math import acos, cos, pi, sin, tau

import numpy as np

from examples.ironhook.livery import ALLOY, BLACK, GLASS, GOLD, IVORY, NAVY, RED, RUBBER, STEEL
from examples.ironhook.upholstery import mesh, ring

# Axial station, centre height and the horizontal and vertical radii, in metres.
STATIONS = np.array([
    (-8.42, 3.04, 0, 0), (-8.39, 3.04, .083, .081), (-8.25, 3.025, .134, .127),
    (-7.10, 2.88, .37, .37), (-5.35, 2.495, .693, .693), (-4.10, 2.24, .91, .88),
    (-3.04, 2.13, 1.04, 1.02), (3.29, 2.13, 1.04, 1.02), (4.10, 2.118, .999, 1.013),
    (4.57, 2.09, .94, .97), (5.17, 1.979, .864, .803), (5.63, 1.88, .79, .66),
    (6.70, 1.89, .58, .49), (7.18, 1.90, .414, .346), (7.44, 1.91, .24, .19),
    (7.515, 1.91, .104, .082), (7.53, 1.91, 0, 0),
])


def slopes():
    """Limit Hermite tangents to preserve the straight cabin and the taper of the radome."""
    delta = np.diff(STATIONS[:, 1:], axis=0) / np.diff(STATIONS[:, :1], axis=0)
    a, b = delta[:-1], delta[1:]
    mid = np.divide(2*a*b, a+b, out=np.zeros_like(a), where=a*b > 0)
    return np.vstack((delta[0], mid, delta[-1]))


TANGENT = slopes()


@lru_cache(maxsize=2048)
def section(z):
    i = max(0, np.searchsorted(STATIONS[:, 0], z) - 1)
    a, b = STATIONS[i:i+2]
    dz = b[0] - a[0]
    t = (z - a[0]) / dz
    return (a[1:] + (b[1:] - a[1:]) * t*t*(3 - 2*t)
            + dz*t*(1-t)*((1-t)*TANGENT[i] - t*TANGENT[i+1]))


def skin(z, angle, lift=0):
    y, width, height = section(z)
    return (width + lift)*sin(angle), y + (height + lift)*cos(angle), z


def surface(m, rows, paint, side=1, closed=True):
    """Loft sections, allowing a single pole at either end. Keep normal continuity across paint."""
    vertices, faces, colours = [], [], []
    count = max(map(len, rows))
    for i, row in enumerate(rows):
        ids = list(range(len(vertices), len(vertices) + len(row)))
        vertices.extend(row)
        if len(ids) == 1:
            ids *= count
        if i:
            for j in range(count if closed else count - 1):
                k = (j+1) % count
                a, b, c, d = previous[j], ids[j], ids[k], previous[k]
                for tri in ((a, b, c), (a, c, d)):
                    if len(set(tri)) == 3:
                        faces.append(tri if side == 1 else tri[::-1])
                        colours.append(paint(i-1, j))
        previous = ids
    part = m.put(colours[0], mesh(vertices, faces))
    for colour in dict.fromkeys(colours[1:]):
        if colour != colours[0]:
            mask = np.array([c == colour for c in colours])
            m.parts.append((colour, replace(part, indices=part.indices[mask])))
    part.indices = part.indices[[c == colours[0] for c in colours]]


def hull(m):
    """Build the pinstripes into the skin itself so no overlapping decal can flicker."""
    if m.fine:
        stations = [z for a, b in zip(STATIONS, STATIONS[1:])
                    for z in np.linspace(a[0], b[0], 1 if a[0] == -3.04 else 3, endpoint=False)]
    elif m.near:
        stations = sorted([*STATIONS[:-1, 0], -6.2, -4.7, -3.58, 4.82, 5.41, 6.14, 6.98])
    else:
        stations = STATIONS[[0, 2, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 14], 0].tolist()
    stations.append(STATIONS[-1, 0])
    top, bottom = ((17, 9), (11, 6), (7, 3))[m.lod]
    angles = [*np.linspace(0, 1.79, top+1), 1.845, 2.064, *np.linspace(2.107, pi, bottom+1)]
    if not m.near:
        angles = [*np.linspace(0, 1.85, top+1), *np.linspace(2.07, pi, bottom+1)]
    angles.extend(-a for a in angles[-2:0:-1])
    rows = [[skin(z, a) for a in angles] for z in stations[1:-1]]
    rows = [[skin(stations[0], 0)], *rows, [skin(stations[-1], 0)]]

    def stripe(i, j):
        angle = (abs(angles[j]) + abs(angles[(j+1) % len(angles)])) / 2
        if angle > 2.10 or 1.79 < angle < 1.845:
            return NAVY
        return GOLD if 1.845 < angle < 2.064 else IVORY

    surface(m, rows, stripe)


def windows(m, side):
    """Press each oval glazing unit into the curved cabin wall with an alloy rim and gasket."""
    count = (20, 10, 6)[m.lod]
    rim = [(.192, .235, .012, GLASS), (.208, .251, .015, RUBBER),
           (.228, .270, .017, ALLOY), (.241, .287, .004, STEEL)]
    if not m.fine:
        rim = [(.203, .246, .018, GLASS), (.241, .287, .013, STEEL)] if m.near else [(.226, .264, .024, GLASS)]
    for i in range(-3, 4):
        z = i * .83 + .12
        rows = [[skin(z, side*acos(.29 / 1.02), .016 if m.fine else .025)]]
        for w, h, lift, _ in rim:
            rows.append([skin(z + w*cos(t), side*acos((.29 - h*sin(t)) / 1.02), lift)
                         for t in (tau*j/count for j in range(count))])
        surface(m, rows, lambda r, _: rim[r][3], side)


def cockpit(m, side):
    """Wrap three gently swept, framed windscreen panels from the centre post to the cabin."""
    panels = [
        ((4.76, .027), (5.68, .039), (5.07, .936), (4.34, .771)),
        ((4.265, .805), (5.016, .976), (4.87, 1.345), (4.166, 1.288)),
        ((3.55, .874), (4.195, .813), (4.10, 1.283), (3.55, 1.247)),
    ]
    grid = ((0, .027, .056, .20, .35, .50, .65, .80, .944, .973, 1),
            (0, .06, .35, .65, .94, 1), (0, .5, 1))[m.lod]
    end = len(grid)-1

    def colour(i, j):
        border = min(i, j, end-1-i, end-1-j)
        if m.fine and border == 0:
            return ALLOY
        return BLACK if border < 2 - m.lod else GLASS

    for a, b, c, d in np.asarray(panels):
        rows = []
        for u in grid:
            start, finish = a + u*(b-a), d + u*(c-d)
            row = []
            for v in grid:
                z, angle = start + v*(finish-start)
                edge = min(u, v, 1-u, 1-v)
                lift = (.005 if edge == 0 else .015) if m.fine else (.024 if m.near else .046)
                row.append(skin(z, side*angle, lift))
            rows.append(row)
        surface(m, rows, colour, side, closed=False)


def outline(m, side, z, angle, width, height, radius, bands, spans):
    """Trace a door or panel around the shell in axial/angle coordinates."""
    rows = []
    for inset, lift, _ in bands:
        shape = list(ring(height/2, width/2, radius, inset, 4 if m.fine else 2, spans))
        row = []
        for (u, a), (_, b) in zip(shape, shape[1:] + shape[:1]):
            cuts = max(1, round(abs(b-a) / (.15 if m.fine else .24)))
            for j in range(cuts):
                row.append(skin(z - a - (b-a)*j/cuts, side*(angle+u), lift))
        rows.append(row)
    surface(m, rows, lambda r, _: bands[r+1][2], side)


def access(m, side):
    """Port entry door and starboard baggage hatch, each with a recessed latch."""
    z, angle, width, height = (-3.22, 1.50, .975, 1.82) if side < 0 else (-3.44, 1.78, 1.38, .976)
    bands = [(.052, .006, None), (.036, .010, ALLOY), (.023, .008, RUBBER),
             (.011, .011, STEEL), (0, .006, ALLOY)]
    if not m.fine:
        bands = [(.037, .016, None), (0, .016, STEEL)]
    outline(m, side, z, angle, width, height, .146, bands, 14 if m.fine else 7)
    if not m.fine:
        return
    latch = z + width/2 - .206
    outline(m, side, latch, angle+.126, .209, .083, .034,
            [(.028, .009, None), (.019, .015, ALLOY), (0, .008, BLACK)], 1)
    for position in (-.26, .26):
        outline(m, side, z-width/2+.033, angle + position*height, .121, .061, .024,
                [(.019, .016, None), (0, .014, STEEL)], 1)
    outline(m, side, 6.036, 1.74, .494, .353, .075,
            [(.011, .006, None), (0, .005, STEEL)], 5)


def seams(m):
    """Narrow skin joints, including the removable radome aft of the nose cap."""
    for z in (-5.85, -4.275, 3.376, 5.779, 6.738):
        rows = [[skin(station, j*tau/64, .004) for j in range(64)] for station in (z-.006, z+.006)]
        surface(m, rows, lambda *_: STEEL if z == 5.779 else ALLOY)


def roof(m):
    """Low beacon dome and a swept, tapered blade aerial in an oval mounting shoe."""
    m.lathe(STEEL, (0, 1.23, 3.136), [(.095, 0), (.091, .033), (.077, .042)], 16)
    m.oval(RED, (0, 1.23, 3.186), (.075, .075, .062), sides=16)
    profile = [(3.138, 1.68, .069, .164), (3.169, 1.68, .052, .147),
               (3.184, 1.68, .028, .101), (3.493, 1.61, .016, .048), (3.52, 1.61, .009, .032)]
    count = 12 if m.fine else 6
    rows = [[(w*sin(j*tau/count), y, z + d*cos(j*tau/count)) for j in range(count)]
            for y, z, w, d in profile]
    rows.append([(0, 3.524, 1.61)])
    surface(m, rows, lambda i, _: STEEL if i < 2 else IVORY, side=-1)


def fuselage(m):
    hull(m)
    for side in (-1, 1):
        windows(m, side)
        cockpit(m, side)
        if m.near:
            access(m, side)
    if m.near:
        roof(m)
    if m.fine:
        seams(m)
