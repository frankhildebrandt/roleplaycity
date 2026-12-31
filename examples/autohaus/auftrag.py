"""A stitched order wallet with a clipped, dog-eared A4 order and carbon copies."""

import greenware as gw

from auftragsdruck import LIP, leather, order
from einband import board, distant_page
from examples.cladding import open_box


def fold(x, y, close):
    """Round the exposed corner and compress its outermost three millimetres."""
    corner = max(0, (x-458)/16)
    end = 318-14*corner**2
    if not close:
        return [(y, .006), (y, .021), (end, .020), (end, .006)]
    drop = .003*corner**4
    return [(y, .006), (y, .0175-drop), (y+2, .0205-drop), (y+7, .022-drop),
            (end-9, .020-drop), (end-2, .019-drop), (end, .016-drop), (end, .006)]


def pocket(lod):
    """Wrap the leather over the documents, with the grain continuing around each lip."""
    points, uv, faces = [], [], []
    lip = LIP if lod < 2 else (LIP[0], LIP[4], LIP[8], LIP[-1])
    for x, y in lip:
        profile = fold(x, y, not lod)
        for i, (v, z) in enumerate(profile):
            points.append((x*.0005-.112, -v*.0005, z))
            turn = -6 if i == 0 else 4 if i == len(profile)-1 else 0
            uv.append((x/480, (v+turn)/324))
    stride = len(profile)
    for i in range(len(lip)-1):
        for a in range(i*stride, i*stride+stride-1):
            faces.extend(((a, a+1, a+stride+1), (a, a+stride+1, a+stride)))
    end = len(points)-stride
    for i in range(1, stride-1):
        faces.extend(((0, i+1, i), (end, end+i, end+i+1)))
    return gw.mesh(points, faces, uv0=uv, crease_deg=38)


def paperwork(m):
    """Fold back the corner of the white sheet, revealing the buff duplicate below."""
    centre = (.004, .002, .016)
    if not m.lod:
        m.box("stone", (.003, 0, .009), (.212, .298, .006), turn=(0, 0, -1.7))
        m.box("mist", (.002, .004, .013), (.211, .298, .002), turn=(0, 0, 1.1))
    height = .010 if m.lod else .002
    sides = open_box((.210, .297, height), "+z")
    m.add("cream", sides, (.004, .002, .016-height/2))
    if m.lod == 2:
        distant_page(m, centre, .21, .297, .034)
        return
    m.images["formular"] = order()
    if m.lod:
        m.panel("formular", centre, .21, .297, (-90, 0, 0))
        return
    w, h, k = .105, .1485, .021
    pts = [(-w, -h, 0), (w, -h, 0), (w, h-k, 0), (w-k, h, 0), (-w, h, 0)]
    uv = [(.5+x/(2*w), .5-y/(2*h)) for x, y, _ in pts]
    m.add("formular", gw.mesh(pts, [(0, 1, 2), (0, 2, 3), (0, 3, 4)], uv0=uv), centre)
    corner = [pts[2], (w, h, 0), pts[3], (w-k, h-k, .003)]
    m.add("sand", gw.mesh(corner[:3], [(0, 1, 2)]), centre)
    m.add("cream", gw.mesh(corner, [(0, 2, 3)], two_sided=True), centre)


def fittings(m):
    m.rail("navy", [(-.112, -.151, .0216), (-.112, .151, .0216)], .001)
    for y in (-.127, .124):
        m.disc("gold", (-.119, y, .0225), .0055, .002, sides=12)
        m.disc("walnut", (-.119, y, .0235), .002, .001, sides=8)
    m.disc("ink", (.007, -.094, .0215), .013, .003, sides=20)
    m.lathe("gold", (.007, -.094, .022), [(.011, 0), (.011, .002), (.009, .004)], sides=20)
    m.rail("silver", [(-.084, .143, .013), (-.084, .155, .013), (-.084, .157, .015),
                      (-.084, .155, .017), (-.084, .114, .017), (-.081, .110, .017),
                      (-.075, .110, .017), (-.072, .114, .017), (-.072, .143, .017),
                      (-.075, .146, .017), (-.078, .143, .017), (-.078, .121, .017)], .001)


def auftragsmappe(m):
    board(m, .262, .334)
    m.slab("petrol", (-.119, 0, .014), (.022, .328, .016), .009, bevel=.0044)
    paperwork(m)
    if m.lod == 2:
        m.add("navy", pocket(m.lod))
        return
    m.images["leder"], m.maps["leder"] = leather()
    m.add("leder", pocket(m.lod))
    for y, paint in ((.046, "turquoise"), (.09, "honey")):
        m.slab(paint, (.112, y, .010), (.030, .041, .002), .006, bevel=.0006)
    if not m.lod:
        fittings(m)
