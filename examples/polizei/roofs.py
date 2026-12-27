"""Low-poly metal, pan-tile and rounded harbour roof profiles."""

from math import atan, cos, degrees, hypot, pi, sin

import greenware as gw

from examples.cladding import open_box
from finishes import pantiles


def prism(m, colour, outline, start, end, axis=1):
    """Extrude a convex outline along the depth (gable) or height (visor)."""
    points = [(x, v, y) if axis == 1 else (x, y, v) for v in (start, end) for x, y in outline]
    n = len(outline)
    faces = []
    for i in range(1, n-1):
        faces.extend(((0, i, i+1), (n, n+i+1, n+i)))
    for i in range(n):
        j = (i+1) % n
        faces.extend(((i, i+n, j+n), (i, j+n, j)))
    m.part(colour, gw.mesh(points, faces, crease_deg=25, orient="outward"))


def pitched(m, width, length, eaves, rise):
    """Front-facing gable. The two roof slopes and bargeboards share one pitch."""
    half = width/2
    run, pitch = hypot(half, rise), degrees(atan(rise/half))
    for side in (-1, 1):
        pos = (side*half/2, length/2, eaves+rise/2)
        turn = (0, side*pitch, 0)
        size = (run+.045, length, .16)
        if m.lod == 2:
            m.box("rust", pos, size, turn=turn)
            continue
        m.part("rust", open_box(size, "+z", at=pos, turn=turn))
        offset = (.08*side*rise/run, 0, .08*half/run)
        top = tuple(a+b for a, b in zip(pos, offset))
        m.panel(pantiles(), top, size[0], length, turn=(-90, side*pitch, 0),
                tiles=(run/1.53, length/1.53))
        for y in (0, length):
            m.box("lime", (side*half/2, y, eaves+rise/2-.046), (run+.117, .153, .253), turn=turn)
        m.box("ink", (side*half, length/2, eaves-.067), (.148, length+.07, .16))
        if not m.lod:
            for i in range(1, int(length/.55)+1):
                m.box("oak", (side*(half-.252), .55*i, eaves-.105), (.444, .101, .19), turn=turn)
    m.disc("clay", (0, length/2, eaves+rise+.075), .113, length+.19, "+y", 12)


def hip(m, w, depth, h):
    """Hipped standing-seam roof, leaving a short flat ridge."""
    x, y = w/2+.24, depth/2+.29
    rise = 1.86
    points = [(sx*(x-step), sy*(y-step)+depth/2, z)
              for step, z in ((0, h), (2.12, h+rise))
              for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    faces = [(0, 2, 1), (0, 3, 2), (4, 5, 6), (4, 6, 7)]
    for i in range(4):
        j = (i+1) % 4
        faces.extend(((i, j, j+4), (i, j+4, i+4)))
    m.part("slate", gw.mesh(points, faces, crease_deg=20))
    if m.lod == 0:
        for i in range(4):
            m.pipe("zinc", [points[i], points[i+4]], .067)
        for i in range(-9, 10):
            m.box("zinc", (.65*i, depth/2, h+rise), (.041, 2*(y-2.12), .068))
        pitch = degrees(atan(rise/2.12))
        for side in (-1, 1):
            for i in range(-9, 10):
                m.box("zinc", (.65*i, depth/2+side*(y-1.06), h+rise/2),
                      (.041, hypot(2.12, rise), .068), turn=(-side*pitch, 0, 0))
            for i in range(-5, 6):
                m.box("zinc", (side*(x-1.06), depth/2+.67*i, h+rise/2),
                      (hypot(2.12, rise), .041, .068), turn=(0, side*pitch, 0))


def visor(m, colour, width, depth, z, thickness):
    """A rounded canopy with two curved front corners."""
    r, n = .94, (8, 4, 2)[m.lod]
    x = width/2
    arc = [(x-r+r*cos(i*pi/(2*n)), r-r*sin(i*pi/(2*n))) for i in range(n+1)]
    outline = [(-x, depth), (x, depth)] + arc + [(-x, y) for x, y in reversed(arc)]
    prism(m, colour, outline, z, z+thickness, axis=2)
