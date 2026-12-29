"""Tapered airfoils with rolled leading edges, wingtip lights and recessed control seams."""

from dataclasses import replace
from math import cos, pi, sin, sqrt

import numpy as np

from examples.ironhook.livery import ALLOY, GOLD, GREEN, IVORY, NAVY, RED, STEEL
from examples.ironhook.upholstery import mesh


def thickness(u):
    """Symmetric airfoil. A finite trailing edge avoids collapsed triangles at the seam."""
    return (.2969*sqrt(u) - .126*u - .3516*u**2 + .2843*u**3 - .1015*u**4) / .1


def skin(m, stations, section, colour, reverse):
    """Smooth the entire sheet before separating the paint along the leading edge."""
    n = (18, 9, 5)[m.lod]
    rim = [(s, .5 - .5*cos(i*pi/n)) for s in (1, -1)
           for i in (range(n+1) if s > 0 else range(n, 0, -1))]
    count = len(rim)
    points, faces, paints = [], [], []
    for row, t in enumerate(stations):
        points.extend(section(t, u, s*thickness(u)) for s, u in rim)
        if not row:
            continue
        for i, (_, u) in enumerate(rim):
            j = (i+1) % count
            a, b = (row-1)*count+i, (row-1)*count+j
            faces.extend(((a, a+count, b), (b, a+count, b+count)))
            paints.extend([colour((stations[row-1]+t)/2, (u+rim[j][1])/2)]*2)
    for row, t in ((0, stations[0]), (len(stations)-1, stations[-1])):
        offset = len(points)
        points.append(section(t, .42, 0))
        for i in range(count):
            a, b = row*count+i, row*count+(i+1)%count
            faces.append((offset, a, b) if row == 0 else (offset, b, a))
            paints.append(colour(t, 0))
    if reverse:
        faces = [(a, c, b) for a, b, c in faces]
    part = m.put(paints[0], mesh(points, faces))
    keys = np.asarray(paints)
    for shade in dict.fromkeys(paints[1:]):
        if shade != paints[0]:
            m.parts.append((shade, replace(part, indices=part.indices[keys == shade])))
    part.indices = part.indices[keys == paints[0]]


def wing(m, side, span, rise, height, centre, root, tip):
    def section(t, u, profile):
        roll = sqrt(max(.012, 1-max(0, (t-.97)/.03)**2))
        chord = (root + (tip-root)*t) * (.77 + .23*roll)
        y = height + rise*t + chord*(profile*.109 + .042*u*(1-u))*roll
        return span*side*t, y, centre-.83*t+chord*(.5-u)

    def paint(t, u):
        return NAVY if u < .085 or t > .974 else IVORY

    stations = (0, .34, .68, .97, .988, .998, 1) if m.fine else (0, .94, 1)
    skin(m, stations, section, paint, side < 0)
    if m.fine:
        for a,b in ((.13, .58), (.59, .948)):
            path = []
            for t, u in ((a, .994), (a, .746), (b, .746), (b, .994)):
                x, y, z = section(t, u, thickness(u))
                path.append((x, -z, y))
            m.rail(STEEL, path, .008, sides=6)


def tail(m):
    def section(t, u, profile):
        return profile*(.139-.059*t), 2.71+t*3.13, -5.15-1.61*t-u*(2.76-1.58*t)

    skin(m, (0, .34, .75, 1), section, lambda t,u: ALLOY if u > .98 else NAVY, True)
    for side in (-1, 1):
        wing(m, side, 3.95, .13, 5.83, -7.28, 1.8, .83)
        corners, faces = [], []
        steps = (16, 8, 4)[m.lod]
        for i in range(steps+1):
            u = .07+.89*i/steps
            for v in (0, .062):
                x,y,z = section(.755-.33*u+v, u, side*thickness(u))
                corners.append((x+side*.005, y, z))
            if i:
                j = 2*i
                faces.extend(((j-2, j, j+1), (j-2, j+1, j-1)))
        m.put(GOLD, mesh(corners, faces if side > 0 else [f[::-1] for f in faces]))


def wings(m):
    for side in (-1, 1):
        wing(m, side, 10.43, .74, 1.51, .36, 3.04, 1.18)
        m.oval(RED if side > 0 else GREEN, (side*10.397, .23, 2.282), (.059, .143, .048))
    tail(m)
