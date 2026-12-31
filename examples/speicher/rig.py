"""A triangular aluminium bridge with four independently pivoted studio cans."""

import greenware as gw
import numpy as np
from greenware.geom import profile_circle, rounded_path

from examples.speicher.fittings import mesh
from examples.speicher.projector import AXIS, PAINT, RIGHT, UP
from examples.studio_props import BLACK, BRASS, IRON, strip

ALLOY = ("#909da2", .41, .81)


def chord(m, y, z):
    """Extrude the brushed aluminium along each tube with a single UV seam."""
    n = (12, 8, 5)[m.lod]
    angle = np.arange(n)*2*np.pi/n
    radial = np.column_stack((0*angle, np.cos(angle), np.sin(angle)))
    seam = np.arange(n+1) % n
    ends = [np.array([x, y, z])+.035*radial for x in (-2.835, 2.835)]
    uv = [(u, v) for u in (0, 5.67*512) for v in np.linspace(384, 496, n+1)]
    mesh(m, np.vstack(ends)[np.r_[seam, seam+n]], strip(n), uv, normals=np.tile(radial[seam], (2, 1)))
    faces = [(0, i, i+1) for i in range(1, n-1)]
    mesh(m, ends[0], [(a, c, b) for a, b, c in faces], paint=IRON)
    mesh(m, ends[1], faces, paint=IRON)


def bridge(m):
    """Keep both hangers and a continuous zigzag between the three chords at every distance."""
    for y, z in ((-.51, -.17), (-.51, .17), (-.226, 0)):
        chord(m, y, z)
    for x in (-2.52, 2.52):
        if m.fine:
            m.disc(IRON, (x, 0, -.009), .061, .018, sides=12)
            m.disc(IRON, (x, 0, -.226), .044, .079, "+x", 12)
        top = -.012 if m.fine else 0
        m.disc(PAINT, (x, 0, (top-.226)/2), .024, .226+top, sides=8)
    steps = (20, 20, 8)[m.lod]
    profile = profile_circle(.018, sides=(6, 4, 3)[m.lod])
    for z in (-.17, .17):
        path = [(x, 0, -.226) if i % 2 else (x, z, -.51)
                for i, x in enumerate(np.linspace(-2.8, 2.8, steps+1))]
        m.put(ALLOY, gw.sweep(profile, path, crease_deg=80))


def suspension(m, x):
    """Bend one strap under the saddle, through both ends of the transverse pivot."""
    m.box(BLACK, (x, 0, -.525), (.093, .403, .058), .006)
    path = [(x-.181, 0, -.818), (x-.181, 0, -.549), (x+.181, 0, -.549), (x+.181, 0, -.818)]
    if m.fine:
        path = rounded_path(path, .044, steps=3)
    m.put(IRON, gw.sweep((.032, .059), path, crease_deg=50))
    m.disc(IRON, (x, 0, -.801), .037, .414, "+x", 10)
    if m.fine:
        for side in (-1, 1):
            m.disc(IRON, (x, .17*side, -.51), .045, .068, "+x", 10)
            m.disc(BRASS, (x+.212*side, 0, -.801), .0195, .017, "+x", 6)
            centre = (x, -.813, 0)+side*.18*RIGHT+.195*AXIS
            hinge = np.array([centre+u*UP for u in (-.054, .054)])
            m.rail(IRON, hinge[:, (0, 2, 1)]*(1, -1, 1), .009, sides=6)
