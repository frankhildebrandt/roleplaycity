"""An open ring binder, anchored to the underside of its two boards."""

from math import cos, pi, sin

import greenware as gw

from bezuege import ROWS, SAMPLES, cards, cloth
from einband import board, distant_page
from examples.cladding import open_box


def swatch(index, close):
    """Sew down the inner edge. The pinked outer edge curls up from the card."""
    points, uv, faces = [], [], []
    steps = 14 if close else 1
    for j in range(steps+1):
        t = j/steps
        edge = .144 - (.003 if close and j % 2 else 0)
        curl = .001 + (.004+.002*(index % 3))*(t if index % 2 else 1-t)**3
        profile = [(0, 0), (0, .0028), (.008, .002), (.016, .003), (.114, .003),
                   (.134, .003+.2*curl), (edge, .003+curl), (edge, curl),
                   (.134, .2*curl), (.114, 0)]
        for x, z in profile:
            points.append((x, .056*(t-.5), z))
            uv.append(((2+188*x/.144)/192, (index*80+78-76*t)/(80*len(SAMPLES))))
    stride = len(profile)
    for row in range(steps):
        for i in range(row*stride, row*stride+stride-1):
            faces.extend(((i, i+1, i+stride+1), (i, i+stride+1, i+stride)))
    ends = [(0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 9),
            (4, 5, 8), (4, 8, 9), (5, 6, 7), (5, 7, 8)]
    for a, b, c in ends:
        faces.append((a, c, b))
        faces.append(tuple(steps*stride+i for i in (a, b, c)))
    return gw.mesh(points, faces, uv0=uv, crease_deg=48)


def binding(m):
    """Pass the three steel hoops through the eyelets on both page stacks."""
    m.box("steel", (0, 0, .010), (.013, .256, .008))
    steps = 10 if not m.lod else 4
    angles = [pi*i/steps for i in range(steps+1)]
    for y in (-.100, 0, .100):
        arc = [(.019*cos(a), y, .017+.019*sin(a)) for a in angles]
        m.rail("chrome", arc, .0019, sides=6 if not m.lod else 4)
    if not m.lod:
        for i, colour in enumerate(("honey", "lagoon", "coral")):
            m.slab(colour, (.204, .060-.040*i, .014-.002*i), (.019, .035, .0015), .004, bevel=.00045)


def polstermusterbuch(m):
    board(m, .432, .29)
    if m.lod < 2:
        m.images["karten"] = cards()
        m.images["garn"], m.maps["garn"] = cloth()
        binding(m)
    for page, side in enumerate((-1, 1)):
        x, top = side*.104, .021-.002*page
        stack = open_box((.194, .27, top-.006), "+z", "-z")
        m.add("stone", stack, (x, 0, (top+.006)/2))
        if m.lod == 2:
            distant_page(m, (x, 0, top), .194, .27, .026)
        else:
            m.panel("karten", (x, 0, top), .194, .27, (-90, 0, 0), row=(page, 2))
        if not m.lod:
            for z, paint, skew in ((.009, "sand", -.11), (.012, "white", .17), (.016, "cream", -.06)):
                m.box(paint, (x+.0006*side, 0, z), (.195, .271, .0012), turn=(0, 0, skew*side))
        for row, y in enumerate(ROWS):
            i = page*3+row
            if m.lod == 2:
                m.box(SAMPLES[i].distant, (side*.113, y, top+.0015), (.144, .056, .003))
            else:
                m.add("garn", swatch(i, not m.lod), (side*.041, y, top), (0, 0, 180 if not page else 0))
