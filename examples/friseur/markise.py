"""Separate striped shop awnings with a curved valance and stitched welt."""

from math import cos, pi, sin

import greenware as gw

from material import BRASS, CREAM, DEEP, TEAL


def markise(m):
    """The upper rear edge is 0.53 m above the asset's bottom."""
    count = 13
    width = 3.767/count
    if not m.near:
        m.box(TEAL, (0, -.178, .314), (3.77, .54, .055), turn=(39, 0, 0))
        m.box(TEAL, (0, -.377, .092), (3.77, .039, .185))
        for i in range(-5, 6, 2):
            m.panel(CREAM, (i*width, -.198, .339), width, .54, (-51, 0, 0))
            m.panel(CREAM, (i*width, -.401, .092), width, .185)
        return
    for i in range(count):
        x = (i-6)*width
        paint = CREAM if i % 2 else TEAL
        m.box(paint, (x, -.186, .344), (width, .536, .035), turn=(42, 0, 0))
        if m.fine:
            outline = [(-width/2, .178)]
            outline += [(-width/2*cos(j*pi/8), .081-.081*sin(j*pi/8)) for j in range(9)]
            outline.append((width/2, .178))
            m.put(paint, gw.loft([outline], .039, axis="-y", at=(x, -.357, 0), crease_deg=44))
            welt = [(x+u, -.398, z+h) for u, z in outline[1:-1] for h in (0, .018)]
            faces = [(j, j+2, j+1) if j % 2 == 0 else (j, j+1, j+2) for j in range(len(welt)-2)]
            m.put(BRASS, gw.mesh(welt, faces))
        else:
            m.box(paint, (x, -.377, .093), (width, .041, .174))
    m.disc(DEEP, (0, -.358, .16), .027, 3.801, "+x", 12)
    if m.fine:
        for x in (-1.824, 1.824):
            m.rail(BRASS, [(x, -.023, .018), (x, -.356, .156), (x, -.03, .457)], .018)
