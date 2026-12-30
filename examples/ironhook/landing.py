"""Fixed undercarriage with rounded tyres, oleo struts, torque links and paired chocks."""

from math import cos, sin, tau

from examples.ironhook.livery import ALLOY, BLACK, GOLD, IVORY, RUBBER, STEEL
from examples.ironhook.upholstery import mesh


def tyre(m, x, height, z, radius):
    sides = (36, 20, 12)[m.lod]
    half = ((.37, .49), (.39, .7), (.365, .834), (.307, .933), (.236, .98), (.14, 1))
    if m.fine:
        half += ((.097, 1), (.081, .978), (.061, 1))
    else:
        half = (half[0], half[2], half[-1])
    profile = [(-u, r) for u, r in half] + list(reversed(half))
    points, faces = [], []
    for row, (u, r) in enumerate(profile):
        for i in range(sides):
            a = tau*i/sides
            points.append((x + radius*u, height + radius*r*sin(a), z + radius*r*cos(a)))
            if row:
                j, k = sides*(row-1)+i, sides*(row-1)+(i+1)%sides
                faces.extend(((j, j+sides, k), (k, j+sides, k+sides)))
    m.put(RUBBER, mesh(points, faces))


def gear(m, x, z, top, radius):
    y = radius+.04
    tyre(m, x, y, z, radius)
    m.disc(ALLOY, (x, -z, y), radius*.52, .78*radius, "+x", 28)
    m.disc(STEEL, (x, -z, (y+top)/2), .066, top-y, sides=18)
    if not m.near:
        return
    m.disc(IVORY, (x, -z, top-.24), .087, .52, sides=20)
    m.disc(ALLOY, (x, -z, top-.518), .074, .163, sides=20)
    for side in (-1, 1):
        m.disc(STEEL, (x+side*.4*radius, -z, y), radius*.37, .029, "+x", 24)
        m.disc(ALLOY, (x+side*.44*radius, -z, y), radius*.22, .052, "+x", 16)
        m.box(GOLD, (x, -z+side*radius, .107), (.42, .16, .139), .025)
        if m.fine:
            m.rail(IVORY, [(x, -z, top-.18), (x+.187*side, -z, y+.21),
                           (x+.187*side, -z, y), (x+.114*side, -z, y)], .025, .04, 10)
            for i in range(6):
                a = tau*i/6
                m.disc(BLACK, (x+side*(.4*radius+.015), -z+radius*.301*cos(a),
                               y+radius*.301*sin(a)), .016, .009, "+x", 6)
    if m.fine:
        m.rail(STEEL, [(x, -z, top-.4), (x, -z+.23, top-.576),
                       (x, -z, top-.767)], .027, .036, 10)
        m.disc(BLACK, (x, -z+.21, top-.576), .042, .097, "+x", 12)
