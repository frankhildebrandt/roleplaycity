"""One tilted barrel per optical axis. The lens closes the barrel at the retaining ring."""

import numpy as np

from examples.speicher.fittings import mesh, quad
from examples.speicher.optics import GLASS
from examples.studio_props import BLACK, IRON, NICKEL, strip

S, C = np.sin(np.deg2rad(25)), np.cos(np.deg2rad(25))
AXIS, UP, RIGHT = np.array([0, -C, S]), np.array([0, S, C]), np.array([1, 0, 0])
PAINT = ("#282e33", .63, .08)
BEAD = ("#878f93", .37, .82)


def lens(m, origin, circle, radial, index):
    """The face is a shallow parabolic cap. Keep its apex at 224 mm along the beam."""
    n = len(circle)
    centre = (80+160*(index % 2), 80+160*(index//2))
    points, uv, normals = [origin+.224*AXIS], [centre], [AXIS]
    faces = [(0, i+1, (i+1) % n+1) for i in range(n)]
    for radius in ((.103, .156) if m.fine else (.156,)):
        t = .224-.010*(radius/.156)**2
        points.extend(origin+radius*radial+t*AXIS)
        directions = AXIS+radial*(.020*radius/.156**2)
        normals.extend(directions/np.linalg.norm(directions, axis=1)[:, None])
        uv.extend(centre+circle*(72, -72)*(radius/.156))
    if m.fine:
        for i in range(n):
            a, b = 1+i, 1+(i+1) % n
            faces.extend(((a, a+n, b+n), (a, b+n, b)))
    mesh(m, points, faces, np.array(uv)/320, GLASS, normals)


def profile(m):
    """Axial station, radius and finish of the preceding band. Pairs address the unrolled print."""
    if m.fine:
        return [(-.180, .145, None), (-.187, .158, IRON), (-.169, .158, PAINT),
                (-.161, .153, IRON), (.141, .153, (10, 162)), (.145, .167, BLACK),
                (.154, .179, BEAD), (.162, .182, NICKEL), (.200, .182, (186, 204)),
                (.212, .174, NICKEL), (.216, .165, BEAD), (.214, .156, BLACK)]
    if m.near:
        return [(-.187, .158, None), (.141, .158, (10, 162)), (.159, .182, IRON),
                (.200, .182, (186, 204)), (.214, .156, BEAD)]
    return [(-.187, .158, None), (.200, .182, (10, 162)), (.214, .156, BEAD)]


def projector(m, x, index):
    """Give each can a single rear cap and roll the metal lip into the glass."""
    n = (32, 12, 8)[m.lod]
    angles = np.arange(n)*2*np.pi/n
    circle = np.column_stack((np.cos(angles), np.sin(angles)))
    radial = circle @ np.stack((RIGHT, UP))
    origin = np.array([x, -.813, 0])
    lens(m, origin, circle, radial, index)
    sections = profile(m)
    t, r, _ = sections[0]
    back = origin+t*AXIS+radial*r
    mesh(m, back, [(0, i+1, i) for i in range(1, n-1)], (84, 294)+circle*(72, -72))
    seam = np.arange(n+1) % n
    # Smooth the rolled metal lip while preserving the sharp seams of the gasket.
    slopes = np.diff([(a, -b) for a, b, _ in sections], axis=0)
    slopes /= np.linalg.norm(slopes, axis=1)[:, None]
    rolled = [paint != BLACK for _, _, paint in sections[1:]]
    for k, (b, radius, paint) in enumerate(sections[1:]):
        front = origin+b*AXIS+radial*radius
        points = np.vstack((back[seam], front[seam]))
        normals = []
        for j in (k-1, k+1):
            slope = slopes[k]
            if m.fine and 0 <= j < len(slopes) and rolled[k] and rolled[j] and slope @ slopes[j] > .72:
                slope = slope+slopes[j]
                slope /= np.linalg.norm(slope)
            normals.extend(slope[0]*radial[seam]+slope[1]*AXIS)
        uv = None
        if len(paint) == 2:
            uv = [(u, v) for v in paint for u in np.linspace(8, 504, n+1)]
            paint = None
        mesh(m, points, strip(n), uv, paint, normals)
        back = front
    for side in (-1, 1):
        flag(m, origin, side)


def flag(m, origin, side):
    """Splay both flags away from the aperture, retaining the old 1.1782 m drop."""
    end = (1.178211808-.813-.074*S)/C
    if m.fine:
        outline = [(-.041, .187), (.041, .187), (.085, .249), (.085, end-.012),
                   (.073, end), (-.074, end), (-.085, end-.012), (-.085, .249)]
    else:
        outline = [(-.041, .187), (.041, .187), (.074, end), (-.074, end)]
    n = len(outline)
    p = np.array(outline)
    shift = side*(.176+.32*(p[:, 1:]-.187))
    centre = origin+p @ np.stack((UP, AXIS))+shift*RIGHT
    low, high = centre-.003*RIGHT, centre+.003*RIGHT
    uv = (230, 232)+(p-(0, .18))*480
    triangles = [(0, i, i+1) for i in range(1, n-1)]
    mesh(m, high, triangles, uv)
    mesh(m, low, [(a, c, b) for a, b, c in triangles], uv)
    for i in range(n):
        j = (i+1) % n
        quad(m, [low[i], low[j], high[j], high[i]], paint=PAINT)
